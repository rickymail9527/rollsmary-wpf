CREATE TABLE [dbo].[eBPlayTranSettle] (
    [RowID]                   BIGINT          IDENTITY (1, 1) NOT NULL,
    [wRefNo]                  VARCHAR (20)    NULL,
    [wCompNo]                 INT             NULL,
    [wCurDateTime]            DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wDate]                   DATE            NULL,
    [wShift]                  CHAR (1)        NULL,
    [wAgentCodeIn]            VARCHAR (14)    NULL,
    [wCommRate]               NUMERIC (18, 4) NULL,
    [wRatio]                  NUMERIC (18, 4) NULL,
    [wCapitalCurrCode]        VARCHAR (3)     NULL,
    [wCapitalCommission]      NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wCapi__2C81A546] DEFAULT ((0)) NULL,
    [wCapitalDrink]           NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wCapi__2D75C97F] DEFAULT ((0)) NULL,
    [wCapitalExpense]         NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wCapi__2E69EDB8] DEFAULT ((0)) NULL,
    [wCapitalCashOut]         NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wCapi__2F5E11F1] DEFAULT ((0)) NULL,
    [wCapitalDiscountRebate]  NUMERIC (18, 4) NULL,
    [wCapitalRealWinLoss]     NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wCapi__3052362A] DEFAULT ((0)) NULL,
    [wCustCurrCode]           VARCHAR (3)     NULL,
    [wCustCommission]         NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wCust__31465A63] DEFAULT ((0)) NULL,
    [wCustDrink]              NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wCust__323A7E9C] DEFAULT ((0)) NULL,
    [wCustDiscountRebate]     NUMERIC (18, 4) NULL,
    [wCustRealWinLoss]        NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wCust__332EA2D5] DEFAULT ((0)) NULL,
    [wSettleCurrCode]         VARCHAR (3)     NULL,
    [wSettleCommission]       NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wSett__3422C70E] DEFAULT ((0)) NULL,
    [wSettleDrink]            NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wSett__3516EB47] DEFAULT ((0)) NULL,
    [wSettleDiscountRebate]   NUMERIC (18, 4) NULL,
    [wSettleRealWinLoss]      NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wSett__360B0F80] DEFAULT ((0)) NULL,
    [wSettleRealWinLossDiff]  NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wSett__36FF33B9] DEFAULT ((0)) NULL,
    [wSettleCommissionDiff]   NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wSett__37F357F2] DEFAULT ((0)) NULL,
    [wSettleDrinkDiff]        NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wSett__38E77C2B] DEFAULT ((0)) NULL,
    [wSettleExchangeDiff]     NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wSett__39DBA064] DEFAULT ((0)) NULL,
    [wCommissionHKD]          NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wComm__3ACFC49D] DEFAULT ((0)) NULL,
    [wDrinkHKD]               NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wDrin__3BC3E8D6] DEFAULT ((0)) NULL,
    [wRealWinLossHKD]         NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wReal__3CB80D0F] DEFAULT ((0)) NULL,
    [wRealWinLossDiffHKD]     NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wReal__3DAC3148] DEFAULT ((0)) NULL,
    [wCommissionDiffHKD]      NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wComm__3EA05581] DEFAULT ((0)) NULL,
    [wDrinkDiffHKD]           NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wDrin__3F9479BA] DEFAULT ((0)) NULL,
    [wExchangeDiffHKD]        NUMERIC (18, 4) CONSTRAINT [DF__eBPlayTra__wExch__40889DF3] DEFAULT ((0)) NULL,
    [wSettleDateTime]         DATETIME2 (7)   NULL,
    [wType]                   VARCHAR (10)    NULL,
    [wUpdBy]                  BIGINT          NOT NULL,
    [wUpdDt]                  DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wBPlayTranRID]           BIGINT          NULL,
    [wTranDate]               DATE            NULL,
    [wBPlayAgentCodeIn]       VARCHAR (14)    NULL,
    [wParticipantName]        NVARCHAR (40)   NULL,
    [wDrinkRate]              NUMERIC (18, 4) NULL,
    [wFxRate]                 NUMERIC (12, 6) NULL,
    [wDiscountRebateRate]     NUMERIC (18, 4) NULL,
    [wAirTicketRebate]        NUMERIC (18, 4) NULL,
    [wCapitalAirTicketRebate] NUMERIC (18, 4) NULL,
    [wCustAirTicketRebate]    NUMERIC (18, 4) NULL,
    [wSettleExpense]          NUMERIC (18, 4) NULL,
    [wSettleCashOut]          NUMERIC (18, 4) NULL,
    [wSettleAirTicketRebate]  NUMERIC (18, 4) NULL,
    [wRemark]                 NVARCHAR (1000) NULL,
    [wCapitalTips]            NUMERIC (18, 4) CONSTRAINT [DF_eBPlayTranSettle_wCapitalTips] DEFAULT ((0)) NULL,
    [wTableCheckOutAmt]       NUMERIC (18, 4) NULL,
    [wDiff]                   NUMERIC (18, 4) DEFAULT ((0)) NULL,
    [wRollTranDtlRID]         BIGINT          NULL,
    [wRollTranYearMth]        VARCHAR (6)     NULL,
    [wSettleInstantTranNo]    VARCHAR (20)    NULL,
    CONSTRAINT [PK_eBPlayTranSettle] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);




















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
CREATE NONCLUSTERED INDEX [PI_eBPlaTranSettle01]
    ON [dbo].[eBPlayTranSettle]([wRefNo] ASC, [wType] ASC)
    ON [PRIMARY];

