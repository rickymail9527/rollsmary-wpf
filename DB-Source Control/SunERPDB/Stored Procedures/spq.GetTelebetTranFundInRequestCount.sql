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

	WITH
	result_table AS
	(
		SELECT COUNT(1) AS RecCount,
			   MAX(ttd.UpdDT) AS UpdDt
		FROM dbo.TelebetTran tt WITH(NOLOCK)
		INNER JOIN dbo.TelebetTranDtl ttd WITH(NOLOCK)
			ON ttd.AdmissionID = tt.AdmissionID
		INNER JOIN RollsMary.dbo.mCustomer mc WITH(NOLOCK)
			ON mc.RowID = tt.CustomerRID
		INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK)
			ON ma.wAgentCodeIn = tt.AgentCodeIn
		WHERE --ttd.CompNo = @pCompNo
			--AND ttd.CageCodeIn = @pCageCodeIn	AND
			 ttd.TelbTranVer IN (1,2)
			AND ttd.ActionType = 'FUND_IN_REQUEST'
			AND ttd.SysStatus = 'O'
		UNION
		SELECT 	COUNT(1) AS RecCount
			, MAX(TABLE_A.UpdDT) AS UpdDt
		FROM sunerp.dbo.TelebetPropsChipTran AS TABLE_A  WITH(NOLOCK)
		WHERE(TABLE_A.SysStatus =  'I')
			AND (TABLE_A.CompNo = @pCompNo)
			AND (TABLE_A.CageCodeIn = @pCageCodeIn)
	)
	SELECT SUM(RecCount) AS RecCount
		  ,MAX(UpdDT) AS UpdDt
	FROM result_table
END
GO
