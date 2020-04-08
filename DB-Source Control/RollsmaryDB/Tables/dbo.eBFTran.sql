CREATE TABLE [dbo].[eBFTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eBFTran__wCompNo__73FBBE53] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBFTran__wCageCo__74EFE28C] DEFAULT (''),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eBFTran__wCurDat__75E406C5] DEFAULT ([dbo].[fnUTC8Now]()),
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBFTran__wTranNo__76D82AFE] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBFTran__wAgentC__77CC4F37] DEFAULT (''),
[wFrAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBFTran__wFrAgen__78C07370] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSettleBF__wCurrCode] DEFAULT (''),
[wInAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eBFTran__wInAmt__7AA8BBE2] DEFAULT ((0)),
[wOutAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eBFTran__wOutAmt__7B9CE01B] DEFAULT ((0)),
[wExpirePeriod] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSettleBF__wExpi__725BF7F6] DEFAULT (''),
[wActionType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBFTran__wAction__7D85288D] DEFAULT (''),
[wItemGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBFTran__wItemGr__7E794CC6] DEFAULT (''),
[wRemark] [nvarchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTotSetAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eBFTran__wTotSet__7F6D70FF] DEFAULT ((0)),
[wLastSettleDate] [date] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBFTran__wStatus__00619538] DEFAULT ('O'),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eBFTran__wUpdDt__0155B971] DEFAULT ([dbo].[fnUTC8Now]()),
[wSettleTranNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPeriodCodeIn_Process] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBFRID] [bigint] NULL,
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wInAmtHKD] [numeric] (18, 4) NULL,
[wOutAmtHKD] [numeric] (18, 4) NULL,
[wTotSetAmtHKD] [numeric] (18, 4) NULL,
[wExpGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPointType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMonthlyInterestRID] [bigint] NULL,
[wIsTransfer] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eBFTran_wIsTransfer] DEFAULT ('N')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treBFTranLog] ON [dbo].[eBFTran]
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
        	SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
ALTER TABLE [dbo].[eBFTran] ADD CONSTRAINT [PK__eSettleBFTran__67DE6983] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [IdxNC01_eBFTran_wActionType] ON [dbo].[eBFTran] ([wActionType], [wItemGrp], [wExpirePeriod]) INCLUDE ([RowID], [wAgentCodeIn], [wCompNo], [wInAmt], [wPeriodCodeIn_Process]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [IdxNC03_eBFTran_wAgentCodeIn] ON [dbo].[eBFTran] ([wAgentCodeIn], [wItemGrp]) INCLUDE ([RowID], [wActionType], [wCompNo], [wInAmt], [wOutAmt], [wPeriodCodeIn_Process], [wSettleTranNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [IdxNC04_eBFTran_wCompNo_1] ON [dbo].[eBFTran] ([wCompNo], [wActionType], [wItemGrp], [wExpirePeriod]) INCLUDE ([RowID], [wAgentCodeIn], [wInAmt], [wPeriodCodeIn_Process]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [IdxNC05_eBFTran_wCompNo_2] ON [dbo].[eBFTran] ([wCompNo], [wItemGrp]) INCLUDE ([wActionType], [wAgentCodeIn], [wInAmt], [wOutAmt], [wPeriodCodeIn_Process], [wSettleTranNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [IdxNC02_eBFTran_wItemGrp] ON [dbo].[eBFTran] ([wItemGrp]) INCLUDE ([wActionType], [wAgentCodeIn], [wCompNo], [wInAmt], [wOutAmt], [wPeriodCodeIn_Process], [wSettleTranNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
