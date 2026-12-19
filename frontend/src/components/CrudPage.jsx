import { useEffect, useState } from 'react';
import api, { errMsg, fieldErrors } from '../api';
import { get } from '../utils';
import useResource from '../useResource';
import SearchField from './SearchField';
import Icon from './Icon';
import { Modal, Pager, Loading } from './ui';
import { notify as toast, confirmDelete, confirmDialog } from '../notify';
import LoadError from './LoadError';
import { useUnsavedChanges } from '../useUnsavedChanges';

const optionCache = new Map();

const loadOptions = (endpoint) => {
  if (!optionCache.has(endpoint)) {
    const p = api.get(`/${endpoint}`, { params: { all: 1 } })
      .then((r) => r.data.data)
      .catch((e) => { optionCache.delete(endpoint); throw e; });
    optionCache.set(endpoint, p);
  }
  return optionCache.get(endpoint);
};

export default function CrudPage({ title, entity, endpoint, columns, fields, filters = [], rowActions, defaults = {}, perPage = 10 }) {
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState('');
  const [query, setQuery] = useState('');
  const [filterVals, setFilterVals] = useState({});
  const [filtersOpen, setFiltersOpen] = useState(false);
  const [optionError, setOptionError] = useState(false);
  const [optionVersion, setOptionVersion] = useState(0);
  const [options, setOptions] = useState({});
  const [modal, setModal] = useState(null);
  const [form, setForm] = useState({});
  const [errors, setErrors] = useState({});
  const [saving, setSaving] = useState(false);
  const activeFilters = Object.entries(filterVals).filter(([, value]) => value);
  const params = new URLSearchParams({ page, search: query, per_page: perPage, ...Object.fromEntries(activeFilters) });
  const { data: meta, loading, error: loadError, retry: reload } = useResource(`/${endpoint}?${params}`);
  const rows = meta?.data ?? [];
  const [originalForm, setOriginalForm] = useState('');
  const dirty = !!modal && JSON.stringify(form) !== originalForm;
  useUnsavedChanges(dirty);
  const closeForm = async () => {
    if (saving) return;
    if (!dirty || await confirmDialog({ title: 'Discard changes?', text: 'Your changes have not been saved.', confirmText: 'Discard', danger: true })) setModal(null);
  };
  const optionEndpoints = [...new Set([...fields, ...filters].map((f) => f.optionsFrom?.endpoint).filter(Boolean))].join(',');
  useEffect(() => {
    let alive = true;
    for (const ep of optionEndpoints.split(',').filter(Boolean)) {
      loadOptions(ep).then((list) => {
        if (alive) setOptions((o) => ({ ...o, [ep]: list }));
      }).catch(() => { if (alive) setOptionError(true); });
    }
    return () => { alive = false; };
  }, [optionEndpoints, optionVersion]);

  useEffect(() => {
    if (query === search.trim()) return;
    const timer = setTimeout(() => { setQuery(search.trim()); setPage(1); }, 300);
    return () => clearTimeout(timer);
  }, [search, query]);

  const reset = () => {
    setFilterVals({});
    setSearch('');
    setQuery('');
    setPage(1);
  };

  const optsFor = (f) => {
    if (f.options) return f.options;
    const source = f.optionsFrom;
    const valueOf = source.value || ((r) => r.id);
    const mapped = (options[source.endpoint] || []).filter(r => !source.filter || source.filter(r)).map((r) => ({ value: valueOf(r), label: source.label(r) }));
    if (!source.unique) return mapped;
    return [...new Map(mapped.map((o) => [o.value, o])).values()].sort((a, b) => String(b.value).localeCompare(String(a.value)));
  };

  const openForm = (item) => {
    const init = {};
    fields.forEach((f) => {
      init[f.name] = item ? (f.type === 'password' ? '' : item[f.name] ?? '') : defaults[f.name] ?? (f.type === 'checkbox' ? false : '');
    });
    setForm(init);
    setOriginalForm(JSON.stringify(init));
    setErrors({});
    setModal({ item });
  };

  const save = async (e) => {
    e.preventDefault();
    if (saving) return;
    setSaving(true);
    setErrors({});
    const payload = { ...form };
    fields.forEach((f) => { if (payload[f.name] === '') payload[f.name] = null; });
    if (modal.item && payload.password === null) delete payload.password;
    try {
      if (modal.item) await api.put(`/${endpoint}/${modal.item.id}`, payload);
      else await api.post(`/${endpoint}`, payload);
      optionCache.delete(endpoint);
      toast(modal.item ? 'Updated successfully' : 'Created successfully');
      setModal(null);
      reload();
    } catch (err) {
      setErrors(fieldErrors(err));
      if (!err.response?.data?.errors) toast(errMsg(err), 'bad');
    } finally {
      setSaving(false);
    }
  };

  const remove = async (row) => {
    if (!(await confirmDelete(`Delete ${row.name || row.code || row.title || 'this ' + entity}? This cannot be undone.`))) return;
    try {
      await api.delete(`/${endpoint}/${row.id}`);
      optionCache.delete(endpoint);
      toast('Deleted successfully');
      if (rows.length === 1 && page > 1) setPage(page - 1); else reload();
    } catch (err) {
      toast(errMsg(err), 'bad');
    }
  };

  return (
    <>
      <div className="page-head">
        <div>
          <h1>{title}</h1>
          <div className="sub" role="status">{meta ? `${meta.total} ${meta.total === 1 ? 'record' : 'records'}${query || activeFilters.length ? ' found' : ''}` : ' '}</div>
        </div>
        <button className="btn primary" onClick={() => openForm(null)}><Icon name="add" width="18" height="18" /> Add {entity}</button>
      </div>

      {optionError && <LoadError message="Some dropdown choices could not be loaded." onRetry={() => {
        setOptionError(false);
        setOptionVersion((v) => v + 1);
      }} />}
      <div className="card records">
        <form className="list-tools" role="search" onSubmit={(e) => { e.preventDefault(); setPage(1); setQuery(search.trim()); }}>
          <SearchField label={`Search ${title.toLowerCase()}`} value={search} onChange={setSearch} />
          {filters.length > 0 && <button type="button" className="btn" aria-expanded={filtersOpen} aria-controls="record-filters"
            onClick={() => setFiltersOpen(!filtersOpen)}>
            <Icon name="filter" width="18" height="18" /> Filters {activeFilters.length > 0 && `(${activeFilters.length})`}
          </button>}
          {(search || activeFilters.length > 0) && <button type="button" className="btn reset-btn" onClick={reset}>Clear all</button>}
        </form>
        {filters.length > 0 && <div className="record-filters" id="record-filters" hidden={!filtersOpen}>
          {filters.map((f) => <label key={f.name}>{f.label}
            <select value={filterVals[f.name] || ''}
              onChange={(e) => { setPage(1); setFilterVals({ ...filterVals, [f.name]: e.target.value }); }}>
              <option value="">All</option>
              {optsFor(f).map((o) => <option key={o.value} value={o.value}>{o.label}</option>)}
            </select>
          </label>)}
        </div>}
        {loadError ? <LoadError message={loadError} onRetry={reload} /> :
        <div className="table-wrap responsive-table" aria-busy={loading}>
          <table>
            <thead>
              <tr>{columns.map((c) => <th key={c.key}>{c.label}</th>)}<th className="actions-head">Actions</th></tr>
            </thead>
            <tbody>
              {loading && rows.length === 0 ? (
                <tr><td colSpan={columns.length + 1}><Loading /></td></tr>
              ) : rows.length === 0 ? (
                <tr><td colSpan={columns.length + 1} className="empty">
                  {search || activeFilters.length ? <>No matches found. <button className="btn sm" onClick={reset}>Clear filters</button></> : `No ${title.toLowerCase()} yet.`}
                </td></tr>
              ) : rows.map((row) => (
                <tr key={row.id}>
                  {columns.map((c) => (
                    <td key={c.key} data-label={c.label}><div>{c.render ? c.render(row) : (get(row, c.key) ?? '—')}</div></td>
                  ))}
                  <td className="actions">
                    {rowActions?.(row)}
                    <button className="btn sm" aria-label={`Edit ${row.name || row.code || entity}`} onClick={() => openForm(row)}><Icon name="edit" width="15" height="15" />Edit</button>
                    <button className="btn sm danger" title="Delete" aria-label={`Delete ${row.name || row.code || entity}`} onClick={() => remove(row)}><Icon name="trash" width="15" height="15" /></button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>}
        <Pager meta={meta} onPage={(next) => { setPage(next); window.scrollTo(0, 0); }} />
      </div>

      {modal && (
        <Modal title={`${modal.item ? 'Edit' : 'Add'} ${entity}`} onClose={closeForm}
          footer={<>
            <button className="btn" onClick={closeForm}>Cancel</button>
            <button className="btn primary" form="crud-form" disabled={saving}>{saving ? 'Saving...' : 'Save'}</button>
          </>}>
          <form id="crud-form" onSubmit={save} className="form-grid">
            {fields.map((f) => {
              const val = form[f.name];
              const set = (v) => setForm({ ...form, [f.name]: v });
              const req = f.required && !(f.type === 'password' && modal.item);
              return (
                <label key={f.name} className={`field ${f.full ? 'full' : ''}`}>
                  <span>{f.label}{req && ' *'}</span>
                  {f.type === 'textarea' ? (
                    <textarea rows={3} value={val ?? ''} onChange={(e) => set(e.target.value)} />
                  ) : f.type === 'checkbox' ? (
                    <input type="checkbox" checked={!!val} onChange={(e) => set(e.target.checked)} />
                  ) : f.type === 'select' || f.options || f.optionsFrom ? (
                    <select value={val ?? ''} onChange={(e) => set(e.target.value)} required={req}>
                      <option value="">— Select —</option>
                      {optsFor(f).map((o) => <option key={o.value} value={o.value}>{o.label}</option>)}
                    </select>
                  ) : (
                    <input type={f.type || 'text'} value={val ?? ''} required={req}
                      minLength={f.type === 'password' ? 8 : undefined} autoComplete={f.type === 'password' ? 'new-password' : undefined}
                      placeholder={f.type === 'password' ? (modal.item ? 'Leave blank to keep unchanged' : '') : f.placeholder}
                      onChange={(e) => set(e.target.value)} />
                  )}
                  {f.type === 'password' && <small className="sub">Use 8 or more characters with letters and numbers.</small>}
                  {errors[f.name] && <div className="err" role="alert">{errors[f.name][0]}</div>}
                </label>
              );
            })}
          </form>
        </Modal>
      )}
    </>
  );
}
