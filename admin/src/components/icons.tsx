// Inline stroke icons. One tiny component instead of an icon dependency —
// every glyph is a 24×24 path drawn with `currentColor`, so icons take their
// color and size from wherever they're placed.

export type IconName =
  | 'overview'
  | 'sections'
  | 'levels'
  | 'exercises'
  | 'words'
  | 'plus'
  | 'search'
  | 'chevronRight'
  | 'chevronUp'
  | 'chevronDown'
  | 'arrowRight'
  | 'refresh'
  | 'sun'
  | 'moon'
  | 'menu'
  | 'close'
  | 'upload'
  | 'play'
  | 'trash'
  | 'edit'
  | 'check'
  | 'alert'
  | 'info'
  | 'video'
  | 'audio'
  | 'sparkle'
  | 'inbox'
  | 'code';

const PATHS: Record<IconName, string> = {
  overview: 'M4 13h7V4H4v9Zm0 7h7v-4H4v4Zm9 0h7v-9h-7v9Zm0-16v4h7V4h-7Z',
  sections: 'M12 3 3 8l9 5 9-5-9-5Zm-9 9 9 5 9-5M3 16l9 5 9-5',
  levels: 'M8 6h13M8 12h13M8 18h13M3.5 6h.01M3.5 12h.01M3.5 18h.01',
  exercises:
    'M9 3H5a2 2 0 0 0-2 2v4a2 2 0 0 0 2 2h4a2 2 0 0 0 2-2V5a2 2 0 0 0-2-2Zm10 10h-4a2 2 0 0 0-2 2v4a2 2 0 0 0 2 2h4a2 2 0 0 0 2-2v-4a2 2 0 0 0-2-2ZM7 15v4m-2-2h4m8-14 3 3-3 3-3-3 3-3Z',
  words: 'M4 19.5V6a2 2 0 0 1 2-2h13v16H6.5A2.5 2.5 0 0 0 4 19.5Zm0 0A2.5 2.5 0 0 1 6.5 17H19',
  plus: 'M12 5v14M5 12h14',
  search: 'M11 19a8 8 0 1 0 0-16 8 8 0 0 0 0 16Zm10 2-4.35-4.35',
  chevronRight: 'm9 6 6 6-6 6',
  chevronUp: 'm6 15 6-6 6 6',
  chevronDown: 'm6 9 6 6 6-6',
  arrowRight: 'M5 12h14m-6-6 6 6-6 6',
  refresh: 'M21 12a9 9 0 1 1-2.64-6.36M21 3v6h-6',
  sun: 'M12 17a5 5 0 1 0 0-10 5 5 0 0 0 0 10Zm0-14v2m0 14v2M5.6 5.6l1.4 1.4m10 10 1.4 1.4M3 12h2m14 0h2M5.6 18.4 7 17m10-10 1.4-1.4',
  moon: 'M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8Z',
  menu: 'M4 6h16M4 12h16M4 18h16',
  close: 'M18 6 6 18M6 6l12 12',
  upload: 'M12 16V4m0 0L7.5 8.5M12 4l4.5 4.5M4 16v2a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-2',
  play: 'M6 4.5v15l13-7.5-13-7.5Z',
  trash: 'M4 7h16M9 7V5a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2m3 0-.8 12a2 2 0 0 1-2 1.9H8.8a2 2 0 0 1-2-1.9L6 7',
  edit: 'M4 20h4L19 9a2.1 2.1 0 0 0-3-3L5 17v3Zm10.5-12.5 3 3',
  check: 'm4 12.5 5 5L20 6.5',
  alert: 'M12 8v5m0 3h.01M12 3 2 20h20L12 3Z',
  info: 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Zm0-9v5m0-9h.01',
  video: 'M3 7a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V7Zm12 4 6-4v10l-6-4',
  audio: 'M11 5 6 9H3v6h3l5 4V5Zm4.5 3.5a5 5 0 0 1 0 7m3-10a9 9 0 0 1 0 13',
  sparkle: 'M12 3l1.9 5.1L19 10l-5.1 1.9L12 17l-1.9-5.1L5 10l5.1-1.9L12 3Zm7 8.5.8 2.2 2.2.8-2.2.8-.8 2.2-.8-2.2-2.2-.8 2.2-.8.8-2.2Z',
  inbox: 'M4 13h4l2 3h4l2-3h4M4 13 6 5h12l2 8v5a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2v-5Z',
  code: 'm8 6-5 6 5 6m8-12 5 6-5 6',
};

interface IconProps {
  name: IconName;
  size?: number;
  className?: string;
}

export function Icon({ name, size = 17, className }: IconProps) {
  return (
    <svg
      className={className ? `icon ${className}` : 'icon'}
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={1.7}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      focusable="false"
    >
      <path d={PATHS[name]} />
    </svg>
  );
}

/** Icon that stands in for an exercise type, keyed by its `type` string. */
export function exerciseIcon(type: string): IconName {
  if (type.startsWith('listen')) return 'audio';
  if (type === 'watch') return 'video';
  if (type === 'chat_simulation') return 'inbox';
  if (type.includes('spelling') || type.includes('letters') || type.includes('word')) return 'words';
  if (type.includes('sentence') || type.includes('arrange') || type.includes('tap')) return 'levels';
  return 'exercises';
}
