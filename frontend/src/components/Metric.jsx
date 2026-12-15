import { Link } from 'react-router-dom';
import Icon from './Icon';

export default function Metric({ icon, value, label, to }) {
  const Tag = to ? Link : 'div';
  return (
    <Tag to={to} className="card stat">
      <div className="ico"><Icon name={icon} width="23" height="23" /></div>
      <div><div className="lbl">{label}</div><div className="num">{value ?? '—'}</div></div>
      {to && <Icon name="right" className="stat-arrow" width="16" height="16" />}
    </Tag>
  );
}
