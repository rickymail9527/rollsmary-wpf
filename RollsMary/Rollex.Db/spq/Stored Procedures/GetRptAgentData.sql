CREATE PROCEDURE [spq].[GetRptAgentData]
	(
	  /*
		-- be called by SUN API GetAgentMDData
		exec [spq].[GetRptAgentData] '1000010180'
	  */
	  @pAgentCodeIn VARCHAR(14)
	)
AS
	BEGIN
		SET NOCOUNT ON;
        --SET FMTONLY OFF;
	/*
	-- dbml		
	declare @sRtnLst Table
	(
		wCheckInTimes	int default 0,
		wMaxCapital		numeric(18,4) default 0,
		wTotRollAmt		numeric(18,4) default 0,
		wCashRollS		numeric(18,4) default 0,
		wCashRollC		numeric(18,4) default 0,
		wIOURoll		numeric(18,4) default 0,
		wCIOURoll		numeric(18,4) default 0,
		wMIOURoll		numeric(18,4) default 0,
		wWinLossHKD		numeric(18,4) default 0,
		wRtnAmtHKD		numeric(18,4) default 0,
		wOverdueCount	int default 0,
		wShowType		varchar(2),
		wYearMonth		varchar(6),
		wLocation		varchar(50),
		wGameSite		varchar(30)
	)
	Select * from @sRtnLst
	return
	*/
		


		DECLARE
			@sYear VARCHAR(4),
			@sMonth VARCHAR(2),
			@sStartYearMonth VARCHAR(6),
			@sCurrentYearMonth VARCHAR(6),
			@sNow DATE = dbo.fnUTC8Now(),
			@pRtnCur VARCHAR(3) = 'HKD',
			@sSHRInterfaceOn VARCHAR(1)= 'N',
			@CompNo VARCHAR(MAX);

		SELECT
			@CompNo = COALESCE(@CompNo + ',', '') + CAST(mc.wCompNo AS VARCHAR(2))
		FROM
			dbo.mCompany AS mc;

		IF dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y'
			BEGIN 
				SET @sSHRInterfaceOn = 'Y';
			END;

		CREATE TABLE #TmpExcludeAgentLst
			(
			  rCompNo INT,
			  rAgentCodeIn VARCHAR(14)
			);

		INSERT	INTO #TmpExcludeAgentLst
				( rAgentCodeIn,
				  rCompNo )
				SELECT
					rAgentCodeIn,
					rCompNo
				FROM
					dbo.fnCounterExcludeLineGrpByStr(@CompNo);

		CREATE TABLE #MarkerReturnTypeList
			(
			  wRtnAmtHKD NUMERIC(18, 4),
			  wShowType VARCHAR(2),
			  wYearMonth VARCHAR(6),
			  wLocation VARCHAR(50)
			);

		CREATE TABLE #sYearMonth ( wYearMonth VARCHAR(6) );

/*************Year Month for Agent*************/
		SELECT
			@sYear = LEFT(CAST(ma.wCreateDate AS VARCHAR(10)), 4),
			@sMonth = SUBSTRING(CAST(ma.wCreateDate AS VARCHAR(10)), 6, 2)
		FROM
			dbo.mAgent AS ma
		WHERE
			ma.wAgentCodeIn = @pAgentCodeIn;

		SET @sStartYearMonth = CONCAT(@sYear, @sMonth);

		SELECT
			@sCurrentYearMonth = CONCAT(LEFT(CAST(@sNow AS VARCHAR(10)), 4), SUBSTRING(CAST(@sNow AS VARCHAR(10)), 6, 2));

		INSERT	INTO #sYearMonth
				( wYearMonth )
		VALUES
				( @sStartYearMonth );

		WHILE @sStartYearMonth != @sCurrentYearMonth
			BEGIN	
				SET @sStartYearMonth = dbo.fnAddYearMth(@sStartYearMonth, 1);

				INSERT	INTO #sYearMonth
						( wYearMonth )
				VALUES
						( @sStartYearMonth );
			END;
/*************Year Month for Agent*************/

		SELECT
			mal.wAgentCodeIn,
			mal.wLvlAgentCodeIn,
			mal.wShareLevel,
			0 AS mAgentLevel,
			sym.wYearMonth
		INTO
			#sTmpLevelList
		FROM
			dbo.mAgentLevel AS mal
			LEFT JOIN dbo.mAgent AS ma
			ON ma.wAgentCodeIn = mal.wAgentCodeIn
			INNER JOIN #sYearMonth AS sym
			ON ( mal.wEffectYearMth <= sym.wYearMonth
				 AND ( mal.wExpireYearMth = ''
					   OR mal.wExpireYearMth >= sym.wYearMonth ) )
				--Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
		WHERE
			mal.wLvlAgentCodeIn = @pAgentCodeIn;

			--SELECT * FROM #sTmpLevelList;

		SELECT
			mal2.wAgentCodeIn,
			m.wAgentCode,
			m.wAgentCode_Display,
			m.wCName,
			m.wSort1,
			m.wSort2,
			m.wSort3,
			mal2.wShareLevel,
			m.wLineGrp,
			m.wViewGrp,
			m.wAgentType
		INTO
			#sTmpLevelListOwn
		FROM
			dbo.mAgentLevel AS mal2
			LEFT JOIN mAgent m
			ON m.wAgentCodeIn = mal2.wAgentCodeIn
	--INNER JOIN #sYearMonth AS sym
	--ON ( mal2.wEffectYearMth <= sym.wYearMonth
	--	 AND ( mal2.wExpireYearMth = ''
	--		   OR mal2.wExpireYearMth >= sym.wYearMonth ) )
		WHERE
			--( vs.wEffectYearMth <= @sYearMth
			--  AND ( vs.wExpireYearMth = ''
			--		OR vs.wExpireYearMth >= @sYearMth ) )
			--AND 
			mal2.wAgentCodeIn = mal2.wLvlAgentCodeIn;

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

		WITH	cteMonthRate
				  AS (
					   SELECT
						wYearMth,
						wCurrCode,
						wToCurrCode,
						wFxRate
					   FROM
						mCurrencyPeriod
					   WHERE
						( wToCurrCode = 'HKD'
						  AND wType = 'MONTH' )
						OR ( wToCurrCode = 'HKD'
							 AND wType = 'DEFAULT' )
					 ),
				cteDefaultRate
				  AS (
					   SELECT
						sym.wYearMonth AS wYearMth,
						wCurrCode,
						wToCurrCode,
						wFxRate AS wFxRate_Default
					   FROM
						mCurrencyPeriod,
						#sYearMonth AS sym
					   WHERE
						( wToCurrCode = 'HKD'
						  AND wType = 'DEFAULT' )
					 )
			SELECT
				cdr.wYearMth,
				cdr.wCurrCode,
				cdr.wToCurrCode,
				cmr.wFxRate,
				cdr.wFxRate_Default
			INTO
				#sCurrFxRate
			FROM
				cteDefaultRate cdr
				LEFT JOIN cteMonthRate cmr
				ON cdr.wCurrCode = cmr.wCurrCode
				   AND cdr.wYearMth = cmr.wYearMth;

		--SELECT
		--	*
		--FROM
		--	#sCurrFxRate AS scfr
		--ORDER BY
		--	scfr.wCurrCode;

/****************************************Overdue Count****************************************************/
;
		WITH	cteIOUTran
				  AS (
					   SELECT DISTINCT
						eit.wRefNo,
						( CASE WHEN ISNULL(eit.wBPlayRefNo, '') = '' THEN 'A'
							   ELSE 'B'
						  END ) AS wShowType
					   FROM
						dbo.eIOUTran AS eit
					 )
			SELECT
				wOverdueCount = COUNT(CASE WHEN mai.wOverdue = 'Y' THEN 1 ELSE 0 END),
				mc.wLocation,
				eit.wShowType,
				sym.wYearMonth
			INTO
				#sOverdueCountList
			FROM
				dbo.mAgentIOU AS mai --INNER JOIN #sTmpLevelList v
				--ON v.wAgentCodeIn = mai.wAgentCodeIn
				--   AND CONCAT(LEFT(CAST(mai.wCurDateTime AS VARCHAR(10)), 4), SUBSTRING(CAST(mai.wCurDateTime AS VARCHAR(10)), 6, 2)) = v.wYearMonth
				--	AND v.wYearMonth = @sCurrentYearMonth
				INNER JOIN mAgentLevel al
				ON mai.wAgentCodeIn = al.wAgentCodeIn
				   AND al.wLvlAgentCodeIn = @pAgentCodeIn
				   AND al.wExpireYearMth = ''
				INNER JOIN #sYearMonth AS sym
				ON sym.wYearMonth = CONCAT(LEFT(CAST(mai.wCurDateTime AS VARCHAR(10)), 4), SUBSTRING(CAST(mai.wCurDateTime AS VARCHAR(10)), 6, 2))
				INNER JOIN dbo.mCompany AS mc
				ON mc.wCompNo = mai.wCompNo
				INNER JOIN cteIOUTran AS eit
				ON eit.wRefNo = mai.wRefNo
			WHERE
				( mai.wCheckOutDateTime IS NOT NULL )
				--AND mai.wOverdue = 'Y'
			GROUP BY
				eit.wShowType,
				mc.wLocation,
				sym.wYearMonth
			ORDER BY
				sym.wYearMonth,
				mc.wLocation;

			--SELECT * FROM #sOverdueCountList AS socl;

/*******************************************A/B Rolling*************************************************/

		SELECT
			COUNT(DISTINCT rd.wTranNo) AS wCheckInTimes,
	--rd.wTranNo,
	--rt.wAgentCodeIn,
			SUM(CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * scfr.wFxRate * rd.wFxRateChip
					 ELSE rr.wRollRatio
				END) AS wTotRollAmt,
			SUM(( CASE WHEN rr.wRollTypeCode IN ( 'S' ) THEN ( CASE	WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * scfr.wFxRate * rd.wFxRateChip
																	ELSE rr.wRollRatio
															   END )
					   ELSE 0
				  END )) AS wCashRollS,
			SUM(( CASE WHEN rr.wRollTypeCode IN ( 'C' ) THEN ( CASE	WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * scfr.wFxRate * rd.wFxRateChip
																	ELSE rr.wRollRatio
															   END )
					   ELSE 0
				  END )) AS wCashRollC,
			SUM(( CASE WHEN rr.wRollTypeCode IN ( 'I' ) THEN ( CASE	WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * scfr.wFxRate * rd.wFxRateChip
																	ELSE rr.wRollRatio
															   END )
					   ELSE 0
				  END )) AS wIOURoll,
			SUM(( CASE WHEN rr.wRollTypeCode IN ( 'CI' ) THEN ( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * scfr.wFxRate * rd.wFxRateChip
																	 ELSE rr.wRollRatio
																END )
					   ELSE 0
				  END )) AS wCIOURoll,
			SUM(( CASE WHEN rr.wRollTypeCode IN ( 'MI' ) THEN ( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * scfr.wFxRate * rd.wFxRateChip
																	 ELSE rr.wRollRatio
																END )
					   ELSE 0
				  END )) AS wMIOURoll,
			--ISNULL(SUM(CAST(( rt.wCustWinLoss * rd.wFxRate * rd.wFxRateChip ) AS NUMERIC(24, 10))), 0) AS wWinLossHKD,
    --ISNULL(SUM(eotd.wRolling * ( eotd.wMutiplyPercentage / 100 )), 0) AS wOperateRolling,
			( CASE WHEN ISNULL(wShowType, '') IN ( '', 'BX' ) THEN 'A'
				   WHEN wShowType IN ('B','BG') THEN 'B'
			  END ) AS wShowType,
			CONCAT(rd.wYear, rd.wMonth) AS wYearMonth,
			mc.wLocation,
			MAX(CASE WHEN rd.wSetType = 'KEY' THEN rd.wRollingHKD
					 ELSE 0
				END) AS wMaxCapital
		INTO
			#sRollTran
		FROM
			eRollTranDtl rd
			INNER JOIN dbo.mSettlePeriod AS msp
			ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
			INNER JOIN #sTmpLevelList v
			ON v.wAgentCodeIn = rd.wAgentCodeIn
			   AND ( msp.wYear + msp.wMonth ) = v.wYearMonth
			INNER JOIN eRollTran rt
			ON rt.wTranNo = rd.wTranNo
			LEFT JOIN #sCurrFxRate AS scfr
			ON scfr.wCurrCode = rd.wCurrCode
			   AND scfr.wYearMth = v.wYearMonth
	--LEFT JOIN eCustWinLossTran a
	--ON a.wRollTranNo = rt.wTranNo
    --LEFT JOIN dbo.eOperateTran AS eot
    --ON eot.wRefNo = rt.wRefNoOperate
    --LEFT JOIN dbo.eOperateTranDtl AS eotd
    --ON eotd.wOperateTranRID = eot.RowID
			INNER JOIN eRollTranDtlRatio rr
			ON rd.RowID = rr.wReferRID
			INNER JOIN mCompany mc
			ON rd.wCompNo = mc.wCompNo
		GROUP BY
--rd.wTranNo,
	--rt.wAgentCodeIn,
			( CASE WHEN ISNULL(wShowType, '') IN ( '', 'BX' ) THEN 'A'
				   WHEN wShowType IN ('B','BG') THEN 'B'
			  END ),
			rd.wYear,
			rd.wMonth,
			mc.wLocation;

--SELECT
--	*
--FROM
--	#sRollTran AS srt;
--DROP TABLE #sRollTran;
--RETURN;

/******************************************Operate Rolling*************************************************/

		SELECT
			COUNT(DISTINCT rd.wOperateTranRID) AS wCheckInTimes,
			SUM(CASE WHEN @pRtnCur = 'HKD' THEN ISNULL(scfr.wFxRate, ( rd.wCustFxRate / rd.wCustFxRateDiv )) * rd.wRolling * ( rd.wMutiplyPercentage / 100 )
					 ELSE rd.wRolling * ( rd.wMutiplyPercentage / 100 )
				END) AS wTotRollAmt,
			SUM(( CASE WHEN rd.wCommType = 1
					   THEN ( CASE WHEN @pRtnCur = 'HKD'
								   THEN ISNULL(scfr.wFxRate, ( rd.wCustFxRate / rd.wCustFxRateDiv )) * rd.wRolling * ( rd.wMutiplyPercentage / 100 )
								   ELSE rd.wRolling * ( rd.wMutiplyPercentage / 100 )
							  END )
					   ELSE 0
				  END )) AS wCashRollS,
			0 AS wCashRollC,
			SUM(( CASE WHEN rd.wCommType <> 1
					   THEN ( CASE WHEN @pRtnCur = 'HKD'
								   THEN ISNULL(scfr.wFxRate, ( rd.wCustFxRate / rd.wCustFxRateDiv )) * rd.wRolling * ( rd.wMutiplyPercentage / 100 )
								   ELSE rd.wRolling * ( rd.wMutiplyPercentage / 100 )
							  END )
					   ELSE 0
				  END )) AS wIOURoll,
			0 AS wCIOURoll,
			0 AS wMIOURoll,
			--ISNULL(SUM(CAST(( rd.wCustFxRate * rd.wWinLoss * ( rd.wMutiplyPercentage / 100 ) ) AS NUMERIC(24, 10))), 0) AS wWinLossHKD,
			'O' AS wShowType,
			v.wYearMonth AS wYearMonth,
			mc.wLocation,
			MAX(rd.wCapital * rd.wCapitalFxRate) AS wMaxCapital
		INTO
			#sOperateTran
		FROM
			dbo.eOperateTranDtl rd
			INNER JOIN dbo.mSettlePeriod AS msp
			ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
			INNER JOIN #sTmpLevelList v
			ON v.wAgentCodeIn = rd.wAgentCodeIn
			   AND ( msp.wYear + msp.wMonth ) = v.wYearMonth
			INNER JOIN mCompany mc
			ON rd.wCompNo = mc.wCompNo
			LEFT JOIN #sCurrFxRate AS scfr
			ON scfr.wCurrCode = rd.wCustCurrCode
			   AND scfr.wYearMth = v.wYearMonth
		WHERE
			rd.wStatusPlace = 2
			AND rd.wStatusOperate = 11
		GROUP BY
			v.wYearMonth,
			mc.wLocation;

/*******************************************Game Site************************************************/

		WITH	cteGameSiteCount
				  AS (
					   SELECT
						v.wYearMonth AS wYearMonth,
						eftd.wGameSite,
						COUNT(eftd.wGameSite) AS wGameSiteCount
					   FROM
						dbo.eForeignTranDtl eftd
						INNER JOIN dbo.mSettlePeriod AS msp
						ON msp.wPeriodCodeIn = eftd.wPeriodCodeIn
						INNER JOIN #sTmpLevelList v
						ON v.wAgentCodeIn = eftd.wAgentCodeIn
						   AND ( msp.wYear + msp.wMonth ) = v.wYearMonth
					   GROUP BY
						eftd.wGameSite,
						v.wYearMonth
					 ),
				cteGameSiteMax
				  AS (
					   SELECT
						gs.wYearMonth,
						MAX(gs.wGameSiteCount) AS wGameSiteMax
					   FROM
						cteGameSiteCount gs
					   GROUP BY
						gs.wYearMonth
					 )
			SELECT
				cteGameSiteCount.wYearMonth,
				mlu.wTitle AS wGameSite
			INTO
				#sGameSiteCount
			FROM
				cteGameSiteCount
				INNER JOIN cteGameSiteMax
				ON cteGameSiteMax.wYearMonth = cteGameSiteCount.wYearMonth
				INNER JOIN dbo.mLookUp mlu
				ON mlu.wType = 'F_GAMESITE'
				   AND mlu.wCode = cteGameSiteCount.wGameSite
			WHERE
				cteGameSiteCount.wGameSiteCount = cteGameSiteMax.wGameSiteMax;

/*****************************************Foregin Rolling***************************************************/

		SELECT
			COUNT(DISTINCT rd.wForeignTranRID) AS wCheckInTimes,
			--SUM(CASE WHEN @pRtnCur = 'HKD' THEN rd.wCustFxRate * rd.wRolling
			--		 ELSE rd.wRolling
			--	END) AS wTotRollAmt,
			SUM(rd.wRolling * mfgs.wCustFxRate / mfgs.wCustFxRateDiv) AS wTotRollAmt,
			0 AS wCashRollS,
			0 AS wCashRollC,
			0 AS wIOURoll,
			0 AS wCIOURoll,
			0 AS wMIOURoll,
			--ISNULL(SUM(CAST(( rd.wCustFxRate * rd.wWinLoss ) AS NUMERIC(24, 10))), 0) AS wWinLossHKD,
			'F' AS wShowType,
			v.wYearMonth AS wYearMonth,
			mc.wLocation,
			MAX(rd.wCapital * rd.wCapitalFxRate) AS wMaxCapital
		INTO
			#sForeignTran
		FROM
			dbo.eForeignTranDtl AS rd
			INNER JOIN dbo.mForeignGameSite mfgs
			ON rd.wGameSite = mfgs.wGameSiteCode
			INNER JOIN dbo.mSettlePeriod AS msp
			ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
			INNER JOIN #sTmpLevelList v
			ON v.wAgentCodeIn = rd.wAgentCodeIn
			   AND ( msp.wYear + msp.wMonth ) = v.wYearMonth
			INNER JOIN mCompany mc
			ON rd.wCompNo = mc.wCompNo
		WHERE
			--rd.wStatusPlace = 2
			rd.wStatusForeign NOT IN ('4','9')
		GROUP BY
			v.wYearMonth,
			mc.wLocation;

/******************************************WinLoss*************************************************/

		WITH	cteWinLoss
				  AS (
					   /******************************************A Winloss*************************************************/
					   SELECT
						( ISNULL(SUM(ecwlt.wWinLoss * ISNULL(scfr.wFxRate, scfr.wFxRate_Default)), 0) ) AS wWinLossHKD,
						'A' AS wShowType,
						v.wYearMonth AS wYearMonth,
						mc.wLocation
					   FROM
						eCustWinLossTran ecwlt
						INNER JOIN eRollTran rt
						ON ecwlt.wRollTranNo = rt.wTranNo
						INNER JOIN dbo.ePlaceShift eps
						ON ecwlt.wCompNo = eps.wCompNo
						   AND ecwlt.wCageCodeIn = eps.wCageCodeIn
						   AND eps.wDate = ecwlt.wDate
						INNER JOIN dbo.mSettlePeriod msp
						ON eps.wCompNo = msp.wCompNo
						   AND eps.wCageCodeIn = msp.wCageCodeIn
						   AND eps.wDate BETWEEN msp.wStartDate AND msp.wEndDate
						INNER JOIN #sTmpLevelList v
						ON v.wAgentCodeIn = rt.wAgentCodeIn
						   AND ( msp.wYear + msp.wMonth ) = v.wYearMonth
						INNER JOIN mCompany mc
						ON rt.wCompNo = mc.wCompNo
						LEFT JOIN #sCurrFxRate AS scfr
						ON scfr.wCurrCode = rt.wCurrCode
						   AND scfr.wYearMth = v.wYearMonth
					   WHERE
						ISNULL(wShowType, '') IN ( '', 'BX' )
						--AND ecwlt.wStatus = 'C'
					   GROUP BY
						v.wYearMonth,
						mc.wLocation
					   UNION
					/******************************************B WinLoss*************************************************/
					   SELECT
						( ISNULL(SUM(ecwlt.wWinLoss * ISNULL(scfr.wFxRate, scfr.wFxRate_Default)), 0) ) AS wWinLossHKD,
						'B' AS wShowType,
						v.wYearMonth AS wYearMonth,
						mc.wLocation
					   FROM
						dbo.eBPlayTran ecwlt
						INNER JOIN dbo.mSettlePeriod msp
						ON msp.wPeriodCodeIn = ecwlt.wPeriodCodeIn
						INNER JOIN #sTmpLevelList v
						ON v.wAgentCodeIn = ecwlt.wAgentCodeIn
						   AND ( msp.wYear + msp.wMonth ) = v.wYearMonth
						INNER JOIN mCompany mc
						ON ecwlt.wCompNo = mc.wCompNo
						LEFT JOIN #sCurrFxRate AS scfr
						ON scfr.wCurrCode = ecwlt.wCurrCode
						   AND scfr.wYearMth = v.wYearMonth
					   WHERE
						ecwlt.wStatus = '4'
					   GROUP BY
						v.wYearMonth,
						mc.wLocation
					   UNION
					   /******************************************Operate WinLoss*************************************************/
					   SELECT
						( ISNULL(SUM(ISNULL(scfr.wFxRate, ( rd.wCustFxRate / rd.wCustFxRateDiv )) * rd.wWinLoss * ( rd.wMutiplyPercentage / 100 )), 0) ) AS wWinLossHKD,
						'O' AS wShowType,
						v.wYearMonth AS wYearMonth,
						mc.wLocation
					   FROM
						dbo.eOperateTranDtl rd
						INNER JOIN dbo.mSettlePeriod msp
						ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
						INNER JOIN #sTmpLevelList v
						ON v.wAgentCodeIn = rd.wAgentCodeIn
						   AND ( msp.wYear + msp.wMonth ) = v.wYearMonth
						INNER JOIN mCompany mc
						ON rd.wCompNo = mc.wCompNo
						LEFT JOIN #sCurrFxRate AS scfr
						ON scfr.wCurrCode = rd.wCustCurrCode
						   AND scfr.wYearMth = v.wYearMonth
					   WHERE
						rd.wStatusPlace = 2
						AND rd.wStatusOperate = 11
						--AND rd.wRolling <> 0
					   GROUP BY
						v.wYearMonth,
						mc.wLocation
					   UNION
					   /******************************************Foreign WinLoss*************************************************/
					   SELECT
						--( ISNULL(SUM(ISNULL(scfr.wFxRate, scfr.wFxRate_Default) * rd.wWinLoss), 0) ) AS wWinLossHKD,
						ISNULL(SUM(rd.wWinLoss * mfgs.wCustFxRate / mfgs.wCustFxRateDiv), 0) AS wWinLossHKD,
						'F' AS wShowType,
						v.wYearMonth AS wYearMonth,
						mc.wLocation
					   FROM
						dbo.eForeignTranDtl AS rd
						INNER JOIN dbo.mForeignGameSite mfgs
						ON rd.wGameSite = mfgs.wGameSiteCode
						INNER JOIN dbo.mSettlePeriod msp
						ON msp.wPeriodCodeIn = rd.wPeriodCodeIn
						INNER JOIN #sTmpLevelList v
						ON v.wAgentCodeIn = rd.wAgentCodeIn
						   AND ( msp.wYear + msp.wMonth ) = v.wYearMonth
						INNER JOIN mCompany mc
						ON rd.wCompNo = mc.wCompNo
						LEFT JOIN #sCurrFxRate AS scfr
						ON scfr.wCurrCode = rd.wCustCurrCode
						   AND scfr.wYearMth = v.wYearMonth
					   WHERE
						--rd.wStatusPlace = 2
						rd.wStatusForeign NOT IN ('4','9')
						--AND rd.wRolling <> 0
					   GROUP BY
						v.wYearMonth,
						mc.wLocation
					 )
			SELECT
				cteWinLoss.wWinLossHKD,
				cteWinLoss.wShowType,
				cteWinLoss.wYearMonth,
				cteWinLoss.wLocation
			INTO
				#sWinLoss
			FROM
				cteWinLoss;

		--SELECT
		--	*
		--FROM
		--	#sWinLoss AS swl;

/*********************************************Join All Rolling*****************************************************/


		WITH	RollSum
				  AS (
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
					   FROM
						#sRollTran AS srt
					   GROUP BY
						srt.wCheckInTimes,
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
					   FROM
						#sOperateTran AS sot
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
					   FROM
						#sForeignTran AS sft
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
			INTO
				#sRollList
			FROM
				RollSum rs
				LEFT JOIN #sWinLoss AS swl
				ON swl.wLocation = rs.wLocation
				   AND swl.wShowType = rs.wShowType
				   AND swl.wYearMonth = rs.wYearMonth;

/*********************************************IOU**************************************************/


		WITH	cteNormalIOUTran
				  AS (
					   SELECT
						SUM(rtn.wAmountHKD) AS wRtnAmtHKD,
						( CASE WHEN ISNULL(rtn.wBPlayRefNo, '') = '' THEN 'A'
							   ELSE 'B'
						  END ) AS wShowType,
						'N' AS wRefTable,
						v.wYearMonth,
						mc.wLocation
					   FROM
						eIOUTran rtn
						INNER JOIN dbo.mSettlePeriod AS msp
						ON msp.wPeriodCodeIn = rtn.wPeriodCodeIn
						INNER JOIN #sTmpLevelList v
						ON ( v.wAgentCodeIn = rtn.wAgentCodeIn
							 AND ( msp.wYear + msp.wMonth ) = v.wYearMonth )
						INNER JOIN dbo.mCompany AS mc
						ON mc.wCompNo = rtn.wCompNo
						INNER JOIN mAgent ag
						ON rtn.wAgentCodeIn = ag.wAgentCodeIn
						LEFT JOIN mAgent ag2
						ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
						LEFT JOIN #TmpExcludeAgentLst at
						ON at.rAgentCodeIn = rtn.wAgentCodeIn
						   AND at.rCompNo = rtn.wCompNo
					   WHERE
						rtn.wTranType IN ( 'SR', 'IR', 'CIR' )
						AND rtn.wReturnType = 'C'
						AND ( at.rAgentCodeIn IS NULL
							  OR ag.wLineGrp = ''
							  OR ag.wViewGrp = '' )
					   GROUP BY
						( CASE WHEN ISNULL(rtn.wBPlayRefNo, '') = '' THEN 'A'
							   ELSE 'B'
						  END ),
						mc.wLocation,
						v.wYearMonth
					 ),
				cteSpecialIOUTran
				  AS (
					   SELECT
						SUM(rtn.wAmountHKD) AS wRtnAmtHKD,
						'A' AS wShowType,
						'S' AS wRefTable,
						v.wYearMonth,
						mc.wLocation
					   FROM
						eSpecialIOUTran rtn
						INNER JOIN dbo.mSettlePeriod AS msp
						ON msp.wPeriodCodeIn = rtn.wPeriodCodeIn
						INNER JOIN #sTmpLevelList v
						ON ( v.wAgentCodeIn = rtn.wAgentCodeIn
							 AND ( msp.wYear + msp.wMonth ) = v.wYearMonth )
						INNER JOIN dbo.mCompany AS mc
						ON mc.wCompNo = rtn.wCompNo
						INNER JOIN mAgent ag
						ON rtn.wAgentCodeIn = ag.wAgentCodeIn
						LEFT JOIN mAgent ag2
						ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
						LEFT JOIN #TmpExcludeAgentLst at
						ON at.rAgentCodeIn = rtn.wAgentCodeIn
						   AND at.rCompNo = rtn.wCompNo
					   WHERE
						--rtn.wType IN ( 'F', 'Y' ) AND 
						rtn.wReturnType = 'C'
						AND rtn.wTranType IN ( 'SR', 'IR', 'CIR', 'TSR', 'CWR' )
						AND ( at.rAgentCodeIn IS NULL
							  OR ag.wLineGrp = '' )
					   GROUP BY
						mc.wLocation,
						v.wYearMonth
					 ),
				cteAllIOUTran
				  AS (
					   SELECT
						cteNormalIOUTran.wRtnAmtHKD,
						cteNormalIOUTran.wShowType,
						cteNormalIOUTran.wRefTable,
						cteNormalIOUTran.wYearMonth,
						cteNormalIOUTran.wLocation
					   FROM
						cteNormalIOUTran
					   UNION
					   SELECT
						( CASE WHEN @sSHRInterfaceOn = 'Y' THEN cteSpecialIOUTran.wRtnAmtHKD
							   ELSE 0
						  END ) AS wRtnAmtHKD,
						cteSpecialIOUTran.wShowType,
						cteSpecialIOUTran.wRefTable,
						cteSpecialIOUTran.wYearMonth,
						cteSpecialIOUTran.wLocation
					   FROM
						cteSpecialIOUTran
					 )
			INSERT	INTO #MarkerReturnTypeList
					( wRtnAmtHKD,
					  wShowType,
					  wYearMonth,
					  wLocation )
					SELECT
						SUM(cteAllIOUTran.wRtnAmtHKD),
						cteAllIOUTran.wShowType,
						cteAllIOUTran.wYearMonth,
						cteAllIOUTran.wLocation
					FROM
						cteAllIOUTran
					GROUP BY
						cteAllIOUTran.wShowType,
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
		FROM
			#sRollList AS srl
			FULL JOIN #MarkerReturnTypeList AS mrtl
			ON mrtl.wLocation = srl.wLocation
			   AND mrtl.wShowType = srl.wShowType
			   AND mrtl.wYearMonth = srl.wYearMonth
			FULL JOIN #sOverdueCountList AS socl
			ON socl.wLocation = srl.wLocation
			   AND socl.wShowType = srl.wShowType
			   AND socl.wYearMonth = srl.wYearMonth
			LEFT JOIN #sGameSiteCount AS sgsc
			ON sgsc.wYearMonth = srl.wYearMonth
			   AND srl.wShowType = 'F'
		ORDER BY
			wYearMonth,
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
	END;