CREATE TABLE [dbo].[eBPlayTran]
(
[RowID] [bigint] NOT NULL IDENTITY(20, 1),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wCurD__2FBBA29F] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSPIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustomerRID] [bigint] NULL,
[wCustCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wCust__30AFC6D8] DEFAULT (''),
[wBPlayType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wStat__31A3EB11] DEFAULT ('O'),
[wStatusSMS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wStat__32980F4A] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapital] [numeric] (18, 4) NULL,
[wRolling] [numeric] (18, 4) NULL,
[wWinLoss] [numeric] (18, 4) NULL,
[wStartDate] [date] NULL,
[wEndDate] [date] NULL,
[wLastSeqNo] [int] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wUpdD__338C3383] DEFAULT ([dbo].[fnUTC8Now]()),
[wCountryCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustExtID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wCust__348057BC] DEFAULT (''),
[wCustExtName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wCust__35747BF5] DEFAULT (''),
[wCompCommRate] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wComp__3668A02E] DEFAULT ((0)),
[wCompDrinkRate] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wComp__375CC467] DEFAULT ((0)),
[wCompDiscountRebateRate] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wComp__3850E8A0] DEFAULT ((0)),
[wCapLimit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wCapL__39450CD9] DEFAULT ('N'),
[wGuarantor] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExchangeStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapLimitAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eBPlayTra__wCapL__3A393112] DEFAULT ((0)),
[wForeignType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wForeignCommRate] [numeric] (18, 4) NULL,
[wIsSecretPlay] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wIsSe__3B2D554B] DEFAULT ('N'),
[wIsMaxIOU] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wIsMa__3C217984] DEFAULT ('N'),
[wStoreLocal] [numeric] (18, 4) NULL,
[wLocalFxRate] [numeric] (12, 6) NULL,
[wLocalFxRateDiff] [numeric] (12, 6) NULL,
[wMaxIOUHoldAmt] [numeric] (18, 4) NULL,
[wIsStoreLocal] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wIsSt__3D159DBD] DEFAULT ('N'),
[wTelbSessionID] [varchar] (35) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelebetRid] [bigint] NULL,
[wTelebetSessionID] [bigint] NULL,
[wExchangeCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBPlayTran_wExChangeCurrCode] DEFAULT ('HKD'),
[wIOURtnDigit] [int] NOT NULL CONSTRAINT [DF_eBPlayTran_wIOURtnDigit] DEFAULT ('-2'),
[wRollSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wIOUS__5A9D75B1] DEFAULT (''),
[wIsDiffRate] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBPlayTran_wIsDiffRate] DEFAULT ('N'),
[wRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBPlayTran_wRateType] DEFAULT ('D'),
[wSourceCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBPlayTran_wSourceCurrCode] DEFAULT ('HKD'),
[wRewardCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBPlayTran_wRewardCommRate] DEFAULT ('0'),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBPlayTran_wGuid] DEFAULT ('')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treBPlayTranLog] ON [dbo].[eBPlayTran]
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
ALTER TABLE [dbo].[eBPlayTran] ADD CONSTRAINT [PK_eBPlayTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTran02] ON [dbo].[eBPlayTran] ([wAgentCodeIn], [wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTran03] ON [dbo].[eBPlayTran] ([wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eBPlayTran01] ON [dbo].[eBPlayTran] ([wTelbSessionID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
