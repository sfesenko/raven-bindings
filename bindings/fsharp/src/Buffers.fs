namespace Raven

open System
open System.Runtime.InteropServices
open Raven.Types
module R = Raven.Raw

/// Copies the native buffers Raven returns into managed arrays and frees
/// them. Every function owns the pointer it is given.
module Buffers =
    let private copy (length: int) (pointer: nativeint) : byte[] =
        let data = Array.zeroCreate<byte> length
        Marshal.Copy(pointer, data, 0, length)
        data

    /// The [width] x [height] RGBA pixels at [pointer], freed with
    /// Rpixels_free. ValueNone for a null pointer or impossible dimensions.
    let pixels (pointer: nativeint) (width: int) (height: int) : Pixels voption =
        if pointer = 0n then ValueNone
        else
            try
                if width <= 0 || height <= 0 then ValueNone
                else
                    let length = int64 width * int64 height * 4L
                    if length > int64 Array.MaxLength then ValueNone
                    else
                        ValueSome { Data = copy (int length) pointer
                                    Width = width
                                    Height = height }
            finally
                R.Rpixels_free pointer

    /// The PNG bytes at [pointer], freed with Rpixels_free.
    let pngBytes (pointer: nativeint) (size: unativeint) : byte[] voption =
        if pointer = 0n then ValueNone
        else
            try
                if size = 0un || size > unativeint Array.MaxLength then ValueNone
                else ValueSome (copy (int size) pointer)
            finally
                R.Rpixels_free pointer

    /// The bytes at [pointer], freed with Rmemory_free. A non-null pointer
    /// with a zero size is an existing empty file, not absence.
    let fileBytes (pointer: nativeint) (size: unativeint) : byte[] voption =
        if pointer = 0n then ValueNone
        else
            try
                if size > unativeint Array.MaxLength then ValueNone
                elif size = 0un then ValueSome Array.empty<byte>
                else ValueSome (copy (int size) pointer)
            finally
                R.Rmemory_free pointer
