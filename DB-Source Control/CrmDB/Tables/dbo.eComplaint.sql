CREATE TABLE [dbo].[eComplaint]
(
[RowID] [bigint] NOT NULL,
[wTranDt] [datetime2] NOT NULL,
[wRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wComplainantName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPersonRid] [bigint] NOT NULL CONSTRAINT [DF_eComplaint_wPersonRid] DEFAULT ((-1)),
[wComplainantNickname] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wComplainantTitle] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wComplainantTel] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wChannel] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReceivedBy] [bigint] NOT NULL CONSTRAINT [DF_eComplaint_wReceiveStaffNo] DEFAULT ((-1)),
[wReceivedDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eComplaint_wReceiveDeptCd] DEFAULT (''),
[wReceivedLocation] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eComplaint_wReceiveLocation] DEFAULT (''),
[wComplainBy] [bigint] NOT NULL CONSTRAINT [DF_eComplaint_wComplainStaffNo] DEFAULT ((-1)),
[wComplainDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table_1_wReceiveDeptCd1] DEFAULT (''),
[wComplainLocation] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table_1_wReceiveLocation1] DEFAULT (''),
[wComplainCompNo] [int] NOT NULL CONSTRAINT [DF_eComplaint_wComplainCompNo] DEFAULT ((-1)),
[wContent] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wComplaintStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wCancelRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eComplaint_wCancelRemark] DEFAULT (''),
[wIntroduction] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eComplain__wIntr__49E6544D] DEFAULT (''),
[wDealDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eComplaint] ADD CONSTRAINT [PK_eComplaint] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'投訴處理時間（第一次狀態轉換，同一狀態UpdDt，此值不變）', 'SCHEMA', N'dbo', 'TABLE', N'eComplaint', 'COLUMN', N'wDealDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'簡介', 'SCHEMA', N'dbo', 'TABLE', N'eComplaint', 'COLUMN', N'wIntroduction'
GO
