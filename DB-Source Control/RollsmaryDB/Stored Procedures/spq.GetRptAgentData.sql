SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptAgentData] (
    /*
		版面:		報表-> 客戶數據表
		Remark:		-- be called by SUN API GetAgentMDData
	
		exec [spq].[GetRptAgentData] '1000010180'
		exec [test].[GetRptAgentData] '1000010180'
	*/
    @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON;
    --SET FMTONLY OFF;
    
	-- dbml		
	--declare @sRtnLst Table
	--(
	--	wCheckInTimes	int default 0,
	--	wMaxCapital		numeric(18,4) default 0,
	--	wTotRollAmt		numeric(18,4) default 0,
	--	wCashRollS		numeric(18,4) default 0,
	--	wCashRollC		numeric(18,4) default 0,
	--	wIOURoll		numeric(18,4) default 0,
	--	wCIOURoll		numeric(18,4) default 0,
	--	wMIOURoll		numeric(18,4) default 0,
	--	wWinLossHKD		numeric(18,4) default 0,
	--	wRtnAmtHKD		numeric(18,4) default 0,
	--	wOverdueCount	int default 0,
	--	wShowType		varchar(2),
	--	wYearMonth		varchar(6),
	--	wLocation		varchar(50),
	--	wGameSite		varchar(30)
	--)
	--Select * from @sRtnLst return
	



    DECLARE
	   @sYear			  VARCHAR(4),
	   @sMonth		  VARCHAR(2),
	   @sStartYearMonth	  VARCHAR(6),
	   @sCurrentYearMonth VARCHAR(6),
	   @sNow			  DATE	    = dbo.fnUTC8Now(),
	   @pRtnCur		  VARCHAR(3)  = 'HKD',
	   @sSHRInterfaceOn	  VARCHAR(1)  = 'N',
	   @CompNo		  VARCHAR(MAX);

    SELECT @CompNo = COALESCE(@CompNo + ',', '') + CAST(mc.wCompNo AS VARCHAR(2))FROM dbo.mCompany AS mc;

    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y'
    BEGIN
	   SET @sSHRInterfaceOn = 'Y';
    END;

    CREATE TABLE #TmpExcludeAgentLst (
	   rCompNo	 INT,
	   rAgentCodeIn VARCHAR(14)
    );

    INSERT INTO #TmpExcludeAgentLst (	rAgentCodeIn,
								rCompNo
							 )
    SELECT rAgentCodeIn, rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@CompNo);

    CREATE TABLE #MarkerReturnTypeList (
	   wRtnAmtHKD NUMERIC(18, 4),
	   wShowType  VARCHAR(2),
	   wYearMonth VARCHAR(6),
	   wLocation  VARCHAR(50)
    );

    CREATE TABLE #sYearMonth (wYearMonth VARCHAR(6));

    /*************Year Month for Agent*************/
    SELECT @sStartYearMonth = FORMAT(ma.wCreateDate, 'yyyyMM')FROM dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @pAgentCodeIn;

    INSERT INTO #sYearMonth
    SELECT DISTINCT
	   (msp.wYear + msp.wMonth)
    FROM dbo.mSettlePeriod AS msp
    WHERE msp.wCompNo = 10 AND (msp.wYear + msp.wMonth) >= @sStartYearMonth;
    /*************Year Month for Agent*************/

    SELECT
	   mal.wAgentCodeIn,
	   mal.wLvlAgentCodeIn,
	   mal.wShareLevel,
	   0 AS mAgentLevel,
	   sym.wYearMonth
    INTO #sTmpLevelList
    FROM dbo.mAgentLevel AS mal
    LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
    INNER JOIN #sYearMonth AS sym ON (mal.wEffectYearMth <= sym.wYearMonth AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= sym.wYearMonth))
    --Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
    WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn;

    --SELECT * FROM #sTmpLevelList;

    --SELECT
	   --mal2.wAgentCodeIn,
	   --m.wAgentCode,
	   --m.wAgentCode_Display,
	   --m.wCName,
	   --m.wSort1,
	   --m.wSort2,
	   --m.wSort3,
	   --mal2.wShareLevel,
	   --m.wLineGrp,
	   --m.wViewGrp,
	   --m.wAgentType
    --INTO #sTmpLevelListOwn
    --FROM dbo.mAgentLevel AS mal2
    --LEFT JOIN mAgent m ON m.wAgentCodeIn = mal2.wAgentCodeIn
    ----INNER JOIN #sYearMonth AS sym
    ----ON ( mal2.wEffectYearMth <= sym.wYearMonth
    ----	 AND ( mal2.wExpireYearMth = ''
    ----		   OR mal2.wExpireYearMth >= sym.wYearMonth ) )
    --WHERE
	   ----( vs.wEffectYearMth <= @sYearMth
	   ----  AND ( vs.wExpireYearMth = ''
	   ----		OR vs.wExpireYearMth >= @sYearMth ) )
	   ----AND 
	   --mal2.wAgentCodeIn = mal2.wLvlAgentCodeIn;

    /*************Currency Monthly Rate*************/
    --SELECT
    --	wYearMth,
    --	wCurrCode,
    --	wToCurrCode,
    --	wFxRate
    --INTO
    --	#sCurrFxRate
    --FROM
    --	mCurrencyPeriod
    --WHERE
    --	(wToCurrCode = 'HKD'
    --	AND wType = 'MONTH')

    WITH cteMonthRate AS
    (
	   SELECT
		  wYearMth,
		  wCurrCode,
		  wToCurrCode,
		  wFxRate
	   FROM mCurrencyPeriod
	   WHERE (wToCurrCode = 'HKD' AND wType = 'MONTH') OR (wToCurrCode = 'HKD' AND wType = 'DEFAULT')
    ),
	    cteDefaultRate AS
    (
	   SELECT
		  sym.wYearMonth AS wYearMth,
		  wCurrCode,
		  wToCurrCode,
		  wFxRate AS wFxRate_Default
	   FROM mCurrencyPeriod,
		   #sYearMonth AS sym
	   WHERE (wToCurrCode = 'HKD' AND wType = 'DEFAULT')
    )
    SELECT
	   cdr.wYearMth,
	   cdr.wCurrCode,
	   cdr.wToCurrCode,
	   cmr.wFxRate,
	   cdr.wFxRate_Default
    INTO #sCurrFxRate
    FROM cteDefaultRate cdr
    LEFT JOIN cteMonthRate cmr ON cdr.wCurrCode = cmr.wCurrCode AND cdr.wYearMth = cmr.wYearMth;

    /****************************************Overdue Count****************************************************/

    WITH cteAllIOUTran AS (
		  SELECT wRefNo, wBPlayRefNo FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wRefNo, wBPlayRefNo FROM arch.vwIOUTran AS vit
    ),
    cteIOUTran AS
    (
	   SELECT DISTINCT
		  eit.wRefNo,
		  (CASE WHEN ISNULL(eit.wBPlayRefNo, '') = '' THEN 'A' ELSE 'B' END) AS wShowType
	   FROM cteAllIOUTran AS eit
    )
    SELECT
	   wOverdueCount = COUNT(CASE WHEN mai.wOverdue = 'Y' THEN 1 ELSE 0 END),
	   mc.wLocation,
	   eit.wShowType,
	   sym.wYearMonth
    INTO #sOverdueCountList
    FROM dbo.mAgentIOU AS mai --INNER JOIN #sTmpLevelList v
    --ON v.wAgentCodeIn = mai.wAgentCodeIn
    --   AND CONCAT(LEFT(CAST(mai.wCurDateTime AS VARCHAR(10)), 4), SUBSTRING(CAST(mai.wCurDateTime AS VARCHAR(10)), 6, 2)) = v.wYearMonth
    --	AND v.wYearMonth = @sCurrentYearMonth
    INNER JOIN mAgentLevel al ON mai.wAgentCodeIn = al.wAgentCodeIn AND al.wLvlAgentCodeIn = @pAgentCodeIn AND al.wExpireYearMth = ''
    INNER JOIN #sYearMonth AS sym ON sym.wYearMonth = CONCAT(LEFT(CAST(mai.wCurDateTime AS VARCHAR(10)), 4), SUBSTRING(CAST(mai.wCurDateTime AS VARCHAR(10)), 6, 2))
    INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = mai.wCompNo
    INNER JOIN cteIOUTran AS eit ON eit.wRefNo = mai.wRefNo
    WHERE (mai.wCheckOutDateTime IS NOT NULL)
    --AND mai.wOverdue = 'Y'
    GROUP BY eit.wShowType,
		   mc.wLocation,
		   sym.wYearMonth
    ORDER BY sym.wYearMonth,
		   mc.wLocation;

    --SELECT * FROM #sOverdueCountList AS socl;

    /*****************************************CheckInTimes*****************************************/
	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wCompNo, wShowType, wPeriodCodeIn from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wCompNo, wShowType, wPeriodCodeIn from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wRollingHKD, wSetType from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wRollingHKD, wSetType from dbo.eRollTranDtl WITH (nolock)
	),
	cteAllForeignTranDtl AS (
		  SELECT wForeignTranRID, wCapital, wCapitalFxRate, wGameSite, wPeriodCodeIn, wAgentCodeIn, wCompNo, wStatusForeign FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT wForeignTranRID, wCapital, wCapitalFxRate, wGameSite, wPeriodCodeIn, wAgentCodeIn, wCompNo, wStatusForeign FROM arch.vwForeignTranDtl AS vftd
    )
    SELECT
	   cit.wCheckInTimes,
	   cit.wShowType,
	   cit.wYearMonth,
	   cit.wLocation,
	   cit.wMaxCapital
    INTO #sChkInTimesNMaxCap
    FROM
    (   SELECT
		  COUNT(DISTINCT ert.wTranNo) AS wCheckInTimes,
		  (CASE WHEN ISNULL(wShowType, '') IN ('', 'BX', 'E') THEN 'A' WHEN wShowType IN ('B', 'BG', 'BE') THEN 'B' END) AS wShowType,
		  stll.wYearMonth AS wYearMonth,
		  mc.wLocation,
		  MAX(CASE WHEN ertd.wSetType = 'KEY' THEN ertd.wRollingHKD ELSE 0 END) AS wMaxCapital
	   FROM cteAllRollTran AS ert
	   INNER JOIN cteAllRollTranDtl AS ertd ON ertd.wTranNo = ert.wTranNo
	   INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	   INNER JOIN #sTmpLevelList AS stll ON stll.wAgentCodeIn = ert.wAgentCodeIn AND (msp.wYear + msp.wMonth) = stll.wYearMonth
	   INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = ert.wCompNo
	   GROUP BY (CASE WHEN ISNULL(wShowType, '') IN ('', 'BX', 'E') THEN 'A' WHEN wShowType IN ('B', 'BG', 'BE') THEN 'B' END),
			  stll.wYearMonth,
			  mc.wLocation
	   UNION
	   SELECT
		  COUNT(DISTINCT rd.wForeignTranRID) AS wCheckInTimes,
		  'F' AS wShowType,
		  v.wYearMonth AS wYearMonth,
		  mc.wLocation,
		  MAX(rd.wCapital * rd.wCapitalFxRate) AS wMaxCapital
	   FROM cteAllForeignTranDtl AS rd
	   INNER JOIN dbo.mForeignGameSite mfgs ON rd.wGameSite = mfgs.wGameSiteCode
	   INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   INNER JOIN mCompany mc ON rd.wCompNo = mc.wCompNo
	   WHERE rd.wStatusForeign NOT IN ('4', '9')
	   GROUP BY v.wYearMonth,
			  mc.wLocation
    ) AS cit;

    /*******************************************Rolling Day*************************************************/

    SELECT mabrd.wDate,
           mabrd.wAgentCodeIn,
           mabrd.wCompNo,
           mabrd.wCageCodeIn,
           mabrd.wCurrCode,
           mabrd.wYearMth,
           mabrd.wRollingAPlay,
           mabrd.wRollingAPlayHKD,
           mabrd.wRollingKeyAPlay,
           mabrd.wRollingKeyAPlayHKD,
           mabrd.wRollingClosedAPlay,
           mabrd.wRollingClosedAPlayHKD,
           mabrd.wTelAPlay,
           mabrd.wTelAPlayHKD,
           mabrd.wRollingInstantSettledAPlay,
           mabrd.wRollingInstantSettledAPlayHKD,
           mabrd.wRollingAPlayTypeC,
           mabrd.wRollingAPlayTypeS,
           mabrd.wRollingAPlayTypeI,
           mabrd.wRollingAPlayTypeCI,
           mabrd.wRollingAPlayTypeMI,
           mabrd.wRollingAPlayTypeCHKD,
           mabrd.wRollingAPlayTypeSHKD,
           mabrd.wRollingAPlayTypeIHKD,
           mabrd.wRollingAPlayTypeCIHKD,
           mabrd.wRollingAPlayTypeMIHKD,
           mabrd.wRollingBPlay,
           mabrd.wRollingBPlayHKD,
           mabrd.wRollingKeyBPlay,
           mabrd.wRollingKeyBPlayHKD,
           mabrd.wRollingClosedBPlay,
           mabrd.wRollingClosedBPlayHKD,
           mabrd.wTelBPlay,
           mabrd.wTelBPlayHKD,
           mabrd.wRollingInstantSettledBPlay,
           mabrd.wRollingInstantSettledBPlayHKD,
           mabrd.wRollingBPlayTypeC,
           mabrd.wRollingBPlayTypeS,
           mabrd.wRollingBPlayTypeI,
           mabrd.wRollingBPlayTypeCI,
           mabrd.wRollingBPlayTypeMI,
           mabrd.wRollingBPlayTypeCHKD,
           mabrd.wRollingBPlayTypeSHKD,
           mabrd.wRollingBPlayTypeIHKD,
           mabrd.wRollingBPlayTypeCIHKD,
           mabrd.wRollingBPlayTypeMIHKD,
           mabrd.wForeignTran,
           mabrd.wForeignTranHKD,
           mabrd.wWinLossAPlay,
           mabrd.wWinLossAPlayHKD,
           mabrd.wWinLossTelAPlay,
           mabrd.wWinLossTelAPlayHKD,
           mabrd.wWinLossBPlay,
           mabrd.wWinLossBPlayHKD,
           mabrd.wWinLossTelBPlay,
           mabrd.wWinLossTelBPlayHKD,
           mabrd.wWinLossForeign,
           mabrd.wWinLossForeignHKD,
           mabrd.wUpdDt,
           mabrd.wRollingAPlay_WithoutInstant,
           mabrd.wRollingAPlayHKD_WithoutInstant,
           mabrd.wRollingAPlayTypeC_WithoutInstant,
           mabrd.wRollingAPlayTypeS_WithoutInstant,
           mabrd.wRollingAPlayTypeI_WithoutInstant,
           mabrd.wRollingAPlayTypeCI_WithoutInstant,
           mabrd.wRollingAPlayTypeMI_WithoutInstant,
           mabrd.wRollingAPlayTypeCHKD_WithoutInstant,
           mabrd.wRollingAPlayTypeSHKD_WithoutInstant,
           mabrd.wRollingAPlayTypeIHKD_WithoutInstant,
           mabrd.wRollingAPlayTypeCIHKD_WithoutInstant,
           mabrd.wRollingAPlayTypeMIHKD_WithoutInstant,
           mabrd.wRollingBPlay_WithoutInstant,
           mabrd.wRollingBPlayHKD_WithoutInstant,
           mabrd.wRollingBPlayTypeC_WithoutInstant,
           mabrd.wRollingBPlayTypeS_WithoutInstant,
           mabrd.wRollingBPlayTypeI_WithoutInstant,
           mabrd.wRollingBPlayTypeCI_WithoutInstant,
           mabrd.wRollingBPlayTypeMI_WithoutInstant,
           mabrd.wRollingBPlayTypeCHKD_WithoutInstant,
           mabrd.wRollingBPlayTypeSHKD_WithoutInstant,
           mabrd.wRollingBPlayTypeIHKD_WithoutInstant,
           mabrd.wRollingBPlayTypeCIHKD_WithoutInstant,
           mabrd.wRollingBPlayTypeMIHKD_WithoutInstant,
           mabrd.wEasyBetAPlay,
           mabrd.wEasyBetAPlayHKD,
           mabrd.wEasyBetBPlay,
           mabrd.wEasyBetBPlayHKD,
           mabrd.wEasyBetSettledAPlay,
           mabrd.wEasyBetSettledAPlayHKD,
           mabrd.wEasyBetSettledBPlay,
           mabrd.wEasyBetSettledBPlayHKD,
           mabrd.wTelAPlay_WithoutInstant,
           mabrd.wTelAPlayHKD_WithoutInstant,
           mabrd.wTelBPlay_WithoutInstant,
           mabrd.wTelBPlayHKD_WithoutInstant,
           mabrd.wEasyBetSettledAPlay_WithoutInstant,
           mabrd.wEasyBetSettledAPlayHKD_WithoutInstant,
           mabrd.wEasyBetSettledBPlay_WithoutInstant,
           mabrd.wEasyBetSettledBPlayHKD_WithoutInstant,
           mabrd.wRollingSecretPlay,
           mabrd.wRollingSecretPlayHKD,
           mabrd.wProgramRollingAPlay,
           mabrd.wProgramRollingAPlayHKD,
           mabrd.wProgramRollingBPlay,
           mabrd.wProgramRollingBPlayHKD,
           mabrd.wWinLossProgramAPlay,
           mabrd.wWinLossProgramAPlayHKD--,
           --mabrd.wRollingHiddenPlay,
           --mabrd.wRollingHiddenPlayHKD,
           --mabrd.wRollingAPlay_HiddenPlay,
           --mabrd.wRollingAPlayHKD_HiddenPlay,
           --mabrd.wRollingKeyAPlay_HiddenPlay,
           --mabrd.wRollingKeyAPlayHKD_HiddenPlay,
           --mabrd.wRollingClosedAPlay_HiddenPlay,
           --mabrd.wRollingClosedAPlayHKD_HiddenPlay,
           --mabrd.wRollingInstantSettledAPlay_HiddenPlay,
           --mabrd.wRollingInstantSettledAPlayHKD_HiddenPlay,
           --mabrd.wRollingInstantSettledBPlay_HiddenPlay,
           --mabrd.wRollingInstantSettledBPlayHKD_HiddenPlay,
           --mabrd.wRollingAPlay_WithoutInstant_HiddenPlay,
           --mabrd.wRollingAPlayHKD_WithoutInstant_HiddenPlay,
           --mabrd.wRollingAPlayTypeC_WithoutInstant_HiddenPlay,
           --mabrd.wRollingAPlayTypeS_WithoutInstant_HiddenPlay,
           --mabrd.wRollingAPlayTypeI_WithoutInstant_HiddenPlay,
           --mabrd.wRollingAPlayTypeCI_WithoutInstant_HiddenPlay,
           --mabrd.wRollingAPlayTypeMI_WithoutInstant_HiddenPlay,
           --mabrd.wRollingAPlayTypeCHKD_WithoutInstant_HiddenPlay,
           --mabrd.wRollingAPlayTypeSHKD_WithoutInstant_HiddenPlay,
           --mabrd.wRollingAPlayTypeIHKD_WithoutInstant_HiddenPlay,
           --mabrd.wRollingAPlayTypeCIHKD_WithoutInstant_HiddenPlay,
           --mabrd.wRollingAPlayTypeMIHKD_WithoutInstant_HiddenPlay,
           --mabrd.wRollingBPlay_WithoutInstant_HiddenPlay,
           --mabrd.wRollingBPlayHKD_WithoutInstant_HiddenPlay,
           --mabrd.wRollingBPlayTypeC_WithoutInstant_HiddenPlay,
           --mabrd.wRollingBPlayTypeS_WithoutInstant_HiddenPlay,
           --mabrd.wRollingBPlayTypeI_WithoutInstant_HiddenPlay,
           --mabrd.wRollingBPlayTypeCI_WithoutInstant_HiddenPlay,
           --mabrd.wRollingBPlayTypeMI_WithoutInstant_HiddenPlay,
           --mabrd.wRollingBPlayTypeCHKD_WithoutInstant_HiddenPlay,
           --mabrd.wRollingBPlayTypeSHKD_WithoutInstant_HiddenPlay,
           --mabrd.wRollingBPlayTypeIHKD_WithoutInstant_HiddenPlay,
           --mabrd.wRollingBPlayTypeCIHKD_WithoutInstant_HiddenPlay,
           --mabrd.wRollingBPlayTypeMIHKD_WithoutInstant_HiddenPlay,
           --mabrd.wProgramRollingAPlay_HiddenPlay,
           --mabrd.wProgramRollingAPlayHKD_HiddenPlay,
           --mabrd.wProgramRollingBPlay_HiddenPlay,
           --mabrd.wProgramRollingBPlayHKD_HiddenPlay,
           --mabrd.wWinLoss_HiddenPlay,
           --mabrd.wWinLossHKD_HiddenPlay,
           --mabrd.wWinLossProgram_HiddenPlay,
           --mabrd.wWinLossProgramHKD_HiddenPlay
    INTO #sRollingDay
    FROM dbo.mAgentBalRollingDay AS mabrd
    INNER JOIN #sTmpLevelList AS stll ON stll.wAgentCodeIn = mabrd.wAgentCodeIn AND mabrd.wYearMth = stll.wYearMonth;

    /*******************************************A/B Rolling*************************************************/

    SELECT *
    INTO #sRollTran
    FROM
    (   SELECT
		  MAX(scit.wCheckInTimes) AS wCheckInTimes,
		  SUM(srd.wRollingAPlayHKD) AS wTotRollAmt,
		  SUM(srd.wRollingAPlayTypeSHKD) AS wCashRollS,
		  SUM(srd.wRollingAPlayTypeCHKD) AS wCashRollC,
		  SUM(srd.wRollingAPlayTypeIHKD) AS wIOURoll,
		  SUM(srd.wRollingAPlayTypeCIHKD) AS wCIOURoll,
		  SUM(srd.wRollingAPlayTypeMIHKD) AS wMIOURoll,
		  'A' AS wShowType,
		  srd.wYearMth AS wYearMonth,
		  mc.wLocation,
		  MAX(scit.wMaxCapital) AS wMaxCapital
	   FROM #sRollingDay AS srd
	   INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = srd.wCompNo
	   LEFT JOIN #sChkInTimesNMaxCap AS scit ON scit.wLocation = mc.wLocation AND scit.wYearMonth = srd.wYearMth AND scit.wShowType = 'A'
	   GROUP BY srd.wYearMth,
			  mc.wLocation
	   UNION
	   SELECT
		  MAX(scit.wCheckInTimes) AS wCheckInTimes,
		  SUM(srd.wRollingBPlayHKD) AS wTotRollAmt,
		  SUM(srd.wRollingBPlayTypeSHKD) AS wCashRollS,
		  SUM(srd.wRollingBPlayTypeCHKD) AS wCashRollC,
		  SUM(srd.wRollingBPlayTypeIHKD) AS wIOURoll,
		  SUM(srd.wRollingBPlayTypeCIHKD) AS wCIOURoll,
		  SUM(srd.wRollingBPlayTypeMIHKD) AS wMIOURoll,
		  'B' AS wShowType,
		  srd.wYearMth AS wYearMonth,
		  mc.wLocation,
		  MAX(scit.wMaxCapital) AS wMaxCapital
	   FROM #sRollingDay AS srd
	   INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = srd.wCompNo
	   LEFT JOIN #sChkInTimesNMaxCap AS scit ON scit.wLocation = mc.wLocation AND scit.wYearMonth = srd.wYearMth AND scit.wShowType = 'B'
	   GROUP BY srd.wYearMth,
			  mc.wLocation
    ) AS abr;
    --SELECT
    --	*
    --FROM
    --	#sRollTran AS srt;
    --DROP TABLE #sRollTran;
    --RETURN;

    /******************************************Operate Rolling*************************************************/

    SELECT
	   COUNT(DISTINCT rd.wRefNo) AS wCheckInTimes,
	   SUM(ISNULL(scfr.wFxRate, (rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wRolling * (rd.wMutiplyPercentage / 100)) AS wTotRollAmt,
	   SUM((CASE WHEN rd.wCommType = 1 THEN ISNULL(scfr.wFxRate, (rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wRolling * (rd.wMutiplyPercentage / 100) ELSE 0 END)) AS wCashRollS,
	   0 AS wCashRollC,
	   SUM((CASE WHEN rd.wCommType <> 1 THEN ISNULL(scfr.wFxRate, (rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wRolling * (rd.wMutiplyPercentage / 100) ELSE 0 END)) AS wIOURoll,
	   0 AS wCIOURoll,
	   0 AS wMIOURoll,
	   --ISNULL(SUM(CAST(( rd.wCustFxRate * rd.wWinLoss * ( rd.wMutiplyPercentage / 100 ) ) AS NUMERIC(24, 10))), 0) AS wWinLossHKD,
	   'O' AS wShowType,
	   v.wYearMonth AS wYearMonth,
	   mc.wLocation,
	   MAX(rd.wCapital * rd.wCapitalFxRate) AS wMaxCapital
    INTO #sOperateTran
    FROM
	   --dbo.eOperateTranDtl rd
	   opt.eOPTranDtlSection rd --20170615 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
    INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
    INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
    INNER JOIN mCompany mc ON rd.wCompNo = mc.wCompNo
    LEFT JOIN #sCurrFxRate AS scfr ON scfr.wCurrCode = rd.wCustCurrCode AND scfr.wYearMth = v.wYearMonth
    WHERE rd.wStatusPlace = 2 AND rd.wStatusOperate = 11
    GROUP BY v.wYearMonth,
		   mc.wLocation;

    /*******************************************Game Site************************************************/

    WITH cteGameSiteCount AS
    (
	   SELECT
		  v.wYearMonth AS wYearMonth,
		  eftd.wGameSite,
		  COUNT(eftd.wGameSite) AS wGameSiteCount
	   FROM dbo.eForeignTranDtl eftd
	   INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = eftd.wPeriodCodeIn
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = eftd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   GROUP BY eftd.wGameSite,
			  v.wYearMonth
    ),
	    cteGameSiteMax AS
    (
	   SELECT gs.wYearMonth, MAX(gs.wGameSiteCount) AS wGameSiteMax FROM cteGameSiteCount gs GROUP BY gs.wYearMonth
    )
    SELECT
	   cteGameSiteCount.wYearMonth,
	   mlu.wTitle AS wGameSite
    INTO #sGameSiteCount
    FROM cteGameSiteCount
    INNER JOIN cteGameSiteMax ON cteGameSiteMax.wYearMonth = cteGameSiteCount.wYearMonth
    INNER JOIN dbo.mLookUp mlu ON mlu.wType = 'F_GAMESITE' AND mlu.wCode = cteGameSiteCount.wGameSite
    WHERE cteGameSiteCount.wGameSiteCount = cteGameSiteMax.wGameSiteMax;

    /*****************************************Foregin Rolling***************************************************/

    SELECT
	   MAX(scit.wCheckInTimes) AS wCheckInTimes,
	   SUM(srd.wForeignTranHKD) AS wTotRollAmt,
	   0 AS wCashRollS,
	   0 AS wCashRollC,
	   0 AS wIOURoll,
	   0 AS wCIOURoll,
	   0 AS wMIOURoll,
	   'F' AS wShowType,
	   srd.wYearMth AS wYearMonth,
	   mc.wLocation,
	   MAX(scit.wMaxCapital) AS wMaxCapital
    INTO #sForeignTran
    FROM #sRollingDay AS srd
	   INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = srd.wCompNo
	   LEFT JOIN #sChkInTimesNMaxCap AS scit ON scit.wLocation = mc.wLocation AND scit.wYearMonth = srd.wYearMth AND scit.wShowType = 'F'
	   GROUP BY srd.wYearMth,
			  mc.wLocation;

    /******************************************WinLoss*************************************************/

    WITH cteWinLoss AS
    (
	   /******************************************A Winloss*************************************************/
	   SELECT
		  (ISNULL(SUM(srd.wWinLossAPlayHKD), 0)) AS wWinLossHKD,
		  'A' AS wShowType,
		  srd.wYearMth AS wYearMonth,
		  mc.wLocation
	   FROM #sRollingDay AS srd
	   INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = srd.wCompNo
	   GROUP BY srd.wYearMth,
			  mc.wLocation
	   UNION
	   /******************************************B WinLoss*************************************************/
	   SELECT
		  (ISNULL(SUM(srd.wWinLossBPlayHKD), 0)) AS wWinLossHKD,
		  'B' AS wShowType,
		  srd.wYearMth AS wYearMonth,
		  mc.wLocation
	   FROM #sRollingDay AS srd
	   INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = srd.wCompNo
	   GROUP BY srd.wYearMth,
			  mc.wLocation
	   UNION
	   /******************************************Operate WinLoss*************************************************/
	   SELECT
		  (ISNULL(SUM(ISNULL(scfr.wFxRate, (rd.wCustFxRate / rd.wCustFxRateDiv)) * rd.wWinLoss * (rd.wMutiplyPercentage / 100)), 0)) AS wWinLossHKD,
		  'O' AS wShowType,
		  v.wYearMonth AS wYearMonth,
		  mc.wLocation
	   FROM
		  --dbo.eOperateTranDtl rd
		  opt.eOPTranDtlSection rd --20170615 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
	   INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
	   INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rd.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth
	   INNER JOIN mCompany mc ON rd.wCompNo = mc.wCompNo
	   LEFT JOIN #sCurrFxRate AS scfr ON scfr.wCurrCode = rd.wCustCurrCode AND scfr.wYearMth = v.wYearMonth
	   WHERE rd.wStatusPlace = 2 AND rd.wStatusOperate = 11
	   --AND rd.wRolling <> 0
	   GROUP BY v.wYearMonth,
			  mc.wLocation
	   UNION
	   /******************************************Foreign WinLoss*************************************************/
	   SELECT
		  (ISNULL(SUM(srd.wWinLossForeignHKD), 0)) AS wWinLossHKD,
		  'F' AS wShowType,
		  srd.wYearMth AS wYearMonth,
		  mc.wLocation
	   FROM #sRollingDay AS srd
	   INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = srd.wCompNo
	   GROUP BY srd.wYearMth,
			  mc.wLocation
    )
    SELECT
	   cteWinLoss.wWinLossHKD,
	   cteWinLoss.wShowType,
	   cteWinLoss.wYearMonth,
	   cteWinLoss.wLocation
    INTO #sWinLoss
    FROM cteWinLoss;

    --SELECT
    --	*
    --FROM
    --	#sWinLoss AS swl;

    /*********************************************Join All Rolling*****************************************************/


    WITH RollSum AS
    (
	   SELECT
		  srt.wCheckInTimes,
		  srt.wMaxCapital,
		  srt.wLocation,
		  ISNULL(SUM(wTotRollAmt), 0) AS wTotRollAmt,
		  ISNULL(SUM(wCashRollS), 0) AS wCashRollS,
		  ISNULL(SUM(wCashRollC), 0) AS wCashRollC,
		  ISNULL(SUM(wIOURoll), 0) AS wIOURoll,
		  ISNULL(SUM(wCIOURoll), 0) AS wCIOURoll,
		  ISNULL(SUM(wMIOURoll), 0) AS wMIOURoll,
		  --ISNULL(SUM(srt.wWinLossHKD), 0) AS wWinLossHKD,
		  srt.wShowType,
		  srt.wYearMonth
	   FROM #sRollTran AS srt
	   GROUP BY srt.wCheckInTimes,
			  srt.wMaxCapital,
			  srt.wLocation,
			  srt.wShowType,
			  srt.wYearMonth
	   UNION
	   SELECT
		  sot.wCheckInTimes,
		  sot.wMaxCapital,
		  sot.wLocation,
		  sot.wTotRollAmt,
		  sot.wCashRollS,
		  sot.wCashRollC,
		  sot.wIOURoll,
		  sot.wCIOURoll,
		  sot.wMIOURoll,
		  --sot.wWinLossHKD,
		  sot.wShowType,
		  sot.wYearMonth
	   FROM #sOperateTran AS sot
	   UNION
	   SELECT
		  sft.wCheckInTimes,
		  sft.wMaxCapital,
		  sft.wLocation,
		  sft.wTotRollAmt,
		  sft.wCashRollS,
		  sft.wCashRollC,
		  sft.wIOURoll,
		  sft.wCIOURoll,
		  sft.wMIOURoll,
		  --sft.wWinLossHKD,
		  sft.wShowType,
		  sft.wYearMonth
	   FROM #sForeignTran AS sft
    )
    SELECT
	   rs.wCheckInTimes,
	   rs.wMaxCapital,
	   rs.wTotRollAmt,
	   rs.wCashRollS,
	   rs.wCashRollC,
	   rs.wIOURoll,
	   rs.wCIOURoll,
	   rs.wMIOURoll,
	   ISNULL(swl.wWinLossHKD, 0) AS wWinLossHKD,
	   rs.wShowType,
	   rs.wYearMonth,
	   rs.wLocation
    INTO #sRollList
    FROM RollSum rs
    LEFT JOIN #sWinLoss AS swl ON swl.wLocation = rs.wLocation AND swl.wShowType = rs.wShowType AND swl.wYearMonth = rs.wYearMonth;

    /*********************************************IOU**************************************************/


    WITH cteIOUTran AS (
		  SELECT RowID, wAmountHKD, wBPlayRefNo, wPeriodCodeIn, wAgentCodeIn, wCompNo, wReturnType, wTranType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wAmountHKD, wBPlayRefNo, wPeriodCodeIn, wAgentCodeIn, wCompNo, wReturnType, wTranType FROM arch.vwIOUTran AS vit
    ),  
	cteAllSpecialIOUTran AS (
		SELECT RowID, wAmountHKD, wPeriodCodeIn, wAgentCodeIn, wCompNo, wReturnType, wTranType FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAmountHKD, wPeriodCodeIn, wAgentCodeIn, wCompNo, wReturnType, wTranType FROM arch.vwSpecialIOUTran AS vsit
	), 
	cteNormalIOUTran AS
    (
	   SELECT
		  SUM(rtn.wAmountHKD) AS wRtnAmtHKD,
		  (CASE WHEN ISNULL(rtn.wBPlayRefNo, '') = '' THEN 'A' ELSE 'B' END) AS wShowType,
		  'N' AS wRefTable,
		  v.wYearMonth,
		  mc.wLocation
	   FROM cteIOUTran rtn
	   INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = rtn.wPeriodCodeIn
	   INNER JOIN #sTmpLevelList v ON (v.wAgentCodeIn = rtn.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth)
	   INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = rtn.wCompNo
	   INNER JOIN mAgent ag ON rtn.wAgentCodeIn = ag.wAgentCodeIn
	   LEFT JOIN mAgent ag2 ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
	   LEFT JOIN #TmpExcludeAgentLst at ON at.rAgentCodeIn = rtn.wAgentCodeIn AND at.rCompNo = rtn.wCompNo
	   WHERE rtn.wTranType IN ('SR', 'IR', 'CIR','PR') AND rtn.wReturnType = 'C' AND (at.rAgentCodeIn IS NULL OR ag.wLineGrp = '' OR ag.wViewGrp = '')
	   GROUP BY (CASE WHEN ISNULL(rtn.wBPlayRefNo, '') = '' THEN 'A' ELSE 'B' END),
			  mc.wLocation,
			  v.wYearMonth
    ),
	    cteSpecialIOUTran AS
    (
	   SELECT
		  SUM(rtn.wAmountHKD) AS wRtnAmtHKD,
		  'A' AS wShowType,
		  'S' AS wRefTable,
		  v.wYearMonth,
		  mc.wLocation
	   FROM cteAllSpecialIOUTran rtn
	   INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = rtn.wPeriodCodeIn
	   INNER JOIN #sTmpLevelList v ON (v.wAgentCodeIn = rtn.wAgentCodeIn AND (msp.wYear + msp.wMonth) = v.wYearMonth)
	   INNER JOIN dbo.mCompany AS mc ON mc.wCompNo = rtn.wCompNo
	   INNER JOIN mAgent ag ON rtn.wAgentCodeIn = ag.wAgentCodeIn
	   LEFT JOIN mAgent ag2 ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
	   LEFT JOIN #TmpExcludeAgentLst at ON at.rAgentCodeIn = rtn.wAgentCodeIn AND at.rCompNo = rtn.wCompNo
	   WHERE
		  --rtn.wType IN ( 'F', 'Y' ) AND 
		  rtn.wReturnType = 'C' AND rtn.wTranType IN ('SR', 'IR', 'CIR', 'TSR', 'CWR') AND (at.rAgentCodeIn IS NULL OR ag.wLineGrp = '')
	   GROUP BY mc.wLocation,
			  v.wYearMonth
    ),
	    cteAllIOUTran AS
    (
	   SELECT
		  cteNormalIOUTran.wRtnAmtHKD,
		  cteNormalIOUTran.wShowType,
		  cteNormalIOUTran.wRefTable,
		  cteNormalIOUTran.wYearMonth,
		  cteNormalIOUTran.wLocation
	   FROM cteNormalIOUTran
	   UNION
	   SELECT
		  (CASE WHEN @sSHRInterfaceOn = 'Y' THEN cteSpecialIOUTran.wRtnAmtHKD ELSE 0 END) AS wRtnAmtHKD,
		  cteSpecialIOUTran.wShowType,
		  cteSpecialIOUTran.wRefTable,
		  cteSpecialIOUTran.wYearMonth,
		  cteSpecialIOUTran.wLocation
	   FROM cteSpecialIOUTran
    )
    INSERT INTO #MarkerReturnTypeList (	  wRtnAmtHKD,
								  wShowType,
								  wYearMonth,
								  wLocation
							   )
    SELECT
	   SUM(cteAllIOUTran.wRtnAmtHKD),
	   cteAllIOUTran.wShowType,
	   cteAllIOUTran.wYearMonth,
	   cteAllIOUTran.wLocation
    FROM cteAllIOUTran
    GROUP BY cteAllIOUTran.wShowType,
		   cteAllIOUTran.wYearMonth,
		   cteAllIOUTran.wLocation;

    --SELECT
    --	*
    --FROM
    --	#MarkerReturnTypeList;


    /********************************************Testing*****************************************************/
    --WITH	cteNormalIOUTran
    --		  AS (
    --			   SELECT
    --				rtn.wAmountHKD AS wRtnAmtHKD,
    --				( CASE WHEN ISNULL(rtn.wBPlayRefNo, '') = '' THEN 'A'
    --					   ELSE 'B'
    --				  END ) AS wShowType,
    --				'N' AS wRefTable,
    --				v.wYearMonth,
    --				mc.wLocation
    --			   FROM
    --				eIOUTran rtn
    --				INNER JOIN eIOUTran iou
    --				ON rtn.wRefNo = iou.wRefNo
    --				   AND iou.wTranType IN ( 'SO', 'IO', 'CIO' )
    --				INNER JOIN #sTmpLevelList v
    --				ON ( v.wAgentCodeIn = rtn.wAgentCodeIn
    --					 AND CONCAT(LEFT(CAST(rtn.wCurDateTime AS VARCHAR(10)), 4), SUBSTRING(CAST(rtn.wCurDateTime AS VARCHAR(10)), 6, 2)) = v.wYearMonth )
    --				INNER JOIN dbo.mCompany AS mc
    --				ON mc.wCompNo = rtn.wCompNo
    --				INNER JOIN mAgent ag
    --				ON rtn.wAgentCodeIn = ag.wAgentCodeIn
    --				LEFT JOIN mAgent ag2
    --				ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
    --				LEFT JOIN #TmpExcludeAgentLst at
    --				ON at.rAgentCodeIn = rtn.wAgentCodeIn
    --				   AND at.rCompNo = rtn.wCompNo
    --			   WHERE
    --				rtn.wTranType IN ( 'SR', 'IR', 'CIR' )
    --				AND rtn.wReturnType = 'C'
    --				AND ( iou.wTranType IN ( 'IO', 'CIO' )
    --					  OR ( iou.wTranType IN ( 'SO' )
    --						   AND ag2.wShareLevel = ag.wShareLevel )
    --					  OR ag2.wShareLevel IS NULL )
    --				AND ( at.rAgentCodeIn IS NULL
    --					  OR ag.wLineGrp = ''
    --					  OR ag.wViewGrp = '' )
    --			 ),
    --		cteSpecialIOUTran
    --		  AS (
    --			   SELECT
    --				rtn.wAmountHKD AS wRtnAmtHKD,
    --				'A' AS wShowType,
    --				'S' AS wRefTable,
    --				v.wYearMonth,
    --				mc.wLocation
    --			   FROM
    --				eSpecialIOUTran rtn
    --				INNER JOIN eSpecialIOUTran iou
    --				ON rtn.wType = iou.wType
    --				   AND rtn.wRefNo = iou.wRefNo
    --				   AND iou.wTranType IN ( 'SO', 'IO', 'CIO', 'TSO', 'CWO' )
    --				INNER JOIN #sTmpLevelList v
    --				ON ( v.wAgentCodeIn = rtn.wAgentCodeIn
    --					 AND CONCAT(LEFT(CAST(rtn.wCurDateTime AS VARCHAR(10)), 4), SUBSTRING(CAST(rtn.wCurDateTime AS VARCHAR(10)), 6, 2)) = v.wYearMonth )
    --				INNER JOIN dbo.mCompany AS mc
    --				ON mc.wCompNo = rtn.wCompNo
    --				INNER JOIN mAgent ag
    --				ON rtn.wAgentCodeIn = ag.wAgentCodeIn
    --				LEFT JOIN mAgent ag2
    --				ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
    --				LEFT JOIN #TmpExcludeAgentLst at
    --				ON at.rAgentCodeIn = rtn.wAgentCodeIn
    --				   AND at.rCompNo = rtn.wCompNo
    --			   WHERE
    --				rtn.wType IN ( 'F', 'Y' )
    --				AND rtn.wReturnType = 'C'
    --				AND rtn.wTranType IN ( 'SR', 'IR', 'CIR', 'TSR', 'CWR' )
    --				AND ( iou.wTranType IN ( 'IO', 'CIO' )
    --					  OR ( iou.wTranType IN ( 'SO', 'TSO', 'CWO' )
    --						   AND ag2.wShareLevel = ag.wShareLevel )
    --					  OR ag2.wShareLevel IS NULL )
    --				AND ( at.rAgentCodeIn IS NULL
    --					  OR ag.wLineGrp = '' )
    --			 ),
    --		cteAllIOUTran
    --		  AS (
    --			   SELECT
    --				cteNormalIOUTran.wRtnAmtHKD,
    --				cteNormalIOUTran.wShowType,
    --				cteNormalIOUTran.wRefTable,
    --				cteNormalIOUTran.wYearMonth,
    --				cteNormalIOUTran.wLocation
    --			   FROM
    --				cteNormalIOUTran
    --			   UNION
    --			   SELECT
    --				( CASE WHEN @sSHRInterfaceOn = 'Y' THEN cteSpecialIOUTran.wRtnAmtHKD
    --					   ELSE 0
    --				  END ) AS wRtnAmtHKD,
    --				cteSpecialIOUTran.wShowType,
    --				cteSpecialIOUTran.wRefTable,
    --				cteSpecialIOUTran.wYearMonth,
    --				cteSpecialIOUTran.wLocation
    --			   FROM
    --				cteSpecialIOUTran
    --			 )
    --	SELECT
    --		*
    --	FROM
    --		cteAllIOUTran;

    /*****************************************Return Result Below***********************************************/

    SELECT
	   ISNULL(srl.wCheckInTimes, 0) AS wCheckInTimes,
	   ISNULL(srl.wMaxCapital, 0) AS wMaxCapital,
	   ISNULL(srl.wTotRollAmt, 0) AS wTotRollAmt,
	   ISNULL(srl.wCashRollS, 0) AS wCashRollS,
	   ISNULL(srl.wCashRollC, 0) AS wCashRollC,
	   ISNULL(srl.wIOURoll, 0) AS wIOURoll,
	   ISNULL(srl.wCIOURoll, 0) AS wCIOURoll,
	   ISNULL(srl.wMIOURoll, 0) AS wMIOURoll,
	   ISNULL(srl.wWinLossHKD, 0) AS wWinLossHKD,
	   ISNULL(mrtl.wRtnAmtHKD, 0) AS wRtnAmtHKD,
	   ISNULL(socl.wOverdueCount, 0) AS wOverdueCount,
	   ISNULL(ISNULL(srl.wShowType, mrtl.wShowType), socl.wShowType) AS wShowType,
	   ISNULL(ISNULL(srl.wYearMonth, mrtl.wYearMonth), socl.wYearMonth) AS wYearMonth,
	   ISNULL(ISNULL(srl.wLocation, mrtl.wLocation), socl.wLocation) AS wLocation,
	   sgsc.wGameSite
    FROM #sRollList AS srl
    FULL JOIN #MarkerReturnTypeList AS mrtl ON mrtl.wLocation = srl.wLocation AND mrtl.wShowType = srl.wShowType AND mrtl.wYearMonth = srl.wYearMonth
    FULL JOIN #sOverdueCountList AS socl ON socl.wLocation = srl.wLocation AND socl.wShowType = srl.wShowType AND socl.wYearMonth = srl.wYearMonth
    LEFT JOIN #sGameSiteCount AS sgsc ON sgsc.wYearMonth = srl.wYearMonth AND srl.wShowType = 'F'
    ORDER BY wYearMonth,
		   wShowType,
		   wLocation;

    IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
	   DROP TABLE #sTmpLevelList;
    IF OBJECT_ID('tempdb..#sTmpLevelListown') IS NOT NULL
	   DROP TABLE #sTmpLevelListOwn;
    IF OBJECT_ID('tempdb..#sYearMonth') IS NOT NULL
	   DROP TABLE #sYearMonth;
    IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
	   DROP TABLE #sRollTran;
    IF OBJECT_ID('tempdb..#sOperateTran') IS NOT NULL
	   DROP TABLE #sOperateTran;
    IF OBJECT_ID('tempdb..#sForeignTran') IS NOT NULL
	   DROP TABLE #sForeignTran;
    IF OBJECT_ID('tempdb..#sGameSiteCount') IS NOT NULL
	   DROP TABLE #sGameSiteCount;
    IF OBJECT_ID('tempdb..#sYearMonth') IS NOT NULL
	   DROP TABLE #sYearMonth;
    IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
	   DROP TABLE #sRollList;
    IF OBJECT_ID('tempdb..#sCheckInList') IS NOT NULL
	   DROP TABLE #sCheckInList;
    IF OBJECT_ID('tempdb..#MarkerReturnTypeList') IS NOT NULL
	   DROP TABLE #MarkerReturnTypeList;
    IF OBJECT_ID('tempdb..#sOverdueCountList') IS NOT NULL
	   DROP TABLE #sOverdueCountList;
    IF OBJECT_ID('tempdb..#sCurrFxRate') IS NOT NULL
	   DROP TABLE #sCurrFxRate;
    IF OBJECT_ID('tempdb..#sWinLoss') IS NOT NULL
	   DROP TABLE #sWinLoss;
    IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
	   DROP TABLE #TmpExcludeAgentLst;
    IF OBJECT_ID('tempdb..#sChkInTimesNMaxCap') IS NOT NULL
	   DROP TABLE #sChkInTimesNMaxCap;
END;



GO
