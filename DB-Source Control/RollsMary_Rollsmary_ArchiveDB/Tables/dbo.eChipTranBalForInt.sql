CREATE TABLE [dbo].[eChipTranBalForInt]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTotAmt] [numeric] (18, 6) NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eChipTranBalForInt] ADD CONSTRAINT [PK_eChipTranBalForInt] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wCompNo], [wCageCodeIn], [wCurrCode]) ON [PRIMARY]
GO
