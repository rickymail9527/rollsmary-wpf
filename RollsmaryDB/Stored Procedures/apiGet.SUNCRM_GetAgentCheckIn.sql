SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentCheckIn] (
    /*
		SUN CRM 1.6 GetAgentCheckIn

		EXEC [apiGet].[SUNCRM_GetAgentCheckIn] '1000013712'
	*/
    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN

    --active_period_in_days  = 活躍週期   (Feature #7919 的[開工週期] 同一樣的東西) unit 天數
    --avg_checkin_period_in_days  = 平均入場週期 (remove, 同 [活躍週期] 一樣的東西) unit 天數
    --avg_checkin_stay_in_days = 平均逗留天數 (有連續在本公司開工的平均值, 類似[開工週期] 的計法, 不過計算時是用客人check in 至 check out 的時間作為一個period (checkin/checkout 時間overlap的情況視為同一個period)  unit 天數
    --avg_checkin_amount_HKD = 平均入場金額 

    DECLARE @Result TABLE (
	   wAgentCodeIn		VARCHAR(14),
	   wActivePeriodInDays	INT,
	   wAvgCheckinStayInDays INT,
	   wAvgCheckinAmountHKD	DECIMAL(18, 4),
	   wCheckinCnt			INT
    );

    --DECLARE @AgentInOutPeriod TABLE (
	   --[wAgentCodeIn]  VARCHAR(14),
	   --[wYear]	    VARCHAR(4),
	   --[wMonth]	    VARCHAR(2),
	   --[wInDateCount]  INT,
	   --[wOutDateCount] INT,
	   --[wInCount]	    INT,
	   --[wOutCount]	    INT,
	   --[wCutOffDate]   DATETIME2(7),
	   --[wUpdBy]	    BIGINT,
	   --[wUpdDt]	    DATETIME2(7)
    --);

    DECLARE
	   @pErrCode INT		  = 0,
	   @pErrMsg  NVARCHAR(200) = N'';



		 --INSERT INTO @AgentInOutPeriod 
   -- --EXEC util.CalAgentInOutPeriod @pAgentCodeIn, 1000000000, @pErrCode, @pErrMsg;
   -- SELECT maiop.wAgentCodeIn,
		 --maiop.wYear,
		 --maiop.wMonth,
		 --maiop.wInDateCount,
		 --maiop.wOutDateCount,
		 --maiop.wInCount,
		 --maiop.wOutCount,
		 --maiop.wCutOffDate,
		 --maiop.wUpdBy,
		 --maiop.wUpdDt 
   -- FROM dbo.mAgentInOutPeriod AS maiop
   -- WHERE maiop.wAgentCodeIn = @pAgentCodeIn;

    ;WITH cteCurrCodeLst AS
    (
	   SELECT
		  fgcla.wCurrCode,
		  fgcla.wCName,
		  fgcla.wEName,
		  fgcla.wFxRate,
		  fgcla.wFxRateDivide,
		  fgcla.wFxRate_Mth,
		  fgcla.wFxRateDivide_Mth,
		  fgcla.wToCurrCode,
		  fgcla.wCurrCodeAvailable
	   FROM dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla
    ),
	--cteEasyBetSessionID AS(
 --       	SELECT ett.wSessionID 
	--		FROM dbo.eTelebetTran ett
	--		WHERE ett.wAgentCodeIn = @pAgentCodeIn
	--),
	cteAllRollTran AS
	(
		Select vrt.RowID, vrt.wAgentCodeIn, vrt.wTranNo, vrt.wRollingKey, vrt.wCurrCode, vrt.wStatus from arch.vwRollTran vrt WITH (nolock)
		--LEFT JOIN cteEasyBetSessionID cebs
		--	ON cebs.wSessionID = vrt.wTelbSessionID
		WHERE   vrt.wAgentCodeIn = @pAgentCodeIn
			--AND cebs.wSessionID IS NULL
		UNION ALL
		Select rt.RowID, rt.wAgentCodeIn, rt.wTranNo, rt.wRollingKey, rt.wCurrCode, rt.wStatus from dbo.eRollTran rt WITH (nolock)
		--LEFT JOIN cteEasyBetSessionID cebs
		--	ON cebs.wSessionID = rt.wTelbSessionID
        WHERE   rt.wAgentCodeIn = @pAgentCodeIn
			--AND cebs.wSessionID IS NULL
	),
	    cteCapital AS
    (
	   SELECT
		  ert.wAgentCodeIn,
		  ISNULL(SUM(ert.wRollingKey * cteCurrCodeLst.wFxRate), 0) AS wCapital,
		  COUNT(1) AS wTotalRollCnt
	   FROM cteAllRollTran AS ert
	   INNER JOIN cteCurrCodeLst ON cteCurrCodeLst.wCurrCode = ert.wCurrCode
	   WHERE ert.wAgentCodeIn = @pAgentCodeIn AND ert.wStatus = 'C'
	   GROUP BY ert.wAgentCodeIn
    ),
	    cteAgentInOutPeriod AS
    (
	   SELECT
		  maiop.wAgentCodeIn,
		  ISNULL(SUM(maiop.wInDateCount), 0) AS wInDays,
		  ISNULL(SUM(maiop.wInCount), 0) AS wInCount,
		  ISNULL(SUM(maiop.wOutDateCount), 0) AS wOutDays,
		  ISNULL(SUM(maiop.wOutCount), 0) AS wOutCount
	   FROM dbo.mAgentInOutPeriod AS maiop
	   WHERE maiop.wAgentCodeIn = @pAgentCodeIn AND maiop.wType = 'A'
	   GROUP BY maiop.wAgentCodeIn
    )
    SELECT
	   ma.wAgentCodeIn AS wAgentCodeIn,
	   CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END AS wActivePeriodInDays,
	   CASE WHEN iop.wInCount <> 0 THEN iop.wInDays / iop.wInCount ELSE 0 END AS wAvgCheckinStayInDays,
	   CASE WHEN iop.wInCount <> 0 THEN cl.wCapital / cl.wTotalRollCnt ELSE 0 END AS wAvgCheckinAmountHKD,
	   ISNULL(iop.wInCount, 0) AS wCheckinCnt
    FROM dbo.mAgent AS ma
    LEFT JOIN cteCapital cl ON cl.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN cteAgentInOutPeriod iop ON iop.wAgentCodeIn = ma.wAgentCodeIn
    WHERE ma.wAgentCodeIn = @pAgentCodeIn

END;

GO
