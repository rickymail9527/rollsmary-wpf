CREATE TABLE [dbo].[eForeignTranSettle]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__eForeignT__wCurD__1B5FA437] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCommRate] [numeric] (18, 4) NULL,
[wRatio] [numeric] (18, 4) NULL,
[wCapitalCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapitalCommission] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wCapi__1C53C870] DEFAULT ((0)),
[wCapitalDrink] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wCapi__1D47ECA9] DEFAULT ((0)),
[wCapitalExpense] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wCapi__1E3C10E2] DEFAULT ((0)),
[wCapitalCashOut] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wCapi__1F30351B] DEFAULT ((0)),
[wCapitalDiscountRebate] [numeric] (18, 4) NULL,
[wCapitalRealWinLoss] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wCapi__20245954] DEFAULT ((0)),
[wCustCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustCommission] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wCust__21187D8D] DEFAULT ((0)),
[wCustDrink] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wCust__220CA1C6] DEFAULT ((0)),
[wCustDiscountRebate] [numeric] (18, 4) NULL,
[wCustRealWinLoss] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wCust__2300C5FF] DEFAULT ((0)),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleCommission] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wSett__23F4EA38] DEFAULT ((0)),
[wSettleDrink] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wSett__24E90E71] DEFAULT ((0)),
[wSettleDiscountRebate] [numeric] (18, 4) NULL,
[wSettleRealWinLoss] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wSett__25DD32AA] DEFAULT ((0)),
[wSettleRealWinLossDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wSett__26D156E3] DEFAULT ((0)),
[wSettleCommissionDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wSett__27C57B1C] DEFAULT ((0)),
[wSettleDrinkDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wSett__28B99F55] DEFAULT ((0)),
[wSettleExchangeDiff] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wSett__29ADC38E] DEFAULT ((0)),
[wCommissionHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wComm__2AA1E7C7] DEFAULT ((0)),
[wDrinkHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wDrin__2B960C00] DEFAULT ((0)),
[wRealWinLossHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wReal__2C8A3039] DEFAULT ((0)),
[wRealWinLossDiffHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wReal__2D7E5472] DEFAULT ((0)),
[wCommissionDiffHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wComm__2E7278AB] DEFAULT ((0)),
[wDrinkDiffHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wDrin__2F669CE4] DEFAULT ((0)),
[wExchangeDiffHKD] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wExch__305AC11D] DEFAULT ((0)),
[wSettleDateTime] [datetime2] NULL,
[wType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eForeignT__wUpdD__314EE556] DEFAULT ([dbo].[fnUTC8Now]()),
[wForeignTourNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wForeignTranRID] [bigint] NULL,
[wTranDate] [datetime2] NULL,
[wForeignAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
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
[wCapitalTips] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wCapi__3243098F] DEFAULT ((0)),
[wCapitalQuickRepayCommRebate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wCapitalQuickRepayCommRebateRate] DEFAULT ((0)),
[wCustQuickRepayCommRebate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wCustQuickRepayCommRebateRate] DEFAULT ((0)),
[wSettleQuickRepayCommRebate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wSettleQuickRepayCommRebateRate] DEFAULT ((0)),
[wCapitalFCashRollQuickRepayRebate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wCapitalFCashRollQuickRepayRebateRate] DEFAULT ((0)),
[wCustFCashRollQuickRepayRebate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wCustFCashRollQuickRepayRebateRate] DEFAULT ((0)),
[wSettleFCashRollQuickRepayRebate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wSettleFCashRollQuickRepayRebateRate] DEFAULT ((0)),
[wCapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eForeignTranSettle_wCapitalType] DEFAULT (''),
[wCapitalCashIn] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wCapitalCashIn] DEFAULT ((0)),
[wCapitalRedEnv] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wCapitalRedEnv] DEFAULT ((0)),
[wCapitalPettyCash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wCapitalPettyCash] DEFAULT ((0)),
[wCapitalExpRebate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wCapitalExpRebate] DEFAULT ((0)),
[wSettleCashIn] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wSettleCashIn] DEFAULT ((0)),
[wSettleRedEnv] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wSettleRedEnv] DEFAULT ((0)),
[wSettlePettyCash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wSettlePettyCash] DEFAULT ((0)),
[wSettleExpRebate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wSettleExpRebate] DEFAULT ((0)),
[wDateFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wDateFxRate] DEFAULT ((0)),
[wDateFxRateDiv] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_eForeignTranSettle_wDateFxRateDiv] DEFAULT ((0))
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
CREATE TRIGGER [dbo].[treForeignTranSettle] ON [dbo].[eForeignTranSettle]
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
ALTER TABLE [dbo].[eForeignTranSettle] ADD CONSTRAINT [PK_eForeignTranSettle] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
