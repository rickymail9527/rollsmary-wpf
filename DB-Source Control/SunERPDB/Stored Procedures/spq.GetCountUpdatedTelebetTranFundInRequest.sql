SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedTelebetTranFundInRequest] (
	/*
		Remark:用於顯示RollsMary MainPage 最下面的e城出碼提示燈的數字
	*/
	@pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;

	WITH
	result_table AS
	(
		SELECT 
		COUNT(*) AS RecCount
		, MAX(TABLE_A.UpdDT) AS UpdDt
		,TABLE_A.CompNo
		,MAX(mu.wCName) AS UpdByName
		FROM sunerp.dbo.TelebetPropsChipTran AS TABLE_A  WITH(NOLOCK)
			LEFT JOIN RollsMary.dbo.mUsr mu WITH (NOLOCK) ON TABLE_A.UpdBy = mu.RowID
		WHERE (TABLE_A.SysStatus =  'I')
		 AND  TABLE_A.UpdDT > @pLatestUpdateTime
		GROUP BY TABLE_A.CompNo
		union
		SELECT COUNT(*) AS RecCount,
				   MAX(ttd.UpdDT) AS UpdDT,
				   ttd.CompNo,
				   MAX(mu.wCName) AS UpdByName
		FROM dbo.TelebetTranDtl ttd WITH (NOLOCK)
			LEFT JOIN RollsMary.dbo.mUsr mu WITH (NOLOCK) ON ttd.UpdBy = mu.RowID
		WHERE ttd.TelbTranVer IN (1,2) AND
				  ttd.ActionType = 'FUND_IN_REQUEST'
				 AND ttd.UpdDT > @pLatestUpdateTime
		GROUP BY ttd.CompNo
	)
	SELECT 
	SUM(m.RecCount) AS RecCount
	,MAX(m.UpdDt) AS UpdDt
	,m.CompNo
	,MAX(m.UpdByName ) AS UpdByName
	FROM result_table m
	GROUP BY m.CompNo
	ORDER BY MAX(m.UpdDt) DESC;
END;
GO
