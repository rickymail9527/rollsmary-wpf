CREATE TABLE [dbo].[eForeignTranDtl]
(
[RowID] [bigint] NOT NULL,
[wForeignTranRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF__RG_Recove__wSeqN__462C68B0] DEFAULT ((0)),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__RG_Recove__wCurD__47208CE9] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGunterID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGameSite] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGameSiteTax] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wGame__4814B122] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCommType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCommRate] [numeric] (18, 4) NOT NULL,
[wDrinkRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wDrin__4908D55B] DEFAULT ((0)),
[wDiscountRebateRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wDisc__49FCF994] DEFAULT ((0)),
[wTableName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__RG_Recove__wTabl__4AF11DCD] DEFAULT (''),
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatusPlace] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__RG_Recove__wStat__4BE54206] DEFAULT (''),
[wStatusForeign] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__RG_Recove__wStat__4CD9663F] DEFAULT (''),
[wStatusSMS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__RG_Recove__wStat__4DCD8A78] DEFAULT ('0'),
[wCapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapital] [numeric] (18, 4) NOT NULL,
[wCapitalTypeTemp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__RG_Recove__wCapi__4EC1AEB1] DEFAULT (''),
[wCapitalTemp] [numeric] (18, 4) NULL CONSTRAINT [DF__RG_Recove__wCapi__4FB5D2EA] DEFAULT ((0)),
[wCapitalTempSMS] [numeric] (18, 4) NULL CONSTRAINT [DF__RG_Recove__wCapi__50A9F723] DEFAULT ((0)),
[wCapitalCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__RG_Recove__wCapi__519E1B5C] DEFAULT ((1)),
[wCapitalFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__RG_Recove__wCapi__52923F95] DEFAULT ((0)),
[wDateFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__RG_Recove__wDate__538663CE] DEFAULT ((1)),
[wDateFxRateDiv] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__RG_Recove__wDate__547A8807] DEFAULT ((1)),
[wCustAmount] [numeric] (18, 4) NULL,
[wCustCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__RG_Recove__wCust__556EAC40] DEFAULT (''),
[wCustFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__RG_Recove__wCust__5662D079] DEFAULT ((1)),
[wCustFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__RG_Recove__wCust__5756F4B2] DEFAULT ((0)),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wAmou__584B18EB] DEFAULT ((0)),
[wCapitalToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__RG_Recove__wCapi__593F3D24] DEFAULT ((1)),
[wCapitalToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__RG_Recove__wCapi__5A33615D] DEFAULT ((1)),
[wCustToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__RG_Recove__wCust__5B278596] DEFAULT ((1)),
[wCustToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__RG_Recove__wCust__5C1BA9CF] DEFAULT ((1)),
[wRolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wRoll__5D0FCE08] DEFAULT ((0)),
[wWinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wWinL__5E03F241] DEFAULT ((0)),
[wSendAgentSMS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__RG_Recove__wSend__5EF8167A] DEFAULT ('N'),
[wOpenBalance] [numeric] (18, 4) NULL CONSTRAINT [DF__RG_Recove__wOpen__5FEC3AB3] DEFAULT ((0)),
[wOpenBalanceRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__RG_Recove__wOpen__60E05EEC] DEFAULT (''),
[wStartBy] [bigint] NULL,
[wEndBy] [bigint] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__RG_Recove__wUpdD__61D48325] DEFAULT ([dbo].[fnUTC8Now]()),
[wGunterLogin] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__RG_Recove__wGunt__62C8A75E] DEFAULT (''),
[wGunterPassword] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__RG_Recove__wGunt__63BCCB97] DEFAULT (''),
[wExternalAgentCodeName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__RG_Recove__wExte__64B0EFD0] DEFAULT (''),
[wFollowStaff] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__RG_Recove__wFoll__65A51409] DEFAULT (''),
[wCapitalTempRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__RG_Recove__wCapi__66993842] DEFAULT (''),
[wMainDailySeqNo] [int] NULL CONSTRAINT [DF__RG_Recove__wMain__678D5C7B] DEFAULT ((0)),
[wOnTableCapitalAmt] [numeric] (18, 4) NULL,
[wExpense] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wExpe__688180B4] DEFAULT ((0)),
[wCashOut] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wCash__6975A4ED] DEFAULT ((0)),
[wCreditDay] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wCred__6A69C926] DEFAULT ((0)),
[wAirTicketRebate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wAirT__6B5DED5F] DEFAULT ((0)),
[wInDateTime] [datetime2] NULL CONSTRAINT [DF__RG_Recove__wInDa__6C521198] DEFAULT (NULL),
[wOutDateTime] [datetime2] NULL CONSTRAINT [DF__RG_Recove__wOutD__6D4635D1] DEFAULT (NULL),
[wAuthBy] [bigint] NULL,
[wPoint] [numeric] (18, 4) NULL,
[wFollowStaffTel] [varchar] (26) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__RG_Recove__wFoll__6E3A5A0A] DEFAULT (''),
[wCapitalThisGame] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wCapi__6F2E7E43] DEFAULT ((0)),
[wCreditExpireDate] [datetime2] NULL,
[wQuickRepayDay] [int] NOT NULL CONSTRAINT [DF__RG_Recove__wQuic__7022A27C] DEFAULT ((0)),
[wQuickRepayExpireDate] [datetime2] NULL,
[wQuickRepayCommRebateRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wQuic__7116C6B5] DEFAULT ((0)),
[wForeignCashRollQuickRepayRebateRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__RG_Recove__wFore__720AEAEE] DEFAULT ((0)),
[wGambleTableDownAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranDtl_wGambleTableDownAmt] DEFAULT ((0)),
[wGambleTableUpAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eForeignTranDtl_wGambleTableUpAmt] DEFAULT ((0)),
[wCapitalTmpStr] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eForeignTranDtl_wCapitalTmpSMSStr] DEFAULT (''),
[wIsTourFinish] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eForeignTranDtl_wIsTour] DEFAULT ('N')
) ON [OLTP_DFG]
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
ALTER TABLE [dbo].[eForeignTranDtl] ADD CONSTRAINT [PK_eForeignTranDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
