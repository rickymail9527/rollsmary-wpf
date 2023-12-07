SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCapitalTran_Store_RefNo] (
	@pRowID BIGINT = 0,
	@pRefNo VARCHAR(15),
	@pTranType CHAR(2)
	)
	/*    
	2019-09-17 11:08:42 Add 新月息 wMIType
	
	*/
AS
BEGIN
	;WITH cteAllCapitalTran AS (
		SELECT RowID,
			wCompNo,
			wCageCodeIn,
			wDate,
			wCurDateTime,
			wShift,
			wOrgDate,
			wTranType,
			wAgentCodeIn,
			wDepositor,
			wRefNo,
			wChipCode,
			wAmount,
			wAmount_ToNew,
			wDayIssueInterest,
			wType,
			wSysRemark,
			wRemark,
			wStatus,
			wLastSettleDate,
			wTotSetAmt,
			wGrpTotAmt,
			wPeriodCodeIn,
			wPrtPage,
			wPrtRow,
			wLinkRefNo,
			wGuid,
			wUpdBy,
			wUpdDt,
			wIsInternal,
			wIsInterest,
			wInterestYearMth,
			wAuthBy,
			wCustomerRid,
			wRate,
			wIsIncludeCredit,
			wVoidRid,
			wIsVoid,
			wIOURid,
			wIOUType,
			wIOURefNo,
			wFreezeType,
			wOperateRefNo,
			wForeignRefNo,
			wForeignTourNo,
			wCurrCode,
			wFxRate,
			wAmountHKD,
			wAmount_ToNewHKD,
			wTotSetAmtHKD,
			wGrpTotAmtHKD,
			wToken,
			wMType,
			wBPlayRefNo,
			wFBPlayRefNo,
			wTelbSessionID,
			wLineGrp,
			wTelebetRid,
			wTelebetSessionID,
			wMIType,      --Add 新月息 
			wEstUnHoldDate -- added on 25/02/2021
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID,
			wCompNo,
			wCageCodeIn,
			wDate,
			wCurDateTime,
			wShift,
			wOrgDate,
			wTranType,
			wAgentCodeIn,
			wDepositor,
			wRefNo,
			wChipCode,
			wAmount,
			wAmount_ToNew,
			wDayIssueInterest,
			wType,
			wSysRemark,
			wRemark,
			wStatus,
			wLastSettleDate,
			wTotSetAmt,
			wGrpTotAmt,
			wPeriodCodeIn,
			wPrtPage,
			wPrtRow,
			wLinkRefNo,
			wGuid,
			wUpdBy,
			wUpdDt,
			wIsInternal,
			wIsInterest,
			wInterestYearMth,
			wAuthBy,
			wCustomerRid,
			wRate,
			wIsIncludeCredit,
			wVoidRid,
			wIsVoid,
			wIOURid,
			wIOUType,
			wIOURefNo,
			wFreezeType,
			wOperateRefNo,
			wForeignRefNo,
			wForeignTourNo,
			wCurrCode,
			wFxRate,
			wAmountHKD,
			wAmount_ToNewHKD,
			wTotSetAmtHKD,
			wGrpTotAmtHKD,
			wToken,
			wMType,
			wBPlayRefNo,
			wFBPlayRefNo,
			wTelbSessionID,
			wLineGrp,
			wTelebetRid,
			wTelebetSessionID ,
			'' AS wMIType,        --Add 新月息 
			NULL AS wEstUnHoldDate -- added on 25/02/2021
		FROM arch.vwCapitalTran AS vct WITH (nolock)
	)
	SELECT
		--RowID, wCompNo, wCageCodeIn, wCurDateTime, wShift, wOrgDate, wTranType,wAgentCodeIn,wDepositor,wRefNo
		--	,wChipCode,wChipCode,wAmount, wAmount_ToNew,wDayIssueInterest,wType,wRemark,wStatus,wTotSetAmt,wGrpTotAmt,
		--	wPeriodCodeIn,w
		ect.RowID,
		ect.wCompNo,
		ect.wCageCodeIn,
		ect.wDate,
		ect.wCurDateTime,
		ect.wShift,
		ect.wOrgDate,
		ect.wTranType,
		ect.wAgentCodeIn,
		ect.wDepositor,
		ect.wRefNo,
		ect.wChipCode,
		ect.wAmount,
		ect.wAmount_ToNew,
		ect.wDayIssueInterest,
		ect.wType,
		ect.wSysRemark,
		ect.wRemark,
		ect.wStatus,
		ect.wLastSettleDate,
		ect.wTotSetAmt,
		ect.wGrpTotAmt,
		ect.wPeriodCodeIn,
		ect.wPrtPage,
		ect.wPrtRow,
		ect.wLinkRefNo,
		ect.wGuid,
		ect.wUpdBy,
		ect.wUpdDt,
		ect.wIsInternal,
		ect.wIsInterest,
		ect.wInterestYearMth,
		ect.wAuthBy,
		ect.wCustomerRid,
		ect.wRate,
		ect.wIsIncludeCredit,
		ect.wVoidRid,
		ect.wIsVoid,
		ect.wIOURid,
		ect.wIOUType,
		ect.wIOURefNo,
		ect.wFreezeType,
		ect.wOperateRefNo,
		ect.wForeignRefNo,
		ect.wForeignTourNo,
		ect.wCurrCode,
		ect.wFxRate,
		ect.wAmountHKD,
		ect.wAmount_ToNewHKD,
		ect.wTotSetAmtHKD,
		ect.wGrpTotAmtHKD,
		ect.wToken,
		ect.wMType,
		ect.wBPlayRefNo,
		ect.wFBPlayRefNo,
		ect.wTelbSessionID,
		ect.wLineGrp,
		ect.wTelebetRid,
		ect.wTelebetSessionID,
		ect.wMIType,       --Add 新月息 
		a.wCName AS wAgentCName,
		a.wAgentCode,
		cu.wCName AS wCurrCName,
		mc.wIDNo,
		p.ProgramName,
		pc.RefNo AS ProgramRefNo,
		ect.wEstUnHoldDate   -- added on 25/02/2021
	FROM cteAllCapitalTran ect
	LEFT JOIN mAgent AS a
		ON ect.wAgentCodeIn = a.wAgentCodeIn
	LEFT OUTER JOIN dbo.mCurrency AS cu
		ON ect.wCurrCode = cu.wCurrCode
	LEFT OUTER JOIN dbo.mCustomer AS mc
		ON ect.wCustomerRid = mc.RowID
	LEFT JOIN sunerp.dbo.ProgramCentreDtl pcd
		ON pcd.RefTable = 'eCapitalTran'
		AND pcd.RefRID = ect.RowID
		AND pcd.RefNo = ect.wRefNo
	LEFT JOIN sunerp.dbo.ProgramCentre pc
		ON pcd.ProgramCentreRID = pc.RowID
	LEFT JOIN SUNERP.dbo.Program p
		ON pc.ProgramRID = p.RowID
	WHERE (
			ect.RowID = @pRowID
			OR @pRowID = 0
			)
		AND (
			ect.wRefNo = @pRefNo
			OR @pRefNo = ''
			)
		AND (
			ect.wTranType = @pTranType
			OR @pTranType = ''
			)
		--block no param return all data
		AND NOT (
			@pRowID = 0 AND @pRefNo = ''
		)
END


GO
