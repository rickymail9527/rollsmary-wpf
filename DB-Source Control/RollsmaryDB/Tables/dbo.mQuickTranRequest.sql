CREATE TABLE [dbo].[mQuickTranRequest]
(
[RowID] [bigint] NOT NULL,
[wCustWinLossTranRID] [bigint] NOT NULL,
[wFromFollowBy] [bigint] NOT NULL,
[wFromTableCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFromSeatID] [int] NOT NULL,
[wToFollowBy] [bigint] NOT NULL,
[wToTableCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wToSeatID] [int] NOT NULL,
[wAction] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdDt] [datetime2] NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mQuickTra__wComp__163FC071] DEFAULT ((10)),
[wToDeviceUID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mQuickTra__wDevi__1733E4AA] DEFAULT (''),
[wFromDeviceUID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mQuickTra__wFrom__276A4C73] DEFAULT (''),
[wSeatType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mQuickTra__wSeat__14584356] DEFAULT ('SIT'),
[wUpdBy] [bigint] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mQuickTranRequest] ADD CONSTRAINT [PK__mQuickTr__FFEE74510E4DE823] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mQuickTranRequest_02] ON [dbo].[mQuickTranRequest] ([wToFollowBy], [wToDeviceUID], [wCustWinLossTranRID]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mQuickTranRequest_01] ON [dbo].[mQuickTranRequest] ([wUpdDt]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
