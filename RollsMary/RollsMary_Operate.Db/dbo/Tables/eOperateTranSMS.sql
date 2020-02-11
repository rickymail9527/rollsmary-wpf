CREATE TABLE [dbo].[eOperateTranSMS] (
    [RowID]              BIGINT          IDENTITY (1, 1) NOT NULL,
    [wDate]              DATE            NULL,
    [wSMSType]           VARCHAR (20)    NULL,
    [wRecType]           VARCHAR (5)     NULL,
    [wAgentCodeIn]       VARCHAR (14)    NULL,
    [wOperateTranRID]    BIGINT          NULL,
    [wOperateTranDtlRID] BIGINT          NULL,
    [wMessage]           NVARCHAR (4000) NOT NULL,
    [wSendDateTime]      DATETIME2 (7)   NULL,
    [wStatus]            CHAR (1)        NULL,
    [wUpdBy]             BIGINT          NOT NULL,
    [wUpdDt]             DATETIME2 (7)   CONSTRAINT [DF__eOperateT__wUpdD__628FA481] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wNeedNotSend]       CHAR (1)        NULL,
    [wSMSRID]            BIGINT          NULL,
    CONSTRAINT [eOperateTranSMS_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO


CREATE TRIGGER [dbo].[treOperateTranSMSLog] ON [dbo].[eOperateTranSMS]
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
        	SELECT RowID, 0, '', '', wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, 0, '', '', wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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