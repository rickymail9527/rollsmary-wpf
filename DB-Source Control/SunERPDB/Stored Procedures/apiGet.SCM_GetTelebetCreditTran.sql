SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_GetTelebetCreditTran] (
	/*
		exec [apiGet].[SCM_GetTelebetCreditTran] '', 0, '', '', '', '2018-01-20 16:52:56.6630000', '2018-11-28 10:29:35.2100000','', 1, 20
		Remark:RollsMary.WebAPI.SCM.Controllers.V3 的api:getTelebetCreditTran
	*/
	@pAgentCodeIn VARCHAR(14),
	@pUpLvlCustomerRid BIGINT,
	@pTelbCustomerID VARCHAR(30),
	@pTelbCreditType VARCHAR(20),
	@pActionType VARCHAR(20),
	@pFromDate DATETIME2(7),
	@pToDate DATETIME2(7),
	@pPlatform varchar(20),
	@pPageNo INT = 1,
	@pPageSize INT = 20
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sTotRecCount AS INT
	DECLARE @sTotCustWinLossAmt AS NUMERIC(18, 4)
	DECLARE @sTotAgentWinLossAmt AS NUMERIC(18, 4)

	SELECT @sTotRecCount = COUNT(*),
		   @sTotCustWinLossAmt = sum(tct.Amount),
		   @sTotAgentWinLossAmt = sum((tct.Amount * ISNULL(tt.Ratio,0)) / 100)
	FROM dbo.TelebetCreditTran tct
	LEFT JOIN dbo.TelebetTran tt ON tt.AdmissionID = tct.AdmissionID
	INNER JOIN RollsMary.dbo.mCustomer mc
		ON tct.CustomerRID = mc.RowID
	LEFT JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = mc.wAgentCodeIn
	WHERE (
			mc.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			tct.CreditType = @pTelbCreditType
			OR @pTelbCreditType = ''
			)
		AND (
			tct.ActionType = @pActionType
			OR @pActionType = ''
			)
		AND (
			mc.wTelbCustomerID LIKE '%' + @pTelbCustomerID + '%'
			OR mc.wTelbCustomerNumID LIKE '%' + @pTelbCustomerID + '%'
			OR mc.wGameOpUserId LIKE '%' + @pTelbCustomerID + '%'
			)
		AND tct.CrtTimestamp BETWEEN @pFromDate AND @pToDate
		AND (
				mc.wUpLvlCustomerRid = @pUpLvlCustomerRid
				OR @pUpLvlCustomerRid = 0
				)
		AND (mc.wPlatform = @pPlatform OR @pPlatform = '')

	SELECT @sTotRecCount AS TotRecCount,
		@sTotCustWinLossAmt AS TotCustWinLossAmt,
		@sTotAgentWinLossAmt AS TotAgentWinLossAmt,
		tct.CreditType AS TelbCreditType,
		tct.ActionType,
		tct.CrtTimestamp,
		mc.wTelbCustomerID AS TelbCustomerID,
		mc.wCustCName AS CustCName,
		tct.CurrCode AS CurrCode,
		tct.Amount AS CreditAmt,
		tct.AmountBal AS CreditAmtBal,
		tct.AdmissionID,
		tct.TranRID,
		tct.Remark,
		tct.UpdDt AS LastUpdate,
		tt.Ratio,
		CAST((tct.Amount * ISNULL(tt.Ratio,0)) / 100 AS NUMERIC(18, 4)) AS AgentWinLossAmt
	FROM dbo.TelebetCreditTran tct
	INNER JOIN RollsMary.dbo.mCustomer mc
		ON tct.CustomerRID = mc.RowID
	LEFT JOIN dbo.TelebetTran tt ON tt.AdmissionID = tct.AdmissionID
	WHERE (
			mc.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			tct.CreditType = @pTelbCreditType
			OR @pTelbCreditType = ''
			)
		AND (
			tct.ActionType = @pActionType
			OR @pActionType = ''
			)
		AND (
			mc.wTelbCustomerID LIKE '%' + @pTelbCustomerID + '%'
			OR mc.wTelbCustomerNumID LIKE '%' + @pTelbCustomerID + '%'
			OR mc.wGameOpUserId LIKE '%' + @pTelbCustomerID + '%'
			)
		AND tct.CrtTimestamp BETWEEN @pFromDate AND @pToDate
		AND (
				mc.wUpLvlCustomerRid = @pUpLvlCustomerRid
				OR @pUpLvlCustomerRid = 0
				)
		AND (mc.wPlatform = @pPlatform OR @pPlatform = '')

	ORDER BY tct.CrtTimestamp DESC OFFSET (@pPageNo - 1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END
GO
