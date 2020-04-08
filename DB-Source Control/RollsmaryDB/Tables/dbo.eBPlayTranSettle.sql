CREATE TABLE [dbo].[eBPlayTranSettle]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCompNo] [int] NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__eBPlayTra__wCurD__02B3F1FE] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCommRate] [numeric] (18, 4) NULL,
[wRatio] [numeric] (18, 4) NULL,
[wCapitalCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapitalCommission] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__03A81637] DEFAULT ((0)),
[wCapitalDrink] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__049C3A70] DEFAULT ((0)),
[wCapitalExpense] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__05905EA9] DEFAULT ((0)),
[wCapitalCashOut] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__068482E2] DEFAULT ((0)),
[wCapitalDiscountRebate] [numeric] (18, 4) NULL,
[wCapitalRealWinLoss] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__0778A71B] DEFAULT ((0)),
[wCustCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustCommission] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCust__086CCB54] DEFAULT ((0)),
[wCustDrink] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCust__0960EF8D] DEFAULT ((0)),
[wCustDiscountRebate] [numeric] (18, 4) NULL,
[wCustRealWinLoss] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCust__0A5513C6] DEFAULT ((0)),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleCommission] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__0B4937FF] DEFAULT ((0)),
[wSettleDrink] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__0C3D5C38] DEFAULT ((0)),
[wSettleDiscountRebate] [numeric] (18, 4) NULL,
[wSettleRealWinLoss] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__0D318071] DEFAULT ((0)),
[wSettleRealWinLossDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__0E25A4AA] DEFAULT ((0)),
[wSettleCommissionDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__0F19C8E3] DEFAULT ((0)),
[wSettleDrinkDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__100DED1C] DEFAULT ((0)),
[wSettleExchangeDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__11021155] DEFAULT ((0)),
[wCommissionHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wComm__11F6358E] DEFAULT ((0)),
[wDrinkHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wDrin__12EA59C7] DEFAULT ((0)),
[wRealWinLossHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wReal__13DE7E00] DEFAULT ((0)),
[wRealWinLossDiffHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wReal__14D2A239] DEFAULT ((0)),
[wCommissionDiffHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wComm__15C6C672] DEFAULT ((0)),
[wDrinkDiffHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wDrin__16BAEAAB] DEFAULT ((0)),
[wExchangeDiffHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wExch__17AF0EE4] DEFAULT ((0)),
[wSettleDateTime] [datetime2] NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wUpdD__18A3331D] DEFAULT ([dbo].[fnUTC8Now]()),
[wBPlayTranRID] [bigint] NULL,
[wTranDate] [date] NULL,
[wBPlayAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParticipantName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDrinkRate] [numeric] (18, 4) NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wDiscountRebateRate] [numeric] (18, 4) NULL,
[wAirTicketRebate] [numeric] (18, 4) NULL,
[wCapitalAirTicketRebate] [numeric] (18, 4) NULL,
[wCustAirTicketRebate] [numeric] (18, 4) NULL,
[wSettleExpense] [numeric] (18, 4) NULL,
[wSettleCashOut] [numeric] (18, 4) NULL,
[wSettleAirTicketRebate] [numeric] (18, 4) NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapitalTips] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__19975756] DEFAULT ((0)),
[wTableCheckOutAmt] [numeric] (18, 4) NULL,
[wDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wDiff__1A8B7B8F] DEFAULT ((0)),
[wRollTranDtlRID] [bigint] NULL,
[wRollTranYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treBPlayTranSettle] ON [dbo].[eBPlayTranSettle]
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
            	RowID, null, null, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, null, null, wAgentCodeIn, wUpdBy, wUpdDt, 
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
ALTER TABLE [dbo].[eBPlayTranSettle] ADD CONSTRAINT [PK_eBPlayTranSettle] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTranSettle_04] ON [dbo].[eBPlayTranSettle] ([wBPlayAgentCodeIn], [wRollTranYearMth], [wType]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTranSettle_02] ON [dbo].[eBPlayTranSettle] ([wBPlayTranRID]) INCLUDE ([wCompNo], [wCurDateTime], [wRollTranYearMth]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTranSettle_01] ON [dbo].[eBPlayTranSettle] ([wRefNo], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTranSettle_03] ON [dbo].[eBPlayTranSettle] ([wType], [wRollTranYearMth]) INCLUDE ([wBPlayAgentCodeIn], [wCommRate], [wDrinkRate], [wRefNo], [wRollTranDtlRID], [wSettleCommission], [wSettleCurrCode], [wSettleInstantTranNo]) ON [OLTP_IFG]
GO
