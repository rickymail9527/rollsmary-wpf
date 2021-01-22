CREATE TABLE [dbo].[mFunctionFilter] (
    [RowID]        BIGINT          NOT NULL,
    [wFunctionCd]  VARCHAR (30)    NOT NULL,
    [wCurDateTime] DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wLineGrp]     NVARCHAR (10)   DEFAULT ('') NOT NULL,
    [wDept]        VARCHAR (15)    DEFAULT ('') NOT NULL,
    [wFilterGrp]   NVARCHAR (50)   DEFAULT ('') NOT NULL,
    [wSeq]         INT             DEFAULT ((0)) NOT NULL,
    [wName]        NVARCHAR (50)   NOT NULL,
    [wFilter]      NVARCHAR (2000) NULL,
    [wStatus]      CHAR (1)        DEFAULT ('A') NOT NULL,
    [wUpdBy]       BIGINT          NOT NULL,
    [wUpdDt]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);




















GO

GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A/T', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFunctionFilter', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
CREATE TRIGGER [dbo].[treFunctionFilterLog] ON [dbo].[mFunctionFilter]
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
            
            @sFunctionCd		VARCHAR(40)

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
        	SELECT RowID, wUpdBy, dbo.fnUTC8Now() FROM inserted
            UNION
            (SELECT RowID, wUpdBy, dbo.fnUTC8Now() FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END