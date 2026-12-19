export const weekday = date => (new Date(date + 'T00:00:00Z').getUTCDay() + 6) % 7 + 2;

export function attendanceWindow(data, now = new Date()) {
  if (!data) return { firstDate: '', lastDate: '', latest: '' };

  // The earlier demo API only supplies the semester name and current flag.
  const { semester, day_of_week: day } = data.course;
  const today = data.school_today || now.toLocaleDateString('sv-SE', { timeZone: 'Asia/Ho_Chi_Minh' });
  const firstDate = semester.start_date || '';
  const lastDate = semester.end_date && semester.end_date < today ? semester.end_date : today;
  const date = new Date(lastDate + 'T00:00:00Z');
  if (day) date.setUTCDate(date.getUTCDate() - (weekday(lastDate) - day + 7) % 7);
  const latest = date.toISOString().slice(0, 10);
  return { firstDate, lastDate, latest: latest >= firstDate ? latest : '' };
}
