import { useEffect, useEffectEvent } from 'react';

export default function useOverlay(ref, open, onClose) {
  const close = useEffectEvent(onClose);
  useEffect(() => {
    if (!open) return;
    const parent = ref.current;
    const previous = document.activeElement;
    const controls = () => Array.from(parent.querySelectorAll('a[href],button,input,textarea,select,[tabindex="0"]'))
      .filter((node) => !node.disabled && node.getClientRects().length > 0);
    (parent.querySelector('input:not([type="hidden"]):enabled, textarea:enabled, select:enabled') ?? controls()[0])?.focus({ preventScroll: true });
    const handle = (event) => {
      if (document.querySelector('.swal2-container:not(.swal2-toast-shown) .swal2-popup:not(.swal2-toast)')) return;
      if (event.key === 'Escape') {
        event.preventDefault();
        close();
      }
      if (event.key !== 'Tab') return;
      const items = controls();
      const first = items.at(0);
      const last = items.at(-1);
      if (document.activeElement === (event.shiftKey ? first : last) || !parent.contains(document.activeElement)) {
        event.preventDefault();
        (event.shiftKey ? last : first)?.focus();
      }
    };
    document.addEventListener('keydown', handle);
    return () => {
      document.removeEventListener('keydown', handle);
      previous?.focus({ preventScroll: true });
    };
  }, [ref, open]);
}
