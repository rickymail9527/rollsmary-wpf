CREATE TABLE [dbo].[eSMS] (
    [RowID]               BIGINT          NOT NULL,
    [wCompNo]             INT             NOT NULL,
    [wCageCodeIn]         VARCHAR (14)    NULL,
    [wDate]               DATE            NOT NULL,
    [wCurDateTime]        DATETIME2 (7)   NOT NULL,
    [wShift]              CHAR (10)       NOT NULL,
    [wSendGrp]            VARCHAR (1000)  NOT NULL,
    [wMessage]            NVARCHAR (4000) NOT NULL,
    [wSendDateTime]       DATETIME2 (7)   NULL,
    [wType]               VARCHAR (50)    NULL,
    [wLineGrp]            NVARCHAR (10)   NULL,
    [wStatus]             VARCHAR (2)     NULL,
    [wUpdBy]              BIGINT          NULL,
    [wUpdDt]              DATETIME2 (7)   NULL,
    [wRelatedAgentCodeIn] VARCHAR (1000)  NULL,
    [wRoomId]             SMALLINT        NULL,
    [wIsSentUpLvl]        CHAR (1)        NULL,
    [wBatchNo]            VARCHAR (20)    NULL,
    [wAgentLevel]         INT             NULL,
    [wReferRid]           BIGINT          NULL,
    [wActionDt]           DATETIME2 (7)   NULL,
    [wSendType]           VARCHAR (10)    NULL,
    CONSTRAINT [PK__eSMS__FFEE74511AC9B2C3] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Q: Queue, H: Hold', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSMS', @level2type = N'COLUMN', @level2name = N'wStatus';


GO



CREATE TRIGGER [dbo].[treSMSLog] ON [dbo].[eSMS]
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
        	SELECT RowID, wCompNo, wCageCodeIn, '', wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID,wCompNo, wCageCodeIn, '', wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END