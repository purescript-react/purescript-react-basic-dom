import * as React from "react";

export function globalEvent_(props) {
  const { target, eventType, handler, options, child } = props;
  const { capture, once, passive } = options;

  React.useLayoutEffect(() => {
    if (!target) return;
    const listener = (e) => handler(e)();
    const opts = { capture, once, passive };
    target.addEventListener(eventType, listener, opts);
    return () => {
      target.removeEventListener(eventType, listener, opts);
    };
  }, [target, eventType, handler, capture, once, passive]);

  return child;
}

globalEvent_.displayName = "GlobalEvent";

export const unsafeWindowEventTarget =
  typeof window === "undefined" ? undefined : window;
