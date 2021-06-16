SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedTelebetTranList] (
	/*
		exec [spq].[GetCountUpdatedTelebetTranList]
		Remark:用於顯示RollsMary MainPage 最下面的e城結算提示燈的數字
	*/
	@pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT COUNT(*) AS RecCount,
           MAX(tt.UpdDT) AS UpdDT,
           tt.CompNo,
           MAX(mu.wCName) AS UpdByName
    FROM dbo.TelebetTran tt WITH (NOLOCK)
    LEFT JOIN RollsMary.dbo.mUsr mu WITH (NOLOCK) ON tt.UpdBy = mu.RowID
    WHERE tt.SysStage IN ('308','309') AND --由308-->309需要觸發發一次
		  tt.UpdDT > @pLatestUpdateTime
    GROUP BY tt.CompNo
    ORDER BY MAX(tt.UpdDT) DESC;
END;
GO
