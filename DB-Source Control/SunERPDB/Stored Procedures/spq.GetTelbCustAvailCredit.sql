SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelbCustAvailCredit](
	/*
		EXEC [spq].[GetTelbCustAvailCredit] 3300020178

		Remark:獲取電投客人的可用上限(餘額)
	*/
	@pCustomerRID BIGINT
) 
AS 
BEGIN
	SET NOCOUNT ON;
	;WITH ctePoint AS (
		SELECT etcb.AgentCodeIn,
			etcb.CustomerRID,
			SUM(CASE WHEN etcb.CreditType IN ('LIVE_WIN_LOSS') THEN 0 ELSE etcb.Amount * cl.wFxRate END) AS TotAmount
		FROM dbo.TelebetCreditBal etcb WITH(NOLOCK)
		LEFT JOIN RollsMary.dbo.mCustomer mc WITH(NOLOCK)
			ON mc.RowID = etcb.CustomerRID
		LEFT JOIN (
			SELECT *
			FROM RollsMary.dbo.fnGetCurrListByDate('', '', NULL)
			) cl
			ON etcb.CurrCode = cl.wCurr
				AND mc.wTelbCurrCode = cl.wToCurr
		WHERE etcb.CustomerRID = @pCustomerRID
		GROUP BY etcb.AgentCodeIn,
			etcb.CustomerRID
	),cteCurAdmissionInfo AS (
		SELECT tt.CustomerRID, SUM(ttd.Amount) AS UsedCredit
		FROM dbo.TelebetTran tt WITH(NOLOCK)
		INNER JOIN dbo.TelebetTranDtl ttd WITH(NOLOCK)
			ON ttd.AdmissionID = tt.AdmissionID
		WHERE tt.SysStatus = 'O'
			AND ttd.SysStatus IN ('C')
			AND ttd.ActionType = 'FUND_IN_REQUEST'
			AND tt.CustomerRID = @pCustomerRID
		GROUP BY tt.CustomerRID
	)
	SELECT ma.wAgentCodeIn AS AgentCodeIn,
		ma.wAgentCode AS AgentCode,
		ma.wAgentCode_Old AS AgentCode_Old,
		ma.wAgentCode_Display AS AgentCode_Display,
		mc.wTelbCustomerID AS TelbCustomerID,
		mc.wCustCName AS CustCName,
		mc.wTelbCreditType AS TelbCreditType,
		mc.wTelbNotifyAgent AS TelbNotifyAgent,
		mc.wTelbBPlayRatio AS TelbBPlayRatio,
		mc.wStatus AS CustStatus,
        ISNULL(cp.TotAmount, 0) - ISNULL(ccai.UsedCredit, 0) AS AvailCredit
	FROM RollsMary.dbo.mCustomer mc WITH(NOLOCK)
	INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = mc.wAgentCodeIn
	LEFT JOIN ctePoint cp ON cp.CustomerRID = mc.RowID
	LEFT JOIN cteCurAdmissionInfo ccai ON ccai.CustomerRID = mc.RowID
	WHERE mc.RowID = @pCustomerRID

END
GO
