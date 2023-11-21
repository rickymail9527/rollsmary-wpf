SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedIRAgentApplication]
(
    /*
		EXEC spq.GetCountUpdatedCFAgentApplication '2019-03-19'
	*/
    @pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT mc.wCompNo                                                                        AS CompNo,
           COUNT(IIF(ra.TokenStatus = 'P' AND aa.RecType = 'INSREBATE_APP', aa.RowID, NULL)) AS RecCount,
           ISNULL(MAX(aa.UpdDt), GETDATE())                                                  AS UpdDT,
           ISNULL(MAX(mu.wCName), '')                                                        AS UpdByName
    FROM RollsMary.dbo.mCompany             AS mc WITH (NOLOCK)
    INNER JOIN dbo.InstantRebateApplication AS ra WITH (NOLOCK)
        ON ra.CompNo = mc.wCompNo
    INNER JOIN dbo.AgentApplication         AS aa WITH (NOLOCK)
        ON aa.AppRID = ra.RowID
           AND aa.RecType = 'INSREBATE_APP'
    INNER JOIN RollsMary.dbo.mUsr           AS mu WITH (NOLOCK)
        ON aa.UpdBy = mu.RowID
    WHERE aa.UpdDt > @pLatestUpdateTime
          AND aa.RecStatus IN ( 'A', 'M', 'T' )
    GROUP BY mc.wCompNo
    ORDER BY mc.wCompNo;

END;

GO
