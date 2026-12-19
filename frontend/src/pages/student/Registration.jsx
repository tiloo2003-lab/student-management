import LoadError from '../../components/LoadError';
import { useState } from 'react';
import useResource from '../../useResource';
import api, { errMsg } from '../../api';
import { Badge, Loading } from '../../components/ui';
import { notify as toast, confirmDialog } from '../../notify';
import { matchesSearch, scheduleLabel } from '../../utils';
import SearchField from '../../components/SearchField';

const statusOf = (c) => c.registration.registered ? 'Registered' : c.registration.eligible ? 'Available' : 'Unavailable';

export default function Registration() {
  const [search, setSearch] = useState('');
  const [status, setStatus] = useState('All');
  const [busy, setBusy] = useState(null);
  const { data, error: loadError, retry: load } = useResource('/student/registration');

  const act = async (course, method) => {
    const cancelling = method === 'delete';
    const ok = await confirmDialog({
      title: cancelling ? 'Cancel course registration?' : 'Register for this course section?',
      text: `${course.code} - ${course.subject.name} (${course.registered_credits ?? course.subject.credits} credits)`,
      confirmText: cancelling ? 'Cancel registration' : 'Register',
      danger: cancelling,
    });
    if (!ok) return;
    setBusy(course.id);
    try {
      const { data: res } = await api({ method, url: `/student/registration/${course.id}` });
      toast(res.message);
      load();
    } catch (e) {
      toast(errMsg(e), 'bad');
      if (e.response?.status === 422) load();
    } finally {
      setBusy(null);
    }
  };

  if (loadError) return <LoadError message={loadError} onRetry={load} />;
  if (!data) return <Loading />;
  if (!data.semester) {
    return (
      <>
        <div className="page-head"><h1>Course registration</h1></div>
        <div className="card empty">No semester is currently open for registration.</div>
      </>
    );
  }

  const matches = data.courses.filter((c) => matchesSearch(search, c.code, c.subject.name, c.teacher?.user?.name, c.room));
  const visible = matches.filter((c) => status === 'All' || status === statusOf(c));
  const pct = Math.min(100, Math.round((data.credits / data.max_credits) * 100));

  return (
    <>
      <div className="page-head">
        <div>
          <h1>Course registration</h1>
          <div className="sub">{data.semester.name}</div>
        </div>
      </div>

      <div className="card">
        <div className="meter-head">
          <span>Credits registered</span>
          <b>{data.credits} / {data.max_credits} · {Math.max(0, data.max_credits - data.credits)} remaining</b>
        </div>
        <div className="meter" role="progressbar" aria-label="Credits registered" aria-valuenow={data.credits} aria-valuemin={0} aria-valuemax={data.max_credits}><i className={pct >= 100 ? 'full' : ''} style={{ width: `${pct}%` }} /></div>
        <div className="sub" style={{ marginTop: 8 }}>
          Choose sections without schedule conflicts. Subjects you have already passed cannot be retaken.
        </div>
      </div>

      <div className="card">
        <div className="list-tools">
          <SearchField value={search} onChange={setSearch} label="Search sections, subjects or teachers" />
          <div className="segmented" role="group" aria-label="Registration status">
            {['All', 'Available', 'Registered', 'Unavailable'].map((key) =>
              <button key={key} aria-pressed={status === key} onClick={() => setStatus(key)}>
                {key} <span>{key === 'All' ? matches.length : matches.filter((c) => statusOf(c) === key).length}</span>
              </button>)}
          </div>
        </div>
        <div className="table-wrap responsive-table registration-table">
          <table>
            <thead><tr><th>Section</th><th>Teacher</th><th>Schedule</th><th>Seats</th><th>Status</th><th className="actions-head">Action</th></tr></thead>
            <tbody>
              {!visible.length && <tr><td className="empty" colSpan={6} role="status">
                {data.courses.length ? <>No matching sections. <button className="btn sm" onClick={() => { setSearch(''); setStatus('All'); }}>Clear filters</button></> : 'No sections are open this semester.'}
              </td></tr>}
              {visible.map((c) => {
                const r = c.registration;
                const remaining = Math.max(0, c.max_students - c.enrollments_count);
                return (
                  <tr key={c.id}>
                    <td data-label="Section"><div><b>{c.subject.name}</b><small>{c.code} · {c.registered_credits ?? c.subject.credits} credits</small></div></td>
                    <td data-label="Teacher">{c.teacher?.user?.name || 'Unassigned'}</td>
                    <td data-label="Schedule"><div>{scheduleLabel(c)}<small>{c.room && 'Room ' + c.room}</small></div></td>
                    <td data-label="Seats"><div>{c.enrollments_count}/{c.max_students}<small>{remaining ? remaining + ' left' : 'Full'}</small></div></td>
                    <td data-label="Status" className="status-cell">
                      <div>
                        <Badge color={r.registered ? 'green' : r.eligible ? 'blue' : 'gray'}>{statusOf(c)}</Badge>
                        {r.registered && !c.can_cancel && <small>{c.attendance_recorded ? 'Attendance' : 'Grades'} recorded. Cancellation is closed.</small>}
                        {!r.registered && !r.eligible && r.reasons.map((x) => <small key={x}>{x}</small>)}
                      </div>
                    </td>
                    <td className="actions">
                      {r.registered ? (
                        <button className="btn sm danger" disabled={!c.can_cancel || busy !== null} onClick={() => act(c, 'delete')}
                          aria-label={`Cancel registration for ${c.code}`}>{busy === c.id ? 'Cancelling…' : 'Cancel'}</button>
                      ) : (
                        <button className="btn sm primary" disabled={!r.eligible || busy !== null} onClick={() => act(c, 'post')}
                          aria-label={`Register for ${c.code}`}>{busy === c.id ? 'Registering…' : 'Register'}</button>
                      )}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>
    </>
  );
}
