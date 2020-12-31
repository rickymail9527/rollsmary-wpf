CREATE TABLE [dbo].[eRollTranDtlForeign]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReferRID] [bigint] NOT NULL,
[wForeignTourNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wForeignTranRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wForeignTranDtlRID] [bigint] NOT NULL CONSTRAINT [DF__eRollTran__wFore__59D1D7FC] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eRollTran__wUpdD__5AC5FC35] DEFAULT ([dbo].[fnUTC8Now]()),
[wArchive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRollTran__wArch__7C1FFBBB] DEFAULT ('N')
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treRollTranDtlForeignLog] ON [dbo].[eRollTranDtlForeign]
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
        	SELECT 
            	RowID, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog null, null, null, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt

            FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END

        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[eRollTranDtlForeign] ADD CONSTRAINT [PK_eRollTranDtlForeign] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [PI_eRollTranDtlForeign01] ON [dbo].[eRollTranDtlForeign] ([wTranNo]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
