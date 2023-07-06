SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [mtb].[GetSMSBuyChip] (
	/*
		版面：買碼（電投戶口）（聯盟E城）

		exec [telb].[SCMv3_GetSMSBuyChip] 34000000010031
	*/
	@pTelebetTranDtlRID BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sCustomerRID BIGINT

	SELECT @sCustomerRID = tt.CustomerRID 
	FROM SUNERP.dbo.TelebetTranDtl ttd WITH(NOLOCK)
	INNER JOIN SUNERP.dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = ttd.AdmissionID
	WHERE ttd.RowID = @pTelebetTranDtlRID

	;WITH ctePoint AS (
		SELECT etcb.AgentCodeIn,
			etcb.CustomerRID,
			SUM(etcb.Amount * cl.wFxRate) AS TotAmount
		FROM RollsMary.dbo.mCustomer mc 
		LEFT JOIN SUNERP.dbo.TelebetCreditBal etcb
			ON mc.RowID = etcb.CustomerRID
		LEFT JOIN (
			SELECT *
			FROM RollsMary.dbo.fnGetCurrListByDate('', '', NULL)
			) cl
			ON etcb.CurrCode = cl.wCurr
				AND mc.wTelbCurrCode = cl.wToCurr
		WHERE mc.RowID = @sCustomerRID
		GROUP BY etcb.AgentCodeIn,
			etcb.CustomerRID
	), cteCurAdmissionInfo AS (
		SELECT tt.CustomerRID, SUM(ttd.Amount) AS UsedCredit
		FROM SUNERP.dbo.TelebetTran tt
		INNER JOIN SUNERP.dbo.TelebetTranDtl ttd
			ON ttd.AdmissionID = tt.AdmissionID
		WHERE tt.SysStatus = 'O'
			AND ttd.SysStatus IN ('O', 'C')
			AND ttd.ActionType = 'FUND_IN_REQUEST'
			AND tt.CustomerRID = @sCustomerRID
		GROUP BY tt.CustomerRID
	) 
	SELECT tt.CompNo AS CompNo, ttd.Amount AS Amount, 
		   ISNULL(cp.TotAmount, 0) - ISNULL(ccai.UsedCredit, 0) AS TelbCreditAvaliable,
		   tt.CustomerRID AS CustomerRID
	FROM SUNERP.dbo.TelebetTranDtl ttd WITH(NOLOCK)
	INNER JOIN SUNERP.dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = ttd.AdmissionID 
	INNER JOIN RollsMary.dbo.mCustomer mc WITH(NOLOCK) ON mc.RowID = tt.CustomerRID
	LEFT JOIN ctePoint cp ON mc.wAgentCodeIn = cp.AgentCodeIn AND mc.RowID = cp.CustomerRID
	LEFT JOIN cteCurAdmissionInfo ccai ON ccai.CustomerRID = mc.RowID
	WHERE ttd.RowID = @pTelebetTranDtlRID

	
END
GO
