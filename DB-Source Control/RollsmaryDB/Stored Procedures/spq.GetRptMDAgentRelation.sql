SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDAgentRelation]
(
    @pAgentCodeIn AS VARCHAR(14),
    @pOtherAgent AS  CHAR(1)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRtn TABLE
    (
        wAgentCodeIn       VARCHAR(14),
        wAgentCode         NVARCHAR(20),
        wAgentCode_Display NVARCHAR(30),
        wCName             NVARCHAR(50),
        wNickName          NVARCHAR(40),
        wRelation          VARCHAR(30),
        wMDBossCName       NVARCHAR(30),
        wMDBossNickName    NVARCHAR(40)
    );
    --SELECT * FROM @sRtn AS sr;
    --RETURN;

    CREATE TABLE #sAgentRelationLst
    (
        wAgentCodeIn       VARCHAR(14),
        wAgentCode         NVARCHAR(20),
        wAgentCode_Display NVARCHAR(30),
        wRelation          VARCHAR(30)
    );

    INSERT INTO #sAgentRelationLst
    (
        wAgentCodeIn,
        wAgentCode,
        wAgentCode_Display,
        wRelation
    )
    EXEC spq.GetAgentRelation_Display @pAgentCodeIn = @pAgentCodeIn,
                                      @pOtherAgent = @pOtherAgent;

    SELECT ma.wAgentCodeIn,
           ma.wAgentCode,
           ma.wAgentCode_Display,
           ma.wCName,
           ma.wNickName,
           sarl.wRelation,
           ISNULL(md.wCName, '') AS wMDBossCName,
           ISNULL(md.wNickName, '') AS wMDBossNickName
    FROM #sAgentRelationLst AS sarl
    INNER JOIN dbo.mAgent AS ma
        ON ma.wAgentCodeIn = sarl.wAgentCodeIn
    LEFT JOIN dbo.mAgent AS md
        ON sarl.wAgentCodeIn = md.wUpLvlAgentCodeIn
           AND md.wAuthIdentity = 'MDBOSS'
           AND md.wType = 'AUTH'
           AND md.wStatus = 'A';

    IF OBJECT_ID('tempdb..#sAgentRelationLst') IS NOT NULL
        DROP TABLE #sAgentRelationLst;
END;

GO
