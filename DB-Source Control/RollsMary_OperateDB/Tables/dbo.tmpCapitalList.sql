CREATE TABLE [dbo].[tmpCapitalList]
(
[wOperateTranRID] [bigint] NOT NULL,
[wOperateTranDtlRID] [bigint] NOT NULL,
[wSectionNo] [int] NOT NULL,
[wOrgCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_tmpCapitalList_wOrgCapital] DEFAULT ((0)),
[wCompCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_tmpCapitalList_wCompCapital] DEFAULT ((0))
) ON [OLTP_DFG]
GO
