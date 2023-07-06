SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Supreme_CheckAgentPermission]
    /*
	Description:
	************
	OP# 45148 Account Permission 設定修改

	SUNERP New SP
	mary.AgentPermission_Check -> apiGet.Supreme_CheckAgentPermission


	Remarks: 
	********
	phone no + agent code 為一組獨立設定 後
	param 應該  + DialCode + Tel

	
	Example Execution:
	******************

	DECLARE @pErrCode INT,
	    @pErrMsg NVARCHAR(200);
	EXEC apiGet.Supreme_CheckAgentPermission @pAgentCodeInJson = '["1000010856"]',       -- varchar(max)
	                                         @pDialCode = '852',              -- varchar(5)
	                                         @pTel = '24681357',                   -- varchar(50)
	                                         @pFunctionCode = 'SMS',          -- varchar(100)
	                                         @pErrCode = @pErrCode OUTPUT, -- int
	                                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	


	*/
    @pAgentCodeInJson VARCHAR(MAX), -- search string (can search multiple)
    @pDialCode        VARCHAR(5),
    @pTel             VARCHAR(50),
    @pFunctionCode    VARCHAR(100),
    @pErrCode         INT           = 0 OUTPUT,
    @pErrMsg          NVARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;


    DECLARE @sAgentCodeInJson VARCHAR(MAX) = ISNULL( @pAgentCodeInJson, '' ),
            @sDialCode        VARCHAR(5)   = ISNULL( @pDialCode, '' ),
            @sTel             VARCHAR(50)  = ISNULL( @pTel, '' ),
            @sFunctionCode    VARCHAR(100) = ISNULL( @pFunctionCode, '' );


    SELECT @pErrCode = 0, @pErrMsg = '';



    IF (@sAgentCodeInJson = '' OR @sDialCode = '' OR @sTel = '')
    BEGIN
        SET @pErrCode = 1023;
        SET @pErrMsg = N'Invalid value of input';
        RAISERROR( @pErrMsg, 16, 1 );

    END;
    WITH
    cteAgentCodeIns AS
       (SELECT Value AS AgentCodeIn FROM OPENJSON( @pAgentCodeInJson ))
    SELECT         ap.AgentCodeIn --, ap.RecType
    FROM           dbo.SupremeAgentPermission AS ap
        INNER JOIN dbo.SupremeAgentPermissionDtl apd
                   ON apd.AgentCodeIn = ap.AgentCodeIn
                  AND apd.DialCode = ap.DialCode
                  AND apd.Tel = ap.Tel
                  AND apd.RecType = ap.RecType
        INNER JOIN cteAgentCodeIns ca
                   ON (apd.RecType = 'AGENT' AND ca.AgentCodeIn = apd.RelateAgentCodeIn)
                   OR (apd.RecType = 'APPAUTH' AND ca.AgentCodeIn = apd.RelateAgentCodeIn)
    WHERE          ap.DialCode = @sDialCode AND ap.Tel = @sTel AND ap.FunctionCode = @sFunctionCode AND ap.RecStatus = 'A';

END;
GO
