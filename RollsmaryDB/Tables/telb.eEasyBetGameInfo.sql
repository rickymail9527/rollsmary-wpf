CREATE TABLE [telb].[eEasyBetGameInfo]
(
[wSessionID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eEasyBetGameInfo_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCheckOutDateTime] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [telb].[eEasyBetGameInfo] ADD CONSTRAINT [PK_eEasyBetGameInfo] PRIMARY KEY CLUSTERED  ([wSessionID]) ON [OLTP_DFG]
GO
