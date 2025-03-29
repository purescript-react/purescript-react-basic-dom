export {
  createRoot as createRootFn,
  hydrateRoot as hydrateRootFn
} from "react-dom/client";

export const renderRootFn = (root, children) => root.render(children);

export const unmountRootFn = (root) => root.unmount(root);
