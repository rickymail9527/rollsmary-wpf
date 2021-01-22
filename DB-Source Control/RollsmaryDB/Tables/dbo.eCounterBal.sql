CREATE TABLE [dbo].[eCounterBal]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eCounterB__wComp__40271492] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterB__wCage__411B38CB] DEFAULT (''),
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterB__wTran__420F5D04] DEFAULT (''),
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCounterB__wCurD__4303813D] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterB__wShif__43F7A576] DEFAULT (''),
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterB__wCoun__44EBC9AF] DEFAULT (''),
[wCompCapital] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wComp__45DFEDE8] DEFAULT ((0)),
[wCompCapital_Lend] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wComp__46D41221] DEFAULT ((0)),
[wNNChip_Cur] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wNNCh__47C8365A] DEFAULT ((0)),
[wNNChip_Safes] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wNNCh__48BC5A93] DEFAULT ((0)),
[wNNChip_BF] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wNNCh__49B07ECC] DEFAULT ((0)),
[wNNChip_Buy] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wNNCh__4AA4A305] DEFAULT ((0)),
[wCChip_Cur] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wCChi__4B98C73E] DEFAULT ((0)),
[wCChip_Safes] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wCChi__4C8CEB77] DEFAULT ((0)),
[wCChip_BF] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wCChi__4D810FB0] DEFAULT ((0)),
[wCash] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wCash__4E7533E9] DEFAULT ((0)),
[wCheque] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wCheq__4F695822] DEFAULT ((0)),
[wRolling_Cur] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wRoll__505D7C5B] DEFAULT ((0)),
[wIOU] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterBa__wIOU__5151A094] DEFAULT ((0)),
[wStoreChip_CC] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wStor__5245C4CD] DEFAULT ((0)),
[wStoreChip_NN] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wStor__5339E906] DEFAULT ((0)),
[wStoreChip_Lend] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wStor__542E0D3F] DEFAULT ((0)),
[wRollingBalAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wRoll__55223178] DEFAULT ((0)),
[wCounterBalAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wCoun__561655B1] DEFAULT ((0)),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCounterB__wLine__1E3DA790] DEFAULT (''),
[wLastUpdateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCounterB__wLast__57FE9E23] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eCounterB__wUpdD__58F2C25C] DEFAULT ([dbo].[fnUTC8Now]()),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCounterB__wPeri__59E6E695] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wShowType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCounterChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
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
CREATE TRIGGER [dbo].[treCounterBalLog] ON [dbo].[eCounterBal]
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
        	SELECT RowID, wCompNo, wCageCodeIn, '', wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, '', wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
ALTER TABLE [dbo].[eCounterBal] ADD CONSTRAINT [PK__eCounterBal__00DF2177] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [idx_eCounterBal_Grp1] ON [dbo].[eCounterBal] ([wCompNo], [wCageCodeIn], [wDate], [wShift], [wLineGrp]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [idx_eCounterBal_Grp2] ON [dbo].[eCounterBal] ([wCompNo], [wCageCodeIn], [wLineGrp]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
ALTER TABLE [dbo].[eCounterBal] ADD CONSTRAINT [UQ__eCounter__BAE2054D7057CB5D] UNIQUE NONCLUSTERED  ([wCompNo], [wCageCodeIn], [wShift], [wDate], [wLineGrp], [wCurrCode], [wShowType], [wChipCode], [wCounterChipCode]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [idx_eCounterBal_Grp4] ON [dbo].[eCounterBal] ([wCompNo], [wCageCodeIn], [wTranNo]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCounterBal_01] ON [dbo].[eCounterBal] ([wTranNo]) ON [OLTP_IFG]
GO
