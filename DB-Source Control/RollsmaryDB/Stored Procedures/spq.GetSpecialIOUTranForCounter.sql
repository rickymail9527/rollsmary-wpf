SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSpecialIOUTranForCounter]
	/*
		版面;轉碼-->營運櫃數表-->回M總數Popup等,帳房日結表
		declare @pMsg VARCHAR(100)
		exec [spq].[GetSpecialIOUTranForCounter] 24,'2400000001','2014-10-28 00:00:00',N'Q','Y','R',NULL,1,20,@pMsg output
	*/
	@pCompNo		AS INT,
	@pCageCodeIn	AS varchar(14),
	@pDate			AS DATETIME,
	@pLineGrp		AS NVARCHAR(10),
	@pType			AS VARCHAR(10),
	@pTranType		AS VARCHAR(10),
	@pCurrCode		AS VARCHAR(3),
	@pPageNum		AS INT=1,
	@pPageSize		AS INT=20,
	@pMsg			AS VARCHAR(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON

	DECLARE @sLineGrpLst TABLE --2017-4-26  R#30371 加上wLineGrp處理
    (
        wLineGrp nvarchar(10) PRIMARY KEY
    );

	DECLARE @sYearMth	AS VARCHAR(6)= CONVERT(varchar(6),@pDate,112 ),
			@sCounterExcludeLineGrp		AS NVARCHAR(20),
			@sInclude AS SMALLINT

	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pCageCodeIn = ISNULL(@pCageCodeIn,'');
	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pType = ISNULL(@pType,'');
	SET @pTranType = ISNULL(@pTranType,'');
	SET @pCurrCode = ISNULL(@pCurrCode,'');
	SET @pPageSize = ISNULL(@pPageSize,0);
	SET @pPageNum = ISNULL(@pPageNum,1);

	SET @pMsg = 'OK';

	SELECT  TOP 1 @sYearMth = CONCAT(wYear,wMonth) 
		FROM mSettlePeriod AS MS
	WHERE @pCompNo = MS.wCompNo AND Ms.wCageCodeIn = @pCageCodeIn AND
		@pDate > MS.wStartDate AND @pDate <= MS.wEndDate;

	SELECT TOP 1 @sCounterExcludeLineGrp = MC.wCounterExcludeLineGrp 
		FROM mCompanyLineGrp AS MC
	WHERE MC.wCompNo = @pCompNo AND MC.wCageCodeIn = @pCageCodeIn AND
		(wExpireYearMth = '' OR MC.wExpireYearMth = @sYearMth  ) AND
		MC.wLineGrp = '' --2017-4-26  R#30371 加上wLineGrp處理
	ORDER BY wEffectYearMth; --2017-4-26 舊版有加上

	IF (@pLineGrp = '') --2017-4-26  R#30371 加上wLineGrp處理
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			SELECT DISTINCT item as wLineGrp FROM dbo.fnSplit(@sCounterExcludeLineGrp,',') Where item!='';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END	
	
	;WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.wStatus FROM dbo.eOperateTran AS eot WITH (nolock)
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.wStatus FROM arch.vwOperateTran AS vot WITH (nolock)
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate,wLoanDateTime,wCheckOutDateTime, wCurDateTime, wInputDateTime, wShift, 
		wCounter, wTranType, wIOUType, wAgentCodeIn , wAgentCodeInRoll, wAgentStaff, wCustomerRid, wOrgDate, wRefNo, wCurrCode,
		wFxRate, wSettleCurrCode, wAmount, wAmountHKD, wAmountForeign, wFxRateHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn,
		wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wToken, wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy,
		wUpdDt, wAuthBy, wConditionType, wGroupTotal, wGroupAllTotal, wSettleCompNo, wPenaltyRtnAmount, wPenaltyRtnRid, wType,
		wIsVoid, wVoidRid, wSite, wBetLocation, wBadDebt, wOperateRefNo, wForeignRefNo, wForeignTourNo
		FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate,wLoanDateTime,wCheckOutDateTime, wCurDateTime, wInputDateTime, wShift, 
		wCounter, wTranType, wIOUType, wAgentCodeIn , wAgentCodeInRoll, wAgentStaff, wCustomerRid, wOrgDate, wRefNo, wCurrCode,
		wFxRate, wSettleCurrCode, wAmount, wAmountHKD, wAmountForeign, wFxRateHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn,
		wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wToken, wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy,
		wUpdDt, wAuthBy, wConditionType, wGroupTotal, wGroupAllTotal, wSettleCompNo, wPenaltyRtnAmount, wPenaltyRtnRid, wType,
		wIsVoid, wVoidRid, wSite, wBetLocation, wBadDebt, wOperateRefNo, wForeignRefNo, wForeignTourNo 
		FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	),
	cteView
	AS
	(
		SELECT     iou.RowID, m.wCurrCode as wCompCurrCode,m.wLocation as wCompLocation,m.wLocationGrp as wCompLocationGrp,iou.wCompNo, iou.wCageCodeIn, iou.wDate,iou.wLoanDateTime,iou.wCheckOutDateTime, iou.wCurDateTime,iou.wInputDateTime, iou.wShift, iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, 
                      iou.wAgentCodeInRoll, iou.wAgentStaff, iou.wCustomerRid, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, iou.wRefNo, iou.wCurrCode, iou.wFxRate,mcurr.wCName as wCurrName,iou.wSettleCurrCode,iou.wAmount as wAmount, iou.wAmountHKD,iou.wAmountForeign, 
					  iou.wFxRateHKD,
                      iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus, iou.wLastSettleDate, iou.wReturnType, isnull(iou.wTotSetAmt,0) as wTotSetAmt, 
                      iou.wToken,
					  isnull(iou.wTotSetAmtHKD,0) as wTotSetAmtHKD, 
                      iou.wReferRID, iou.wPeriodCodeIn, iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, iou.wConditionType, aR.wAgentCode AS wAgentCodeRoll, iou.wGroupTotal, iou.wGroupAllTotal, iou.wSettleCompNo, 
                      aR.wAgentCode_Old AS wAgentCode_OldRoll, aR.wAgentCode_Src AS wAgentCode_SrcRoll, aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, cg.wCName As wCageCName,
                      cg.wShortName AS wCompShortName, CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') THEN (iou.wAmount - isnull(iou.wTotSetAmt,0)) ELSE (iouCS.wAmount - isnull(iouCS.wTotSetAmt,0))
                       END AS wPendingAmount,CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') THEN (iou.wAmountHKD - isnull(iou.wTotSetAmtHKD,0)) ELSE (iouCS.wAmountHKD - isnull(iouCS.wTotSetAmtHKD,0))
                       END AS wPendingAmountHKD,
					    a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, 
                      a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, ag.wAgentCode AS wGuarantorCode, ag.wAgentCode_Old AS wGuarantorCode_Old, ag.wAgentCode_Src AS wGuarantorCode_Src, 
                      ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName, u.wCName AS wUserName, isnull(iou.wTotSetAmt,0) * 0.0 AS wAgentSelfTotalAmount, 
                      'N' AS wSMSSelected, iou.wCustomerRid AS wCustomerRowID, iou.wType, uu.wCName AS wAuthCName, mc.wIDNo, isnull(iou.wTotSetAmt,0) * 0.0 AS wPenaltyAmount, isnull(iou.wTotSetAmtHKD,0) * 0.0 AS wPenaltyAmountHKD, 
                      iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid, iou.wSite,iou.wBetLocation,ml.wTitle as wSiteName, a.wAgentCode_Display as wAgentCode_Display,iou.wIsVoid,iou.wVoidRid,
                      wIOURefNo = CAST('' AS NVARCHAR(15)),(CASE WHEN (isnull(iou.wBadDebt,'') = '' or iou.wBadDebt = 'N') THEN 'N' ELSE 'Y' END ) as wBadDebt,
					  iou.wOperateRefNo, opt.wStatus as wOperateStatus, 
					  (CASE WHEN opt.wStatus = '1' THEN N'設定中' WHEN opt.wStatus = '2' THEN N'在場' WHEN opt.wStatus = '3' THEN N'離場' WHEN opt.wStatus = '4' THEN N'結算' END) as wOperateStatusDesc,
					  iou.wForeignRefNo, iou.wForeignTourNo 
		FROM         cteAllSpecialIOUTran AS iou LEFT OUTER JOIN
                      cteAllSpecialIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','TSR','CWR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
                      dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                      dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
                      dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
                      dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
                      dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
                      dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
					  dbo.mCage As cg  WITH (NOLOCK) ON cg.wCageCodeIn = iou.wCageCodeIn LEFT OUTER JOIN
                      dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID Left JOin
					  dbo.mLookUp as ml on iou.wSite=ml.wCode and ml.wType IN ('IOUSITE','F_GAMESITE') LEFT JOIN
					  dbo.mCurrency as mcurr on iou.wCurrCode=mcurr.wCurrCode LEFT JOIN
					  cteAllOperateTran opt on opt.wRefNo = iou.wOperateRefNo
	),cteData
	AS(
		SELECT ROW_NUMBER() OVER (ORDER BY wAgentCode ASC, wCurDateTime DESC) AS wRowNum,RowID, wCompShortName, wCageCName, wAgentCode,wAgentCName, wAgentCode_Display,
			 wLoanDateTime,wBorrower,wRefNo,wAmountHKD,wPendingAmount,wRemark,wCreditDay,wTranType,wUserName,wCurDateTime,wAgentCodeIn,
			 (CASE WHEN wTranType = 'SR' OR wTranType = 'IR' OR wTranType = 'CIR' then null
					WHEN wDate = null THEN 0
					ELSE DATEDIFF(DD,ISNULL(wCheckOutDateTime,GETDATE()),GETDATE()) + 1 
				END) as wDaysPassed 
		FROM cteView cv
		LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (cv.wLineGrp,cv.wViewGrp) --2017-4-26  R#30371 加上wLineGrp處理
		WHERE	(wCompNo = @pCompNo) AND
				(wCageCodeIn = @pCageCodeIn) ANd
				(wDate = @pDate) AND
				(wType = @pType) AND
				(wTranType like '%'+ @pTranType) AND
				(@pCurrCode = '' OR wCurrCode = @pCurrCode) AND
				--((CHARINDEX(wLineGrp,@sCounterExcludeLineGrp)-1) < 0 )
				 --(wLineGrp NOT IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')))
				 ((@sInclude = 0 And g.wLineGrp is null) or (@sInclude = 1 And g.wLineGrp is not null)) --2017-4-26  R#30371 加上wLineGrp處理
		),cteCnt
		AS(
			SELECT COUNT(RowID) AS wCnt
			FROM cteData
			)
		SELECT *
		FROM cteData,cteCnt
		ORDER BY wAgentCode ASC,wCurDateTime DESC
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
			FETCH NEXT @pPageSize ROWS ONLY;

END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH

GO
