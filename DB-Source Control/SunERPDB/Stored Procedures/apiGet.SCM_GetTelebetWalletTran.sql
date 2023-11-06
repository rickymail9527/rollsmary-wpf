SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_GetTelebetWalletTran](
	/*
		API:錢包出入數（SCMv3）  RollsMary.WebAPI.SCM/V3/telebetWalletTran

		exec [apiGet].[SCM_GetTelebetWalletTran] '','HKD','2018-03-01 00:00:00.000','2018-05-15 00:00:00.000',N'',1,20
		exec [apiGet].[SCM_GetTelebetWalletTran] 'AA1','HKD','2018-03-01 00:00:00.000','2018-05-15 00:00:00.000',N'',1,20
		exec [apiGet].[SCM_GetTelebetWalletTran] 'AA9006','HKD','2018-03-01 00:00:00.000','2018-05-15 00:00:00.000',N'',1,20
		
	*/
	@pAgentCode NVARCHAR(20),
	@pCurrCode VARCHAR(3),
	@pFDate DATETIME2(7),
	@pTDate DATETIME2(7),
	@pLineGrp NVARCHAR(10),
	@pPageNumber INT = 1,
	@pPageSize INT = 20
)
AS
BEGIN
	SET NOCOUNT ON;

    IF(ISNULL(@pPageNumber,0) = 0)
		SET @pPageNumber = 1;

	IF (ISNULL(@pPageSize,0) = 0)
		SET @pPageSize = 20;

	;WITH cteTelebetTranCheckOut AS(
		SELECT ttco.AdmissionID, SUM(ttco.WinLoss) AS wWinLoss
		FROM dbo.TelebetTranCheckOut ttco
		GROUP BY ttco.AdmissionID
	),cteTelebetWalletTran AS(
		--因為wCapitalType有,CAPITAL和WIN, wActionType為PLAY_EXIT_SETTLE,FUND_OUT_SETTLE,CASH_OUT是分成兩條記錄,報表要顯示為一條, 所以要Group by
		SELECT twt.UUID, twt.CrtTimestamp,twt.AgentCodeIn,twt.TranType, twt.ActionType, twt.CurrCode, twt.Ratio,   
			   SUM(twt.Amount *  IIF(twt.TranType = 'CR',-1,1)) AS Amount, twt.Remark, twt.UpdBy
		FROM dbo.TelebetWalletTran twt
		WHERE(ISNULL(@pCurrCode,'') = '' OR twt.CurrCode = @pCurrCode) AND
			  (@pFDate IS NULL OR twt.CrtTimestamp >= @pFDate) AND
		      (@pTDate IS NULL OR twt.CrtTimestamp <= @pTDate) AND
			  twt.SysStatus = 'C'
		GROUP BY twt.UUID, twt.CrtTimestamp, twt.AgentCodeIn, twt.TranType, twt.ActionType, twt.CurrCode, twt.Ratio, twt.Remark, twt.UpdBy
	),
	cteResult AS(
		SELECT twt.CrtTimestamp, ma.wAgentCodeIn AS AgentCodeIn, ma.wAgentCode_Display AS AgentCode_Display, ma.wCName AS AgentCName, twt.ActionType, twt.TranType, twt.CurrCode,
			   twt.Ratio, twt.Amount, tt.AdmissionID, mc.wTelbCustomerID AS TelbCustomerID, 
			   SUM(IIF(twt.ActionType IN( 'ASSIGN_POINT','TB_ASSIGN_POINT') AND ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST'),ttd.Amount,NULL)) AS CapitalAmt, 
			   SUM(IIF(twt.ActionType = 'FUND_OUT_SETTLE' AND ttd.ActionType = 'FUND_OUT_SUCCESS',(ttd.WithdrawalCapital + ttd.WithdrawalWin) * (-1),NULL)) AS WithdrawalAmt,
			   SUM(IIF(twt.ActionType = 'PLAY_EXIT_SETTLE' AND ttd.ActionType = 'EXCHANGE',ttco.wWinLoss,NULL)) AS WinLoss, 
			   SUM(IIF(twt.ActionType = 'PLAY_EXIT_SETTLE',twt.Amount * -1,NULL)) AS PlayExitAmt, 
			   twt.Remark, mu.wCName AS UpdByCName
		FROM cteTelebetWalletTran twt
		LEFT JOIN dbo.TelebetTranDtl ttd ON twt.UUID = ttd.UUID AND ttd.ActionType IN ('FUND_IN', 'FUND_IN_REQUEST','FUND_OUT_SUCCESS','EXCHANGE')
		LEFT JOIN dbo.TelebetTran tt ON tt.AdmissionID = ttd.AdmissionID
		LEFT JOIN cteTelebetTranCheckOut ttco ON ttco.AdmissionID = tt.AdmissionID
		LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = twt.AgentCodeIn
		LEFT JOIN RollsMary.dbo.mCustomer mc ON mc.RowID = tt.CustomerRID
		LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = twt.UpdBy
		WHERE (ISNULL(@pAgentCode,'') = '' OR ma.wAgentCode_Old = @pAgentCode) AND	(@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)
		GROUP BY twt.CrtTimestamp, ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, twt.ActionType, twt.TranType, twt.CurrCode,
			   twt.Ratio, twt.Amount, tt.AdmissionID, mc.wTelbCustomerID, twt.Remark, mu.wCName
	),
	cteCnt
		AS (
			SELECT count(1) AS RecordCount
			FROM cteResult cd
			)
	SELECT mc.CrtTimestamp,
           mc.AgentCodeIn,
           ISNULL(mc.AgentCode_Display,'') AS AgentCode_Display,
           ISNULL(mc.AgentCName,'') AS AgentCName,
           mc.ActionType,
           mc.TranType,
           mc.CurrCode,
           mc.Ratio,
           ISNULL(mc.Amount,0) AS Amount,
           ISNULL(mc.AdmissionID,0) AS AdmissionID,
           ISNULL(mc.TelbCustomerID,'') AS TelbCustomerID,
           ISNULL(mc.CapitalAmt,0) AS CapitalAmt,
           ISNULL(mc.WithdrawalAmt,0) AS WithdrawalAmt,
           ISNULL(mc.WinLoss,0) AS WinLoss,
           ISNULL(mc.PlayExitAmt,0) AS PlayExitAmt,
           mc.Remark,
           ISNULL(mc.UpdByCName,'') AS UpdByCName,
           cnt.RecordCount 
		FROM cteResult AS mc,
		cteCnt AS cnt
	ORDER BY mc.CrtTimestamp DESC OFFSET(@pPageNumber - 1) * @pPageSize ROWS

	FETCH NEXT @pPageSize ROWS ONLY

END
GO
