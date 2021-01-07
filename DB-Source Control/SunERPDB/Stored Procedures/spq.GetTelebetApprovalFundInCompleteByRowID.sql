SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetApprovalFundInCompleteByRowID](
	/*
		版面：E城出碼 確認後 -->好E投錢包管理Flow完成-->call api 和 sp需要的參數

		EXEC [spq].[GetTelebetApprovalFundInCompleteByRowID] 34000000010000
	*/
	@pTelebetTranDtlRowID BIGINT
) AS 
BEGIN
	SET NOCOUNT ON;

	DECLARE @sCustomerRID BIGINT

	SELECT @sCustomerRID = tt.CustomerRID 
	FROM dbo.TelebetTran tt WITH(NOLOCK)
	INNER JOIN dbo.TelebetTranDtl ttd WITH(NOLOCK) 
		ON ttd.AdmissionID = tt.AdmissionID
	WHERE ttd.RowID = @pTelebetTranDtlRowID
	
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
		FROM RollsMary.dbo.mCustomer mc WITH(NOLOCK)
		LEFT JOIN dbo.TelebetCreditBal etcb WITH(NOLOCK)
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
		FROM dbo.TelebetTran tt WITH(NOLOCK)
		INNER JOIN dbo.TelebetTranDtl ttd WITH(NOLOCK)
			ON ttd.AdmissionID = tt.AdmissionID
		WHERE tt.SysStatus = 'O'
			AND ttd.SysStatus IN ('C')
			AND ttd.ActionType = 'FUND_IN_REQUEST'
		GROUP BY tt.CustomerRID
	), cteTelebetWalletTran AS (
		SELECT TOP 1 ttdfir.TelebetTranDtlRID, twt.Ratio
		FROM dbo.TelebetTranDtlFundInRef ttdfir WITH(NOLOCK)
		INNER JOIN  dbo.TelebetWalletTran twt WITH(NOLOCK) ON twt.UUID = ttdfir.UUID
		WHERE ttdfir.TelebetTranDtlRID = @pTelebetTranDtlRowID AND
			  ttdfir.ActionType = 'WALLET'
		GROUP BY ttdfir.TelebetTranDtlRID, twt.Ratio
	), cteTelebetTranPlayTypeInfo AS (
		SELECT TOP 1 ttpti.RefNo AS BPlayRefNo
		FROM dbo.TelebetTranDtl ttd
		INNER JOIN dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = ttd.AdmissionID AND ttpti.PlayType = 'BPLAY'  
		WHERE ttd.RowID = @pTelebetTranDtlRowID
	)
	SELECT 
		ttd.RowID,
		ttd.AdmissionID,
		ttd.RefRID,
		ttd.Amount,
		tt.CurrCode,
		ISNULL(ctwt.Ratio,tt.Ratio) AS Ratio, --因為好E投確認的時候還沒update到TelebetTran的Ratio，所以用好E投錢包的Ratio
		ma.wAgentCodeIn AS AgentCodeIn,
		mc.RowID AS CustomerRID,
		mc.wTelbCustomerID AS TelbCustomerID,
		ISNULL(cp.TotAmount, 0) - ISNULL(ccai.UsedCredit, 0) AS AvailCredit,
		ISNULL(cttpti.BPlayRefNo,'') AS BPlayRefNo
	FROM dbo.TelebetTran tt WITH(NOLOCK)
	INNER JOIN dbo.TelebetTranDtl ttd WITH(NOLOCK) 
		ON ttd.AdmissionID = tt.AdmissionID
	INNER JOIN RollsMary.dbo.mCustomer mc WITH(NOLOCK) 
		ON mc.RowID = tt.CustomerRID
	INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) 
		ON ma.wAgentCodeIn = tt.AgentCodeIn
	LEFT JOIN ctePoint cp
		ON mc.wAgentCodeIn = cp.AgentCodeIn AND mc.RowID = cp.CustomerRID
	LEFT JOIN cteCurAdmissionInfo ccai
		ON ccai.CustomerRID = mc.RowID
	LEFT JOIN cteTelebetWalletTran ctwt 
		ON ctwt.TelebetTranDtlRID = ttd.RowID
	LEFT JOIN cteTelebetTranPlayTypeInfo cttpti ON 1 = 1
	WHERE ttd.RowID = @pTelebetTranDtlRowID

END
GO
