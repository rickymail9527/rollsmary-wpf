CREATE TABLE [dbo].[eTelRequest]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wKey] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelRequest_wAgentCodeIn] DEFAULT (''),
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTelExt_In] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelRequest_wTelExt_In] DEFAULT (''),
[wTelExt_Out] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelRequest_wTelExt_Out] DEFAULT (''),
[wTelNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wHasIVR] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDuration] [int] NOT NULL,
[wStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eTelRequest_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL,
[wReferrerProfileRid] [bigint] NOT NULL CONSTRAINT [DF_eTelRequest_wReferrerRid] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[eTelRequest] ADD CONSTRAINT [PK_eTelRequest] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eTelRequest01] ON [dbo].[eTelRequest] ([wKey])
GO
