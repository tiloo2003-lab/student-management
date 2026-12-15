import useResource from '../../useResource';
import LoadError from '../../components/LoadError';
import { useState } from 'react';

import { Badge, Loading } from '../../components/ui';
import Metric from '../../components/Metric';
import Icon from '../../components/Icon';
import { exportPdf } from '../../download';
import { attendanceLabel, fmtDate, letterColor, scheduleLabel } from '../../utils';

export function StudentCourses() {
  const { data: rows, error, retry } = useResource('/student/courses');
  if (error) return <LoadError message={error} onRetry={retry} />;

  return (
    <>
      <div className="page-head"><h1>My course sections</h1></div>
      <div className="card">
        <div className="table-wrap responsive-table">
          <table>
            <thead><tr><th>Section</th><th>Subject</th><th>Cr.</th><th>Teacher</th><th>Semester</th><th>Schedule</th><th>Room</th></tr></thead>
            <tbody>
              {rows === null ? <tr><td colSpan={7}><Loading /></td></tr>
                : rows.length === 0 ? <tr><td colSpan={7} className="empty">You have not registered for any course sections</td></tr>
                : rows.map((e) => (
                  <tr key={e.id}>
                    <td data-label="Section">{e.course.code}</td>
                    <td data-label="Subject">{e.course.subject.name}</td>
                    <td data-label="Credits">{e.credits_at_enrollment ?? e.course.subject.credits}</td>
                    <td data-label="Teacher">{e.course.teacher?.user?.name}</td>
                    <td data-label="Semester"><div>{e.course.semester.name} {e.course.semester.is_current && <Badge color="green">Current</Badge>}</div></td>
                    <td data-label="Schedule">{scheduleLabel(e.course)}</td>
                    <td data-label="Room">{e.course.room || '—'}</td>
                  </tr>
                ))}
            </tbody>
          </table>
        </div>
      </div>
    </>
  );
}

export function StudentGrades() {
  const [filters, setFilters] = useState({ academic_year: '', semester_id: '', subject_id: '' });
  const [exporting, setExporting] = useState(false);

  const params = new URLSearchParams(Object.fromEntries(Object.entries(filters).filter(([, v]) => v !== '')));
  const { data, error, retry } = useResource('/student/grades?' + params);
  if (error) return <LoadError message={error} onRetry={retry} />;
  if (!data) return <Loading />;
  const { options } = data;

  const set = (key, value) => setFilters((f) => ({
    ...f,
    [key]: value,
    ...(key === 'academic_year' ? { semester_id: '' } : {}),
  }));
  const semesterOptions = options.semesters.filter((s) => !filters.academic_year || s.academic_year === filters.academic_year);
  const filtered = Object.values(filters).some((v) => v !== '');

  const exportFile = async () => {
    setExporting(true);
    await exportPdf('/student/grades/export', filters, 'transcript.pdf');
    setExporting(false);
  };

  return (
    <>
      <div className="page-head">
        <h1>Grades</h1>
        <button className="btn primary" disabled={exporting} onClick={exportFile}><Icon name="export" width="18" height="18" />{exporting ? 'Exporting...' : 'Export PDF'}</button>
      </div>

      <div className="filter-row">
        <select aria-label="Academic year" value={filters.academic_year} onChange={(e) => set('academic_year', e.target.value)}>
          <option value="">All academic years</option>
          {options.academic_years.map((y) => <option key={y} value={y}>{y}</option>)}
        </select>
        <select aria-label="Semester" value={filters.semester_id} onChange={(e) => set('semester_id', e.target.value)}>
          <option value="">All semesters</option>
          {semesterOptions.map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}
        </select>
        <select aria-label="Subject" value={filters.subject_id} onChange={(e) => set('subject_id', e.target.value)}>
          <option value="">All subjects</option>
          {options.subjects.map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}
        </select>
        {filtered && <button className="btn" onClick={() => setFilters({ academic_year: '', semester_id: '', subject_id: '' })}>Clear filters</button>}
      </div>

      {data.semesters.some(s => s.courses.some(c => c.under_review)) && <div className="alert" role="status">
        Results under review are excluded from GPA and earned credits. Contact your school to check the attendance record.
      </div>}
      {data.standing?.warning && <div className="alert">{data.standing.warning}</div>}
      {data.standing?.scholarship && <div className="alert ok">{data.standing.scholarship}</div>}

      <div className="grid stats">
        <Metric icon="chart" value={data.gpa} label={filtered ? 'Filtered GPA / 10' : 'Cumulative GPA / 10'} />
        <Metric icon="medal" value={data.gpa4} label="GPA / 4.0" />
        <Metric icon="school" value={data.classification} label="Classification" />
        <Metric icon="clipboard" value={data.credits_earned} label={`Credits passed (${data.credits_failed} failed)`} />
      </div>

      {data.semesters.length === 0 && <div className="card empty">No data matches the selected filters</div>}

      {data.semesters.map((s) => (
        <div className="card" key={s.semester.id}>
          <div className="sem-head">
            <h3>{s.semester.name} {s.semester.is_current && <Badge color="green">Current</Badge>}</h3>
            <div className="sem-sum">
              <span>Average: <b>{s.gpa ?? '—'}</b></span>
              <span>4.0 scale: <b>{s.gpa4 ?? '—'}</b></span>
              <span>Classification: <b>{s.classification ?? '—'}</b></span>
              <span>Credits registered: <b>{s.registered_credits}</b></span>
            </div>
          </div>
          <div className="table-wrap responsive-table">
            <table>
              <thead><tr><th>Section</th><th>Subject</th><th>Cr.</th><th>Midterm</th><th>Final</th><th>Total</th><th>Grade</th><th>Result</th></tr></thead>
              <tbody>
                {s.courses.map((c) => (
                  <tr key={c.id}>
                    <td data-label="Section"><div>{c.code}{c.class_code && <div className="sub">Class {c.class_code}</div>}</div></td>
                    <td data-label="Subject">{c.name}</td>
                    <td data-label="Credits">{c.credits}</td>
                    <td data-label="Midterm">{c.midterm ?? '—'}</td>
                    <td data-label="Final">{c.final ?? '—'}</td>
                    <td data-label="Total"><b>{c.total ?? '—'}</b></td>
                    <td data-label="Grade">{c.letter ? <Badge color={letterColor(c.letter)}>{c.letter}</Badge> : '—'}</td>
                    <td data-label="Result">{c.under_review ? <Badge color="amber">Under review</Badge> : c.passed === null ? '—' : c.passed ? <Badge color="green">Passed</Badge> : <Badge color="red">Failed</Badge>}</td>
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
const attColor = { present: 'green', late: 'amber', absent: 'red', excused: 'blue' };

export function StudentAttendance() {
  const [status, setStatus] = useState('');
  const { data, error, retry } = useResource('/student/attendance');
  if (error) return <LoadError message={error} onRetry={retry} />;
  if (!data) return <Loading />;
  const s = data.summary;
  const items = data.items.filter((item) => !status || item.status === status);

  return (
    <>
      <div className="page-head"><h1>Attendance history</h1></div>
      <div className="grid stats">
        <Metric icon="calendar" value={s.total} label="Marked sessions" />
        <Metric icon="clipboard" value={s.present} label="Present" />
        <Metric icon="clock" value={s.late} label="Late" />
        <Metric icon="close" value={s.absent} label="Absent" />
        <Metric icon="news" value={s.excused} label="Excused" />
      </div>
      {data.sections?.length > 0 && (
        <div className="card">
          <h3>Attendance by section</h3>
          <div className="sub">Sessions count dates recorded for the section. Unmarked dates are shown separately.</div>
          <div className="table-wrap responsive-table">
            <table>
              <thead><tr><th>Section</th><th>Semester</th><th>Sessions</th><th>Absent</th><th>Unmarked</th><th>Status</th></tr></thead>
              <tbody>
                {data.sections.map((row) => (
                  <tr key={row.code}>
                    <td data-label="Section">{row.code} · {row.subject}</td><td data-label="Semester">{row.semester}</td><td data-label="Sessions">{row.sessions}</td>
                    <td data-label="Absent">{row.absent}</td><td data-label="Unmarked">{row.missing}</td>
                    <td data-label="Status">{row.banned ? <Badge color="red">Exam ban</Badge>
                      : row.missing ? <Badge color="amber">Incomplete</Badge>
                        : row.sessions ? <Badge color="green">Recorded</Badge> : 'No records'}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}
      <div className="card">
        <div className="panel-head">
          <h2>Session records</h2>
          <select aria-label="Attendance status" value={status} onChange={(e) => setStatus(e.target.value)}>
            <option value="">All statuses</option>
            {Object.entries(attendanceLabel).map(([key,label]) => <option key={key} value={key}>{label}</option>)}
          </select>
        </div>
        <div className="table-wrap responsive-table">
          <table>
            <thead><tr><th>Date</th><th>Subject</th><th>Status</th><th>Note</th></tr></thead>
            <tbody>
              {items.length === 0 ? <tr><td colSpan={4} className="empty">{status ? 'No records with this status.' : 'No attendance recorded yet.'}</td></tr>
                : items.map((a) => (
                  <tr key={a.id}>
                    <td data-label="Date">{fmtDate(a.date)}</td>
                    <td data-label="Subject">{a.course?.subject?.name}</td>
                    <td data-label="Status"><Badge color={attColor[a.status]}>{attendanceLabel[a.status]}</Badge></td>
                    <td data-label="Note">{a.note || '—'}</td>
                  </tr>
                ))}
            </tbody>
          </table>
        </div>
      </div>
    </>
  );
}
