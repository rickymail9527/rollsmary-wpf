SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRptOperateGameSiteComparison]
(
	@pFromDatetime		DATETIME2 = '0001-01-01',
    @pToDatetime		DATETIME2 = '2099-12-31'
)
AS
BEGIN
	SET NOCOUNT ON;
    
	SELECT 
    	wCompNo = ISNULL(c.wCompNo, 0),
        wCompCName = ISNULL(c.wCName, '其他場館'),
		wCount = COUNT(*),
		wCapitalHKD = SUM(wCapital * dbo.fnCalcFxRate(otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCustFxRate, otd.wCustFxRateDiv)) / 10000.0,
		wRollingHKD = SUM(wRolling * dbo.fnCalcFxRate(otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCustFxRate, otd.wCustFxRateDiv)) / 10000.0,
		wWinLossHKD = SUM(wWinLoss * dbo.fnCalcFxRate(otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCustFxRate, otd.wCustFxRateDiv)) / 10000.0
	FROM
		eOperateTranDtl otd
	LEFT JOIN
		mCompany c ON c.wCompNo = otd.wGameSite AND c.wStatus = 'A'
	WHERE
		otd.wStatusOperate NOT IN ('9','1')
    AND
    	otd.wCurDateTime BETWEEN @pFromDatetime AND @pToDatetime
    GROUP BY
    	c.wCompNo, c.wCName
        
END



GO
