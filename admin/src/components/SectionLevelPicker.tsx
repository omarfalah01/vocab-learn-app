import { useEffect, useState } from 'react';
import type { Section } from '../lib/api';
import { SelectField } from './ui';

interface SectionLevelPickerProps {
  sections: Section[];
  levelId: number;
  onChange: (levelId: number) => void;
}

/**
 * Two cascading selects — section, then level — instead of one flat dropdown
 * listing every level from every section at once. Picking a section narrows
 * the level list to just its own levels; changing section resets the level
 * choice so a stale selection from a different section can't linger.
 */
export function SectionLevelPicker({ sections, levelId, onChange }: SectionLevelPickerProps) {
  const currentLevel = sections.flatMap((s) => s.levels).find((l) => l.id === levelId);
  const [sectionId, setSectionId] = useState<number>(currentLevel?.sectionId ?? sections[0]?.id ?? 0);

  const section = sections.find((s) => s.id === sectionId);
  const levelsInSection = section?.levels ?? [];

  // Keep the section selector in sync if the level changes from outside
  // (e.g. loading an existing exercise for editing lands on a different section).
  useEffect(() => {
    if (currentLevel && currentLevel.sectionId !== sectionId) {
      setSectionId(currentLevel.sectionId);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [levelId]);

  function handleSectionChange(next: number) {
    setSectionId(next);
    const firstLevel = sections.find((s) => s.id === next)?.levels[0];
    if (firstLevel) onChange(firstLevel.id);
  }

  return (
    <>
      <SelectField
        label="Section"
        value={sectionId}
        onChange={handleSectionChange}
        options={sections.map((s) => ({ value: s.id, label: s.title }))}
      />
      <SelectField
        label="Level"
        value={levelId}
        onChange={onChange}
        options={levelsInSection.map((l) => ({ value: l.id, label: `${l.code} — ${l.name}` }))}
        placeholder={levelsInSection.length ? undefined : 'No levels in this section'}
      />
    </>
  );
}
