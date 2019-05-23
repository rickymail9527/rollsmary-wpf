CREATE TABLE [dbo].[eCreditControlContactDtl]
(
[wContactRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF__eCreditCo__wSeqN__77623AE3] DEFAULT ((1)),
[wLabel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditCo__wRefN__78565F1C] DEFAULT (''),
[wCount] [int] NOT NULL CONSTRAINT [DF__eCreditCo__wCoun__794A8355] DEFAULT ((1)),
[wContCount] [int] NOT NULL CONSTRAINT [DF__eCreditCo__wCont__7A3EA78E] DEFAULT ((1)),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCreditCo__wUpdD__7B32CBC7] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCreditControlContactDtl] ADD CONSTRAINT [PK__eCreditC__0B794EBEF6287EE4] PRIMARY KEY CLUSTERED  ([wContactRID], [wSeqNo], [wLabel]) ON [PRIMARY]
GO
