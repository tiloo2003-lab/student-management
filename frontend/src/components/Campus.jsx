function Tree({ x, y, scale = 1, shade = '#279486' }) {
  return <g transform={`translate(${x} ${y}) scale(${scale})`}>
    <path d="M0 0C-25 0-20-45 0-61C20-45 25 0 0 0" fill={shade} />
    <path d="M0 15v-56M0-8l-9-11M0-18l7-9" stroke="#15577a" strokeWidth="2" strokeLinecap="round" fill="none" />
  </g>;
}

function Wing({ x }) {
  return <g transform={`translate(${x},91)`}>
    <path fill="#adc8fa" d="M-15 13h127v85H-15z" />
    <path fill="#e6efff" d="M0 0h122v105H0z" />
    <path fill="#5589e9" d="M-5 0h127v7H-5zM-5 46h127v4H-5z" />
    {[0, 1, 2, 3, 4].map((n) => <g key={n} transform={`translate(${n * 22 + 9},15)`}>
      <path d="M0 0h14v24H0zM0 43h14v30H0z" fill="#4177cf" />
      <path d="M0 24 14 0v24ZM0 73l14-30v30Z" fill="#719eed" />
      <path d="M7 0v24M0 8h14M7 43v30M0 51h14" stroke="#d4e6ff" strokeWidth="1.4" />
    </g>)}
  </g>;
}

export default function Campus() {
  return (
    <svg className="campus-art" viewBox="0 0 520 204" fill="none" aria-hidden="true">
      <circle cx="398" cy="63" r="38" fill="#ffda82" />
      <path d="M29 82q2-10 13-10a18 18 0 0 1 34 0q17-5 20 10Zm283-46q2-8 9-7a13 13 0 0 1 24-1q12-3 14 8Zm110 25q1-8 13-10a20 20 0 0 1 38-1q13-2 19 11Z" fill="white" opacity=".86" />
      <path d="M0 190Q80 92 172 130T360 113Q463 62 520 96V204H0Z" fill="#a8caff" opacity=".58" />
      <path d="M0 204Q105 105 201 164T390 157Q480 97 520 115V204Z" fill="#7eacf5" opacity=".6" />
      <path d="M99 41q6-2 10 5 4-7 11-6m17 16q6-1 8 4 4-6 9-5m267-30q6-2 10 4 4-7 10-5" stroke="#3967b6" strokeWidth="2.2" strokeLinecap="round" />
      <Tree x={118} y={163} scale={1.12} shade="#55babe" />
      <Tree x={464} y={146} shade="#5da6e8" />
      <Wing x={121} /><Wing x={318} />
      <path d="M278 50V9" stroke="#284f94" strokeWidth="2.4" />
      <path d="M279 10q9-5 19 0t18 0v19q-9 5-18 0t-19 0Z" fill="#2962dc" />
      <path d="M197 93h162v99H197z" fill="#bcd4fc" />
      <path d="M204 96h148v97H204z" fill="#79a5f1" />
      {[224, 260, 296].map((x) => <path key={x} d={`M${x} 190v-54a18 18 0 0 1 36 0v54z`} fill="#2859b8" />)}
      <path d="M264 188v-44a14 14 0 0 1 28 0v44" fill="#739deb" stroke="#d1e1fa" strokeWidth="2" />
      <path d="M278 130v58m-14-44h28" stroke="#d1e1fa" strokeWidth="2" />
      {[205, 252, 290, 337].map((x) => <g key={x} transform={`translate(${x},102)`}>
        <path d="M0 0h14v86H0z" fill="white" />
        <path d="M10 0h4v86h-4z" fill="#dce9ff" />
        <path d="M-3 0h20v7H-3zm0 80h20v6H-3z" fill="#eaf2ff" />
      </g>)}
      <path d="m181 93 97-55 97 55v7H181z" fill="#316bd7" />
      <path d="m191 94 87-49 87 49zM189 94h178v10H189z" fill="white" />
      <path d="m211 89 67-37 67 37z" fill="#c3dcff" />
      <circle cx="278" cy="76" r="12.5" fill="white" stroke="#376ac6" strokeWidth="3" />
      <path d="M278 69v7l5 3" stroke="#204691" strokeWidth="2" strokeLinecap="round" />
      <path fill="#fff" d="M195 188h166v6H195zm-7 8h180v6H188z" />
      <path fill="#6795e3" d="M188 193h180v4H188zm-8 8h196v4H180z" />
      <Tree x={86} y={181} shade="#71c3af" /><Tree x={118} y={183} scale={1.25} />
      <Tree x={429} y={183} scale={1.16} shade="#54baa6" /><Tree x={463} y={177} scale={1.6} />
      <path d="M16 204q28-19 49-11 12-28 43-13 15-24 42-2 24-10 39 26zm350 0q5-26 31-20 10-24 34-7 26-22 45-3 9-20 44-16v46Z" fill="#449999" />
      <path d="M57 204q9-16 25-9 28-19 43-2 24-8 35 11zm332 0q24-20 41-10 28-25 49-5 25-12 41 0v15z" fill="#246e83" />
    </svg>
  );
}
