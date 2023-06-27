CREATE TABLE [dbo].[eExpTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eExpTran__wCompN__10766AC2] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eExpTran__wCageC__116A8EFB] DEFAULT (''),
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wTranN__705EA0EB] DEFAULT (''),
[wDate] [date] NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__eExpTran__wCurDa__4BD727B2] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wShift__1446FBA6] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wAgent__153B1FDF] DEFAULT (''),
[wAgentCodeIn_Auth] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eExpTran_wAgentCodeIn_Auth] DEFAULT (''),
[wCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wCard__0BFD6516] DEFAULT (''),
[wCustName] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wCustN__162F4418] DEFAULT (''),
[wRequestAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wShopName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpTypeCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpTargetCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wExpCo__17236851] DEFAULT (''),
[wExpSubCode1] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wExpSu__18178C8A] DEFAULT (''),
[wCurCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wCurCo__190BB0C3] DEFAULT (''),
[wRoomNo] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wRoomN__1AF3F935] DEFAULT (''),
[wRoomCfmCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wRoomC__1BE81D6E] DEFAULT (''),
[wRoomBookDt] [datetime2] NULL,
[wRoomCheckInDt] [datetime2] NULL,
[wRoomDeptDt] [datetime2] NULL,
[wNight] [int] NULL CONSTRAINT [DF_eExpTran_wNight] DEFAULT ((0)),
[wUnit] [int] NULL CONSTRAINT [DF__eExpTran__wUnit__1CDC41A7] DEFAULT ((0)),
[wPrice] [numeric] (18, 4) NULL CONSTRAINT [DF__eExpTran__wPrice__1DD065E0] DEFAULT ((0)),
[wRoomExpAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eExpTran__wRoomE__1EC48A19] DEFAULT ((0)),
[wAmount] [numeric] (18, 4) NULL CONSTRAINT [DF__eExpTran__wAmoun__1FB8AE52] DEFAULT ((0)),
[wExpLocation] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wExpLo__20ACD28B] DEFAULT (''),
[wVoucherNo] [nvarchar] (400) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eExpTran_wVoucherNo] DEFAULT (''),
[wVoucherDt] [datetime2] NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wRemar__22951AFD] DEFAULT (''),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wPerio__23893F36] DEFAULT (''),
[wExpType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wExpT__1B3FA8A6] DEFAULT (''),
[wExpGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wExpG__1C33CCDF] DEFAULT (''),
[wDeductType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wDedu__1D27F118] DEFAULT (''),
[wPrtPage] [int] NULL CONSTRAINT [DF__eExpTran__wPrtPa__49CEE3AF] DEFAULT ((0)),
[wPrtRow] [int] NULL CONSTRAINT [DF__eExpTran__wPrtRo__4AC307E8] DEFAULT ((0)),
[wTotSetAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__tmp_ms_xx__wTotS__20045DC3] DEFAULT ((0)),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eExpTran__wUpdDt__4CCB4BEB] DEFAULT ([dbo].[fnUTC8Now]()),
[wRefRid] [bigint] NULL,
[wReferId] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpSite] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wReferUpdBy] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eExpTran__wRefer__68F2894D] DEFAULT (''),
[wEliteCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsAdj] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eExpTran__wIsAdj__69E6AD86] DEFAULT ('N'),
[wForeignTranRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRateHKD] [numeric] (12, 6) NULL,
[wFxRateRMB] [numeric] (12, 6) NULL,
[wExpDesc] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExtUpdBy] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wInvoiceDateTime_CRM] [datetime2] NULL,
[wAmountActual_CRM] [numeric] (18, 4) NULL,
[wCardNo_CRM] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAuthorizer_CRM] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpCategory] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eExpTran_wExpCategory] DEFAULT (''),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eExpTran__wGuid__1CABFB87] DEFAULT (''),
[wIsDeposit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eExpTran_wIsDeposit] DEFAULT ('N'),
[wIsDepositDone] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eExpTran_wIsDepositDone] DEFAULT ('N'),
[wProductCategory] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eExpTran__wProdu__4A696FED] DEFAULT (''),
[wProductDetail] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eExpTran__wProdu__4B5D9426] DEFAULT (''),
[wBookingRid] [bigint] NOT NULL CONSTRAINT [DF_eExpTran_wBookingDtlRid] DEFAULT ((-1)),
[wBookingActionRid] [bigint] NOT NULL CONSTRAINT [DF_eExpTran_wBookingActionRid] DEFAULT ((-1)),
[wIsDepositExposed] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eExpTran_wIsDepositExposed] DEFAULT ('N'),
[wBookingStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eExpTran_wBookingStatus] DEFAULT ('')
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treExpTranLog] ON [dbo].[eExpTran]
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
        	SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[eExpTran] ADD CONSTRAINT [PK__eExpTran__0F824689] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran09] ON [dbo].[eExpTran] ([wAgentCodeIn], [wDate], [wExpGroup], [wExpCategory])
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran04] ON [dbo].[eExpTran] ([wAgentCodeIn], [wPeriodCodeIn])
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran02] ON [dbo].[eExpTran] ([wExpGroup]) INCLUDE ([wAmount], [wCardCodeIn], [wExpType], [wPeriodCodeIn])
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran03] ON [dbo].[eExpTran] ([wPeriodCodeIn])
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran08] ON [dbo].[eExpTran] ([wPeriodCodeIn]) INCLUDE ([RowID], [wAgentCodeIn], [wAmount], [wAmountActual_CRM], [wAuthorizer_CRM], [wCageCodeIn], [wCardCodeIn], [wCompNo], [wCurCode], [wCurDateTime], [wCustName], [wDate], [wDeductType], [wExpCategory], [wExpCode], [wExpDesc], [wExpGroup], [wExpLocation], [wExpSite], [wExpSubCode1], [wExpTargetCode], [wExpType], [wExpTypeCode], [wExtUpdBy], [wFxRateHKD], [wIsAdj], [wNight], [wPrice], [wProductCategory], [wProductDetail], [wPrtPage], [wPrtRow], [wRemark], [wRoomBookDt], [wRoomCfmCode], [wRoomCheckInDt], [wRoomDeptDt], [wRoomExpAmt], [wRoomNo], [wShift], [wShopName], [wTotSetAmt], [wTranNo], [wUnit], [wUpdBy], [wUpdDt], [wVoucherDt], [wVoucherNo])
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran01] ON [dbo].[eExpTran] ([wPeriodCodeIn]) INCLUDE ([wCurCode])
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran06] ON [dbo].[eExpTran] ([wReferId])
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran07] ON [dbo].[eExpTran] ([wRequestAgentCodeIn], [wExpGroup], [wExpCategory])
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran05] ON [dbo].[eExpTran] ([wSettleInstantTranNo])
GO
