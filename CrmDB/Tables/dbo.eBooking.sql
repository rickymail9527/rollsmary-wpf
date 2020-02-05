CREATE TABLE [dbo].[eBooking]
(
[RowID] [bigint] NOT NULL,
[wBookingType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[GUID] [uniqueidentifier] NOT NULL,
[wReqCounterRid] [bigint] NOT NULL,
[wDebitCounterRid] [bigint] NOT NULL,
[wReqAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDebitAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReqCustomerRid] [bigint] NOT NULL,
[wDebitCustomerRid] [bigint] NOT NULL,
[wReqDepartment] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReqUserRid] [bigint] NOT NULL,
[wAsstBooker] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAssBookerTel] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wApprovalAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDebitDt] [datetime2] NOT NULL,
[wExpDt] [datetime2] NOT NULL,
[wCancelDebitDt] [datetime2] NULL,
[wCancelReasonCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCancelBy] [bigint] NULL,
[wCancelDt] [datetime2] NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wTravePkgRid] [bigint] NOT NULL CONSTRAINT [DF__eBooking__wTrave__0FC23DAB] DEFAULT ((0)),
[wEventCodeRid] [bigint] NOT NULL,
[wAsstBookerEmail] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBooking_wAsstBookerEmail] DEFAULT (''),
[wDeptFollwedCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBooking_wDeptFollwedCd] DEFAULT (''),
[wStaffFollwedRid] [bigint] NOT NULL CONSTRAINT [DF_eBooking_wStaffFollwedRid] DEFAULT ((-1)),
[wStaffTelephone] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBooking_wStaffTelephone] DEFAULT (''),
[wOwnerAuthTelephone] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBooking_wOwnerAuthTelephone] DEFAULT (''),
[wOtherReason] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBooking_wOtherReason] DEFAULT (''),
[wDepositAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBooking_wDepositAmt] DEFAULT ((0)),
[wGiftReasonCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBooking_wGiftReasonCd] DEFAULT (''),
[wUseTravelPkg] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBooking__wUseTr__46DEFF19] DEFAULT ('N'),
[wHasDeposit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBooking__wHasDe__2BF5FEB3] DEFAULT ('N'),
[wDepositDebitDt] [datetime2] NOT NULL,
[wBookingStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBooking__wBooki__0EBAA187] DEFAULT (''),
[wCoordinator] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBooking__wCoord__30DAAF61] DEFAULT (''),
[wUser] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBooking__wUser__31CED39A] DEFAULT (''),
[wIsUser] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBooking__wIsUse__32C2F7D3] DEFAULT ('N'),
[wProgramCentreRid] [bigint] NOT NULL CONSTRAINT [DF__eBooking__wProgr__36D37FD9] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBooking] ADD CONSTRAINT [PK_eBooking] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBooking_04] ON [dbo].[eBooking] ([wDebitCounterRid]) INCLUDE ([RowID], [wDebitAgentCodeIn], [wReqAgentCodeIn]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBooking_01] ON [dbo].[eBooking] ([wDebitDt]) ON [CRM_IDX]
GO
CREATE NONCLUSTERED INDEX [PI_eBooking_02] ON [dbo].[eBooking] ([wDebitDt]) INCLUDE ([RowID], [wDebitAgentCodeIn], [wDebitCounterRid]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBooking_03] ON [dbo].[eBooking] ([wReqAgentCodeIn]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBooking_05] ON [dbo].[eBooking] ([wTravePkgRid]) INCLUDE ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'按金日期', 'SCHEMA', N'dbo', 'TABLE', N'eBooking', 'COLUMN', N'wDepositDebitDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否set過按金', 'SCHEMA', N'dbo', 'TABLE', N'eBooking', 'COLUMN', N'wHasDeposit'
GO
EXEC sp_addextendedproperty N'MS_Description', N'SUNERP.dbo.ProgramCentre.RowID', 'SCHEMA', N'dbo', 'TABLE', N'eBooking', 'COLUMN', N'wProgramCentreRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否選擇旅遊套票', 'SCHEMA', N'dbo', 'TABLE', N'eBooking', 'COLUMN', N'wUseTravelPkg'
GO
