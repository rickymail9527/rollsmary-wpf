SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SynRecToOthLineGrp]
(
 /* 
  Sync Transcation to Other LineGrp
 */
 @pCompMainNo int,
 @pTableName  varchar(100),
 @pRowId   bigint,  ---  data 
 @pActionType varchar(10), -- I/U/D
 @pAgentLineGrp nvarchar(10),
 @pSyncType  varchar(10) = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
 @pIsPostNow  bit = 0,
 @pErrCode  int = 0 OUTPUT,
 @pErrMsg  nvarchar(200) OUTPUT
 
 /*
   DECLARE  @pErrCode  int = 0 ,
   @pErrMsg  nvarchar(200) ;
   EXEC [spa].[SynRecToOthLineGrp] 10,'mCustomerPhoto',10085,'I','','DEFAULT',0, @pErrCode OUTPUT ,@pErrMsg OUTPUT
 */
 -- 2020-06-30,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
)
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE
     @dCurDt     AS datetime = dbo.fnUTC8Now(),
     @dCurYearMth   AS varchar(6),
     @dSettleExcludeLineGrp AS nvarchar(40),
  @dSyncUrl    AS nvarchar(3000),
  @dPushVerNo    AS nvarchar(100),
  @dSuncityToCaliSysId AS varchar(20) = 'ACSRollex2RollexApi',
  @dSuncityToCaliLicKey AS varchar(40) = 'slkdmf-skas-1892363-ksajhdads-d8hdgfk',
  @dApiName    AS varchar(50) = 'SMART_API_',
  @dOtherLineName   AS varchar(20) = 'CALI_API_',
  @dDataXml    AS xml,
  @dCntTmp    AS int = 0,
  @dDataStr    AS nvarchar(max) = 'data='

 SET @pAgentLineGrp = ISNULL(@pAgentLineGrp, '');
 SET @dCurYearMth = CONVERT(varchar(6), @dCurDt, 112);
 SELECT TOP 1 @dSettleExcludeLineGrp = wSettleExcludeLineGrp 
  FROM dbo.mCompanyLineGrp WHERE (wLineGrp = '') AND (wEffectYearMth <= @dCurYearMth) AND (wExpireYearMth = '' OR wExpireYearMth >= @dCurYearMth);

 SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @pAgentLineGrp;
 IF (@dSettleExcludeLineGrp IS NULL OR @dSettleExcludeLineGrp = '' OR @dSettleExcludeLineGrp NOT LIKE '%' + @pAgentLineGrp+'%' OR @dSyncUrl IS NULL) RETURN;

 --if (@pAgentLineGrp = 'Q')
 --SELECT TOP 1 @dSyncUrl_Q_CNY = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @pAgentLineGrp + '_CNY';

 SET @dSyncUrl = dbo.fnTrim(@dSyncUrl);
 IF @dSyncUrl LIKE '%/' SET @dSyncUrl = LEFT(@dSyncUrl, LEN(@dSyncUrl) -1);

 SELECT TOP 1 @dPushVerNo = wValue FROM dbo.mSysTable WHERE wItemCode = 'V_PUSH_API_VER';
 SET @dPushVerNo = ISNULL(@dPushVerNo, '');
 IF @dPushVerNo <> '' SET @dPushVerNo = @dPushVerNo + '/';

 BEGIN TRY
  IF @pTableName IN ('eIOUTran','vwIOUTran') --//2.1貸款單  
  BEGIN
   SELECT TOP 1 RowID, ISNULL(wCompLocation, '') AS wCompLocation, ISNULL(wCompLocationGrp, '') AS wCompLocationGrp, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift
    ,wCounter, wTranType, ISNULL(wIOUType, '') AS wIOUType, wAgentCodeIn, ISNULL(wAgentCodeInRoll, '') AS wAgentCodeInRoll, ISNULL(wAgentStaff, '') AS wAgentStaff
    ,wBorrower, ISNULL(wOrgDate, '') AS wOrgDate, ISNULL(wRefNo, '') AS wRefNo, wCurrCode, ISNULL(CAST(wFxRate AS varchar(20)), '') AS wFxRate
    ,ISNULL(CAST(wAmount AS varchar(20)), '') AS wAmount, ISNULL(CAST(wAmountHKD AS varchar(20)), '') AS wAmountHKD, wCreditDay
    ,ISNULL(CAST(wPenaltyRate AS varchar(20)), '') AS wPenaltyRate, ISNULL(wRemark, '') AS wRemark, ISNULL(wGuarantorCodeIn, '') AS wGuarantorCodeIn
    ,ISNULL(wChqCodeIn, '') AS wChqCodeIn, wStatus, ISNULL(wLastSettleDate, '') AS wLastSettleDate, ISNULL(wReturnType, '') AS wReturnType
    ,ISNULL(CAST(wTotSetAmt AS varchar(20)), '') AS wTotSetAmt, ISNULL(CAST(wTotSetAmtHKD AS varchar(20)), '') AS wTotSetAmtHKD, ISNULL(wReferRID, '') AS wReferRID
    ,ISNULL(wPeriodCodeIn, '') AS wPeriodCodeIn, ISNULL(CAST(wUpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(wUpdDt, '') AS wUpdDt
    ,ISNULL(CAST(wAuthBy AS varchar(20)), '') AS wAuthBy, ISNULL(wConditionType, '') AS wConditionType, ISNULL(CAST(wVoidRid AS varchar(20)), '') AS wVoidRid, wIsVoid
    ,ISNULL(CAST(wCageTotal AS varchar(20)), '') AS wCageTotal, ISNULL(CAST(wGroupTotal AS varchar(20)), '') AS wGroupTotal
    ,ISNULL(CAST(wGroupAllTotal AS varchar(20)), '') AS wGroupAllTotal, ISNULL(CAST(wSettleCompNo AS varchar(20)), '') AS wSettleCompNo
    ,ISNULL(wSPIOURefNo, '') AS wSPIOURefNo, ISNULL(wToken, '') AS wToken, ISNULL(wCheckOutDateTime, '') AS wCheckOutDateTime, ISNULL(wAgentCodeRoll, '') AS wAgentCodeRoll
    ,ISNULL(wAgentCode_OldRoll, '') AS wAgentCode_OldRoll, ISNULL(wAgentCode_SrcRoll, '') AS wAgentCode_SrcRoll, ISNULL(wAgentCNameRoll, '') AS wAgentCNameRoll
    ,ISNULL(wCompCName, '') AS wCompCName, ISNULL(wCompShortName, '') AS wCompShortName, ISNULL(CAST(wPendingAmount AS varchar(20)), '') AS wPendingAmount
    ,ISNULL(CAST(wPendingAmountHKD AS varchar(20)), '') AS wPendingAmountHKD, wAgentCode, ISNULL(wAgentCode_Old, '') AS wAgentCode_Old
    ,ISNULL(wAgentCode_Src, '') AS wAgentCode_Src, ISNULL(wAgentCName, '') AS wAgentCName, ISNULL(wAgentEName, '') AS wAgentEName
    ,ISNULL(wAgentCode_Display, '') AS wAgentCode_Display, ISNULL(wUpLvlAgentCodeIn, '') AS wUpLvlAgentCodeIn, ISNULL(wAllLevelAgentCodeIn, '') AS wAllLevelAgentCodeIn
    ,ISNULL(wLineGrp, '') AS wLineGrp, ISNULL(wViewGrp, '') AS wViewGrp, ISNULL(wGuarantorCode, '') AS wGuarantorCode, ISNULL(wGuarantorCode_Old, '') AS wGuarantorCode_Old
    ,ISNULL(wGuarantorCode_Src, '') AS wGuarantorCode_Src, ISNULL(wGuarantorCName, '') AS wGuarantorCName, ISNULL(wGuarantorEName, '') AS wGuarantorEName
    ,ISNULL(wUserName, '') AS wUserName, ISNULL(wUsrID, '') AS wUsrID, ISNULL(CAST(wAgentSelfTotalAmount AS varchar(20)), '') AS wAgentSelfTotalAmount
    ,ISNULL(CAST(wAgentSelfTotalAmountHKD AS varchar(20)), '') AS wAgentSelfTotalAmountHKD, wSMSSelected, ISNULL(CAST(wCustomerRowID AS varchar(20)), '') AS wCustomerRowID
    ,ISNULL(wAuthUsrID, '') AS wAuthUsrID, ISNULL(wAuthCName, '') AS wAuthCName, ISNULL(wIDNo, '') AS wIDNo, ISNULL(CAST(wPenaltyAmount AS varchar(20)), '') AS wPenaltyAmount
    ,ISNULL(CAST(wPenaltyRtnAmount AS varchar(20)), '') AS wPenaltyRtnAmount, ISNULL(CAST(wPenaltyRtnRid AS varchar(20)), '') AS wPenaltyRtnRid
    ,ISNULL(CAST(wPenaltyAmountHKD AS varchar(20)), '') AS wPenaltyAmountHKD, ISNULL(CAST(wPenaltyRtnAmountHKD AS varchar(20)), '') AS wPenaltyRtnAmountHKD, wBadDebt
    ,ISNULL(wIOUContractNo, '') AS wIOUContractNo, ISNULL(wIOUContractNoAgentCodeIn, '') AS wIOUContractNoAgentCodeIn, ISNULL(wCashIOUContractNo, '') AS wCashIOUContractNo
    ,ISNULL(wBPlayRefNo, '') AS wBPlayRefNo, ISNULL(wFBPlayRefNo, '') AS wFBPlayRefNo
   INTO
       #syncIOUTran
   FROM dbo.vwIOUTran WHERE RowID = @pRowId;

   IF @pAgentLineGrp = 'V'
   BEGIN
    IF @pActionType IN ('I', 'U')
     SET @dDataXml = (
      SELECT RowID AS loanID, wRefNo AS loanSeqNumber, wAgentCodeIn AS agentCodeIn, wAgentCode AS agentCode, wAgentCode_Old AS agentCode_Old, wAgentCName AS agentName, wBorrower AS borrower
       ,wAmount AS loanAmount, CASE WHEN @pActionType = 'I' THEN wAmount ELSE wPendingAmount END AS pendingAmount, wCompNo AS hallID, wCompCName AS hallName, CONVERT(VARCHAR(23), wCurDateTime, 121) AS createdDateTime
       ,wCreditDay AS interestFreeDay, wIOUType AS loanType, wUserName AS handlerName, wRemark AS remark
       ,operationType = CASE
                             WHEN ISNULL(wVoidRid, '') = '' AND wTranType LIKE '%O' THEN 1
                                WHEN ISNULL(wVoidRid, '') = '' AND wTranType LIKE '%R' THEN 2
                                WHEN ISNULL(wVoidRid, '') != '' AND wTranType LIKE '%O' THEN 3 -- Void 借單, 因金額為負數
                                WHEN ISNULL(wVoidRid, '') != '' AND wTranType LIKE '%R' THEN 3 -- Void 還單
                            END
       ,(CASE WHEN wTranType IN ('SR','IR','CIR') THEN '' WHEN wDate IS NULL THEN 0 ELSE DATEDIFF(DD,ISNULL(wCheckOutDateTime, wCurDateTime), GETDATE()) + 1 END) AS daysPassed
       ,CONVERT(VARCHAR(10), wDate, 120) AS shiftDate, wShift AS shiftNum, ISNULL(wVoidRid, '') AS refLoanID
       ,currency = wCurrCode
      FROM #syncIOUTran FOR XML PATH ('loan')
     );
    ELSE IF @pActionType = 'D'
     SET @dDataXml = (
      SELECT RowID AS loanID, wRefNo AS loanSeqNumber, '3' AS status
      FROM #syncIOUTran FOR XML PATH ('loan')
     );
    SET @dApiName = @dApiName + (CASE @pActionType WHEN 'I' THEN 'vInsIOUTran' WHEN 'U' THEN 'vUpdIOUTran' WHEN 'D' THEN 'vDelIOUTran' ELSE '' END);
    SET @dSyncUrl = @dSyncUrl + '/loan/' + @dPushVerNo;
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(CAST(@dDataXml AS nvarchar(max)));
   END
   ELSE
   BEGIN
    SET @dDataXml = (
     SELECT RowID, wCompLocation, wCompLocationGrp, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll
      ,wAgentStaff, wBorrower, wOrgDate, wRefNo, wCurrCode, wFxRate, wAmount, wAmountHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus
      ,wLastSettleDate, wReturnType, wTotSetAmt, wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal
      ,wGroupTotal, wGroupAllTotal, wSettleCompNo, wSPIOURefNo, wToken, wCheckOutDateTime, wAgentCodeRoll, wAgentCode_OldRoll, wAgentCode_SrcRoll, wAgentCNameRoll
      ,wCompCName, wCompShortName, wPendingAmount, wPendingAmountHKD, wAgentCode, wAgentCode_Old, wAgentCode_Src, wAgentCName, wAgentEName, wAgentCode_Display
      ,wUpLvlAgentCodeIn, wAllLevelAgentCodeIn, wLineGrp, wViewGrp, wGuarantorCode, wGuarantorCode_Old, wGuarantorCode_Src, wGuarantorCName, wGuarantorEName, wUserName
      ,wUsrID, wAgentSelfTotalAmount, wAgentSelfTotalAmountHKD, wSMSSelected, wCustomerRowID, wAuthUsrID, wAuthCName, wIDNo, wPenaltyAmount, wPenaltyRtnAmount
      ,wPenaltyRtnRid, wPenaltyAmountHKD, wPenaltyRtnAmountHKD, wBadDebt, wIOUContractNo, wIOUContractNoAgentCodeIn, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo
     FROM #syncIOUTran FOR XML PATH ('loan'));
    SET @dApiName = @dOtherLineName + 'IOUTran';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexIOUTran.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexIOUTran.aspx';
   END
   IF OBJECT_ID('tempdb..#syncIOUTran') IS NOT NULL
    DROP TABLE #syncIOUTran;
  END
  ELSE IF @pTableName IN ('eSpecialIOUTran','vwSpecialIOUTran')
  BEGIN
   IF @pAgentLineGrp <> 'V'
   BEGIN
    SET @dDataXml = (
     SELECT TOP 1 RowID, ISNULL(wCompCurrCode, '') AS wCompCurrCode, ISNULL(wCompLocation, '') AS wCompLocation, ISNULL(wCompLocationGrp, '') AS wCompLocationGrp, wCompNo
      ,wCageCodeIn, wDate, ISNULL(wLoanDateTime, '') AS wLoanDateTime, ISNULL(wCheckOutDateTime, '') AS wCheckOutDateTime, ISNULL(wCurDateTime, '') AS wCurDateTime
      ,ISNULL(wInputDateTime, '') AS wInputDateTime, wShift, wCounter, wTranType, ISNULL(wIOUType, '') AS wIOUType, wAgentCodeIn, ISNULL(wAgentCodeInRoll, '') AS wAgentCodeInRoll
      ,ISNULL(wAgentStaff, '') AS wAgentStaff, ISNULL(CAST(wCustomerRid AS varchar(20)), '') AS wCustomerRid, wBorrower, ISNULL(wOrgDate, '') AS wOrgDate
      ,ISNULL(wRefNo, '') AS wRefNo, ISNULL(wCurrCode, '') AS wCurrCode, ISNULL(CAST(wFxRate AS varchar(20)), '') AS wFxRate, ISNULL(wCurrName, '') AS wCurrName
      ,ISNULL(wSettleCurrCode, '') AS wSettleCurrCode, ISNULL(CAST(wAmount AS varchar(20)), '') AS wAmount, ISNULL(CAST(wAmountHKD AS varchar(20)), '') AS wAmountHKD
      ,ISNULL(CAST(wAmountForeign AS varchar(20)), '') AS wAmountForeign, ISNULL(CAST(wFxRateHKD AS varchar(20)), '') AS wFxRateHKD, wCreditDay, wPenaltyRate
      ,ISNULL(wRemark, '') AS wRemark, ISNULL(wGuarantorCodeIn, '') AS wGuarantorCodeIn, ISNULL(wChqCodeIn, '') AS wChqCodeIn, wStatus, ISNULL(wLastSettleDate, '') AS wLastSettleDate
      ,ISNULL(wReturnType, '') AS wReturnType, wTotSetAmt, ISNULL(wToken, '') AS wToken, wTotSetAmtHKD, ISNULL(wReferRID, '') AS wReferRID, ISNULL(wPeriodCodeIn, '') AS wPeriodCodeIn
      ,ISNULL(CAST(wUpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(wUpdDt, '') AS wUpdDt, ISNULL(CAST(wAuthBy AS varchar(20)), '') AS wAuthBy, ISNULL(wConditionType, '') AS wConditionType
      ,ISNULL(wAgentCodeRoll, '') AS wAgentCodeRoll, ISNULL(CAST(wGroupTotal AS varchar(20)), '') AS wGroupTotal, ISNULL(CAST(wGroupAllTotal AS varchar(20)), '') AS wGroupAllTotal
      ,ISNULL(CAST(wSettleCompNo AS varchar(20)), '') AS wSettleCompNo, ISNULL(wAgentCode_OldRoll, '') AS wAgentCode_OldRoll, ISNULL(wAgentCode_SrcRoll, '') AS wAgentCode_SrcRoll
      ,ISNULL(wAgentCNameRoll, '') AS wAgentCNameRoll, ISNULL(wCompCName, '') AS wCompCName, ISNULL(wCompShortName, '') AS wCompShortName
      ,ISNULL(CAST(wPendingAmount AS varchar(20)), '') AS wPendingAmount, ISNULL(CAST(wPendingAmountHKD AS varchar(20)), '') AS wPendingAmountHKD, wAgentCode
      ,ISNULL(wAgentCode_Old, '') AS wAgentCode_Old, ISNULL(wAgentCode_Src, '') AS wAgentCode_Src, ISNULL(wAgentCName, '') AS wAgentCName
      ,ISNULL(wAgentEName, '') AS wAgentEName, ISNULL(wUpLvlAgentCodeIn, '') AS wUpLvlAgentCodeIn, ISNULL(wAllLevelAgentCodeIn, '') AS wAllLevelAgentCodeIn
      ,ISNULL(wLineGrp, '') AS wLineGrp, ISNULL(wGuarantorCode, '') AS wGuarantorCode, ISNULL(wGuarantorCode_Old, '') AS wGuarantorCode_Old
      ,ISNULL(wGuarantorCode_Src, '') AS wGuarantorCode_Src, ISNULL(wGuarantorCName, '') AS wGuarantorCName, ISNULL(wGuarantorEName, '') AS wGuarantorEName
      ,ISNULL(wUserName, '') AS wUserName, ISNULL(CAST(wAgentSelfTotalAmount AS varchar(20)), '') AS wAgentSelfTotalAmount, wSMSSelected
      ,ISNULL(CAST(wCustomerRowID AS varchar(20)), '') AS wCustomerRowID, wType, ISNULL(wAuthCName, '') AS wAuthCName, ISNULL(wIDNo, '') AS wIDNo
      ,ISNULL(CAST(wPenaltyAmount AS varchar(20)), '') AS wPenaltyAmount, ISNULL(CAST(wPenaltyAmountHKD AS varchar(20)), '') AS wPenaltyAmountHKD
      ,ISNULL(CAST(wPenaltyRtnAmount AS varchar(20)), '') AS wPenaltyRtnAmount, ISNULL(CAST(wPenaltyRtnRid AS varchar(20)), '') AS wPenaltyRtnRid
      ,ISNULL(wSite, '') AS wSite, ISNULL(wBetLocation, '') AS wBetLocation, ISNULL(wSiteName, '') AS wSiteName, ISNULL(wAgentCode_Display, '') AS wAgentCode_Display
      ,ISNULL(wIsVoid, '') AS wIsVoid, ISNULL(CAST(wVoidRid AS varchar(20)), '') AS wVoidRid, ISNULL(wIOURefNo, '') AS wIOURefNo, wBadDebt
      ,ISNULL(wOperateRefNo, '') AS wOperateRefNo, ISNULL(wOperateStatus, '') AS wOperateStatus, ISNULL(wOperateStatusDesc, '') AS wOperateStatusDesc
      ,ISNULL(wForeignRefNo, '') AS wForeignRefNo, ISNULL(wForeignTourNo, '') AS wForeignTourNo
     FROM dbo.vwSpecialIOUTran
     WHERE RowID = @pRowId
     FOR XML PATH ('spect')
    );
    SET @dApiName = @dOtherLineName + 'SpecialIOUTran';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexSpecIOUTran.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexSpecIOUTran.aspx';
   END
  END
  ELSE IF @pTableName IN ('eRollTranDtl','vwRollTranDtl') --//2.2轉碼單
  BEGIN
   SELECT TOP 1 rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, ISNULL(rtd.wDate, '') AS wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling
    ,rtd.wDailyBal, rtd.wMthBal, ISNULL(rtd.wRemark, '') AS wRemark, ISNULL(rtd.wSetType, '') AS wSetType, ISNULL(CAST(rtd.wUpdBy AS varchar(20)), '') AS wUpdBy
    ,ISNULL(rtd.wUpdDt, '') AS wUpdDt, ISNULL(CAST(rtd.wPrtPage AS varchar(20)), '') AS wPrtPage, ISNULL(CAST(rtd.wPrtRow AS varchar(20)), '') AS wPrtRow
    ,ISNULL(rtd.wYear, '') AS wYear, ISNULL(rtd.wMonth, '') AS wMonth, ISNULL(rtdiou.wIOURefNo, '') AS wIOURefNo, ISNULL(rt.wCardCode, '') AS wCardCode
    ,ISNULL(rtd.wPeriodCodeIn, '') AS wPeriodCodeIn, ISNULL(rt.wCurrCode, '') AS wCurrCode, rtd.wFxRate, ISNULL(rtd.wSettleInstantTranNo, '') AS wSettleInstantTranNo
    ,ISNULL(rt.wCounter, '') AS wCounter, ISNULL(rt.wAgentStaffName, '') AS wAgentStaffName, ISNULL(CAST(rtd.wRollTranBal AS varchar(20)), '') AS wRollTranRolling
    ,ISNULL(a.wAgentCodeIn, '') AS wAgentCodeIn, ISNULL(a.wAgentCode, '') AS wAgentCode, ISNULL(a.wAgentCode_Old, '') AS wAgentCode_Old
    ,ISNULL(a.wAgentCode_Src, '') AS wAgentCode_Src, ISNULL(a.wCName, '') AS wCName, ISNULL(a.wAgentCode_Display, '') AS wAgentCode_Display, ISNULL(a.wLineGrp, '') AS wLineGrp
    ,ISNULL(a.wSort1, '') AS wSort1, ISNULL(a.wSort2, '') AS wSort2, ISNULL(a.wSort3, '') AS wSort3, ISNULL(c.wCName, '') AS wCageCName
    
    ,ISNULL(CAST(rtdrCAS.wRollInput AS varchar(20)), '') AS wCashAmt, ISNULL(CAST(rtdrCAP.wRollInput AS varchar(20)), '') AS wCapitalAmt
    ,ISNULL(CAST(rtdrIOU.wRollRatio AS varchar(20)), '') AS wIOUAmt, ISNULL(CAST(rtdrCIO.wRollRatio AS varchar(20)), '') AS wCIOUAmt
    ,ISNULL(CAST(rtdrMIO.wRollRatio AS varchar(20)), '') AS wMIOUAmt

    ,ISNULL(CAST(rtdrCAS.wRollRatio AS varchar(20)), '') AS wCashRatioAmt, ISNULL(CAST(rtdrCAP.wRollRatio AS varchar(20)), '') AS wCapitalRatioAmt
    ,ISNULL(CAST(rtdrIOU.wRollRatio AS varchar(20)), '') AS wIOURatioAmt, ISNULL(CAST(rtdrCIO.wRollRatio AS varchar(20)), '') AS wCIOURatioAmt
    ,ISNULL(CAST(rtdrMIO.wRollRatio AS varchar(20)), '') AS wMIOURatioAmt
    
    ,ISNULL(CAST(rtdrCAS.wRatio AS varchar(20)), '') AS wCashRatio, ISNULL(CAST(rtdrCAP.wRatio AS varchar(20)), '') AS wCapitalRatio
    ,ISNULL(CAST(rtdrIOU.wRatio AS varchar(20)), '') AS wIOURatio, ISNULL(CAST(rtdrCIO.wRatio AS varchar(20)), '') AS wCIOURatio
    ,ISNULL(CAST(rtdrMIO.wRatio AS varchar(20)), '') AS wMIOURatio

    ,ISNULL(u.wCName, '') AS wUpdCName
    ,ISNULL(CAST(rtd.wCageDailyBal AS varchar(20)), '') AS wCageDailyBal, ISNULL(CAST(rtd.wCageMthBal AS varchar(20)), '') AS wCageMthBal
    ,ISNULL(rt.wIsGrpFirst, '') AS wIsGrpFirst, ISNULL(rt.wIsCageFirst, '') AS wIsCageFirst, ISNULL(rt.wInDateTime, '') AS wInDateTime
    ,ISNULL(rt.wOutDateTime, '') AS wOutDateTime, ISNULL(CAST(rt.wCustWinLoss AS varchar(20)), '') AS wCustWinLoss, ISNULL(rt.wRefNoOperate, '') AS wRefNoOperate
    ,ISNULL(rt.wRefNoForeign, '') AS wRefNoForeign, ISNULL(rt.wRefNoBPlay, '') AS wRefNoBPlay, ISNULL(rtd.wIsMthInterestRoll, 'N') AS wIsMthInterestRoll
    ,ISNULL(rtd.wIsLocalCapital, 'N') AS wIsLocalCapital, ISNULL(rt.wChipCode, '') AS wChipCode, ISNULL(CAST(rtd.wAuthBy AS varchar(20)), '') AS wAuthBy
    ,ISNULL(rt.RowID, '') AS wRollTranImportRid, ISNULL(rtdrCAS.RowID, '') AS wCashAmtImportRid, ISNULL(rtdrCAP.RowID, '') AS wCapitalAmtImportRid
    ,ISNULL(rtdrIOU.RowID, '') AS wIOUAmtImportRid, ISNULL(rtdrCIO.RowID, '') AS wCIOUAmtImportRid, wShowType = ISNULL(rt.wShowType, '')
    ,ISNULL(rtd.wRollSource,'') AS wRollSource
   INTO
       #syncRollTranDtl
   FROM dbo.eRollTranDtl AS rtd LEFT OUTER JOIN
     dbo.eRollTranDtlIOURatio AS rtdiou ON rtd.RowID = rtdiou.wReferRID LEFT JOIN 
                 dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn LEFT OUTER JOIN
                 dbo.eRollTran AS rt ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
                 dbo.eRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
                 dbo.eRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
                 dbo.eRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
                 dbo.eRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
     dbo.eRollTranDtlRatio AS rtdrMIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'MI' LEFT OUTER JOIN
                 dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
                 dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy 
   WHERE rtd.RowID = @pRowId;

   IF @pAgentLineGrp = 'V'
   BEGIN
    SET @dCntTmp = 0;
    SELECT @dCntTmp = COUNT(1) FROM dbo.eRollTranDtl AS d INNER JOIN dbo.eRollTran AS t ON d.wTranNo = t.wTranNo AND t.wShowType IN ('B','BG') WHERE d.RowID = @pRowId;
    IF @dCntTmp = 0
    BEGIN
     IF @pActionType IN ('I', 'U')
      SET @dDataXml = (
       SELECT RowID AS rollingID, wSeqNo AS rollingSeqNumber, wIOURefNo AS loanSeqNumber, (CASE WHEN wSetType = 'KEY' THEN '1' ELSE '2' END) AS isAdd
        ,wAgentCodeIn AS agentCodeIn, wAgentCode AS agentCode, wAgentCode_Old AS agentCode_Old, wCName AS agentName, ABS(wRolling) AS rollingAmount, wCompNo AS hallID, wCageCName AS hallName
        ,(CASE WHEN @pActionType = 'I' THEN CONVERT(VARCHAR(23),wRollDateTime, 121) ELSE NULL END) AS createdDateTime
        ,(CASE WHEN @pActionType = 'U' THEN CONVERT(VARCHAR(23),wRollDateTime, 121) ELSE NULL END) AS modifiedDateTime, wTranNo AS roundSeqNumber, wShift AS shiftNum
        ,wRemark AS remark, (CASE WHEN wRolling >= 0 THEN '1' ELSE '2' END) AS operationType, (CASE WHEN @pActionType = 'I' THEN '1' ELSE '2' END) AS status
        ,ISNULL(CONVERT(VARCHAR(10), wDate, 120),'') AS shiftDate
                                ,isBChip = CASE WHEN wShowType IN ('B','BG','BE') THEN 'Y' ELSE 'N' END
        ,currency = wCurrCode
       FROM #syncRollTranDtl FOR XML PATH ('rolling')
      );
     ELSE IF @pActionType = 'D'
      SET @dDataXml = (
       SELECT RowID AS rollingID, '3' AS status
       FROM #syncRollTranDtl FOR XML PATH ('rolling')
      );
     SET @dApiName = @dApiName + (CASE @pActionType WHEN 'I' THEN 'vInsRollTranDtl' WHEN 'U' THEN 'vUpdRollTranDtl' WHEN 'D' THEN 'vDelRollTranDtl' ELSE '' END);
     SET @dSyncUrl = @dSyncUrl + '/rolling/' + @dPushVerNo;
     SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(CAST(@dDataXml AS nvarchar(max)));
    END
   END
   ELSE
   BEGIN
    SET @dDataXml = (
     SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt
      ,wPrtPage, wPrtRow, wYear, wMonth, wIOURefNo, wCardCode, wPeriodCodeIn, wCurrCode, wFxRate, wSettleInstantTranNo, wCounter, wAgentStaffName, wRollTranRolling
      ,wAgentCodeIn, wAgentCode, wAgentCode_Old, wAgentCode_Src, wCName, wAgentCode_Display, wLineGrp, wSort1, wSort2, wSort3, wCageCName, wCashAmt, wCapitalAmt
      ,wIOUAmt, wCIOUAmt, wCashRatioAmt, wCapitalRatioAmt, wIOURatioAmt, wCIOURatioAmt, wCashRatio, wCapitalRatio, wIOURatio, wCIOURatio, wUpdCName, wCageDailyBal
      ,wCageMthBal, wIsGrpFirst, wIsCageFirst, wInDateTime, wOutDateTime, wCustWinLoss, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wIsMthInterestRoll, wIsLocalCapital
      ,wChipCode, wAuthBy, wRollTranImportRid,  wCashAmtImportRid, wCapitalAmtImportRid, wIOUAmtImportRid, wCIOUAmtImportRid
     FROM #syncRollTranDtl FOR XML PATH ('rolling')
    );
    SET @dApiName = @dOtherLineName + 'RollTranDtl';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexRollTranDtl.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexRollTranDtl.aspx';

    DECLARE @dTranNo AS varchar(14);
    SELECT @dTranNo = wTranNo FROM #syncRollTranDtl
    SET @dCntTmp = 0;
    SELECT @dCntTmp = COUNT(1) FROM dbo.eRollTran WHERE wTranNo = @dTranNo;
    IF @dCntTmp > 0
    BEGIN
     SET @dDataXml = '';
     SET @dDataXml = (
      SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, ISNULL(wInDateTime, '') AS wInDateTime, ISNULL(wOutDateTime, '') AS wOutDateTime, wCounter
       ,wRollCount, wChipCode, wAgentCodeIn, wCurrCode, ISNULL(wCardCode, '') AS wCardCode, wRolling, ISNULL(CAST(wRollingKey AS varchar(20)), '') AS wRollingKey
       ,ISNULL(CAST(wCustWinLoss AS varchar(20)), '') AS wCustWinLoss, wStatus, ISNULL(wStatus_Place, '') AS wStatus_Place, ISNULL(wStatus_SMS, '') AS wStatus_SMS
       ,ISNULL(wPeriodCodeIn, '') AS wPeriodCodeIn, ISNULL(CAST(wUpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(wUpdDt, '') AS wUpdDt
       ,ISNULL(wAgentStaffName, '') AS wAgentStaffName, ISNULL(wSettleInstantTranNo, '') AS wSettleInstantTranNo, ISNULL(wIsOperateTran, '') AS wIsOperateTran
       ,ISNULL(wIsGrpFirst, '') AS wIsGrpFirst, ISNULL(wIsCageFirst, '') AS wIsCageFirst, ISNULL(CAST(wFxRate AS varchar(20)), '') AS wFxRate
       ,ISNULL(wIsPotentialAgent, '') AS wIsPotentialAgent, ISNULL(CAST(wPotentialFollowUpBy AS varchar(20)), '') AS wPotentialFollowUpBy
       ,ISNULL(wPotentialFollowUpDt, '') AS wPotentialFollowUpDt, ISNULL(wTableType, '') AS wTableType, ISNULL(wRefNoOperate, '') AS wRefNoOperate
       ,ISNULL(wRefNoForeign, '') AS wRefNoForeign, ISNULL(wRefNoBPlay, '') AS wRefNoBPlay, ISNULL(wShowType, '') AS wShowType
       ,ISNULL(wTelbSessionID, -1) AS wTelbSessionID, ISNULL(wCustType, '') AS wCustType, ISNULL(wPlayType, '') AS wPlayType
      FROM dbo.eRollTran WHERE wTranNo = @dTranNo FOR XML PATH ('rolling')
     );
     SET @dDataStr = @dDataStr + '&data_rolltran=' + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));
    END

    SET @dCntTmp = 0;
    SELECT @dCntTmp = COUNT(1) FROM dbo.eRollTranDtlRatio WHERE wReferRID = @pRowId;
    IF @dCntTmp > 0
    BEGIN
     SET @dDataXml = '';
     SET @dDataXml = (
      SELECT RowID, wReferRID, wRollTypeCode, ISNULL(CAST(wRollInput AS varchar(20)), '') AS wRollInput, ISNULL(CAST(wRollRatio AS varchar(20)), '') AS wRollRatio
       ,ISNULL(CAST(wRatio AS varchar(20)), '') AS wRatio, ISNULL(CAST(wUpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(wUpdDt, '') AS wUpdDt
      FROM dbo.eRollTranDtlRatio WHERE wReferRID = @pRowId FOR XML PATH ('rolling')
     );
     SET @dDataStr = @dDataStr + '&data_ratiolist=' + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));
    END
   END

   IF OBJECT_ID('tempdb..#syncRollTranDtl') IS NOT NULL
    DROP TABLE #syncRollTranDtl;
  END
  ELSE IF @pTableName IN ('eRollTran','vwRollTran') -- 2.2.3轉碼單關閉
  BEGIN
   SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, ISNULL(wInDateTime, '') AS wInDateTime, ISNULL(wOutDateTime, '') AS wOutDateTime, wCounter, wRollCount
    ,wChipCode, wAgentCodeIn, wCurrCode, ISNULL(CAST(wFxRate AS varchar(20)), '') AS wFxRate, ISNULL(wCardCode, '') AS wCardCode, wRolling
    ,ISNULL(CAST(wRollingKey AS varchar(20)), '') AS wRollingKey, ISNULL(CAST(wCustWinLoss AS varchar(20)), '') AS wCustWinLoss, wStatus, wStatus_Place
    ,ISNULL(wStatus_SMS, '') AS wStatus_SMS, ISNULL(wPeriodCodeIn, '') AS wPeriodCodeIn, ISNULL(CAST(wUpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(wUpdDt, '') AS wUpdDt
    ,ISNULL(wAgentStaffName, '') AS wAgentStaffName, ISNULL(wIsOperateTran, '') AS wIsOperateTran, ISNULL(wAgentCode, '') AS wAgentCode, ISNULL(wAgentCode_Old, '') AS wAgentCode_Old, ISNULL(wCName, '') AS wCName
    ,ISNULL(wLineGrp, '') AS wLineGrp, ISNULL(wAgentType, '') AS wAgentType, ISNULL(wSort1, '') AS wSort1, ISNULL(wSort2, '') AS wSort2, ISNULL(wSort3, '') AS wSort3
    ,ISNULL(CAST(wCapital AS varchar(20)), '') AS wCapital, ISNULL(wIsCageFirst, '') AS wIsCageFirst, ISNULL(wIsGrpFirst, '') AS wIsGrpFirst
    ,ISNULL(wRefNoOperate, '') AS wRefNoOperate, ISNULL(wRefNoForeign, '') AS wRefNoForeign, ISNULL(wRefNoBPlay, '') AS wRefNoBPlay
    ,ISNULL(CAST(wPlaceCount AS varchar(20)), '') AS wPlaceCount, ISNULL(CAST(wPlaceWinLoss AS varchar(20)), '') AS wPlaceWinLoss
    ,ISNULL(wAgentCode_Display, '') AS wAgentCode_Display, ISNULL(CAST(wOperateTranDtlRID AS varchar(20)), '') AS wOperateTranDtlRID
    ,ISNULL(wOpStatusOperate, '') AS wOpStatusOperate, ISNULL(wOpStatusPlace, '') AS wOpStatusPlace, ISNULL(CAST(wOpAmount AS varchar(20)), '') AS wOpAmount
    ,ISNULL(CAST(wOpRolling AS varchar(20)), '') AS wOpRolling, ISNULL(CAST(wOpWinLoss AS varchar(20)), '') AS wOpWinLoss
    ,ISNULL(CAST(wOpCapitalTemp AS varchar(20)), '') AS wOpCapitalTemp, ISNULL(CAST(wOpCnt AS varchar(20)), '') AS wOpCnt, ISNULL(wCageName, '') AS wCageName
                ,vrt.wShowType
   INTO
       #syncRollTran 
   FROM 
             dbo.vwRollTran vrt 
            WHERE 
             vrt.RowID = @pRowId;

   IF @pAgentLineGrp = 'V'
   BEGIN
    IF @pActionType = 'U'
     SET @dDataXml = (
      SELECT wAgentCodeIn AS agentCodeIn, wAgentCode AS agentCode, wAgentCode_Old AS agentCode_Old, wCName AS agentName, ABS(wRolling) AS rollingAmount, wCompNo AS hallID, wCageName AS hallName
       ,CONVERT(VARCHAR(23),wOutDateTime, 121) AS endDateTime, wTranNo AS roundSeqNumber, ISNULL(CONVERT(VARCHAR(10), wDate, 120),'') AS shiftDate
       ,wShift AS shiftNum, '' AS remark, '3' AS operationType
                            ,isBChip = CASE WHEN wShowType IN ('B','BG','BE') THEN 'Y' ELSE 'N' END
      FROM #syncRollTran FOR XML PATH ('rolling-quit')
     );

    SET @dApiName = @dApiName + (CASE @pActionType WHEN 'U' THEN 'vUpdRollTran' ELSE '' END);
    SET @dSyncUrl = @dSyncUrl + '/rolling-quit/' + @dPushVerNo;
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(CAST(@dDataXml AS nvarchar(max)));
   END
   ELSE
   BEGIN
    SET @dDataXml = (
     SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode, wFxRate, wCardCode
      ,wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wIsOperateTran, wAgentCode, wCName
      ,wLineGrp, wAgentType, wSort1, wSort2, wSort3, wCapital, wIsCageFirst, wIsGrpFirst, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wPlaceCount, wPlaceWinLoss
      ,wAgentCode_Display, wOperateTranDtlRID, wOpStatusOperate, wOpStatusPlace, wOpAmount, wOpRolling, wOpWinLoss, wOpCapitalTemp, wOpCnt, wCageName
     FROM #syncRollTran FOR XML PATH ('rolling-quit')
    );
    SET @dApiName = @dOtherLineName + 'RollTran';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexRollTran.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexRollTran.aspx';
   END

   IF OBJECT_ID('tempdb..#syncRollTran') IS NOT NULL
    DROP TABLE #syncRollTran;
  END
  ELSE IF @pTableName IN ('mExpense','vwExpense')
  BEGIN
   IF @pAgentLineGrp <> 'V'
   BEGIN
    SET @dDataXml = (
     SELECT TOP 1 RowID, wCompNo, wCageCodeIn, ISNULL(wExpTypeCode, '') AS wExpTypeCode, ISNULL(wExpTargetCode, '') AS wExpTargetCode, ISNULL(wExpCode, '') AS wExpCode
      ,ISNULL(wExpSubCode1, '') AS wExpSubCode1, ISNULL(wExpParentCode, '') AS wExpParentCode, ISNULL(wCName, '') AS wCName, ISNULL(wEName, '') AS wEName
      ,ISNULL(CAST(wPrice AS varchar(20)), '') AS wPrice, ISNULL(wDeductType, '') AS wDeductType, ISNULL(wStatus, '') AS wStatus, ISNULL(wTerminateDate, '') AS wTerminateDate
      ,ISNULL(CAST(wUpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(wUpdDt, '') AS wUpdDt, ISNULL(CAST(wSortNo AS varchar(20)), '') AS wSortNo, ISNULL(wPrtGrp, '') AS wPrtGrp
      ,ISNULL(CAST(wLevel AS varchar(20)), '') AS wLevel, ISNULL(wType, '') AS wType, ISNULL(wCurrCode, '') AS wCurrCode, ISNULL(CAST(wFxRate AS varchar(20)), '') AS wFxRate   
     FROM dbo.mExpense WHERE RowID = @pRowId FOR XML PATH ('expense')
    );

    SET @dApiName = @dOtherLineName + 'Expense';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexExpense.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexExpense.aspx';
   END
  END
  ELSE IF @pTableName IN ('eExpTran','vwExpTran') -- 2.3消費單
  BEGIN
   SELECT TOP 1 RowID, ISNULL(wCompLocation, '') AS wCompLocation, ISNULL(wCompLocationGrp, '') AS wCompLocationGrp, wCompNo, wCageCodeIn, ISNULL(wTranNo, '') AS wTranNo
    ,ISNULL(wDate, '') AS wDate, ISNULL(wCurDateTime, '') AS wCurDateTime, ISNULL(wShift, '') AS wShift, ISNULL(wAgentCodeIn, '') AS wAgentCodeIn
    ,ISNULL(wCardCodeIn, '') AS wCardCodeIn, ISNULL(wCustName, '') AS wCustName, ISNULL(wShopName, '') AS wShopName, ISNULL(wExpTypeCode, '') AS wExpTypeCode
    ,ISNULL(wCName, '') AS wCName, ISNULL(wExpTargetCode, '') AS wExpTargetCode, ISNULL(wExpCode, '') AS wExpCode, ISNULL(wExpSubCode1, '') AS wExpSubCode1
    ,ISNULL(wCurCode, '') AS wCurCode, ISNULL(wRoomNo, '') AS wRoomNo, ISNULL(wRoomCfmCode, '') AS wRoomCfmCode, ISNULL(wRoomBookDt, '') AS wRoomBookDt
    ,ISNULL(wForeignTranRefNo, '') AS wForeignTranRefNo, ISNULL(wRoomCheckInDt, '') AS wRoomCheckInDt, ISNULL(wRoomDeptDt, '') AS wRoomDeptDt
    ,ISNULL(CAST(wNight AS varchar(20)), '') AS wNight, ISNULL(CAST(wUnit AS varchar(20)), '') AS wUnit, ISNULL(CAST(wPrice AS varchar(20)), '') AS wPrice
    ,ISNULL(CAST(wRoomExpAmt AS varchar(20)), '') AS wRoomExpAmt, ISNULL(CAST(wAmount AS varchar(20)), '') AS wAmount, ISNULL(CAST(wInAmt AS varchar(20)), '') AS wInAmt
    ,ISNULL(CAST(wOutAmt AS varchar(20)), '') AS wOutAmt, ISNULL(wExpLocation, '') AS wExpLocation, ISNULL(wVoucherNo, '') AS wVoucherNo, ISNULL(wVoucherDt, '') AS wVoucherDt
    ,ISNULL(wRemark, '') AS wRemark, wPeriodCodeIn, ISNULL(wExpType, '') AS wExpType, ISNULL(wExpGroup, '') AS wExpGroup, ISNULL(wDeductType, '') AS wDeductType
    ,ISNULL(CAST(wPrtPage AS varchar(20)), '') AS wPrtPage, ISNULL(CAST(wPrtRow AS varchar(20)), '') AS wPrtRow, ISNULL(CAST(wUpdBy AS varchar(20)), '') AS wUpdBy
    ,ISNULL(wUpdDt, '') AS wUpdDt, ISNULL(wFmDateTime, '') AS wFmDateTime, ISNULL(wToDateTime, '') AS wToDateTime, ISNULL(wFmDate, '') AS wFmDate
    ,ISNULL(wToDate, '') AS wToDate, ISNULL(CAST(wTotSetAmt AS varchar(20)), '') AS wTotSetAmt, ISNULL(CAST(wOutstandAmt AS varchar(20)), '') AS wOutstandAmt
    ,ISNULL(wExpSite, '') AS wExpSite, wIsAdj, ISNULL(wMemberCardNo, '') AS wMemberCardNo, ISNULL(wCompCName, '') AS wCompCName, ISNULL(wCompEName, '') AS wCompEName
    ,ISNULL(CAST(wCompSeq AS varchar(20)), '') AS wCompSeq, ISNULL(wUpdCName, '') AS wUpdCName, ISNULL(wUpdEName, '') AS wUpdEName, ISNULL(wAgentCode, '') AS wAgentCode
    ,ISNULL(wAgentCode_Old, '') AS wAgentCode_Old, ISNULL(wAgentCode_Src, '') AS wAgentCode_Src, ISNULL(wAgentCode_SrcStr, '') AS wAgentCode_SrcStr
    ,ISNULL(wAgentCName, '') AS wAgentCName, ISNULL(wAgentEName, '') AS wAgentEName, ISNULL(wUpLvlAgentCodeIn, '') AS wUpLvlAgentCodeIn
    ,ISNULL(wAllLevelAgentCodeIn, '') AS wAllLevelAgentCodeIn, ISNULL(wLineGrp, '') AS wLineGrp, ISNULL(wViewGrp, '') AS wViewGrp
    ,ISNULL(wExpTargetCName, '') AS wExpTargetCName, ISNULL(wExpTargetEName, '') AS wExpTargetEName, ISNULL(wExpCName, '') AS wExpCName, ISNULL(wExpEName, '') AS wExpEName
    ,ISNULL(wExpSubCName, '') AS wExpSubCName, ISNULL(wExpSubEName, '') AS wExpSubEName, ISNULL(wPrtGrp, '') AS wPrtGrp, ISNULL(wExpDesc, '') AS wExpDesc
    ,ISNULL(wYearMth, '') AS wYearMth, wUpdExpItem, ISNULL(wAgentCode_Display, '') AS wAgentCode_Display, ISNULL(CAST(wFxRateHKD AS varchar(20)), '') AS wFxRateHKD
    ,ISNULL(CAST(wFxRateRMB AS varchar(20)), '') AS wFxRateRMB
   INTO
       #syncExpTran
   FROM dbo.vwExpTran WHERE RowID = @pRowId;

   IF @pAgentLineGrp = 'V'
   BEGIN
    IF @pActionType IN ('I','U', 'D')
     SET @dDataXml = (
      SELECT RowID AS voucherID, wAgentCodeIn AS agentCodeIn, wAgentCode AS agentCode, wAgentCode_Old AS agentCode_Old, wAgentCName AS agentName, wVoucherNo AS voucherSeqNumer, wCompNo AS hallID
       ,wCompCName AS hallName, (CASE WHEN ISNULL(wExpTypeCode,'')='' THEN 'OTHER' ELSE wExpTypeCode END) AS consumptionType, wAmount AS consumedAmount, wCustName AS consumer
       ,(CASE WHEN @pActionType IN ('I', 'D') THEN CONVERT(VARCHAR(23),wCurDateTime, 121) ELSE NULL END) AS createdDateTime
       ,(CASE WHEN @pActionType = 'U' THEN CONVERT(VARCHAR(23),wCurDateTime, 121) ELSE NULL END) AS modifiedDateTime, wRemark AS remark
       ,(CASE @pActionType WHEN 'I' THEN '1' WHEN 'U' THEN '2' ELSE '3' END) AS status, ISNULL(CONVERT(VARCHAR(10),wDate,120),'') AS shiftDate, wShift AS shiftNum 
       ,currency = wCurCode
      FROM #syncExpTran FOR XML PATH ('consumtion')
     );

    SET @dApiName = @dApiName + (CASE @pActionType WHEN 'I' THEN 'vInsExpTran' WHEN 'U' THEN 'vUpdExpTran' WHEN 'D' THEN 'vDelExpTran' ELSE '' END);
    SET @dSyncUrl = @dSyncUrl + '/consumtion/' + @dPushVerNo;
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(CAST(@dDataXml AS nvarchar(max)));
   END
   ELSE
   BEGIN
    SET @dDataXml = (
     SELECT RowID, wCompLocation, wCompLocationGrp, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift, wAgentCodeIn, wCardCodeIn, wCustName, wShopName
      ,wExpTypeCode, wCName, wExpTargetCode, wExpCode, wExpSubCode1, wCurCode, wRoomNo, wRoomCfmCode, wRoomBookDt, wForeignTranRefNo, wRoomCheckInDt, wRoomDeptDt, wNight
      ,wUnit, wPrice, wRoomExpAmt, wAmount, wInAmt, wOutAmt, wExpLocation, wVoucherNo, wVoucherDt, wRemark, wPeriodCodeIn, wExpType, wExpGroup, wDeductType, wPrtPage
      ,wPrtRow, wUpdBy, wUpdDt, wFmDateTime, wToDateTime, wFmDate, wToDate, wTotSetAmt, wOutstandAmt, wExpSite, wIsAdj, wMemberCardNo, wCompCName, wCompEName, wCompSeq
      ,wUpdCName, wUpdEName, wAgentCode, wAgentCode_Old, wAgentCode_Src, wAgentCode_SrcStr, wAgentCName, wAgentEName, wUpLvlAgentCodeIn, wAllLevelAgentCodeIn, wLineGrp
      ,wViewGrp, wExpTargetCName, wExpTargetEName, wExpCName, wExpEName, wExpSubCName, wExpSubEName, wPrtGrp, wExpDesc, wYearMth, wUpdExpItem, wAgentCode_Display
      ,wFxRateHKD, wFxRateRMB
     FROM #syncExpTran FOR XML PATH ('consumtion')
    );
    SET @dApiName = @dOtherLineName + 'ExpTran';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexExpTran.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexExpTran.aspx';
   END

   IF OBJECT_ID('tempdb..#syncExpTran') IS NOT NULL
    DROP TABLE #syncExpTran;
  END
  ELSE IF @pTableName IN ('mAgent','vwAgent') -- 2.4.1 戶口基本信息--  Agent 需要傳 agent 的 rowId 進來，而不是 agentCodeIn
  BEGIN
   SELECT TOP 1 RowID, wCompNo, wCageCodeIn, ISNULL(wGroupNo, '') AS wGroupNo, ISNULL(wAgentNo, '') AS wAgentNo, ISNULL(wAgentCode_Old, '') AS wAgentCode_Old
    ,ISNULL(wAgentCode_Src, '') AS wAgentCode_Src, ISNULL(wAgentCode_SrcStr, '') AS wAgentCode_SrcStr, ISNULL(wAgentCode_Display, '') AS wAgentCode_Display, wAgentCode
    ,ISNULL(wSubCode, '') AS wSubCode, wAgentCodeIn, ISNULL(wCName, '') AS wCName, ISNULL(wEName, '') AS wEName, ISNULL(wNickName, '') AS wNickName, wSex
    ,ISNULL(wBirthDate, '') AS wBirthDate, ISNULL(wAddress, '') AS wAddress, ISNULL(wTel, '') AS wTel, ISNULL(wTelSMS, '') AS wTelSMS, ISNULL(wTelSMS_Roll, '') AS wTelSMS_Roll
    ,ISNULL(wTelSMS_IOU, '') AS wTelSMS_IOU, ISNULL(wIDType, '') AS wIDType, ISNULL(wIDNo, '') AS wIDNo, ISNULL(wNationality, '') AS wNationality
    ,ISNULL(wProvince, '') AS wProvince, ISNULL(wLang1, '') AS wLang1, ISNULL(wLang2, '') AS wLang2, ISNULL(wEmail, '') AS wEmail, ISNULL(wRemark, '') AS wRemark
    ,ISNULL(wGroupRemark, '') AS wGroupRemark, ISNULL(wWebPassword, '') AS wWebPassword, wAgentLevel, ISNULL(wUpLvlAgentCodeIn, '') AS wUpLvlAgentCodeIn
    ,ISNULL(wIntroducerCodeIn, '') AS wIntroducerCodeIn, ISNULL(wIntroducerCodeIn2, '') AS wIntroducerCodeIn2, ISNULL(wIntroducerRemark, '') AS wIntroducerRemark
    ,ISNULL(wAllLevelAgentCodeIn, '') AS wAllLevelAgentCodeIn, ISNULL(wMemberCardNo, '') AS wMemberCardNo, ISNULL(wAuComm, '') AS wAuComm, ISNULL(wAuStore, '') AS wAuStore
    ,ISNULL(wAuIOU, '') AS wAuIOU, ISNULL(wAuRoom, '') AS wAuRoom, ISNULL(wAuTicket, '') AS wAuTicket, ISNULL(wAuExp, '') AS wAuExp, ISNULL(wAuStoreBook, '') AS wAuStoreBook
    ,ISNULL(wAuOther, '') AS wAuOther, ISNULL(wAuOtherRemark, '') AS wAuOtherRemark, ISNULL(wRelateAgentCodeIn, '') AS wRelateAgentCodeIn
    ,ISNULL(wAccountType, '') AS wAccountType, ISNULL(wAccountType1, '') AS wAccountType1, wCreateDate, ISNULL(wTerminateDate, '') AS wTerminateDate, wStatus
    ,ISNULL(wCurAgentCodeIn, '') AS wCurAgentCodeIn, ISNULL(wCurAgentCode, '') AS wCurAgentCode, ISNULL(wType, '') AS wType, ISNULL(wLineGrp, '') AS wLineGrp
    ,ISNULL(CAST(wUpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(wUpdDt, '') AS wUpdDt, wStoreLock, wStoreNegative, ISNULL(wSort1, '') AS wSort1, ISNULL(wSort2, '') AS wSort2
    ,ISNULL(wSort3, '') AS wSort3, ISNULL(wShareJoinDate, '') AS wShareJoinDate, ISNULL(wIsShareGrp, '') AS wIsShareGrp
    ,ISNULL(CAST(wShareLevel AS varchar(20)), '') AS wShareLevel, ISNULL(wTelSMS_Exp, '') AS wTelSMS_Exp, ISNULL(wSmsSingleRoom, '') AS wSmsSingleRoom
    ,ISNULL(wTelOther, '') AS wTelOther, ISNULL(wIntroducerStaff, '') AS wIntroducerStaff, ISNULL(wCity, '') AS wCity, ISNULL(wAuthIdentity, '') AS wAuthIdentity
    ,ISNULL(wShareGrp, '') AS wShareGrp, ISNULL(wCanBeElite, '') AS wCanBeElite, ISNULL(wIsInterestedInGoft, '') AS wIsInterestedInGoft
    ,ISNULL(wIsBindingMobileSunApps, '') AS wIsBindingMobileSunApps, ISNULL(wIsNameCardProvided, '') AS wIsNameCardProvided, ISNULL(wOverseasVIPExp, '') AS wOverseasVIPExp
    ,ISNULL(wOverseasVIPExpDtl, '') AS wOverseasVIPExpDtl, ISNULL(wSpokenLang, '') AS wSpokenLang, ISNULL(wSpokenOther, '') AS wSpokenOther
    ,ISNULL(wWrittenLang, '') AS wWrittenLang, ISNULL(wContactMethod, '') AS wContactMethod, ISNULL(wAgentType, '') AS wAgentType, ISNULL(wLevelType, '') AS wLevelType
    ,ISNULL(CAST(wHoldStoreCashChip AS varchar(20)), '') AS wHoldStoreCashChip, ISNULL(wIVRPwd, '') AS wIVRPwd, ISNULL(wIsDirectCreditAcc, '') AS wIsDirectCreditAcc
    ,wSearchAgentLevel, ISNULL(wCageCName, '') AS wCageCName, ISNULL(wCompCName, '') AS wCompCName, ISNULL(wUpdByCName, '') AS wUpdByCName
    ,ISNULL(wUpdByUsrID, '') AS wUpdByUsrID, ISNULL(wCageEName, '') AS wCageEName, ISNULL(wCompEName, '') AS wCompEName, ISNULL(wAuthByCName, '') AS wAuthByCName
    ,ISNULL(wAuthByUsrId, '') AS wAuthByUsrId, ISNULL(wIntroducerCName, '') AS wIntroducerCName, ISNULL(wIOUContractNo, '') AS wIOUContractNo
    ,ISNULL(wCashIOUContractNo, '') AS wCashIOUContractNo, ISNULL(wAgentCreateAmt, '') AS wAgentCreateAmt, ISNULL(CAST(wImportRid AS varchar(20)), '') AS wImportRid
    ,ISNULL(wViewGrp, '') AS wViewGrp, ISNULL(wExpireDatetime, '') AS wExpireDatetime
   INTO
       #syncAgent
   FROM dbo.vwAgent WHERE RowID = @pRowId AND wAuthIdentity <> 'MDBOSS';

	CREATE TABLE  #temeDocumentBymAgent (
			[RowID] [BIGINT] NOT NULL,
			[wCompNo] [INT] NOT NULL,
			[wCageCodeIn] [VARCHAR](14) NOT NULL,
			[wAgentCodeIn] [VARCHAR](14) NOT NULL,
			[wPhoto] [VARBINARY](MAX) NULL,
			[wIDCopy] [VARBINARY](MAX) NULL,
			[wPassport] [VARBINARY](MAX) NULL,
			[wAppForm] [VARBINARY](MAX) NULL,
			[wSignature] [VARBINARY](MAX) NULL,
			[wUpdBy] [BIGINT] NULL,
			[wUpdDt] [DATETIME2](7) NULL,
			[wPhotoDt] [DATETIME2](7) NULL,
			[wIDCopyDt] [DATETIME2](7) NULL,
			[wPassportDt] [DATETIME2](7) NULL,
			[wAppFormDt] [DATETIME2](7) NULL,
			[wSignatureDt] [DATETIME2](7) NULL
	);

   IF @pAgentLineGrp = 'V'
   BEGIN
    IF @pSyncType <> 'PHOTOONLY'
    BEGIN
     DECLARE @dNationality AS varchar(50), @dAgentCodeIn AS varchar(14), @dNationName AS nvarchar(100), @dCapAmt AS decimal(18, 4);
     SELECT @dNationality = wNationality, @dAgentCodeIn = wAgentCodeIn FROM #syncAgent;
     IF @pActionType IN ('I','U')
     BEGIN      
      SELECT @dNationName = wCName FROM dbo.mCountry WHERE wCountryCode = @dNationality;
      SELECT @dCapAmt = wCapitalAmt FROM dbo.eCreditTran WHERE wAgentCodeIn = @dAgentCodeIn AND wStatus = 'O';

      SET @dDataXml = (
       SELECT wAgentCodeIn AS agentCodeIn, wType AS accType, wAgentCode AS agentCode, wAgentCode_Old AS agentCodeOld, wCName AS agentName, (CASE WHEN @pActionType = 'I' THEN NULL ELSE '' END) AS lineName
        ,wUpLvlAgentCodeIn AS upAgentCodeIn, wCompNo AS hallID, wCompCName AS hallName, ISNULL(CONVERT(VARCHAR(10),wBirthDate,120),'') AS birthday
        ,wLang1 AS languageType, (CASE WHEN @pActionType = 'I' THEN CONVERT(VARCHAR(23),wCreateDate, 121) ELSE NULL END) AS createdDateTime
        ,(CASE WHEN @pActionType = 'U' THEN CONVERT(VARCHAR(23),wUpdDt, 121) ELSE NULL END) AS modifiedDateTime, ISNULL(@dNationName, wNationality) AS nationality
        ,wIDNo AS IDNumber, (CASE WHEN wIDType IN ('MOID','CNID','HKID') THEN '0' WHEN wIDType = 'PASSPORT' THEN '1' WHEN wIDType = 'PERMIT' THEN '2' ELSE '3' END) AS IDType
        ,(CASE WHEN wSex = 'M' THEN '1' ELSE '0' END) AS sex, ISNULL(@dCapAmt, 0) AS capitalAmount
        ,(CASE WHEN wAuStoreBook = 'Y' THEN 'Y' ELSE 'N' END) AS 'permission/allowChip', (CASE WHEN wAuExp = 'Y' THEN 'Y' ELSE 'N' END) AS 'permission/allowExp'
        ,(CASE WHEN wAuIOU = 'Y' THEN 'Y' ELSE 'N' END) AS 'permission/allowIOU', (CASE WHEN wAuComm = 'Y' THEN 'Y' ELSE 'N' END) AS 'permission/allowComm'
        ,(CASE WHEN wAuRoom = 'Y' THEN 'Y' ELSE 'N' END) AS 'permission/allowRoom', wTel AS phoneNumber, wTelSMS_IOU AS smsIOU, wTelSMS AS smsChip
        , wTelSMS_Roll AS smsRoll, wRemark AS remark, (CASE @pActionType WHEN 'I' THEN '1' ELSE '2' END) AS status  
       FROM #syncAgent FOR XML PATH ('agentInfo')
      );
     END   
     SET @dApiName = @dApiName + (CASE @pActionType WHEN 'I' THEN 'vInsAgent' WHEN 'U' THEN 'vUpdAgent' WHEN 'D' THEN 'vDelAgent' ELSE '' END);
     SET @dSyncUrl = @dSyncUrl + '/agent-info/' + @dPushVerNo;
     SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(CAST(@dDataXml AS nvarchar(max)));
    END
    ELSE
    BEGIN
     IF @pActionType IN ('I','U')

	  INSERT INTO
	  #temeDocumentBymAgent
	  EXEC [spq].[GetAgentDoc_Rollex] @dAgentCodeIn, 'M'

      SET @dDataXml = (
       SELECT a.wAgentCodeIn AS agentCodeIn, a.wType AS accType, a.wAgentCode AS agentCode, wAgentCode_Old AS agentCode_Old, a.wCName AS agentName, ISNULL(p.wPhoto, '') AS imgPhoto
       ,ISNULL(p.wIDCopy, '') AS imgID, ISNULL(p.wPassport, '') AS imgPassport, ISNULL(p.wSignature, '') AS imgSignature
       ,(CASE WHEN @pActionType = 'I' THEN CONVERT(VARCHAR(23), ISNULL(p.wUpdDt, @dCurDt), 121) ELSE NULL END) AS createdDateTime
       ,(CASE WHEN @pActionType = 'U' THEN CONVERT(VARCHAR(23), ISNULL(p.wUpdDt, @dCurDt), 121) ELSE NULL END) AS modifiedDateTime
       ,(CASE @pActionType WHEN 'I' THEN '1' ELSE '2' END) AS status,'jpg' AS type
       FROM #syncAgent AS a 
        INNER JOIN (
         SELECT CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wPhoto")))', 'VARCHAR(MAX)') AS wPhoto
          ,CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wIDCopy")))', 'VARCHAR(MAX)') AS wIDCopy
          ,CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wPassport")))', 'VARCHAR(MAX)') AS wPassport
          ,CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wSignature")))', 'VARCHAR(MAX)') AS wSignature, wUpdDt, wAgentCodeIn
         FROM (SELECT wPhoto, wIDCopy, wPassport, wSignature, wUpdDt, wAgentCodeIn FROM #temeDocumentBymAgent) AS pTmp) 
        AS p ON a.wAgentCodeIn = p.wAgentCodeIn
       FOR XML PATH ('photo')
      );

     SET @dApiName = @dApiName + (CASE @pActionType WHEN 'I' THEN 'vInsAgentPhoto' WHEN 'U' THEN 'vUpdAgentPhoto' WHEN 'D' THEN 'vDelAgentPhoto' ELSE '' END);
     SET @dSyncUrl = @dSyncUrl + '/agent-photo/' + @dPushVerNo;
     SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(CAST(@dDataXml AS nvarchar(max)));
    END
   END
   ELSE
   BEGIN

	  INSERT INTO
	  #temeDocumentBymAgent
	  EXEC [spq].[GetAgentDoc_Rollex] @dAgentCodeIn, 'M'

    SET @dDataXml = (
     SELECT a.RowID, a.wCompNo, a.wCageCodeIn, a.wGroupNo, a.wAgentNo, a.wAgentCode_Old, a.wAgentCode_Src, a.wAgentCode_SrcStr, a.wAgentCode_Display, a.wAgentCode
      ,a.wSubCode, a.wAgentCodeIn, a.wCName, a.wEName, a.wNickName, a.wSex, a.wBirthDate, a.wAddress, a.wTel, a.wTelSMS, a.wTelSMS_Roll, a.wTelSMS_IOU, a.wIDType
      ,a.wIDNo, a.wNationality, a.wProvince, a.wLang1, a.wLang2, a.wEmail, a.wRemark, a.wGroupRemark, a.wWebPassword, a.wAgentLevel, a.wUpLvlAgentCodeIn
      ,a.wIntroducerCodeIn, a.wIntroducerCodeIn2, a.wIntroducerRemark, a.wAllLevelAgentCodeIn, a.wMemberCardNo, a.wAuComm, a.wAuStore, a.wAuIOU, a.wAuRoom, a.wAuTicket
      ,a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, a.wRelateAgentCodeIn, a.wAccountType, a.wAccountType1, a.wCreateDate, a.wTerminateDate, a.wStatus
      ,a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, a.wLineGrp, a.wUpdBy, a.wUpdDt, a.wStoreLock, a.wStoreNegative, a.wSort1, a.wSort2, a.wSort3, a.wShareJoinDate
      ,a.wIsShareGrp, a.wShareLevel, a.wTelSMS_Exp, a.wSmsSingleRoom, a.wTelOther, a.wIntroducerStaff, a.wCity, a.wAuthIdentity, a.wShareGrp, a.wCanBeElite
      ,a.wIsInterestedInGoft, a.wIsBindingMobileSunApps, a.wIsNameCardProvided, a.wOverseasVIPExp, a.wOverseasVIPExpDtl, a.wSpokenLang, a.wSpokenOther, a.wWrittenLang
      ,a.wContactMethod, a.wAgentType, a.wLevelType, a.wHoldStoreCashChip, a.wIVRPwd, a.wIsDirectCreditAcc, a.wSearchAgentLevel, a.wCageCName, a.wCompCName
      ,a.wUpdByCName, a.wUpdByUsrID, a.wCageEName, a.wCompEName, a.wAuthByCName, a.wAuthByUsrId, a.wIntroducerCName, a.wIOUContractNo, a.wCashIOUContractNo
      ,a.wAgentCreateAmt, a.wImportRid, a.wViewGrp, a.wExpireDatetime, @pSyncType AS SyncType, a.wAgentCodeIn AS wOrigAgentCodeIn, a.wAgentCode AS wOrigAgentCode
      ,a.wLineGrp AS wOrigLineGrp, ISNULL(p.wPhoto, '') AS wPhoto, ISNULL(p.wIDCopy, '') AS wIDCopy, ISNULL(p.wPassport, '') AS wPassport
      ,ISNULL(p.wAppForm, '') AS wAppForm, ISNULL(p.wSignature, '') AS wSignature, ISNULL(p.wPhotoDt, '') AS wPhotoDt, ISNULL(p.wIDCopyDt, '') AS wIDCopyDt
      ,ISNULL(p.wPassportDt, '') AS wPassportDt, ISNULL(p.wAppFormDt, '') AS wAppFormDt, ISNULL(p.wSignatureDt, '') AS wSignatureDt
     FROM #syncAgent AS a 
       LEFT OUTER JOIN (
       SELECT CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wPhoto")))', 'VARCHAR(MAX)') AS wPhoto
        ,CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wIDCopy")))', 'VARCHAR(MAX)') AS wIDCopy
        ,CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wPassport")))', 'VARCHAR(MAX)') AS wPassport
        ,CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wAppForm")))', 'VARCHAR(MAX)') AS wAppForm
        ,CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wSignature")))', 'VARCHAR(MAX)') AS wSignature, wPhotoDt, wIDCopyDt, wPassportDt
        ,wAppFormDt, wSignatureDt, wAgentCodeIn
       FROM (SELECT wPhoto, wIDCopy, wPassport, wAppForm, wSignature, wPhotoDt, wIDCopyDt, wPassportDt, wAppFormDt, wSignatureDt, wAgentCodeIn 
         FROM #temeDocumentBymAgent) AS pTmp) 
      AS p ON a.wAgentCodeIn = p.wAgentCodeIn
     FOR XML PATH ('agentInfo')
    );
    SET @dApiName = @dOtherLineName + 'Agent';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexAgent.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexAgent.aspx';
   END

   IF OBJECT_ID('tempdb..#syncAgent') IS NOT NULL
    DROP TABLE #syncAgent;
  END
  ELSE IF @pTableName IN ('mCustomer','vwCustomer')
  BEGIN
   IF @pAgentLineGrp <> 'V'
   BEGIN
    SET @dDataXml = (
     SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wAgentCodeIn, ISNULL(wCustCName, '') AS wCustCName, ISNULL(wCustEName, '') AS wCustEName, ISNULL(wNickName, '') AS wNickName
      ,ISNULL(wFeatureRemark, '') AS wFeatureRemark, ISNULL(wLikeRemark, '') AS wLikeRemark, ISNULL(wAddress, '') AS wAddress, ISNULL(wOccupation, '') AS wOccupation
      ,ISNULL(wPost, '') AS wPost, ISNULL(wSex, '') AS wSex, ISNULL(wBirthDate, '') AS wBirthDate, ISNULL(wBirthNationality, '') AS wBirthNationality
      ,ISNULL(wIDType, '') AS wIDType, ISNULL(wIDNationality, '') AS wIDNationality, wStatus, ISNULL(wType, '') AS wType
      ,ISNULL(CAST(wUpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(wUpdDt, '') AS wUpdDt, ISNULL(wIDNo, '') AS wIDNo, ISNULL(wEliteCodeIn, '') AS wEliteCodeIn
      ,ISNULL(wGroup, '') AS wGroup, ISNULL(CAST(wImportRid AS varchar(20)), '') AS wImportRid, wIsTelbet, ISNULL(wTelbCustomerID, '') AS wTelbCustomerID
      ,ISNULL(wTelbPw, '') AS wTelbPw, ISNULL(wTelbSMS, '') AS wTelbSMS, ISNULL(wTelbCreditType, '') AS wTelbCreditType
      ,ISNULL(CAST(wTelbCredit AS varchar(20)), '') AS wTelbCredit, ISNULL(wTelbExpireDate, '') AS wTelbExpireDate, ISNULL(wTelbCurrCode, '') AS wTelbCurrCode
      ,ISNULL(wTelbWrittenLang, '') AS wTelbWrittenLang
     FROM dbo.mCustomer WHERE RowID = @pRowId
     FOR XML PATH ('customer')
    );
    SET @dApiName = @dOtherLineName + 'Customer';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexCustomer.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexCustomer.aspx';
   END
  END
  ELSE IF @pTableName IN ('mCustomerPhoto','vwCustomerPhoto')
  BEGIN
   IF @pAgentLineGrp <> 'V'
   BEGIN

   	CREATE TABLE  #temeDocumentByCustomer (
		[RowID] [BIGINT] NOT NULL,
		[wRefRid] [BIGINT] NOT NULL,
		[wPhoto] [VARBINARY](MAX) NULL,
		[wIDCopy] [VARBINARY](MAX) NULL,
		[wPassport] [VARBINARY](MAX) NULL,
		[wAppForm] [VARBINARY](MAX) NULL,
		[wUpdBy] [BIGINT] NULL,
		[wUpdDt] [DATETIME2](7) NULL,
		[wPhotoDt] [DATETIME2](7) NULL,
		[wIDCopyDt] [DATETIME2](7) NULL,
		[wPassportDt] [DATETIME2](7) NULL,
		[wAppFormDt] [DATETIME2](7) NULL,
		[wImportRid] [BIGINT] NULL
	);

	INSERT INTO
	#temeDocumentByCustomer
	EXEC [spq].[GetCustomerDoc_Rollex] @pRowId, 'M'

    SET @dDataXml = (
     SELECT TOP 1 p.RowID, p.wRefRid, ISNULL(p.wPhoto, '') AS wPhoto, ISNULL(p.wIDCopy, '') AS wIDCopy, ISNULL(p.wPassport, '') AS wPassport
      ,ISNULL(p.wAppForm, '') AS wAppForm, ISNULL(CAST(p.wUpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(p.wUpdDt, '') AS wUpdDt, ISNULL(p.wPhotoDt, '') AS wPhotoDt
      ,ISNULL(p.wIDCopyDt, '') AS wIDCopyDt, ISNULL(p.wPassportDt, '') AS wPassportDt, ISNULL(p.wAppFormDt, '') AS wAppFormDt
      ,ISNULL(CAST(p.wImportRid AS varchar(20)), '') AS wImportRid, ISNULL(c.wAgentCodeIn, '') AS wAgentCodeIn, ISNULL(c.wCustCName, '') AS wCustCName
     FROM (SELECT CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wPhoto")))', 'VARCHAR(MAX)') AS wPhoto
       ,CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wIDCopy")))', 'VARCHAR(MAX)') AS wIDCopy
       ,CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wPassport")))', 'VARCHAR(MAX)') AS wPassport
       ,CAST(N'' AS XML).value('xs:base64Binary(xs:hexBinary(sql:column("wAppForm")))', 'VARCHAR(MAX)') AS wAppForm
       ,wPhotoDt, wIDCopyDt, wPassportDt, wAppFormDt, RowID, wRefRid, wUpdBy, wUpdDt, wImportRid
      FROM (SELECT TOP 1 wPhoto, wIDCopy, wPassport, wAppForm, wPhotoDt, wIDCopyDt, wPassportDt, wAppFormDt, RowID, wRefRid, wUpdBy, wUpdDt, wImportRid
        FROM #temeDocumentByCustomer) AS pTmp) AS p 
      LEFT OUTER JOIN dbo.mCustomer AS c ON p.wRefRid = c.RowID WHERE p.RowID = @pRowId
     FOR XML PATH ('customer')
    );
    SET @dApiName = @dOtherLineName + 'CustomerPhoto';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexCustomerPhoto.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexCustomerPhoto.aspx';
   END
  END
  ELSE IF @pTableName IN ('eChipTran','vwChipTran') -- 2.5戶口存單 2.5.1戶口存單新增, 2.6 戶口存卡流水 2.6.1戶口存卡流水新增
  BEGIN
   SELECT TOP 1 RowID, ISNULL(wCompLocation, '') AS wCompLocation, ISNULL(wCompLocationGrp, '') AS wCompLocationGrp, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate
    ,wCounter, wTranType, wAgentCodeIn, wDepositor, ISNULL(wRefNo, '') AS wRefNo, wChipCode, wCashChip, wNNChip
    ,ISNULL(CAST(wCashChip_ToNew AS varchar(20)), '') AS wCashChip_ToNew, ISNULL(CAST(wNNChip_ToNew AS varchar(20)), '') AS wNNChip_ToNew, ISNULL(wStoreType, '') AS wStoreType
    ,ISNULL(wType, '') AS wType, ISNULL(wRemark, '') AS wRemark, ISNULL(wStatus, '') AS wStatus, ISNULL(wLastSettleDate, '') AS wLastSettleDate
    ,ISNULL(CAST(wTotSetAmt_Cash AS varchar(20)), '') AS wTotSetAmt_Cash, ISNULL(CAST(wTotSetAmt_NN AS varchar(20)), '') AS wTotSetAmt_NN
    ,ISNULL(CAST(wGrpTotAmt_Cash AS varchar(20)), '') AS wGrpTotAmt_Cash, ISNULL(wPeriodCodeIn, '') AS wPeriodCodeIn, ISNULL(CAST(wPrtPage AS varchar(20)), '') AS wPrtPage
    ,ISNULL(CAST(wPrtRow AS varchar(20)), '') AS wPrtRow, ISNULL(wLinkRefNo, '') AS wLinkRefNo, ISNULL(CAST(wMonthlyRowID AS varchar(20)), '') AS wMonthlyRowID
    ,ISNULL(wGuid, '') AS wGuid, ISNULL(CAST(wUpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(wUpdDt, '') AS wUpdDt, wIsInternal, wIsTransfer
    ,ISNULL(wInterestYearMth, '') AS wInterestYearMth, wIsInterest, ISNULL(CAST(wAuthBy AS varchar(20)), '') AS wAuthBy, ISNULL(wIOURefNo, '') AS wIOURefNo
    ,ISNULL(wCompCName, '') AS wCompCName, ISNULL(wCurrCode, '') AS wCurrCode, ISNULL(wCurrCName, '') AS wCurrCName, ISNULL(CAST(wFxRate AS varchar(20)), '') AS wFxRate
    ,ISNULL(wToken, '') AS wToken, ISNULL(CAST(wTotalAmount AS varchar(20)), '') AS wTotalAmount, ISNULL(wAgentCode, '') AS wAgentCode
    ,ISNULL(wAgentCode_Old, '') AS wAgentCode_Old, ISNULL(wAgentCode_Src, '') AS wAgentCode_Src, ISNULL(wAgentCName, '') AS wAgentCName, ISNULL(wAgentEName, '') AS wAgentEName
    ,ISNULL(wUpLvlAgentCodeIn, '') AS wUpLvlAgentCodeIn, ISNULL(wAllLevelAgentCodeIn, '') AS wAllLevelAgentCodeIn, ISNULL(wLineGrp, '') AS wLineGrp
    ,ISNULL(wViewGrp, '') AS wViewGrp, ISNULL(wTel, '') AS wTel, ISNULL(wUserName, '') AS wUserName, ISNULL(CAST(wCashPendingAmount AS varchar(20)), '') AS wCashPendingAmount
    ,ISNULL(CAST(wNNPendingAmount AS varchar(20)), '') AS wNNPendingAmount, ISNULL(wAgentCode_Display, '') AS wAgentCode_Display
    ,ISNULL(CAST(wTotalPendingAmount AS varchar(20)), '') AS wTotalPendingAmount, ISNULL(CAST(wTotalSetAmt AS varchar(20)), '') AS wTotalSetAmt
    ,ISNULL(CAST(wTotalCashChip AS varchar(20)), '') AS wTotalCashChip, ISNULL(wNewRefNo, '') AS wNewRefNo, ISNULL(wAuthCName, '') AS wAuthCName
    ,ISNULL(CAST(wCustomerRowID AS varchar(20)), '') AS wCustomerRowID
   INTO
       #syncChipTran
   FROM dbo.vwChipTran WHERE RowID = @pRowId;

   IF @pAgentLineGrp = 'V'
   BEGIN
    DECLARE @dChipType AS char(1);
    SELECT @dChipType = wType FROM #syncChipTran;
    IF @dChipType = 'B' --2.6.1戶口存卡流水新增
    BEGIN
     IF @pActionType = 'I'
      SET @dDataXml = (
       SELECT RowID AS cardSerialID, wAgentCodeIn AS agentCodeIn, wAgentCode AS agentCode, wAgentCode_Old AS agentCode_Old, wAgentCName AS agentName, wCashChip AS cardAmount
        ,wTotSetAmt_Cash AS balanceAmount, wCompNo AS hallID, wCompCName AS hallName,ISNULL(CONVERT(VARCHAR(23),wCurDateTime,121),'') AS createdDateTime
        ,wUserName AS handlerName,(CASE wTranType WHEN 'CS' THEN '1' WHEN 'CR' THEN '2' ELSE '' END) AS operationType, wRemark AS remark, '1' AS status
        ,ISNULL(CONVERT(VARCHAR(10),wDate,120),'') AS shiftDate, wShift AS shiftNum
        ,currency = wCurrCode
       FROM #syncChipTran FOR XML PATH ('cardSerial')
      );     
     SET @dSyncUrl = @dSyncUrl + '/card-serial/' + @dPushVerNo;
    END
    ELSE IF @dChipType = 'I' --2.5.1戶口存單新增
    BEGIN
     IF @pActionType = 'I'
      SET @dDataXml = (
       SELECT RowID AS receiptID, wRefNo AS receiptSeqNumber, wAgentCodeIn AS agentCodeIn, wAgentCode AS agentCode, wAgentCode_Old AS agentCode_Old, wAgentCName AS agentName, wCompNo AS hallID
        ,wCompCName AS hallName, wCashChip AS ticketAmount, (CASE WHEN wTranType = 'CS' THEN wCashChip ELSE 0 END) AS ticketSettlement
        ,ISNULL(CONVERT(VARCHAR(23),wCurDateTime,121),'') AS createdDateTime, wUserName AS handlerName, wRemark AS remark,'1' AS status
        ,ISNULL(CONVERT(VARCHAR(10),wDate,120),'') AS shiftDate, wShift AS shiftNum
       FROM #syncChipTran FOR XML PATH ('receipt')
      );     
     SET @dSyncUrl = @dSyncUrl + '/receipt/' + @dPushVerNo;
    END
    SET @dApiName = @dApiName + (CASE @pActionType WHEN 'I' THEN 'vInsChipTran' WHEN 'U' THEN 'vUpdChipTran' WHEN 'D' THEN 'vDelChipTran' ELSE '' END);
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(CAST(@dDataXml AS nvarchar(max)));
   END
   ELSE
   BEGIN
    SET @dDataXml = (
     SELECT RowID, wCompLocation, wCompLocationGrp, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, wRefNo
      ,wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN
      ,wGrpTotAmt_Cash, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wMonthlyRowID, wGuid, wUpdBy, wUpdDt, wIsInternal, wIsTransfer, wInterestYearMth, wIsInterest
      ,wAuthBy, wIOURefNo, wCompCName, wCurrCode, wCurrCName, wFxRate, wToken, wTotalAmount, wAgentCode, wAgentCode_Old, wAgentCode_Src, wAgentCName, wAgentEName
      ,wUpLvlAgentCodeIn, wAllLevelAgentCodeIn, wLineGrp, wViewGrp, wTel, wUserName, wCashPendingAmount, wNNPendingAmount, wAgentCode_Display, wTotalPendingAmount
      ,wTotalSetAmt, wTotalCashChip, wNewRefNo, wAuthCName, wCustomerRowID
     FROM #syncChipTran FOR XML PATH ('chiptran')
    );
    SET @dApiName = @dOtherLineName + 'ChipTran';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexChipTran.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexChipTran.aspx';
   END

   IF OBJECT_ID('tempdb..#syncChipTran') IS NOT NULL
    DROP TABLE #syncChipTran;
  END
  ELSE IF @pTableName IN ('eCapitalTran','vwCapitalTran')
  BEGIN
   IF @pAgentLineGrp <> 'V'
   BEGIN
    SET @dDataXml = (
     SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wTranType, wAgentCodeIn, ISNULL(wDepositor, '') AS wDepositor
      ,ISNULL(wRefNo, '') AS wRefNo, wChipCode, wAmount, ISNULL(CAST(wAmount_ToNew AS varchar(20)), '') AS wAmount_ToNew
      ,ISNULL(CAST(wDayIssueInterest AS varchar(20)), '') AS wDayIssueInterest, wType, ISNULL(wSysRemark, '') AS wSysRemark, ISNULL(wRemark, '') AS wRemark, wStatus
      ,ISNULL(wLastSettleDate, '') AS wLastSettleDate, wTotSetAmt, wGrpTotAmt, ISNULL(wPeriodCodeIn, '') AS wPeriodCodeIn, wPrtPage, wPrtRow
      ,ISNULL(wLinkRefNo, '') AS wLinkRefNo, ISNULL(wGuid, '') AS wGuid, ISNULL(CAST(wUpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(wUpdDt, '') AS wUpdDt, wIsInternal
      ,wIsInterest, wInterestYearMth, ISNULL(CAST(wAuthBy AS varchar(20)), '') AS wAuthBy, ISNULL(CAST(wCustomerRid AS varchar(20)), '') AS wCustomerRid
      ,ISNULL(CAST(wRate AS varchar(20)), '') AS wRate, ISNULL(wIsIncludeCredit, '') AS wIsIncludeCredit, ISNULL(CAST(wVoidRid AS varchar(20)), '') AS wVoidRid
      ,ISNULL(wIsVoid, '') AS wIsVoid, ISNULL(CAST(wIOURid AS varchar(20)), '') AS wIOURid, ISNULL(wIOUType, '') AS wIOUType, ISNULL(wIOURefNo, '') AS wIOURefNo
      ,ISNULL(wFreezeType, '') AS wFreezeType, ISNULL(wOperateRefNo, '') AS wOperateRefNo, ISNULL(wForeignRefNo, '') AS wForeignRefNo
      ,ISNULL(wForeignTourNo, '') AS wForeignTourNo, ISNULL(wCurrCode, '') AS wCurrCode, ISNULL(CAST(wFxRate AS varchar(20)), '') AS wFxRate
      ,ISNULL(CAST(wAmountHKD AS varchar(20)), '') AS wAmountHKD, ISNULL(CAST(wAmount_ToNewHKD AS varchar(20)), '') AS wAmount_ToNewHKD
      ,ISNULL(CAST(wTotSetAmtHKD AS varchar(20)), '') AS wTotSetAmtHKD, ISNULL(CAST(wGrpTotAmtHKD AS varchar(20)), '') AS wGrpTotAmtHKD, ISNULL(wToken, '') AS wToken
      ,ISNULL(wMType, '') AS wMType, ISNULL(wBPlayRefNo, '') AS wBPlayRefNo, ISNULL(wFBPlayRefNo, '') AS wFBPlayRefNo, ISNULL(wTelbSessionID, '') AS wTelbSessionID
     FROM dbo.eCapitalTran WHERE RowID = @pRowId
     FOR XML PATH ('capital')
    );
    SET @dApiName = @dOtherLineName + 'CapitalTran';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexCapitalTran.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexCapitalTran.aspx';
   END
  END
  ELSE IF @pTableName = 'PitTran' --2.8 場面數 
  BEGIN
   IF @pAgentLineGrp = 'V'
   BEGIN
	   CREATE TABLE #sPitCapital (
		   PitTranRID    BIGINT,   
		   CapitalDisplay   NVARCHAR(1000),
		   LeaveDisplay   NVARCHAR(1000)
	   )

	   CREATE TABLE #sPitWinLoss (
		   PitTranRID   BIGINT,
		   Rolling    NUMERIC(18,4),
		   WinLoss    NUMERIC(18,4)
	   )

	   ;WITH ctePitTranCapital --PitTranCapital
	   AS ( SELECT ptc.PitTranRID ,
		  ptc.Amt ,
		  CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui.Title, '') AS AmtDisplay ,
		  ptc.RecType
		 FROM   SUNERP.dbo.PitTranCapital ptc
		  LEFT JOIN SUNERP.dbo.LookUpItem lui ON 
		  lui.RecCode = ptc.AmtType
		  AND lui.RecType = 'PIT_CAPITAL_TYPE'
		 WHERE  ptc.PitTranRID = @pRowId
		  AND ptc.RecStatus = 'A' ) 

	   INSERT INTO #sPitCapital ( 
		  PitTranRID ,
		  CapitalDisplay,
		  LeaveDisplay       
		   )
	   SELECT DISTINCT PitTranRID ,
	   STUFF(( SELECT clr2.AmtDisplay + N' + '
		 FROM   ctePitTranCapital clr2
		 WHERE  clr2.PitTranRID = clr.PitTranRID
				AND clr2.RecType = 'CAPITAL'
		 FOR XML PATH('')) , 1 , 0 , '') AS CapitalDisplay ,
	   STUFF(( SELECT clr2.AmtDisplay + N' + '
		 FROM   ctePitTranCapital clr2
		 WHERE  clr2.PitTranRID = clr.PitTranRID
		   AND clr2.RecType = 'LEAVE'
		 FOR XML PATH('')) , 1 , 0 , '') AS LeaveDisplay
		 FROM ctePitTranCapital clr 

	   UPDATE srll SET srll.CapitalDisplay = LEFT(srll.CapitalDisplay, LEN(srll.CapitalDisplay)-1)
	   FROM #sPitCapital srll
	   WHERE LEN(srll.CapitalDisplay) > 2

	   UPDATE srll SET srll.LeaveDisplay = LEFT(srll.LeaveDisplay, LEN(srll.LeaveDisplay)-1)
	   FROM #sPitCapital srll
	   WHERE LEN(srll.LeaveDisplay) > 2

	   ;WITH cteTmpPitTranRoll AS ( 
		   SELECT 
			ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
			ptr.PitTranRID, 
			ptr.Rolling,
			ptr.WinLoss
		   FROM SUNERP.dbo.PitTranRoll ptr
		   WHERE 
			ptr.PitTranRID = @pRowId
	   ) 
	   INSERT INTO #sPitWinLoss ( 
		PitTranRID ,
		   Rolling ,
		   WinLoss 
		)
	   SELECT 
					ctpt.PitTranRID ,
					ctpt.Rolling ,
					ctpt.WinLoss FROM cteTmpPitTranRoll ctpt 
		WHERE ctpt.RowNum = 1
  
    IF @pActionType IN ('I', 'U') 
     SET @dDataXml = (
      SELECT TOP 1 pt.RowID AS scenesID, ISNULL(a.wAgentCodeIn,'') AS agentCodeIn, ISNULL(a.wAgentCode,'') AS agentCode, ISNULL(a.wAgentCode_Old,'') AS agentCode_Old, ISNULL(a.wCName,'') AS agentName
       ,ISNULL(d.wTableCName,'') AS stageNumber, ISNULL(sptc.CapitalDisplay,'') AS enterAmount, ISNULL(sptc.LeaveDisplay,'') AS leaveAmount
       ,ISNULL(CAST(spwl.WinLoss AS VARCHAR(20)),'') AS udNumber, ISNULL(spwl.Rolling,0) AS rollingAmount,ISNULL(CAST(pt.CompNo AS VARCHAR(20)),'') AS hallID
       ,ISNULL(c.wCName,'') AS hallName,ISNULL(CONVERT(VARCHAR(23),pt.CheckInDT,121),'') AS startDateTime
       ,ISNULL(CONVERT(VARCHAR(23),pt.CheckOutDT,121),'0000-00-00 00:00:00.000') AS endDateTime,ISNULL(pt.RollTranNo,'') AS roundSeqNumber
       ,ISNULL(pt.Remark,'') AS remark, (CASE @pActionType WHEN 'I' THEN '1' ELSE '2' END) AS status, ISNULL(CONVERT(VARCHAR(10),pt.PitDate,120),'') AS shiftDate
      FROM  SUNERP.dbo.PitTran AS pt LEFT OUTER JOIN
                              #sPitCapital AS sptc ON sptc.PitTranRID = @pRowId LEFT OUTER JOIN
         #sPitWinLoss AS spwl ON spwl.PitTranRID = @pRowId LEFT OUTER JOIN
         SUNERP.dbo.PitTranSeat AS pts ON pts.PitTranRID = @pRowId LEFT OUTER JOIN
                              dbo.mAgent AS a ON pt.AgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mCompany AS c WITH (NOLOCK) ON c.wCompNo = pt.CompNo LEFT OUTER JOIN
                              dbo.mTable AS d WITH (NOLOCK) ON d.RowID = pts.TableRID
      WHERE pt.RowID = @pRowId and pt.CheckOutDT is not NULL AND pts.RecStatus IN ('A', 'P') AND pt.RecStatus != 'D'
      FOR XML PATH ('scenes')
     );
     ELSE IF @pActionType = 'D' --2.8.3場面數刪除
     SET @dDataXml = (
      SELECT TOP 1 RowID AS scenesID, '3' AS status FROM SUNERP.dbo.PitTran WHERE RowID = @pRowId FOR XML PATH ('scenes')
     );
  
    SET @dApiName = @dApiName + (CASE @pActionType WHEN 'I' THEN 'vInsCustWinLossTran' WHEN 'U' THEN 'vUpdCustWinLossTran' WHEN 'D' THEN 'vDelCustWinLossTran' ELSE '' END);
    SET @dSyncUrl = @dSyncUrl + '/scenes/' + @dPushVerNo;
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(CAST(@dDataXml AS nvarchar(max)));
   END
  END
  ELSE IF @pTableName IN ('mSettlePeriod','vwSettlePeriod')
  BEGIN
   IF @pAgentLineGrp <> 'V'
   BEGIN
    SET @dDataXml = (
     SELECT TOP 1 RowID, wCompNo, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, ISNULL(wStartDateTime, '') AS wStartDateTime
      ,ISNULL(wEndDateTime, '') AS wEndDateTime, wUpdBy, wUpdDt
     FROM dbo.mSettlePeriod WHERE RowID = @pRowId
     FOR XML PATH ('settle')
    );
    SET @dApiName = @dOtherLineName + 'SettlePeriod';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexSettlePeriod.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexSettlePeriod.aspx';
   END
  END
  ELSE IF @pTableName IN ('eCompShift','vwCompShift')
  BEGIN
   IF @pAgentLineGrp <> 'V'
   BEGIN
    SET @dDataXml = (
     SELECT TOP 1 RowID, ISNULL(CAST(wCompNo AS varchar(20)), '') AS wCompNo, ISNULL(wCageCodeIn, '') AS wCageCodeIn, ISNULL(wDate, '') AS wDate
      ,ISNULL(wShift, '') AS wShift, ISNULL(wStartDateTime, '') AS wStartDateTime, ISNULL(wEndDateTime, '') AS wEndDateTime
      ,ISNULL(CAST(wComplete AS varchar(20)), '') AS wComplete, ISNULL(CAST(wUpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(wUpdDt, '') AS wUpdDt
      ,ISNULL(wLineGrp, '') AS wLineGrp
     FROM dbo.eCompShift WHERE RowID = @pRowId
     FOR XML PATH ('compshift')
    );
    SET @dApiName = @dOtherLineName + 'CompShift';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexCompShift.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexCompShift.aspx';
   END
  END
  ELSE IF @pTableName like 'PitShift%' --@pTableName example : PitShift_CageCodeIn_PitDate
  BEGIN
   IF @pAgentLineGrp <> 'V'
   BEGIN
	   CREATE TABLE #sPitShiftInfo (
	   wRowNum         INT,
	   ContentValue VARCHAR(50)
	   )
	   DECLARE @sCageCodeIn VARCHAR(14), @sPitDate DATE
	   INSERT INTO #sPitShiftInfo ( 
	   wRowNum,
	   ContentValue
		)
	   SELECT ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) AS RowID , value AS Content FROM STRING_SPLIT(@pTableName,'_')
    
	  SELECT @sCageCodeIn = ContentValue FROM #sPitShiftInfo WHERE wRowNum = 2
      SELECT @sPitDate = ContentValue FROM #sPitShiftInfo WHERE wRowNum = 3

    SET @dDataXml = (
     SELECT TOP 1 0 AS RowID, CompNo AS wCompNo, CageCodeIn AS wCageCodeIn, PitDate AS wDate, ISNULL(EndDT, '') AS wEndDateTime, ISNULL(CAST(CASE WHEN ISNULL(EndDT, '') = '2099-12-31 00:00:00.0000000' THEN 0 ELSE 1 END AS varchar(20)), '')  AS wComplete
      ,ISNULL(CAST(UpdBy AS varchar(20)), '') AS wUpdBy, ISNULL(UpdDt, '') AS wUpdDt
     FROM SUNERP.dbo.PitShift WHERE CompNo = @pCompMainNo AND CageCodeIn = @sCageCodeIn AND PitDate = @sPitDate
     FOR XML PATH ('compshift')
    );
    SET @dApiName = @dOtherLineName + 'PlaceShift';
    SET @dSyncUrl = @dSyncUrl + '/Api_For_Rollex/RollexPlaceShift.aspx';
    SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));

    --IF @pAgentLineGrp = 'Q'
    -- SET @dSyncUrl_Q_CNY = @dSyncUrl_Q_CNY + '/Api_For_Rollex/RollexPlaceShift.aspx';
   END
  END

  IF @pAgentLineGrp <> 'V'
   SET @dDataStr = @dDataStr + '&system_id='+ @dSuncityToCaliSysId +'&license_key='+ @dSuncityToCaliLicKey +'&action=' + @pActionType;

  IF @dDataStr <> 'data='
  begin
   EXEC [spa].[WriteApiLog]
   --(
    @pCompNo = @pCompMainNo,
    @pApiName = @dApiName,
    @pQueryStr = @dSyncUrl,
    @pPostData = @dDataStr,
    @pTranType = 'O',
    @pSrc = 'MARY',
    @pResponse = '',
    @pFailCnt = 0,
    @pReferRID = @pRowId,
    @pStatus = 'O',
    @pActionDt = NULL,
    @pType = 'SYNC',
    @pRtnCode = @pErrCode OUTPUT,
    @pErrMsg = @pErrMsg OUTPUT
   --)

   -- One more sync action to Cali CNY ver.
   --IF @pAgentLineGrp = 'Q'
   --EXEC [spa].[WriteApiLog]
   ----(
   -- @pCompNo = @pCompMainNo,
   -- @pApiName = @dApiName,
   -- @pQueryStr = @dSyncUrl_Q_CNY,
   -- @pPostData = @dDataStr,
   -- @pTranType = 'O',
   -- @pSrc = 'MARY',
   -- @pResponse = '',
   -- @pFailCnt = 0,
   -- @pReferRID = @pRowId,
   -- @pStatus = 'O',
   -- @pActionDt = NULL,
   -- @pType = 'SYNC',
   -- @pRtnCode = @pErrCode OUTPUT,
   -- @pErrMsg = @pErrMsg OUTPUT
   --)
  end
 END TRY
 BEGIN CATCH
  DECLARE 
         @sErrorNum INT, 
         @sCatchErrorMessage NVARCHAR(4000), 
         @sProcedureName VARCHAR(100),
         @sRtnCodeLog INT,
         @sErrMessageLog NVARCHAR(4000)         
  SELECT 
         @sErrorNum = ERROR_NUMBER(), 
         @sCatchErrorMessage = ERROR_MESSAGE(), 
         @sProcedureName = OBJECT_NAME(@@PROCID)

     IF ISNULL(@pErrCode, 0) = 0 BEGIN
         SET @pErrCode = 999;
     END
     SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
     -- Write Log
    EXEC spa.WriteErrorLog @pCompMainNo, @pCompMainNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
 END CATCH
END

GO
