CREATE TABLE [dbo].[eBPlayTranAgent]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBPlayTranRID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParticipantName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParticipantType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wRati__41A548B0] DEFAULT ((0)),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wComm__42996CE9] DEFAULT ((0)),
[wUpdBy] [bigint] NULL CONSTRAINT [DF__eBPlayTra__wUpdB__438D9122] DEFAULT ((0)),
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eBPlayTra__wUpdD__4481B55B] DEFAULT ([dbo].[fnUTC8Now]()),
[wShareRatio] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wShar__4575D994] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[treBPlayTranAgentLog] ON [dbo].[eBPlayTranAgent]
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
            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt

            FETCH NEXT FROM curData INTO @sRowId, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END

        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[eBPlayTranAgent] ADD CONSTRAINT [PK_eBPlayTranAgent] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTranAgent01] ON [dbo].[eBPlayTranAgent] ([wBPlayTranRID]) ON [OLTP_IFG]
GO
