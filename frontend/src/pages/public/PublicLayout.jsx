import { categoryLabel } from '../../categoryLabel';
import AccountMenu from '../../components/AccountMenu';
import { usePortalData } from '../../usePortalData';
import LoadError from '../../components/LoadError';
import Icon from '../../components/Icon';
import { useEffect, useState } from 'react';
import { Link, NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom';

import { useAuth } from '../../useAuth';

const today = () => {
  const d = new Date();
  const days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  return `${days[d.getDay()]}, ${String(d.getDate()).padStart(2, '0')}/${String(d.getMonth() + 1).padStart(2, '0')}/${d.getFullYear()}`;
};

export default function PublicLayout() {
  const { user } = useAuth();
  const nav = useNavigate();
  const { pathname, search: query } = useLocation();
  const { categories } = usePortalData();
  const cats = categories.data || [];
  const queryText = new URLSearchParams(query).get('q') ?? '';
  const [menuPath, setMenuPath] = useState(null);
  const menu = menuPath === pathname;
  const [year] = useState(() => new Date().getFullYear());
  const [top, setTop] = useState(false);

  useEffect(() => {
    window.scrollTo(0, 0);
  }, [pathname, query]);

  useEffect(() => {
    const onScroll = () => setTop(window.scrollY > 500);
    window.addEventListener('scroll', onScroll, { passive: true });
    return () => window.removeEventListener('scroll', onScroll);
  }, []);

  const search = (e) => {
    e.preventDefault();
    const text = new FormData(e.currentTarget).get('q').trim();
    if (text) {
      setMenuPath(null);
      nav(`/search?q=${encodeURIComponent(text)}`);
    }
  };

  return (
    <div className="pub">
      <div className="pub-top">
        <div className="in">
          <span>{today()}</span>
          <span className="pub-top-right">Hotline: 0236 123 4567 · contact@school.edu</span>
        </div>
      </div>

      <div className="pub-account">
        <div className="in">
          <Link to="/workspace" className="portal-workspace"><Icon name="grid" width="17" height="17" /> Workspace <Icon name="arrow" width="16" height="16" /></Link>
          <AccountMenu />
        </div>
      </div>

      <header className="pub-head">
        <div className="in">
          <Link to="/" className="pub-logo"><i><Icon name="school" /></i><span>Student Management<small>School information portal</small></span></Link>

          <nav onClick={(event) => { if (event.target.closest('a')) setMenuPath(null); }} className={`pub-nav ${menu ? 'open' : ''}`}>
            <NavLink to="/" end>Home</NavLink>
            <NavLink to="/news">News</NavLink>
            <NavLink to="/category/announcements">School news</NavLink>
            <NavLink to="/about">About</NavLink>
            <NavLink to="/contact">Contact</NavLink>
          </nav>

          <form className="pub-search" onSubmit={search}>
            <input key={pathname + query} name="q" type="search" defaultValue={queryText} placeholder="Search posts..." aria-label="Search" />
            <button aria-label="Search"><Icon name="search" /></button>
          </form>
          <button className="pub-burger" onClick={() => setMenuPath(menu ? null : pathname)} aria-expanded={menu} aria-label="Menu"><Icon name="menu" /></button>
        </div>
        {cats.length > 0 && (
          <div className="pub-cats">
            <div className="in">
              {cats.slice(0, 12).map((c) => (
                <NavLink key={c.id} to={`/category/${c.slug}`}>{categoryLabel(c)}</NavLink>
              ))}
            </div>
          </div>
        )}
      </header>

      {user.is_demo && <div className="demo-banner">Demo account: explore, like and comment. Changes are saved.</div>}
      {categories.error && <LoadError message="Categories could not be loaded." onRetry={categories.retry} />}
      <Outlet />

      <footer className="pub-foot">
        <div className="in grid">
          <div>
            <div className="pub-logo light"><i><Icon name="school" /></i><span>Student Management</span></div>
            <p>The official portal: news, announcements, activities and services for students and teachers.</p>
          </div>
          <div>
            <h4>Quick links</h4>
            <Link to="/news">All posts</Link>
            <Link to="/category/announcements">School news</Link>
            <Link to="/about">About</Link>
            <Link to="/contact">Contact</Link>
          </div>
          <div>
            <h4>Categories</h4>
            {cats.slice(0, 5).map((c) => <Link key={c.id} to={`/category/${c.slug}`}>{categoryLabel(c)}</Link>)}
          </div>
          <div>
            <h4>Contact</h4>
            <span>123 Le Loi Street, District 1, Ho Chi Minh City</span>
            <span>Phone: 0236 123 4567</span>
            <span>Email: contact@school.edu</span>
            <span>Mon – Fri: 7:30 – 17:00</span>
          </div>
        </div>
        <div className="pub-copy">© {year} Student Management. All rights reserved.</div>
      </footer>

      {top && <button className="pub-totop" onClick={() => window.scrollTo({ top: 0, behavior: 'smooth' })} aria-label="Back to top">↑</button>}
    </div>
  );
}
