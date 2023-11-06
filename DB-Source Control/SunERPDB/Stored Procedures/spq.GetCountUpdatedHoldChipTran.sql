SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedHoldChipTran] (
	/*
		版面:用於SignalR,顯示RollsMary MainPage 最下面的凍結存款提示的數字
		EXEC [spq].[GetCountUpdatedHoldChipTran] '2019-03-19'
	*/
	@pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 10 AS CompNo,   --公司參數沒確認
		   COUNT(IIF(aph.RecStatus = 'A', aph.RowID, NULL)) AS RecCount,        
		   MAX(aph.UpdDT) AS UpdDT,
           N'' AS UpdByName
    FROM dbo.AgentProfileHoldChipTran aph WITH (NOLOCK)
   -- LEFT JOIN RollsMary.dbo.mUsr mu WITH (NOLOCK) ON aph.UpdBy = mu.RowID
    WHERE aph.UpdDT > @pLatestUpdateTime
   -- GROUP BY aph.CompNo
    HAVING MAX(aph.UpdDT) IS NOT NULL
    ORDER BY MAX(aph.UpdDT) DESC;
END;
GO
