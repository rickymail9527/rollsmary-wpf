CREATE TABLE [dbo].[SunpplFuncEnquiryMapping]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[OperateName] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PageName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FunctionCode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ActionType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsMain] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SunpplFuncEnquiryMapping_isMain] DEFAULT ('N'),
[JsonCol] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SunpplFuncEnquiryMapping_JsonCol] DEFAULT (''),
[ColStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SunpplFuncEnquiryMapping_ColStr] DEFAULT (''),
[InsertColStr] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SunpplFuncEnquiryMapping_InsertColStr] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[SunpplFuncEnquiryMapping] ADD CONSTRAINT [PK_SunpplFuncEnquiryMapping] PRIMARY KEY CLUSTERED ([RowID])
GO
