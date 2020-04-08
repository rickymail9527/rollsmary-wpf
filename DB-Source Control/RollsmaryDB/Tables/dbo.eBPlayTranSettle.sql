CREATE TABLE [dbo].[eBPlayTranSettle]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCompNo] [int] NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__eBPlayTra__wCurD__2E46C4CB] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCommRate] [numeric] (18, 4) NULL,
[wRatio] [numeric] (18, 4) NULL,
[wCapitalCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapitalCommission] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__2C81A546] DEFAULT ((0)),
[wCapitalDrink] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__2D75C97F] DEFAULT ((0)),
[wCapitalExpense] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__2E69EDB8] DEFAULT ((0)),
[wCapitalCashOut] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__2F5E11F1] DEFAULT ((0)),
[wCapitalDiscountRebate] [numeric] (18, 4) NULL,
[wCapitalRealWinLoss] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__3052362A] DEFAULT ((0)),
[wCustCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustCommission] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCust__31465A63] DEFAULT ((0)),
[wCustDrink] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCust__323A7E9C] DEFAULT ((0)),
[wCustDiscountRebate] [numeric] (18, 4) NULL,
[wCustRealWinLoss] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCust__332EA2D5] DEFAULT ((0)),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleCommission] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__3422C70E] DEFAULT ((0)),
[wSettleDrink] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__3516EB47] DEFAULT ((0)),
[wSettleDiscountRebate] [numeric] (18, 4) NULL,
[wSettleRealWinLoss] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__360B0F80] DEFAULT ((0)),
[wSettleRealWinLossDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__36FF33B9] DEFAULT ((0)),
[wSettleCommissionDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__37F357F2] DEFAULT ((0)),
[wSettleDrinkDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__38E77C2B] DEFAULT ((0)),
[wSettleExchangeDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wSett__39DBA064] DEFAULT ((0)),
[wCommissionHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wComm__3ACFC49D] DEFAULT ((0)),
[wDrinkHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wDrin__3BC3E8D6] DEFAULT ((0)),
[wRealWinLossHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wReal__3CB80D0F] DEFAULT ((0)),
[wRealWinLossDiffHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wReal__3DAC3148] DEFAULT ((0)),
[wCommissionDiffHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wComm__3EA05581] DEFAULT ((0)),
[wDrinkDiffHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wDrin__3F9479BA] DEFAULT ((0)),
[wExchangeDiffHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wExch__40889DF3] DEFAULT ((0)),
[wSettleDateTime] [datetime2] NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wUpdD__2F3AE904] DEFAULT ([dbo].[fnUTC8Now]()),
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
[wCapitalTips] [numeric] (18, 4) NULL CONSTRAINT [DF_eBPlayTranSettle_wCapitalTips] DEFAULT ((0)),
[wTableCheckOutAmt] [numeric] (18, 4) NULL,
[wDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wDiff__20ACD28B] DEFAULT ((0)),
[wRollTranDtlRID] [bigint] NULL,
[wRollTranYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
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
ALTER TABLE [dbo].[eBPlayTranSettle] ADD CONSTRAINT [PK_eBPlayTranSettle] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTranSettle_04] ON [dbo].[eBPlayTranSettle] ([wBPlayAgentCodeIn], [wRollTranYearMth], [wType]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTranSettle_02] ON [dbo].[eBPlayTranSettle] ([wBPlayTranRID]) INCLUDE ([wCompNo], [wCurDateTime], [wRollTranYearMth]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTranSettle_01] ON [dbo].[eBPlayTranSettle] ([wRefNo], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTranSettle_03] ON [dbo].[eBPlayTranSettle] ([wType], [wRollTranYearMth]) INCLUDE ([wBPlayAgentCodeIn], [wCommRate], [wDrinkRate], [wRefNo], [wRollTranDtlRID], [wSettleCommission], [wSettleCurrCode], [wSettleInstantTranNo]) ON [OLTP_IFG]
GO
