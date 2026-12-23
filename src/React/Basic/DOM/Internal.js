export function mergeStyles(styles) {
  return Object.assign.apply(null, [{}].concat(styles));
}

export function unsafeCreateDOMComponent_(createElement) {
  return (el) => {
    const flattenDataProp = (props) => {
      var data = null;
      if (props._data != null) {
        data = { _data: undefined };
        Object.entries(props._data).forEach(function (entry) {
          data["data-" + entry[0]] = entry[1];
        });
      }
      var aria = null;
      if (props._aria != null) {
        aria = { _aria: undefined };
        Object.entries(props._aria).forEach(function (entry) {
          aria["aria-" + entry[0]] = entry[1];
        });
      }
      if (data === null && aria === null) {
        return props;
      }
      return Object.assign({}, props, data, aria);
    };
    return () => {
      const c = (props) => createElement(el)(flattenDataProp(props));
      c.displayName = el;
      return c;
    };
  };
}

export function callbackRef_(fn) {
  return (node) => {
    fn(node)();
  };
}

export function callbackRefWithCleanup_(fn) {
  return (node) => {
    const cleanup = fn(node)();
    return () => {
      cleanup();
    };
  };
}
