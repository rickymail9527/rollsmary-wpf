CREATE TABLE [dbo].[eTransferCentreON_Lock]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wDate] [date] NOT NULL,
[wONType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wAmountHKD] [numeric] (18, 4) NOT NULL
)
GO
ALTER TABLE [dbo].[eTransferCentreON_Lock] ADD CONSTRAINT [PK_eTransferCentreON_Lock_1] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eTransferCentreON_Lock_01] ON [dbo].[eTransferCentreON_Lock] ([wAgentCodeIn], [wDate], [wONType], [wAmountHKD])
GO
