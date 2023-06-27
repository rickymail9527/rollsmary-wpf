SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnSupreme_GetDefaultAgentPermissionForInsert]
(
    @pAgentJson VARCHAR(MAX),
    @pDialCode  VARCHAR(5),
    @pTel       VARCHAR(50)

/*
	--for SunSupreme get the default agents' permission for insert

	DECLARE @pAgentJson NVARCHAR(MAX) = N'[{"AgentCodeIn": "97000000010079"},{"AgentCodeIn": "1000010856"}]',
        @pDialCode   VARCHAR(5)    = '852',
        @pTel        VARCHAR(50)   = '12345678';
	select dbo.fnSupreme_GetDefaultAgentPermissionForInsert(@pAgentJson, @pDialCode, @pTel);
--*/
)
RETURNS NVARCHAR(MAX)
AS
BEGIN

    --declare and checking
    BEGIN
        DECLARE @sResultJson NVARCHAR(MAX);

        IF @pAgentJson IS NULL OR ISJSON( @pAgentJson ) = 0 OR CHARINDEX( 'AgentCodeIn', @pAgentJson ) <= 0
        BEGIN
            RETURN N'';
        END;
    END;

    ;WITH
    -- get agent from @pAgentJson
    agentInfo AS
    (   SELECT DISTINCT
               AgentCodeIn
        FROM
               OPENJSON( @pAgentJson )
                   WITH (AgentCodeIn VARCHAR( 30 ))),
    --get default agent permission not yet exist in SupremeAgentPermission
    cteAP_new AS
    ( -- get the full list of the permission
        SELECT          m.wAgentCodeIn AS AgentCodeIn, p.FunctionCode
        FROM            dbo.SupremePermission p
            CROSS APPLY agentInfo ai
            INNER JOIN  RollsMary.dbo.mAgent m
                        ON ai.AgentCodeIn = m.wAgentCodeIn AND m.wStatus <> 'T' --only non-termed agent 
        WHERE           ((m.wType = 'AGENT' OR (m.wType = 'AUTH' AND m.wAuthIdentity IN ( 'OWNER', 'BOSS' )))
                          AND         p.IsAgentUsed = 'Y'
                          AND         p.IsDefaultPermission = 'Y')
                     OR (m.wType = 'AUTH' AND p.IsAgentUsed = 'Y' AND p.IsDefaultAuthPermission = 'Y')
        -- minus the existing permission
        EXCEPT
        SELECT         ap.AgentCodeIn, ap.FunctionCode
        FROM           dbo.SupremeAgentPermission ap
            INNER JOIN agentInfo ai
                       ON ap.AgentCodeIn = ai.AgentCodeIn
        WHERE          ap.DialCode = @pDialCode AND ap.Tel = @pTel
    -- AND ap.RecStatus = 'A' --skip the term-ed function
    )
    --format as json
    SELECT @sResultJson
        = (   SELECT c.AgentCodeIn,
                     @pDialCode AS DialCode,
                     @pTel AS Tel,
                     c.FunctionCode,
					 'AGENT' AS RecType,
                     'A' AS RecStatus,
                     1000000000 AS UpdBy,
                     'I' AS RecordState
              FROM   cteAP_new c
              FOR JSON PATH);
    RETURN @sResultJson;
END;
GO
