SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedPokerAgentRollCapital]
(
    /*

		EXEC [spq].[GetCountUpdatedPokerAgentRollCapital] '2019-03-19'
	*/
    @pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;


    WITH cteData AS
    (
        SELECT pt.CompNo,
               pt.CageCodeIn,
               pt.TableRID,
               COUNT(DISTINCT ptc.RowID) AS RecCount,
               MAX(ptc.UpdDT)            AS UpdDT,
               MAX(mu.wCName)            AS UpdByName
        FROM dbo.PokerAgentRollCapital    AS ptc WITH (NOLOCK)
        INNER JOIN dbo.PokerTranAgentRoll AS ptar WITH (NOLOCK)
            ON ptar.RowID = ptc.PokerTranAgentRollRID
        INNER JOIN dbo.PokerTran          AS pt WITH (NOLOCK)
            ON pt.RowID = ptar.PokerTranRID
        LEFT JOIN RollsMary.dbo.mUsr      AS mu WITH (NOLOCK)
            ON ptc.UpdBy = mu.RowID
        WHERE /*ptc.RecStatus = 'A'  AND*/
            ptc.UpdDT > @pLatestUpdateTime
        GROUP BY pt.CompNo,
                 pt.CageCodeIn,
                 pt.TableRID
    )
    SELECT d.CompNo,
           d.CageCodeIn,
           d.TableRID,
           d.RecCount,
           d.UpdDT,
           d.UpdByName
    FROM cteData AS d
    UNION
    SELECT d.CompNo,
           d.CageCodeIn,
           0  AS TableRID,
           SUM(d.RecCount),
           MAX(d.UpdDT),
           MAX(d.UpdByName)
    FROM cteData AS d
    GROUP BY d.CompNo,
             d.CageCodeIn;
END;


GO
