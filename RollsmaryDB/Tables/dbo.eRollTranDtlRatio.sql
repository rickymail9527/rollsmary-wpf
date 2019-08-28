CREATE TABLE [dbo].[eRollTranDtlRatio]
(
[RowID] [bigint] NOT NULL,
[wReferRID] [bigint] NOT NULL,
[wRollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollInput] [numeric] (18, 4) NULL,
[wRollRatio] [numeric] (18, 4) NULL,
[wRatio] [numeric] (18, 4) NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eRollTran__wUpdD__7240C06F] DEFAULT ([dbo].[fnUTC8Now]()),
[wArchive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRollTran__wArch__3ED88D07] DEFAULT ('N')
) ON [PRIMARY]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treRollTranDtlRatioLog] ON [dbo].[eRollTranDtlRatio]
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
        	@sTableName			NVARCHAR(50) = '',
            @sEventType			VARCHAR(1),
    		@sCompNo			INT,
        	@sCageCodeIn		VARCHAR(20),
	        @sAgentCodeIn		VARCHAR(20),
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
        	SELECT RowID, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog null, null, null, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[eRollTranDtlRatio] ADD CONSTRAINT [eRollTranDtlRatio_pk] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [eRollTranDtlRatio_idx] ON [dbo].[eRollTranDtlRatio] ([wReferRID], [wRollTypeCode]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtlRatio02] ON [dbo].[eRollTranDtlRatio] ([wRollRatio]) INCLUDE ([wReferRID], [wRollTypeCode]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'eRollTranDtl.RowID', 'SCHEMA', N'dbo', 'TABLE', N'eRollTranDtlRatio', 'COLUMN', N'wReferRID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CASH/CAPITAL/IOU/CIOU', 'SCHEMA', N'dbo', 'TABLE', N'eRollTranDtlRatio', 'COLUMN', N'wRollTypeCode'
GO
