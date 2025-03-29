export function propagateThis(f, t) {
  return f.call(t);
}
