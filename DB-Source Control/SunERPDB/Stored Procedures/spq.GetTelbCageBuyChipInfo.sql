SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelbCageBuyChipInfo]
(
/*

		版面: 電投 --> 電投客人管理 -->賬房買碼
		Remark: 
		exec [spq].[GetTelbCageBuyChipInfo] 3300020457, 33, '3300000001'
*/
	@pCustomerRID  BIGINT,
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON;
	/*
	 2019-04-04 電投客人管理 賬房買碼callout zone cd 要放返晨麗2的(晨麗3登入可以確認晨麗2的E城出碼(同樣COD2可確認COD1))

	*/
	SET @pCageCodeIn = dbo.fnChangeTelebetLoginCageCodeInToActual(@pCageCodeIn);

	DECLARE @sZoneCD  VARCHAR(10)

	SELECT @sZoneCd = tcs.ZoneCD
	FROM dbo.TelebetCompSet tcs WITH(NOLOCK)
	WHERE tcs.CompNo = @pCompNo AND
		  tcs.CageCodeIn = @pCageCodeIn

	;WITH ctePoint AS (
		SELECT etcb.AgentCodeIn,
			etcb.CustomerRID,
			SUM(CASE WHEN etcb.CreditType IN ('LIVE_WIN_LOSS') THEN 0 ELSE etcb.Amount * cl.wFxRate END) AS TotAmount
		FROM RollsMary.dbo.mCustomer mc 
		LEFT JOIN dbo.TelebetCreditBal etcb
			ON mc.RowID = etcb.CustomerRID
		LEFT JOIN (
			SELECT *
			FROM RollsMary.dbo.fnGetCurrListByDate('', '', NULL)
			) cl
			ON etcb.CurrCode = cl.wCurr
				AND mc.wTelbCurrCode = cl.wToCurr
		WHERE mc.RowID = @pCustomerRID
		GROUP BY etcb.AgentCodeIn,
			etcb.CustomerRID
	), cteCurAdmissionInfo AS (
		SELECT tt.CustomerRID, SUM(ttd.Amount) AS UsedCredit
		FROM dbo.TelebetTran tt
		INNER JOIN dbo.TelebetTranDtl ttd
			ON ttd.AdmissionID = tt.AdmissionID
		WHERE tt.SysStatus = 'O'
			AND ttd.SysStatus IN ('C')
			AND ttd.ActionType = 'FUND_IN_REQUEST'
			AND tt.CustomerRID = @pCustomerRID
		GROUP BY tt.CustomerRID
	)

	SELECT mc.wTelbCustomerID AS TelbCustomerID, 
		   mc.wCustCName AS CustCName, 
		   mc.RowID AS CustomerRID,
		   @sZoneCD AS ZoneCD,
		   mcuplvl.wTelbCustomerID AS UpLvlTelbCustomerID,
		   mcuplvl.wCustCName AS UpLvlCustCName,
		   mcuplvl.RowID AS UpLvlCustomerRID,
		   ma.wAgentCodeIn AS AgentCodeIn,
		   ma.wCName AS AgentCName,
		   ma.RowID AS AgentRID,
		   ISNULL(cp.TotAmount, 0) - ISNULL(ccai.UsedCredit, 0) AS AvailCredit
	FROM RollsMary.dbo.mCustomer mc WITH(NOLOCK)
	LEFT JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = mc.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mCustomer mcuplvl ON mcuplvl.RowID = mc.wUpLvlCustomerRid
	LEFT JOIN ctePoint cp ON mc.wAgentCodeIn = cp.AgentCodeIn AND mc.RowID = cp.CustomerRID
	LEFT JOIN cteCurAdmissionInfo ccai ON ccai.CustomerRID = mc.RowID
	WHERE mc.RowID = @pCustomerRID

END;
GO
