-- J-10 inherits the Jet Fighter's Gathering Storm resource model.
INSERT INTO Units_XP2
  (UnitType, ResourceMaintenanceAmount, ResourceCost, ResourceMaintenanceType,
   TourismBomb, CanEarnExperience, TourismBombPossible,
   CanFormMilitaryFormation, MajorCivOnly, CanCauseDisasters, CanSacrificeUnits)
SELECT
  'UNIT_JIANG_J10', ResourceMaintenanceAmount, ResourceCost, ResourceMaintenanceType,
  TourismBomb, CanEarnExperience, TourismBombPossible,
  CanFormMilitaryFormation, MajorCivOnly, CanCauseDisasters, CanSacrificeUnits
FROM Units_XP2
WHERE UnitType = 'UNIT_JET_FIGHTER';
