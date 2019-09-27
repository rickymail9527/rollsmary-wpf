SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptIOUTranByCageByFilter]
	@pAllLevelAgentCodeIn	VARCHAR(200),
	@pStatus				VARCHAR(2),
	@pFDate					DATETIME,
	@pTDate					DATETIME,
	@pCompNo				INT,
	@pRefNo varchar(15),
	@pLineGrp nvarchar(10),
	@pIOUType				VARCHAR(10),
	@pLocationGrp varchar(15)
AS
BEGIN TRY
	SET NOCOUNT ON;

	SET @pAllLevelAgentCodeIn = ISNULL(@pAllLevelAgentCodeIn,'');
	SET @pStatus = ISNULL(@pStatus,'');
	SET @pIOUType = ISNULL(@pIOUType,'');
	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pRefNo = ISNULL(@pRefNo,'');
	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pLocationGrp = ISNULL(@pLocationGrp,'');
	
	WITH cteAllIOUTran AS (
	   SELECT
		  RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wOrgDate, wRefNo,
		  wCurrCode, wFxRate, wAmount, wAmountHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wReturnType,
		  wTotSetAmt, wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal,
		  wSettleCompNo, wSPIOURefNo, wToken, wCheckOutDateTime, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD, wBadDebt, wIOUContractNo,
		  wIOUContractNoAgentCodeIn, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wTelebetRid, wTelebetSessionID, wGuid
	   FROM dbo.eIOUTran AS eit
	   UNION ALL
	   SELECT
		  RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wOrgDate, wRefNo,
		  wCurrCode, wFxRate, wAmount, wAmountHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wReturnType,
		  wTotSetAmt, wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal,
		  wSettleCompNo, wSPIOURefNo, wToken, wCheckOutDateTime, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD, wBadDebt, wIOUContractNo,
		  wIOUContractNoAgentCodeIn, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wTelebetRid, wTelebetSessionID, wGuid
	   FROM arch.vwIOUTran AS vit
	),
	cteViewData 
	AS(SELECT iou.RowID, m.wLocation AS wCompLocation, m.wLocationGrp AS wCompLocationGrp, iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, iou.wShift, 
			iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, iou.wAgentStaff, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, 
			iou.wRefNo, iou.wCurrCode, iou.wFxRate, iou.wAmount, iou.wAmountHKD, iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, 
			iou.wStatus, iou.wLastSettleDate, iou.wReturnType, iou.wTotSetAmt, iou.wTotSetAmtHKD, iou.wReferRID, iou.wPeriodCodeIn, iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, 
			iou.wConditionType, iou.wVoidRid, ISNULL(iou.wIsVoid, 'N') AS wIsVoid, iou.wCageTotal, iou.wGroupTotal, iou.wGroupAllTotal, iou.wSettleCompNo, iou.wSPIOURefNo, 
			iou.wToken, iou.wCheckOutDateTime, aR.wAgentCode AS wAgentCodeRoll, aR.wAgentCode_Old AS wAgentCode_OldRoll, 
			aR.wAgentCode_Src AS wAgentCode_SrcRoll, aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, m.wShortName AS wCompShortName, 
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
			,iou.wTelbSessionID, iou.wTelebetRid, iou.wTelebetSessionID,iou.wGuid
	FROM	cteAllIOUTran AS iou LEFT OUTER JOIN
			cteAllIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','PR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','PO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
			dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
			dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
			dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
			dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
			dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID
	), cteData 
	AS(
		SELECT * FROM cteViewData	WHERE  (@pAllLevelAgentCodeIn = '' OR wAllLevelAgentCodeIn LIKE '%' + @pAllLevelAgentCodeIn +'%') AND 
			(@pStatus = '' OR wStatus = @pStatus) AND 
			(@pIOUType = '' OR wIOUType = @pIOUType) AND
			(@pFDate IS NULL OR wCurDateTime > = @pFDate) AND (@pTDate IS NULL OR wCurDateTime <= @pTDate) AND
			(@pCompNo = 0 OR wCompNo = @pCompNo) AND
			(@pRefNo = '' OR wRefNo = @pRefNo) AND 
			(@pLineGrp = '' OR wLineGrp = @pLineGrp OR wViewGrp = @pLineGrp) AND
			(@pLocationGrp = '' OR wCompLocationGrp=@pLocationGrp)
			),
	cteView
	AS (
		SELECT *
		FROM cteData
		WHERE (
				@pStatus = 'O'
				AND wPendingAmount > 0
				AND wStatus = @pStatus
				)
			OR (
				@pStatus <> 'O'
				AND wStatus = @pStatus
				)
			OR (@pStatus = '')
		),
	cteCnt 
	AS(
		SELECT COUNT(cd.RowID) AS wCnt 
			FROM cteView AS cd
	)
	SELECT *
		FROM cteView AS cd,
			cteCnt AS cc
		ORDER BY wCurDateTime DESC ;
		
END TRY
BEGIN CATCH	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH
GO
