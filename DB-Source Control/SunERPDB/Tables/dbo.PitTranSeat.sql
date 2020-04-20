CREATE TABLE [dbo].[PitTranSeat]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_PitTranSeat_RowID] DEFAULT ((0)),
[PitTranRID] [bigint] NOT NULL CONSTRAINT [DF_PitTranSeat_PitTranRID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PitTranSeat_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[TableRID] [bigint] NOT NULL CONSTRAINT [DF_PitTranSeat_TableRID] DEFAULT ((0)),
[SeatType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranSeat_SeatType] DEFAULT (''),
[OccupiedTable] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranSeat_OccupiedTable] DEFAULT (''),
[SeatID] [int] NOT NULL CONSTRAINT [DF_PitTranSeat_SeatID] DEFAULT ((0)),
[IsTableUp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranSeat_IsTableUp] DEFAULT (''),
[TableUpAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_PitTranSeat_TableUpAmt] DEFAULT ((0)),
[FollowBy] [bigint] NOT NULL CONSTRAINT [DF_PitTranSeat_FollowBy] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranSeat_Status] DEFAULT (''),
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranSeat_Guid] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PitTranSeat_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PitTranSeat_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[OccupiedRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranSeat_] DEFAULT ('')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[trePitTranSeat] ON [dbo].[PitTranSeat]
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
ALTER TABLE [dbo].[PitTranSeat] ADD CONSTRAINT [PK_PitTranSeat] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PitTranSeat_idx02] ON [dbo].[PitTranSeat] ([FollowBy], [PitTranRID], [RecStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PitTranSeat_idx01] ON [dbo].[PitTranSeat] ([PitTranRID], [TableRID], [SeatType], [SeatID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PitTranSeat_idx03] ON [dbo].[PitTranSeat] ([PitTranRID], [UUID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
