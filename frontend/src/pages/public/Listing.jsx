import { categoryLabel } from '../../categoryLabel';
import useResource from '../../useResource';
import LoadError from '../../components/LoadError';
import { usePortalData } from '../../usePortalData';
import { Link, NavLink, useParams, useSearchParams } from 'react-router-dom';

import PostCard from './PostCard';
import { useLikes } from './likes';
import { usePageTitle } from '../../components/usePageTitle';

const TABS = [['latest', 'Latest'], ['likes', 'Hot'], ['views', 'Most read']];

export default function Listing() {
  const { slug } = useParams();
  const [params, setParams] = useSearchParams();
  const q = params.get('q') || '';
  const { liked, toggle } = useLikes();
  const sort = TABS.find(([key]) => key === params.get('sort'))?.[0] ?? 'latest';
  const requestedPage = Number(params.get('page'));
  const page = Number.isSafeInteger(requestedPage) && requestedPage > 0 ? requestedPage : 1;
  const changeList = (nextSort, nextPage) => {
    const next = new URLSearchParams(params);
    if (nextSort === 'latest') next.delete('sort'); else next.set('sort', nextSort);
    if (nextPage === 1) next.delete('page'); else next.set('page', nextPage);
    setParams(next);
  };
  const setPage = (nextPage) => changeList(sort, nextPage);
  const { categories } = usePortalData();
  const cats = categories.data || [];
  const request = new URLSearchParams({ sort, page, search: q, category: slug || '', per_page: 12 });
  const { data, setData, loading, error, retry } = useResource('/posts?' + request);

  const cat = cats.find((c) => c.slug === slug);
  const title = q ? `Search results: "${q}"` : slug ? (categoryLabel(cat) || 'Category') : 'All posts';
  usePageTitle(title);

  const onLike = async (p) => {
    const count = await toggle(p.id);
    if (count === null) return;
    setData((d) => ({ ...d, data: d.data.map((x) => (x.id === p.id ? { ...x, likes_count: count } : x)) }));
  };

  if (error) return <main className="pub-main"><LoadError message={error} onRetry={retry} /></main>;
  return (
    <main className="pub-main">
      <div className="crumbs">
        <Link to="/">Home</Link><span>›</span>
        {slug ? <><Link to="/news">News</Link><span>›</span><b>{categoryLabel(cat)}</b></> : <b>{q ? 'Search' : 'News'}</b>}
      </div>

      <h1 className="page-title">{title}</h1>
      {cat?.description && <p className="page-sub">{cat.description}</p>}

      <div className="list-bar">
        <div className="tabs-pub">
          {TABS.map(([v, l]) => (
            <button key={v} className={sort === v ? 'active' : ''} aria-pressed={sort === v} onClick={() => changeList(v, 1)}>{l}</button>
          ))}
        </div>
        <span className="count" role="status">{data ? `${data.total} posts` : 'Loading…'}</span>
      </div>

      <div className="list-layout">
        <div>
          {loading || !data ? <div className="pub-empty">Loading...</div> : data.data.length === 0 ? (
            <div className="pub-empty">No posts found</div>
          ) : (
            <div className="grid-3">
              {data.data.map((p) => <PostCard key={p.id} post={p} liked={liked.includes(p.id)} onLike={onLike} />)}
            </div>
          )}

          {data && data.last_page > 1 && (
            <div className="pub-pager">
              <button aria-label="Previous page" disabled={page <= 1} onClick={() => setPage(page - 1)}>‹</button>
              {Array.from({ length: data.last_page }, (_, i) => i + 1).map((n) => (
                <button key={n} aria-current={n === page ? 'page' : undefined} className={n === page ? 'active' : ''} onClick={() => setPage(n)}>{n}</button>
              ))}
              <button aria-label="Next page" disabled={page >= data.last_page} onClick={() => setPage(page + 1)}>›</button>
            </div>
          )}
        </div>

        <aside>
          <div className="side-box">
            <h3 className="side-title">Categories</h3>
            <ul className="cat-list">
              <li><NavLink to="/news" end>All</NavLink></li>
              {cats.map((c) => (
                <li key={c.id}><NavLink to={`/category/${c.slug}`}>{categoryLabel(c)}<small>{c.posts_count}</small></NavLink></li>
              ))}
            </ul>
          </div>
        </aside>
      </div>
    </main>
  );
}
