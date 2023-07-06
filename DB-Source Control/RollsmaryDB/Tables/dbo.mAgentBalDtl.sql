CREATE TABLE [dbo].[mAgentBalDtl]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSCC_Bal_before] [decimal] (18, 4) NULL,
[wSCC_Bal_after] [decimal] (18, 4) NULL,
[wBal] [decimal] (18, 4) NULL
)
GO
CREATE UNIQUE CLUSTERED INDEX [PK_mAgentBalDtl_01] ON [dbo].[mAgentBalDtl] ([wAgentCodeIn], [wCurrCode])
GO
