SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetAgentPermissionFullList]
(						  
    --@pBaseJson        nvarchar(max),
	@pAgentCodeIn VARCHAR(14),
    @pDialCode   VARCHAR(5),
    @pTel        VARCHAR(50),
    @pRecType        VARCHAR(20)
 --   @pResultJson NVARCHAR(MAX) OUTPUT,
	--@pErrCode         int = 0 OUT,
	--@pErrMsg          nvarchar(200) OUT
)
AS
BEGIN
    SET NOCOUNT ON

    SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, 0)
	SET @pDialCode = ISNULL(@pDialCode, '')
    SET @pTel = ISNULL(@pTel, '')
    SET @pRecType = ISNULL(@pRecType, '')

    DECLARE
	@sNonceToken     varchar(64),
	@sAuthByLst      nvarchar(max),
	@sAuthByGUID     UNIQUEIDENTIFIER,
	@sSort VARCHAR(30)

    --SELECT *
    --INTO   #BaseJsonDataTable
    --FROM
    --    dbo.fnGetBaseJson(@pBaseJson)

	SELECT 
        sap.FunctionCode,
        sap.RecType,
		sp.FeatureName
	FROM dbo.SupremeAgentPermission AS sap 
	INNER JOIN dbo.SupremePermission AS sp ON sp.FunctionCode = sap.FunctionCode
	WHERE RecStatus = 'A'
		AND AgentCodeIn = @pAgentCodeIn
		AND DialCode = @pDialCode
		AND Tel = @pTel
		AND (RecType = @pRecType OR @pRecType = '')
	ORDER BY Tel, RecType, sp.FeatureName


END
GO
