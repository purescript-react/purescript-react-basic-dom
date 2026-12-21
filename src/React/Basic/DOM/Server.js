import * as ReactDOMServer from "react-dom/server";

export const renderToString = ReactDOMServer.renderToString;

export const renderToStringWithOptions_ = (jsx, options) =>
  ReactDOMServer.renderToString(jsx, options);

export const renderToStaticMarkup = ReactDOMServer.renderToStaticMarkup;

export const renderToStaticMarkupWithOptions_ = (jsx, options) =>
  ReactDOMServer.renderToStaticMarkup(jsx, options);

export const renderToReadableStream_ = (jsx, options) => () =>
  ReactDOMServer.renderToReadableStream(jsx, options);

export const renderToPipeableStream_ = (jsx, options) => () =>
  ReactDOMServer.renderToPipeableStream(jsx, options);

export const resume_ = (jsx, postponedState, options) => () =>
  ReactDOMServer.resume(jsx, postponedState, options);

export const resumeToPipeableStream_ = (jsx, postponedState, options) => () =>
  ReactDOMServer.resumeToPipeableStream(jsx, postponedState, options);

export const serializePostponedState = (postponed) => JSON.stringify(postponed);

export const parsePostponedState_ = (nothing) => (just) => (str) => {
  try {
    const parsed = JSON.parse(str);
    return parsed != null && typeof parsed === "object" ? just(parsed) : nothing;
  } catch {
    return nothing;
  }
};

export const pipe = (stream) => (writable) => () => stream.pipe(writable);

export const abort = (stream) => () => stream.abort();
