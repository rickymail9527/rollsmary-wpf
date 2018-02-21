CREATE TABLE [dbo].[eBookingRoom] (
    [RowID]                  BIGINT          NOT NULL,
    [wHotelBookingRid]       BIGINT          NOT NULL,
    [wRequestRid]            BIGINT          NOT NULL,
    [wHotelRid]              BIGINT          NOT NULL,
    [wHotelRoomRid]          BIGINT          NOT NULL,
    [wCounterRid]            BIGINT          NOT NULL,
    [wTravelAgencyRid]       BIGINT          NOT NULL,
    [wOrderNo]               NVARCHAR (60)   NOT NULL,
    [wBedType]               VARCHAR (30)    NOT NULL,
    [wStartDate]             DATE            NOT NULL,
    [wEndtDate]              DATE            NOT NULL,
    [wDayOfStay]             INT             NOT NULL,
    [wPaymentMethod]         VARCHAR (30)    NOT NULL,
    [wReceiptNo]             NVARCHAR (50)   NOT NULL,
    [wVoucherNo]             VARCHAR (40)    NOT NULL,
    [wConfirmationNo]        NVARCHAR (40)   NOT NULL,
    [wCashReceiptNo]         NVARCHAR (40)   NOT NULL,
    [wCashTransferReceiptNo] VARCHAR (40)    NOT NULL,
    [wGetKeyMethod]          VARCHAR (30)    NOT NULL,
    [wCurrCode]              CHAR (3)        NOT NULL,
    [wUseMemberCard]         CHAR (1)        CONSTRAINT [DF_eBookingHotel_wUseMemberCard] DEFAULT ('N') NOT NULL,
    [wIncludeBreakfast]      CHAR (1)        CONSTRAINT [DF_eBookingHotel_wIncludeBreakfast] DEFAULT ('N') NOT NULL,
    [wUseExtraAllotment]     CHAR (1)        CONSTRAINT [DF_eBookingHotel_wUseExtraAlloment] DEFAULT ('N') NOT NULL,
    [wUseUpAllotment]        CHAR (1)        CONSTRAINT [DF_eBookingHotel_wUseUpAllotment] DEFAULT ('N') NOT NULL,
    [wTotalAmount]           NUMERIC (18, 4) CONSTRAINT [DF_eBookingHotel_wTotalAmount] DEFAULT ((0)) NOT NULL,
    [wAdditionalFee]         NUMERIC (18, 4) CONSTRAINT [DF_eBookingHotel_wAdjustment] DEFAULT ((0)) NOT NULL,
    [wActualTotalAmount]     NUMERIC (18, 4) NOT NULL,
    [wTotalCost]             NUMERIC (18, 4) NOT NULL,
    [wRoomNo]                NVARCHAR (20)   CONSTRAINT [DF_eBookingHotel_wRoomNo] DEFAULT ('') NOT NULL,
    [wGetKeyPasscode]        VARCHAR (10)    CONSTRAINT [DF_eBookingHotel_wGetKeyPasscode] DEFAULT ('') NOT NULL,
    [wHasStaffGetKey]        CHAR (1)        CONSTRAINT [DF_eBookingHotel_wHasStaffGetKey] DEFAULT ('N') NOT NULL,
    [wHasClientGetKey]       CHAR (1)        CONSTRAINT [DF_eBookingHotel_wHasClientGetKey] DEFAULT ('N') NOT NULL,
    [wReGetKeyDate]          DATE            NULL,
    [wSmsCount]              INT             NOT NULL,
    [wIsConsigned]           CHAR (1)        CONSTRAINT [DF_eBookingHotel_wIsConsigned] DEFAULT ('N') NOT NULL,
    [wSameFloor]             CHAR (1)        CONSTRAINT [DF_eBookingHotel_wSameFloor] DEFAULT ('N') NOT NULL,
    [wRoomExpenseState]      VARCHAR (30)    NOT NULL,
    [wCallCustomer]          CHAR (1)        CONSTRAINT [DF_eBookingHotel_wCallCustomer] DEFAULT ('N') NOT NULL,
    [wQuickCollectKey]       CHAR (1)        CONSTRAINT [DF_eBookingHotel_wQuickCollectKey] DEFAULT ('N') NOT NULL,
    [wIsCleaning]            CHAR (1)        CONSTRAINT [DF_eBookingHotel_wIsCleaning] DEFAULT ('N') NOT NULL,
    [wWarmReminderSMS]       CHAR (1)        CONSTRAINT [DF_eBookingHotel_wWarmReminderSMS] DEFAULT ('N') NOT NULL,
    [wNoteRemark]            CHAR (1)        CONSTRAINT [DF_eBookingHotel_wNoteRemarks] DEFAULT ('N') NOT NULL,
    [wIsConnectedRoom]       CHAR (1)        CONSTRAINT [DF_eBookingHotel_wIsConnectedRoom] DEFAULT ('N') NOT NULL,
    [wRemark]                NVARCHAR (500)  CONSTRAINT [DF_eBookingHotel_wRemark] DEFAULT ('') NOT NULL,
    [wCrtDt]                 DATETIME2 (7)   NOT NULL,
    [wCrtBy]                 BIGINT          NOT NULL,
    [wUpdDt]                 DATETIME2 (7)   NOT NULL,
    [wUpdBy]                 BIGINT          NOT NULL,
    [wAllotmentGroupRid]     BIGINT          NOT NULL,
    [wRoomSMSSent]           CHAR (1)        CONSTRAINT [DF__eBookingR__wRoom__wRoomSMSSent] DEFAULT ('N') NOT NULL,
    [wDisplayAgencyHotel]    CHAR (1)        CONSTRAINT [DF__eBookingR__wDisplayAgencyHotel] DEFAULT ('N') NOT NULL,
    [wUseAgencyAllotment]    CHAR (1)        CONSTRAINT [DF__eBookingR__wUseAgencyAllotment] DEFAULT ('N') NOT NULL,
    [wCancelDebitDt]         DATETIME2 (7)   NULL,
    [wCancelReasonCd]        VARCHAR (30)    NULL,
    [wCancelBy]              BIGINT          NULL,
    [wCancelDt]              DATETIME2 (7)   NULL,
    [wStatus]                CHAR (1)        CONSTRAINT [DF__eBookingR__wStatus] DEFAULT ('A') NOT NULL,
    [wSeqNo]                 INT             CONSTRAINT [DF_eBookingRoom_wSeqNo] DEFAULT ((1)) NOT NULL,
    [wReqCounterRid]         BIGINT          CONSTRAINT [DF_eBookingRoom_wReqCounterRid_1] DEFAULT ((-1)) NOT NULL,
    [wAsstBooker]            NVARCHAR (50)   CONSTRAINT [DF_eBookingRoom_wAsstBooker_1] DEFAULT ('') NOT NULL,
    [wAssBookerTel]          VARCHAR (100)   CONSTRAINT [DF_eBookingRoom_wAssBookerTel_1] DEFAULT ('') NOT NULL,
    [wReqDepartment]         VARCHAR (30)    CONSTRAINT [DF_eBookingRoom_wReqDepartment_1] DEFAULT ('') NOT NULL,
    [wReqUserRid]            BIGINT          CONSTRAINT [DF_eBookingRoom_wReqUserRid_1] DEFAULT ((-1)) NOT NULL,
    [wApprovalAgentCodeIn]   VARCHAR (14)    CONSTRAINT [DF_eBookingRoom_wApprovalAgentCodeIn] DEFAULT ('') NOT NULL,
    [wBookingStatus]         VARCHAR (5)     CONSTRAINT [DF_mLookUp_wBookingStatus] DEFAULT ('P') NOT NULL,
    [wOtherReason]           NVARCHAR (200)  CONSTRAINT [DF_eBookingRoom_wOtherReason_1] DEFAULT ('') NOT NULL,
    [wTravelPkgRid]          BIGINT          CONSTRAINT [DF_eBookingRoom_wTravelPkgRid] DEFAULT ((-1)) NOT NULL,
    [wEventCodeRid]          BIGINT          CONSTRAINT [DF_eBookingRoom_wEventCodeRid_1] DEFAULT ((-1)) NOT NULL,
    [wAsstBookerEmail]       NVARCHAR (50)   CONSTRAINT [DF_eBookingRoom_wAsstBookerEmail] DEFAULT ('') NOT NULL,
    [wDeptFollwedCd]         VARCHAR (30)    CONSTRAINT [DF_eBookingRoom_wDeptFollwedCd] DEFAULT ('') NOT NULL,
    [wStaffFollwedRid]       BIGINT          CONSTRAINT [DF_eBookingRoom_wStaffFollwedRid] DEFAULT ((-1)) NOT NULL,
    [wStaffTelephone]        VARCHAR (100)   CONSTRAINT [DF_eBookingRoom_wStaffTelephone] DEFAULT ('') NOT NULL,
    [wOwnerAuthTelephone]    VARCHAR (100)   CONSTRAINT [DF_eBookingRoom_wOwnerAuthTelephone] DEFAULT ('') NOT NULL,
    [wDebitCounterRid]       BIGINT          CONSTRAINT [DF_eBookingRoom_wDebitCounterRid] DEFAULT ((-1)) NOT NULL,
    [wUnqualifiedRid]        BIGINT          CONSTRAINT [DF_eBookingRoom_wUnqualifiedRid] DEFAULT ((0)) NOT NULL,
    [wBookingRid]            BIGINT          CONSTRAINT [DF_eBookingRoom_wBookingRid] DEFAULT ((0)) NOT NULL,
    [wCheckoutRemarks]       NVARCHAR (500)  NULL,
    [wUseTravelPkg]          CHAR (1)        DEFAULT ('N') NULL,
    CONSTRAINT [PK_eBookingRoom] PRIMARY KEY CLUSTERED ([RowID] ASC)
);
























GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO
CREATE NONCLUSTERED INDEX [PI_eBookingRoom_01]
    ON [dbo].[eBookingRoom]([wHotelBookingRid] ASC, [wStatus] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eBookingRoom_03]
    ON [dbo].[eBookingRoom]([wOrderNo] ASC, [wStatus] ASC, [wStartDate] ASC, [wEndtDate] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eBookingRoom_02]
    ON [dbo].[eBookingRoom]([wRoomNo] ASC, [wStatus] ASC, [wStartDate] ASC, [wEndtDate] ASC);


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'是否選擇旅遊套票', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eBookingRoom', @level2type = N'COLUMN', @level2name = N'wUseTravelPkg';


GO
CREATE NONCLUSTERED INDEX [PI_eBookingRoom_05]
    ON [dbo].[eBookingRoom]([wStatus] ASC, [wBookingRid] ASC)
    INCLUDE([RowID], [wBookingStatus], [wEndtDate], [wStartDate]);


GO
CREATE NONCLUSTERED INDEX [PI_eBookingRoom_04]
    ON [dbo].[eBookingRoom]([wStatus] ASC, [wEndtDate] ASC, [wBookingStatus] ASC)
    INCLUDE([RowID], [wBookingRid], [wStartDate]);

