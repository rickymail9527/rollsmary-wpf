SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [mtb].[GetSMSTelebetFundInFromEasyBet] (   
	/*
	版面:  call api: telebetFundInFromEasyBet 後發SMS  
	Remark: R#54744, OP#23490, [API+SP] 好E投錢包至電投賬戶（E城）
	exec [telb].[SCMv3_GetSMSTelebetFundInFromEasyBet] 34000000010072
	*/
	@pTelebetTranDtlRID BIGINT
)AS
BEGIN
	SET NOCOUNT ON;

	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sCustomerRID BIGINT

	SELECT @sCustomerRID = tt.CustomerRID 
	FROM SUNERP.dbo.TelebetTranDtl ttd
	INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttd.AdmissionID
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
	SELECT tt.AgentCodeIn AS AgentCodeIn,
		   ma.wAgentCode_Display AS AgentCode_Display,
		   ma.wCName AS AgentCName,
		   mc.wTelbCustomerID AS TelbCust_Display,
		   mc.wCustCName AS TelbCustCName,
		   CONCAT(' - ',FORMAT(tt.Ratio,N'#,##0.####'),'%') AS RatioStr,
		   ttd.Amount AS FundInAmount,
		   tt.CurrCode AS FundInCurrCode,
		   ISNULL(tghb.CustCurTableBal,0) AS CustCurTableBal,
		   ISNULL((ISNULL(cp.TotAmount, 0) - ISNULL(ccai.UsedCredit, 0)),0) AS AvailCredit,
		   ttd.UpdDT AS UpdDt
	FROM SUNERP.dbo.TelebetTranDtl ttd
	INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttd.AdmissionID
	LEFT JOIN SUNERP.dbo.TelebetGameHistBal tghb ON tghb.AdmissionID = ttd.AdmissionID
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = tt.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mCustomer mc ON mc.RowID = tt.CustomerRID
	LEFT JOIN ctePoint cp ON mc.wAgentCodeIn = cp.AgentCodeIn AND mc.RowID = cp.CustomerRID
	LEFT JOIN cteCurAdmissionInfo ccai ON ccai.CustomerRID = mc.RowID
	WHERE ttd.RowID = @pTelebetTranDtlRID

END
GO
