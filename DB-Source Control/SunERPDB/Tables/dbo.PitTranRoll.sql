CREATE TABLE [dbo].[PitTranRoll]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_PitTranRoll_RowID] DEFAULT ((0)),
[PitTranRID] [bigint] NOT NULL CONSTRAINT [DF_PitTranRoll_PitTranRID] DEFAULT ((0)),
[PitDate] [date] NOT NULL CONSTRAINT [DF_PitTranRoll_Date] DEFAULT ([dbo].[fnUTC8Now]()),
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRoll_Year] DEFAULT (''),
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRoll_Month] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL,
[Rolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_PitTranRoll_Rolling] DEFAULT ((0)),
[WinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_PitTranRoll_WinLoss] DEFAULT ((0)),
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRoll_Guid] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRoll_Status] DEFAULT (''),
[IsShiftSum] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRoll_IsShiftSum] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PitTranRoll_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PitTranRoll_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[TableAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_PitTranRoll_TableAmt] DEFAULT ((0)),
[TmpTableAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_PitTranRoll_TmpTableAmt] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[trePitTranRoll] ON [dbo].[PitTranRoll]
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
        	SELECT RowID, 0, '', '', UpdBy, UpdDt FROM inserted
            UNION
            (SELECT RowID, 0, '', '', UpdBy, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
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

GO
ALTER TABLE [dbo].[PitTranRoll] ADD CONSTRAINT [PK_PitTranRoll] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PitTranRoll_idx01] ON [dbo].[PitTranRoll] ([PitTranRID], [PitDate], [CrtTimestamp], [RecStatus], [IsShiftSum]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否截更時的數據', 'SCHEMA', N'dbo', 'TABLE', N'PitTranRoll', 'COLUMN', N'IsShiftSum'
GO
EXEC sp_addextendedproperty N'MS_Description', N'圍數用的枱面數', 'SCHEMA', N'dbo', 'TABLE', N'PitTranRoll', 'COLUMN', N'TableAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'轉枱時用的臨時枱面數', 'SCHEMA', N'dbo', 'TABLE', N'PitTranRoll', 'COLUMN', N'TmpTableAmt'
GO
