CREATE TABLE [dbo].[eCounterBal]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eCounterB__wComp__01D345B0] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterB__wCage__02C769E9] DEFAULT (''),
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterB__wTran__03BB8E22] DEFAULT (''),
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCounterB__wCurD__38C4533E] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterB__wShif__0697FACD] DEFAULT (''),
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCounterB__wCoun__078C1F06] DEFAULT (''),
[wCompCapital] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wComp__232D4536] DEFAULT ((0)),
[wCompCapital_Lend] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wComp__2421696F] DEFAULT ((0)),
[wNNChip_Cur] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wNNCh__28E61E8C] DEFAULT ((0)),
[wNNChip_Safes] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wNNCh__29DA42C5] DEFAULT ((0)),
[wNNChip_BF] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wNNCh__26FDD61A] DEFAULT ((0)),
[wNNChip_Buy] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wNNCh__27F1FA53] DEFAULT ((0)),
[wCChip_Cur] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wCChi__2050D88B] DEFAULT ((0)),
[wCChip_Safes] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wCChi__2144FCC4] DEFAULT ((0)),
[wCChip_BF] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wCChi__1F5CB452] DEFAULT ((0)),
[wCash] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wCash__1E689019] DEFAULT ((0)),
[wCheque] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wCheq__223920FD] DEFAULT ((0)),
[wRolling_Cur] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wRoll__2ACE66FE] DEFAULT ((0)),
[wIOU] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterBa__wIOU__2609B1E1] DEFAULT ((0)),
[wStoreChip_CC] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wStor__2CB6AF70] DEFAULT ((0)),
[wStoreChip_NN] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wStor__2F931C1B] DEFAULT ((0)),
[wStoreChip_Lend] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wStor__2DAAD3A9] DEFAULT ((0)),
[wRollingBalAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wRoll__2BC28B37] DEFAULT ((0)),
[wCounterBalAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eCounterB__wCoun__25158DA8] DEFAULT ((0)),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCounterB__wLine__1E3DA790] DEFAULT (''),
[wLastUpdateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCounterB__wLast__39B87777] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eCounterB__wUpdD__3AAC9BB0] DEFAULT ([dbo].[fnUTC8Now]()),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCounterB__wPeri__1D498357] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wShowType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCounterChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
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
ALTER TABLE [dbo].[eCounterBal] ADD CONSTRAINT [PK__eCounterBal__00DF2177] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idx_eCounterBal_Grp1] ON [dbo].[eCounterBal] ([wCompNo], [wCageCodeIn], [wDate], [wShift], [wLineGrp]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [idx_eCounterBal_Grp2] ON [dbo].[eCounterBal] ([wCompNo], [wCageCodeIn], [wLineGrp]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
ALTER TABLE [dbo].[eCounterBal] ADD CONSTRAINT [UQ__eCounter__BAE2054D7057CB5D] UNIQUE NONCLUSTERED  ([wCompNo], [wCageCodeIn], [wShift], [wDate], [wLineGrp], [wCurrCode], [wShowType], [wChipCode], [wCounterChipCode]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [idx_eCounterBal_Grp4] ON [dbo].[eCounterBal] ([wCompNo], [wCageCodeIn], [wTranNo]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCounterBal_01] ON [dbo].[eCounterBal] ([wTranNo]) ON [OLTP_IFG]
GO
