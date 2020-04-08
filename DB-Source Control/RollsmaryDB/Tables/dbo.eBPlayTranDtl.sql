CREATE TABLE [dbo].[eBPlayTranDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBPlayTranRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF__eBPlayTra__wSeqN__1C73C401] DEFAULT ((0)),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wCurD__1D67E83A] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGunterID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGameSite] [int] NOT NULL,
[wGameSiteTax] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wGame__1E5C0C73] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCommType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCommRate] [numeric] (18, 4) NOT NULL,
[wDrinkRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wDrin__1F5030AC] DEFAULT ((0)),
[wDiscountRebateRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wDisc__204454E5] DEFAULT ((0)),
[wTableName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wTabl__2138791E] DEFAULT (''),
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatusPlace] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wStat__222C9D57] DEFAULT (''),
[wStatusBPlay] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wStat__2320C190] DEFAULT (''),
[wStatusSMS] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wStat__2414E5C9] DEFAULT ('0'),
[wCapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapital] [numeric] (18, 4) NOT NULL,
[wCapitalTemp] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__25090A02] DEFAULT ((0)),
[wCapitalTempSMS] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapi__25FD2E3B] DEFAULT ((0)),
[wCapitalCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eBPlayTra__wCapi__26F15274] DEFAULT ((1)),
[wCapitalFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCapi__27E576AD] DEFAULT ((0)),
[wCustAmount] [numeric] (18, 4) NULL,
[wCustCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wCustCurrCode] DEFAULT (''),
[wCustFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eBPlayTra__wCust__29CDBF1F] DEFAULT ((1)),
[wCustFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCust__2AC1E358] DEFAULT ((0)),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wAmou__2BB60791] DEFAULT ((0)),
[wCapitalToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCapi__2CAA2BCA] DEFAULT ((1)),
[wCapitalToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCapi__2D9E5003] DEFAULT ((1)),
[wCustToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCust__2E92743C] DEFAULT ((1)),
[wCustToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCust__2F869875] DEFAULT ((1)),
[wRolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wRoll__307ABCAE] DEFAULT ((0)),
[wWinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wWinL__316EE0E7] DEFAULT ((0)),
[wSendAgentSMS] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wSend__32630520] DEFAULT ('N'),
[wOpenBalance] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wOpen__33572959] DEFAULT ((0)),
[wOpenBalanceRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wOpen__344B4D92] DEFAULT (''),
[wStartBy] [bigint] NULL,
[wEndBy] [bigint] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wUpdD__353F71CB] DEFAULT ([dbo].[fnUTC8Now]()),
[wGunterLogin] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wGunt__36339604] DEFAULT (''),
[wGunterPassword] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wGunt__3727BA3D] DEFAULT (''),
[wExternalAgentCodeName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wExte__381BDE76] DEFAULT (''),
[wFollowStaff] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wFoll__391002AF] DEFAULT (''),
[wCapitalTempRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wCapi__3A0426E8] DEFAULT (''),
[wMainDailySeqNo] [int] NULL CONSTRAINT [DF__eBPlayTra__wMain__3AF84B21] DEFAULT ((0)),
[wOnTableCapitalAmt] [numeric] (18, 4) NULL,
[wExpense] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wExpe__3BEC6F5A] DEFAULT ((0)),
[wCashOut] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wCash__3CE09393] DEFAULT ((0)),
[wCreditDay] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wCred__3DD4B7CC] DEFAULT ((0)),
[wAirTicketRebate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wAirT__3EC8DC05] DEFAULT ((0)),
[wCustType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTableCheckOutAmt] [numeric] (18, 4) NULL,
[wAgentPaySettle] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wAgen__3FBD003E] DEFAULT ('N'),
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAuthBy] [bigint] NULL,
[wRollAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBPlayTranDtl_wRollAmount] DEFAULT ((0))
) ON [OLTP_DFG]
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
ALTER TABLE [dbo].[eBPlayTranDtl] ADD CONSTRAINT [PK_eBPlayTranDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTranDtl01] ON [dbo].[eBPlayTranDtl] ([wBPlayTranRID], [wSeqNo], [wGameSite], [wStatusBPlay], [wCurDateTime]) INCLUDE ([RowID], [wAgentCodeIn], [wAgentPaySettle], [wAirTicketRebate], [wAmount], [wAuthBy], [wCageCodeIn], [wCapital], [wCapitalCurrCode], [wCapitalFxRate], [wCapitalFxRateDiv], [wCapitalTemp], [wCapitalTempRemark], [wCapitalTempSMS], [wCapitalToCompFxRate], [wCapitalToCompFxRateDiv], [wCapitalType], [wCashOut], [wChipCode], [wCommRate], [wCommType], [wCompNo], [wCreditDay], [wCustAmount], [wCustCurrCode], [wCustFxRate], [wCustFxRateDiv], [wCustToCompFxRate], [wCustToCompFxRateDiv], [wCustType], [wDate], [wDiscountRebateRate], [wDrinkRate], [wEndBy], [wExpense], [wExternalAgentCodeName], [wFollowStaff], [wGameSiteTax], [wGunterID], [wGunterLogin], [wGunterPassword], [wMainDailySeqNo], [wOnTableCapitalAmt], [wOpenBalance], [wOpenBalanceRemark], [wPeriodCodeIn], [wPlayType], [wRemark], [wRolling], [wRollTranNo], [wSendAgentSMS], [wSettleCurrCode], [wShift], [wStartBy], [wStatusPlace], [wStatusSMS], [wTableCheckOutAmt], [wTableName], [wUpdBy], [wUpdDt], [wWinLoss]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
