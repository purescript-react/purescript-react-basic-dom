export function preventDefaultImpl(e) {
  e.preventDefault();
}

export function stopPropagationImpl(e) {
  e.stopPropagation();
}

export function isDefaultPreventedImpl(e) {
  return e.isDefaultPrevented();
}

export function isPropagationStoppedImpl(e) {
  return e.isPropagationStopped();
}

export function toValidNumber(nothing) {
  return (just) => (val) =>
    typeof val === "number" && !Number.isNaN(val) ? just(val) : nothing;
}
