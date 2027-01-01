-- =============================================================
-- Jiang Zemin: J-10, a leader-specific replacement for the Jet Fighter
-- =============================================================

DROP TABLE IF EXISTS temp.MC_JIANG_J10_TEMPLATE;
CREATE TEMP TABLE MC_JIANG_J10_TEMPLATE AS
  SELECT * FROM Units WHERE UnitType = 'UNIT_JET_FIGHTER';

UPDATE MC_JIANG_J10_TEMPLATE
  SET UnitType = 'UNIT_JIANG_J10',
      Name = 'LOC_UNIT_JIANG_J10_NAME',
      Description = 'LOC_UNIT_JIANG_J10_DESCRIPTION',
      TraitType = 'TRAIT_LEADER_JIANG_J10';

INSERT OR REPLACE INTO Units
  SELECT * FROM MC_JIANG_J10_TEMPLATE;
DROP TABLE temp.MC_JIANG_J10_TEMPLATE;

INSERT OR REPLACE INTO UnitReplaces
  (CivUniqueUnitType, ReplacesUnitType)
VALUES
  ('UNIT_JIANG_J10', 'UNIT_JET_FIGHTER');

INSERT INTO UnitAiInfos (UnitType, AiType)
  SELECT 'UNIT_JIANG_J10', AiType
  FROM UnitAiInfos
  WHERE UnitType = 'UNIT_JET_FIGHTER';

INSERT INTO TypeTags (Type, Tag) VALUES
  ('UNIT_JIANG_J10', 'CLASS_AIRCRAFT'),
  ('UNIT_JIANG_J10', 'CLASS_AIR_FIGHTER');
