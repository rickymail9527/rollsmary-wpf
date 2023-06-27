SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [mtb].[GetSMSEasyBetAgentDailyInfo] (
	/*
		Remark: R#54663,OP#23490,[SP] 好E投戶口日結 SMS (代理戶口) （聯盟E城）
		exec [telb].[SCMv3_GetSMSEasyBetAgentDailyInfo] '1000010180', '2018-11-09'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pDate DATE
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sTotFundInAmt VARCHAR(100)
	DECLARE @sTotFundOutAmt VARCHAR(100)
	DECLARE @sEasyBetTotAmt VARCHAR(100)

	;WITH cteEasyBetInfo_Date AS(
		SELECT tt.AgentCodeIn AS wAgentCodeIn,
			tt.CurrCode AS wCurrCode,
			(SUM(ttds.FundIn/10000)) AS wTotFundInAmt,
			SUM((CASE WHEN (ttds.WithdrawalCapital + ttds.WithdrawalWin) > 0 THEN (ttds.WithdrawalCapital + ttds.WithdrawalWin) ELSE ttds.TableCheckOutAmt END)/10000) AS wTotFundOutAmt,
			SUM(ttds.TableCheckOutAmt/10000) AS wTotTableCheckOutAmt
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds
		INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttds.AdmissionID
		WHERE ttds.PitDate = @pDate AND
		      tt.AgentCodeIn = @pAgentCodeIn AND
			  tt.TelbTranVer = 2
		GROUP BY tt.AgentCodeIn,
			tt.CustomerRID,
			tt.CurrCode
	)
	SELECT @sTotFundInAmt = (
				SELECT '|' + cebi.wCurrCode + ':' + dbo.FormatNumber(cebi.wTotFundInAmt, 4, 0)
				FROM cteEasyBetInfo_Date cebi
				FOR XML PATH('')
			),
			@sTotFundOutAmt = (
				SELECT '|' + cebi.wCurrCode + ':' + dbo.FormatNumber(cebi.wTotFundOutAmt, 4, 0)
				FROM cteEasyBetInfo_Date cebi
				FOR XML PATH('')
			),
			@sEasyBetTotAmt = (
				SELECT '|' + cebi.wCurrCode + ':' + dbo.FormatNumber(cebi.wTotTableCheckOutAmt, 4, 0) 
				FROM cteEasyBetInfo_Date cebi
				FOR XML PATH('')
			)

	;WITH cteBetInfo AS (
		SELECT tt.AgentCodeIn AS wAgentCodeIn,
			tt.CustomerRID AS wCustomerRid,
			SUM(CASE WHEN ttds.Bet > 0 THEN 1 ELSE 0 END) AS wBetCnt,
			SUM(CASE WHEN ttds.FundIn > 0  THEN 1 ELSE 0 END) AS wFundInCnt
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds
		INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttds.AdmissionID
		WHERE ttds.PitDate = @pDate AND 
			  tt.AgentCodeIn = @pAgentCodeIn AND
			  tt.TelbTranVer = 2
		GROUP BY tt.AgentCodeIn,
			tt.CustomerRID
	),cteSum AS (
		SELECT cbi.wAgentCodeIn,
			ISNULL(SUM(CASE WHEN wBetCnt > 0 THEN 1 ELSE 0 END), 0) AS wTotCustBetCnt,
			ISNULL(SUM(CASE WHEN cbi.wFundInCnt > 0 THEN 1 ELSE 0 END), 0) AS wTotCustFundInCnt,
			ISNULL(STUFF(@sTotFundInAmt,1,1,''), '') AS wTotFundInAmt,
			ISNULL(STUFF(@sTotFundOutAmt,1,1,''), '') AS wTotFundOutAmt,
			ISNULL(STUFF(@sEasyBetTotAmt,1,1,''), '') AS wEasyBetTotAmt
		FROM cteBetInfo cbi
		GROUP BY cbi.wAgentCodeIn
	)
	Select
		s.wAgentCodeIn AS AgentCodeIn,
		ma.wAgentCode_Display AS AgentCode_Display,
		ma.wNickName AS AgentNickName,
		ma.wCName AS AgentCName,
		mamd.wCName AS MDBossCName,
		mamd.wNickName AS MDBossNickName,
		s.wTotCustBetCnt AS TotCustBetCnt,
		s.wTotCustFundInCnt AS TotCustFundInCnt,
		s.wTotFundInAmt AS TotFundInAmt,
		s.wTotFundOutAmt AS TotFundOutAmt,
		s.wEasyBetTotAmt AS EasyBetTotAmt
	FROM cteSum s
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = s.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn = s.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent mamd ON mamd.wUpLvlAgentCodeIn = s.wAgentCodeIn AND mamd.wType = 'AUTH' AND mamd.wAuthIdentity = 'MDBoss' AND mae.wIsPatron = 'Y'
END
GO
