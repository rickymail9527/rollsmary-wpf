-- 登录脊柱种子（自治闭环下一层 · 非生产）
-- docs/系统演练/模拟/登录脊柱种子.sql
-- 依据：登录最小集对照 · CreateComp/Easywin LineGrp · mRoleFunction RoleCd · spzCreateCompany 哈希样例
-- 内容：每公司默认 LineGrp '' · mRole Administrator(及已有 RoleCd) · 演示 mUsr
-- 密码哈希取自 spzCreateCompany 注释克隆块（jr1IR3...）；客户端须送同一哈希

SET NOCOUNT ON;
USE RollsMary;
DECLARE @now datetime2 = SYSDATETIME();

/* ===== mCompanyLineGrp：每家默认空线组 ===== */
IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=10 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  10, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'星際太陽城', N'', N'Star World Suncity', 'N',
  N'星際', '1000000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=15 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  15, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'蘭桂坊太陽城', N'', N'LKF Suncity', 'N',
  N'蘭桂坊', '1500000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=16 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  16, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'MGM太陽城', N'', N'MGM Suncity', 'N',
  N'MGM', '1600000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=17 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  17, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'星際3f太陽城', N'', N'Star 3/F Suncity', 'N',
  N'星際3f', '1700000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=18 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  18, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'永利3太陽城', N'', N'Wynn 3 Suncity', 'N',
  N'永利3', '1800000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=19 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  19, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'MGM33太陽城', N'', N'MGM33 Suncity', 'N',
  N'MGM33', '1900000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=20 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  20, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'星際(營運)太陽城', N'', N'Star(S) Suncity', 'N',
  N'星際(營運)', '2000000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=21 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  21, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'銀河太陽城', N'', N'Galaxy Suncity', 'N',
  N'銀河', '2100000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=22 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  22, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'永利鉅星太陽城', N'', N'WynnStar Suncity', 'N',
  N'永利鉅星', '2200000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=23 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  23, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'四季太陽城', N'', N'FourSeason Suncity', 'N',
  N'四季', '2300000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=24 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  24, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'銀河2太陽城', N'', N'Galaxy2 Suncity', 'N',
  N'銀河2', '2400000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=25 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  25, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'凱旋門21f太陽城', N'', N'L''Arc 21F Suncity', 'N',
  N'凱旋門21f', '2500000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=26 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  26, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'凱旋門1f太陽城', N'', N'L''Arc 1F Suncity', 'N',
  N'凱旋門1f', '2600000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=27 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  27, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'新濠天地30太陽城', N'', N'COD30 Suncity', 'N',
  N'新濠天地30', '2700000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=28 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  28, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'金沙城太陽城', N'', N'Sands Cotai Suncity', 'N',
  N'金沙城', '2800000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=29 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  29, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'銀河3太陽城', N'', N'Galaxy3 Suncity', 'N',
  N'銀河3', '2900000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=30 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  30, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'卡卡灣太陽城', N'', N'COD Manila Suncity', 'N',
  N'卡卡灣', '3000000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=31 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  31, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'澳洲墨爾本太陽城', N'', N'Melbourne Suncity', 'N',
  N'澳洲墨爾本', '3100000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=32 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  32, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'澳洲墨爾本HKD太陽城', N'', N'Melbourne HKD Suncity', 'N',
  N'澳洲墨爾本HKD', '3200000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=33 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  33, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'晨麗1太陽城', N'', N'Solaire1 Suncity', 'N',
  N'晨麗1', '3300000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=34 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  34, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'晨麗2太陽城', N'', N'Solaire2 Suncity', 'N',
  N'晨麗2', '3400000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=35 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  35, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'韓國華克太陽城', N'', N'Walkerhill Suncity', 'N',
  N'韓國華克', '3500000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=36 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  36, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'COD1太陽城', N'', N'COD1 Suncity', 'N',
  N'COD1', '3600000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=37 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  37, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'COD2太陽城', N'', N'COD2 Suncity', 'N',
  N'COD2', '3700000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=38 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  38, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'晨麗撲克王太陽城', N'', N'Solaire Poker Suncity', 'N',
  N'晨麗撲克王', '3800000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=39 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  39, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'晨麗3太陽城', N'', N'Solaire3 Suncity', 'N',
  N'晨麗3', '3900000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=40 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  40, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'新葡京太陽城', N'', N'Grand Lisboa Suncity', 'N',
  N'新葡京', '4000000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=41 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  41, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'索菲特太陽城', N'', N'Sofitel Suncity', 'N',
  N'索菲特', '4100000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=42 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  42, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'韓國仁川太陽城', N'', N'Incheon Suncity', 'N',
  N'韓國仁川', '4200000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=43 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  43, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'OKADA太陽城', N'', N'OKADA Suncity', 'N',
  N'OKADA', '4300000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=50 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  50, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'威尼斯人太陽城', N'', N'Venetian Suncity', 'N',
  N'威尼斯人', '5000000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=51 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  51, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'越南皇冠太陽城', N'', N'Vietnam Crown Suncity', 'N',
  N'越南皇冠', '5100000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=52 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  52, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'柬埔寨金界太陽城', N'', N'NagaWorld Suncity', 'N',
  N'柬埔寨金界', '5200000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=53 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  53, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'悉尼星城太陽城', N'', N'Star City Suncity', 'N',
  N'悉尼星城', '5300000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=60 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  60, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'永利1太陽城', N'', N'Wynn 1 Suncity', 'N',
  N'永利1', '6000000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=61 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  61, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'永利太陽城', N'', N'Wynn Suncity', 'N',
  N'永利', '6100000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=62 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  62, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'撲克王太陽城', N'', N'Poker King Suncity', 'N',
  N'撲克王', '6200000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=70 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  70, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'永利2太陽城', N'', N'Wynn 2 Suncity', 'N',
  N'永利2', '7000000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=80 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  80, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'金沙太陽城', N'', N'Sands Suncity', 'N',
  N'金沙', '8000000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=85 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  85, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'新濠鋒太陽城', N'', N'Altira Suncity', 'N',
  N'新濠鋒', '8500000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=86 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  86, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'MGM2太陽城', N'', N'MGM2 Suncity', 'N',
  N'MGM2', '8600000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=90 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  90, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'皇冠太陽城', N'', N'CROWN Suncity', 'N',
  N'皇冠', '9000000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=95 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  95, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'中央賬房太陽城', N'', N'Central Cage', 'N',
  N'中央賬房', '9500000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=96 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  96, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'菲律賓中央賬房太陽城', N'', N'Philippine Center 96', 'N',
  N'菲律賓中央賬房', '9600000001', N'', 'N'
);

IF NOT EXISTS (SELECT 1 FROM mCompanyLineGrp WHERE wCompNo=97 AND ISNULL(wLineGrp,N'')=N'' AND ISNULL(wExpireYearMth,'')='')
INSERT INTO mCompanyLineGrp (
  wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo,
  wInstantComm, wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo,
  wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName, wIsTelbSite,
  wCompCName_IOU, wCageCodeIn, wCompCName_Agent, wIsExternalLineGrp
) VALUES (
  97, N'', '201001', '', N'', '',
  0, 1, N'', '-1',
  N'菲律賓中央帳房太陽城', N'', N'Philippine Center Suncity', 'N',
  N'菲律賓中央帳房', '9700000001', N'', 'N'
);

/* ===== mRole：与 mRoleFunction 已有 RoleCd 对齐 ===== */
-- RoleRid 1000000001 对应 mRoleFunction 主管理员
IF NOT EXISTS (SELECT 1 FROM mRole WHERE wRoleCd='Administrator' AND wCompNo=10 AND wCageCodeIn='1000000001')
INSERT INTO mRole (RowID, wCompNo, wCageCodeIn, wRoleCd, wTitle, wLineGrp, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wCheckActionMode, wStatus)
VALUES (1000000001, 10, '1000000001', 'Administrator', N'系統管理員', N'', 1000000000, @now, 1000000000, @now, 'N', 'A');

IF NOT EXISTS (SELECT 1 FROM mRole WHERE wRoleCd='AccCle' AND wCompNo=10 AND wCageCodeIn='1000000001')
INSERT INTO mRole (RowID, wCompNo, wCageCodeIn, wRoleCd, wTitle, wLineGrp, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wCheckActionMode, wStatus)
VALUES (1000000002, 10, '1000000001', 'AccCle', N'會計清數', N'', 1000000000, @now, 1000000000, @now, 'N', 'A');

IF NOT EXISTS (SELECT 1 FROM mRole WHERE wRoleCd='CreditControl' AND wCompNo=10 AND wCageCodeIn='1000000001')
INSERT INTO mRole (RowID, wCompNo, wCageCodeIn, wRoleCd, wTitle, wLineGrp, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wCheckActionMode, wStatus)
VALUES (1000000003, 10, '1000000001', 'CreditControl', N'信貸控制', N'', 1000000000, @now, 1000000000, @now, 'N', 'A');

/* ===== 演示 mUsr（ACTIVE · 证据哈希 · 非生产 · wActionCode 全局唯一） ===== */
DISABLE TRIGGER trmUsrLog ON dbo.mUsr;

IF NOT EXISTS (SELECT 1 FROM mUsr WHERE wUsrId='admin' AND wCompNo=10)
INSERT INTO mUsr (
  RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail,
  wLineGrp, wStatus, wFailCnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wAutoCheck, wTelExt, wSex,
  wSMSTelCountryCode, wPrivateTelCountryCode, wADAccount, wDomain, wActionCode
) VALUES (
  1000000001, 10, '1000000001', 'admin', 'jr1IR3PSSWebnxjrgDbzd20wO3Q=', 'Administrator', N'Admin', N'演示管理員', N'演示管理員', N'',
  N'', 'ACTIVE', 0, 1000000000, SYSDATETIME(), 1000000000, SYSDATETIME(), 'N', '', '',
  '', '', '', '', 'ACT_ADMIN10'
);
UPDATE mUsr SET wActionCode='ACT_ADMIN10' WHERE wUsrId='admin' AND wCompNo=10 AND (wActionCode IS NULL OR wActionCode='');
-- 幂等修复：若 admin 已存在但旧库残留不同 wPass/wStatus，则强制校正为演示哈希并解锁
UPDATE mUsr SET wPass='jr1IR3PSSWebnxjrgDbzd20wO3Q=', wStatus='ACTIVE', wFailCnt=0, wLineGrp=N'' WHERE wUsrId='admin' AND wCompNo=10 AND (wPass<>'jr1IR3PSSWebnxjrgDbzd20wO3Q=' OR wStatus<>'ACTIVE' OR wFailCnt<>0);

IF NOT EXISTS (SELECT 1 FROM mUsr WHERE wUsrId='adminzu' AND wCompNo=10)
INSERT INTO mUsr (
  RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail,
  wLineGrp, wStatus, wFailCnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wAutoCheck, wTelExt, wSex,
  wSMSTelCountryCode, wPrivateTelCountryCode, wADAccount, wDomain, wActionCode
) VALUES (
  1000000002, 10, '1000000001', 'adminzu', 'jr1IR3PSSWebnxjrgDbzd20wO3Q=', 'Administrator', N'Admin', N'演示adminzu', N'演示adminzu', N'',
  N'', 'ACTIVE', 0, 1000000000, SYSDATETIME(), 1000000000, SYSDATETIME(), 'N', '', '',
  '', '', '', '', 'ACT_ADMINZU'
);
UPDATE mUsr SET wActionCode='ACT_ADMINZU' WHERE wUsrId='adminzu' AND wCompNo=10 AND (wActionCode IS NULL OR wActionCode='');

IF NOT EXISTS (SELECT 1 FROM mUsr WHERE wUsrId='admin95' AND wCompNo=95)
INSERT INTO mUsr (
  RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail,
  wLineGrp, wStatus, wFailCnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wAutoCheck, wTelExt, wSex,
  wSMSTelCountryCode, wPrivateTelCountryCode, wADAccount, wDomain, wActionCode
) VALUES (
  1000000095, 95, '9500000001', 'admin95', 'jr1IR3PSSWebnxjrgDbzd20wO3Q=', 'Administrator', N'Admin', N'中央演示管理員', N'中央演示管理員', N'',
  N'', 'ACTIVE', 0, 1000000000, SYSDATETIME(), 1000000000, SYSDATETIME(), 'N', '', '',
  '', '', '', '', 'ACT_ADMIN95'
);
UPDATE mUsr SET wActionCode='ACT_ADMIN95' WHERE wUsrId='admin95' AND wCompNo=95 AND (wActionCode IS NULL OR wActionCode='');

IF NOT EXISTS (SELECT 1 FROM mUsr WHERE wUsrId='admin43' AND wCompNo=43)
INSERT INTO mUsr (
  RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail,
  wLineGrp, wStatus, wFailCnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wAutoCheck, wTelExt, wSex,
  wSMSTelCountryCode, wPrivateTelCountryCode, wADAccount, wDomain, wActionCode
) VALUES (
  1000000043, 43, '4300000001', 'admin43', 'jr1IR3PSSWebnxjrgDbzd20wO3Q=', 'Administrator', N'Admin', N'OKADA演示管理員', N'OKADA演示管理員', N'',
  N'', 'ACTIVE', 0, 1000000000, SYSDATETIME(), 1000000000, SYSDATETIME(), 'N', '', '',
  '', '', '', '', 'ACT_ADMIN43'
);
UPDATE mUsr SET wActionCode='ACT_ADMIN43' WHERE wUsrId='admin43' AND wCompNo=43 AND (wActionCode IS NULL OR wActionCode='');

IF NOT EXISTS (SELECT 1 FROM mUsr WHERE wUsrId='admin51' AND wCompNo=51)
INSERT INTO mUsr (
  RowID, wCompNo, wCageCodeIn, wUsrId, wPass, wRoleCd, wTitle, wCName, wName, wEmail,
  wLineGrp, wStatus, wFailCnt, wCrtBy, wCrtDt, wUpdBy, wUpdDt, wAutoCheck, wTelExt, wSex,
  wSMSTelCountryCode, wPrivateTelCountryCode, wADAccount, wDomain, wActionCode
) VALUES (
  1000000051, 51, '5100000001', 'admin51', 'jr1IR3PSSWebnxjrgDbzd20wO3Q=', 'Administrator', N'Admin', N'越皇演示管理員', N'越皇演示管理員', N'',
  N'', 'ACTIVE', 0, 1000000000, SYSDATETIME(), 1000000000, SYSDATETIME(), 'N', '', '',
  '', '', '', '', 'ACT_ADMIN51'
);
UPDATE mUsr SET wActionCode='ACT_ADMIN51' WHERE wUsrId='admin51' AND wCompNo=51 AND (wActionCode IS NULL OR wActionCode='');

ENABLE TRIGGER trmUsrLog ON dbo.mUsr;

SELECT 'mCompany' t, COUNT(*) n FROM mCompany
UNION ALL SELECT 'mCage', COUNT(*) FROM mCage
UNION ALL SELECT 'mCompanyLineGrp', COUNT(*) FROM mCompanyLineGrp
UNION ALL SELECT 'mRole', COUNT(*) FROM mRole
UNION ALL SELECT 'mUsr', COUNT(*) FROM mUsr
UNION ALL SELECT 'mRoleFunction', COUNT(*) FROM mRoleFunction;
SELECT wCompNo, wUsrId, wRoleCd, wStatus, wCageCodeIn FROM mUsr ORDER BY wCompNo, wUsrId;
GO
