import * as ReactDOM from "react-dom";

// React warns when given an empty options object for preconnect.
const withOptionalOptions = (hint) => (href, options) => () => {
  if (Object.keys(options).length === 0) {
    hint(href);
  } else {
    hint(href, options);
  }
};

export function prefetchDNS(href) {
  return () => {
    ReactDOM.prefetchDNS(href);
  };
}

export const preconnect_ = withOptionalOptions(ReactDOM.preconnect);

export function preload_(href, options) {
  return () => {
    ReactDOM.preload(href, options);
  };
}

export const preloadModule_ = withOptionalOptions(ReactDOM.preloadModule);

export function preinit_(href, options) {
  return () => {
    ReactDOM.preinit(href, options);
  };
}

export const preinitModule_ = withOptionalOptions(ReactDOM.preinitModule);
