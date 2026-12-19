import { categoryLabel } from '../../categoryLabel';
import LoadError from '../../components/LoadError';
import { useUnsavedChanges } from '../../useUnsavedChanges';
import { useCallback, useState } from 'react';
import useResource from '../../useResource';
import SearchField from '../../components/SearchField';
import { Link } from 'react-router-dom';
import api, { errMsg, fieldErrors } from '../../api';
import { Loading, Modal, Pager } from '../../components/ui';
import { notify as toast, confirmDelete, confirmDialog } from '../../notify';
import { fmtDate } from '../../utils';

const empty = { title: '', description: '', content: '', category_id: '' };

export default function AdminPosts() {
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState('');
  const [query, setQuery] = useState('');
  const [modal, setModal] = useState(null);
  const [form, setForm] = useState(empty);
  const [file, setFile] = useState(null);
  const [preview, setPreview] = useState(null);
  const [removeImage, setRemoveImage] = useState(false);
  const [errors, setErrors] = useState({});
  const [saving, setSaving] = useState(false);
  const params = new URLSearchParams({ page, search: query, per_page: 10 });
  const { data, error: loadError, retry } = useResource('/manage/posts?' + params);
  const categories = useResource('/manage/categories?all=1');
  const cats = categories.data?.data ?? [];
  const [originalForm, setOriginalForm] = useState('');
  const dirty = !!modal && (JSON.stringify(form) !== originalForm || !!file || removeImage);
  useUnsavedChanges(dirty);
  const closeForm = async () => { if (!saving && (!dirty || await confirmDialog({ title: 'Discard changes?', text: 'Your post has not been saved.', confirmText: 'Discard', danger: true }))) setModal(null); };

  const open = useCallback(async (item) => {
    setErrors({});
    setFile(null);
    setRemoveImage(false);
    if (!item) {
      setForm(empty);
      setOriginalForm(JSON.stringify(empty));
      setPreview(null);
      setModal({ item: null });
      return;
    }
    try {
      const { data: full } = await api.get(`/manage/posts/${item.id}`);
      setForm({ title: full.title, description: full.description, content: full.content || '', category_id: full.category_id || '' });
      setOriginalForm(JSON.stringify({ title: full.title, description: full.description, content: full.content || '', category_id: full.category_id || '' }));
      setPreview(full.image_url);
      setModal({ item: full });
    } catch (e) { toast(errMsg(e), 'bad'); }
  }, []);

  const pickFile = (f) => {
    setFile(f);
    setRemoveImage(false);
    if (f) setPreview(URL.createObjectURL(f));
  };

  const save = async (e) => {
    e.preventDefault();
    if (saving) return;
    setSaving(true);
    setErrors({});
    const fd = new FormData();
    fd.append('title', form.title);
    fd.append('description', form.description);
    fd.append('content', form.content);
    if (form.category_id) fd.append('category_id', form.category_id);
    if (file) fd.append('image', file);
    if (removeImage) fd.append('remove_image', '1');
    try {
      if (modal.item) await api.post(`/manage/posts/${modal.item.id}`, fd);
      else await api.post('/manage/posts', fd);
      toast('Post saved');
      setModal(null);
      retry();
    } catch (err) {
      setErrors(fieldErrors(err));
      if (!err.response?.data?.errors) toast(errMsg(err), 'bad');
    } finally {
      setSaving(false);
    }
  };

  const remove = async (p) => {
    if (!(await confirmDelete('The post and its cover image will be deleted.'))) return;
    try {
      await api.delete(`/manage/posts/${p.id}`);
      toast('Deleted successfully');
      if (data.data.length === 1 && page > 1) setPage(page - 1); else retry();
    } catch (e) { toast(errMsg(e), 'bad'); }
  };

  return (
    <>
      <div className="page-head">
        <div>
          <h1>Posts</h1>
          <div className="sub">{data ? `${data.total} posts` : ''}</div>
        </div>
        <button className="btn primary" onClick={() => open(null)}>＋ New post</button>
      </div>

      {loadError && <LoadError message={loadError} onRetry={retry} />}
      {categories.error && <LoadError message={categories.error} onRetry={categories.retry} />}
      <div className="card">
        <form className="list-tools" onSubmit={(e) => { e.preventDefault(); setPage(1); setQuery(search); }}>
          <SearchField label="Search by title" value={search} onChange={setSearch} />
          <button className="btn" type="submit">Search</button>
        </form>
        <div className="table-wrap responsive-table">
          <table>
            <thead><tr><th>Image</th><th>Title</th><th>Category</th><th>Author</th><th>Likes</th><th>Views</th><th>Published</th><th /></tr></thead>
            <tbody>
              {loadError ? null : !data ? <tr><td colSpan={8}><Loading /></td></tr>
                : data.data.length === 0 ? <tr><td colSpan={8} className="empty">No posts yet</td></tr>
                : data.data.map((p) => (
                  <tr key={p.id}>
                    <td data-label="Image">{p.image_url ? <img className="thumb" src={p.image_url} alt="" loading="lazy" /> : '—'}</td>
                    <td data-label="Title"><Link to={`/posts/${p.id}`}>{p.title}</Link></td>
                    <td data-label="Category">{categoryLabel(p.category) || '—'}</td>
                    <td data-label="Author">{p.author?.name}</td>
                    <td data-label="Likes"><b>{p.likes_count}</b></td>
                    <td data-label="Views">{p.views_count}</td>
                    <td data-label="Published">{fmtDate(p.created_at)}</td>
                    <td className="actions">
                      <button className="btn sm" onClick={() => open(p)}>Edit</button>
                      <button className="btn sm danger" onClick={() => remove(p)}>Delete</button>
                    </td>
                  </tr>
                ))}
            </tbody>
          </table>
        </div>
        <Pager meta={data} onPage={setPage} />
      </div>

      {modal && (
        <Modal title={modal.item ? 'Edit post' : 'New post'} onClose={closeForm}
          footer={<>
            <button className="btn" onClick={closeForm}>Cancel</button>
            <button className="btn primary" form="post-form" disabled={saving}>{saving ? 'Saving...' : 'Save'}</button>
          </>}>
          <form id="post-form" onSubmit={save}>
            <label className="field"><span>Title *</span>
              <input value={form.title} onChange={(e) => setForm({ ...form, title: e.target.value })} required />
              {errors.title && <div className="err">{errors.title[0]}</div>}
            </label>
            <label className="field"><span>Category</span>
              <select value={form.category_id} onChange={(e) => setForm({ ...form, category_id: e.target.value })}>
                <option value="">— None —</option>
                {cats.map((c) => <option key={c.id} value={c.id}>{categoryLabel(c)}</option>)}
              </select>
              {errors.category_id && <div className="err">{errors.category_id[0]}</div>}
            </label>
            <label className="field"><span>Short description *</span>
              <textarea rows={2} value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} required maxLength={500} />
              {errors.description && <div className="err">{errors.description[0]}</div>}
            </label>
            <label className="field"><span>Content</span>
              <textarea rows={7} value={form.content} onChange={(e) => setForm({ ...form, content: e.target.value })} />
            </label>
            <div className="field">
              <span>Cover image</span>
              {preview && !removeImage && <img className="img-preview" src={preview} alt="" />}
              <input type="file" accept="image/*" onChange={(e) => pickFile(e.target.files[0] || null)} />
              {errors.image && <div className="err">{errors.image[0]}</div>}
              {modal.item?.image && !file && (
                <label style={{ display: 'flex', gap: 8, alignItems: 'center', marginTop: 8, fontWeight: 400 }}>
                  <input type="checkbox" checked={removeImage} onChange={(e) => setRemoveImage(e.target.checked)} /> Remove current image
                </label>
              )}
            </div>
          </form>
        </Modal>
      )}
    </>
  );
}
