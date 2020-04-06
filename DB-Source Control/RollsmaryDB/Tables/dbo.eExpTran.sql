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
) ON [PRIMARY]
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
ALTER TABLE [dbo].[eExpTran] ADD CONSTRAINT [PK__eExpTran__0F824689] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran09] ON [dbo].[eExpTran] ([wAgentCodeIn], [wDate], [wExpGroup], [wExpCategory]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran04] ON [dbo].[eExpTran] ([wAgentCodeIn], [wPeriodCodeIn]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran02] ON [dbo].[eExpTran] ([wExpGroup]) INCLUDE ([wAmount], [wCardCodeIn], [wExpType], [wPeriodCodeIn]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran03] ON [dbo].[eExpTran] ([wPeriodCodeIn]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran01] ON [dbo].[eExpTran] ([wPeriodCodeIn]) INCLUDE ([wCurCode]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran08] ON [dbo].[eExpTran] ([wPeriodCodeIn]) INCLUDE ([RowID], [wAgentCodeIn], [wAmount], [wAmountActual_CRM], [wAuthorizer_CRM], [wCageCodeIn], [wCardCodeIn], [wCompNo], [wCurCode], [wCurDateTime], [wCustName], [wDate], [wDeductType], [wExpCategory], [wExpCode], [wExpDesc], [wExpGroup], [wExpLocation], [wExpSite], [wExpSubCode1], [wExpTargetCode], [wExpType], [wExpTypeCode], [wExtUpdBy], [wFxRateHKD], [wIsAdj], [wNight], [wPrice], [wProductCategory], [wProductDetail], [wPrtPage], [wPrtRow], [wRemark], [wRoomBookDt], [wRoomCfmCode], [wRoomCheckInDt], [wRoomDeptDt], [wRoomExpAmt], [wRoomNo], [wShift], [wShopName], [wTotSetAmt], [wTranNo], [wUnit], [wUpdBy], [wUpdDt], [wVoucherDt], [wVoucherNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran06] ON [dbo].[eExpTran] ([wReferId]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran07] ON [dbo].[eExpTran] ([wRequestAgentCodeIn], [wExpGroup], [wExpCategory]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eExpTran05] ON [dbo].[eExpTran] ([wSettleInstantTranNo]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'現階段只有儲 CRM.dbo.eHotelChange.RowID', 'SCHEMA', N'dbo', 'TABLE', N'eExpTran', 'COLUMN', N'wBookingActionRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'同 wReferRid同用途, 不過因為 CRM 係 BIGINT, 要用番同一個DataType', 'SCHEMA', N'dbo', 'TABLE', N'eExpTran', 'COLUMN', N'wBookingRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Rollsmary Booking Status, 記錄射數時, 記錄的狀況', 'SCHEMA', N'dbo', 'TABLE', N'eExpTran', 'COLUMN', N'wBookingStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CRM sync 賭場會員卡卡號過來, 無用', 'SCHEMA', N'dbo', 'TABLE', N'eExpTran', 'COLUMN', N'wCardNo_CRM'
GO
EXEC sp_addextendedproperty N'MS_Description', N'食住行購樂', 'SCHEMA', N'dbo', 'TABLE', N'eExpTran', 'COLUMN', N'wExpCategory'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否CRM的消費按金, 用於先扣起消費, 以免即出時沒扣到此消費金額', 'SCHEMA', N'dbo', 'TABLE', N'eExpTran', 'COLUMN', N'wIsDeposit'
GO
EXEC sp_addextendedproperty N'MS_Description', N'當消費完全確實後, 會取消即按金, 由另一條消費取代按金, 所以當 Y 時, 希望在消費報表中隱藏', 'SCHEMA', N'dbo', 'TABLE', N'eExpTran', 'COLUMN', N'wIsDepositDone'
GO
EXEC sp_addextendedproperty N'MS_Description', N'此按金是否曾顯示於結算的報表中, 例如即出會月結, 如果是, 值是 Y, 消費報表需要顯示', 'SCHEMA', N'dbo', 'TABLE', N'eExpTran', 'COLUMN', N'wIsDepositExposed'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CRM, replace wRefRid Later
睇來因為要同唔同公司夾數, 所以用左 varchar
響 Rollsmary Booking CRM 入面,
呢個Column 永遠係對住 eBooking.RowID', 'SCHEMA', N'dbo', 'TABLE', N'eExpTran', 'COLUMN', N'wReferId'
GO
EXEC sp_addextendedproperty N'MS_Description', N'都係第三方 table 既 RowID
在 Rollsmary CRM 裡, 呢個Column 大部份時間係 eBooking.RowID, 但因為特殊情兄, 
AirTicket & Heli, 係 ePassengerDetails.RowID
Room, 係 eHotelChange.RowID', 'SCHEMA', N'dbo', 'TABLE', N'eExpTran', 'COLUMN', N'wRefRid'
GO
