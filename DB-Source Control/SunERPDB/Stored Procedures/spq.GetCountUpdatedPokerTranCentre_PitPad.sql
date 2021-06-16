SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedPokerTranCentre_PitPad]
(
    /*
		EXEC [spq].[GetCountUpdatedPokerTranCentre_PitPad] '2019-07-09'
	*/
    @pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;


    WITH cteData AS
    (
        SELECT ptc.CompNo,
               ptc.CageCodeIn,
               ISNULL(pt.TableRID, 0) AS TableRID,
               COUNT(ptc.RowID)       AS RecCount,
               MAX(ptc.UpdDT)         AS UpdDT,
               MAX(mu.wCName)         AS UpdByName
        FROM dbo.PokerCentre             AS ptc WITH (NOLOCK)
        INNER JOIN dbo.PokerAgentRoll    AS par WITH (NOLOCK)
            ON par.RowID = ptc.PokerAgentRollRID
        LEFT JOIN dbo.PokerTranAgentRoll AS ptar WITH (NOLOCK)
            ON ptar.PokerAgentRollRID = par.RowID
        LEFT JOIN dbo.PokerTran          AS pt WITH (NOLOCK)
            ON pt.RowID = ptar.PokerTranRID
        LEFT JOIN RollsMary.dbo.mUsr     AS mu WITH (NOLOCK)
            ON ptc.UpdBy = mu.RowID
        WHERE /*ptc.RecStatus = 'A'  AND*/
            ptc.UpdDT > @pLatestUpdateTime
        GROUP BY ptc.CompNo,
                 ptc.CageCodeIn,
                 pt.TableRID
    )
    SELECT d.CompNo,
           d.CageCodeIn,
           d.TableRID,
           d.RecCount,
           d.UpdDT,
           d.UpdByName
    FROM cteData AS d
    WHERE d.TableRID <> 0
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
