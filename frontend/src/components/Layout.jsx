import { useEffect, useRef, useState } from 'react';
import { Link, NavLink, Outlet, useLocation } from 'react-router-dom';
import { useAuth } from '../useAuth';
import { roleLabel } from '../utils';
import AccountMenu from './AccountMenu';
import Icon from './Icon';
import useOverlay from '../useOverlay';

const menus = {
  admin: [
    ['People', [['/admin/students', 'Students', 'people'], ['/admin/teachers', 'Teachers', 'teacher']]],
    ['Academics', [
      ['/admin/departments', 'Departments', 'building'], ['/admin/classes', 'Classes', 'layers'],
      ['/admin/subjects', 'Subjects', 'book'], ['/admin/semesters', 'Semesters', 'calendar'],
      ['/admin/courses', 'Course sections', 'checklist'], ['/admin/reports', 'Academic reports', 'chart'],
    ]],
    ['Operations', [['/admin/activity', 'Activity log', 'clipboard']]],
    ['Content', [
      ['/admin/posts', 'Posts', 'news'], ['/admin/categories', 'Categories', 'grid'],
      ['/admin/comments', 'Comments', 'message'], ['/admin/messages', 'Contact messages', 'mail'],
    ]],
  ],
  teacher: [['Teaching', [
    ['/teacher/courses', 'My course sections', 'book'], ['/teacher/classes', 'My homeroom classes', 'people'],
  ]]],
  student: [['Learning', [
    ['/student/registration', 'Course registration', 'checklist'], ['/student/courses', 'My course sections', 'book'],
    ['/student/grades', 'Grades', 'chart'], ['/student/attendance', 'Attendance', 'clipboard'],
  ]]],
};
const general = ['Overview', [['/workspace', 'Workspace', 'grid'], ['/announcements', 'Notifications', 'bell']]];

export default function Layout() {
  const { user } = useAuth();
  const { pathname } = useLocation();
  const [open, setOpen] = useState(false);
  const sidebar = useRef(null);
  const groups = [general, ...menus[user.role]];
  const current = groups.flatMap(([, items]) => items).find(([url]) => pathname === url || pathname.startsWith(url + '/'));
  const close = () => setOpen(false);
  useOverlay(sidebar, open, close);
  useEffect(() => {
    const mobile = window.matchMedia('(max-width: 900px)');
    mobile.addEventListener('change', close);
    return () => mobile.removeEventListener('change', close);
  }, []);
  useEffect(() => { window.scrollTo(0, 0); }, [pathname]);

  return (
    <div className="app">
      {open && <div className="backdrop show" onClick={close} />}
      <aside ref={sidebar} id="workspace-nav" className={`sidebar ${open ? 'open' : ''}`}
        role={open ? 'dialog' : undefined} aria-modal={open || undefined} aria-label="Workspace navigation">
        <div className="sidebar-head">
          <Link className="brand" to="/workspace" onClick={close}>
            <span className="logo"><Icon name="school" width="27" height="27" /></span>
            <span>Student<br />Management</span>
          </Link>
          <button className="icon-btn drawer-close" aria-label="Close menu" onClick={close}><Icon name="close" /></button>
        </div>
        <nav className="nav" aria-label="Main">
          {groups.map(([group, items]) => (
            <div key={group}>
              <div className="nav-title">{group}</div>
              {items.map(([to, label, icon]) => (
                <NavLink key={to} to={to} onClick={close}>
                  <Icon name={icon} width="19" height="19" />{label}
                </NavLink>
              ))}
            </div>
          ))}
        </nav>
        <div className="sidebar-foot">
          <NavLink to="/profile" onClick={close}><Icon name="user" width="19" height="19" /> My account</NavLink>
        </div>
      </aside>
      <div className="main" inert={open}>
        <header className="topbar">
          <div className="left">
            <button className="icon-btn workspace-menu" onClick={() => setOpen(true)} aria-controls="workspace-nav"
              aria-label="Open menu" aria-expanded={open}><Icon name="menu" /></button>
            <span className="role-crumb">{roleLabel[user.role]} <Icon name="right" width="15" height="15" /></span>
            <span className="current-crumb">{current?.[1] || 'My account'}</span>
          </div>
          <div className="topbar-tools">
            <Link to="/" className="portal-link" aria-label="Campus news"><Icon name="news" width="18" height="18" /><span>Campus news</span></Link>
            <Link to="/announcements" className="icon-btn" aria-label="Your notifications"><Icon name="bell" /></Link>
            <AccountMenu />
          </div>
        </header>
        <main className="content">
          {user.is_demo && <div className="demo-banner"><Icon name="info" width="16" height="16" /> Demo account · Changes are saved</div>}
          <Outlet />
        </main>
      </div>
    </div>
  );
}
