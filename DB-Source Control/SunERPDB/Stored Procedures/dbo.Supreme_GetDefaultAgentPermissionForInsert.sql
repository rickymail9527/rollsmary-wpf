SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[Supreme_GetDefaultAgentPermissionForInsert]
(
    @pAgentJson          VARCHAR(MAX),
    @pDialCode           VARCHAR(5),
    @pTel                VARCHAR(50),
    @rAgentPermission    NVARCHAR(MAX) OUTPUT,
    @rAgentPermissionDtl NVARCHAR(MAX) OUTPUT,
    @pErrCode            INT           OUTPUT,
    @pErrMsg             NVARCHAR(MAX) OUTPUT

/*
	--for SunSupreme get the default agents' permission for insert

	DECLARE @pAgentJson NVARCHAR(MAX) = N'[{"AgentCodeIn": "97000000010079"},{"AgentCodeIn": "1000010856"}]',
        @pDialCode   VARCHAR(5)    = '852',
        @pTel        VARCHAR(50)   = '12345678';
    DECLARE @rAgentPermission NVARCHAR(MAX), @rAgentPermissionDtl NVARCHAR(MAX), @pErrCode INT, @pErrMsg NVARCHAR(MAX);
    EXEC dbo.Supreme_GetDefaultAgentPermissionForInsert @pAgentJson = @pAgentJson,                      -- varchar(max)
                                                        @pDialCode = @pDialCode,                            -- varchar(5)
                                                        @pTel = @pTel,                                      -- varchar(50)
                                                        @rAgentPermission = @rAgentPermission OUTPUT,       -- nvarchar(max)
                                                        @rAgentPermissionDtl = @rAgentPermissionDtl OUTPUT, -- nvarchar(max)
                                                        @pErrCode = @pErrCode OUTPUT,                       -- int
                                                        @pErrMsg = @pErrMsg OUTPUT;
	select @rAgentPermission '@rAgentPermission', @rAgentPermissionDtl '@rAgentPermissionDtl', @pErrCode, @pErrMsg
--*/
)
AS
BEGIN

    --declare and checking
    BEGIN
        IF @pAgentJson IS NULL OR ISJSON( @pAgentJson ) = 0 OR CHARINDEX( 'AgentCodeIn', @pAgentJson ) <= 0
        BEGIN
            SELECT @pErrCode = 1900, @pErrMsg = N'Not enout agent info, @pAgentJson =' + @pAgentJson;
            GOTO ending;
        END;

        CREATE TABLE #AgentInfos
        (
            AgentCodeIn VARCHAR(14)
        );
        INSERT INTO #AgentInfos
        SELECT DISTINCT
               AgentCodeIn
        FROM
               OPENJSON( @pAgentJson )
                   WITH (AgentCodeIn VARCHAR( 14 ));

        CREATE TABLE #AgentPermissionDtl
        (
            AgentCodeIn       VARCHAR(14),
            DialCode          VARCHAR(5),
            Tel               VARCHAR(50),
            RecType           VARCHAR(20),
            RelateAgentCodeIn VARCHAR(14),
            RecStatus         CHAR(1),
            UpdBy             BIGINT,
            RecordState       VARCHAR(1)
        );
    END;

    ;WITH
    agentDetail AS
    (   SELECT         CASE WHEN m.wType = 'AGENT' THEN m.wAgentCodeIn ELSE m.wUpLvlAgentCodeIn END AS AgentCodeIn,
                       @pDialCode AS DialCode,
                       @pTel AS Tel,
                       ai.AgentCodeIn AS RelateAgentCodeIn
        FROM           RollsMary.dbo.mAgent m
            INNER JOIN #AgentInfos ai
                       ON ai.AgentCodeIn = m.wAgentCodeIn AND m.wStatus <> 'T' --only non-termed agent 
        WHERE          (m.wType = 'AGENT' OR (m.wType = 'AUTH' AND m.wAuthIdentity IN ( 'OWNER', 'BOSS' ))))
    --check AgentPermissionDtl exist
    INSERT INTO #AgentPermissionDtl (AgentCodeIn, DialCode, Tel, RecType, RelateAgentCodeIn, RecStatus, UpdBy,
                                     RecordState)
    SELECT        ad.AgentCodeIn,
                  ad.DialCode,
                  ad.Tel,
                  'AGENT' AS RecType,
                  ad.RelateAgentCodeIn,
                  'A' AS RecStatus,
                  1000000000 AS UpdBy,
                  CASE WHEN d.AgentCodeIn IS NOT NULL THEN 'U' ELSE 'I' END AS RecordState
    FROM          agentDetail ad
        LEFT JOIN dbo.SupremeAgentPermissionDtl d
                  ON ad.AgentCodeIn = d.AgentCodeIn
                 AND ad.RelateAgentCodeIn = d.RelateAgentCodeIn
                 AND d.DialCode = ad.DialCode
                 AND d.Tel = ad.Tel
                 AND d.RecType = 'AGENT';
    SELECT @rAgentPermissionDtl = (SELECT * FROM #AgentPermissionDtl FOR JSON PATH);

    IF ISNULL( @rAgentPermissionDtl, '' ) = ''
    BEGIN
        SELECT @pErrCode = 1902, @pErrMsg = N'No non-termed agent info find, @pAgentJson =' + @pAgentJson;
        GOTO ending;
    END

    --get default agent permission not yet exist in SupremeAgentPermission
    ;
    WITH
    cteAP_new AS
       ( -- get the full list of the permission
           SELECT          pd.AgentCodeIn AS AgentCodeIn, p.FunctionCode
           FROM            dbo.SupremePermission p
               CROSS APPLY #AgentPermissionDtl pd
               INNER JOIN  RollsMary.dbo.mAgent m
                           ON pd.RelateAgentCodeIn = m.wAgentCodeIn AND m.wStatus <> 'T' --only non-termed agent 
                          AND (m.wType = 'AGENT' OR m.wUpLvlAgentCodeIn = pd.AgentCodeIn)
           WHERE           ((m.wType = 'AGENT' OR (m.wType = 'AUTH' AND m.wAuthIdentity IN ( 'OWNER', 'BOSS' )))
                             AND         p.IsAgentUsed = 'Y'
                             AND         p.IsDefaultPermission = 'Y')
           -- minus the existing permission
           EXCEPT
           SELECT         ap.AgentCodeIn, ap.FunctionCode
           FROM           dbo.SupremeAgentPermission ap
               INNER JOIN #AgentPermissionDtl pd
                          ON ap.AgentCodeIn = pd.AgentCodeIn
                         AND pd.DialCode = ap.DialCode
                         AND pd.Tel = ap.Tel
                         AND pd.RecType = ap.RecType
    -- AND ap.RecStatus = 'A' --skip the term-ed function
    )
    SELECT @rAgentPermission
        =  (   SELECT c.AgentCodeIn,
                      @pDialCode AS DialCode,
                      @pTel AS Tel,
                      c.FunctionCode,
                      'AGENT' AS RecType,
                      'A' AS RecStatus,
                      1000000000 AS UpdBy,
                      'I' AS RecordState
               FROM   cteAP_new c
               FOR JSON PATH);

    ending:
    DROP TABLE IF EXISTS #AgentInfos;
    DROP TABLE IF EXISTS #AgentPermissionDtl;
END;
GO
