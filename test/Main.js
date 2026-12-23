import { JSDOM } from "jsdom";
import { Writable } from "node:stream";
import * as React from "react";

export function startTransition(eff) {
  return () => {
    React.startTransition(() => {
      eff();
    });
  };
}

export function withJSDOM_(fn) {
  return async () => {
    const dom = new JSDOM(
      "<!doctype html><html><body><div id='root'></div><div id='portal'></div></body></html>",
      { url: "http://localhost/" }
    );
    const prev = {
      window: globalThis.window,
      document: globalThis.document,
      navigator: globalThis.navigator,
      HTMLElement: globalThis.HTMLElement,
      HTMLFormElement: globalThis.HTMLFormElement,
      Node: globalThis.Node,
      Element: globalThis.Element,
      Event: globalThis.Event,
      CustomEvent: globalThis.CustomEvent,
      FormData: globalThis.FormData,
      SubmitEvent: globalThis.SubmitEvent
    };
    globalThis.window = dom.window;
    globalThis.document = dom.window.document;
    Object.defineProperty(globalThis, "navigator", {
      value: dom.window.navigator,
      configurable: true
    });
    globalThis.HTMLElement = dom.window.HTMLElement;
    globalThis.HTMLFormElement = dom.window.HTMLFormElement;
    globalThis.Node = dom.window.Node;
    globalThis.Element = dom.window.Element;
    globalThis.Event = dom.window.Event;
    globalThis.CustomEvent = dom.window.CustomEvent;
    globalThis.FormData = dom.window.FormData;
    globalThis.SubmitEvent = dom.window.SubmitEvent;

    try {
      const root = dom.window.document.getElementById("root");
      const portal = dom.window.document.getElementById("portal");
      const res = await fn({ root, portal, document: dom.window.document })();
      await new Promise((r) => setTimeout(r, 10));
      return res;
    } finally {
      for (const [k, v] of Object.entries(prev)) {
        if (v === undefined) {
          delete globalThis[k];
        } else {
          Object.defineProperty(globalThis, k, {
            value: v,
            configurable: true,
            writable: true
          });
        }
      }
      dom.window.close();
    }
  };
}

export function innerHTML(el) {
  return () => el.innerHTML;
}

export function setInnerHTML(el) {
  return (html) => () => {
    el.innerHTML = html;
  };
}

export function readWebStream(stream) {
  return async () => {
    const reader = stream.getReader();
    const decoder = new TextDecoder();
    let result = "";
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      result += decoder.decode(value, { stream: true });
    }
    result += decoder.decode();
    return result;
  };
}

export function readNodeStream(stream) {
  return () =>
    new Promise((resolve, reject) => {
      let result = "";
      stream.setEncoding("utf8");
      stream.on("data", (chunk) => {
        result += chunk;
      });
      stream.on("end", () => resolve(result));
      stream.on("error", reject);
    });
}

export function collectPipeableStream(createStream) {
  return () =>
    new Promise((resolve, reject) => {
      let result = "";
      const writable = new Writable({
        write(chunk, _encoding, callback) {
          result += chunk.toString("utf8");
          callback();
        }
      });
      writable.on("finish", () => resolve(result));
      writable.on("error", reject);
      const pipeable = createStream({
        onShellReady: () => {
          pipeable.pipe(writable);
        },
        onShellError: (err) => reject(err),
        onError: (err) => reject(err)
      })();
    });
}

export function makeComponent(render) {
  return (props) => render(props)();
}

export function querySelector(root) {
  return (sel) => () => root.querySelector(sel);
}

export function getFormInputValue(form) {
  return (name) => () => form.elements.namedItem(name).value;
}

export function setFormInputValue(form) {
  return (name) => (val) => () => {
    form.elements.namedItem(name).value = val;
  };
}

export function formDataGet(fd) {
  return (key) => () => fd.get(key) ?? "";
}

export function clickSelector(root) {
  return (sel) => () => {
    root.querySelector(sel).click();
  };
}

export function dispatchCustomEvent(target) {
  return (eventType) => () => {
    target.dispatchEvent(new globalThis.Event(eventType));
  };
}

export function nodeTagName(node) {
  return node.tagName ? node.tagName.toLowerCase() : "";
}

export function createSuspendedTree() {
  let resolvePromise;
  const pending = new Promise((r) => {
    resolvePromise = r;
  });
  let resolved = false;
  function Inner() {
    if (!resolved) {
      throw pending;
    }
    return React.createElement("span", null, "Resumed!");
  }
  const tree = React.createElement(
    "div",
    null,
    React.createElement(
      React.Suspense,
      { fallback: React.createElement("em", null, "Loading...") },
      React.createElement(Inner)
    )
  );
  return {
    tree,
    resolve: () => {
      resolved = true;
      resolvePromise();
    }
  };
}

export function mkAbortController() {
  const controller = new AbortController();
  return {
    signal: controller.signal,
    abortAfter: (ms) => () => {
      setTimeout(() => controller.abort(), ms);
    }
  };
}

export function mkSyntheticEvent(obj) {
  return obj;
}

export function mkStatefulSyntheticEvent() {
  return {
    _defaultPrevented: false,
    _propagationStopped: false,
    preventDefault() {
      this._defaultPrevented = true;
    },
    isDefaultPrevented() {
      return this._defaultPrevented;
    },
    stopPropagation() {
      this._propagationStopped = true;
    },
    isPropagationStopped() {
      return this._propagationStopped;
    }
  };
}

export function dispatchCancelableEvent(root) {
  return (sel) => (eventType) => () => {
    const el = root.querySelector(sel);
    const ev = new window.Event(eventType, { bubbles: true, cancelable: true });
    el.dispatchEvent(ev);
    return ev.defaultPrevented;
  };
}

export const nanNumber = NaN;

export function dispatchInput(root) {
  return () => {
    root.querySelector("input").dispatchEvent(
      new window.InputEvent("input", {
        bubbles: true,
        inputType: "insertText",
        data: "a"
      })
    );
  };
}

export function dispatchPointerCapture(root) {
  return () => {
    const circle = root.querySelector("circle");
    for (const type of ["gotpointercapture", "lostpointercapture"]) {
      circle.dispatchEvent(new window.Event(type, { bubbles: true }));
    }
  };
}

export function layoutParent({ child, target }) {
  React.useLayoutEffect(() => {
    target.dispatchEvent(new window.Event("ping"));
  });
  return child;
}

// Simulate the server action metadata and decoded state supplied by a framework.
function save(state) {
  return state;
}
save.$$FORM_ACTION = () => ({ name: "save" });
save.$$IS_SIGNATURE_EQUAL = (id, count) => id === "save" && count === 0;
export const decodedFormState = ["submitted", "p/form", "save", 0];

export function actionStateView() {
  const [state] = React.useActionState(save, "initial", "/form");
  return React.createElement("p", null, state);
}
