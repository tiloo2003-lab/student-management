import Icon from './Icon';

export default function SearchField({ label, value, onChange }) {
  return (
    <label className="search-field">
      <Icon name="search" width="18" height="18" />
      <input type="search" aria-label={label} placeholder={label} value={value} onChange={(e) => onChange(e.target.value)} />
    </label>
  );
}
