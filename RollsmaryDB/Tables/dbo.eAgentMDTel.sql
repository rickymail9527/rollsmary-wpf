CREATE TABLE [dbo].[eAgentMDTel]
(
[RowID] [bigint] NOT NULL,
[wRefRID] [bigint] NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeq] [int] NOT NULL CONSTRAINT [DF_eAgentMDTel_wSeq] DEFAULT ((0)),
[wCountryCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelation] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eAgentMDTel] ADD CONSTRAINT [PK__eAgentMD__FFEE7451828E390C] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
