module XmlGen

open System
open System.Collections.Generic
open System.IO
open System.Text
open System.Xml
open System.Xml.Linq

[<Literal>]
let Usage =
    "usage: XmlGen --input <ui.xml> --output <Ui.fs> --namespace <Namespace> [--check]"

type Options =
    { Input: string
      Output: string
      Namespace: string
      Check: bool }

let private defaultOptions =
    { Input = ""
      Output = ""
      Namespace = ""
      Check = false }

let private parseArgs (args: string list) : Result<Options, string> =
    let rec loop (options: Options) remaining =
        match remaining with
        | [] -> Ok options
        | "--input" :: value :: rest -> loop { options with Input = value } rest
        | "--output" :: value :: rest -> loop { options with Output = value } rest
        | "--namespace" :: value :: rest -> loop { options with Namespace = value } rest
        | "--check" :: rest -> loop { options with Check = true } rest
        | argument :: _ -> Error $"XmlGen: unknown or incomplete argument '{argument}'"

    match loop defaultOptions args with
    | Error message -> Error message
    | Ok options ->
        if String.IsNullOrWhiteSpace options.Input then Error "XmlGen: --input is required"
        elif String.IsNullOrWhiteSpace options.Output then Error "XmlGen: --output is required"
        elif String.IsNullOrWhiteSpace options.Namespace then Error "XmlGen: --namespace is required"
        else Ok options

let private lineOf (node: XObject) =
    match box node with
    | :? IXmlLineInfo as info when info.HasLineInfo() -> info.LineNumber
    | _ -> 0

let private unsupportedConstructs =
    HashSet<string>(
        [ "include"; "widget"; "if"; "repeat"; "foreach" ],
        StringComparer.OrdinalIgnoreCase
    )

let private rejectUnsupported (document: XDocument) : Result<unit, string> =
    match
        document.Root.DescendantsAndSelf()
        |> Seq.tryFind (fun element -> unsupportedConstructs.Contains element.Name.LocalName)
    with
    | Some element ->
        Error
            $"XmlGen: unsupported XML construct <{element.Name.LocalName}> at line {lineOf element}"
    | None -> Ok()

/// Split on every non-letter/non-digit character.
let private splitParts (raw: string) : string list =
    let parts = ResizeArray<string>()
    let current = StringBuilder()

    for character in raw do
        if Char.IsLetterOrDigit character then
            current.Append character |> ignore
        elif current.Length > 0 then
            parts.Add(current.ToString())
            current.Clear() |> ignore

    if current.Length > 0 then parts.Add(current.ToString())

    List.ofSeq parts

let private sanitize (raw: string) : Result<string, string> =
    match splitParts raw with
    | [] -> Error $"XmlGen: cannot derive an identifier from '{raw}'"
    | parts ->
        let pascal =
            parts
            |> List.map (fun part ->
                string (Char.ToUpperInvariant part.[0]) + part.Substring(1))
            |> String.concat ""

        let identifier =
            if Char.IsDigit pascal.[0] then "N" + pascal else pascal

        Ok identifier

let private escapeFSharpString (value: string) =
    let builder = StringBuilder()

    for character in value do
        match character with
        | '\\' -> builder.Append "\\\\" |> ignore
        | '"' -> builder.Append "\\\"" |> ignore
        | '\n' -> builder.Append "\\n" |> ignore
        | '\r' -> builder.Append "\\r" |> ignore
        | '\t' -> builder.Append "\\t" |> ignore
        | other -> builder.Append other |> ignore

    builder.ToString()

type private Field =
    { Name: string
      Identifier: string }

type private Action =
    { Name: string
      Case: string }

let private actionAttributes =
    [ "OnClicked"; "OnChanged"; "OnCommitted"; "OnActivated"; "Action" ]

let private collectFields (document: XDocument) : Result<Field list, string> =
    let fields = ResizeArray<Field>()
    let seen = Dictionary<string, string>(StringComparer.Ordinal)

    let rec collect (element: XElement) =
        match element.Attribute(XName.Get "Name") with
        | null -> Ok()
        | attribute ->
            let name = attribute.Value

            if String.IsNullOrWhiteSpace name then
                Error $"XmlGen: empty Name attribute on <{element.Name.LocalName}> at line {lineOf element}"
            else
                match sanitize name with
                | Error message -> Error message
                | Ok identifier ->
                    match seen.TryGetValue identifier with
                    | true, previous ->
                        Error
                            $"XmlGen: duplicate field name '{identifier}' derived from '{previous}' and '{name}'"
                    | false, _ ->
                        seen.Add(identifier, name)
                        fields.Add { Name = name; Identifier = identifier }
                        Ok()

    let rec walk (element: XElement) =
        match collect element with
        | Error message -> Error message
        | Ok() ->
            element.Elements()
            |> Seq.fold
                (fun state child ->
                    match state with
                    | Error message -> Error message
                    | Ok() -> walk child)
                (Ok())

    match walk document.Root with
    | Error message -> Error message
    | Ok() ->
        if fields.Count = 0 then Error "XmlGen: no elements with a Name attribute"
        else Ok(List.ofSeq fields)

let private collectActions (document: XDocument) : Result<Action list, string> =
    // Sorted by raw action name so the generated DU is deterministic.
    let actions = SortedDictionary<string, string>(StringComparer.Ordinal)
    let cases = Dictionary<string, string>(StringComparer.Ordinal)

    let rec walk (element: XElement) =
        element.Attributes()
        |> Seq.fold
            (fun state attribute ->
                match state with
                | Error message -> Error message
                | Ok() ->
                    if not (List.contains attribute.Name.LocalName actionAttributes) then Ok()
                    elif String.IsNullOrWhiteSpace attribute.Value then
                        Error
                            $"XmlGen: empty {attribute.Name.LocalName} attribute on <{element.Name.LocalName}> at line {lineOf element}"
                    else
                        let name = attribute.Value

                        // Repeated identical raw names are the same action.
                        if actions.ContainsKey name then
                            Ok()
                        else
                            match sanitize name with
                            | Error message -> Error message
                            | Ok caseName ->
                                match cases.TryGetValue caseName with
                                | true, previous ->
                                    Error
                                        $"XmlGen: duplicate action case '{caseName}' derived from '{previous}' and '{name}'"
                                | false, _ ->
                                    cases.Add(caseName, name)
                                    actions.Add(name, caseName)
                                    Ok())
            (Ok())
        |> function
            | Error message -> Error message
            | Ok() ->
                element.Elements()
                |> Seq.fold
                    (fun state child ->
                        match state with
                        | Error message -> Error message
                        | Ok() -> walk child)
                    (Ok())

    match walk document.Root with
    | Error message -> Error message
    | Ok() ->
        actions
        |> Seq.map (fun pair -> { Name = pair.Key; Case = pair.Value })
        |> List.ofSeq
        |> Ok

let private generate (document: XDocument) (namespaceName: string) : Result<string, string> =
    match collectFields document, collectActions document with
    | Error message, _ -> Error message
    | _, Error message -> Error message
    | Ok fields, Ok actions ->
        let output = StringBuilder()
        // Generated files always use LF, independent of the host newline.
        let append (line: string) = output.Append(line).Append('\n') |> ignore

        append "// <auto-generated/>"
        append $"namespace {namespaceName}"
        append ""
        append "open Raven"
        append "open Raven.Types"
        append ""
        append "[<System.Diagnostics.DebuggerDisplay(\"{ToString()}\")>]"
        append "type Ui ="

        fields
        |> List.iteri (fun index field ->
            let prefix = if index = 0 then "    { " else "      "
            let suffix = if index = List.length fields - 1 then " }" else ""
            append $"{prefix}{field.Identifier}: WidgetRef{suffix}")

        let fieldParts =
            fields
            |> List.map (fun field ->
                "\"" + field.Identifier + " = \" + this." + field.Identifier + ".Name")
        append "    override this.ToString() ="
        append
            ("        \"Ui { \" + "
             + String.concat " + \"; \" + " fieldParts
             + " + \" }\"")
        append ""
        append "module Ui ="
        append "    let mount (window: Window) : Result<Ui, string list> ="
        append "        let found ="
        append "            [|"

        fields
        |> List.iter (fun field ->
            append $"                \"{escapeFSharpString field.Name}\", Widget.find (Raven.Types.WindowTarget window) \"{escapeFSharpString field.Name}\"")

        append "            |]"
        append "        let missing ="
        append "            found"
        append "            |> Array.choose (fun (name, found) -> if found.IsNone then Some name else None)"
        append "            |> Array.toList"
        append "        if not missing.IsEmpty then"
        append "            Result.Error missing"
        append "        else"
        append "            let resolve name found ="
        append "                match found with"
        append "                | ValueSome widget -> WidgetRef(window, name, widget)"
        append "                | ValueNone -> invalidOp $\"Raven widget '{name}' was not found\""
        append "            Ok"

        fields
        |> List.iteri (fun index field ->
            let prefix = if index = 0 then "                { " else "                  "
            let suffix = if index = List.length fields - 1 then " }" else ""
            append $"{prefix}{field.Identifier} = resolve \"{escapeFSharpString field.Name}\" (snd found.[{index}]){suffix}")

        if not actions.IsEmpty then
            append ""
            append "[<System.Diagnostics.DebuggerDisplay(\"{ToString()}\")>]"
            append "type UiAction ="

            actions
            |> List.iter (fun action -> append $"    | {action.Case}")
            append "    override this.ToString() ="
            append "        match this with"
            actions
            |> List.iter (fun action ->
                append $"        | {action.Case} -> \"{escapeFSharpString action.Case}\"")

            append ""
            append "module UiAction ="
            append "    let name (action: UiAction) : string ="
            append "        match action with"

            actions
            |> List.iter (fun action ->
                append $"        | {action.Case} -> \"{escapeFSharpString action.Name}\"")

            append ""
            append "    let tryParse (value: string) : UiAction option ="
            append "        match value with"

            actions
            |> List.iter (fun action ->
                append $"        | \"{escapeFSharpString action.Name}\" -> Some {action.Case}")

            append "        | _ -> None"

        Ok(output.ToString())

let private loadDocument (path: string) : Result<XDocument, string> =
    try
        let text = File.ReadAllText path
        Ok(XDocument.Parse(text, LoadOptions.SetLineInfo))
    with
    | :? FileNotFoundException
    | :? DirectoryNotFoundException ->
        Error $"XmlGen: input file not found: {path}"
    | :? XmlException as error ->
        Error $"XmlGen: invalid XML in {path}: {error.Message}"

let private normalizeNewlines (text: string) =
    text.Replace("\r\n", "\n").Replace('\r', '\n')

let private lines (text: string) =
    (normalizeNewlines text).Split('\n') |> Array.toList

/// Line-oriented diff with shared prefix/suffix trimming: linear memory and
/// time, enough to show which generated lines differ without an n*m matrix.
let private diff (expected: string list) (actual: string list) (expectedPath: string) (actualPath: string) =
    let left = List.toArray expected
    let right = List.toArray actual
    let leftCount = left.Length
    let rightCount = right.Length
    let mutable prefix = 0
    while prefix < leftCount && prefix < rightCount && left.[prefix] = right.[prefix] do
        prefix <- prefix + 1
    let mutable suffix = 0
    while suffix < leftCount - prefix && suffix < rightCount - prefix
          && left.[leftCount - 1 - suffix] = right.[rightCount - 1 - suffix] do
        suffix <- suffix + 1

    let output = StringBuilder()
    let append (line: string) = output.Append(line).Append('\n') |> ignore
    append $"--- {expectedPath}"
    append $"+++ {actualPath} (generated)"

    for index in 0 .. prefix - 1 do
        append (" " + left.[index])
    for index in prefix .. leftCount - suffix - 1 do
        append ("-" + left.[index])
    for index in prefix .. rightCount - suffix - 1 do
        append ("+" + right.[index])
    for index in leftCount - suffix .. leftCount - 1 do
        append (" " + left.[index])

    output.ToString()

let private writeText (path: string) (text: string) =
    let directory = Path.GetDirectoryName path

    if not (String.IsNullOrEmpty directory) then
        Directory.CreateDirectory directory |> ignore

    File.WriteAllText(path, text, UTF8Encoding false)

let private run (options: Options) : Result<unit, string * int> =
    match loadDocument options.Input with
    | Error message -> Error(message, 2)
    | Ok document ->
        match rejectUnsupported document with
        | Error message -> Error(message, 2)
        | Ok() ->
            match generate document options.Namespace with
            | Error message -> Error(message, 2)
            | Ok generated ->
                if not options.Check then
                    writeText options.Output generated
                    Ok()
                elif not (File.Exists options.Output) then
                    let diffPath = options.Output + ".diff"
                    writeText diffPath (diff [] (lines generated) options.Output options.Output)
                    Error($"XmlGen: {options.Output} is missing; see {diffPath}", 1)
                else
                    let expected = normalizeNewlines (File.ReadAllText options.Output)

                    if expected = normalizeNewlines generated then
                        Ok()
                    else
                        let diffPath = options.Output + ".diff"

                        writeText
                            diffPath
                            (diff (lines expected) (lines generated) options.Output options.Output)

                        Error($"XmlGen: {options.Output} is out of date; see {diffPath}", 1)

[<EntryPoint>]
let main argv =
    match parseArgs (List.ofArray argv) with
    | Error message ->
        eprintfn "%s" message
        eprintfn "%s" Usage
        2
    | Ok options ->
        match run options with
        | Ok() -> 0
        | Error (message, exitCode) ->
            eprintfn "%s" message
            exitCode
