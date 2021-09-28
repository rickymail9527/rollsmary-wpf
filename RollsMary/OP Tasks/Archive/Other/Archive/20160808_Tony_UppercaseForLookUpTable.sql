SELECT * FROM dbo.mLookUp AS mlu WHERE wType = 'GameType' OR wType = 'Gametype'
COLLATE sql_latin1_general_cp1_cs_as


IF(SELECT COUNT(*) FROM dbo.mLookUp AS mlu WHERE wType = 'GameType' OR wType = 'Gametype' COLLATE sql_latin1_general_cp1_cs_as)!=0
BEGIN
UPDATE dbo.mLookUp SET wType = 'GAMETYPE' WHERE wType = 'GameType' OR wType = 'Gametype'
COLLATE sql_latin1_general_cp1_cs_as
END