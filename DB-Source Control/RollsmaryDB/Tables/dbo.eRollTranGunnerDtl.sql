CREATE TABLE [dbo].[eRollTranGunnerDtl]
(
[RowID] [bigint] NOT NULL,
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGunnerID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRolling] [numeric] (18, 4) NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wArchive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRollTran__wArch__19B05EA2] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eRollTranGunnerDtl] ADD CONSTRAINT [PK_eRollTranGunnerRoll] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
