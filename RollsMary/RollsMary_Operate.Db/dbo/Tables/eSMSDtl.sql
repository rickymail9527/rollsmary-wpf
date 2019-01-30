CREATE TABLE [dbo].[eSMSDtl] (
    [RowID]           BIGINT         NOT NULL,
    [wRefRowID]       BIGINT         NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)   NULL,
    [wTel]            VARCHAR (500)  NOT NULL,
    [wSendDateTime]   DATETIME2 (7)  NULL,
    [wStatus]         VARCHAR (2)    NULL,
    [wTranID]         VARCHAR (1000) NULL,
    [wReportDateTime] DATETIME2 (7)  NULL,
    [wDoneDateTime]   DATETIME2 (7)  NULL,
    [wLang]           VARCHAR (5)    NULL,
    [wSeqNo]          VARCHAR (20)   NULL,
    [wAppsID]         VARCHAR (50)   NULL,
    [wAppsStatus]     CHAR (1)       NULL,
    [wAppReadStatus]  CHAR (1)       NULL,
    [wSendSMS]        VARCHAR (1)    NULL,
    [wSMSProvider]    VARCHAR (10)   NULL,
    CONSTRAINT [PK__eSMSDtl__171946B0] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO




CREATE TRIGGER [dbo].[treSMSDtlLog] ON [dbo].[eSMSDtl]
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
	        @pErrMsg			NVARCHAR(2000)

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
        	SELECT RowID, 0, '', wAgentCodeIn FROM inserted
            UNION
            (SELECT RowID, 0, '', wAgentCodeIn FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END