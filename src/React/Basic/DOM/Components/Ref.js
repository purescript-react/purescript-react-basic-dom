import * as React from "react";

export function mkRef(toMaybe) {
  function Ref(props) {
    const [node, setNode] = React.useState(null);
    const ref = React.useRef(null);

    React.useLayoutEffect(() => {
      const current = ref.current;
      const next =
        props.selector === null
          ? current
          : current && current.querySelector(props.selector);
      setNode((prev) => (prev === next ? prev : next));
    });

    return React.createElement(
      "react-basic-ref",
      { ref },
      props.render(toMaybe(node))
    );
  }

  Ref.displayName = "Ref";
  return Ref;
}
