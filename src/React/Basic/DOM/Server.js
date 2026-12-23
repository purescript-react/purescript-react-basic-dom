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

const isRecord = (value) =>
  value !== null && typeof value === "object" && !Array.isArray(value);

// React owns the nested replay data. Check the fields used to start a resume
// without attempting to decode individual React fibers or resource entries.
function isPostponedState(state) {
  return (
    isRecord(state) &&
    Number.isInteger(state.nextSegmentId) &&
    state.nextSegmentId >= 0 &&
    Number.isInteger(state.progressiveChunkSize) &&
    isRecord(state.rootFormatContext) &&
    Number.isInteger(state.rootFormatContext.insertionMode) &&
    isRecord(state.resumableState) &&
    typeof state.resumableState.idPrefix === "string" &&
    Array.isArray(state.replayNodes) &&
    (state.replaySlots === null ||
      Number.isInteger(state.replaySlots) ||
      isRecord(state.replaySlots))
  );
}

export const parsePostponedState_ = (nothing) => (just) => (str) => {
  try {
    const parsed = JSON.parse(str);
    return isPostponedState(parsed) ? just(parsed) : nothing;
  } catch {
    return nothing;
  }
};

export const pipe = (stream) => (writable) => () => stream.pipe(writable);

export const abort = (stream) => () => stream.abort();
