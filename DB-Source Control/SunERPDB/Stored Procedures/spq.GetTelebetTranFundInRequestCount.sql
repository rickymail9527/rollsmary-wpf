SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetTranFundInRequestCount](
	/*
		exec spq.GetCustomerCountTelebetTran 34, '3400000001'
		Remark:用於顯示RollsMary MainPage 最下面的e城出碼提示燈的數字
	*/
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14)
) 
AS 
BEGIN
	SET NOCOUNT ON;
	/*
	 2019-04-02晨麗3登入可以確認晨麗2的E城出碼(同樣COD2可確認COD1)
	*/
	SET @pCageCodeIn = dbo.fnChangeTelebetLoginCageCodeInToActual(@pCageCodeIn);

	SELECT COUNT(1) AS RecCount,
		   MAX(ttd.UpdDT) AS UpdDt
	FROM dbo.TelebetTran tt WITH(NOLOCK)
	INNER JOIN dbo.TelebetTranDtl ttd WITH(NOLOCK)
		ON ttd.AdmissionID = tt.AdmissionID
	INNER JOIN RollsMary.dbo.mCustomer mc WITH(NOLOCK)
		ON mc.RowID = tt.CustomerRID
	INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK)
		ON ma.wAgentCodeIn = tt.AgentCodeIn
	WHERE ttd.CompNo = @pCompNo
		AND ttd.CageCodeIn = @pCageCodeIn
		AND ttd.TelbTranVer IN (1,2)
		AND ttd.ActionType = 'FUND_IN_REQUEST'
		AND ttd.SysStatus = 'O'

END
GO
