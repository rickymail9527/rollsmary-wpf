SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_GetSMSEasyBetAgentDailyCustLst] (
	/*
		Remark: R#54663,OP#23490,[SP] 好E投戶口日結 SMS (代理戶口) （聯盟E城）
		exec [telb].[SCMv3_GetSMSEasyBetAgentDailyCustLst] '1000010180', '2018-11-09'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pDate DATE
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sPitYear VARCHAR(4),
		    @sPitMonth VARCHAR(2)

	SELECT TOP 1 @sPitYear = ttds.PitYear, @sPitMonth = ttds.PitMonth
	FROM SUNERP.dbo.TelebetTranDailySnapshot ttds WITH(NOLOCK)
	WHERE ttds.PitDate = @pDate

	;WITH cteBetInfo AS(
		SELECT tt.AgentCodeIn AS wAgentCodeIn,
			tt.CustomerRID AS wCustomerRid,
			tt.CurrCode AS wCurrCode,
			SUM(ttds.WinLoss) AS wTotWinLoss_Date,
			SUM(ttds.Rolling) AS wTotRolling_Date,
			SUM(ttds.TableCheckOutAmt) AS wTotTableCheckOutAmt
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds
		INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttds.AdmissionID
		WHERE ttds.PitDate = @pDate AND
			  tt.AgentCodeIn = @pAgentCodeIn AND
			  tt.TelbTranVer = 2
		GROUP BY tt.AgentCodeIn,
			tt.CustomerRID,
			tt.CurrCode
	),cteBetInfo_Mth AS (
		SELECT tt.AgentCodeIn AS wAgentCodeIn,
			tt.CustomerRID AS wCustomerRid,
			tt.CurrCode AS wCurrCode,
			SUM(ttds.WinLoss) AS wTotWinLoss_Mth,
			SUM(ttds.Rolling) AS wTotRolling_Mth
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds
		INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttds.AdmissionID
		WHERE ttds.PitYear = @sPitYear AND
			  ttds.PitMonth = @sPitMonth AND
			  tt.AgentCodeIn = @pAgentCodeIn AND
			  tt.TelbTranVer = 2
		GROUP BY tt.AgentCodeIn,
			tt.CustomerRID,
			tt.CurrCode
	)
	SELECT cbi.wAgentCodeIn ,
           cbi.wCustomerRid ,
		   REPLACE(mc.wTelbCustomerID, ma.wAgentCode_Old, ma.wAgentCode_Display) AS wTelbCustomerID,
		   mc.wCustCName,
		   mc.wCustEName,
           cbi.wCurrCode ,
           cbi.wTotWinLoss_Date ,
           cbi.wTotRolling_Date,
		   cbim.wTotWinLoss_Mth,
		   cbim.wTotRolling_Mth,
		   cbi.wTotTableCheckOutAmt
	FROM cteBetInfo cbi
	LEFT JOIN cteBetInfo_Mth cbim ON cbim.wAgentCodeIn = cbi.wAgentCodeIn AND cbim.wCustomerRid = cbi.wCustomerRid AND cbim.wCurrCode = cbi.wCurrCode
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = cbi.wAgentCodeIn
	INNER JOIN dbo.mCustomer mc ON cbi.wCustomerRid = mc.RowID
END

GO
