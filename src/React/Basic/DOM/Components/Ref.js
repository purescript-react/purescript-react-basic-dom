import * as React from "react";

export function mkRef(toMaybe) {
  const Ref = function(_props) {
    this.state = { node: null };
    this.ref = React.createRef();
    return this;
  };

  Ref.prototype = Object.create(React.Component.prototype);

  Ref.displayName = "Ref";

  Ref.prototype.syncRef = function() {
    const selector = this.props.selector;
    const current = this.ref.current;
    const next =
      selector === null ? current : current && current.querySelector(selector);
    if (this.state.node !== next) {
      this.setState({ node: next });
    }
  };

  Ref.prototype.componentDidMount = function() {
    this.syncRef();
  };

  Ref.prototype.componentDidUpdate = function() {
    this.syncRef();
  };

  Ref.prototype.render = function() {
    return React.createElement(
      "react-basic-ref",
      { ref: this.ref },
      this.props.render(toMaybe(this.state.node))
    );
  };

  return Ref;
}