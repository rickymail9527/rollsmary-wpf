CREATE TABLE [dbo].[BlackList]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_BlackList_RowID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_BlackList_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[BlackListName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_BlackListName] DEFAULT (''),
[BlackListTransliterate] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_BlackListTransliterate] DEFAULT (''),
[Nationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_Nationality] DEFAULT (''),
[BirthDate] [date] NULL,
[IDTypeName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_IDTypeName] DEFAULT (''),
[IDNo] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_IDNo] DEFAULT (''),
[BlackListType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_BlackListType] DEFAULT (''),
[BlackListCompNo] [int] NOT NULL CONSTRAINT [DF_BlackList_BlackListCompNo] DEFAULT ((0)),
[ProhibitEndDate] [date] NULL CONSTRAINT [DF_BlackList_ProhibitEndDate] DEFAULT ('2099-12-31'),
[Remark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_Remark] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_RecStatus] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_BlackList_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL,
[RefRID] [bigint] NULL,
[BatchNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[BlackList] ADD CONSTRAINT [PK_BlackList] PRIMARY KEY CLUSTERED  ([RowID])
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入BathchNo', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'BatchNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'出生日期', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'BirthDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N' 場館  1.黑名單類型=''COMP''時要選場館 mCompany.wCompNo  2 .DICJ/GROUP 時  = 0', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'BlackListCompNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單名稱', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'BlackListName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單譯音', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'BlackListTransliterate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單類型 DICJ/COMP/GROUP', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'BlackListType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'證件號碼', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'IDNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'證件類型(Input Text)', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'IDTypeName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'國籍(OPTIONAL可不填) -->mCountry.wCountryCode', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'Nationality'
GO
EXEC sp_addextendedproperty N'MS_Description', N'禁止期限(結束)', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'ProhibitEndDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'狀態 A/T', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'人事系統關聯的RID', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'RefRID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'備註', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'Remark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單, 用於管理黑名單, From OP#33185', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'經手人', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'UpdBy'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新日期', 'SCHEMA', N'dbo', 'TABLE', N'BlackList', 'COLUMN', N'UpdDT'
GO
