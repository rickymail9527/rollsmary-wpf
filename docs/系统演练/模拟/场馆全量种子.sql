-- 场馆全量种子（干净 Docker / 空结构库）
-- docs/系统演练/模拟/场馆全量种子.sql
-- 依据：util.spzCreateCompany 头注释 + Company_List.xlsx + OP Tasks CreateComp 残留
-- 共 45 家 mCompany；每家 1 厅 mCage（CageCodeIn=CompNo*1e8+1）；关触发器
-- 非生产数据；Company_List 部分 CompNo 与 spz/CreateComp 有漂移，本脚本以 spz+CreateComp 为准

SET NOCOUNT ON;
USE RollsMary;

DISABLE TRIGGER trmCompanyLog ON dbo.mCompany;
DISABLE TRIGGER trmCompanyDelete ON dbo.mCompany;

DECLARE @now datetime2 = SYSDATETIME();

/* 主档：mCompany */
IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=10)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  1000000001, 10, N'星際', N'Star World', N'星', 10, 'HKD', 'macau', 'A',
  1, 0, 1, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 1
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=15)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  1500000001, 15, N'蘭桂坊', N'LKF', N'蘭', 15, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', NULL
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=16)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  1600000001, 16, N'MGM', N'MGM', N'MGM', 16, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 7
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=17)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  1700000001, 17, N'星際3f', N'Star 3/F', N'星3', 17, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', NULL
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=18)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  1800000001, 18, N'永利3', N'Wynn 3', N'永3', 18, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 5
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=19)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  1900000001, 19, N'MGM33', N'MGM33', N'M33', 19, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', NULL
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=20)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  2000000001, 20, N'星際(營運)', N'Star(S)', N'星運', 20, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', NULL
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=21)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  2100000001, 21, N'銀河', N'Galaxy', N'銀', 21, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 11
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=22)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  2200000001, 22, N'永利鉅星', N'WynnStar', N'永鉅', 22, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', NULL
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=23)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  2300000001, 23, N'四季', N'FourSeason', N'四季', 23, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 14
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=24)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  2400000001, 24, N'銀河2', N'Galaxy2', N'銀2', 24, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', NULL
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=25)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  2500000001, 25, N'凱旋門21f', N'L''Arc 21F', N'凱21', 25, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 2
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=26)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  2600000001, 26, N'凱旋門1f', N'L''Arc 1F', N'凱1', 26, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 16
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=27)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  2700000001, 27, N'新濠天地30', N'COD30', N'COD30', 27, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 18
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=28)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  2800000001, 28, N'金沙城', N'Sands Cotai', N'金城', 28, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 17
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=29)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  2900000001, 29, N'銀河3', N'Galaxy3', N'銀3', 29, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 55
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=30)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  3000000001, 30, N'卡卡灣', N'City of Dreams Manila', N'卡卡', 200, 'PHP', 'philippines', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'B', 'philip01', 'China Standard Time', 'PHP,HKD,CNY', N'', '', 44
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=31)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  3100000001, 31, N'澳洲墨爾本', N'Melbourne', N'墨爾', 300, 'AUD', 'australia', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'aust01', 'AUS Eastern Standard Time', 'AUD,HKD,CNY', N'', '', 37
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=32)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  3200000001, 32, N'澳洲墨爾本HKD', N'Melbourne HKD', N'墨H', 301, 'HKD', 'australia', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'aust01', 'AUS Eastern Standard Time', 'HKD,AUD,CNY', N'', '', NULL
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=33)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  3300000001, 33, N'晨麗1', N'Solaire1', N'晨1', 210, 'PHP', 'philippines', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'B', 'philip01', 'China Standard Time', 'PHP,HKD,CNY', N'', '', 49
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=34)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  3400000001, 34, N'晨麗2', N'Solaire2', N'晨2', 212, 'PHP', 'philippines', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'B', 'philip01', 'China Standard Time', 'PHP,HKD,CNY', N'', '', 50
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=35)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  3500000001, 35, N'韓國華克', N'Walkerhill', N'華克', 220, 'KRW', 'korea', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'C', 'kor01', 'Korea Standard Time', 'KRW,HKD,CNY', N'', '', 36
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=36)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  3600000001, 36, N'COD1', N'COD1', N'COD1', 214, 'PHP', 'philippines', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'B', 'philip01', 'China Standard Time', 'PHP,HKD,CNY', N'', '', 51
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=37)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  3700000001, 37, N'COD2', N'COD2', N'COD2', 215, 'PHP', 'philippines', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'B', 'philip01', 'China Standard Time', 'PHP,HKD,CNY', N'', '', NULL
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=38)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  3800000001, 38, N'晨麗撲克王', N'Solaire Poker', N'晨撲', 218, 'PHP', 'philippines', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'B', 'philip01', 'China Standard Time', 'PHP,HKD,CNY', N'', '', 65
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=39)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  3900000001, 39, N'晨麗3', N'Solaire3', N'晨3', 216, 'PHP', 'manila', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'E', 'philip02', 'China Standard Time', 'PHP,HKD,CNY', N'', '', 69
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=40)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  4000000001, 40, N'新葡京', N'Grand Lisboa', N'葡', 40, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 9
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=41)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  4100000001, 41, N'索菲特', N'Sofitel', N'索菲', 217, 'PHP', 'manila', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'E', 'philip02', 'China Standard Time', 'PHP,HKD,CNY', N'', '', 71
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=42)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  4200000001, 42, N'韓國仁川', N'Korea Incheon', N'仁川', 222, 'KRW', 'korea', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'C', 'kor01', 'Korea Standard Time', 'KRW,CNY', N'', '', 74
);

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

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=50)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  5000000001, 50, N'威尼斯人', N'Venetian', N'威', 50, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 12
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=51)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  5100000001, 51, N'越南皇冠', N'Crowne Plaza Danang', N'越皇', 270, 'HKD', 'vietnam', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'F', 'viet01', 'SE Asia Standard Time', 'HKD,CNY', N'', '', NULL
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=52)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  5200000001, 52, N'柬埔寨金界', N'NagaWorld', N'金界', 400, 'CNY', 'cambodia', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'G', 'camb01', 'SE Asia Standard Time', 'HKD,CNY,USD', N'', '', NULL
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=53)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  5300000001, 53, N'悉尼星城', N'Star City', N'星城', 410, 'AUD', 'australia', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'aust01', 'AUS Eastern Standard Time', 'AUD,HKD,CNY', N'', '', 79
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=60)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  6000000001, 60, N'永利1', N'Wynn 1', N'永1', 60, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', NULL
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=61)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  6100000001, 61, N'永利', N'Wynn', N'永利', 61, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 47
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=62)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  6200000001, 62, N'撲克王', N'Poker King', N'撲王', 62, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 54
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=70)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  7000000001, 70, N'永利2', N'Wynn 2', N'永2', 70, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 4
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=80)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  8000000001, 80, N'金沙', N'Sands', N'金沙', 80, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 30
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=85)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  8500000001, 85, N'新濠鋒', N'Altira', N'鋒', 85, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 41
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=86)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  8600000001, 86, N'MGM2', N'MGM2', N'MGM2', 86, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 46
);

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=90)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  9000000001, 90, N'皇冠', N'CROWN', N'皇冠', 90, 'HKD', 'macau', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'A', 'mac01', 'China Standard Time', 'HKD,CNY', N'', '', 13
);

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

IF NOT EXISTS (SELECT 1 FROM mCompany WHERE wCompNo=96)
INSERT INTO mCompany (
  RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus,
  wCageCount, wDrinkGrp, wMain, wUpdBy, wUpdDt, wHaveStaff, wHavePlaceStaff,
  wLocationCode, wLocationGrp, wTimeZoneId, wCurrCodeAvailable, wCity, wPitTel, wRoomId
) VALUES (
  9600000001, 96, N'菲律賓中央賬房', N'Philippine Center 96', N'菲中96', 96, 'PHP', 'manila', 'A',
  1, 0, 0, 1000000000, @now, 1, 1,
  'E', 'philip02', 'China Standard Time', 'PHP,HKD', N'', '', NULL
);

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

/* 厅柜：mCage 每家 001 */
IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='1000000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (1000000001, 10, '001', '1000000001', N'星際', N'Star World Cage', 'A', 1000000000, @now, N'星');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='1500000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (1500000001, 15, '001', '1500000001', N'蘭桂坊', N'LKF Cage', 'A', 1000000000, @now, N'蘭');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='1600000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (1600000001, 16, '001', '1600000001', N'MGM', N'MGM Cage', 'A', 1000000000, @now, N'MGM');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='1700000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (1700000001, 17, '001', '1700000001', N'星際3f', N'Star 3/F Cage', 'A', 1000000000, @now, N'星3');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='1800000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (1800000001, 18, '001', '1800000001', N'永利3', N'Wynn 3 Cage', 'A', 1000000000, @now, N'永3');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='1900000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (1900000001, 19, '001', '1900000001', N'MGM33', N'MGM33 Cage', 'A', 1000000000, @now, N'M33');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='2000000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (2000000001, 20, '001', '2000000001', N'星際(營運)', N'Star(S) Cage', 'A', 1000000000, @now, N'星運');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='2100000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (2100000001, 21, '001', '2100000001', N'銀河', N'Galaxy Cage', 'A', 1000000000, @now, N'銀');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='2200000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (2200000001, 22, '001', '2200000001', N'永利鉅星', N'WynnStar Cage', 'A', 1000000000, @now, N'永鉅');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='2300000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (2300000001, 23, '001', '2300000001', N'四季', N'FourSeason Cage', 'A', 1000000000, @now, N'四季');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='2400000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (2400000001, 24, '001', '2400000001', N'銀河2', N'Galaxy2 Cage', 'A', 1000000000, @now, N'銀2');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='2500000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (2500000001, 25, '001', '2500000001', N'凱旋門21f', N'L''Arc 21F Cage', 'A', 1000000000, @now, N'凱21');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='2600000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (2600000001, 26, '001', '2600000001', N'凱旋門1f', N'L''Arc 1F Cage', 'A', 1000000000, @now, N'凱1');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='2700000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (2700000001, 27, '001', '2700000001', N'新濠天地30', N'COD30 Cage', 'A', 1000000000, @now, N'COD30');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='2800000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (2800000001, 28, '001', '2800000001', N'金沙城', N'Sands Cotai Cage', 'A', 1000000000, @now, N'金城');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='2900000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (2900000001, 29, '001', '2900000001', N'銀河3', N'Galaxy3 Cage', 'A', 1000000000, @now, N'銀3');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='3000000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (3000000001, 30, '001', '3000000001', N'卡卡灣', N'City of Dreams Manila Cage', 'A', 1000000000, @now, N'卡卡');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='3100000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (3100000001, 31, '001', '3100000001', N'澳洲墨爾本', N'Melbourne Cage', 'A', 1000000000, @now, N'墨爾');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='3200000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (3200000001, 32, '001', '3200000001', N'澳洲墨爾本HKD', N'Melbourne HKD Cage', 'A', 1000000000, @now, N'墨H');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='3300000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (3300000001, 33, '001', '3300000001', N'晨麗1', N'Solaire1 Cage', 'A', 1000000000, @now, N'晨1');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='3400000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (3400000001, 34, '001', '3400000001', N'晨麗2', N'Solaire2 Cage', 'A', 1000000000, @now, N'晨2');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='3500000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (3500000001, 35, '001', '3500000001', N'韓國華克', N'Walkerhill Cage', 'A', 1000000000, @now, N'華克');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='3600000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (3600000001, 36, '001', '3600000001', N'COD1', N'COD1 Cage', 'A', 1000000000, @now, N'COD1');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='3700000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (3700000001, 37, '001', '3700000001', N'COD2', N'COD2 Cage', 'A', 1000000000, @now, N'COD2');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='3800000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (3800000001, 38, '001', '3800000001', N'晨麗撲克王', N'Solaire Poker Cage', 'A', 1000000000, @now, N'晨撲');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='3900000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (3900000001, 39, '001', '3900000001', N'晨麗3', N'Solaire3 Cage', 'A', 1000000000, @now, N'晨3');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='4000000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (4000000001, 40, '001', '4000000001', N'新葡京', N'Grand Lisboa Cage', 'A', 1000000000, @now, N'葡');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='4100000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (4100000001, 41, '001', '4100000001', N'索菲特', N'Sofitel Cage', 'A', 1000000000, @now, N'索菲');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='4200000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (4200000001, 42, '001', '4200000001', N'韓國仁川', N'Korea Incheon Cage', 'A', 1000000000, @now, N'仁川');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='4300000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (4300000001, 43, '001', '4300000001', N'OKADA', N'OKADA Cage', 'A', 1000000000, @now, N'OKADA');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='5000000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (5000000001, 50, '001', '5000000001', N'威尼斯人', N'Venetian Cage', 'A', 1000000000, @now, N'威');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='5100000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (5100000001, 51, '001', '5100000001', N'越南皇冠', N'Crowne Plaza Danang Cage', 'A', 1000000000, @now, N'越皇');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='5200000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (5200000001, 52, '001', '5200000001', N'柬埔寨金界', N'NagaWorld Cage', 'A', 1000000000, @now, N'金界');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='5300000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (5300000001, 53, '001', '5300000001', N'悉尼星城', N'Star City Cage', 'A', 1000000000, @now, N'星城');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='6000000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (6000000001, 60, '001', '6000000001', N'永利1', N'Wynn 1 Cage', 'A', 1000000000, @now, N'永1');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='6100000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (6100000001, 61, '001', '6100000001', N'永利', N'Wynn Cage', 'A', 1000000000, @now, N'永利');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='6200000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (6200000001, 62, '001', '6200000001', N'撲克王', N'Poker King Cage', 'A', 1000000000, @now, N'撲王');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='7000000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (7000000001, 70, '001', '7000000001', N'永利2', N'Wynn 2 Cage', 'A', 1000000000, @now, N'永2');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='8000000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (8000000001, 80, '001', '8000000001', N'金沙', N'Sands Cage', 'A', 1000000000, @now, N'金沙');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='8500000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (8500000001, 85, '001', '8500000001', N'新濠鋒', N'Altira Cage', 'A', 1000000000, @now, N'鋒');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='8600000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (8600000001, 86, '001', '8600000001', N'MGM2', N'MGM2 Cage', 'A', 1000000000, @now, N'MGM2');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='9000000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (9000000001, 90, '001', '9000000001', N'皇冠', N'CROWN Cage', 'A', 1000000000, @now, N'皇冠');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='9500000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (9500000001, 95, '001', '9500000001', N'中央賬房', N'Central Cage Cage', 'A', 1000000000, @now, N'中央');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='9600000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (9600000001, 96, '001', '9600000001', N'菲律賓中央賬房', N'Philippine Center 96 Cage', 'A', 1000000000, @now, N'菲中96');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='9700000001')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (9700000001, 97, '001', '9700000001', N'菲律賓中央帳房', N'Philippine Center Cage', 'A', 1000000000, @now, N'菲中央');

IF NOT EXISTS (SELECT 1 FROM mCage WHERE wCageCodeIn='1000000002')
INSERT INTO mCage (RowID, wCompNo, wCageCode, wCageCodeIn, wCName, wEName, wStatus, wUpdBy, wUpdDt, wShortName)
VALUES (1000000002, 10, '002', '1000000002', N'星際異型', N'Star Alt', 'A', 1000000000, @now, N'星2');

ENABLE TRIGGER trmCompanyLog ON dbo.mCompany;
ENABLE TRIGGER trmCompanyDelete ON dbo.mCompany;

-- mSysTable 中央账房 / 默认公司
DISABLE TRIGGER trmSysTableLog ON dbo.mSysTable;
DISABLE TRIGGER trmSysTableUpdate ON dbo.mSysTable;
SET IDENTITY_INSERT dbo.mSysTable ON;
IF NOT EXISTS (SELECT 1 FROM mSysTable WHERE wItemCode='CENTRALCAGE_ID')
INSERT INTO mSysTable (RowID, wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp)
VALUES (207, 'CENTRALCAGE_ID', N'Central Cage Id', N'95', 'COMP_CTRL', 0, 1, '');
ELSE UPDATE mSysTable SET wValue=N'95' WHERE wItemCode='CENTRALCAGE_ID';
UPDATE mSysTable SET wValue=N'10' WHERE wItemCode='COMPNO';
UPDATE mSysTable SET wValue=N'1000000001' WHERE wItemCode='CAGECODEIN';
SET IDENTITY_INSERT dbo.mSysTable OFF;
ENABLE TRIGGER trmSysTableLog ON dbo.mSysTable;
ENABLE TRIGGER trmSysTableUpdate ON dbo.mSysTable;

SELECT COUNT(*) AS CompanyCount FROM mCompany;
SELECT COUNT(*) AS CageCount FROM mCage;
SELECT wCompNo, wCName, wEName, wLocationGrp, wCurrCode FROM mCompany ORDER BY wCompNo;
GO
