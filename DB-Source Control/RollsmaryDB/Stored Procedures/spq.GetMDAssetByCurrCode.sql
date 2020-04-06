SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDAssetByCurrCode] (
    /*		

		EXEC [spq].[GetMDAssetByCurrCode] '1000010180', '2015', '10';

	*/
    @pAgentCodeIn AS VARCHAR(14),
    @pYear AS		 VARCHAR(4),
    @pMonth AS		 VARCHAR(2)
)
AS
    --DECLARE
    --    @pAgentCodeIn AS VARCHAR(14) = '4000029818',
    --    @pYear AS		 VARCHAR(4)  = '2018',
    --    @pMonth AS		 VARCHAR(2)  = '06';



    BEGIN
	   SET NOCOUNT ON;

	      -- Jay: Clone for VS get DataStructure ------
	   /*
    DECLARE @sRtnLst TABLE
    (
    	   RowID				 BIGINT,
	   wCompNo			 INT,
	   wCageCodeIn			 VARCHAR(14),
	   wLocation			 VARCHAR(50),
	   wCurrCode			 VARCHAR(3),
	   wCurrCName			 NVARCHAR(20),
	   wAgentCodeIn		 VARCHAR(14),
	   wIOUPenalty			 NUMERIC(18, 4) DEFAULT 0,
	   wBAmount			 NUMERIC(18, 4) DEFAULT 0,	   
	   wCapitalAmt		 NUMERIC(18, 4) DEFAULT 0,
	   wMthInterestAmt		 NUMERIC(18, 4) DEFAULT 0,
	   wHoldChipAmt		 NUMERIC(18, 4) DEFAULT 0,
	   wCreditAmt		      NUMERIC(18, 4) DEFAULT 0
	)
	SELECT * FROM @sRtnLst
	RETURN;
	--*/

	   DECLARE @sYearMth VARCHAR(6) = CONCAT(@pYear, @pMonth);

	   DECLARE @sUseArch VARCHAR(1);
	   SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01');

	
	   -- End ---------------------------------------
	   CREATE TABLE #RtnList (
		  RowID		   BIGINT,
		  wCompNo		   INT,
		  wCageCodeIn	   VARCHAR(14),
		  wLocation	   VARCHAR(50),
		  wCurrCode	   VARCHAR(3),
		  wCurrCName	   NVARCHAR(20),
		  wAgentCodeIn	   VARCHAR(14),
		  wIOUPenalty	   NUMERIC(18, 4) DEFAULT 0,
		  wBAmount	   NUMERIC(18, 4) DEFAULT 0,
		  wCapitalAmt	   NUMERIC(18, 4) DEFAULT 0,
		  wMthInterestAmt NUMERIC(18, 4) DEFAULT 0,
		  wHoldChipAmt	   NUMERIC(18, 4) DEFAULT 0,
		  wCreditAmt	   NUMERIC(18, 4) DEFAULT 0
	   );


	   --SELECT * FROM @sRtnLst
	   -- SHR_MODE ----------------------------------------------------------------	
	   CREATE TABLE #sTmpLevelList (wAgentCodeIn VARCHAR(14));

	   DECLARE
		  @sSHRInterfaceOn VARCHAR(1)	    = 'N',
		  @sIntroducer	    NVARCHAR(100)  = '',
		  @sHoldChipAmt    NUMERIC(18, 4) = 0,
		  @sBonusPoints    NUMERIC(18, 4) = 0;

	   CREATE TABLE #sCurrRate (
		  wCurrCode	  VARCHAR(3),
		  wFxRate		  NUMERIC(12, 6),
		  wFxRateMonth	  NUMERIC(12, 6),
		  wFxRateDefault NUMERIC(12, 6)
	   );

	   INSERT INTO #sTmpLevelList
	   SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y');


	   --Get Agent 
	   CREATE TABLE #tmpAgentLvl (
		  wAgentCodeIn		VARCHAR(14),
		  wAgentLevel		INT,
		  wUpLvlAgentCodeIn VARCHAR(14)
	   );
	   CREATE INDEX tmpAgentLvl_idx
	   ON #tmpAgentLvl
	   (
		  wAgentCodeIn ASC,
		  wAgentLevel ASC
	   );

	   INSERT INTO #tmpAgentLvl
	   SELECT
		  lv.wAgentCodeIn,
		  ag.wAgentLevel,
		  ag.wUpLvlAgentCodeIn
	   FROM dbo.mAgentLevel lv
	   INNER JOIN dbo.mAgent ag ON lv.wAgentCodeIn = ag.wAgentCodeIn
	   WHERE lv.wLvlAgentCodeIn = @pAgentCodeIn
		    AND lv.wExpireYearMth = '';

	   ----------------------------------------------------------------------------
	   ----------wHoldChipAmt
	   CREATE TABLE #tmpHoldChipAmt (
		  wAgentCodeIn VARCHAR(14),
		  wCurrCode	VARCHAR(3),
		  wHoldChipAmt NUMERIC(18, 4) DEFAULT 0
	   );

	   INSERT INTO #tmpHoldChipAmt
	   SELECT
		  wAgentCodeIn,
		  wCurrCode,
		  SUM(wHoldChipAmt) AS wHoldChipAmt
	   FROM dbo.mAgentBal
	   WHERE wAgentCodeIn = @pAgentCodeIn
	   GROUP BY wAgentCodeIn,
			  wCurrCode;

	   --SELECT * FROM #tmpHoldChipAmt thca
	   ----------------------------------------------------------------------------

	   DECLARE
		  @sPrvYearMth	    VARCHAR(6),
		  @sPrvMthEndExist VARCHAR(1),
		  @sLineGrp	    NVARCHAR(10);
	   DECLARE @sCutOffDate DATETIME;
	   --

	   --- In ('V','P','Q','F')		
	   --Select @sLineGrp = (CASE WHEN wLineGrp In ('V','P','Q','F') THEN wLineGrp ELSE '' END)  
	   --		From mAgent Where wAgentCodeIn = @pAgentCodeIn	
	   SELECT @sLineGrp = g.wLineGrp
	   FROM dbo.mAgent m
	   INNER JOIN (SELECT wLineGrp FROM dbo.fnSettleExcludeLineGrp('', @sYearMth, '') ) g ON g.wLineGrp = m.wLineGrp
	   WHERE m.wAgentCodeIn = @pAgentCodeIn;

	   IF (@sLineGrp IS NULL)
	   BEGIN
		  SET @sLineGrp = '';
	   END;

	   --- Check Month End Exist 
	   -- (if Previous Month End haven't Run, don't show BF Drink of Next Month, Prevent confuse of using Remain BF Drink at Day 1-6)
	   --SET @sPrvYearMth = Convert(VARCHAR(6), DATEADD(month, - 1, CONVERT(DATETIME, Left(@sYearMth, 4) + '/' + Right(@sYearMth, 2) + '/01')), 112)
	   SET @sPrvYearMth = CONVERT(VARCHAR(6), DATEADD(MONTH, -1, CONVERT(DATETIME, @sYearMth + '01', 112)), 112);

	   IF (@sYearMth <= '201206')
		  SET @sPrvMthEndExist = 'Y';
	   ELSE
	   BEGIN
		  SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sPrvYearMth, '01'));
		  WITH cteAllSettleTran AS
		  (
			 SELECT wYearMth, wSettleLineGrp FROM dbo.eSettleTran AS est
			 UNION ALL
			 SELECT wYearMth, wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArch = 'Y'
		  )
		  SELECT @sPrvMthEndExist = (CASE WHEN COUNT(*) > 0 THEN 'Y' ELSE 'N' END)
		  FROM cteAllSettleTran
		  WHERE wYearMth = @sPrvYearMth
			   AND wSettleLineGrp = @sLineGrp;

		  -- For V Line, because no settlement Tran until now
		  IF @sLineGrp = 'V'
			 SET @sPrvMthEndExist = 'Y';
	   END;

	   -- Get Current Date of Shift
	   --Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	   SET @sCutOffDate = CONVERT(DATE, GETDATE());

	   INSERT INTO #sCurrRate
	   SELECT
		  mc.wCurrCode,
		  (	 SELECT TOP 1
				mcp.wFxRate
			 FROM dbo.mCurrencyPeriod mcp
			 WHERE mc.wCurrCode = mcp.wCurrCode
				  AND mcp.wDate <= @sCutOffDate
				  AND mcp.wToCurrCode = 'HKD'
				  AND mcp.wType = 'DATE'
			 ORDER BY mcp.wDate DESC
		  ),
		  (	 SELECT TOP 1
				mcp.wFxRate
			 FROM dbo.mCurrencyPeriod mcp
			 WHERE mc.wCurrCode = mcp.wCurrCode
				  AND mcp.wYearMth <= @sYearMth
				  AND mcp.wToCurrCode = 'HKD'
				  AND mcp.wType = 'MONTH'
			 ORDER BY mcp.wYearMth DESC
		  ),
		  ISNULL((   SELECT TOP 1
					  mcp.wFxRate
				   FROM dbo.mCurrencyPeriod mcp
				   WHERE mc.wCurrCode = mcp.wCurrCode
					    AND mcp.wType = 'DEFAULT'
				   ORDER BY mcp.wYearMth DESC
			    ), 1
			   )
	   FROM dbo.mCurrency mc;

	   --------------------------------------------------------------------------------------------------------------------------------

	   WITH comp (wCompNo, wCageCodeIn, wLocation, wCName, wCageCName, wStatus, wSortSeq, wCurrCode, wCurrCodeAvailable) AS
	   (
		  SELECT
			 mc.wCompNo,
			 cg.wCageCodeIn,
			 mc.wLocation,
			 mc.wCName,
			 cg.wCName,
			 cg.wStatus,
			 mc.wSortSeq,
			 CAST(LEFT(mc.wCurrCodeAvailable, CHARINDEX(',', mc.wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX)),
			 STUFF(mc.wCurrCodeAvailable, 1, CHARINDEX(',', mc.wCurrCodeAvailable + ','), '')
		  FROM dbo.mCompany mc
		  INNER JOIN dbo.mCage cg ON cg.wCompNo = mc.wCompNo
		  UNION ALL
		  SELECT
			 comp.wCompNo,
			 comp.wCageCodeIn,
			 comp.wLocation,
			 comp.wCName,
			 comp.wCageCName,
			 comp.wStatus,
			 comp.wSortSeq,
			 CAST(LEFT(comp.wCurrCodeAvailable, CHARINDEX(',', comp.wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX)),
			 STUFF(comp.wCurrCodeAvailable, 1, CHARINDEX(',', comp.wCurrCodeAvailable + ','), '')
		  FROM comp
		  WHERE comp.wCurrCodeAvailable > ''
	   )
	   INSERT INTO #RtnList (   RowID,
						   wCompNo,
						   wCageCodeIn,
						   wLocation,
						   wCurrCode,
						   wCurrCName,
						   wAgentCodeIn,
						   wIOUPenalty,
						   wBAmount,
						   wCapitalAmt,
						   wMthInterestAmt,
						   wHoldChipAmt,
						   wCreditAmt
					    )
	   SELECT
		  ROW_NUMBER() OVER (ORDER BY comp.wSortSeq) AS RowID,
		  comp.wCompNo,
		  comp.wCageCodeIn,
		  comp.wLocation,
		  comp.wCurrCode,
		  mcc.wCName AS wCurrCName,
		  @pAgentCodeIn AS wAgentCodeIn,
		  0 AS wIOUPenalty,
		  ISNULL(chipb.wBAmount, 0) AS wBAmount,
		  ISNULL(chipb.wCapitalAmt, 0) AS wCapitalAmt,
		  ISNULL(chipb.wMthInterestAmt, 0) AS wMthInterestAmt,
		  0 AS wHoldChipAmt,
		  0 AS wCreditAmt
	   FROM comp comp
	   LEFT JOIN dbo.mCurrency mcc ON mcc.wCurrCode = comp.wCurrCode
	   LEFT JOIN
		   -- Get Deposit (B)
		   (	  SELECT
				 mab.wCompNo,
				 mab.wCageCodeIn,
				 mab.wCurrCode AS wCurrCode,
				 SUM(mab.wStoreCashChip) AS wBAmount,
				 SUM(mab.wCapitalAmt) AS wCapitalAmt,
				 SUM(mab.wMthInterestAmt) AS wMthInterestAmt
			  FROM dbo.mAgentBal mab
			  WHERE mab.wAgentCodeIn = @pAgentCodeIn
			  GROUP BY mab.wCompNo,
					 mab.wCageCodeIn,
					 mab.wCurrCode
		   ) AS chipb ON chipb.wCurrCode = comp.wCurrCode
					  AND chipb.wCompNo = comp.wCompNo
					  AND chipb.wCageCodeIn = comp.wCageCodeIn
	   LEFT JOIN dbo.mLookUp ml ON comp.wLocation = ml.wCode
							 AND ml.wType = 'COUNTRY'
	   WHERE comp.wStatus <> 'T';

	   --------------------------------------------------------------------------------------------------------------
	   --BEGIN
	   CREATE TABLE #tmpIOUPenalty (
		  wLocation	  VARCHAR(50),
		  wCurrCode	  VARCHAR(3),
		  wIOUPenalty	  NUMERIC(18, 4) DEFAULT 0,
		  wIOUPenaltyHKD NUMERIC(18, 4) DEFAULT 0,
		  wCompNo		  INT,
		  wCageCodeIn	  VARCHAR(14)
	   );

	   IF @sSHRInterfaceOn = 'Y'
	   BEGIN
		  WITH cteAllIOUPenalty AS
		  (
			 SELECT
				eip.RowID,
				eip.wCurrCode,
				eip.wCurPenalty,
				eip.wTotSettleAmt,
				eip.wCurPenaltyHKD,
				eip.wTotSettleAmtHKD,
				eip.wCompNo,
				eip.wAgentCodeIn,
				eip.wActionType,
				eip.wDisable_Current,
				eip.wDisable_Permanent,
				eip.wStatus
			 FROM dbo.eIOUPenalty AS eip
		  )
		  INSERT INTO #tmpIOUPenalty
		  SELECT
			 mc.wLocation AS wLocation,
			 ip.wCurrCode,
			 wIOUPenalty = SUM(ISNULL(ip.wCurPenalty, 0) - ISNULL(ip.wTotSettleAmt, 0)),
			 wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0)),
			 ip.wCompNo,
			 cg.wCageCodeIn
		  FROM cteAllIOUPenalty ip
		  INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = ip.wAgentCodeIn
		  INNER JOIN dbo.mCompany mc ON ip.wCompNo = mc.wCompNo
		  INNER JOIN dbo.mCage cg ON mc.wCompNo = cg.wCompNo
							    AND cg.wCageCode = '001'
		  WHERE ip.wActionType = ''
			   AND ip.wDisable_Current != 1
			   AND ip.wDisable_Permanent != 1
			   AND ip.wStatus = 'O'
		  GROUP BY mc.wLocation,
				 ip.wCurrCode,
				 ip.wCompNo,
				 cg.wCageCodeIn;
	   END;
	   ELSE
	   BEGIN
		  WITH cteAllIOUPenalty AS
		  (
			 SELECT
				eip.RowID,
				eip.wCurrCode,
				eip.wCurPenalty,
				eip.wTotSettleAmt,
				eip.wCurPenaltyHKD,
				eip.wTotSettleAmtHKD,
				eip.wCompNo,
				eip.wAgentCodeIn,
				eip.wActionType,
				eip.wDisable_Current,
				eip.wDisable_Permanent,
				eip.wStatus
			 FROM dbo.eIOUPenalty AS eip
		  )
		  INSERT INTO #tmpIOUPenalty
		  SELECT
			 mc.wLocation AS wLocation,
			 ip.wCurrCode,
			 wIOUPenalty = SUM(ISNULL(ip.wCurPenalty, 0) - ISNULL(ip.wTotSettleAmt, 0)),
			 wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0)),
			 ip.wCompNo,
			 cg.wCageCodeIn
		  FROM cteAllIOUPenalty ip
		  INNER JOIN dbo.mCompany mc ON ip.wCompNo = mc.wCompNo
		  INNER JOIN dbo.mCage cg ON mc.wCompNo = cg.wCompNo
							    AND cg.wCageCode = '001'
		  WHERE ip.wActionType = ''
			   AND ip.wDisable_Current != 1
			   AND ip.wDisable_Permanent != 1
			   AND ip.wStatus = 'O'
			   AND ip.wAgentCodeIn = @pAgentCodeIn
		  GROUP BY mc.wLocation,
				 ip.wCurrCode,
				 ip.wCompNo,
				 cg.wCageCodeIn;

	   END;

	   --SELECT * FROM #tmpIOUPenalty

	   UPDATE rl
	   SET rl.wIOUPenalty = ip.wIOUPenalty
	   FROM #RtnList rl
	   INNER JOIN #tmpIOUPenalty ip ON rl.wCurrCode = ip.wCurrCode
								AND rl.wCompNo = ip.wCompNo
								AND rl.wCageCodeIn = ip.wCageCodeIn;

	   --SELECT * FROM #RtnList
	   --RETURN
	   -------------------------------------------------------------------------------------------------------------------------

	   WITH cteAllCreditTran AS
	   (
		  SELECT 
			 ect.RowID,
			 ect.wCompNo,
			 ect.wCageCodeIn,
			 ect.wCreateDate,
			 ect.wCurrCode,
			 ect.wCurDateTime,
			 ect.wCreditAmt,
			 ect.wCapitalAmt,
			 ect.wMthInterestAmt,
			 ect.wCreditCapitalAmt,
			 ect.wMasterCasinoCreditAmt
		  FROM dbo.eCreditTran AS ect
		  INNER JOIN dbo.mSettlePeriod AS msp ON ect.wCreateDate < msp.wEndDate
		  WHERE msp.wYear = @pYear
			   AND msp.wMonth = @pMonth
			   AND ect.wAgentCodeIn = @pAgentCodeIn
		  UNION ALL
		  SELECT 
		  	 vct.RowID,
			 vct.wCompNo,
			 vct.wCageCodeIn,
			 vct.wCreateDate,
			 vct.wCurrCode,
			 vct.wCurDateTime,
			 vct.wCreditAmt,
			 vct.wCapitalAmt,
			 vct.wMthInterestAmt,
			 vct.wCreditCapitalAmt,
			 vct.wMasterCasinoCreditAmt
		  FROM arch.vwCreditTran AS vct
		  INNER JOIN dbo.mSettlePeriod AS msp ON vct.wCreateDate < msp.wEndDate
		  WHERE msp.wYear = @pYear
			   AND msp.wMonth = @pMonth
			   AND vct.wAgentCodeIn = @pAgentCodeIn
			   AND @sUseArch = 'Y'
	   ),
		   cteAllCreditTranPreset AS
	   (
		  SELECT wCreditTranRefRID,wCreditCapitalAmt FROM dbo.eCreditTranPreset AS ectp WHERE ectp.wAgentCodeIn = @pAgentCodeIn
		  UNION ALL
		  SELECT wCreditTranRefRID,wCreditCapitalAmt FROM arch.vwCreditTranPreset AS vctp WHERE vctp.wAgentCodeIn = @pAgentCodeIn AND @sUseArch = 'Y'
	   ),
		   cteAllTranWithRank AS
	   (
		  SELECT
			 ROW_NUMBER() OVER (PARTITION BY act.wCurrCode ORDER BY act.wCreateDate DESC, act.wCurDateTime DESC) AS RN,
			 act.wCompNo,
			 act.wCageCodeIn,
			 act.wCurrCode,
			 act.wCreditAmt + act.wCapitalAmt + act.wMthInterestAmt + act.wCreditCapitalAmt + act.wMasterCasinoCreditAmt - ISNULL(ectp.wCreditCapitalAmt, 0) AS wTtlCreditAmt
		  FROM cteAllCreditTran AS act
		  LEFT JOIN cteAllCreditTranPreset AS ectp ON ectp.wCreditTranRefRID = act.RowID
	   )
	   UPDATE rl
	   SET rl.wCreditAmt = d.wTtlCreditAmt
	   FROM #RtnList rl
	   INNER JOIN cteAllTranWithRank AS d ON d.wCurrCode = rl.wCurrCode
									 AND d.wCompNo = rl.wCompNo
									 AND d.wCageCodeIn = rl.wCageCodeIn
	   WHERE d.RN = 1;

	   -------------------------------------------------------------------------------------------------------------------------
	   SELECT @sHoldChipAmt = SUM(thca.wHoldChipAmt * ISNULL(mcp.wFxRate, mcp.wFxRateDefault))
	   FROM #tmpHoldChipAmt thca
	   LEFT JOIN #sCurrRate mcp ON thca.wCurrCode = mcp.wCurrCode;


	   INSERT INTO #RtnList (   RowID,
						   wCompNo,
						   wCageCodeIn,
						   wLocation,
						   wCurrCode,
						   wCurrCName,
						   wAgentCodeIn,
						   wIOUPenalty,
						   wBAmount,
						   wCapitalAmt,
						   wMthInterestAmt,
						   wHoldChipAmt,
						   wCreditAmt
					    )
	   SELECT (SELECT COUNT(*)FROM #RtnList),
			0 AS wCompNo,
			'' AS wCageCodeIn,
			NULL AS wLocation,
			'' AS wCurrCode,
			N'折算港幣總和' AS wCurrCName,
			@pAgentCodeIn AS wAgentCodeIn,
			ISNULL((SELECT SUM(wIOUPenaltyHKD)FROM #tmpIOUPenalty), 0) AS wIOUPenalty,
			SUM(rl.wBAmount * ISNULL(mcp.wFxRate, mcp.wFxRateDefault)) AS wBAmount,
			SUM(rl.wCapitalAmt * ISNULL(mcp.wFxRate, mcp.wFxRateDefault)) AS wCapitalAmt,
			SUM(rl.wMthInterestAmt * ISNULL(mcp.wFxRate, mcp.wFxRateDefault)) AS wMthInterestAmt,
			@sHoldChipAmt AS wHoldChipAmt,
			SUM(rl.wCreditAmt * ISNULL(mcp.wFxRate, mcp.wFxRateDefault)) AS wCreditAmt
	   FROM #RtnList rl
	   LEFT JOIN #sCurrRate mcp ON rl.wCurrCode = mcp.wCurrCode;
	   --------------------------------------------------------------------------------------

	   -- Return
	   WITH cteTran AS
	   (
		  SELECT
			 ROW_NUMBER() OVER (ORDER BY rt.wCurrCode) AS RowID,
			 rt.wCurrCode,
			 rt.wCurrCName AS wCurrCName,
			 @pAgentCodeIn AS wAgentCodeIn,
			 SUM(rt.wIOUPenalty) AS wIOUPenalty,
			 SUM(rt.wBAmount) AS wBAmount,
			 SUM(rt.wCapitalAmt) AS wCapitalAmt,
			 SUM(rt.wMthInterestAmt) AS wMthInterestAmt,
			 SUM(rt.wHoldChipAmt) AS wHoldChipAmt,
			 SUM(rt.wCreditAmt) AS wCreditAmt
		  FROM #RtnList rt
		  GROUP BY rt.wCurrCode,
				 wCurrCName
	   )
	   SELECT
		  e.RowID,
		  e.wCurrCode,
		  e.wCurrCName,
		  e.wAgentCodeIn,
		  e.wIOUPenalty,
		  e.wBAmount,
		  e.wCapitalAmt,
		  e.wMthInterestAmt,
		  CASE WHEN e.wCurrCode = '' THEN ISNULL(e.wHoldChipAmt, 0)ELSE ISNULL(thca.wHoldChipAmt, 0)END AS wHoldChipAmt,
		  e.wCreditAmt
	   FROM cteTran e
	   LEFT JOIN #tmpHoldChipAmt thca ON e.wCurrCode = thca.wCurrCode;

	   --END

	   IF OBJECT_ID('tempdb..#tmpIOUPenalty') IS NOT NULL
		  DROP TABLE #tmpIOUPenalty;

	   IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		  DROP TABLE #RtnList;

	   IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		  DROP TABLE #sCurrRate;

	   IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		  DROP TABLE #sTmpLevelList;

	   IF OBJECT_ID('tempdb..#tmpHoldChipAmt') IS NOT NULL
		  DROP TABLE #tmpHoldChipAmt;

	   IF OBJECT_ID('tempdb..#tmpAgentLvl') IS NOT NULL
		  DROP TABLE #tmpAgentLvl;

    END;

    SET ANSI_NULLS ON;









GO
