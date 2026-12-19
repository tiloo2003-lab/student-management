import { createContext, useContext, useEffect, useId } from 'react';

export const ChangesContext = createContext(null);
export const useConfirmLeave = () => useContext(ChangesContext).confirmLeave;

export function useUnsavedChanges(dirty) {
  const { setEntries } = useContext(ChangesContext);
  const id = useId();
  useEffect(() => {
    if (!dirty) return;
    setEntries((entries) => ({ ...entries, [id]: true }));
    return () => setEntries((entries) => {
      const next = { ...entries };
      delete next[id];
      return next;
    });
  }, [dirty, id, setEntries]);
}
