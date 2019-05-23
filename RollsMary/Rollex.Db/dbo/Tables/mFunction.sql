CREATE TABLE [dbo].[mFunction] (
    [wFunctionCd]        VARCHAR (40)  NOT NULL,
    [wParentCd]          VARCHAR (40)  NULL,
    [wNamespace]         VARCHAR (100) NULL,
    [wActionType]        VARCHAR (15)  NOT NULL,
    [wStatus]            CHAR (1)      CONSTRAINT [DF_mFunction_wStatus] DEFAULT ('N') NOT NULL,
    [wDllName]           VARCHAR (30)  NULL,
    [wSort]              INT           NULL,
    [wChkStaffCard]      CHAR (1)      DEFAULT ('N') NOT NULL,
    [wChkActionCode]     CHAR (1)      DEFAULT ('N') NOT NULL,
    [wChkAuthStaffCard]  CHAR (1)      DEFAULT ('N') NOT NULL,
    [wChkAuthActionCode] CHAR (1)      DEFAULT ('N') NOT NULL,
    [wChkIVR]            CHAR (1)      DEFAULT ('N') NOT NULL,
    [wIsKeepLog]         CHAR (1)      DEFAULT ('N') NOT NULL,
    [wReqAgentLock]      CHAR (1)      DEFAULT ('N') NOT NULL,
    [wDesc]              NVARCHAR (50) NULL,
    CONSTRAINT [PK_mFunction] PRIMARY KEY CLUSTERED ([wFunctionCd] ASC, [wActionType] ASC)
);
















GO

GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'INSERT/UPDATE/DELETE/PRINT/PREVIEW/UPDATEPRINT', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFunction', @level2type = N'COLUMN', @level2name = N'wActionType';


GO
CREATE TRIGGER [dbo].[treFunctionLog] ON [dbo].[mFunction]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = getdate()
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
	    DECLARE
        	@sTableName			VARCHAR(50) = '',
            @sEventType			VARCHAR(1),
    		@sCompNo			INT,
        	@sCageCodeIn		VARCHAR(14),
	        @sAgentCodeIn		VARCHAR(14),
    	    @sRowId				BIGINT,
	        @sContentOld		NVARCHAR(MAX) = '',
    	    @sContentNew		NVARCHAR(MAX) = '',
	        @sUpdBy				BIGINT,
    	    @sUpdDt				DATETIME2(6),
    		@sRtnCode			INT,
	        @pErrMsg			NVARCHAR(2000),
            
            @sFunctionCd		VARCHAR(40),
            @sActionType		VARCHAR(15)

		SELECT
    		@sTableName = OBJECT_NAME(parent_id)
		FROM
    		sys.triggers
		WHERE
    		object_id = @@PROCID

		IF EXISTS(SELECT * FROM inserted)
			IF EXISTS(SELECT * FROM deleted)
				SELECT @sEventType = 'u'
			ELSE
				SELECT @sEventType = 'i'
		ELSE
			IF EXISTS(SELECT * FROM deleted)
				SELECT @sEventType = 'd'
			ELSE
				SELECT @sEventType = '-'

    	DECLARE curData CURSOR FOR 
        	SELECT wFunctionCd, wActionType, -1, -1, -1, -1, -1, dbo.fnUTC8Now() FROM inserted
            UNION
            (SELECT wFunctionCd, wActionType, -1, -1, -1, -1, -1, dbo.fnUTC8Now() FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sFunctionCd, @sActionType, @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE wFunctionCd = @sFunctionCd AND wActionType = @sActionType FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE wFunctionCd = @sFunctionCd AND wActionType = @sActionType FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sFunctionCd, @sActionType, @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END