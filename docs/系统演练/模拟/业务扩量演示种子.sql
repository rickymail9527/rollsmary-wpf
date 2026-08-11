-- 业务扩量演示种子（非生产 · 0068）
-- 目标：在现有 DEMO 脊柱上，把业务行从「各 1 笔」扩到「可感知的多户多单」
-- 内容：
--   · 额外 10 个业务户口 DEMO002–DEMO011
--   · 每户：mAgentLevel 自指、eIOU 1、eRoll 1、eChip I+B（Guid 含 STC）
--   · 部分户：Hold / Freeze / eCredit
-- 依赖：mAgent最小种子（主 DEMO001）、场馆/码期/班次/币种
-- 审计：skipTableLog

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;

DECLARE @ctx varbinary(128) = CAST('skipTableLog' AS varbinary(128));
SET CONTEXT_INFO @ctx;

DECLARE @comp int = 10;
DECLARE @cage varchar(14) = '1000000001';
DECLARE @period varchar(14) = ISNULL((
  SELECT TOP 1 wPeriodCodeIn FROM mSettlePeriod WHERE wCompNo=@comp ORDER BY wStartDate DESC
), '10_202607_001');
DECLARE @chip varchar(10) = ISNULL((
  SELECT TOP 1 wChipCode FROM mChip WHERE wCompNo=@comp AND wCageCodeIn=@cage AND wChipCode LIKE 'HKD%' ORDER BY CASE WHEN wChipCode='HKDB' THEN 0 ELSE 1 END, wChipCode
), 'HKDB');
DECLARE @today date = CAST(dbo.fnUTC8Now() AS date);
DECLARE @shift char(1) = ISNULL((
  SELECT TOP 1 wShift FROM eCompShift WHERE wCompNo=@comp AND wCageCodeIn=@cage AND wDate=@today ORDER BY wShift
), '1');
DECLARE @now datetime2 = dbo.fnUTC8Now();
DECLARE @day8 varchar(8) = CONVERT(varchar(8), @today, 112);

DECLARE @i int = 2;           -- DEMO002 .. DEMO011
DECLARE @nAgent int = 0, @nIOU int = 0, @nRoll int = 0, @nChipI int = 0, @nChipB int = 0;
DECLARE @nHold int = 0, @nFreeze int = 0, @nCredit int = 0, @nLvl int = 0;
DECLARE @agent varchar(14), @code nvarchar(20), @cname nvarchar(50);
DECLARE @agent_rid bigint, @lvl_rid bigint, @iou_rid bigint, @roll_rid bigint;
DECLARE @chipi_rid bigint, @chipb_rid bigint, @cred_rid bigint;
DECLARE @iou_ref varchar(15), @roll_tran varchar(14), @ref_i varchar(15), @ref_b varchar(15);
DECLARE @guid_i varchar(30), @guid_b varchar(30), @ref_h varchar(15), @ref_f varchar(15);
DECLARE @amt_iou numeric(18,4), @amt_roll numeric(22,4), @amt_chip numeric(18,4);

-- 确保 mRollType / mRollCombo 最小存在（若 0063 已有则跳过）
IF NOT EXISTS (SELECT 1 FROM mRollType WHERE wCompNo=@comp AND wRollTypeCode='C')
  INSERT INTO mRollType (RowID, wCompNo, wRollTypeCode, wCName, wEName, wStatus, wMain, wTerminateDate, wUpdBy, wUpdDt)
  VALUES (2100000001, @comp, 'C', N'現金', N'Cash', 'A', 1, NULL, 1000000001, @now);
IF NOT EXISTS (SELECT 1 FROM mRollType WHERE wCompNo=@comp AND wRollTypeCode='I')
  INSERT INTO mRollType (RowID, wCompNo, wRollTypeCode, wCName, wEName, wStatus, wMain, wTerminateDate, wUpdBy, wUpdDt)
  VALUES (2100000002, @comp, 'I', N'IOU', N'IOU', 'A', 0, NULL, 1000000001, @now);
IF NOT EXISTS (SELECT 1 FROM mRollCombo WHERE wLocationGrp='mac01' AND wChipCode=@chip AND wCurrCode='HKD' AND wPlayType='' AND wShowType='')
  INSERT INTO mRollCombo (wLocationGrp, wPlayType, wChipCode, wCurrCode, wShowType, wCounterChipCode, wIOUCurrCode,
    wRollComboCName, wRollComboEName, wRollCombo, wCompNoAvailable, wSettleCurrCode)
  VALUES ('mac01', '', @chip, 'HKD', '', @chip, 'HKD', N'演示轉碼組合', N'Demo', @chip+'HKD', '10', 'HKD');

BEGIN TRAN;

WHILE @i <= 11
BEGIN
  -- 1000099002 .. 1000099011
  SET @agent = CAST(1000099000 + @i AS varchar(14));
  SET @code = N'DEMO' + RIGHT('00'+CAST(@i AS varchar(2)), 3);
  SET @cname = N'演示代理' + CAST(@i AS nvarchar(10));
  SET @agent_rid = 1000099000 + @i;
  SET @lvl_rid   = 5100000000 + @i;
  SET @iou_rid   = 6100000000 + @i;
  SET @roll_rid  = 5100000100 + @i;
  SET @chipi_rid = 7100000000 + @i;
  SET @chipb_rid = 7200000000 + @i;
  SET @cred_rid  = 9100000000 + @i;

  -- RefNo 列多为 varchar(15)，前缀宜短
  SET @iou_ref   = 'DI' + @day8 + RIGHT('0'+CAST(@i AS varchar(2)), 2);   -- 12
  SET @roll_tran = 'R' + @day8 + RIGHT('0'+CAST(@i AS varchar(2)), 2);    -- 11
  SET @ref_i     = 'CI' + @day8 + RIGHT('0'+CAST(@i AS varchar(2)), 2);   -- 12
  SET @ref_b     = 'CB' + @day8 + RIGHT('0'+CAST(@i AS varchar(2)), 2);   -- 12
  SET @guid_i    = 'STC68I' + RIGHT('0'+CAST(@i AS varchar(2)), 2);       -- 含 STC
  SET @guid_b    = 'STC68B' + RIGHT('0'+CAST(@i AS varchar(2)), 2);
  SET @ref_h     = 'H' + @day8 + RIGHT('0'+CAST(@i AS varchar(2)), 2);    -- 11
  SET @ref_f     = 'F' + @day8 + RIGHT('0'+CAST(@i AS varchar(2)), 2);    -- 11

  SET @amt_iou  = 30000 + @i * 5000;
  SET @amt_roll = 50000 + @i * 10000;
  SET @amt_chip = 40000 + @i * 8000;

  /* ---- mAgent ---- */
  IF NOT EXISTS (SELECT 1 FROM mAgent WHERE wAgentCodeIn=@agent OR RowID=@agent_rid)
  BEGIN
    INSERT INTO mAgent (
      RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn,
      wCName, wEName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll,
      wIDType, wIDNo, wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark,
      wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2,
      wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo,
      wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark,
      wRelateAgentCodeIn, wAccountType, wAccountType1,
      wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode,
      wType, wUpdBy, wUpdDt, wStoreLock, wStoreNegative, wStoreNoInt,
      wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wAgentCode_Display, wAuthIdentity,
      wSort1, wSort2, wIsShareGrp
    )
    VALUES (
      @agent_rid, @comp, @cage, @code, N'', @agent,
      @cname, N'Demo Agent '+CAST(@i AS nvarchar(10)), @code, 'M', NULL, N'',
      N'+8536600'+RIGHT('000'+CAST(@i AS varchar(3)), 4),
      N'+8536600'+RIGHT('000'+CAST(@i AS varchar(3)), 4),
      N'+8536600'+RIGHT('000'+CAST(@i AS varchar(3)), 4),
      N'', N'', N'', N'', N'', N'', N'', N'docs seed 0068', N'',
      N'', 3, N'', N'', N'',
      N'', N'|'+@agent+N'|', N'',
      N'Y', N'Y', N'Y', N'N', N'N', N'N', N'N', N'N', N'',
      N'', N'NORMAL', N'',
      CONVERT(datetime2, @day8), NULL, N'', 'A', @agent, @code,
      N'AGENT', 1000000001, @now, 'N', 'N', 'N',
      N'DEMO', RIGHT('00'+CAST(@i AS varchar(2)), 2), @code, @code, @code, N'AUTH',
      N'DEMO', RIGHT('00'+CAST(@i AS varchar(2)), 2), N'N'
    );
    SET @nAgent = @nAgent + 1;
  END
  ELSE
    UPDATE mAgent SET wType=N'AGENT' WHERE wAgentCodeIn=@agent AND ISNULL(wType,'')='';

  /* ---- mAgentLevel ---- */
  IF NOT EXISTS (SELECT 1 FROM mAgentLevel WHERE wAgentCodeIn=@agent AND wLvlAgentCodeIn=@agent AND ISNULL(wExpireYearMth,'')='')
  BEGIN
    INSERT INTO mAgentLevel (RowID, wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wGroupHasCapital)
    VALUES (@lvl_rid, @agent, 3, @agent, N'', N'202607', N'', N'N', NULL, 0);
    SET @nLvl = @nLvl + 1;
  END

  /* ---- eIOU ---- */
  IF NOT EXISTS (SELECT 1 FROM eIOUTran WHERE RowID=@iou_rid OR wRefNo=@iou_ref)
  BEGIN
    INSERT INTO eIOUTran (
      RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter,
      wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wBorrower,
      wOrgDate, wRefNo, wCurrCode, wAmount, wAmount_ToNew, wCreditDay, wPenaltyRate, wRemark,
      wStatus, wLastSettleDate, wTotSetAmt, wReferRID, wPeriodCodeIn, wUpdBy, wUpdDt,
      wReturnType, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wBadDebt,
      wFxRate, wAmountHKD, wTotSetAmtHKD, wGuid, wSysRemark, wRollSource,
      wRateType, wHoldStoreRate, wMaxIOUHoldAmt, wCreditAgentCodeIn, wRoveRefNo,
      wSourceCurrCode, wSourceFxRate
    )
    VALUES (
      @iou_rid, @comp, @cage, @today, DATEADD(MINUTE, @i, @now), @shift, '01',
      'IO', 'IOU', @agent, @agent, N'演示', @cname,
      @now, @iou_ref, 'HKD', @amt_iou, 0, 7, 0, N'docs seed 0068 iou',
      'O', NULL, 0, '', @period, 1000000001, @now,
      '', 'N', @amt_iou, @amt_iou, @amt_iou, 'N',
      1, @amt_iou, 0, 'DEMO-IOU-68-'+RIGHT('0'+CAST(@i AS varchar(2)),2), N'', 'MANUAL',
      'D', 0, 0, @agent, '',
      'HKD', 1
    );
    SET @nIOU = @nIOU + 1;
  END

  /* ---- eRoll 三件套 ---- */
  IF NOT EXISTS (SELECT 1 FROM eRollTran WHERE RowID=@roll_rid OR wTranNo=@roll_tran)
  BEGIN
    INSERT INTO eRollTran (
      RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift,
      wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode,
      wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS,
      wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wFxRate,
      wIsOperateTran, wShowType, wPlayType, wCustType,
      wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss,
      wGuid, wArchive, wIsSkipNation, wSettleCurrCode
    )
    VALUES (
      @roll_rid, @comp, @cage, @roll_tran, @today, @shift,
      DATEADD(MINUTE, 10+@i, @now), DATEADD(MINUTE, 15+@i, @now), '01', '01', @chip, @agent, 'HKD',
      N'D'+CAST(@i AS nvarchar(5)), @amt_roll, 0, 0, 'C', 'C', 'N',
      @period, 1000000001, @now, N'演示', 1,
      'N', '', '', 'N',
      'Y', '', 0, 0, 0,
      'DEMO-ROLL-68-'+RIGHT('0'+CAST(@i AS varchar(2)),2), 'N', 'N', 'HKD'
    );
    INSERT INTO eRollTranDtl (
      RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn,
      wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType,
      wUpdBy, wUpdDt, wAgentCodeIn, wCurrCode, wFxRate, wFxRateChip, wRollingHKD,
      wRollSource, wGuid, wArchive, wSettleCurrCode, wSettleInstantRefNo, wPlaceUpdBy, wSection,
      wYear, wMonth
    )
    VALUES (
      5200000000+@i, @comp, @cage, @roll_tran, 1, @today, @shift, @period,
      DATEADD(MINUTE, 12+@i, @now), 'C', @amt_roll, @amt_roll, @amt_roll, N'seed 0068', 'N',
      1000000001, @now, @agent, 'HKD', 1, 1, @amt_roll,
      'MANUAL', 'DEMO-ROLL-68-'+RIGHT('0'+CAST(@i AS varchar(2)),2), 'N', 'HKD', '', 0, 1,
      CONVERT(varchar(4), YEAR(@today)), RIGHT('0'+CONVERT(varchar(2), MONTH(@today)), 2)
    );
    INSERT INTO eRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt, wArchive)
    VALUES (5300000000+@i, 5200000000+@i, 'C', @amt_roll, 100, 100, 1000000001, @now, 'N');
    SET @nRoll = @nRoll + 1;
  END

  /* ---- eChip I/B (STC guid) ---- */
  IF NOT EXISTS (SELECT 1 FROM eChipTran WHERE RowID=@chipi_rid OR wRefNo=@ref_i)
  BEGIN
    INSERT INTO eChipTran (
      RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter,
      wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCashChip, wNNChip,
      wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wSysRemark, wRemark,
      wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
      wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash,
      wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType,
      wCustomerRid, wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken,
      wIsTransfer, wLocGrpTotAmt_Cash, wTotAmt_Store, wGrpTotAmt_Store, wLocTotAmt_Store,
      wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win, wLineGrp
    )
    VALUES (
      @chipi_rid, @comp, @cage, @today, DATEADD(MINUTE, 20+@i, @now), @shift, @now, '01',
      'CS', @agent, @cname, @ref_i, @chip, @amt_chip, 0,
      0, 0, 'STORE_C', 'I', N'', N'seed 0068 chip I',
      'O', NULL, 0, 0, @period,
      0, 0, '', @guid_i, 1000000001, @now, 0,
      'N', 'N', '', NULL, '', '',
      NULL, '', 'HKD', 1, NULL, '',
      'N', 0, 0, 0, 0, 0, 0, 0, ''
    );
    SET @nChipI = @nChipI + 1;
  END
  ELSE
    UPDATE eChipTran SET wGuid=@guid_i WHERE (RowID=@chipi_rid OR wRefNo=@ref_i)
      AND (CHARINDEX('STC', ISNULL(wGuid,''))=0 AND CHARINDEX('CTC', ISNULL(wGuid,''))=0);

  IF NOT EXISTS (SELECT 1 FROM eChipTran WHERE RowID=@chipb_rid OR wRefNo=@ref_b)
  BEGIN
    INSERT INTO eChipTran (
      RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter,
      wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCashChip, wNNChip,
      wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wSysRemark, wRemark,
      wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
      wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash,
      wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType,
      wCustomerRid, wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken,
      wIsTransfer, wLocGrpTotAmt_Cash, wTotAmt_Store, wGrpTotAmt_Store, wLocTotAmt_Store,
      wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win, wLineGrp
    )
    VALUES (
      @chipb_rid, @comp, @cage, @today, DATEADD(MINUTE, 25+@i, @now), @shift, @now, '01',
      'CS', @agent, @cname, @ref_b, @chip, @amt_chip * 0.5, 0,
      0, 0, 'STORE_C', 'B', N'', N'seed 0068 chip B',
      'O', NULL, 0, 0, @period,
      0, 0, '', @guid_b, 1000000001, @now, 0,
      'N', 'N', '', NULL, '', '',
      NULL, '', 'HKD', 1, NULL, '',
      'N', 0, 0, 0, 0, 0, 0, 0, ''
    );
    SET @nChipB = @nChipB + 1;
  END
  ELSE
    UPDATE eChipTran SET wGuid=@guid_b WHERE (RowID=@chipb_rid OR wRefNo=@ref_b)
      AND (CHARINDEX('STC', ISNULL(wGuid,''))=0 AND CHARINDEX('CTC', ISNULL(wGuid,''))=0);

  /* ---- 偶数户：Hold + Credit；奇数户：Freeze 绑 IOU ---- */
  IF @i % 2 = 0
  BEGIN
    IF NOT EXISTS (SELECT 1 FROM eCapitalTran WHERE wRefNo=@ref_h)
    BEGIN
      INSERT INTO eCapitalTran (
        wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate,
        wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wAmount, wAmount_ToNew,
        wType, wSysRemark, wRemark, wStatus, wLastSettleDate, wTotSetAmt, wGrpTotAmt,
        wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt,
        wIsInternal, wIsInterest, wInterestYearMth, wIOURefNo, wCurrCode, wFxRate,
        wAmountHKD, wTotSetAmtHKD, wGrpTotAmtHKD, wCounter, wMIType, wLineGrp
      )
      VALUES (
        @comp, @cage, @today, DATEADD(MINUTE, 30+@i, @now), @shift, @now,
        'CS', @agent, @cname, @ref_h, @chip, 15000 + @i*1000, 0,
        'H', N'', N'seed 0068 hold', 'O', NULL, 0, 15000 + @i*1000,
        @period, 0, 0, '', 'DEMO-HOLD-68-'+RIGHT('0'+CAST(@i AS varchar(2)),2), 1000000001, @now,
        'N', 'N', '', '', 'HKD', 1,
        15000 + @i*1000, 0, 15000 + @i*1000, '01', '', ''
      );
      SET @nHold = @nHold + 1;
    END
    IF NOT EXISTS (SELECT 1 FROM eCreditTran WHERE RowID=@cred_rid)
    BEGIN
      INSERT INTO eCreditTran (
        RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wType,
        wCreditDay, wCreditAmt, wCapitalAmt, wMthInterestAmt, wPercent, wGuarantorCodeIn,
        wCreateDate, wRemark, wUpdBy, wUpdDt, wCreditCapitalAmt, wStatus, wURemark,
        wMasterCasinoCreditAmt, wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign,
        wCreditAmtDiff, wCapitalAmtDiff, wMthInterestAmtDiff, wCreditCapitalAmtDiff,
        wMasterCasinoCreditAmtDiff, wCashLoanAmtDiff, wCreditAmtYellowDiff, wCreditAmtForeignDiff,
        wLocationGrp, wCurrCode, wForeignCapitalAmt, wForeignCapitalAmtDiff,
        wExtGrpCreditAmt, wExtGrpCreditAmtDiff, wFxRate
      )
      VALUES (
        @cred_rid, @comp, @cage, @now, @agent, N'CREDIT',
        7, 100000 + @i*10000, 20000 + @i*2000, 0, 0, N'',
        @today, N'seed 0068 credit', 1000000001, @now, 10000, 'O', N'DEMO',
        0, 0, 0, 0,
        100000 + @i*10000, 20000 + @i*2000, 0, 10000,
        0, 0, 0, 0,
        N'mac01', N'HKD', 0, 0, 0, 0, 1
      );
      SET @nCredit = @nCredit + 1;
    END
  END
  ELSE
  BEGIN
    IF NOT EXISTS (SELECT 1 FROM eCapitalTran WHERE wRefNo=@ref_f)
       AND EXISTS (SELECT 1 FROM mAgentIOU WHERE wRefNo=@iou_ref)
    BEGIN
      INSERT INTO eCapitalTran (
        wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate,
        wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wAmount, wAmount_ToNew,
        wType, wSysRemark, wRemark, wStatus, wLastSettleDate, wTotSetAmt, wGrpTotAmt,
        wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt,
        wIsInternal, wIsInterest, wInterestYearMth, wIOURid, wIOUType, wIOURefNo,
        wCurrCode, wFxRate, wAmountHKD, wTotSetAmtHKD, wGrpTotAmtHKD, wCounter, wMIType, wLineGrp
      )
      VALUES (
        @comp, @cage, @today, DATEADD(MINUTE, 35+@i, @now), @shift, @now,
        'CS', @agent, @cname, @ref_f, @chip, 8000 + @i*500, 0,
        'F', N'', N'seed 0068 freeze', 'O', NULL, 0, 8000 + @i*500,
        @period, 0, 0, '', 'DEMO-FRZ-68-'+RIGHT('0'+CAST(@i AS varchar(2)),2), 1000000001, @now,
        'N', 'N', '', @iou_rid, N'IOU', @iou_ref,
        'HKD', 1, 8000 + @i*500, 0, 8000 + @i*500, '01', '', ''
      );
      SET @nFreeze = @nFreeze + 1;
    END
  END

  SET @i = @i + 1;
END

COMMIT;

SELECT
  @nAgent AS inserted_agents,
  @nLvl AS inserted_levels,
  @nIOU AS inserted_iou,
  @nRoll AS inserted_roll,
  @nChipI AS inserted_chipI,
  @nChipB AS inserted_chipB,
  @nHold AS inserted_hold,
  @nFreeze AS inserted_freeze,
  @nCredit AS inserted_credit,
  (SELECT COUNT(*) FROM mAgent WHERE wType='AGENT') AS agent_total,
  (SELECT COUNT(*) FROM eIOUTran) AS iou_total,
  (SELECT COUNT(*) FROM eRollTran) AS roll_total,
  (SELECT COUNT(*) FROM eChipTran WHERE wType='I') AS chipI_total,
  (SELECT COUNT(*) FROM eChipTran WHERE wType='B') AS chipB_total,
  (SELECT COUNT(*) FROM eCapitalTran WHERE wType='H' AND wStatus='O') AS hold_total,
  (SELECT COUNT(*) FROM eCapitalTran WHERE wType='F' AND wStatus='O') AS freeze_total,
  (SELECT COUNT(*) FROM eCreditTran WHERE wStatus='O') AS credit_total;

-- 列表抽检
EXEC spq.GetAgentList '','0','0','DEMO','','','','','0','','',NULL,NULL,NULL,NULL,10,'','','DEFAULT',1,20;
EXEC spq.GetRollEnq '','10','1000000001',NULL,NULL,'',0,'','HKD','mac01','','','','','','N','N','','N','N','N';
DECLARE @m varchar(100);
EXEC spq.GetIOUTran_ByCage '','O',NULL,'','2026-07-01','2026-12-31',10,'','','mac01','','','','',1,50,@m OUTPUT;
SELECT list_msg=@m, iou_cnt=(SELECT COUNT(*) FROM eIOUTran WHERE wStatus='O');
GO
