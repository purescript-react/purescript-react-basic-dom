import * as ReactDOM from "react-dom";

export function formAction_(fn) {
  return (formData) => {
    fn(formData)();
  };
}

export function formActionPromise_(fn) {
  return (formData) => fn(formData)();
}

export function unsafeUseFormStatus_() {
  return ReactDOM.useFormStatus();
}

export function requestFormReset(form) {
  return () => {
    ReactDOM.requestFormReset(form);
  };
}
