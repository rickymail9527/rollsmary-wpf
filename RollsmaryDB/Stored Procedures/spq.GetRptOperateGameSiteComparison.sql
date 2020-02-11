SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptOperateGameSiteComparison] (
    @pFromDatetime DATETIME2 = '0001-01-01',
    @pToDatetime   DATETIME2 = '2099-12-31'
)
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteAllOperateTranDtl AS (
	   SELECT eotd.wCapital,eotd.wCapitalFxRate, eotd.wCapitalFxRateDiv, eotd.wCustFxRate, eotd.wCustFxRateDiv, eotd.wRolling, 
	   eotd.wWinLoss, eotd.wGameSite, eotd.wStatusOperate, eotd.wCurDateTime FROM dbo.eOperateTranDtl AS eotd
	--    UNION ALL
	--    SELECT votd.wCapital,votd.wCapitalFxRate, votd.wCapitalFxRateDiv, votd.wCustFxRate, votd.wCustFxRateDiv, votd.wRolling, 
	--    votd.wWinLoss, votd.wGameSite, votd.wStatusOperate, votd.wCurDateTime FROM arch.vwOperateTranDtl AS votd
    )
    SELECT
	   wCompNo = ISNULL(c.wCompNo, 0),
	   wCompCName = ISNULL(c.wCName, N'其他場館'),
	   wCount = COUNT(*),
	   wCapitalHKD = SUM(otd.wCapital * dbo.fnCalcFxRate(otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCustFxRate, otd.wCustFxRateDiv)) / 10000.0,
	   wRollingHKD = SUM(otd.wRolling * dbo.fnCalcFxRate(otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCustFxRate, otd.wCustFxRateDiv)) / 10000.0,
	   wWinLossHKD = SUM(otd.wWinLoss * dbo.fnCalcFxRate(otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCustFxRate, otd.wCustFxRateDiv)) / 10000.0
    FROM cteAllOperateTranDtl otd
    LEFT JOIN dbo.mCompany c ON c.wCompNo = otd.wGameSite
						  AND c.wStatus = 'A'
    WHERE otd.wStatusOperate NOT IN ('9', '1')
		AND otd.wCurDateTime
		BETWEEN @pFromDatetime AND @pToDatetime
    GROUP BY c.wCompNo,
		   c.wCName;

END;

GO
