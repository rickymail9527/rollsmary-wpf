CREATE TABLE [dbo].[eCreditMarker]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wCreditAmt] [numeric] (18, 4) NOT NULL,
[wMarkerAmt] [numeric] (18, 4) NOT NULL,
[wMarkerExpireAmt] [numeric] (18, 4) NOT NULL,
[wCheckedAmt] [numeric] (18, 4) NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCreditMarker] ADD CONSTRAINT [PK_eCreditMarker] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
