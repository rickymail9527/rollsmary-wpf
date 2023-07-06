SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptTelebeWalletTran](
	/*
		版面：報表-->[SP] 太陽城錢包出入數 (e城) 報表
		參考的SP： Rollsmary.[telb].[GetRptTelebetAgentWalletTran]
		--2019-04-18 Fix E城錢包出入數(E城)報表---場面日期有一堆系2016-10-01(CompNo 97的PitDate改爲CageDate,只改Report Show,不改Data )

		exec [spq].[GetRptTelebeWalletTran] '1000010180','HKD','2018-05-01 00:00:00.000','2019-05-15 00:00:00.000',N'',0

	*/
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3),
	@pFDate DATETIME2(7),
	@pTDate DATETIME2(7),
	@pLineGrp NVARCHAR(10),
	@pTelbTranVer INT -- 0 所有 1 電投  2 好E投
)
AS
BEGIN
	SET NOCOUNT ON;
	
	;WITH cteTelebetTranCheckOut AS(
		SELECT ttco.AdmissionID, SUM(ttco.WinLoss) AS WinLoss
		FROM dbo.TelebetTranCheckOut ttco  WITH(NOLOCK)
		GROUP BY ttco.AdmissionID
	),cteTelebetWalletTran AS(
		--因為wCapitalType有,CAPITAL和WIN, wActionType為PLAY_EXIT_SETTLE,FUND_OUT_SETTLE,CASH_OUT是分成兩條記錄,報表要顯示為一條, 所以要Group by
		SELECT twt.UUID, MIN(twt.CrtTimestamp) AS CrtTimestamp,MIN(CASE WHEN twt.CompNo = 97 THEN twt.CageDate ELSE twt.PitDate END) AS PitDate, twt.AgentCodeIn, twt.TranType, twt.ActionType, twt.CurrCode, twt.Ratio,
			   SUM(twt.Amount *  IIF(twt.TranType = 'CR',-1,1)) AS Amount, twt.Remark, twt.UpdBy
		FROM dbo.TelebetWalletTran twt WITH(NOLOCK)
		WHERE (ISNULL(@pAgentCodeIn,'') = '' OR twt.AgentCodeIn = @pAgentCodeIn) AND
			  (ISNULL(@pCurrCode,'') = '' OR twt.CurrCode = @pCurrCode) AND
			  (@pFDate IS NULL OR twt.CrtTimestamp >= @pFDate) AND
		      (@pTDate IS NULL OR twt.CrtTimestamp <= @pTDate) AND
			  twt.SysStatus = 'C'
		GROUP BY twt.UUID, --twt.wCurDateTime, --2018-09-20 Fix 本金 & WINC沒有Gruop成一條的Bug, 因為同一個wGuid, wCurDateTime時間不一樣
		 twt.AgentCodeIn, twt.TranType, twt.ActionType, twt.CurrCode, twt.Ratio, twt.Remark, twt.UpdBy
	)
	SELECT twt.CrtTimestamp,twt.PitDate, ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName AS wAgentCName, twt.ActionType, twt.TranType, twt.CurrCode,
		   ISNULL(tt.Ratio,0) Ratio, twt.Amount, tt.AdmissionID,CASE tt.TelbTranVer WHEN 1 THEN N'電投' ELSE N'好E投' END AS TelbTranVerName, mc.wTelbCustomerID, 
		   SUM(IIF(twt.ActionType IN( 'ASSIGN_POINT','TB_ASSIGN_POINT') AND ttd.ActionType IN( 'FUND_IN','FUND_IN_REQUEST'),ttd.Amount,NULL)) AS wCapitalAmt, 
		   SUM(IIF(twt.ActionType = 'FUND_OUT_SETTLE' AND ttd.ActionType = 'FUND_OUT_SUCCESS',(ttd.WithdrawalCapital + ttd.WithdrawalWin) * (-1),NULL)) AS wWithdrawalAmt,
		   SUM(IIF(twt.ActionType = 'PLAY_EXIT_SETTLE' AND ttd.ActionType = 'EXCHANGE',ttco.WinLoss,NULL)) AS wWinLoss, 
		   SUM(IIF(twt.ActionType = 'PLAY_EXIT_SETTLE',twt.Amount * -1,NULL)) AS PlayExitAmt, 
		   twt.Remark, mu.wCName AS wUpdByCName
	FROM cteTelebetWalletTran twt
	LEFT JOIN dbo.TelebetTranDtl ttd WITH(NOLOCK) ON ttd.UUID = twt.UUID AND ttd.ActionType IN ('FUND_IN_REQUEST','FUND_IN','FUND_OUT_SUCCESS','EXCHANGE')
	LEFT JOIN dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = ttd.AdmissionID
	LEFT JOIN cteTelebetTranCheckOut ttco WITH(NOLOCK) ON ttco.AdmissionID = tt.AdmissionID
	LEFT JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = twt.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mCustomer mc WITH(NOLOCK) ON mc.RowID = tt.CustomerRID
	LEFT JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = twt.UpdBy
	WHERE (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp) AND (ISNULL(@pTelbTranVer,0) = 0 OR tt.TelbTranVer = @pTelbTranVer)
	GROUP BY twt.CrtTimestamp,twt.PitDate, ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, twt.ActionType, twt.TranType, twt.CurrCode,
		   tt.Ratio, twt.Amount, tt.AdmissionID,tt.TelbTranVer, mc.wTelbCustomerID, twt.Remark, mu.wCName
	ORDER BY twt.CrtTimestamp

END
GO
