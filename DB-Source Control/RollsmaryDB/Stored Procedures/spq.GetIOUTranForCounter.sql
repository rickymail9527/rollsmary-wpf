SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTranForCounter]
	/*
		版面：轉碼-->櫃數表-->出M總數和回M總數Popup ，帳房日結表
		declare @pMsg VARCHAR(100)
		exec [spq].[GetIOUTranForCounter] 24,'2400000001','2014-10-28 00:00:00',N'Q','R','HKDA',1,20,@pMsg output
	*/
	@pCompNo		AS INT,
	@pCageCodeIn	AS Varchar(14),
	@pDate			AS DATETIME,
    @pLineGrp		AS NVARCHAR(10),
	@pTranType		AS VARCHAR(10),
	@pCurrCode		AS CHAR(3),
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
			@sCounterExcludeLineGrp		AS NVARCHAR(10),
			@sInclude AS SMALLINT
	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pCageCodeIn = ISNULL(@pCageCodeIn,'');
	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pTranType = ISNULL(@pTranType,'');
	SET @pPageSize = ISNULL(@pPageSize,0);
	SET @pPageNum = ISNULL(@pPageNum,1);
	SET @pMsg = 'OK';

	SELECT  TOP 1 @sYearMth = CONCAT(wYear,wMonth) 
		FROM mSettlePeriod AS MS
	WHERE @pCompNo = MS.wCompNo AND
		@pCageCodeIn = MS.wCageCodeIn AND
		@pDate > MS.wStartDate AND @pDate <= MS.wEndDate;

	SELECT TOP 1 @sCounterExcludeLineGrp = MC.wCounterExcludeLineGrp --2017-4-26  R#30371 加上wLineGrp處理
		FROM mCompanyLineGrp AS MC
	WHERE MC.wCompNo = @pCompNo AND
		MC.wCageCodeIn = @pCageCodeIn AND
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = CONCAT(@sYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	;WITH cteAllIOUTran AS (
		  SELECT
			 RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wRefNo, wCurrCode,
			 wFxRate, wAmount, wAmountHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt,
			 wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wOrgDate, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal,
			 wSettleCompNo, wSPIOURefNo, wToken, wCheckOutDateTime, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD, wBadDebt, wIOUContractNo,
			 wIOUContractNoAgentCodeIn, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wGuid
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT
			 RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wRefNo, wCurrCode,
			 wFxRate, wAmount, wAmountHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt,
			 wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wOrgDate, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal,
			 wSettleCompNo, wSPIOURefNo, wToken, wCheckOutDateTime, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD, wBadDebt, wIOUContractNo,
			 wIOUContractNoAgentCodeIn, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wGuid
		  FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
	),
	cteView
	AS
	(
		SELECT  iou.RowID, m.wLocation AS wCompLocation, m.wLocationGrp AS wCompLocationGrp, iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, iou.wShift, 
                iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, iou.wAgentStaff, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, 
                iou.wRefNo, iou.wCurrCode, iou.wFxRate, iou.wAmount, iou.wAmountHKD, iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, 
                iou.wStatus, iou.wLastSettleDate, iou.wReturnType, iou.wTotSetAmt, iou.wTotSetAmtHKD, iou.wReferRID, iou.wPeriodCodeIn, iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, 
                iou.wConditionType, iou.wVoidRid, ISNULL(iou.wIsVoid, 'N') AS wIsVoid, iou.wCageTotal, iou.wGroupTotal, iou.wGroupAllTotal, iou.wSettleCompNo, iou.wSPIOURefNo, 
                iou.wToken, iou.wCheckOutDateTime, aR.wAgentCode AS wAgentCodeRoll, aR.wAgentCode_Old AS wAgentCode_OldRoll, 
                aR.wAgentCode_Src AS wAgentCode_SrcRoll, aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, cg.wShortName AS wCompShortName, cg.wCName AS wCageCName,
                CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','PO') THEN (iou.wAmount - iou.wTotSetAmt) ELSE (iouCS.wAmount - iouCS.wTotSetAmt) END AS wPendingAmount, 
                CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','PO') THEN (iou.wAmountHKD - iou.wTotSetAmtHKD) ELSE (iouCS.wAmountHKD - iouCS.wTotSetAmtHKD) 
                END AS wPendingAmountHKD, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName AS wAgentCName, a.wEName AS wAgentEName, 
                a.wAgentCode_Display, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, ag.wAgentCode AS wGuarantorCode, 
                ag.wAgentCode_Old AS wGuarantorCode_Old, ag.wAgentCode_Src AS wGuarantorCode_Src, ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName, 
                u.wCName AS wUserName, u.wUsrId AS wUsrID, iou.wTotSetAmt * 0.0 AS wAgentSelfTotalAmount, iou.wTotSetAmtHKD * 0.0 AS wAgentSelfTotalAmountHKD, 
                'N' AS wSMSSelected, iou.wCustomerRid AS wCustomerRowID, uu.wUsrId AS wAuthUsrID, uu.wCName AS wAuthCName, mc.wIDNo, 
                iou.wTotSetAmt * 0.0 AS wPenaltyAmount, iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid, iou.wTotSetAmtHKD * 0.0 AS wPenaltyAmountHKD, 
                iou.wPenaltyRtnAmountHKD, (CASE WHEN (isnull(iou.wBadDebt, '') = '' OR
                iou.wBadDebt = 'N') THEN 'N' ELSE 'Y' END) AS wBadDebt, iou.wIOUContractNo, iou.wIOUContractNoAgentCodeIn, iou.wCashIOUContractNo, iou.wBPlayRefNo, 
                iou.wFBPlayRefNo
				,iou.wTelbSessionID,iou.wGuid
		FROM  cteAllIOUTran AS iou LEFT OUTER JOIN
                cteAllIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','PR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','PO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
                dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
                dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
                dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
                dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
                dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
				dbo.mCage AS cg WITH (NOLOCK) ON cg.wCageCodeIn = iou.wCageCodeIn LEFT OUTER JOIN
				dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID
	),cteData
	AS(
		SELECT ROW_NUMBER() OVER (ORDER BY wAgentCode ASC, wCurDateTime DESC) AS wRowNum,RowID,wCompShortName, wCageCName, wAgentCode,wAgentCName, wAgentCode_Display
			wCurDateTime,wBorrower,wRefNo,wAmount,wPendingAmount,wRemark,wCreditDay,wTranType,wUserName,wAgentCodeIn,
			(CASE WHEN wTranType = 'SR' OR wTranType = 'IR' OR wTranType = 'CIR' then null
				WHEN wDate = null THEN 0
				ELSE DATEDIFF(DD,ISNULL(wCheckOutDateTime,wCurDateTime),GETDATE()) + 1
			END) as wDaysPassed 
		FROM cteView cv
		LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (cv.wLineGrp,cv.wViewGrp) --2017-4-26  R#30371 加上wLineGrp處理
		WHERE (@pCompNo = 0 OR wCompNo = @pCompNo) AND
			  (@pCageCodeIn = '' OR wCageCodeIn = @pCageCodeIn) AND
			  (@pDate IS NULL OR wDate = @pDate) AND
			  (@pTranType = '' OR wTranType like '%'+ @pTranType) AND
			  (@pCurrCode = '' OR wCurrCode = @pCurrCode) AND
			  --((CHARINDEX(wLineGrp,@sCounterExcludeLineGrp)-1) < 0 )
			  --(wLineGrp NOT IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')))
			  ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null)) --2017-4-26  R#30371 加上wLineGrp處理
		),cteCnt
	AS(
		SELECT COUNT(RowID) AS wCnt
		FROM cteData
		)
	SELECT *
	FROM cteData,cteCnt
	ORDER BY wRowNum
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
