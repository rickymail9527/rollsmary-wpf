CREATE TABLE [dbo].[eOfflineTranDtl]
(
[RowID] [bigint] NOT NULL,
[wTranRID] [bigint] NOT NULL CONSTRAINT [DF_eOfflineTranDtl_wTranRID] DEFAULT ('0'),
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTranDtl_wType] DEFAULT (''),
[wParams] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTranDtl_wParams] DEFAULT (''),
[wParamsUpdate] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTranDtl_wParamsUpdate] DEFAULT (''),
[wSeq] [int] NOT NULL CONSTRAINT [DF_eOfflineTranDtl_wSeq] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTranDtl_wStatus] DEFAULT ('O'),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOfflineTranDtl_wRemark] DEFAULT ('')
) ON [OLTP_DFG] TEXTIMAGE_ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOfflineTranDtl] ADD CONSTRAINT [PK_eOfflineTranDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
