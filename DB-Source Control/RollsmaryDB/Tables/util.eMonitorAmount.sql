CREATE TABLE [util].[eMonitorAmount]
(
[wDate] [date] NOT NULL,
[wChipB] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonitorA__wChip__4D0CD9BB] DEFAULT ((0)),
[wMthInerest] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonitorA__wMthI__4E00FDF4] DEFAULT ((0)),
[wCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonitorA__wCapi__4EF5222D] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [util].[eMonitorAmount] ADD CONSTRAINT [PK__eMonitor__F99BBEA512808CA7] PRIMARY KEY CLUSTERED  ([wDate]) ON [OLTP_DFG]
GO
