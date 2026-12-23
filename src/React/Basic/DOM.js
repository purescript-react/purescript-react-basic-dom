import * as ReactDOM from "react-dom";

export function createPortal(jsx) {
  return (node) => ReactDOM.createPortal(jsx, node);
}

export function createPortalWithKey(jsx) {
  return (node) => (key) => ReactDOM.createPortal(jsx, node, key);
}

export function flushSync(callback) {
  return () => ReactDOM.flushSync(callback);
}
