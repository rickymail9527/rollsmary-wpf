CREATE TABLE [util].[eMonitorAmount]
(
[wDate] [date] NOT NULL,
[wChipB] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonitorA__wChip__2EAF743B] DEFAULT ((0)),
[wMthInerest] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonitorA__wMthI__2FA39874] DEFAULT ((0)),
[wCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eMonitorA__wCapi__3097BCAD] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [util].[eMonitorAmount] ADD CONSTRAINT [PK__eMonitor__F99BBEA5B527B445] PRIMARY KEY CLUSTERED  ([wDate]) ON [OLTP_DFG]
GO
