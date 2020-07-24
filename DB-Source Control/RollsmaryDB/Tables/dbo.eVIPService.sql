CREATE TABLE [dbo].[eVIPService]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wLatitude] [numeric] (11, 6) NOT NULL,
[wLongitude] [numeric] (11, 6) NOT NULL,
[wPublicIP] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wInTouchType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wServiceCategory] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wServiceSubCategory] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eVIPService_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wIsCrossborder] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eVIPServi__wIsCr__72E3D7A0] DEFAULT ('N'),
[wRecordDatetime] [datetime2] NOT NULL CONSTRAINT [DF__eVIPServi__wReco__0008C894] DEFAULT (getdate()),
[wIsAPI] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUsrRid] [bigint] NOT NULL CONSTRAINT [DF_eVIPService_wUsrRid] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eVIPService] ADD CONSTRAINT [PK_eVIPService] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eVIPService_01] ON [dbo].[eVIPService] ([wCurDateTime] DESC, [wRollTranNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
