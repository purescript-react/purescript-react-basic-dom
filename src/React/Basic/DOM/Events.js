export function propagateThis(f) {
  return (t) => () => f.call(t);
}

export function toValidNumber(nothing) {
  return (just) => (val) =>
    typeof val === "number" && !Number.isNaN(val) ? just(val) : nothing;
}
