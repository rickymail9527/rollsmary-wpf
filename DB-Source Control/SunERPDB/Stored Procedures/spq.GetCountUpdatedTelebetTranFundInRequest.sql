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

    SELECT COUNT(*) AS RecCount,
           MAX(ttd.UpdDT) AS UpdDT,
           ttd.CompNo,
           MAX(mu.wCName) AS UpdByName
    FROM dbo.TelebetTranDtl ttd WITH (NOLOCK)
    LEFT JOIN RollsMary.dbo.mUsr mu WITH (NOLOCK) ON ttd.UpdBy = mu.RowID
    WHERE ttd.TelbTranVer IN (1,2) AND
		  ttd.ActionType = 'FUND_IN_REQUEST' AND
		  ttd.UpdDT > @pLatestUpdateTime
    GROUP BY ttd.CompNo
    ORDER BY MAX(ttd.UpdDT) DESC;
END;
GO
