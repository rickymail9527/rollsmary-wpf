CREATE TABLE [dbo].[eIOUPenalty]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__eIOUPenal__wCurD__4852463F] DEFAULT ([dbo].[fnUTC8Now]()),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wInAmt] [numeric] (18, 4) NULL,
[wOutAmt] [numeric] (18, 4) NULL,
[wSettleTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTotSettleAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eIOUPenal__wTotS__49466A78] DEFAULT ((0)),
[wItemType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eIOUPenal__wUpdD__4A3A8EB1] DEFAULT ([dbo].[fnUTC8Now]()),
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eIOUPenal__wRefN__4B2EB2EA] DEFAULT (''),
[wIOURid] [bigint] NULL,
[wCreateDate] [date] NULL,
[wAmount] [numeric] (18, 4) NULL CONSTRAINT [DF__eIOUPenal__wAmou__4C22D723] DEFAULT ((0)),
[wCreditDays] [int] NULL CONSTRAINT [DF__eIOUPenal__wCred__4D16FB5C] DEFAULT ((0)),
[wPenaltyStartDate] [date] NULL,
[wBFRemain] [numeric] (18, 4) NULL CONSTRAINT [DF__eIOUPenal__wBFRe__4E0B1F95] DEFAULT ((0)),
[wRtnAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eIOUPenal__wRtnA__4EFF43CE] DEFAULT ((0)),
[wRtnDate] [date] NULL,
[wPenaltyDays] [int] NULL CONSTRAINT [DF__eIOUPenal__wPena__4FF36807] DEFAULT ((0)),
[wPenaltyRate] [numeric] (18, 4) NULL CONSTRAINT [DF__eIOUPenal__wPena__50E78C40] DEFAULT ((0)),
[wCurPenalty] [numeric] (18, 4) NULL CONSTRAINT [DF__eIOUPenal__wCurP__51DBB079] DEFAULT ((0)),
[wRemainAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eIOUPenal__wRema__52CFD4B2] DEFAULT ((0)),
[wDisable_Permanent] [smallint] NULL,
[wDisable_Current] [smallint] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wActionType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLastSettleDate] [date] NULL,
[wPenaltyRID] [bigint] NULL,
[wSystem] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLastGenDate] [date] NULL,
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eIOUPenal__wSett__53C3F8EB] DEFAULT (NULL),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wInAmtHKD] [numeric] (18, 4) NULL,
[wOutAmtHKD] [numeric] (18, 4) NULL,
[wTotSettleAmtHKD] [numeric] (18, 4) NULL,
[wAmountHKD] [numeric] (18, 4) NULL,
[wBFRemainHKD] [numeric] (18, 4) NULL,
[wRtnAmtHKD] [numeric] (18, 4) NULL,
[wCurPenaltyHKD] [numeric] (18, 4) NULL,
[wRemainAmtHKD] [numeric] (18, 4) NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDisable_Penalty] [smallint] NULL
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
CREATE TRIGGER [dbo].[treIOUPenaltyLog] ON [dbo].[eIOUPenalty]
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
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[eIOUPenalty] ADD CONSTRAINT [PK_eIOUPenalty] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenalty04] ON [dbo].[eIOUPenalty] ([wActionType], [wCurrCode], [wCompNo], [wRefNo], [wCageCodeIn]) INCLUDE ([RowID], [wAgentCodeIn], [wAmount], [wAmountHKD], [wBFRemain], [wBFRemainHKD], [wCreateDate], [wCreditDays], [wCurDateTime], [wCurPenalty], [wCurPenaltyHKD], [wDate], [wDisable_Current], [wDisable_Permanent], [wFxRate], [wGuid], [wInAmt], [wInAmtHKD], [wIOURid], [wItemType], [wLastSettleDate], [wMType], [wOutAmt], [wOutAmtHKD], [wPenaltyDays], [wPenaltyRate], [wPenaltyRID], [wPenaltyStartDate], [wPeriodCodeIn], [wRemainAmt], [wRemainAmtHKD], [wRemark], [wRtnAmt], [wRtnAmtHKD], [wRtnDate], [wSettleTranNo], [wSettleType], [wShift], [wStatus], [wSystem], [wTotSettleAmt], [wTotSettleAmtHKD], [wTranNo], [wUpdBy], [wUpdDt]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenalty02] ON [dbo].[eIOUPenalty] ([wActionType], [wMType], [wDisable_Permanent], [wDisable_Current]) INCLUDE ([RowID], [wAgentCodeIn], [wCompNo], [wCurPenalty], [wLastSettleDate], [wPeriodCodeIn], [wStatus]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenalty03] ON [dbo].[eIOUPenalty] ([wAgentCodeIn], [wStatus], [wActionType], [wDisable_Permanent], [wDisable_Current]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PK_eIOUPenalty_IOURID] ON [dbo].[eIOUPenalty] ([wIOURid], [wYearMth]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenalty01] ON [dbo].[eIOUPenalty] ([wMType], [wActionType]) INCLUDE ([RowID], [wAgentCodeIn], [wCurDateTime], [wIOURid], [wLastGenDate], [wPeriodCodeIn], [wRemark]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenalty05] ON [dbo].[eIOUPenalty] ([wPeriodCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenalty_Status] ON [dbo].[eIOUPenalty] ([wStatus], [wDisable_Permanent], [wDisable_Current]) INCLUDE ([wActionType], [wAgentCodeIn], [wCurrCode], [wInAmt], [wMType], [wTotSettleAmt]) ON [OLTP_IFG]
GO
