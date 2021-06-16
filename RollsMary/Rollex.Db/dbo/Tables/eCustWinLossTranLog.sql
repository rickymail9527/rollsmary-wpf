CREATE TABLE [dbo].[eCustWinLossTranLog](
	[RowID] [BIGINT] NOT NULL,
	[wCustWinLossTranRID] [BIGINT] NULL,
	[wStep] [INT] NULL,
	[wOperationType] [VARCHAR](400) NULL,
	[wCustomerRid] [BIGINT] NULL,
	[wAgentStaffName] [NVARCHAR](50) NULL,
	[wTableCodeIn] [VARCHAR](14) NULL,
	[wSeatType] [VARCHAR](5) NULL CONSTRAINT [DF_eCustWinLossTranLog_wSeatType]  DEFAULT ('SIT'),
	[wSeatID] [INT] NULL,
	[wOccupiedTable] [CHAR](1) NULL CONSTRAINT [DF_eCustWinLossTranLog_wOccupiedTable]  DEFAULT ('N'),
	[wCapitalRemark] [NVARCHAR](200) NULL,
	[wLeaveRemark] [NVARCHAR](200) NULL,
	[wCustRemark] [NVARCHAR](200) NULL,
	[wLikeRemark] [NVARCHAR](200) NULL,
	[wOperateType] [VARCHAR](5) NULL,
	[wPlayType] [VARCHAR](10) NULL,
	[wFollowBy] [BIGINT] NULL,
	[wPendingFollowBy] [BIGINT] NULL,
	[wTableFollowBy] [BIGINT] NULL,
	[wUpdBy] [BIGINT] NULL,
	[wUpdDt] [DATETIME2](7) NULL CONSTRAINT [DF__eCustWinL__wUpdD__0EF3A464]  DEFAULT ([dbo].[fnUTC8Now]()),
 CONSTRAINT [PK_eCustWinLossTranLog] PRIMARY KEY CLUSTERED 
(
	[RowID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Seat Type (×ø, Æó, etc ....)' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'eCustWinLossTranLog', @level2type=N'COLUMN',@level2name=N'wSeatType'
GO

EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'°ü–Ÿ ( Y or N )' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'eCustWinLossTranLog', @level2type=N'COLUMN',@level2name=N'wOccupiedTable'
GO


