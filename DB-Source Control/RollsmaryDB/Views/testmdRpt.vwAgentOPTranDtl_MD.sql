SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE VIEW [testmdRpt].[vwAgentOPTranDtl_MD]
AS
WITH cteFxRateMth
AS (
	SELECT wCurrCode,
		wFxRate_Mth,
		wFxRateDivide_Mth,
		wToCurrCode,
		wCurrCodeAvailable
	FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')
	)
SELECT
    eotd.wAgentCodeIn,
    eotd.wDate,
    CONVERT(NVARCHAR(6), eotd.wDate, 112) AS wYearMth,
    eotd.wRefNo,
    eotd.wCompNo,
    eotd.wCustCurrCode,
    eotd.wRolling * (eotd.wMutiplyPercentage / 100) AS wRollingYTA,
	ISNULL(curr.wFxRate_Mth, (eotd.wCustFxRate / eotd.wCustFxRateDiv)) AS wFxRate,
    ISNULL(curr.wFxRate_Mth, (eotd.wCustFxRate / eotd.wCustFxRateDiv)) * eotd.wRolling * (eotd.wMutiplyPercentage / 100) AS wRollingYTAHKD,
    eotd.wMutiplyPercentage,
    eotd.wWinLoss AS wWinLossYTA,
    ISNULL(curr.wFxRate_Mth, (eotd.wCustFxRate / eotd.wCustFxRateDiv)) * eotd.wWinLoss AS wWinLossYTAHKD,
    wIntroducer
FROM opt.eOPTranDtlSection eotd
INNER JOIN dbo.mAgent ma
ON ma.wAgentCodeIn = eotd.wIntroducer  --2018-08-22,OP#21253,改為使用wIntroducer 去Join因為計算營運轉碼是使用wIntroDucer 不是 wAgentCodeIn
AND ma.wLineGrp <> 'V'
LEFT JOIN cteFxRateMth curr
	ON eotd.wCustCurrCode = curr.wCurrCode;



GO
