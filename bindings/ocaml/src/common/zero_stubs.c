#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <stdint.h>
#include <string.h>

CAMLprim value caml_raven_zero_region(value address, value length)
{
  CAMLparam2(address, length);
  memset((void *)(uintptr_t)Nativeint_val(address), 0, (size_t)Long_val(length));
  CAMLreturn(Val_unit);
}
