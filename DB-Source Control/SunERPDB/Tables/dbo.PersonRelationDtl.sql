CREATE TABLE [dbo].[PersonRelationDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[PersonRelationRID] [bigint] NOT NULL,
[NickName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IVRPwd] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[NoIVR] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AuComm] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AuStore] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AuIOU] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AuRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AuTicket] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AuExp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AuStoreBook] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AuOther] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AuOtherRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
