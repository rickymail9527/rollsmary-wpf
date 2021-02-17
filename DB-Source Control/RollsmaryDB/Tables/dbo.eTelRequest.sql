CREATE TABLE [dbo].[eTelRequest]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wKey] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTelExt_In] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelRequest_wTelExt_In] DEFAULT (''),
[wTelExt_Out] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelRequest_wTelExt_Out] DEFAULT (''),
[wTelNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHasIVR] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDuration] [int] NOT NULL,
[wStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelRequest_wAgentCodeIn] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eTelRequest_wUpdBy] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTelRequest] ADD CONSTRAINT [PK_eTelRequest] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eTelRequest01] ON [dbo].[eTelRequest] ([wKey]) ON [OLTP_IFG]
GO
