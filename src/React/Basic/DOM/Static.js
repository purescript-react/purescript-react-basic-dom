import * as ReactDOMStatic from "react-dom/static";

export const prerender_ = (jsx, options) => () =>
  ReactDOMStatic.prerender(jsx, options);

export const prerenderToNodeStream_ = (jsx, options) => () =>
  ReactDOMStatic.prerenderToNodeStream(jsx, options);

export const resumeAndPrerender_ = (jsx, postponedState, options) => () =>
  ReactDOMStatic.resumeAndPrerender(jsx, postponedState, options);

export const resumeAndPrerenderToNodeStream_ =
  (jsx, postponedState, options) => () =>
    ReactDOMStatic.resumeAndPrerenderToNodeStream(jsx, postponedState, options);
