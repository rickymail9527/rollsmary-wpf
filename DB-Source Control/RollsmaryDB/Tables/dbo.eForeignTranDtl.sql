CREATE TABLE [dbo].[eForeignTranDtl]
(
[RowID] [bigint] NOT NULL,
[wForeignTranRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF__eForeignT__wSeqN__475C8B58] DEFAULT ((0)),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eForeignT__wCurD__5B196B42] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGunterID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGameSite] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGameSiteTax] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wGame__4850AF91] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCommType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCommRate] [numeric] (18, 4) NOT NULL,
[wDrinkRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wDrin__4944D3CA] DEFAULT ((0)),
[wDiscountRebateRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wDisc__4A38F803] DEFAULT ((0)),
[wTableName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eForeignT__wTabl__4B2D1C3C] DEFAULT (''),
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatusPlace] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eForeignT__wStat__3CC22EB0] DEFAULT (''),
[wStatusForeign] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eForeignT__wStat__4D1564AE] DEFAULT (''),
[wStatusSMS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eForeignT__wStat__342CE8AF] DEFAULT ('0'),
[wCapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapital] [numeric] (18, 4) NOT NULL,
[wCapitalTypeTemp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eForeignTranDtl_wCapitalTypeTemp] DEFAULT (''),
[wCapitalTemp] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wCapi__4EFDAD20] DEFAULT ((0)),
[wCapitalTempSMS] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wCapi__4FF1D159] DEFAULT ((0)),
[wCapitalCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eForeignT__wCapi__50E5F592] DEFAULT ((1)),
[wCapitalFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eForeignT__wCapi__51DA19CB] DEFAULT ((0)),
[wDateFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_eForeignTranDtl_wDateFxRate] DEFAULT ((1)),
[wDateFxRateDiv] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_eForeignTranDtl_wDateFxRateDiv] DEFAULT ((1)),
[wCustAmount] [numeric] (18, 4) NULL,
[wCustCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eForeignT__wCust__35210CE8] DEFAULT (''),
[wCustFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eForeignT__wCust__53C2623D] DEFAULT ((1)),
[wCustFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eForeignT__wCust__54B68676] DEFAULT ((0)),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wAmou__55AAAAAF] DEFAULT ((0)),
[wCapitalToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eForeignT__wCapi__569ECEE8] DEFAULT ((1)),
[wCapitalToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eForeignT__wCapi__5792F321] DEFAULT ((1)),
[wCustToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eForeignT__wCust__5887175A] DEFAULT ((1)),
[wCustToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eForeignT__wCust__597B3B93] DEFAULT ((1)),
[wRolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wRoll__5A6F5FCC] DEFAULT ((0)),
[wWinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wWinL__5B638405] DEFAULT ((0)),
[wSendAgentSMS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eForeignT__wSend__3F9E9B5B] DEFAULT ('N'),
[wOpenBalance] [numeric] (18, 4) NULL CONSTRAINT [DF__eForeignT__wOpen__5D4BCC77] DEFAULT ((0)),
[wOpenBalanceRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eForeignT__wOpen__5E3FF0B0] DEFAULT (''),
[wStartBy] [bigint] NULL,
[wEndBy] [bigint] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eForeignT__wUpdD__5C0D8F7B] DEFAULT ([dbo].[fnUTC8Now]()),
[wGunterLogin] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eForeignT__wGunt__305C57CB] DEFAULT (''),
[wGunterPassword] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eForeignT__wGunt__31507C04] DEFAULT (''),
[wExternalAgentCodeName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eForeignT__wExte__611C5D5B] DEFAULT (''),
[wFollowStaff] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eForeignT__wFoll__62108194] DEFAULT (''),
[wCapitalTempRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eForeignT__wCapi__6304A5CD] DEFAULT (''),
[wMainDailySeqNo] [int] NULL CONSTRAINT [DF__eForeignT__wMain__63F8CA06] DEFAULT ((0)),
[wOnTableCapitalAmt] [numeric] (18, 4) NULL,
[wExpense] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wExpe__64ECEE3F] DEFAULT ((0)),
[wCashOut] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wCash__65E11278] DEFAULT ((0)),
[wCreditDay] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wCred__66D536B1] DEFAULT ((0)),
[wAirTicketRebate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wAirT__67C95AEA] DEFAULT ((0)),
[wInDateTime] [datetime2] NULL CONSTRAINT [DF__eForeignT__wInDa__68BD7F23] DEFAULT (NULL),
[wOutDateTime] [datetime2] NULL CONSTRAINT [DF__eForeignT__wOutD__69B1A35C] DEFAULT (NULL),
[wAuthBy] [bigint] NULL,
[wPoint] [numeric] (18, 4) NULL,
[wFollowStaffTel] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__eForeignT__wFoll__1E87C053] DEFAULT (''),
[wCapitalThisGame] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wCapi__1F7BE48C] DEFAULT ((0)),
[wCreditExpireDate] [datetime2] NULL,
[wQuickRepayDay] [int] NOT NULL CONSTRAINT [DF_eForeignTranDtl_wQuickRepayDay] DEFAULT ((0)),
[wQuickRepayExpireDate] [datetime2] NULL,
[wQuickRepayCommRebateRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranDtl_wQuickRepayCommRebateRate] DEFAULT ((0)),
[wForeignCashRollQuickRepayRebateRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranDtl_wForeignCashRollQuickRepayRebateRate] DEFAULT ((0)),
[wGambleTableDownAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranDtl_wGambleTableDownAmt] DEFAULT ((0)),
[wGambleTableUpAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranDtl_wGambleTableUpAmt] DEFAULT ((0)),
[wCapitalTmpStr] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eForeignTranDtl_wCapitalTmpSMSStr] DEFAULT (''),
[wIsTourFinish] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eForeignTranDtl_wIsTour] DEFAULT ('N')
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treForeignTranDtlLog] ON [dbo].[eForeignTranDtl]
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
ALTER TABLE [dbo].[eForeignTranDtl] ADD CONSTRAINT [PK_eForeignTranDtl] PRIMARY KEY CLUSTERED ([RowID])
GO
