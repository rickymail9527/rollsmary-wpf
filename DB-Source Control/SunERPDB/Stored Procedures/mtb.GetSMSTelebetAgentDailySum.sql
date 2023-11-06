SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [mtb].[GetSMSTelebetAgentDailySum] (
	/*
		版面：R#52773,OP#23490,[SP] 每日電投總結(代理戶口), 用QUEUE 發 （聯盟E城）

		exec [telb].[SCMv3_GetSMSTelebetAgentDailySum]  '1000010180', '2015-10-02'
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pDate DATE = NULL
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT tt.AgentCodeIn AS AgentCodeIn,
		   ma.wAgentCode AS AgentCode,
		   ma.wCName AS AgentCName,
		   ma.wEName AS AgentEName,
		   mc.wTelbCustomerID AS TelbCustomerID,
		   mc.wCustCName AS CustCName,
		   mc.wCustEName AS CustEName,
		   SUBSTRING(mc.wTelbCustomerID, CHARINDEX('-', mc.wTelbCustomerID) + 1, LEN(mc.wTelbCustomerID)) AS TelebetCustNum,
		   tt.CurrCode AS CurrCode, 
		   tt.Ratio AS Ratio,
		   SUM(ISNULL(ttds.Rolling,0)) AS RollingAmt, 
		   SUM(ISNULL(ttds.WinLoss,0)) AS WinLossAmt
	FROM SUNERP.dbo.TelebetTranDailySnapshot ttds
	INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttds.AdmissionID
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = tt.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mCustomer mc ON tt.CustomerRID = mc.RowID
	WHERE ttds.PitDate = @pDate AND
		  tt.AgentCodeIn = @pAgentCodeIn AND
		  tt.TelbTranVer = 1 
	GROUP BY tt.AgentCodeIn,
		   ma.wAgentCode,
		   ma.wCName,
		   ma.wEName,
		   mc.wTelbCustomerID,
		   mc.wCustCName,
		   mc.wCustEName,
		   SUBSTRING(mc.wTelbCustomerID, CHARINDEX('-', mc.wTelbCustomerID) + 1, LEN(mc.wTelbCustomerID)),
		   tt.CurrCode,
		   tt.Ratio
END
GO
