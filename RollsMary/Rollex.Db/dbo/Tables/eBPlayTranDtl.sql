CREATE TABLE [dbo].[eBPlayTranDtl] (
    [RowID]                   BIGINT          IDENTITY (1, 1) NOT NULL,
    [wBPlayTranRID]           BIGINT          NOT NULL,
    [wSeqNo]                  INT             DEFAULT ((0)) NOT NULL,
    [wCompNo]                 INT             NOT NULL,
    [wCageCodeIn]             VARCHAR (14)    NOT NULL,
    [wCurDateTime]            DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]                   DATE            NOT NULL,
    [wShift]                  CHAR (1)        NOT NULL,
    [wGunterID]               VARCHAR (30)    NULL,
    [wPeriodCodeIn]           VARCHAR (14)    NULL,
    [wGameSite]               INT             NOT NULL,
    [wGameSiteTax]            NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wAgentCodeIn]            VARCHAR (14)    NOT NULL,
    [wRollTranNo]             VARCHAR (14)    NOT NULL,
    [wCommType]               VARCHAR (5)     NOT NULL,
    [wCommRate]               NUMERIC (18, 4) NOT NULL,
    [wDrinkRate]              NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wDiscountRebateRate]     NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wTableName]              NVARCHAR (50)   DEFAULT ('') NOT NULL,
    [wPlayType]               VARCHAR (10)    NOT NULL,
    [wRemark]                 NVARCHAR (1000) NOT NULL,
    [wStatusPlace]            VARCHAR (5)     CONSTRAINT [DF__eBPlayTra__wStat__7FAEFECF] DEFAULT ('') NOT NULL,
    [wStatusBPlay]            VARCHAR (5)     DEFAULT ('') NOT NULL,
    [wStatusSMS]              VARCHAR (5)     DEFAULT ('0') NOT NULL,
    [wCapitalType]            VARCHAR (15)    NULL,
    [wCapital]                NUMERIC (18, 4) NOT NULL,
    [wCapitalTemp]            NUMERIC (18, 4) DEFAULT ((0)) NULL,
    [wCapitalTempSMS]         NUMERIC (18, 4) DEFAULT ((0)) NULL,
    [wCapitalCurrCode]        VARCHAR (3)     NOT NULL,
    [wCapitalFxRate]          NUMERIC (12, 6) CONSTRAINT [DF__eBPlayTra__wCapi__0473B3EC] DEFAULT ((1)) NOT NULL,
    [wCapitalFxRateDiv]       NUMERIC (12, 6) CONSTRAINT [DF__eBPlayTra__wCapi__0567D825] DEFAULT ((0)) NULL,
    [wCustAmount]             NUMERIC (18, 4) NULL,
    [wCustCurrCode]           VARCHAR (3)     CONSTRAINT [DF__eBPlayTra__wCustCurrCode] DEFAULT ('') NOT NULL,
    [wCustFxRate]             NUMERIC (12, 6) CONSTRAINT [DF__eBPlayTra__wCust__07502097] DEFAULT ((1)) NOT NULL,
    [wCustFxRateDiv]          NUMERIC (12, 6) CONSTRAINT [DF__eBPlayTra__wCust__084444D0] DEFAULT ((0)) NULL,
    [wSettleCurrCode]         VARCHAR (3)     NULL,
    [wAmount]                 NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCapitalToCompFxRate]    NUMERIC (12, 6) CONSTRAINT [DF__eBPlayTra__wCapi__0A2C8D42] DEFAULT ((1)) NULL,
    [wCapitalToCompFxRateDiv] NUMERIC (12, 6) CONSTRAINT [DF__eBPlayTra__wCapi__0B20B17B] DEFAULT ((1)) NULL,
    [wCustToCompFxRate]       NUMERIC (12, 6) CONSTRAINT [DF__eBPlayTra__wCust__0C14D5B4] DEFAULT ((1)) NULL,
    [wCustToCompFxRateDiv]    NUMERIC (12, 6) CONSTRAINT [DF__eBPlayTra__wCust__0D08F9ED] DEFAULT ((1)) NULL,
    [wRolling]                NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wWinLoss]                NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wSendAgentSMS]           VARCHAR (1)     DEFAULT ('N') NOT NULL,
    [wOpenBalance]            NUMERIC (18, 4) DEFAULT ((0)) NULL,
    [wOpenBalanceRemark]      NVARCHAR (500)  DEFAULT ('') NULL,
    [wStartBy]                BIGINT          NULL,
    [wEndBy]                  BIGINT          NULL,
    [wUpdBy]                  BIGINT          NOT NULL,
    [wUpdDt]                  DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wGunterLogin]            VARCHAR (30)    CONSTRAINT [DF__eBPlayTra__wGunt__12C1D343] DEFAULT ('') NULL,
    [wGunterPassword]         VARCHAR (30)    CONSTRAINT [DF__eBPlayTra__wGunt__13B5F77C] DEFAULT ('') NULL,
    [wExternalAgentCodeName]  NVARCHAR (100)  DEFAULT ('') NULL,
    [wFollowStaff]            NVARCHAR (100)  DEFAULT ('') NULL,
    [wCapitalTempRemark]      NVARCHAR (100)  DEFAULT ('') NULL,
    [wMainDailySeqNo]         INT             DEFAULT ((0)) NULL,
    [wOnTableCapitalAmt]      NUMERIC (18, 4) NULL,
    [wExpense]                NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCashOut]                NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCreditDay]              NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wAirTicketRebate]        NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCustType]               CHAR (1)        NULL,
    [wTableCheckOutAmt]       NUMERIC (18, 4) NULL,
    [wAgentPaySettle]         CHAR (1)        DEFAULT ('N') NOT NULL,
    [wChipCode]               VARCHAR (10)    NULL,
    [wAuthBy]                 BIGINT          NULL,
    [wRollAmount]             NUMERIC (18, 4) CONSTRAINT [DF_eBPlayTranDtl_wRollAmount] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_eBPlayTranDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






















GO

GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTranDtl01]
    ON [dbo].[eBPlayTranDtl]([wBPlayTranRID] ASC, [wSeqNo] ASC, [wGameSite] ASC, [wStatusBPlay] ASC, [wCurDateTime] ASC)
    INCLUDE([RowID], [wCommRate], [wCapital], [wCapitalCurrCode], [wCapitalFxRate], [wCustCurrCode], [wCustFxRate], [wAuthBy], [wCompNo], [wCageCodeIn], [wDate], [wShift], [wGunterID], [wPeriodCodeIn], [wGameSiteTax], [wAgentCodeIn], [wRollTranNo], [wCommType], [wDrinkRate], [wDiscountRebateRate], [wTableName], [wPlayType], [wRemark], [wStatusPlace], [wStatusSMS], [wCapitalType], [wCapitalTemp], [wCapitalTempSMS], [wCapitalFxRateDiv], [wCustAmount], [wCustFxRateDiv], [wSettleCurrCode], [wAmount], [wCapitalToCompFxRate], [wCapitalToCompFxRateDiv], [wCustToCompFxRate], [wCustToCompFxRateDiv], [wRolling], [wWinLoss], [wSendAgentSMS], [wOpenBalance], [wOpenBalanceRemark], [wStartBy], [wEndBy], [wUpdBy], [wUpdDt], [wGunterLogin], [wGunterPassword], [wExternalAgentCodeName], [wFollowStaff], [wCapitalTempRemark], [wMainDailySeqNo], [wOnTableCapitalAmt], [wExpense], [wCashOut], [wCreditDay], [wAirTicketRebate], [wCustType], [wTableCheckOutAmt], [wAgentPaySettle], [wChipCode]);


GO
CREATE TRIGGER [dbo].[treBPlayTranDtlLog] ON [dbo].[eBPlayTranDtl]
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