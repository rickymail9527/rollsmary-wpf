CREATE TABLE [dbo].[mRoveCountryMapping]
(
[wCountryCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPDFCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF__mRoveCoun__wSeqN__7C687DD0] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mRoveCountryMapping] ADD CONSTRAINT [mCountryMapping_pk] PRIMARY KEY CLUSTERED  ([wCountryCode]) ON [OLTP_DFG]
GO
