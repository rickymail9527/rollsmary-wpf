CREATE TABLE [dbo].[eForeignTranSettle] (
    [RowID]                             BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]                           INT             NULL,
    [wCurDateTime]                      DATETIME2 (7)   CONSTRAINT [DF__eForeignT__wCurD__5FDE205F] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wDate]                             DATE            NULL,
    [wShift]                            CHAR (1)        NULL,
    [wAgentCodeIn]                      VARCHAR (14)    NULL,
    [wCapitalType]                      VARCHAR (15)    CONSTRAINT [DF_eForeignTranSettle_wCapitalType] DEFAULT ('') NOT NULL,
    [wCommRate]                         NUMERIC (18, 4) NULL,
    [wRatio]                            NUMERIC (18, 4) NULL,
    [wCapitalCurrCode]                  VARCHAR (3)     NULL,
    [wCapitalCommission]                NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCapi__742F31CF] DEFAULT ((0)) NULL,
    [wCapitalDrink]                     NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCapi__75235608] DEFAULT ((0)) NULL,
    [wCapitalExpense]                   NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCapi__76177A41] DEFAULT ((0)) NULL,
    [wCapitalCashOut]                   NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCapi__770B9E7A] DEFAULT ((0)) NULL,
    [wCapitalCashIn]                    NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wCapitalCashIn] DEFAULT ((0)) NOT NULL,
    [wCapitalRedEnv]                    NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wCapitalRedEnv] DEFAULT ((0)) NOT NULL,
    [wCapitalPettyCash]                 NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wCapitalPettyCash] DEFAULT ((0)) NOT NULL,
    [wCapitalExpRebate]                 NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wCapitalExpRebate] DEFAULT ((0)) NOT NULL,
    [wCapitalDiscountRebate]            NUMERIC (18, 4) NULL,
    [wCapitalRealWinLoss]               NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCapi__77FFC2B3] DEFAULT ((0)) NULL,
    [wCustCurrCode]                     VARCHAR (3)     NULL,
    [wCustCommission]                   NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCust__78F3E6EC] DEFAULT ((0)) NULL,
    [wCustDrink]                        NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCust__79E80B25] DEFAULT ((0)) NULL,
    [wCustDiscountRebate]               NUMERIC (18, 4) NULL,
    [wCustRealWinLoss]                  NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wCust__7ADC2F5E] DEFAULT ((0)) NULL,
    [wSettleCurrCode]                   VARCHAR (3)     NULL,
    [wSettleCommission]                 NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wSett__7BD05397] DEFAULT ((0)) NULL,
    [wSettleDrink]                      NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wSett__7CC477D0] DEFAULT ((0)) NULL,
    [wSettleDiscountRebate]             NUMERIC (18, 4) NULL,
    [wSettleRealWinLoss]                NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wSett__7DB89C09] DEFAULT ((0)) NULL,
    [wSettleRealWinLossDiff]            NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wSett__7EACC042] DEFAULT ((0)) NULL,
    [wSettleCommissionDiff]             NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wSett__7FA0E47B] DEFAULT ((0)) NULL,
    [wSettleDrinkDiff]                  NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wSett__009508B4] DEFAULT ((0)) NULL,
    [wSettleExchangeDiff]               NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wSett__01892CED] DEFAULT ((0)) NULL,
    [wCommissionHKD]                    NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wComm__027D5126] DEFAULT ((0)) NULL,
    [wDrinkHKD]                         NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wDrin__0371755F] DEFAULT ((0)) NULL,
    [wRealWinLossHKD]                   NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wReal__04659998] DEFAULT ((0)) NULL,
    [wRealWinLossDiffHKD]               NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wReal__0559BDD1] DEFAULT ((0)) NULL,
    [wCommissionDiffHKD]                NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wComm__064DE20A] DEFAULT ((0)) NULL,
    [wDrinkDiffHKD]                     NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wDrin__07420643] DEFAULT ((0)) NULL,
    [wExchangeDiffHKD]                  NUMERIC (18, 4) CONSTRAINT [DF__eForeignT__wExch__08362A7C] DEFAULT ((0)) NULL,
    [wSettleDateTime]                   DATETIME2 (7)   NULL,
    [wType]                             VARCHAR (15)    NULL,
    [wUpdBy]                            BIGINT          NOT NULL,
    [wUpdDt]                            DATETIME2 (7)   CONSTRAINT [DF__eForeignT__wUpdD__60D24498] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wForeignTourNo]                    VARCHAR (20)    NULL,
    [wForeignTranRID]                   BIGINT          NULL,
    [wTranDate]                         DATETIME2 (7)   NULL,
    [wForeignAgentCodeIn]               VARCHAR (14)    NULL,
    [wParticipantName]                  NVARCHAR (40)   NULL,
    [wDrinkRate]                        NUMERIC (18, 4) NULL,
    [wFxRate]                           NUMERIC (12, 6) NULL,
    [wDiscountRebateRate]               NUMERIC (18, 4) NULL,
    [wAirTicketRebate]                  NUMERIC (18, 4) NULL,
    [wCapitalAirTicketRebate]           NUMERIC (18, 4) NULL,
    [wCustAirTicketRebate]              NUMERIC (18, 4) NULL,
    [wSettleExpense]                    NUMERIC (18, 4) NULL,
    [wSettleCashOut]                    NUMERIC (18, 4) NULL,
    [wSettleCashIn]                     NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wSettleCashIn] DEFAULT ((0)) NOT NULL,
    [wSettleRedEnv]                     NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wSettleRedEnv] DEFAULT ((0)) NOT NULL,
    [wSettlePettyCash]                  NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wSettlePettyCash] DEFAULT ((0)) NOT NULL,
    [wSettleExpRebate]                  NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wSettleExpRebate] DEFAULT ((0)) NOT NULL,
    [wSettleAirTicketRebate]            NUMERIC (18, 4) NULL,
    [wCapitalQuickRepayCommRebate]      NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wCapitalQuickRepayCommRebateRate] DEFAULT ((0)) NOT NULL,
    [wCustQuickRepayCommRebate]         NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wCustQuickRepayCommRebateRate] DEFAULT ((0)) NOT NULL,
    [wSettleQuickRepayCommRebate]       NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wSettleQuickRepayCommRebateRate] DEFAULT ((0)) NOT NULL,
    [wCapitalFCashRollQuickRepayRebate] NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wCapitalFCashRollQuickRepayRebateRate] DEFAULT ((0)) NOT NULL,
    [wCustFCashRollQuickRepayRebate]    NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wCustFCashRollQuickRepayRebateRate] DEFAULT ((0)) NOT NULL,
    [wSettleFCashRollQuickRepayRebate]  NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wSettleFCashRollQuickRepayRebateRate] DEFAULT ((0)) NOT NULL,
    [wRemark]                           NVARCHAR (1000) NULL,
    [wCapitalTips]                      NUMERIC (18, 4) CONSTRAINT [DF_eForeignTranSettle_wCapitalTips] DEFAULT ((0)) NULL,
    [wDateFxRate]                       NUMERIC (12, 6) CONSTRAINT [DF_eForeignTranSettle_wDateFxRate] DEFAULT ((0)) NOT NULL,
    [wDateFxRateDiv]                    NUMERIC (12, 6) CONSTRAINT [DF_eForeignTranSettle_wDateFxRateDiv] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_eForeignTranSettle] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




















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