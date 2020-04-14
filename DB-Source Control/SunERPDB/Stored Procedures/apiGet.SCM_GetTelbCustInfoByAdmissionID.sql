SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_GetTelbCustInfoByAdmissionID](
	@pAdmissionID BIGINT

	/*
	EXEC [apiGet].[SCM_GetTelbCustInfoByAdmissionID] @pCustomerRID = 1000010180
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sCustomerRID BIGINT

	SELECT @sCustomerRID = tt.CustomerRID 
	FROM dbo.TelebetTran tt
	WHERE tt.AdmissionID = @pAdmissionID
	
	;WITH ctePoint AS (
		SELECT etcb.AgentCodeIn,
			etcb.CustomerRID,
			SUM(CASE WHEN etcb.CreditType = 'POINT' THEN etcb.Amount * cl.wFxRate ELSE 0 END) AS AmountPoint,
			SUM(CASE WHEN etcb.CreditType = 'WIN_LOSS' THEN etcb.Amount * cl.wFxRate ELSE 0 END) AS AmountWinLoss,
			SUM(CASE WHEN etcb.CreditType = 'LIVE_WIN_LOSS' THEN etcb.Amount * cl.wFxRate ELSE 0 END) AS AmountLiveWinLoss,
			SUM(CASE WHEN etcb.CreditType = 'GAME_OPERATOR' THEN etcb.Amount * cl.wFxRate ELSE 0 END) AS AmountGameOp,
			CASE WHEN (SUM(CASE WHEN etcb.CreditType IN ('WIN_LOSS', 'LIVE_WIN_LOSS') THEN etcb.Amount * cl.wFxRate ELSE 0 END) < 0) 
				 THEN 0 
				 ELSE SUM(CASE WHEN etcb.CreditType IN ('WIN_LOSS', 'LIVE_WIN_LOSS') THEN etcb.Amount * cl.wFxRate ELSE 0 END) 
			END AS CustWallet,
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
		WHERE mc.RowID = @sCustomerRID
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
		GROUP BY tt.CustomerRID
	)
	SELECT mc.RowID,
		ma.wAgentCodeIn AS AgentCodeIn,
		IIF(ma.wAgentCode_Old = N'', ma.wAgentCode, ma.wAgentCode_Old) AS AgentCode_Old,
		ma.wCName AS AgentCName,
		mc.wTelbCustomerID AS TelbCustomerID,
		mc.wTelbCustomerNumID AS TelbCustomerNumID,
		mc.wTelbCurrCode AS TelbCurrCode,
		mc.wCustCName AS CustName,
		mc.wTelbCredit AS TelbCredit,
		mc.wIsSysTelbPw AS IsFirstLogin,
		isnull(mc.wStatus, 'T') AS SysStatus,
		isnull(cp.AmountPoint, 0) AS AmountPoint,
		isnull(cp.AmountWinLoss, 0) AS AmountWinLoss,
		isnull(cp.AmountLiveWinLoss, 0) AS AmountLiveWinLoss,
		isnull(cp.AmountGameOp, 0) AS AmountGameOp,
		isnull(cp.TotAmount, 0) - ISNULL(ccai.UsedCredit, 0) AS AvailCredit, 
		isnull(cp.CustWallet, 0) AS TelbCustWallet,
		ISNULL(mc.wCreateDateTime, ma.wCreateDate) AS CreateDateTime,
		mc.wTelbWrittenLang AS TelbWrittenLang,
		mc.wTelbNotifyAgent AS TelbNotifyAgent,
		CASE WHEN (mc.wTelbNotifyAgent = 'EVERY_TIME') THEN '' ELSE mc.wTelbCreditType END AS TelbCreditType,
		ISNULL(mc.wGameOpUserId, '') AS GameOpUserId,
		ISNULL(mc.wRemark, '') AS Remark,
		mc.wIsTelbPremiumAcc AS IsTelbPremiumAcc,
		ISNULL(mc.wUpLvlCustomerRid, 0) AS UpLvlCustomerRid,
		ISNULL(mc2.wTelbCustomerID, '') AS UpLvlCustomerID,
		ISNULL(mc2.wCustCName, '') AS UpLvlCustName
	FROM RollsMary.dbo.mCustomer mc
	LEFT JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = mc.wAgentCodeIn
	LEFT JOIN ctePoint cp
		ON mc.wAgentCodeIn = cp.AgentCodeIn
			AND mc.RowID = cp.CustomerRID
	LEFT JOIN RollsMary.dbo.mCustomer mc2
		ON mc.wUpLvlCustomerRid = mc2.RowID
	LEFT JOIN cteCurAdmissionInfo ccai
		ON ccai.CustomerRID = mc.RowID
	WHERE mc.RowID = @sCustomerRID
END
GO
