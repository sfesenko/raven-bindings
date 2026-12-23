#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <stdint.h>
#include <string.h>

CAMLprim value caml_raven_zero_region(value address, value length)
{
  CAMLparam2(address, length);
  memset((void *)(uintptr_t)Nativeint_val(address), 0, (size_t)Long_val(length));
  CAMLreturn(Val_unit);
}
CAMLprim value caml_raven_c_string_length(value address)
{
  CAMLparam1(address);
  const char *text = (const char *)(uintptr_t)Nativeint_val(address);
  CAMLreturn(Val_long((long)strlen(text)));
}

CAMLprim value caml_raven_version_at(value address)
{
  CAMLparam1(address);
  typedef const char *(*version_fn)(void);
  version_fn fn = (version_fn)(uintptr_t)Nativeint_val(address);
  const char *version = fn();
  if (!version) version = "";
  CAMLreturn(caml_copy_string(version));
}
