CREATE TABLE [dbo].[mPersonRelationship]
(
[RowID] [bigint] NOT NULL,
[wPersonRid] [bigint] NOT NULL,
[wRelatePersonRid] [bigint] NOT NULL,
[wRelationType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('A')
)
GO
ALTER TABLE [dbo].[mPersonRelationship] ADD CONSTRAINT [PK_mPersonRelationship] PRIMARY KEY CLUSTERED  ([RowID])
GO
