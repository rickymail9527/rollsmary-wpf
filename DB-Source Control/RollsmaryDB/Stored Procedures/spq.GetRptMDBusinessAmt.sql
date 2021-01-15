SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDBusinessAmt]
/*
	版面:	報表->MD業績報表
	Remark:
	exec [spq].[GetRptMDBusinessAmt]
	exec [test].[GetRptMDBusinessAmt] 
*/

-----------------------------------------------
AS
BEGIN
    SET NOCOUNT ON;
    --DECLARE @Result Table(
    --	wAgentCodeIn VARCHAR(14),
    --	wYearMth VARCHAR(6),
    --	wAmtType VARCHAR(10),
    --	wRollingAmt DECIMAL(18, 4)
    --)
    --SELECT * FROM @Result

    -------------------------------------------------
    CREATE TABLE #sTmpAgentList (
	   wAgentCodeIn VARCHAR(14),
	   wReportType	 INT
    );

    CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14)
    );

    CREATE TABLE #sTmpAgentType (
	   wAgentCodeIn	VARCHAR(14),
	   wAgentCount		INT,
	   wGamblersCount	INT,
	   wAgentCapital	NUMERIC(22, 4),
	   wGamblersCapital NUMERIC(22, 4),
	   wAgentType		VARCHAR(15)
    );

    CREATE TABLE #Result (
	   --wReportType INT,
	   wAgentCodeIn VARCHAR(14),
	   wYearMth	 VARCHAR(6),
	   wAmtType	 VARCHAR(10),
	   wRollingAmt	 DECIMAL(18, 4)
    );
    -----------------------------------------------
    DECLARE
	   @sCurYearMth  VARCHAR(6),
	   @sCount	  INT	  = 0,
	   @sAgentLvl	  INT,
	   @sGrpAgentLvl INT;

    DECLARE @StartYearMTH DATE = DATEADD(MONTH, -3, GETDATE());
    DECLARE @LastYearMTH DATE = GETDATE();
    --DECLARE @StartYearMTH  DATE = '20150701'
    --DECLARE @LastYearMTH DATE = '20151001'

    CREATE TABLE #tmpShowYear (
	   RowID	  INT,
	   wYearMth VARCHAR(6)
    );
    --Get Show Year
    WITH cteDateRange AS
    (
	   SELECT 0 AS RowID, @StartYearMTH AS dt
	   UNION ALL
	   SELECT RowID + 1, DATEADD(MM, 1, dt)FROM cteDateRange s WHERE DATEADD(MM, 1, dt) <= @LastYearMTH
    )
    INSERT INTO #tmpShowYear (   RowID,
						   wYearMth
					    )
    SELECT
	   RowID,
	   CAST(dt AS VARCHAR(4)) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(dt)), 2) AS wYearMTH
    FROM cteDateRange;

    --Get Currency Rate
    CREATE TABLE #tmpCurrRate (
	   wCurrCode VARCHAR(3),
	   wYearMth  VARCHAR(6),
	   wFxRate   DECIMAL(18, 6)
    );

    INSERT INTO #tmpCurrRate (   wCurrCode,
						   wYearMth,
						   wFxRate
					    )
    SELECT
	   cp2.wCurrCode,
	   cp2.wYearMth,
	   ISNULL(cp1.wFxRate, cp2.wFxRate)
    FROM
	   (	  SELECT
			 wCurrCode,
			 sy.wYearMth,
			 wFxRate
		  FROM mCurrencyPeriod cp,
			  #tmpShowYear sy
		  WHERE wToCurrCode = 'HKD' AND wType = 'DEFAULT'
	   ) AS cp2
    LEFT JOIN
	   (	  SELECT
			 cp.wCurrCode,
			 cp.wYearMth,
			 cp.wFxRate
		  FROM mCurrencyPeriod cp
		  INNER JOIN #tmpShowYear sy ON cp.wYearMth = sy.wYearMth
		  WHERE wToCurrCode = 'HKD' AND wType = 'MONTH'
	   ) AS cp1 ON cp1.wCurrCode = cp2.wCurrCode AND cp2.wYearMth = cp1.wYearMth;

    --Agent List
    INSERT INTO #sTmpAgentList (	wAgentCodeIn,
							wReportType
						 )
    SELECT DISTINCT
	   ag.wAgentCodeIn,
	   0
    FROM mAgent ag
    INNER JOIN mAgentBal ab ON ag.wAgentCodeIn = ab.wAgentCodeIn
    WHERE ag.wType = 'AGENT' AND ag.wStatus = 'A';

    ------------------------------------------------------------------------------------------------
    DECLARE @CountMth INT;
    SELECT @CountMth = COUNT(*)FROM #tmpShowYear;
    SET @sCount = 0;
    WHILE (@sCount < @CountMth)
    --WHILE (@sCount <= 0)
    BEGIN
	   --本戶連下線
	   SELECT @sCurYearMth = wYearMth FROM #tmpShowYear WHERE RowID = @sCount;

	   --Agent level list
	   TRUNCATE TABLE #sTmpGrpLevelList;

	   INSERT #sTmpGrpLevelList
	   SELECT
		  mal.wAgentCodeIn,
		  mal.wLvlAgentCodeIn
	   FROM mAgentLevel mal
	   INNER JOIN #sTmpAgentList al ON mal.wLvlAgentCodeIn = al.wAgentCodeIn
	   WHERE wEffectYearMth <= @sCurYearMth AND (wExpireYearMth = '' OR wExpireYearMth >= @sCurYearMth);

	   --M轉碼(萬)
	   INSERT INTO #Result
	   SELECT
		  tl.wLvlAgentCodeIn,
		  @sCurYearMth,
		  'Roll_M',
		  ISNULL(
				  SUM(mabrd.wRollingAPlayTypeSHKD + mabrd.wRollingAPlayTypeIHKD + mabrd.wRollingAPlayTypeCIHKD + mabrd.wRollingBPlayTypeSHKD + mabrd.wRollingBPlayTypeIHKD
					 + mabrd.wRollingBPlayTypeCIHKD
					), 0
			   )
	   FROM dbo.mAgentBalRollingDay AS mabrd
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   WHERE mabrd.wYearMth = @sCurYearMth
	   GROUP BY tl.wLvlAgentCodeIn;

	   INSERT INTO #Result
	   SELECT
		  tl.wLvlAgentCodeIn,
		  @sCurYearMth,
		  'Roll_M_F',
		  ISNULL(SUM(mabrd.wForeignTranHKD), 0)
	   FROM dbo.mAgentBalRollingDay AS mabrd
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   WHERE mabrd.wYearMth = @sCurYearMth
	   GROUP BY tl.wLvlAgentCodeIn;

	   --現金轉碼(萬)
	   INSERT INTO #Result
	   SELECT
		  tl.wLvlAgentCodeIn,
		  @sCurYearMth,
		  'Roll_Cash',
		  ISNULL(SUM(mabrd.wRollingAPlayTypeCHKD + mabrd.wRollingAPlayTypeMIHKD + mabrd.wRollingBPlayTypeCHKD + mabrd.wRollingBPlayTypeMIHKD), 0) AS wRollRatio
	   FROM dbo.mAgentBalRollingDay AS mabrd
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   WHERE mabrd.wYearMth = @sCurYearMth
	   GROUP BY tl.wLvlAgentCodeIn;

	   --澳門區人民幣轉碼(萬)
	   INSERT INTO #Result
	   SELECT
		  tl.wLvlAgentCodeIn,
		  @sCurYearMth,
		  'Roll_CNY',
		  ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD), 0)
	   FROM dbo.mAgentBalRollingDay AS mabrd
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   LEFT JOIN mCompany c ON c.wCompNo = mabrd.wCompNo
	   LEFT JOIN mCage cg ON cg.wCageCodeIn = mabrd.wCageCodeIn
	   WHERE mabrd.wCurrCode = 'CNY' AND c.wLocationGrp = 'mac01' AND mabrd.wYearMth = @sCurYearMth
	   GROUP BY tl.wLvlAgentCodeIn;

	   --營運轉碼(萬)
	   INSERT INTO #Result
	   SELECT
		  gl.wLvlAgentCodeIn,
		  @sCurYearMth,
		  'Roll_Y',
		  SUM((wMutiplyPercentage / 100 * wRolling * cr.wFxRate))
	   --FROM eOperateTranDtl od	--20170614 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
	   FROM opt.eOPTranDtlSection od
	   INNER JOIN #sTmpGrpLevelList gl ON od.wAgentCodeIn = gl.wAgentCodeIn
	   INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = od.wPeriodCodeIn
	   LEFT JOIN #tmpCurrRate cr ON od.wCustCurrCode = cr.wCurrCode AND cr.wYearMth = @sCurYearMth
	   WHERE (msp.wYear + msp.wMonth) = @sCurYearMth
	   GROUP BY gl.wLvlAgentCodeIn;

	   --SELECT * FROM #Result AS r;

	   --DECLARE @sUseArch VARCHAR(1)
	   --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sCurYearMth, '01'))

	   DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sCurYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	   --入場平均本金
	   ;WITH cteAllRollTran AS
		(
			Select RowID, wPeriodCodeIn, wAgentCodeIn from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wPeriodCodeIn, wAgentCodeIn from dbo.eRollTran WITH (nolock)
		), cteRollTranCount AS
	   (
		  SELECT
			 tl.wLvlAgentCodeIn,
			 COUNT(1) AS wRollCnt
		  FROM cteAllRollTran AS ert
		  INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = ert.wAgentCodeIn
		  WHERE (msp.wYear + msp.wMonth) = @sCurYearMth
		  GROUP BY tl.wLvlAgentCodeIn
	   )
	   INSERT INTO #Result
	   SELECT
		  tl.wLvlAgentCodeIn,
		  @sCurYearMth,
		  'In_Amt',
		  CASE WHEN ISNULL(SUM(rtc.wRollCnt), 0) <> 0 THEN SUM(mabrd.wRollingKeyAPlayHKD + mabrd.wRollingKeyBPlayHKD) / SUM(rtc.wRollCnt) ELSE 0 END
	   FROM dbo.mAgentBalRollingDay AS mabrd
	   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   INNER JOIN cteRollTranCount rtc ON rtc.wLvlAgentCodeIn = tl.wLvlAgentCodeIn
	   WHERE mabrd.wYearMth = @sCurYearMth
	   GROUP BY tl.wLvlAgentCodeIn;

	   --入場次數
	   ;WITH cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wSeqNo, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wSeqNo, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		)
	   INSERT INTO #Result
	   SELECT
		  gl.wLvlAgentCodeIn,
		  @sCurYearMth,
		  'In_Count',
		  COUNT(*)
	   FROM cteAllRollTranDtl rd
	   INNER JOIN #sTmpGrpLevelList gl ON rd.wAgentCodeIn = gl.wAgentCodeIn
	   WHERE rd.wSeqNo = 1 AND (rd.wYear + rd.wMonth) = @sCurYearMth
	   GROUP BY gl.wLvlAgentCodeIn;

	   --市場系數
	   INSERT INTO #Result
	   ----Select * from #tmpShowYear left join
	   SELECT DISTINCT '', @sCurYearMth, 'MD_Rate', 100;
	   --FROM #sTmpGrpLevelList gl

	   ---------------------------------------------------------------------------------------
	   SET @sCount = @sCount + 1;
    END;

    SELECT * FROM #Result ORDER BY wAgentCodeIn, wYearMth, wAmtType;

    ------------------------------------------------------------------------------------------------
    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
	   DROP TABLE #tmpCurrRate;
    IF OBJECT_ID('tempdb..#tmpShowYear') IS NOT NULL
	   DROP TABLE #tmpShowYear;
    IF OBJECT_ID('tempdb..#sTmpAgentType') IS NOT NULL
	   DROP TABLE #sTmpAgentType;
    IF OBJECT_ID('tempdb..#Result') IS NOT NULL
	   DROP TABLE #Result;


END;
GO
