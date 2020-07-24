SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetSpecialIOUTranByCage]
(
	@pCageCodeIn			VARCHAR(14),
	@pTranType				VARCHAR(10),
	@pUserLineGrp			NVARCHAR(10),
	@pCompCurrCode			VARCHAR(3),
	@pSite					VARCHAR(15),
	@pBetLocation			NVARCHAR(50), 
	@pAllLevelAgentCodeIn	VARCHAR(200),
	--@pStatus VARCHAR(1),
	@pIsStatusOpenOnly		BIT,
	@pIsStatusCompleteOnly	BIT,
	@pCompNo				INT,
	@pCompLocation			VARCHAR(50),
	@pCompLocationGrp		VARCHAR(15),
	@pRefNo					VARCHAR(50),
	@pOperateRefNo			VARCHAR(20),
	@pForeignTourNo			VARCHAR(20),
	@pType					VARCHAR(50),
	@pFromDate				DATETIME,
	@pToDate				DATETIME,

	--@pIsReturn BIT,

	@pPageSize				INT = 20,
	@pPageNum				INT = 1,
	@pMsg					VARCHAR(100) OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @pTranTypeRtn VARCHAR(50) = REPLACE(@pTranType, 'O', 'R'), @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  [dbo].[fnGetIsOpNewDbFlow]();
	SET @pMsg = 'OK';
	WITH cteAllCapitalTran AS (
			SELECT RowID, wAmount, wAmountHKD, wRefNo, wIOURefNo, wTranType, wType, wCurrCode, wOperateRefNo FROM dbo.eCapitalTran AS ect WITH (nolock)
			 WHERE wTranType = 'CS' AND wType = 'H'
			UNION ALL
			SELECT RowID, wAmount, wAmountHKD, wRefNo, wIOURefNo, wTranType, wType, wCurrCode, wOperateRefNo FROM arch.vwCapitalTran AS vct WITH (nolock) 
			 WHERE wTranType = 'CS' AND wType = 'H'
	),
	cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.wStatus FROM dbo.eOperateTran AS eot WITH (nolock)
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.wStatus FROM arch.vwOperateTran AS vot WITH (nolock)
	),
	cteAllSpecialIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate,wLoanDateTime,wCheckOutDateTime, wCurDateTime, wInputDateTime, wShift, 
		wCounter, wTranType, wIOUType, wAgentCodeIn , wAgentCodeInRoll, wAgentStaff, wCustomerRid, wOrgDate, wRefNo, wCurrCode,
		wFxRate, wSettleCurrCode, wAmount, wAmountHKD, wAmountForeign, wFxRateHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn,
		wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wToken, wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy,
		wUpdDt, wAuthBy, wConditionType, wGroupTotal, wGroupAllTotal, wSettleCompNo, wPenaltyRtnAmount, wPenaltyRtnRid, wType,
		wIsVoid, wVoidRid, wSite, wBetLocation, wBadDebt, wOperateRefNo, wForeignRefNo, wForeignTourNo, wGuid, wSysRemark
		FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate,wLoanDateTime,wCheckOutDateTime, wCurDateTime, wInputDateTime, wShift, 
		wCounter, wTranType, wIOUType, wAgentCodeIn , wAgentCodeInRoll, wAgentStaff, wCustomerRid, wOrgDate, wRefNo, wCurrCode,
		wFxRate, wSettleCurrCode, wAmount, wAmountHKD, wAmountForeign, wFxRateHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn,
		wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wToken, wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy,
		wUpdDt, wAuthBy, wConditionType, wGroupTotal, wGroupAllTotal, wSettleCompNo, wPenaltyRtnAmount, wPenaltyRtnRid, wType,
		wIsVoid, wVoidRid, wSite, wBetLocation, wBadDebt, wOperateRefNo, wForeignRefNo, wForeignTourNo, wGuid, wSysRemark 
		FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	),
	tViewData AS
	(SELECT iou.RowID, m.wCurrCode AS wCompCurrCode,m.wLocation AS wCompLocation,m.wLocationGrp AS wCompLocationGrp,iou.wCompNo, iou.wCageCodeIn, iou.wDate,iou.wLoanDateTime
			,iou.wCheckOutDateTime, iou.wCurDateTime,iou.wInputDateTime, iou.wShift, iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, iou.wAgentStaff
			,iou.wCustomerRid, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, iou.wRefNo, iou.wCurrCode, iou.wFxRate,mcurr.wCName AS wCurrName,iou.wSettleCurrCode
			,iou.wAmount AS wAmount, iou.wAmountHKD,iou.wAmountForeign, iou.wFxRateHKD,	iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus
			,iou.wLastSettleDate, iou.wReturnType, isnull(iou.wTotSetAmt,0) as wTotSetAmt, iou.wToken, ISNULL(iou.wTotSetAmtHKD,0) AS wTotSetAmtHKD, iou.wReferRID, iou.wPeriodCodeIn
			,iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, iou.wConditionType, 
			aR.wAgentCode AS wAgentCodeRoll,
			--,(CASE WHEN aR.wLineGrp = 'V' THEN aR.wAgentCode_Old ELSE aR.wAgentCode END) AS wAgentCodeRoll
			iou.wGroupTotal, iou.wGroupAllTotal, iou.wSettleCompNo
			,aR.wAgentCode_Old AS wAgentCode_OldRoll, aR.wAgentCode_Src AS wAgentCode_SrcRoll, aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, mc2.wShortName AS wCompShortName
			,CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') THEN (iou.wAmount - isnull(iou.wTotSetAmt,0)) ELSE (iouCS.wAmount - isnull(iouCS.wTotSetAmt,0)) END AS wPendingAmount
			,CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') THEN (iou.wAmountHKD - isnull(iou.wTotSetAmtHKD,0)) ELSE (iouCS.wAmountHKD - isnull(iouCS.wTotSetAmtHKD,0))	END AS wPendingAmountHKD,
			a.wAgentCode,
			--(CASE WHEN a.wLineGrp = 'V' THEN a.wAgentCode_Old ELSE a.wAgentCode END) AS wAgentCode,
			a.wAgentCode_Old, a.wAgentCode_Src, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp
			,ag.wAgentCode AS wGuarantorCode, ag.wAgentCode_Old AS wGuarantorCode_Old, ag.wAgentCode_Src AS wGuarantorCode_Src, ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName
			,u.wCName AS wUserName, isnull(iou.wTotSetAmt,0) * 0.0 AS wAgentSelfTotalAmount, 'N' AS wSMSSelected, iou.wCustomerRid AS wCustomerRowID, iou.wType, uu.wCName AS wAuthCName
			,mc.wIDNo, isnull(iou.wTotSetAmt,0) * 0.0 AS wPenaltyAmount, isnull(iou.wTotSetAmtHKD,0) * 0.0 AS wPenaltyAmountHKD, iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid
			,iou.wSite,iou.wBetLocation,ml.wTitle as wSiteName, 
			a.wAgentCode_Display as wAgentCode_Display,
			--(CASE WHEN a.wLineGrp = 'V' THEN '('+a.wAgentCode_Old+')'+a.wAgentCode ELSE a.wAgentCode_Display END) AS wAgentCode_Display,
			iou.wIsVoid,iou.wVoidRid, CAST('' AS NVARCHAR(15)) AS wIOURefNo
			,(CASE WHEN (isnull(iou.wBadDebt,'') = '' or iou.wBadDebt = 'N') THEN 'N' ELSE 'Y' END ) as wBadDebt, iou.wOperateRefNo
			,(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS CHAR(1)) ELSE opt.wStatus END) AS wOperateStatus
			,(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NVARCHAR(3)) ELSE (CASE WHEN opt.wStatus = '1' THEN N'設定中' WHEN opt.wStatus = '2' THEN N'在場' WHEN opt.wStatus = '3' THEN N'離場' WHEN opt.wStatus = '4' THEN N'結算' END) END) AS wOperateStatusDesc
			,iou.wForeignRefNo, iou.wForeignTourNo,iou.wGuid,iou.wSysRemark, mc2.wCName AS wCageCName
			, a.wViewGrp, isnull(ect.wAmount,0) AS wHoldChipAmount, isnull(ect.wAmountHKD,0) AS wHoldChipAmountHKD , isnull(ect.wRefNo,'') AS wHoldChipRefNo, isnull(mccurr.wCName,'') AS wHoldChipCurrName
		FROM cteAllSpecialIOUTran AS iou LEFT OUTER JOIN
			cteAllSpecialIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','TSR','CWR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
			dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
			dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
			dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
			dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
			dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID Left JOin
			dbo.mLookUp as ml on iou.wSite=ml.wCode and ml.wType IN ('IOUSITE','F_GAMESITE') LEFT JOIN
			dbo.mCurrency as mcurr on iou.wCurrCode=mcurr.wCurrCode LEFT JOIN
			cteAllOperateTran opt on opt.wRefNo = iou.wOperateRefNo LEFT OUTER JOIN
			dbo.mCage AS mc2 WITH (NOLOCK) ON mc2.wCageCodeIn = iou.wCageCodeIn LEFT JOIN
			eCapitalTran ect WITH (NOLOCK) ON ect.wOperateRefNo = iou.wOperateRefNo AND ect.wTranType = 'CS' AND ect.wType = 'H' LEFT JOIN
			dbo.mCurrency mccurr WITH (NOLOCK)  ON ect.wCurrCode = mccurr.wCurrCode
	)
    ,tResult AS (
		SELECT
			ROW_NUMBER() OVER (ORDER BY wInputDateTime DESC,wCurDateTime DESC) AS wRowNum,
		  tViewData.*
	  FROM tViewData
	  WHERE (ISNULL(@pCageCodeIn,'') = '' OR wCageCodeIn = @pCageCodeIn)
		AND (ISNULL(@pTranType, '') = '' OR (wTranType = @pTranType) OR wTranType = @pTranTypeRtn)
		AND (ISNULL(@pCompCurrCode,'') = '' OR wCurrCode = @pCompCurrCode)
		AND (ISNULL(@pSite,'') = '' OR wSite = @pSite)
		AND (ISNULL(@pBetLocation,'') = '' OR wBetLocation LIKE ('%' + @pBetLocation + '%'))
		AND (ISNULL(@pAllLevelAgentCodeIn,'') = '' OR wAllLevelAgentCodeIn LIKE ('%' + @pAllLevelAgentCodeIn + '%'))
		AND ((@pIsStatusOpenOnly = 1 AND wPendingAmount <> 0 AND wStatus = 'O') OR
		(@pIsStatusCompleteOnly = 1 AND wStatus = 'C') OR
		(@pIsStatusOpenOnly = 0 AND @pIsStatusCompleteOnly = 0))
		AND (ISNULL(@pCompNo,'') = '' OR wCompNo = @pCompNo)
		AND  (ISNULL(@pUserLineGrp,'') = '' OR @pUserLineGrp IN(wLineGrp, wViewGrp))
		AND (ISNULL(@pCompLocation,'') = '' OR wCompLocation = @pCompLocation)
		AND (ISNULL(@pCompLocationGrp,'') = '' OR wCompLocationGrp = @pCompLocationGrp)
		AND (ISNULL(@pRefNo,'') = '' OR wRefNo = @pRefNo)
		AND (ISNULL(@pOperateRefNo,'') = '' OR wOperateRefNo = @pOperateRefNo)
		AND (ISNULL(@pForeignTourNo,'') = '' OR wForeignTourNo = @pForeignTourNo) 
		AND (ISNULL(@pType,'') = '' OR wType = @pType) 
		AND (wLoanDateTime >= ISNULL(@pFromDate, '1990-01-01')) 
		AND (wLoanDateTime <= ISNULL(@pToDate, '2099-12-31')) 
	), tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wInputDateTime DESC,wCurDateTime DESC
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
