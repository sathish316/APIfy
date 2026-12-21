// Globals provided by scripts outside the bundle (Mixpanel snippet in the
// layout) or set up by third-party code (Google Code Prettify).

export interface Mixpanel {
  track(event: string): void;
}

export interface CodePrettify {
  prettyPrint(whenDone?: () => void, root?: HTMLElement | Document): void;
}

declare global {
  interface Window {
    mixpanel?: Mixpanel;
    PR?: CodePrettify;
    jQuery: JQueryStatic;
    $: JQueryStatic;
  }
}

export function track(event: string): void {
  window.mixpanel?.track(event);
}
