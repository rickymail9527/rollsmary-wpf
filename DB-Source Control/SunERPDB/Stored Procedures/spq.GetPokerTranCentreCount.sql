SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPokerTranCentreCount]
(
    /*
		用於顯示RollsMary MainPage 最下面的Poker提示的數字
		EXEC [spq].[GetPokerTranCentreCount] 10,'1000000001'
	*/
    @pCompNo     INT,
    @pCageCodeIn VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT COUNT(ptc.RowID) AS RecCount,
           MAX(ptc.UpdDT)   AS UpdDT
    FROM dbo.PokerCentre AS ptc WITH (NOLOCK)
    WHERE ptc.RecStatus = 'A'
          AND ptc.RecType IN ( 'FUND_IN' )
          AND ptc.CompNo = @pCompNo
          AND ptc.CageCodeIn = @pCageCodeIn;
END;

GO
