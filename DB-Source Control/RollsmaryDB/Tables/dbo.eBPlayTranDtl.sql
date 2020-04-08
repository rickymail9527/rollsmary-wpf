CREATE TABLE [dbo].[eBPlayTranDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBPlayTranRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF__eBPlayTra__wSeqN__5EDF0F2E] DEFAULT ((0)),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wCurD__29820FAE] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGunterID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGameSite] [int] NOT NULL,
[wGameSiteTax] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wGame__5FD33367] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCommType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCommRate] [numeric] (18, 4) NOT NULL,
[wDrinkRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wDrin__60C757A0] DEFAULT ((0)),
[wDiscountRebateRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wDisc__61BB7BD9] DEFAULT ((0)),
[wTableName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wTabl__62AFA012] DEFAULT (''),
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatusPlace] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wStat__7FAEFECF] DEFAULT (''),
[wStatusBPlay] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wStat__6497E884] DEFAULT (''),
[wStatusSMS] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wStat__658C0CBD] DEFAULT ('0'),
[wCapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapital] [numeric] (18, 4) NOT NULL,
[wCapitalTemp] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__668030F6] DEFAULT ((0)),
[wCapitalTempSMS] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__6774552F] DEFAULT ((0)),
[wCapitalCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eBPlayTra__wCapi__0473B3EC] DEFAULT ((1)),
[wCapitalFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCapi__0567D825] DEFAULT ((0)),
[wCustAmount] [numeric] (18, 4) NULL,
[wCustCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wCustCurrCode] DEFAULT (''),
[wCustFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eBPlayTra__wCust__07502097] DEFAULT ((1)),
[wCustFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCust__084444D0] DEFAULT ((0)),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wAmou__6D2D2E85] DEFAULT ((0)),
[wCapitalToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCapi__0A2C8D42] DEFAULT ((1)),
[wCapitalToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCapi__0B20B17B] DEFAULT ((1)),
[wCustToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCust__0C14D5B4] DEFAULT ((1)),
[wCustToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCust__0D08F9ED] DEFAULT ((1)),
[wRolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wRoll__71F1E3A2] DEFAULT ((0)),
[wWinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wWinL__72E607DB] DEFAULT ((0)),
[wSendAgentSMS] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wSend__73DA2C14] DEFAULT ('N'),
[wOpenBalance] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wOpen__74CE504D] DEFAULT ((0)),
[wOpenBalanceRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wOpen__75C27486] DEFAULT (''),
[wStartBy] [bigint] NULL,
[wEndBy] [bigint] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wUpdD__2A7633E7] DEFAULT ([dbo].[fnUTC8Now]()),
[wGunterLogin] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wGunt__12C1D343] DEFAULT (''),
[wGunterPassword] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wGunt__13B5F77C] DEFAULT (''),
[wExternalAgentCodeName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wExte__789EE131] DEFAULT (''),
[wFollowStaff] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wFoll__7993056A] DEFAULT (''),
[wCapitalTempRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wCapi__7A8729A3] DEFAULT (''),
[wMainDailySeqNo] [int] NULL CONSTRAINT [DF__eBPlayTra__wMain__7B7B4DDC] DEFAULT ((0)),
[wOnTableCapitalAmt] [numeric] (18, 4) NULL,
[wExpense] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wExpe__7C6F7215] DEFAULT ((0)),
[wCashOut] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wCash__7D63964E] DEFAULT ((0)),
[wCreditDay] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wCred__7E57BA87] DEFAULT ((0)),
[wAirTicketRebate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wAirT__7F4BDEC0] DEFAULT ((0)),
[wCustType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTableCheckOutAmt] [numeric] (18, 4) NULL,
[wAgentPaySettle] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wAgen__004002F9] DEFAULT ('N'),
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAuthBy] [bigint] NULL,
[wRollAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBPlayTranDtl_wRollAmount] DEFAULT ((0))
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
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

GO
ALTER TABLE [dbo].[eBPlayTranDtl] ADD CONSTRAINT [PK_eBPlayTranDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTranDtl01] ON [dbo].[eBPlayTranDtl] ([wBPlayTranRID], [wSeqNo], [wGameSite], [wStatusBPlay], [wCurDateTime]) INCLUDE ([RowID], [wAgentCodeIn], [wAgentPaySettle], [wAirTicketRebate], [wAmount], [wAuthBy], [wCageCodeIn], [wCapital], [wCapitalCurrCode], [wCapitalFxRate], [wCapitalFxRateDiv], [wCapitalTemp], [wCapitalTempRemark], [wCapitalTempSMS], [wCapitalToCompFxRate], [wCapitalToCompFxRateDiv], [wCapitalType], [wCashOut], [wChipCode], [wCommRate], [wCommType], [wCompNo], [wCreditDay], [wCustAmount], [wCustCurrCode], [wCustFxRate], [wCustFxRateDiv], [wCustToCompFxRate], [wCustToCompFxRateDiv], [wCustType], [wDate], [wDiscountRebateRate], [wDrinkRate], [wEndBy], [wExpense], [wExternalAgentCodeName], [wFollowStaff], [wGameSiteTax], [wGunterID], [wGunterLogin], [wGunterPassword], [wMainDailySeqNo], [wOnTableCapitalAmt], [wOpenBalance], [wOpenBalanceRemark], [wPeriodCodeIn], [wPlayType], [wRemark], [wRolling], [wRollTranNo], [wSendAgentSMS], [wSettleCurrCode], [wShift], [wStartBy], [wStatusPlace], [wStatusSMS], [wTableCheckOutAmt], [wTableName], [wUpdBy], [wUpdDt], [wWinLoss]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
