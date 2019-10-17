CREATE TABLE [test].[TelebetTranDtlDataConvert]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wTelebetTranRid] [bigint] NOT NULL,
[wTelebetTranDtlRid] [bigint] NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTranDtlDataConvert_wGuid] DEFAULT (''),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTranDtlDataConvert_wStatus] DEFAULT ('O'),
[wIOURefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TelebetTranDtlDataConvert_wIOURefNo] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[TelebetTranDtlDataConvert] ADD CONSTRAINT [PK_TelebetTranDtlDataConvert] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
