SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedPokerTranCentre] (
	/*
		用於顯示RollsMary MainPage 最下面的Poker提示的數字
		EXEC [spq].[GetCountUpdatedPokerTranCentre] '2019-03-19'
	*/
	@pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ptc.CompNo,   
		   COUNT(IIF(ptc.RecStatus = 'A', ptc.RowID, NULL)) AS RecCount,        
		   MAX(ptc.UpdDT) AS UpdDT,
           MAX(mu.wCName) AS UpdByName
    FROM dbo.PokerCentre ptc WITH (NOLOCK)
    LEFT JOIN RollsMary.dbo.mUsr mu WITH (NOLOCK) ON ptc.UpdBy = mu.RowID
    WHERE /*ptc.RecStatus = 'A'  AND*/
		  ptc.UpdDT > @pLatestUpdateTime
    GROUP BY ptc.CompNo
    ORDER BY MAX(ptc.UpdDT) DESC;
END;

GO
