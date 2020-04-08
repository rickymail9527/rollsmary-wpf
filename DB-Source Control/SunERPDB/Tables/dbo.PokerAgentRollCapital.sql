CREATE TABLE [dbo].[PokerAgentRollCapital]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_RowID] DEFAULT ((0)),
[PokerAgentRollRID] [bigint] NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_PokerAgentRollRID] DEFAULT ((0)),
[PokerTranAgentRollRID] [bigint] NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_PokerTranAgentRollRID] DEFAULT ((0)),
[SeqNo] [int] NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_SeqNo] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_RecType] DEFAULT (''),
[LeaveAction] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_Action] DEFAULT (''),
[Amt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_Amt] DEFAULT ((0)),
[AmtType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_AmtType] DEFAULT (''),
[IsAddCapital] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_IsAddCapital] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[VoidBy] [bigint] NOT NULL CONSTRAINT [DF_PokerAgentRollCapital_VoidBy] DEFAULT ((0)),
[VoidDT] [datetime2] NULL CONSTRAINT [DF_PokerAgentRollCapital_VoidDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trePokerAgentRollCapital] ON [dbo].[PokerAgentRollCapital]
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
ALTER TABLE [dbo].[PokerAgentRollCapital] ADD CONSTRAINT [PK_PokerAgentRollCapital] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PokerAgentRollCapital_idx01] ON [dbo].[PokerAgentRollCapital] ([PokerAgentRollRID], [PokerTranAgentRollRID], [RecStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
