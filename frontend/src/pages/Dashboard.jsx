import { useState } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../useAuth';
import useResource from '../useResource';
import { dayLabel, fmtDate, genderLabel, targetLabel } from '../utils';
import LoadError from '../components/LoadError';
import { Loading } from '../components/ui';
import Metric from '../components/Metric';
import Icon from '../components/Icon';
import Campus from '../components/Campus';

const actions = {
  admin: [['/admin/students', 'Manage students', 'people'], ['/admin/reports', 'Academic reports', 'chart']],
  teacher: [['/teacher/courses', 'Attendance & grades', 'clipboard'], ['/teacher/classes', 'My classes', 'people']],
  student: [['/student/registration', 'Register for courses', 'add'], ['/student/grades', 'My grades', 'chart']],
};

const metrics = {
  admin: [
    ['students', 'Students', 'people', '/admin/students'], ['teachers', 'Teachers', 'teacher', '/admin/teachers'],
    ['classes', 'Classes', 'layers', '/admin/classes'], ['courses', 'Course sections', 'book', '/admin/courses'],
  ],
  teacher: [
    ['current_courses', 'Current sections', 'calendar', '/teacher/courses?term=current'], ['students', 'Students taught', 'people', '/teacher/courses'],
    ['courses', 'All sections', 'book', '/teacher/courses'], ['homeroom_classes', 'Homeroom classes', 'teacher', '/teacher/classes'],
  ],
  student: [
    ['courses', 'Course sections', 'book', '/student/courses'], ['credits', 'Credits earned', 'medal', '/student/grades'],
    ['gpa', 'Average score', 'chart', '/student/grades'], ['attendance_rate', 'Attendance (marked sessions)', 'clipboard', '/student/attendance'],
  ],
};

function Notices({ items }) {
  return <section className="card panel notices">
    <div className="panel-head"><h2>Notifications</h2><Link to="/announcements">View all <Icon name="right" /></Link></div>
    {!items.length && <p className="sub">No notifications yet.</p>}
    {items.map((a) => <details key={a.id}>
      <summary>
        <span className="notice-icon"><Icon name={a.target_role === 'all' ? 'bell' : 'mail'} width="18" height="18" /></span>
        <span>{a.title}<small>{fmtDate(a.created_at)} · {targetLabel[a.target_role]}</small></span>
        <Icon name="down" width="16" height="16" />
      </summary>
      <p>{a.content}</p>
    </details>)}
  </section>;
}

function Schedule({ courses, teacher }) {
  const [filter, setFilter] = useState('all');
  const sorted = [...courses].sort((a, b) => (a.day_of_week || 9) - (b.day_of_week || 9) || a.start_period - b.start_period);
  const days = [...new Set(sorted.map((c) => c.day_of_week).filter(Boolean))];
  const visible = sorted.filter((c) => filter === 'all' || c.day_of_week === filter);
  return <section className="card panel schedule">
    <div className="panel-head">
      <h2>{teacher ? 'Teaching schedule' : 'Weekly schedule'}</h2>
      <Link to={teacher ? '/teacher/courses' : '/student/courses'}>All sections <Icon name="right" /></Link>
    </div>
    {days.length > 1 && <div className="segmented" role="group" aria-label="Filter schedule by day">
      {['all', ...days].map((day) => <button key={day} aria-pressed={filter === day} onClick={() => setFilter(day)}>
        {day === 'all' ? 'All days' : dayLabel(day)}
      </button>)}
    </div>}
    {!courses.length && <p className="sub">{teacher ? 'No sections assigned this semester.' : 'No courses registered this semester.'}</p>}
    {visible.map((c) => <div className="lesson" key={c.id}>
      <div className="lesson-day">{dayLabel(c.day_of_week)}<small>{c.start_period ? `P${c.start_period}–${c.end_period}` : 'TBD'}</small></div>
      <div className="lesson-copy">
        <h3>{teacher ? <Link to={`/teacher/courses/${c.id}`}>{c.subject.name}</Link> : c.subject.name}</h3>
        <div className="sub">{[c.code, c.room && 'Room ' + c.room, teacher ? c.enrollments_count + ' students' : c.teacher?.user?.name].filter(Boolean).join(' · ')}</div>
      </div>
      {teacher && <Link to={`/teacher/courses/${c.id}?tab=attendance`} className="btn sm" aria-label={`Attendance for ${c.code}`}>Attendance</Link>}
    </div>)}
  </section>;
}

function Departments({ rows }) {
  const max = Math.max(1, ...rows.map((r) => r.total));
  return <section className="card panel">
    <div className="panel-head"><h2>Students by department</h2><Link to="/admin/departments">View all <Icon name="right" /></Link></div>
    {rows.length > 0 && <div className="dashboard-codes">Top {rows.length} by enrollment · All cohorts</div>}
    {!rows.length && <p className="sub">No students yet.</p>}
    {rows.map(({label, total}) => <div className="department-row" key={label}>
      <span title={label}>{label}</span><div className="bar"><i style={{ width: total / max * 100 + '%' }} /></div><b>{total}</b>
    </div>)}
  </section>;
}

const gradeColors = { A: '#235bd9', B: '#1c9c8d', C: '#81aaff', D: '#f0a843', F: '#dc6074' };
function Distribution({ rows }) {
  const total = rows.reduce((sum, row) => sum + Number(row.total), 0);
  const slices = rows.map((row, idx) => {
    const start = rows.slice(0, idx).reduce((sum, r) => sum + Number(r.total), 0);
    return `${gradeColors[row.label]} ${100 * start / total}% ${100 * (start + Number(row.total)) / total}%`;
  });
  return <section className="card panel">
    <div className="panel-head"><h2>Grade distribution</h2><Link to="/admin/reports">Reports <Icon name="right" /></Link></div>
    {total > 0 ? <div className="distribution">
      <div className="donut" style={{ background: `conic-gradient(${slices.join(',')})` }}>
        <div><b>{total}</b>Grades</div>
      </div>
      <div className="chart-key">{rows.map(({label, total: count}) => <div key={label}>
        <i style={{ background: gradeColors[label] }} />Grade {label}<b>{count}</b><small>{Math.round(100 * count / total)}%</small>
      </div>)}</div>
    </div> : <p className="sub">No grades recorded.</p>}
    <div className="chart-caption">Graded enrollments across all semesters</div>
  </section>;
}

export default function Dashboard() {
  const { user } = useAuth();
  const [today] = useState(() => new Intl.DateTimeFormat('en-GB', { dateStyle: 'full' }).format(new Date()));
  const { data: d, error, retry } = useResource('/dashboard');
  if (error) return <LoadError message={error} onRetry={retry} />;
  if (!d) return <Loading />;
  const { role, counts, school_class: schoolClass } = d;
  const courses = role === 'student' ? d.current_courses.map((item) => item.course) : d.current_courses;
  const semester = d.current_semester ?? courses?.[0]?.semester;
  return (
    <div className="overview">
      <section className="welcome">
        <Campus />
        <div className="welcome-copy">
          <div className="term"><Icon name="calendar" width="17" height="17" />
            {semester?.name || today}
          </div>
          <h1>Welcome back, <span>{user.name}</span></h1>
          <div className="workspace-actions">
            {actions[role].map(([url, label, icon], i) => <Link key={url} className={i ? 'btn' : 'btn primary'} to={url}>
              <Icon name={icon} width="18" height="18" />{label}
            </Link>)}
          </div>
        </div>
      </section>
      <div className="grid stats">
        {metrics[role].map(([key, label, icon, to]) => <Metric key={key} label={label} icon={icon} to={to}
          value={key === 'attendance_rate' && counts[key] != null ? counts[key] + '%' : counts[key]} />)}
      </div>
      {d.standing?.warning && <div className="alert">{d.standing.warning}</div>}
      {d.standing?.scholarship && <div className="alert ok">{d.standing.scholarship}</div>}
      {role === 'admin' && <div className="panels charts">
        <Departments rows={d.students_by_department} /><Distribution rows={d.grade_distribution} />
      </div>}
      <div className="panels">
        <div className="panel-col">
          {role === 'admin' ? <section className="card panel">
            <div className="panel-head"><h2>School directory</h2></div>
            {[['departments', 'Departments', 'building'], ['subjects', 'Subjects', 'book'], ['posts', 'Posts', 'news']].map(([key, label, icon]) =>
              <Link key={key} className="directory-link" to={'/admin/' + key}><Icon name={icon} />{label}<b>{counts[key]}</b><Icon name="right" /></Link>)}
            <div className="student-gender">Students by gender
              {d.gender.map(({label, total}) => <span key={label}>{genderLabel[label] || label} <b>{total}</b></span>)}
            </div>
          </section> : <Schedule courses={courses} teacher={role === 'teacher'} />}
          {schoolClass && <section className="card panel class-info">
            <h2>{schoolClass.code} · {schoolClass.name}</h2>
            <div className="sub">{[schoolClass.department, schoolClass.academic_year && 'Cohort ' + schoolClass.academic_year].filter(Boolean).join(' · ')}</div>
            <p><Icon name="teacher" width="19" height="19" /> Homeroom teacher <b>{schoolClass.homeroom_teacher || 'Unassigned'}</b></p>
          </section>}
        </div>
        <Notices items={d.announcements} />
      </div>
    </div>
  );
}
