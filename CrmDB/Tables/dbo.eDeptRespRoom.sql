CREATE TABLE [dbo].[eDeptRespRoom]
(
[RowID] [bigint] NOT NULL,
[wHotelRid] [bigint] NOT NULL,
[wRoomRid] [bigint] NOT NULL,
[wBigBedQty] [int] NOT NULL CONSTRAINT [DF__eDeptResp__wBigB__473404D4] DEFAULT ((0)),
[wTwinBedQty] [int] NOT NULL CONSTRAINT [DF__eDeptResp__wTwin__4828290D] DEFAULT ((0)),
[wSuiteRoom1Qty] [int] NOT NULL CONSTRAINT [DF__eDeptResp__wSetR__491C4D46] DEFAULT ((0)),
[wDayOfStay] [int] NOT NULL,
[wStartDate] [date] NOT NULL,
[wEndDate] [date] NOT NULL,
[wStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRepStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wDeptReqRoomRid] [bigint] NOT NULL CONSTRAINT [DF__eDeptResp__wDept__6BA66F74] DEFAULT ((0)),
[wIsApproved] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptResp__wIsAp__40870745] DEFAULT ('N'),
[wTotalAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eDeptResp__wTota__436373F0] DEFAULT ((0)),
[wDeptStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptResp__wDept__0996C50E] DEFAULT (''),
[wBookingRid] [bigint] NOT NULL CONSTRAINT [DF__eDeptResp__wBook__41661CE5] DEFAULT ((0)),
[wCancelReason] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptResp__wCanc__4536ADC9] DEFAULT (''),
[wSuiteRoom2Qty] [int] NOT NULL CONSTRAINT [DF__eDeptResp__wSuit__1BFF8E0C] DEFAULT ((0)),
[wSuiteRoom3Qty] [int] NOT NULL CONSTRAINT [DF__eDeptResp__wSuit__1CF3B245] DEFAULT ((0)),
[wGUID] [uniqueidentifier] NOT NULL CONSTRAINT [DF__eDeptResp__wGUID__34CB3BD6] DEFAULT (newid()),
[wIsExtRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptResp__wIsEx__70AB1BB3] DEFAULT ('N'),
[wLatestDeptStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptResp__wLate__6C70767B] DEFAULT (''),
[wLatestRepStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptResp__wLate__6D649AB4] DEFAULT ('')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eDeptRespRoom] ADD CONSTRAINT [PK__eDeptRes__FFEE745193BEE201] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [IX_eDeptRespRoom_01] ON [dbo].[eDeptRespRoom] ([wStatus], [wRepStatus], [wDeptStatus]) INCLUDE ([wDeptReqRoomRid], [wEndDate], [wHotelRid], [wStartDate]) ON [CRM_IDX]
GO
EXEC sp_addextendedproperty N'MS_Description', N'酒店訂單eBookingHotel.wBookingRid', 'SCHEMA', N'dbo', 'TABLE', N'eDeptRespRoom', 'COLUMN', N'wBookingRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'記錄修改標識', 'SCHEMA', N'dbo', 'TABLE', N'eDeptRespRoom', 'COLUMN', N'wGUID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'已批核', 'SCHEMA', N'dbo', 'TABLE', N'eDeptRespRoom', 'COLUMN', N'wIsApproved'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否續房', 'SCHEMA', N'dbo', 'TABLE', N'eDeptRespRoom', 'COLUMN', N'wIsExtRoom'
GO
EXEC sp_addextendedproperty N'MS_Description', N'模擬部門狀態', 'SCHEMA', N'dbo', 'TABLE', N'eDeptRespRoom', 'COLUMN', N'wLatestDeptStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'模擬狀態', 'SCHEMA', N'dbo', 'TABLE', N'eDeptRespRoom', 'COLUMN', N'wLatestRepStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'金額', 'SCHEMA', N'dbo', 'TABLE', N'eDeptRespRoom', 'COLUMN', N'wTotalAmount'
GO
