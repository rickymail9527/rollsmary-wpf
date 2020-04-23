CREATE TABLE [dbo].[mAgentRove]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCode_Old] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode_Display] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCFirstName] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCLastName] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEFirstName] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wELastName] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBirthDate] [date] NULL,
[wBirthPlace] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIDType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIDTypeRemark] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIDNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIDExpiryDate] [date] NULL,
[wAddress] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOccupation] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOccupationRemark] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wProfessional] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreateDate] [date] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mAgentRov__wUpdD__7797450D] DEFAULT ([dbo].[fnUTC8Now]()),
[wIDIssuedCountry] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentRove] ADD CONSTRAINT [PK__mAgentRo__FFEE74517509F55E] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
