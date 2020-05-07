SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptChipTranAmtByCodeIn]
(
	@pType			nvarchar(10), 
	@pAgentCodeIn varchar(14), 
	@pFromDate		datetime, 
	@pCompNo		int
)
AS
BEGIN
	SELECT RowID, wCompLocation, wCompLocationGrp, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode
		   ,wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wGrpTotAmt_Cash, wPeriodCodeIn
		   ,wPrtPage, wPrtRow, wLinkRefNo, wMonthlyRowID, wGuid, wUpdBy, wUpdDt, wIsInternal, wIsTransfer, wInterestYearMth, wIsInterest, wAuthBy, wIOURefNo, wCompCName, wCurrCode
		   ,wCurrCName, wFxRate, wToken, wTotalAmount, wAgentCode, wAgentCode_Old, wAgentCode_Src, wAgentCName, wAgentEName, wUpLvlAgentCodeIn, wAllLevelAgentCodeIn, wLineGrp, wViewGrp
		   ,wTel, wUserName, wCashPendingAmount, wNNPendingAmount, wAgentCode_Display, wTotalPendingAmount, wTotalSetAmt, wTotalCashChip, wNewRefNo, wAuthCName, wCustomerRowID 
		FROM dbo.vwChipTran
		WHERE @pType = wType
			  AND @pAgentCodeIn = wAgentCodeIn
			  AND (wCurDateTime < @pFromDate OR @pFromDate IS NULL)
			  AND (@pCompNo = 0 OR @pCompNo = wCompNo)
		ORDER BY wCurDateTime DESC;
END



GO
