SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountPokerReserve]
(
    /*
		EXEC [spq].[GetCountUpdatedPokerTranAgentRoll] '2019-07-09'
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
               COUNT(pr.RowID) AS RecCount,
               MAX(pr.UpdDT)   AS UpdDT,
               MAX(mu.wCName)   AS UpdByName
        FROM dbo.PokerReserve AS pr WITH (NOLOCK)
        INNER JOIN dbo.PokerTran     AS pt WITH (NOLOCK)
            ON pt.RowID = pr.PokerTranRID
        LEFT JOIN RollsMary.dbo.mUsr AS mu WITH (NOLOCK)
            ON pr.UpdBy = mu.RowID
        WHERE pr.RecStatus = 'A'  AND
            pr.UpdDT > @pLatestUpdateTime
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
    --UNION
    --SELECT d.CompNo,
    --       d.CageCodeIn,
    --       0  AS TableRID,
    --       SUM(d.RecCount) AS RecCount,
    --       MAX(d.UpdDT) AS UpdDT,
    --       MAX(d.UpdByName) AS UpdByName
    --FROM cteData AS d
    --GROUP BY d.CompNo,
    --         d.CageCodeIn;
END;




GO
