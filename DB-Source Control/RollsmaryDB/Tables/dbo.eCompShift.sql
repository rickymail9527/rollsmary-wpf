CREATE TABLE [dbo].[eCompShift]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDate] [date] NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStartDateTime] [datetime2] NULL,
[wEndDateTime] [datetime2] NULL,
[wComplete] [tinyint] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eCompShif__wUpdD__37D02F05] DEFAULT ([dbo].[fnUTC8Now]()),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eCompShift] ADD CONSTRAINT [PK_eChangeShift] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eCompShift05] ON [dbo].[eCompShift] ([wComplete], [wDate]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE UNIQUE NONCLUSTERED INDEX [PI_eCompShift00] ON [dbo].[eCompShift] ([wCompNo], [wCageCodeIn], [wDate], [wShift], [wLineGrp]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCompShift01] ON [dbo].[eCompShift] ([wCompNo], [wDate]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCompShift03] ON [dbo].[eCompShift] ([wCompNo], [wLineGrp]) INCLUDE ([wCageCodeIn], [wDate], [wShift]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCompShift02] ON [dbo].[eCompShift] ([wCompNo], [wStartDateTime], [wEndDateTime], [wLineGrp]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
