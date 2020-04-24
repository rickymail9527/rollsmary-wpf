CREATE TABLE [dbo].[mBPlayExchangeMapping]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wLocation] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTranAcDesc] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranAgentCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRecAcDesc] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRecAgentCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRole] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFmTo] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSpecialAgentCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWinLossCheck] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSpecialParticipantCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mBPlayExchangeMapping_wParticipantAgentCode] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mBPlayExchangeMapping] ADD CONSTRAINT [PK__mBPlayEx__FFEE7451C079E11C] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
