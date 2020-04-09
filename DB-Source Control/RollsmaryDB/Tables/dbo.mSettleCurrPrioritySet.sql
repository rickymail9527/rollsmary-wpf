CREATE TABLE [dbo].[mSettleCurrPrioritySet]
(
[wProcessName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocationGrp_Source] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocationGrp_Target] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPriority] [int] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mSettleCurrPrioritySet] ADD CONSTRAINT [PK_mSettleCurrPrioritySet] PRIMARY KEY CLUSTERED  ([wProcessName], [wLocationGrp_Source], [wLocationGrp_Target], [wType], [wCurrCode]) ON [OLTP_DFG]
GO
GRANT DELETE ON  [dbo].[mSettleCurrPrioritySet] TO [acssupport]
GO
GRANT INSERT ON  [dbo].[mSettleCurrPrioritySet] TO [acssupport]
GO
GRANT SELECT ON  [dbo].[mSettleCurrPrioritySet] TO [acssupport]
GO
