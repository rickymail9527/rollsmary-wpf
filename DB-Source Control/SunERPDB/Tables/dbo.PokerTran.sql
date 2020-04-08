CREATE TABLE [dbo].[PokerTran]
(
[RowID] [bigint] NOT NULL,
[RefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PokaiAppRID] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[GameType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CompetitionRID] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TableType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PokerTran_TableType] DEFAULT (''),
[TableRID] [bigint] NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PokerDate] [date] NOT NULL,
[StartDT] [datetime2] NOT NULL,
[EndDT] [datetime2] NULL,
[BigBlind] [numeric] (18, 4) NOT NULL,
[SmallBlind] [numeric] (18, 4) NOT NULL,
[MinCapital] [numeric] (18, 4) NOT NULL,
[EntryFee] [numeric] (18, 4) NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerTran_RecStatus] DEFAULT ('A'),
[RecStage] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[MinPlayer] [int] NOT NULL,
[MaxPlayer] [int] NOT NULL,
[PrivacyJoin] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PrivacyView] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Remark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[OwnerAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerTran_OwnerAgentCodeIn] DEFAULT ('')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trePokerTran] ON [dbo].[PokerTran]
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
        	SELECT RowID, CompNo, CageCodeIn, '', UpdBy, UpdDT FROM inserted
            UNION
            (SELECT RowID, CompNo, CageCodeIn, '', UpdBy, UpdDT FROM deleted WHERE (@sEventType IN ('d')))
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
ALTER TABLE [dbo].[PokerTran] ADD CONSTRAINT [PK_PokerTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PokerTran_idx01] ON [dbo].[PokerTran] ([GameType], [PokerDate], [RecStatus], [RecStage]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PokerTran_idx02] ON [dbo].[PokerTran] ([PokaiAppRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PokerTran_idx03] ON [dbo].[PokerTran] ([RowID], [GameType], [CompNo], [PokerDate], [StartDT], [EndDT], [RecStatus], [RecStage]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
