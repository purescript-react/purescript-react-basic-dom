import * as ReactDOM from "react-dom";

export function prefetchDNS(href) {
  return () => {
    ReactDOM.prefetchDNS(href);
  };
}

export function preconnect_(href, options) {
  return () => {
    if (options && Object.keys(options).length > 0) {
      ReactDOM.preconnect(href, options);
    } else {
      ReactDOM.preconnect(href);
    }
  };
}

export function preload_(href, options) {
  return () => {
    ReactDOM.preload(href, options);
  };
}

export function preloadModule_(href, options) {
  return () => {
    if (options && Object.keys(options).length > 0) {
      ReactDOM.preloadModule(href, options);
    } else {
      ReactDOM.preloadModule(href);
    }
  };
}

export function preinit_(href, options) {
  return () => {
    ReactDOM.preinit(href, options);
  };
}

export function preinitModule_(href, options) {
  return () => {
    if (options && Object.keys(options).length > 0) {
      ReactDOM.preinitModule(href, options);
    } else {
      ReactDOM.preinitModule(href);
    }
  };
}
