-- 码房/期/班次最小种子（自治闭环 · 非生产）
-- docs/系统演练/模拟/码房班次最小种子.sql
-- 依据：CreateComp mChip 模板 · Easywin mSettlePeriod/eCompShift 形态
-- 期：202607；班次：今日 open shift 1

SET NOCOUNT ON;
USE RollsMary;
DECLARE @now datetime2 = SYSDATETIME();
DECLARE @today date = CAST(dbo.fnUTC8Now() AS date);

/* mChip：每公司按币种最小筹码集 */
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=10 AND wCageCodeIn='1000000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000001, 10, '1000000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=10 AND wCageCodeIn='1000000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000002, 10, '1000000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=10 AND wCageCodeIn='1000000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000003, 10, '1000000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=15 AND wCageCodeIn='1500000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000004, 15, '1500000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=15 AND wCageCodeIn='1500000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000005, 15, '1500000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=15 AND wCageCodeIn='1500000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000006, 15, '1500000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=16 AND wCageCodeIn='1600000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000007, 16, '1600000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=16 AND wCageCodeIn='1600000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000008, 16, '1600000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=16 AND wCageCodeIn='1600000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000009, 16, '1600000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=17 AND wCageCodeIn='1700000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000010, 17, '1700000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=17 AND wCageCodeIn='1700000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000011, 17, '1700000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=17 AND wCageCodeIn='1700000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000012, 17, '1700000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=18 AND wCageCodeIn='1800000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000013, 18, '1800000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=18 AND wCageCodeIn='1800000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000014, 18, '1800000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=18 AND wCageCodeIn='1800000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000015, 18, '1800000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=19 AND wCageCodeIn='1900000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000016, 19, '1900000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=19 AND wCageCodeIn='1900000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000017, 19, '1900000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=19 AND wCageCodeIn='1900000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000018, 19, '1900000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=20 AND wCageCodeIn='2000000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000019, 20, '2000000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=20 AND wCageCodeIn='2000000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000020, 20, '2000000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=20 AND wCageCodeIn='2000000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000021, 20, '2000000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=21 AND wCageCodeIn='2100000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000022, 21, '2100000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=21 AND wCageCodeIn='2100000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000023, 21, '2100000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=21 AND wCageCodeIn='2100000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000024, 21, '2100000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=22 AND wCageCodeIn='2200000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000025, 22, '2200000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=22 AND wCageCodeIn='2200000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000026, 22, '2200000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=22 AND wCageCodeIn='2200000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000027, 22, '2200000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=23 AND wCageCodeIn='2300000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000028, 23, '2300000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=23 AND wCageCodeIn='2300000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000029, 23, '2300000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=23 AND wCageCodeIn='2300000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000030, 23, '2300000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=24 AND wCageCodeIn='2400000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000031, 24, '2400000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=24 AND wCageCodeIn='2400000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000032, 24, '2400000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=24 AND wCageCodeIn='2400000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000033, 24, '2400000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=25 AND wCageCodeIn='2500000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000034, 25, '2500000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=25 AND wCageCodeIn='2500000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000035, 25, '2500000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=25 AND wCageCodeIn='2500000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000036, 25, '2500000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=26 AND wCageCodeIn='2600000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000037, 26, '2600000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=26 AND wCageCodeIn='2600000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000038, 26, '2600000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=26 AND wCageCodeIn='2600000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000039, 26, '2600000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=27 AND wCageCodeIn='2700000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000040, 27, '2700000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=27 AND wCageCodeIn='2700000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000041, 27, '2700000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=27 AND wCageCodeIn='2700000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000042, 27, '2700000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=28 AND wCageCodeIn='2800000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000043, 28, '2800000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=28 AND wCageCodeIn='2800000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000044, 28, '2800000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=28 AND wCageCodeIn='2800000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000045, 28, '2800000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=29 AND wCageCodeIn='2900000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000046, 29, '2900000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=29 AND wCageCodeIn='2900000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000047, 29, '2900000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=29 AND wCageCodeIn='2900000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000048, 29, '2900000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=30 AND wCageCodeIn='3000000001' AND wChipCode=N'PHPA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000049, 30, '3000000001', N'PHPA', N'披索A', N'PHP A', 'A', NULL, 1000000000, @now, N'PHP', N'PHPA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=30 AND wCageCodeIn='3000000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000050, 30, '3000000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=31 AND wCageCodeIn='3100000001' AND wChipCode=N'AUDA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000051, 31, '3100000001', N'AUDA', N'澳幣A', N'AUD A', 'A', NULL, 1000000000, @now, N'AUD', N'AUDA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=31 AND wCageCodeIn='3100000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000052, 31, '3100000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=32 AND wCageCodeIn='3200000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000053, 32, '3200000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=32 AND wCageCodeIn='3200000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000054, 32, '3200000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=32 AND wCageCodeIn='3200000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000055, 32, '3200000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=33 AND wCageCodeIn='3300000001' AND wChipCode=N'PHPA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000056, 33, '3300000001', N'PHPA', N'披索A', N'PHP A', 'A', NULL, 1000000000, @now, N'PHP', N'PHPA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=33 AND wCageCodeIn='3300000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000057, 33, '3300000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=34 AND wCageCodeIn='3400000001' AND wChipCode=N'PHPA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000058, 34, '3400000001', N'PHPA', N'披索A', N'PHP A', 'A', NULL, 1000000000, @now, N'PHP', N'PHPA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=34 AND wCageCodeIn='3400000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000059, 34, '3400000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=35 AND wCageCodeIn='3500000001' AND wChipCode=N'KRWA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000060, 35, '3500000001', N'KRWA', N'韓幣A', N'KRW A', 'A', NULL, 1000000000, @now, N'KRW', N'KRWA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=35 AND wCageCodeIn='3500000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000061, 35, '3500000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=36 AND wCageCodeIn='3600000001' AND wChipCode=N'PHPA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000062, 36, '3600000001', N'PHPA', N'披索A', N'PHP A', 'A', NULL, 1000000000, @now, N'PHP', N'PHPA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=36 AND wCageCodeIn='3600000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000063, 36, '3600000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=37 AND wCageCodeIn='3700000001' AND wChipCode=N'PHPA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000064, 37, '3700000001', N'PHPA', N'披索A', N'PHP A', 'A', NULL, 1000000000, @now, N'PHP', N'PHPA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=37 AND wCageCodeIn='3700000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000065, 37, '3700000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=38 AND wCageCodeIn='3800000001' AND wChipCode=N'PHPA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000066, 38, '3800000001', N'PHPA', N'披索A', N'PHP A', 'A', NULL, 1000000000, @now, N'PHP', N'PHPA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=38 AND wCageCodeIn='3800000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000067, 38, '3800000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=39 AND wCageCodeIn='3900000001' AND wChipCode=N'PHPA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000068, 39, '3900000001', N'PHPA', N'披索A', N'PHP A', 'A', NULL, 1000000000, @now, N'PHP', N'PHPA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=39 AND wCageCodeIn='3900000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000069, 39, '3900000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=40 AND wCageCodeIn='4000000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000070, 40, '4000000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=40 AND wCageCodeIn='4000000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000071, 40, '4000000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=40 AND wCageCodeIn='4000000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000072, 40, '4000000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=41 AND wCageCodeIn='4100000001' AND wChipCode=N'PHPA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000073, 41, '4100000001', N'PHPA', N'披索A', N'PHP A', 'A', NULL, 1000000000, @now, N'PHP', N'PHPA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=41 AND wCageCodeIn='4100000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000074, 41, '4100000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=42 AND wCageCodeIn='4200000001' AND wChipCode=N'KRWA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000075, 42, '4200000001', N'KRWA', N'韓幣A', N'KRW A', 'A', NULL, 1000000000, @now, N'KRW', N'KRWA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=42 AND wCageCodeIn='4200000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000076, 42, '4200000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=43 AND wCageCodeIn='4300000001' AND wChipCode=N'PHPA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000077, 43, '4300000001', N'PHPA', N'披索A', N'PHP A', 'A', NULL, 1000000000, @now, N'PHP', N'PHPA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=43 AND wCageCodeIn='4300000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000078, 43, '4300000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=50 AND wCageCodeIn='5000000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000079, 50, '5000000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=50 AND wCageCodeIn='5000000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000080, 50, '5000000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=50 AND wCageCodeIn='5000000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000081, 50, '5000000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=51 AND wCageCodeIn='5100000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000082, 51, '5100000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=51 AND wCageCodeIn='5100000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000083, 51, '5100000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=51 AND wCageCodeIn='5100000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000084, 51, '5100000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=52 AND wCageCodeIn='5200000001' AND wChipCode=N'CNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000085, 52, '5200000001', N'CNYA', N'人民幣A', N'CNY A', 'A', NULL, 1000000000, @now, N'CNY', N'CNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=52 AND wCageCodeIn='5200000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000086, 52, '5200000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=53 AND wCageCodeIn='5300000001' AND wChipCode=N'AUDA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000087, 53, '5300000001', N'AUDA', N'澳幣A', N'AUD A', 'A', NULL, 1000000000, @now, N'AUD', N'AUDA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=53 AND wCageCodeIn='5300000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000088, 53, '5300000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=60 AND wCageCodeIn='6000000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000089, 60, '6000000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=60 AND wCageCodeIn='6000000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000090, 60, '6000000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=60 AND wCageCodeIn='6000000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000091, 60, '6000000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=61 AND wCageCodeIn='6100000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000092, 61, '6100000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=61 AND wCageCodeIn='6100000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000093, 61, '6100000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=61 AND wCageCodeIn='6100000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000094, 61, '6100000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=62 AND wCageCodeIn='6200000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000095, 62, '6200000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=62 AND wCageCodeIn='6200000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000096, 62, '6200000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=62 AND wCageCodeIn='6200000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000097, 62, '6200000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=70 AND wCageCodeIn='7000000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000098, 70, '7000000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=70 AND wCageCodeIn='7000000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000099, 70, '7000000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=70 AND wCageCodeIn='7000000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000100, 70, '7000000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=80 AND wCageCodeIn='8000000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000101, 80, '8000000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=80 AND wCageCodeIn='8000000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000102, 80, '8000000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=80 AND wCageCodeIn='8000000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000103, 80, '8000000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=85 AND wCageCodeIn='8500000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000104, 85, '8500000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=85 AND wCageCodeIn='8500000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000105, 85, '8500000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=85 AND wCageCodeIn='8500000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000106, 85, '8500000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=86 AND wCageCodeIn='8600000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000107, 86, '8600000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=86 AND wCageCodeIn='8600000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000108, 86, '8600000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=86 AND wCageCodeIn='8600000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000109, 86, '8600000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=90 AND wCageCodeIn='9000000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000110, 90, '9000000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=90 AND wCageCodeIn='9000000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000111, 90, '9000000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=90 AND wCageCodeIn='9000000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000112, 90, '9000000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=95 AND wCageCodeIn='9500000001' AND wChipCode=N'HKDCNYA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000113, 95, '9500000001', N'HKDCNYA', N'港/人A', N'HKD/CNY A', 'A', NULL, 1000000000, @now, N'HKD,CNY', N'HKDCNYA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=95 AND wCageCodeIn='9500000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000114, 95, '9500000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=95 AND wCageCodeIn='9500000001' AND wChipCode=N'CNYB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000115, 95, '9500000001', N'CNYB', N'人民幣B', N'CNY B', 'A', NULL, 1000000000, @now, N'CNY', N'CNYB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=96 AND wCageCodeIn='9600000001' AND wChipCode=N'PHPA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000116, 96, '9600000001', N'PHPA', N'披索A', N'PHP A', 'A', NULL, 1000000000, @now, N'PHP', N'PHPA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=96 AND wCageCodeIn='9600000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000117, 96, '9600000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=97 AND wCageCodeIn='9700000001' AND wChipCode=N'PHPA')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000118, 97, '9700000001', N'PHPA', N'披索A', N'PHP A', 'A', NULL, 1000000000, @now, N'PHP', N'PHPA', NULL, 0);
IF NOT EXISTS (SELECT 1 FROM mChip WHERE wCompNo=97 AND wCageCodeIn='9700000001' AND wChipCode=N'HKDB')
INSERT INTO mChip (RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType, wRollingRounding)
VALUES (2000000119, 97, '9700000001', N'HKDB', N'港幣B', N'HKD B', 'A', NULL, 1000000000, @now, N'HKD', N'HKDB', NULL, 0);

/* mSettlePeriod：当前月一期 */
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=10 AND wPeriodCodeIn='10_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000001, 10, '10_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '1000000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=15 AND wPeriodCodeIn='15_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000002, 15, '15_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '1500000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=16 AND wPeriodCodeIn='16_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000003, 16, '16_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '1600000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=17 AND wPeriodCodeIn='17_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000004, 17, '17_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '1700000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=18 AND wPeriodCodeIn='18_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000005, 18, '18_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '1800000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=19 AND wPeriodCodeIn='19_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000006, 19, '19_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '1900000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=20 AND wPeriodCodeIn='20_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000007, 20, '20_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '2000000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=21 AND wPeriodCodeIn='21_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000008, 21, '21_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '2100000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=22 AND wPeriodCodeIn='22_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000009, 22, '22_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '2200000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=23 AND wPeriodCodeIn='23_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000010, 23, '23_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '2300000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=24 AND wPeriodCodeIn='24_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000011, 24, '24_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '2400000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=25 AND wPeriodCodeIn='25_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000012, 25, '25_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '2500000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=26 AND wPeriodCodeIn='26_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000013, 26, '26_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '2600000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=27 AND wPeriodCodeIn='27_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000014, 27, '27_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '2700000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=28 AND wPeriodCodeIn='28_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000015, 28, '28_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '2800000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=29 AND wPeriodCodeIn='29_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000016, 29, '29_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '2900000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=30 AND wPeriodCodeIn='30_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000017, 30, '30_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '3000000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=31 AND wPeriodCodeIn='31_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000018, 31, '31_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '3100000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=32 AND wPeriodCodeIn='32_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000019, 32, '32_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '3200000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=33 AND wPeriodCodeIn='33_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000020, 33, '33_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '3300000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=34 AND wPeriodCodeIn='34_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000021, 34, '34_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '3400000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=35 AND wPeriodCodeIn='35_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000022, 35, '35_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '3500000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=36 AND wPeriodCodeIn='36_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000023, 36, '36_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '3600000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=37 AND wPeriodCodeIn='37_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000024, 37, '37_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '3700000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=38 AND wPeriodCodeIn='38_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000025, 38, '38_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '3800000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=39 AND wPeriodCodeIn='39_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000026, 39, '39_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '3900000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=40 AND wPeriodCodeIn='40_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000027, 40, '40_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '4000000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=41 AND wPeriodCodeIn='41_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000028, 41, '41_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '4100000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=42 AND wPeriodCodeIn='42_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000029, 42, '42_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '4200000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=43 AND wPeriodCodeIn='43_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000030, 43, '43_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '4300000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=50 AND wPeriodCodeIn='50_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000031, 50, '50_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '5000000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=51 AND wPeriodCodeIn='51_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000032, 51, '51_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '5100000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=52 AND wPeriodCodeIn='52_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000033, 52, '52_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '5200000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=53 AND wPeriodCodeIn='53_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000034, 53, '53_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '5300000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=60 AND wPeriodCodeIn='60_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000035, 60, '60_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '6000000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=61 AND wPeriodCodeIn='61_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000036, 61, '61_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '6100000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=62 AND wPeriodCodeIn='62_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000037, 62, '62_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '6200000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=70 AND wPeriodCodeIn='70_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000038, 70, '70_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '7000000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=80 AND wPeriodCodeIn='80_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000039, 80, '80_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '8000000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=85 AND wPeriodCodeIn='85_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000040, 85, '85_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '8500000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=86 AND wPeriodCodeIn='86_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000041, 86, '86_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '8600000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=90 AND wPeriodCodeIn='90_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000042, 90, '90_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '9000000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=95 AND wPeriodCodeIn='95_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000043, 95, '95_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '9500000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=96 AND wPeriodCodeIn='96_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000044, 96, '96_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '9600000001');
IF NOT EXISTS (SELECT 1 FROM mSettlePeriod WHERE wCompNo=97 AND wPeriodCodeIn='97_202607_001')
INSERT INTO mSettlePeriod (RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt, wCageCodeIn)
VALUES (3000000045, 97, '97_202607_001', '2026', '07', '00', '2026-07-01', '2026-07-31', '2026-07-01T08:00:00', '2026-08-01T07:59:59', 1000000000, @now, '9700000001');

/* eCompShift：今日未完成班次 1 */
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=10 AND wCageCodeIn='1000000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000001, 10, '1000000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=15 AND wCageCodeIn='1500000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000002, 15, '1500000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=16 AND wCageCodeIn='1600000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000003, 16, '1600000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=17 AND wCageCodeIn='1700000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000004, 17, '1700000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=18 AND wCageCodeIn='1800000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000005, 18, '1800000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=19 AND wCageCodeIn='1900000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000006, 19, '1900000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=20 AND wCageCodeIn='2000000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000007, 20, '2000000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=21 AND wCageCodeIn='2100000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000008, 21, '2100000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=22 AND wCageCodeIn='2200000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000009, 22, '2200000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=23 AND wCageCodeIn='2300000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000010, 23, '2300000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=24 AND wCageCodeIn='2400000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000011, 24, '2400000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=25 AND wCageCodeIn='2500000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000012, 25, '2500000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=26 AND wCageCodeIn='2600000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000013, 26, '2600000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=27 AND wCageCodeIn='2700000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000014, 27, '2700000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=28 AND wCageCodeIn='2800000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000015, 28, '2800000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=29 AND wCageCodeIn='2900000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000016, 29, '2900000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=30 AND wCageCodeIn='3000000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000017, 30, '3000000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=31 AND wCageCodeIn='3100000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000018, 31, '3100000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=32 AND wCageCodeIn='3200000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000019, 32, '3200000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=33 AND wCageCodeIn='3300000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000020, 33, '3300000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=34 AND wCageCodeIn='3400000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000021, 34, '3400000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=35 AND wCageCodeIn='3500000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000022, 35, '3500000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=36 AND wCageCodeIn='3600000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000023, 36, '3600000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=37 AND wCageCodeIn='3700000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000024, 37, '3700000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=38 AND wCageCodeIn='3800000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000025, 38, '3800000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=39 AND wCageCodeIn='3900000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000026, 39, '3900000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=40 AND wCageCodeIn='4000000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000027, 40, '4000000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=41 AND wCageCodeIn='4100000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000028, 41, '4100000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=42 AND wCageCodeIn='4200000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000029, 42, '4200000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=43 AND wCageCodeIn='4300000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000030, 43, '4300000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=50 AND wCageCodeIn='5000000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000031, 50, '5000000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=51 AND wCageCodeIn='5100000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000032, 51, '5100000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=52 AND wCageCodeIn='5200000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000033, 52, '5200000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=53 AND wCageCodeIn='5300000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000034, 53, '5300000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=60 AND wCageCodeIn='6000000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000035, 60, '6000000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=61 AND wCageCodeIn='6100000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000036, 61, '6100000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=62 AND wCageCodeIn='6200000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000037, 62, '6200000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=70 AND wCageCodeIn='7000000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000038, 70, '7000000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=80 AND wCageCodeIn='8000000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000039, 80, '8000000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=85 AND wCageCodeIn='8500000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000040, 85, '8500000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=86 AND wCageCodeIn='8600000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000041, 86, '8600000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=90 AND wCageCodeIn='9000000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000042, 90, '9000000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=95 AND wCageCodeIn='9500000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000043, 95, '9500000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=96 AND wCageCodeIn='9600000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000044, 96, '9600000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');
IF NOT EXISTS (SELECT 1 FROM eCompShift WHERE wCompNo=97 AND wCageCodeIn='9700000001' AND wDate=@today AND wShift='1' AND ISNULL(wLineGrp,N'')=N'')
INSERT INTO eCompShift (RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp)
VALUES (4000000045, 97, '9700000001', @today, '1', DATEADD(hour, 8, CAST(@today AS datetime2)), NULL, 0, 1000000000, @now, N'');

SELECT 'mChip' t, COUNT(*) n FROM mChip
UNION ALL SELECT 'mSettlePeriod', COUNT(*) FROM mSettlePeriod
UNION ALL SELECT 'eCompShift', COUNT(*) FROM eCompShift;
SELECT TOP 5 wCompNo, wChipCode, wCName FROM mChip ORDER BY wCompNo, wChipCode;
SELECT TOP 5 wCompNo, wPeriodCodeIn, wYear, wMonth FROM mSettlePeriod ORDER BY wCompNo;
SELECT TOP 5 wCompNo, wDate, wShift, wComplete FROM eCompShift ORDER BY wCompNo;
GO
