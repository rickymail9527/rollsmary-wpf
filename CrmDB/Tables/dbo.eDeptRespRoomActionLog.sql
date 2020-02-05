CREATE TABLE [dbo].[eDeptRespRoomActionLog]
(
[RowID] [bigint] NOT NULL,
[wDeptReqRoomRid] [bigint] NOT NULL,
[wDeptRespRoomRid] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wGUID] [uniqueidentifier] NOT NULL,
[wHotelRid] [bigint] NOT NULL,
[wRoomRid] [bigint] NOT NULL,
[wBigBedQty] [int] NOT NULL,
[wTwinBedQty] [int] NOT NULL,
[wSuiteRoom1Qty] [int] NOT NULL,
[wSuiteRoom2Qty] [int] NOT NULL,
[wSuiteRoom3Qty] [int] NOT NULL,
[wDayOfStay] [int] NOT NULL,
[wStartDate] [date] NOT NULL,
[wEndDate] [date] NOT NULL,
[wIsApproved] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTotalAmount] [numeric] (18, 4) NOT NULL,
[wRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCancelReason] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDeptStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRepStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wRecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsExtRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptResp__wIsEx__719F3FEC] DEFAULT ('N')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eDeptRespRoomActionLog] ADD CONSTRAINT [PK__eDeptRes__FFEE74514DF1E016] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
