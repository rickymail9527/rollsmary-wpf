SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetMDLastCheckInInfo] (
    /*MD殺數報表 - 前行程資訊*/
    /*
	   EXEC [spq].[GetMDLastCheckInInfo] '1000010180';
		*/
    @pAgentCodeIn VARCHAR(14)
)
AS
--DECLARE @pAgentCodeIn VARCHAR(14) = '1000010180';
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRtn TABLE (
	   wRollCount			    INT,
	   wTotalWinLoss		    NUMERIC(18, 4),
	   wTotalRolling		    NUMERIC(18, 4),
	   wMaxRollingKey		    NUMERIC(18, 4),
	   wDaysAfterLastCheckIn	    INT,
	   wDaysAfterLastCheckInDate DATETIME2(7),
	   wTotalWinLossRolling	    NUMERIC(18, 4)
    );
    --SELECT * FROM @sRtn sr;
    --RETURN;

    DECLARE
	   @sRollCount				INT,
	   @sThisMthRolling			NUMERIC(22, 4) = 0,
	   @sTotalWinLoss			NUMERIC(18, 4),
	   @sTotalRolling			NUMERIC(18, 4),
	   @sMaxRollingKey			NUMERIC(18, 4),
	   @sDaysAfterLastCheckIn	INT,
	   @sDaysAfterLastCheckInComp NVARCHAR(30),
	   @sDaysAfterLastCheckInDate DATETIME2(7),
	   @sYearMth				VARCHAR(6);

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

    SET @sYearMth = dbo.fnGetNowPeriodYearMonth(10);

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
    INTO #sAllCurrList
    FROM dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

    -- 本月轉碼場數, 本月轉碼數
    SELECT
	   @sRollCount = COUNT(DISTINCT wTranNo),
	   @sThisMthRolling = SUM(wRolling * wFxRate)
    FROM dbo.eRollTran AS ert WITH (NOLOCK)
    WHERE wAgentCodeIn = @pAgentCodeIn
		AND wPeriodCodeIn LIKE '%' + @sYearMth + '%';

    -- 戶口距上次入場天數
    WITH cteAllRollTran AS
    (
		SELECT wTranNo FROM dbo.eRollTran AS ert WITH (NOLOCK)
		WHERE ert.wAgentCodeIn = @pAgentCodeIn
		UNION ALL
		SELECT wTranNo FROM arch.vwRollTran AS vrt WITH (NOLOCK)
		WHERE vrt.wAgentCodeIn = @pAgentCodeIn
    ),
	    cteAllCustWinLossTran AS
    (
	   SELECT
		  ecwlt.RowID,
		  ecwlt.wRealStartTime,
		  ecwlt.wRollTranNo,
		  ecwlt.wRelateCustWLTranRID
	   FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
	   INNER JOIN cteAllRollTran AS r ON r.wTranNo = ecwlt.wRollTranNo
	   UNION ALL
	   SELECT
		  vcwlt.RowID,
		  vcwlt.wRealStartTime,
		  vcwlt.wRollTranNo,
		  vcwlt.wRelateCustWLTranRID
	   FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
	   INNER JOIN cteAllRollTran AS r ON r.wTranNo = vcwlt.wRollTranNo
    )
    SELECT TOP 1
	   @sDaysAfterLastCheckIn = DATEDIFF(DAY, ecwlt.wRealStartTime, @sNow),
	   @sDaysAfterLastCheckInComp = mc.wCName,
	   @sDaysAfterLastCheckInDate = ecwlt.wRealStartTime
    FROM dbo.eRollTran rt WITH (NOLOCK)
    INNER JOIN cteAllCustWinLossTran ecwlt WITH (NOLOCK) ON ecwlt.wRollTranNo = rt.wTranNo
    INNER JOIN dbo.mCompany mc ON rt.wCompNo = mc.wCompNo
    WHERE rt.wAgentCodeIn = @pAgentCodeIn
    ORDER BY ecwlt.wRealStartTime DESC;

    -- 歷史最高本金
    WITH cteRolltranDtl AS
    (
	   SELECT wRolling, wFxRateChip, wCurrCode, wSetType, wTranNo FROM dbo.eRollTranDtl AS ertd WHERE ertd.wAgentCodeIn = @pAgentCodeIn
	   UNION ALL
	   SELECT wRolling, wFxRateChip, wCurrCode, wSetType, wTranNo FROM arch.vwRollTranDtl AS vrtd WHERE vrtd.wAgentCodeIn = @pAgentCodeIn
    )
    SELECT TOP 1
	   @sMaxRollingKey = SUM(sartbaci.wRolling * sacl.wFxRate * sartbaci.wFxRateChip)
    FROM cteRolltranDtl AS sartbaci
    LEFT JOIN #sAllCurrList AS sacl ON sacl.wCurrCode = sartbaci.wCurrCode
    WHERE sartbaci.wSetType = 'KEY'
    GROUP BY sartbaci.wTranNo
    ORDER BY SUM(sartbaci.wRolling * sacl.wFxRate * sartbaci.wFxRateChip) DESC;

    -- 總轉碼, 上下數
    WITH cteRollingData AS
    (
	   SELECT
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wWinLoss * tcr.wFxRate), 0) AS wWinLossHKD
	   FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sAllCurrList AS tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
		    AND otds.wAgentCodeIn = @pAgentCodeIn
	   GROUP BY otds.wAgentCodeIn
	   UNION ALL
	   SELECT
		  ISNULL(SUM(mabrd.wRollingAPlayHKD_WithoutInstant + mabrd.wRollingBPlayHKD_WithoutInstant + mabrd.wForeignTranHKD), 0) AS wRollingHKD,
		  ISNULL(SUM(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD + mabrd.wWinLossForeignHKD), 0) AS wWinLossHKD
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   WHERE mabrd.wAgentCodeIn = @pAgentCodeIn
	   GROUP BY mabrd.wAgentCodeIn
    )
    SELECT @sTotalRolling = SUM(rd.wRollingHKD), @sTotalWinLoss = SUM(rd.wWinLossHKD)FROM cteRollingData AS rd;

    -- Return
    SELECT
	   @sRollCount AS wRollCount,
	   @sTotalWinLoss AS wTotalWinLoss,
	   @sTotalRolling AS wTotalRolling,
	   @sMaxRollingKey AS wMaxRollingKey,
	   @sDaysAfterLastCheckIn AS wDaysAfterLastCheckIn,
	   @sDaysAfterLastCheckInDate AS wDaysAfterLastCheckInDate,
	   CAST(IIF(@sTotalRolling <> 0, @sTotalWinLoss / @sTotalRolling, 0) * -1 * 100 AS NUMERIC(18, 4)) AS wTotalWinLossRolling;





    IF OBJECT_ID('tempdb..#sAllCurrList') IS NOT NULL
	   DROP TABLE #sAllCurrList;



END;






















GO
