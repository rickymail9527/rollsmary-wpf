-- 场馆最小种子（干净 Docker / 空结构库）
-- docs/系统演练/模拟/场馆最小种子.sql
-- 依据：注释账本 场馆与公司.md · CreateComp/Easywin/requestLogs 样例键
-- 仅结构已齐、业务行≈0 时使用；关触发器后插入；非生产数据
-- 目标：mCompany + mCage + 关键 mSysTable + 少量 LineGrp

SET NOCOUNT ON;
USE RollsMary;

DISABLE TRIGGER trmCompanyLog ON dbo.mCompany;
DISABLE TRIGGER trmCompanyDelete ON dbo.mCompany;

DECLARE @now datetime2 = SYSDATETIME();

-- 10 星際
IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=10)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  1000000001, 10, N'星際', N'Star World', N'星', 10, 'HKD', 'macau', 'A',
  2, 0, 1, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 1
);
IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='1000000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (1000000001, 10, '001', '1000000001', N'星際', N'Cage', 'A', 1000000000, @now, N'星');
IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='1000000002')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (1000000002, 10, '002', '1000000002', N'星際異型', N'Star Alt', 'A', 1000000000, @now, N'星2');

-- 43 OKADA
IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=43)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  4300000001, 43, N'OKADA', N'OKADA', N'OKADA', 293, 'PHP', 'manila', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'E', 'philip02', 'China Standard Time', 'PHP,HKD,CNY,TWD', N'', '', 76
);
IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='4300000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (4300000001, 43, '001', '4300000001', N'OKADA', N'OKADA Cage', 'A', 1000000000, @now, N'OKADA');

-- 51 越南皇冠
IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=51)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  5100000001, 51, N'越南皇冠', N'Vietnam Crown', N'越皇', 270, 'HKD', 'vietnam', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'F', 'viet01', 'SE Asia Standard Time', 'HKD,CNY', N'', '', NULL
);
IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='5100000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (5100000001, 51, '001', '5100000001', N'越南皇冠', N'VN Crown Cage', 'A', 1000000000, @now, N'越皇');

-- 95 中央賬房
IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=95)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  9500000001, 95, N'中央賬房', N'Central Cage', N'中央', 5, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'C', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', NULL
);
IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='9500000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (9500000001, 95, '001', '9500000001', N'中央賬房', N'Central Cage', 'A', 1000000000, @now, N'中央');

-- 97 菲律賓中央帳房
IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=97)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  9700000001, 97, N'菲律賓中央帳房', N'Philippine Center', N'菲中央', 97, 'PHP', 'manila', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'E', 'philip02', 'China Standard Time', 'PHP,HKD', N'', '', NULL
);
IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='9700000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wShortName)
VALUES (9700000001, 97, '001', '9700000001', N'菲律賓中央帳房', N'Philippine Center', 'A', NULL, 1000000001, '2016-10-02T02:41:48.94', N'菲中央帳房');

ENABLE TRIGGER trmCompanyLog ON dbo.mCompany;
ENABLE TRIGGER trmCompanyDelete ON dbo.mCompany;

-- mSysTable
DISABLE TRIGGER trmSysTableLog ON dbo.mSysTable;
DISABLE TRIGGER trmSysTableUpdate ON dbo.mSysTable;
SET IDENTITY_INSERT dbo.mSysTable ON;
IF NOT EXISTS (SELECT 1 FROM mSysTable WHERE wItemCode='CENTRALCAGE_ID')
INSERT INTO mSysTable (RowID, wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
VALUES (207, 'CENTRALCAGE_ID', N'Central Cage Id', N'95', 'COMP_CTRL', 0, 1, '');
UPDATE mSysTable SET wValue=N'10' WHERE wItemCode='COMPNO';
UPDATE mSysTable SET wValue=N'1000000001' WHERE wItemCode='CAGECODEIN';
SET IDENTITY_INSERT dbo.mSysTable OFF;
ENABLE TRIGGER trmSysTableLog ON dbo.mSysTable;
ENABLE TRIGGER trmSysTableUpdate ON dbo.mSysTable;

SELECT wCompNo, wCName, wLocationGrp FROM mCompany ORDER BY wCompNo;
SELECT wCompNo, wCageCodeIn, wCName FROM mCage ORDER BY wCompNo;
GO
