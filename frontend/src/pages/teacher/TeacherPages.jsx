import { useMemo, useState } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import api, { errMsg } from '../../api';
import { Badge, Loading } from '../../components/ui';
import { exportPdf } from '../../download';
import { notify as toast, confirmDialog, infoDialog } from '../../notify';
import SearchField from '../../components/SearchField';
import ActivityLog from '../../components/ActivityLog';
import Icon from '../../components/Icon';
import { matchesSearch, attendanceLabel, fmtDate, genderLabel, letterColor, scheduleLabel } from '../../utils';
import useResource from '../../useResource';
import LoadError from '../../components/LoadError';
import { useUnsavedChanges } from '../../useUnsavedChanges';

export function TeacherCourses() {
  const { data: courses, error, retry } = useResource('/teacher/courses');
  const [params] = useSearchParams();
  const [term, setTerm] = useState(params.get('term') === 'current' ? 'current' : 'all');
  const [search, setSearch] = useState('');
  const visible = (courses || []).filter((c) =>
    (term === 'all' || c.semester.is_current) && matchesSearch(search, c.code, c.subject.name, c.semester.name, c.room)
  );
  if (error) return <LoadError message={error} onRetry={retry} />;

  return (
    <>
      <div className="page-head"><h1>My course sections</h1></div>
      <div className="card">
        <div className="list-tools">
          <SearchField label="Search course sections" value={search} onChange={setSearch} />
          <div className="segmented" role="group" aria-label="Semester filter">
            <button aria-pressed={term === 'all'} onClick={() => setTerm('all')}>All semesters</button>
            <button aria-pressed={term === 'current'} onClick={() => setTerm('current')}>Current semester</button>
          </div>
        </div>
        <div className="table-wrap responsive-table">
          <table>
            <thead><tr><th>Section</th><th>Subject</th><th>Semester</th><th>Schedule</th><th>Room</th><th>Enrolled</th><th /></tr></thead>
            <tbody>
              {courses === null ? <tr><td colSpan={7}><Loading /></td></tr>
                : courses.length === 0 ? <tr><td colSpan={7} className="empty">No course sections assigned</td></tr>
                : !visible.length ? <tr><td className="empty" colSpan={7}>No matching sections. <button className="btn sm" onClick={() => { setTerm('all'); setSearch(''); }}>Clear filters</button></td></tr>
                : visible.map((c) => (
                  <tr key={c.id}>
                    <td data-label="Section">{c.code}</td>
                    <td data-label="Subject"><div>{c.subject.name} <span className="sub">({c.subject.credits} credits)</span></div></td>
                    <td data-label="Semester"><div>{c.semester.name} {c.semester.is_current && <Badge color="green">Current</Badge>}</div></td>
                    <td data-label="Schedule">{scheduleLabel(c)}</td>
                    <td data-label="Room">{c.room || '—'}</td>
                    <td data-label="Enrolled">{c.enrollments_count}/{c.max_students}</td>
                    <td className="actions">
                      <Link className="btn sm" to={`/teacher/courses/${c.id}`}>Grades</Link>
                      <Link className="btn sm primary" to={`/teacher/courses/${c.id}?tab=attendance`}>Attendance</Link>
                    </td>
                  </tr>
                ))}
            </tbody>
          </table>
        </div>
      </div>
    </>
  );
}

export function TeacherClasses() {
  const { data: classes, error, retry } = useResource('/teacher/classes');
  if (error) return <LoadError message={error} onRetry={retry} />;

  return (
    <>
      <div className="page-head"><h1>My homeroom classes</h1></div>
      {classes === null ? <div className="card"><Loading /></div>
        : classes.length === 0 ? <div className="card"><div className="empty">No homeroom classes assigned</div></div>
        : classes.map((c) => (
          <div className="card" key={c.id}>
            <h3>{c.code} - {c.name}</h3>
            <div className="sub">{c.department?.name} · Cohort {c.academic_year || '—'} · {c.students_count} students</div>
            <div className="table-wrap responsive-table">
              <table>
                <thead><tr><th>Student ID</th><th>Full name</th><th>Email</th><th>Phone</th><th>Gender</th><th>Date of birth</th><th>Status</th></tr></thead>
                <tbody>
                  {c.students.length === 0 ? <tr><td colSpan={7} className="empty">This class has no students yet</td></tr>
                    : c.students.map((s) => (
                      <tr key={s.id}>
                        <td data-label="Student ID">{s.student_code}</td>
                        <td data-label="Full name">{s.name}</td>
                        <td data-label="Email">{s.email}</td>
                        <td data-label="Phone">{s.phone || '—'}</td>
                        <td data-label="Gender">{genderLabel[s.gender]}</td>
                        <td data-label="Date of birth">{fmtDate(s.date_of_birth)}</td>
                        <td data-label="Status"><Badge color={s.status === 'active' ? 'green' : 'red'}>{s.status === 'active' ? 'Active' : 'Locked'}</Badge></td>
                      </tr>
                    ))}
                </tbody>
              </table>
            </div>
          </div>
        ))}
    </>
  );
}

const weekday = date => (new Date(date + 'T00:00:00Z').getUTCDay() + 6) % 7 + 2;

function latestClassDate(data) {
  if (!data) return '';
  const { course, school_today: today } = data;
  const { start_date: start, end_date: end } = course.semester;
  const last = today < end ? today : end;
  if (!course.day_of_week) return last;
  const day = new Date(last + 'T00:00:00Z');
  day.setUTCDate(day.getUTCDate() - (weekday(last) - course.day_of_week + 7) % 7);
  const date = day.toISOString().slice(0, 10);
  return date >= start ? date : '';
}

const errorList = (errors) =>
  errors.map((e) => [e.student_code, e.name, e.message].filter(Boolean).join(' ')).join('\n');

export function TeacherCourseDetail({ admin = false }) {
  const { id } = useParams();
  return <CourseEditor key={id} id={id} admin={admin} />;
}

function CourseEditor({ id, admin }) {
  const [params] = useSearchParams();
  const [tab, setTab] = useState(params.get('tab') === 'attendance' ? 'attendance' : 'grades');
  const [search, setSearch] = useState('');
  const [onlyUnmarked, setOnlyUnmarked] = useState(false);
  const { data, error: loadError, retry: load } = useResource(`/teacher/courses/${id}`);
  const [edits, setEdits] = useState({});
  const [rowErrors, setRowErrors] = useState({});
  const [saving, setSaving] = useState(false);
  const [exporting, setExporting] = useState(false);
  const [selectedDate, setDate] = useState('');
  const date = selectedDate || latestClassDate(data);
  const attendance = useResource(date ? `/teacher/courses/${id}/attendance?date=${date}` : null);
  const [attDraft, setAttDraft] = useState(null);
  const [attSaving, setAttSaving] = useState(false);
  const [attConflict, setAttConflict] = useState(false);
  const att = attDraft ?? attendance.data;
  const attDirty = attDraft !== null;
  useUnsavedChanges(Object.keys(edits).length > 0 || attDirty);

  const cell = (e, k) => edits[e.id]?.[k] ?? e.grade?.[k] ?? '';
  const setCell = (e, k, v) => setEdits({ ...edits, [e.id]: { version: e.grade?.version ?? 0, ...edits[e.id], [k]: v } });
  const isStale = (e) => edits[e.id] && edits[e.id].version !== (e.grade?.version ?? 0);
  const resolve = (e, keep) => {
    const updated = { ...edits };
    if (keep) updated[e.id] = { ...updated[e.id], version: e.grade?.version ?? 0 };
    else delete updated[e.id];
    setEdits(updated);
    setRowErrors({ ...rowErrors, [e.id]: null });
  };
  const changed = useMemo(() => Object.keys(edits).length, [edits]);

  const saveAll = async () => {
    if (!changed) return;
    const ok = await confirmDialog({ title: 'Save grades for the whole class?', text: `Scores for ${changed} students in this section will be updated.`, confirmText: 'Save grades' });
    if (!ok) return;
    const grades = data.students
      .filter((e) => edits[e.id])
      .map((e) => {
        const mid = cell(e, 'midterm');
        const fin = cell(e, 'final');
        return { enrollment_id: e.id, version: edits[e.id].version, midterm: mid === '' ? null : Number(mid), final: fin === '' ? null : Number(fin) };
      });

    setSaving(true);
    try {
      const { data: res } = await api.put(`/teacher/courses/${id}/grades`, { grades });
      const failed = Object.fromEntries(res.errors.map((x) => [x.enrollment_id, x.message]));
      load();
      setEdits((prev) => Object.fromEntries(Object.entries(prev).filter(([k]) => failed[k])));
      setRowErrors(failed);
      if (res.errors.length) setSearch('');

      if (res.errors.length === 0) {
        toast(`Saved grades for ${res.saved} students`);
      } else {
        await infoDialog({
          icon: res.saved ? 'warning' : 'error',
          title: res.saved ? `Saved ${res.saved}, ${res.errors.length} rows have errors` : 'Grades could not be saved',
          text: errorList(res.errors),
        });
      }
    } catch (err) {
      toast(errMsg(err), 'bad');
    } finally {
      setSaving(false);
    }
  };

  const discard = async () => {
    if (!(await confirmDialog({ title: 'Discard changes?', text: `You will lose changes to ${changed} ${changed === 1 ? 'row' : 'rows'}.`, confirmText: 'Discard changes', danger: true }))) return;
    setEdits({});
    setRowErrors({});
  };

  const exportSheet = async () => {
    setExporting(true);
    await exportPdf(`/teacher/courses/${id}/export`, {}, 'grade-sheet.pdf');
    setExporting(false);
  };

  const unmarked = att?.filter((row) => !row.status).length ?? 0;

  const saveAttendance = async () => {
    if (attSaving || !att || unmarked) return;
    const ok = await confirmDialog({ title: 'Save attendance?', text: `Attendance for ${date} will be recorded for the whole class.`, confirmText: 'Save attendance' });
    if (!ok) return;
    setAttSaving(true);
    try {
      await api.post(`/teacher/courses/${id}/attendance`, {
        date, records: att.map(({ student_id, version, status, note }) => ({ student_id, version, status, note })),
      });
      toast('Attendance saved');
      attendance.retry();
      setAttConflict(false);
      setAttDraft(null);
      load();
    } catch (err) {
      if (err.response?.status === 409 || err.response?.data?.message?.includes('Reload the roster')) setAttConflict(true);
      await infoDialog({ icon: 'error', title: 'Attendance was not saved', text: errMsg(err) });
    } finally { setAttSaving(false); }
  };

  const setAttRow = (sid, patch) => {
    setAttDraft(att.map((row) => row.student_id === sid ? { ...row, ...patch } : row));
  };

  const changeDate = async (next) => {
    if (!next || next === date) return true;
    if (attDirty && !(await confirmDialog({
      title: 'Discard unsaved attendance?', text: 'Changing the date will discard your unsaved attendance.',
      confirmText: 'Change date', danger: true,
    }))) return false;
    setAttDraft(null);
    setAttConflict(false);
    setDate(next);
    return true;
  };

  if (loadError && !data) return <LoadError message={loadError} onRetry={load} />;
  if (!data) return <Loading />;
  const { course, students, locked, rules } = data;
  const lastDate = data.school_today < course.semester.end_date ? data.school_today : course.semester.end_date;
  const onSchedule = date && date >= course.semester.start_date && date <= lastDate &&
    (!course.day_of_week || weekday(date) === Number(course.day_of_week));
  const hasConflicts = students.some(isStale) || Object.keys(edits).some(key => !students.some(e => String(e.id) === key));
  const pending = students.filter(e => e.attendance.banned && e.grade?.final != null);
  const shownGrades = students.filter(({ student, class_code_at_enrollment }) => matchesSearch(search, student.student_code, student.user.name, class_code_at_enrollment ?? student.school_class?.code));
  const shownAttendance = (att ?? []).filter((a) => (!onlyUnmarked || !a.status) && matchesSearch(search, a.student_code, a.name));
  const markRemaining = () => {
    const visible = new Set(shownAttendance.map((a) => a.student_id));
    setAttDraft(att.map((a) => a.status || !visible.has(a.student_id) ? a : { ...a, status: 'present' }));
    setOnlyUnmarked(false);
  };
  const limit = Math.round(rules.absence_ratio_limit * 100);

  return (
    <>
      <div className="page-head">
        <div>
          {admin ? <Link to="/admin/activity" className="sub">← Activity log</Link> : <Link to="/teacher/courses" className="sub">← Back to my course sections</Link>}
          <h1>{course.code} · {course.subject.name}</h1>
          <div className="sub">{course.semester.name} · {scheduleLabel(course)} · Room {course.room || '—'} · {students.length} students</div>
        </div>
        <button className="btn" disabled={exporting} onClick={exportSheet}><Icon name="export" width="18" height="18" />{exporting ? 'Exporting...' : 'Export grade sheet (PDF)'}</button>
      </div>

      {pending.length > 0 && <div className="alert" role="status">
        Under review · {pending.map(e => e.student.student_code).join(', ')}. These scores are excluded from results.
        Check the attendance records and correct the marks or clear the final score after review.
      </div>}
      {locked && (
        <div className="alert">
          The semester ended more than {rules.grade_lock_days} days ago, so grades and attendance are locked. Contact an administrator if changes are needed.
        </div>
      )}

      <div className="roster-head">
        <div className="segmented" role="group" aria-label="Course tools">
          <button aria-pressed={tab === 'grades'} onClick={() => setTab('grades')}>Grades{changed > 0 && ' · ' + changed + ' edited'}</button>
          <button aria-pressed={tab === 'attendance'} onClick={() => setTab('attendance')}>Attendance{attDirty && ' · Edited'}</button>
          <button aria-pressed={tab === 'history'} onClick={() => setTab('history')}>History</button>
        </div>
        {tab !== 'history' && <SearchField value={search} onChange={setSearch} label="Find student by ID or name" />}
      </div>

      {tab === 'history' && <ActivityLog courseId={id} />}
      {tab === 'grades' && (
        <div className="card">
          {hasConflicts && <div className="alert" role="alert">The roster or saved scores changed. Review the affected rows or discard changes before saving.
            {search && <button className="btn sm" onClick={() => setSearch('')}>Show all</button>}
          </div>}
          <div className="grade-bar">
            <div className="sub">
              <b>{shownGrades.length} of {students.length} students</b> · Midterm 40% + Final 60%
              <details className="grade-help"><summary>Grading rules</summary>
                Enter the midterm before the final. More than {limit}% absences after {rules.min_sessions_for_ban} sessions blocks the final.
                Saving includes edited students hidden by the search.
              </details>
            </div>
            <div className="grade-actions">
              {changed > 0 && <button className="btn" disabled={saving} onClick={discard}>Discard changes</button>}
              <button className="btn primary" disabled={locked || !changed || saving || attSaving || hasConflicts} onClick={saveAll}>
                {saving ? 'Saving...' : changed ? `Save class grades (${changed})` : 'Save class grades'}
              </button>
            </div>
          </div>
          <div className="table-wrap responsive-table">
            <table>
              <thead><tr><th>Student ID</th><th>Full name</th><th>Class</th><th>Attendance</th><th>Midterm</th><th>Final</th><th>Total</th></tr></thead>
              <tbody>
                {students.length === 0 ? <tr><td colSpan={7} className="empty">This section has no students yet</td></tr>
                  : !shownGrades.length ? <tr><td colSpan={7} className="empty">No students match your search.</td></tr>
                  : shownGrades.map((e) => {
                    const a = e.attendance;
                    return (
                      <tr key={e.id} className={edits[e.id] ? 'row-dirty' : ''}>
                        <td data-label="Student ID">{e.student.student_code}</td>
                        <td data-label="Full name">
                          {e.student.user.name}
                          {rowErrors[e.id] && <div className="row-err">{rowErrors[e.id]}</div>}
                          {isStale(e) && <div className="row-err">
                            Saved midterm {e.grade?.midterm ?? '—'} · final {e.grade?.final ?? '—'}. The fields show your draft.
                            <div className="actions">
                              <button className="btn sm" onClick={() => resolve(e, false)}>Use saved</button>
                              <button className="btn sm" onClick={() => resolve(e, true)}>Keep my edits</button>
                            </div>
                          </div>}
                        </td>
                        <td data-label="Class">{e.class_code_at_enrollment ?? e.student.school_class?.code}</td>
                        <td data-label="Attendance">
                          {a.sessions === 0 ? <span className="sub">No attendance yet</span> : (
                            <>
                              <span>Absent {a.absent}/{a.sessions}</span>{' '}
                              {a.missing > 0 && <Badge color="amber">{a.missing} unmarked</Badge>} {a.banned && <Badge color="red">Exam ban</Badge>}
                              {e.absence_dates?.length > 0 && <details className="grade-help">
                                <summary>Absence dates</summary>
                                {e.absence_dates.map(day => <button key={day} className="btn sm" disabled={attSaving || saving} onClick={async () => {
                                  if (await changeDate(day)) {
                                    setTab('attendance'); setOnlyUnmarked(false); setSearch('');
                                  }
                                }}>{fmtDate(day)}</button>)}
                              </details>}
                            </>
                          )}
                        </td>
                        <td data-label="Midterm">
                          <input className="grade-input" aria-label={`Midterm for ${e.student.student_code}`} type="number" min="0" max="10" step="0.01" inputMode="decimal" disabled={locked || saving || attSaving}
                            value={cell(e, 'midterm')} onChange={(ev) => setCell(e, 'midterm', ev.target.value)} />
                        </td>
                        <td data-label="Final">
                          <input className="grade-input" aria-label={`Final for ${e.student.student_code}`} type="number" min="0" max="10" step="0.01" inputMode="decimal" disabled={locked || saving || attSaving || (a.banned && e.grade?.final == null && cell(e, 'final') === '')}
                            title={a.banned ? 'Student is banned from the exam' : ''}
                            value={cell(e, 'final')} onChange={(ev) => setCell(e, 'final', ev.target.value)} />
                        </td>
                        <td data-label="Total">{edits[e.id] ? <Badge color="amber">Unsaved</Badge> : a.banned && e.grade?.final != null ? <Badge color="amber">Under review</Badge> : e.grade?.total != null ? <>{e.grade.total} <Badge color={letterColor(e.grade.letter)}>{e.grade.letter}</Badge></> : '—'}</td>
                      </tr>
                    );
                  })}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {tab === 'attendance' && (
        <div className="card">
          {attConflict && <div className="alert" role="alert">Another session updated the roster. Your draft is still visible.
            <button className="btn sm" onClick={async () => {
              if (await confirmDialog({ title: 'Discard the attendance draft?', text: 'Load the latest saved attendance for this date.', confirmText: 'Reload', danger: true })) {
                setAttDraft(null); setAttConflict(false); attendance.retry(); load();
              }
            }}>Reload saved records</button>
          </div>}
          <div className="toolbar">
            <input type="date" aria-label="Attendance date" style={{ width: 'auto' }} value={date} min={course.semester.start_date} max={lastDate} disabled={attSaving} onChange={event => changeDate(event.target.value)} />
            <button className="btn" disabled={locked || saving || attSaving || !onSchedule || !shownAttendance.some((a) => !a.status)} onClick={markRemaining}>
              {search.trim() ? 'Mark visible unmarked students present' : 'Mark unmarked students present'}
            </button>
            <button className="btn primary" onClick={saveAttendance} disabled={locked || saving || attSaving || attConflict || !onSchedule || !att || unmarked > 0 || att.length === 0}>{attSaving ? 'Saving...' : 'Save attendance'}</button>
          </div>
          {!onSchedule ? <div className="alert" role="status">
            {date ? 'Select a scheduled class day within the semester.' : 'No scheduled class has taken place in this semester yet.'}
          </div> : <p className="sub">Only students enrolled by {fmtDate(date)} are listed.</p>}
          {att && onSchedule && <div className="attendance-progress">
            <span role="status"><b>{att.length - unmarked} / {att.length} marked</b> · {unmarked} unmarked</span>
            <label><input type="checkbox" checked={onlyUnmarked} onChange={(e) => setOnlyUnmarked(e.target.checked)} /> Only unmarked</label>
          </div>}
          <div className="table-wrap responsive-table">
            <table>
              <thead><tr><th>Student ID</th><th>Full name</th><th>Status</th><th>Note</th></tr></thead>
              <tbody>
                {!onSchedule ? <tr><td colSpan={4} className="empty">No session selected.</td></tr> : attendance.error ? <tr><td colSpan={4}><LoadError message={attendance.error} onRetry={attendance.retry} /></td></tr> : att === null ? <tr><td colSpan={4}><Loading /></td></tr>
                  : att.length === 0 ? <tr><td colSpan={4} className="empty">No students were enrolled on this date.</td></tr>
                  : !shownAttendance.length ? <tr><td colSpan={4} className="empty">
                      {onlyUnmarked && !unmarked ? 'Everyone is marked.' : 'No matching students.'}{' '}
                      <button className="btn sm" onClick={() => { setSearch(''); setOnlyUnmarked(false); }}>Show all</button>
                    </td></tr>
                  : shownAttendance.map((a) => (
                    <tr key={a.student_id}>
                      <td data-label="Student ID">{a.student_code}</td>
                      <td data-label="Full name">{a.name}</td>
                      <td data-label="Status">
                        <select className="att-select" aria-label={`Attendance for ${a.student_code}`} disabled={locked || saving || attSaving} value={a.status ?? ''} onChange={(e) => setAttRow(a.student_id, { status: e.target.value })}>
                          <option value="" disabled>Unmarked</option>
                          {Object.entries(attendanceLabel).map(([v, l]) => <option key={v} value={v}>{l}</option>)}
                        </select>
                      </td>
                      <td data-label="Note"><input aria-label={`Note for ${a.student_code}`} disabled={locked || saving || attSaving} value={a.note || ''} onChange={(e) => setAttRow(a.student_id, { note: e.target.value })} placeholder="Note" /></td>
                    </tr>
                  ))}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </>
  );
}
