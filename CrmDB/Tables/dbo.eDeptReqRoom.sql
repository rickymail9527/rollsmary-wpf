CREATE TABLE [dbo].[eDeptReqRoom]
(
[RowID] [bigint] NOT NULL,
[wRequestNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRequestDepartment] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHotelRid] [bigint] NOT NULL,
[wRoomRid] [bigint] NOT NULL,
[wBigBedQty] [int] NOT NULL CONSTRAINT [DF__eDeptReqR__wBigB__4B0495B8] DEFAULT ((0)),
[wTwinBedQty] [int] NOT NULL CONSTRAINT [DF__eDeptReqR__wTwin__4BF8B9F1] DEFAULT ((0)),
[wSuiteRoom1Qty] [int] NOT NULL CONSTRAINT [DF__eDeptReqR__wSetR__4CECDE2A] DEFAULT ((0)),
[wDayOfStay] [int] NOT NULL,
[wStartDate] [date] NOT NULL,
[wEndDate] [date] NOT NULL,
[wRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStaffFollowedRid] [bigint] NOT NULL,
[wDeptFollowedCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRespFlag] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptReqR__wResp__4B399FE2] DEFAULT ('Y'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wEventRid] [bigint] NOT NULL CONSTRAINT [DF__eDeptReqR__wEven__426F4FB7] DEFAULT ((0)),
[wIsNewReqRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptReqR__wIsNe__395AE6C9] DEFAULT ('N'),
[wIsCancel] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptReqR__wIsCa__6168D823] DEFAULT ('N'),
[wCancelDt] [datetime2] NULL,
[wTotalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eDeptReqR__wTota__625CFC5C] DEFAULT ((0)),
[wSuiteRoom2Qty] [int] NOT NULL CONSTRAINT [DF__eDeptReqR__wSuit__20C44329] DEFAULT ((0)),
[wSuiteRoom3Qty] [int] NOT NULL CONSTRAINT [DF__eDeptReqR__wSuit__21B86762] DEFAULT ((0)),
[wApplyStaffRid] [bigint] NOT NULL CONSTRAINT [DF__eDeptReqR__wRequ__22AC8B9B] DEFAULT ((0)),
[wApplyDepartment] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eDeptReqRoom_wRequestDept] DEFAULT (''),
[wGUID] [uniqueidentifier] NOT NULL CONSTRAINT [DF__eDeptReqR__wGUID__33D7179D] DEFAULT (newid()),
[wReqStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptReqR__wReqS__6AF2425D] DEFAULT (''),
[wIsExtRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptReqR__wIsEx__6FB6F77A] DEFAULT ('N'),
[wIsTestMode] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptReqR__wIsTe__6B7C5242] DEFAULT ('Y')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eDeptReqRoom] ADD CONSTRAINT [PK__eDeptReq__FFEE745153623CCE] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'要求部門（申請部門，一般是登錄者所有的部門）', 'SCHEMA', N'dbo', 'TABLE', N'eDeptReqRoom', 'COLUMN', N'wApplyDepartment'
GO
EXEC sp_addextendedproperty N'MS_Description', N'要求同事（申請人）', 'SCHEMA', N'dbo', 'TABLE', N'eDeptReqRoom', 'COLUMN', N'wApplyStaffRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'特別事件(mEvent.RowID)', 'SCHEMA', N'dbo', 'TABLE', N'eDeptReqRoom', 'COLUMN', N'wEventRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'記錄修改標識', 'SCHEMA', N'dbo', 'TABLE', N'eDeptReqRoom', 'COLUMN', N'wGUID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否續房', 'SCHEMA', N'dbo', 'TABLE', N'eDeptReqRoom', 'COLUMN', N'wIsExtRoom'
GO
EXEC sp_addextendedproperty N'MS_Description', N'模擬', 'SCHEMA', N'dbo', 'TABLE', N'eDeptReqRoom', 'COLUMN', N'wIsTestMode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'需求狀態', 'SCHEMA', N'dbo', 'TABLE', N'eDeptReqRoom', 'COLUMN', N'wReqStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'需要提供房間的部門', 'SCHEMA', N'dbo', 'TABLE', N'eDeptReqRoom', 'COLUMN', N'wRequestDepartment'
GO
