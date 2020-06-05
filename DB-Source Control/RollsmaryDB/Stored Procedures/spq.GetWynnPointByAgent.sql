SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetWynnPointByAgent] (
	/*
		版面: 特批永利積分通用設定管理  永利通用積分 永利不通用積分
		exec [spq].[GetWynnPointByAgent] '1000010180', '201902'

		2019-06-10 fix版面積分顯示不對問題，積分轉換HKD
	*/
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6)
	)
AS
SET NOCOUNT ON;

	;WITH cteAllBFTran AS
     (
	   SELECT wCompNo, wCageCodeIn, wPointType, wCurrCode, wInAmt, wTotSetAmt, wPeriodCodeIn_Process, wActionType, wItemGrp,
	   wStatus, wAgentCodeIn, wExpirePeriod FROM dbo.eBFTran AS ebt WITH (NOLOCK)
	   UNION ALL
	   SELECT wCompNo, wCageCodeIn, wPointType, wCurrCode, wInAmt, wTotSetAmt, wPeriodCodeIn_Process, wActionType, wItemGrp,
	   wStatus, wAgentCodeIn, wExpirePeriod FROM arch.vwBFTran AS vbt WITH (NOLOCK)
     )
	SELECT 
		ebt.wPointType,
		CASE WHEN ebt.wPointType = 'WYNN_POINT' THEN N'永利(通用)' WHEN ebt.wPointType = 'WYNN_NONSHARE_POINT' THEN N'永利(不通用)' ELSE N'通用' END AS wDrinkGrpStr,
		 'HKD' AS wCurrCode,
		SUM(CASE ebt.wCurrCode WHEN 'HKD' THEN ebt.wInAmt - ebt.wTotSetAmt ELSE ISNULL(cp1.wFxRate,1)*(ebt.wInAmt - ebt.wTotSetAmt) END) AS wPointAmt  --2019-06-10 積分轉換HKD
	FROM cteAllBFTran ebt
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = ebt.wCompNo
	INNER JOIN dbo.mCage cg
		ON cg.wCageCodeIn = ebt.wCageCodeIn
	INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
	LEFT JOIN (
			SELECT cs.wCurrCode,cs.wFxRate,cs.wFxRateDivide,cs.wToCurrCode
			FROM mCurrencyPeriod cs
			INNER JOIN (
				SELECT wCurrCode,wToCurrCode,Max(wDate) AS wDate 
				FROM mCurrencyPeriod
				WHERE wType = 'DATE' AND wYearMth <= @pYearMth
				GROUP BY wCurrCode,wToCurrCode
			) cp ON cp.wCurrCode = cs.wCurrCode AND cp.wToCurrCode = cs.wToCurrCode AND cp.wDate = cs.wDate
			WHERE cs.wType = 'DATE'
	) cp1 ON cp1.wCurrCode = ebt.wCurrCode AND cp1.wToCurrCode = 'HKD' 
	WHERE ebt.wActionType = ''
		AND ebt.wItemGrp = 'DRINK'
		AND ebt.wStatus = 'O'
		AND ebt.wAgentCodeIn = @pAgentCodeIn
		AND msp.wYear + msp.wMonth <= @pYearMth
		AND ebt.wExpirePeriod >= @pYearMth
		AND (ebt.wPointType = 'WYNN_POINT' OR ebt.wPointType = 'WYNN_NONSHARE_POINT')
	GROUP BY 
	   ebt.wPointType,
	   CASE WHEN ebt.wPointType = 'WYNN_POINT' THEN N'永利(通用)' WHEN ebt.wPointType = 'WYNN_NONSHARE_POINT' THEN N'永利(不通用)' ELSE N'通用'  END

GO
