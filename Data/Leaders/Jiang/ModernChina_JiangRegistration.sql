-- =============================================================
-- Jiang Zemin: leader registration
-- Leader-specific gameplay lives under Data/Leaders/Jiang/.
-- =============================================================

INSERT INTO CivilizationLeaders (CivilizationType, LeaderType, CapitalName) VALUES
  ('CIVILIZATION_MODERN_CHINA', 'LEADER_JIANG', 'LOC_CITY_NAME_MC_1');

INSERT INTO Leaders (LeaderType, Name, Sex, InheritFrom, SceneLayers) VALUES
  ('LEADER_JIANG', 'LOC_LEADER_JIANG_NAME', 'Male', 'LEADER_DEFAULT', 4);

-- Reuse Qin Shi Huang's quote audio until dedicated voice assets exist.
INSERT INTO LeaderQuotes (LeaderType, Quote, QuoteAudio)
  SELECT 'LEADER_JIANG', 'LOC_LEADER_JIANG_QUOTE', QuoteAudio
  FROM LeaderQuotes WHERE LeaderType = 'LEADER_QIN';

INSERT INTO Traits (TraitType, Name, Description) VALUES
  ('TRAIT_LEADER_JIANG_THREE_REPRESENTS',
   'LOC_TRAIT_LEADER_JIANG_THREE_REPRESENTS_NAME',
   'LOC_TRAIT_LEADER_JIANG_THREE_REPRESENTS_DESCRIPTION'),
  ('TRAIT_LEADER_JIANG_J10',
   NULL,
   NULL);

INSERT INTO LeaderTraits (LeaderType, TraitType) VALUES
  ('LEADER_JIANG', 'TRAIT_LEADER_JIANG_THREE_REPRESENTS'),
  ('LEADER_JIANG', 'TRAIT_LEADER_JIANG_J10'),
  ('LEADER_JIANG', 'TRAIT_LEADER_SCIENCE_MAJOR_CIV'),
  ('LEADER_JIANG', 'TRAIT_LEADER_LOW_RELIGIOUS_PREFERENCE');

INSERT INTO HistoricalAgendas (LeaderType, AgendaType) VALUES
  ('LEADER_JIANG', 'AGENDA_TECHNOPHILE');

-- Portrait and background are both derived from Jiang's supplied group photo.
INSERT INTO LoadingInfo
  (LeaderType, ForegroundImage, BackgroundImage, LeaderText, PlayDawnOfManAudio)
VALUES
  ('LEADER_JIANG',
   'LEADER_JIANG_NEUTRAL',
   'LEADER_JIANG_BACKGROUND',
   'LOC_LOADING_INFO_LEADER_JIANG',
   0);

INSERT INTO DiplomacyInfo (Type, BackgroundImage) VALUES
  ('LEADER_JIANG', 'LEADER_JIANG_BACKGROUND');
