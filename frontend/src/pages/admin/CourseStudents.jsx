import LoadError from '../../components/LoadError';
import { useState } from 'react';
import useResource from '../../useResource';
import { Link, useParams } from 'react-router-dom';
import api, { errMsg } from '../../api';
import { Badge, Loading } from '../../components/ui';
import { notify as toast, confirmDelete, confirmDialog } from '../../notify';
import { letterColor, scheduleLabel } from '../../utils';

export default function CourseStudents() {
  const { id } = useParams();
  const details = useResource(`/courses/${id}`);
  const roster = useResource(`/courses/${id}/students`);
  const closedReason = details.data?.registration_closed ? 'Registration has closed for this semester.'
    : details.data && (!details.data.teacher || (details.data.teacher.user && details.data.teacher.user.status !== 'active'))
      ? 'Assign an active teacher before adding students.' : '';
  const options = useResource(details.data && !closedReason ? '/students?all=1' : null);
  const students = options.data?.data ?? [];
  const { data: course } = details;
  const { data: rows } = roster;
  const [pick, setPick] = useState('');
  const failed = [details, roster, options].find((request) => request.error);
  const load = () => { details.retry(); roster.retry(); };

  const add = async () => {
    if (!pick) return;
    const student = students.find((s) => String(s.id) === String(pick));
    const ok = await confirmDialog({ title: 'Add this student to the section?', text: student ? `${student.student_code} - ${student.name}` : '', confirmText: 'Add to section' });
    if (!ok) return;
    try {
      await api.post(`/courses/${id}/students`, { student_id: pick });
      toast('Student added');
      setPick('');
      load();
    } catch (e) { toast(errMsg(e), 'bad'); }
  };

  const remove = async (enr) => {
    if (!(await confirmDelete('The student will be removed from this course section.'))) return;
    try {
      await api.delete(`/courses/${id}/students/${enr.id}`);
      toast('Deleted successfully');
      load();
    } catch (e) { toast(errMsg(e), 'bad'); }
  };

  if (failed) return <LoadError message={failed.error} onRetry={failed.retry} />;
  const enrolled = new Set((rows || []).map((r) => r.student_id));

  return (
    <>
      <div className="page-head">
        <div>
          <Link to="/admin/courses" className="sub">← Back to course sections</Link>
          <h1>{course ? `${course.code} · ${course.subject.name}` : 'Course section'}</h1>
          {course && <div className="sub">Teacher: {course.teacher?.user?.name} · {course.semester.name} · {scheduleLabel(course)} · Room {course.room || '—'}</div>}
        </div>
      </div>

      <div className="card">
        <div className="toolbar">
          {closedReason ? <span className="sub">{closedReason}</span> : <>
            <select aria-label="Student to add" disabled={!rows || options.loading} value={pick} onChange={(e) => setPick(e.target.value)}>
              <option value="">— Select a student to add —</option>
              {students.filter((s) => !enrolled.has(s.id)).map((s) => (
                <option key={s.id} value={s.id}>{s.student_code} - {s.name}</option>
              ))}
            </select>
            <button className="btn primary" onClick={add} disabled={!pick || !rows || !course}>＋ Add to section</button>
          </>}
          <span className="sub">{rows ? `${rows.length}/${course?.max_students || '?'} students` : ''}</span>
        </div>
        <div className="table-wrap responsive-table">
          <table>
            <thead><tr><th>Student ID</th><th>Full name</th><th>Class</th><th>Midterm</th><th>Final</th><th>Total</th><th /></tr></thead>
            <tbody>
              {rows === null ? <tr><td colSpan={7}><Loading /></td></tr>
                : rows.length === 0 ? <tr><td colSpan={7} className="empty">No students yet</td></tr>
                : rows.map((e) => (
                  <tr key={e.id}>
                    <td data-label="Student ID">{e.student.student_code}</td>
                    <td data-label="Full name">{e.student.user.name}</td>
                    <td data-label="Class">{e.class_code_at_enrollment ?? e.student.school_class?.code}</td>
                    <td data-label="Midterm">{e.grade?.midterm ?? '—'}</td>
                    <td data-label="Final">{e.grade?.final ?? '—'}</td>
                    <td data-label="Total">{e.under_review ? <Link to={'/admin/courses/' + id + '/review'}>Under review</Link> : e.grade?.total != null ? <>{e.grade.total} <Badge color={letterColor(e.grade.letter)}>{e.grade.letter}</Badge></> : '—'}</td>
                    <td className="actions">{e.attendance_recorded || e.grade?.midterm != null || e.grade?.final != null
                      ? <span className="sub">{e.attendance_recorded ? 'Attendance recorded' : 'Grades recorded'}</span>
                      : <button className="btn sm danger" onClick={() => remove(e)}>Delete</button>}</td>
                  </tr>
                ))}
            </tbody>
          </table>
        </div>
      </div>
    </>
  );
}
