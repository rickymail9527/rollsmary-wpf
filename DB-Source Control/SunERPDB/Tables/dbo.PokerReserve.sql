CREATE TABLE [dbo].[PokerReserve]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_PokerReserve_RowID] DEFAULT ((0)),
[GameType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerReserve_GameType] DEFAULT (''),
[PokerAgentRollRID] [bigint] NOT NULL CONSTRAINT [DF_PokerReserve_PokerAgentRollRID] DEFAULT ((0)),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerReserve_AgentCodeIn] DEFAULT (''),
[CompNo] [int] NOT NULL CONSTRAINT [DF_PokerReserve_CompNo] DEFAULT ((0)),
[PokerTranRID] [bigint] NOT NULL CONSTRAINT [DF_PokerReserve_PokerTranRID] DEFAULT ((0)),
[PokerDate] [date] NOT NULL CONSTRAINT [DF_PokerReserve_PokerDate] DEFAULT ([dbo].[fnUTC8Now]()),
[ReservedDT] [datetime2] NOT NULL CONSTRAINT [DF_PokerReserve_ReservedDT] DEFAULT ([dbo].[fnUTC8Now]()),
[ReservedCount] [int] NOT NULL CONSTRAINT [DF_PokerReserve_ReservedCount] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerReserve_RecStatus] DEFAULT ('A'),
[RecStage] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerReserve_RecStage] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PokerReserve_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PokerReserve_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PokerReserve_UptDT] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CustPhoto] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PokerReserve_CustPhone] DEFAULT (''),
[CustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [D_PokerReserve_CustName] DEFAULT (''),
[CustNickName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [D_PokerReserve_CustNickName] DEFAULT (''),
[CustID] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PokerReserve_CustID] DEFAULT (''),
[PokerCentreRID] [bigint] NOT NULL CONSTRAINT [D_PokerReserve_PokerCentreRID] DEFAULT ((0))
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trePokerReserve] ON [dbo].[PokerReserve]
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
        	SELECT RowID, CompNo, CageCodeIn, AgentCodeIn, UpdBy, UpdDT FROM inserted
            UNION
            (SELECT RowID, CompNo, CageCodeIn, AgentCodeIn, UpdBy, UpdDT FROM deleted WHERE (@sEventType IN ('d')))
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
ALTER TABLE [dbo].[PokerReserve] ADD CONSTRAINT [PK_PokerReserve] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PokerReserve_idx01] ON [dbo].[PokerReserve] ([GameType], [PokerAgentRollRID], [AgentCodeIn], [PokerTranRID], [ReservedDT])
GO
