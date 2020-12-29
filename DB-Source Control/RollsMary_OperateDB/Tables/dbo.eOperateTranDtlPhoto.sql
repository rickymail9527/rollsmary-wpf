CREATE TABLE [dbo].[eOperateTranDtlPhoto]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranDtlRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL,
[wPhoto] [varbinary] (max) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_ms_xx__wStat__790C22E1] DEFAULT ('O'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__eOperateT__wUpdB__52593CB8] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eOperateT__wUpdD__5EBF139D] DEFAULT ([dbo].[fnUTC8Now]()),
[wImportRID] [bigint] NULL,
[wGameSet] [int] NULL CONSTRAINT [DF__eOperateT__wGame__534D60F1] DEFAULT ((1)),
[wTableName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eOperateT__wTabl__5441852A] DEFAULT ('')
) ON [OLTP_DFG] TEXTIMAGE_ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE TRIGGER [dbo].[treOperateTranDtlPhotoLog] ON [dbo].[eOperateTranDtlPhoto]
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
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO,BINARY BASE64)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO,BINARY BASE64)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END



GO
ALTER TABLE [dbo].[eOperateTranDtlPhoto] ADD CONSTRAINT [eOperateTranDtlPhoto_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
