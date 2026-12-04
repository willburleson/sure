import { Controller } from "@hotwired/stimulus";

// Cards page "Add balance" form: choosing "Other…" shows the program name and
// points/cash fields (disabled, so not submitted, otherwise).
export default class extends Controller {
  static targets = ["select", "custom"];

  connect() {
    this.toggle();
  }

  toggle() {
    const other = this.selectTarget.value === "other";
    this.customTarget.style.display = other ? "" : "none";
    this.customTarget.querySelectorAll("input, select").forEach((field) => {
      field.disabled = !other;
      if (field.tagName === "INPUT") field.required = other;
    });
  }
}
