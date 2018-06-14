CREATE TABLE [telb].[eEasyBetGameHistTmp]
(
[RowID] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [telb].[eEasyBetGameHistTmp] ADD CONSTRAINT [PK_eEasyBetGameHistTmp] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
