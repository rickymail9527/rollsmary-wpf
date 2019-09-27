SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[GetRptTelebetAgentWalletTran](
	/*
		版面：報表-->錢包出入數（SCM）

		exec telb.GetRptTelebetAgentWalletTran '1000010180','HKD','2018-05-01 00:00:00.000','2018-05-15 00:00:00.000',N''
	*/
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3),
	@pFDate DATETIME2(7),
	@pTDate DATETIME2(7),
	@pLineGrp NVARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteTelebetTranCheckOut AS(
		SELECT ettco.wSessionID, SUM(ettco.wWinLoss) AS wWinLoss
		FROM dbo.eTelebetTranCheckOut ettco
		GROUP BY ettco.wSessionID
	),cteTelebetAgentWalletTran AS(
		--因為wCapitalType有,CAPITAL和WIN, wActionType為PLAY_EXIT_SETTLE,FUND_OUT_SETTLE,CASH_OUT是分成兩條記錄,報表要顯示為一條, 所以要Group by
		SELECT etawt.wGuid, MIN(etawt.wCurDateTime) AS wCurDateTime, etawt.wAgentCodeIn, etawt.wTranType, etawt.wActionType, etawt.wCurrCode, etawt.wRatio,
			   SUM(etawt.wAmount *  IIF(etawt.wTranType = 'CR',-1,1)) AS wAmount, etawt.wRemark, etawt.wUpdBy
		FROM telb.eTelebetAgentWalletTran etawt
		WHERE (ISNULL(@pAgentCodeIn,'') = '' OR etawt.wAgentCodeIn = @pAgentCodeIn) AND
			  (ISNULL(@pCurrCode,'') = '' OR etawt.wCurrCode = @pCurrCode) AND
			  (@pFDate IS NULL OR etawt.wCurDateTime >= @pFDate) AND
		      (@pTDate IS NULL OR etawt.wCurDateTime <= @pTDate) AND
			  etawt.wStatus = 'C'
		GROUP BY etawt.wGuid, --etawt.wCurDateTime, --2018-09-20 Fix 本金 & WINC沒有Gruop成一條的Bug, 因為同一個wGuid, wCurDateTime時間不一樣
		 etawt.wAgentCodeIn, etawt.wTranType, etawt.wActionType, etawt.wCurrCode, etawt.wRatio, etawt.wRemark, etawt.wUpdBy
	)

	SELECT etawt.wCurDateTime, ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName AS wAgentCName, etawt.wActionType, etawt.wTranType, etawt.wCurrCode,
		   etawt.wRatio, etawt.wAmount, ett.wSessionID, mc.wTelbCustomerID, SUM(IIF(etawt.wActionType = 'ASSIGN_POINT' AND ettd.wType = 'FUND_IN',ettd.wAmount,NULL)) AS wCapitalAmt, 
		   SUM(IIF(etawt.wActionType = 'FUND_OUT_SETTLE' AND ettd.wType = 'FUND_OUT',(ettd.wWithdrawal_Capital + ettd.wWithdrawal_Win) * (-1),NULL)) AS wWithdrawalAmt,
		   SUM(IIF(etawt.wActionType = 'PLAY_EXIT_SETTLE' AND ettd.wType = 'EXCHANGE',ttco.wWinLoss,NULL)) AS wWinLoss, 
		   SUM(IIF(etawt.wActionType = 'PLAY_EXIT_SETTLE',etawt.wAmount * -1,NULL)) AS wPlayExitAmt, 
		   etawt.wRemark, mu.wCName AS wUpdByCName
	FROM cteTelebetAgentWalletTran etawt
	LEFT JOIN dbo.eTelebetTranDtl ettd ON etawt.wGuid = ettd.wGuid AND ettd.wType IN ('FUND_IN','FUND_OUT','EXCHANGE')
	LEFT JOIN dbo.eTelebetTran ett ON ett.RowID = ettd.wTelebetTranRid
	LEFT JOIN cteTelebetTranCheckOut ttco ON ttco.wSessionID = ett.wSessionID
	LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = etawt.wAgentCodeIn
	LEFT JOIN dbo.mCustomer mc ON mc.RowID = ett.wCustomerRid
	LEFT JOIN dbo.mUsr mu ON mu.RowID = etawt.wUpdBy
	WHERE (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)
	GROUP BY etawt.wCurDateTime, ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, etawt.wActionType, etawt.wTranType, etawt.wCurrCode,
		   etawt.wRatio, etawt.wAmount, ett.wSessionID, mc.wTelbCustomerID, etawt.wRemark, mu.wCName
	ORDER BY etawt.wCurDateTime
END
GO
