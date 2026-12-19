import { Link } from 'react-router-dom';
import { useState } from 'react';
import useResource from '../useResource';
import LoadError from './LoadError';
import { Loading, Pager } from './ui';

function Values({ record }) {
  if (!record) return '—';
  if ('enrolled_at' in record) return <>Registered {record.enrolled_at}</>;
  if ('start_period' in record) return <>Periods {record.start_period}–{record.end_period}</>;
  if ('status' in record) return <>{record.status}{record.date && <div className="sub">{record.date}</div>}{record.note && <div className="sub">{record.note}</div>}</>;
  return <>Midterm {record.midterm ?? '—'} · Final {record.final ?? '—'}<div className="sub">Total {record.total ?? '—'} {record.letter}</div></>;
}

function PendingGrades() {
  const { data, error, retry } = useResource('/grade-review');
  if (error) return <LoadError message={error} onRetry={retry} />;
  if (!data?.length) return null;
  return <div className="card">
    <h3>Results under review · {data.reduce((n, item) => n + item.count, 0)}</h3>
    <p className="sub">These final scores conflict with exam bans. They are excluded from GPA, earned credits and reports until reviewed.</p>
    <div className="toolbar">{data.map(item =>
      <Link key={item.id} className="btn sm" to={'/admin/courses/' + item.id + '/review'}>{item.code} ({item.count})</Link>)}
    </div>
  </div>;
}

export default function ActivityLog({ courseId }) {
  const [page, setPage] = useState(1);
  const [action, setAction] = useState('');
  const [refresh, setRefresh] = useState(0);
  const endpoint = courseId ? '/teacher/courses/' + courseId + '/history' : '/activity';
  const { data, error, retry, status } = useResource(endpoint + '?page=' + page + '&action=' + action);
  if (status === 404) {
    return <div className="card" role="status">Activity history is unavailable on this server.</div>;
  }
  return (
    <>
      {!courseId && <div className="page-head"><h1>Activity log</h1></div>}
      {!courseId && data && <PendingGrades key={refresh} />}
      <div className="card">
        <div className="toolbar">
          {!courseId && <select aria-label="Filter activity" value={action} onChange={e => { setPage(1); setAction(e.target.value); }}>
            <option value="">All activity</option><option>Grades</option><option>Attendance</option>
            <option>Exam ban review</option><option>Registration</option><option>Schedule</option>
          </select>}
          <button className="btn sm" onClick={() => { setRefresh(v => v + 1); retry(); }}>Refresh</button>
        </div>
        {error ? <LoadError message={error} onRetry={retry} /> : !data ? <Loading /> :
          <>
            <div className="table-wrap responsive-table"><table>
              <thead><tr><th>When</th><th>Changed by</th><th>Action</th><th>Before</th><th>After</th></tr></thead>
              <tbody>
                {!data.data.length && <tr><td className="empty" colSpan={5}>No activity recorded yet.</td></tr>}
                {data.data.map(row => <tr key={row.id}>
                  <td data-label="When">{new Date(row.created_at).toLocaleString()}</td>
                  <td data-label="Changed by">{row.actor}{row.actor_id != null && ` · #${row.actor_id}`}</td>
                  <td data-label="Action"><div>{row.action}
                    {row.course_id && <div className="sub">{row.course_code || '#' + row.course_id}{row.student_code && ' · ' + row.student_code} {row.session_date}</div>}
                    {row.changes?.reason && <div className="sub">
                      {row.changes.reason}
                      {row.changes.sessions > 0 && row.changes.absent != null && ` · Absent ${row.changes.absent}/${row.changes.sessions}`}
                    </div>}
                  </div></td>
                  <td data-label="Before"><div><Values record={row.changes?.before} /></div></td>
                  <td data-label="After"><div><Values record={row.changes?.after} /></div></td>
                </tr>)}
              </tbody>
            </table></div>
            <Pager meta={data} onPage={setPage} />
          </>}
      </div>
    </>
  );
}
