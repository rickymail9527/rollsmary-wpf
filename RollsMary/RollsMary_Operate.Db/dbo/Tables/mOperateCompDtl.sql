CREATE TABLE [dbo].[mOperateCompDtl] (
    [RowID]               BIGINT          IDENTITY (1, 1) NOT NULL,
    [wOperateCompRID]     BIGINT          NOT NULL,
    [wCurDateTime]        DATETIME2 (7)   CONSTRAINT [DF__mOperateC__wCurD__75A278F5] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wAgentCodeIn]        VARCHAR (14)    NULL,
    [wCName]              NVARCHAR (50)   CONSTRAINT [DF__tmp_ms_xx__wCNam__375E5B15] DEFAULT ('') NOT NULL,
    [wTelSMS]             VARCHAR (200)   NULL,
    [wRemark]             NVARCHAR (1000) NULL,
    [wShare]              NUMERIC (18, 4) NULL,
    [wStatus]             CHAR (1)        NOT NULL,
    [wTerminatedDatetime] DATETIME2 (7)   NULL,
    [wUpdBy]              BIGINT          NOT NULL,
    [wUpdDt]              DATETIME2 (7)   CONSTRAINT [DF__mOperateC__wUpdD__778AC167] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCreateDateTime]     DATETIME2 (7)   NULL,
    [wIsSMSShowAgent]     CHAR (1)        CONSTRAINT [DF_mOperateCompDtl_wIsSMSShowAgent] DEFAULT ('N') NULL,
    [wIsSMSShowAllRatio]  CHAR (1)        CONSTRAINT [DF_mOperateCompDtl_wIsSMSShowAllRatio] DEFAULT ('N') NULL,
    [wIsManagement]       CHAR (1)        CONSTRAINT [DF_mOperateCompDtl_wIsManagement] DEFAULT ('N') NULL,
    [wUseAppNotify]       CHAR (1)        CONSTRAINT [DF__mOperateC__wUseA__39BBA4D3] DEFAULT ('N') NOT NULL,
    [wSendSMS]            CHAR (1)        CONSTRAINT [DF__tmp_ms_xx__wSend__3C231032] DEFAULT ('Y') NOT NULL,
    CONSTRAINT [mOperateCompDtl_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO



CREATE TRIGGER [dbo].[trmOperateCompDtlLog] ON [dbo].[mOperateCompDtl]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = getdate()
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info IS NULL OR CAST(@sContext_info AS VARCHAR(128)) <> N'skipTableLog' BEGIN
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
        	SELECT RowID, 0, '', wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, 0, '',wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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