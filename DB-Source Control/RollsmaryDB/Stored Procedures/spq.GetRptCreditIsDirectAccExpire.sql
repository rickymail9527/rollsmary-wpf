SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptCreditIsDirectAccExpire]
	(
	  /*
		版面: 直接授信批額過期報表
		Remark : 
		exec [spq].[GetRptCreditIsDirectAccExpire] '2016-09-01 00:00.000', '2016-10-01 00:00.000', '201510', '','Y','Y','Y','Y',''
	*/
	  @pFDate DATETIME2,--R#48102,OP#16925 直接授信批額過期報表新增過濾器篩選
	  @pTDate DATETIME2,--R#48102,OP#16925 直接授信批額過期報表新增過濾器篩選
	  @pYearMth VARCHAR(6),
	  @pIncludeAll VARCHAR(1),  --Y for 所有記錄,O for 有效 20180504，R#48102,OP#16925 直接授信批額過期報表新增過濾器篩選, 參考借貸批額報表
	  @pDirectCreditAcc	VARCHAR(1),  --Y = 只顯示公司授信戶口，R#48102,OP#16925 直接授信批額過期報表新增過濾器篩選, 參考借貸批額報表
	  @pDisplayInactiveAccount VARCHAR(1),  --Y = 顯示不活躍戶口，R#48102,OP#16925 直接授信批額過期報表新增過濾器篩選, 參考借貸批額報表
	  @pNoBadDebts VARCHAR(1),	  --Y = 不顯示壊賬戶口，R#48102,OP#16925 直接授信批額過期報表新增過濾器篩選, 參考借貸批額報表
	  @pLineGrp		NVARCHAR(10)		--20170516 R#30577 加上wLineGrp處理
	)
AS
	BEGIN
		SET NOCOUNT ON;
	--SET FMTONLY OFF
	
	--DECLARE @RtnTable TABLE(
	--	wAgentCodeIn							varchar(18),
	--	wAgentCode_Display						NVARCHAR(30),
	--	wAgentCName								NVARCHAR(50),
	--	wCountry								NVARCHAR(200),
	--	wCreditExpiryDate						DATE,
	--	wCapitalAmt								NUMERIC(18, 4),
	--	wCreditAmt								NUMERIC(18, 4),
	--	wCreditCapitalAmt						NUMERIC(18, 4),
	--	wForeignCapitalAmt						NUMERIC(18, 4),
	--	wMthInterestAmt							NUMERIC(18, 4),
	--	wCashLoanAmt							NUMERIC(18, 4),
	--	wCreditAmtYellow						NUMERIC(18, 4),
	--	wCreditAmtForeign						NUMERIC(18, 4),
	--	wTotCreditAmt							NUMERIC(18, 4),
	--	wOutStanding							NUMERIC(18, 4),
	--	wOutStandingExpire						NUMERIC(18, 4),
	--	wFreezeAmt								NUMERIC(18, 4),
	--	wIOUTypeCReturnAmt						NUMERIC(18, 4),
	--	wRollingAmt								NUMERIC(18, 4),
	--	wCustWinLossAmt							NUMERIC(18, 4),
	--	wUpdDt									DATETIME2(7)		
	--)
	--SELECT * FROM @RtnTable
	--	RETURN
	
		DECLARE	@sCurrRateLst TABLE
			(
			  wCurrCode VARCHAR(3),
			  wToCurrCode VARCHAR(3),
			  wFxRate NUMERIC(9, 6)
			);
		DECLARE	@sCreditExpiryDay INT;
		DECLARE	@sDirectCreditAccAgentLst TABLE
			(
			  wAgentCodeIn VARCHAR(14),
			  wAgentCode_Display NVARCHAR(30),
			  wAgentCName NVARCHAR(50),
			  wCountry NVARCHAR(200),
			  wLineGrp NVARCHAR(10),
			  UNIQUE ( wAgentCodeIn ASC )
			);
		DECLARE	@sCreditTranLst TABLE
			(
			  wAgentCodeIn VARCHAR(14),
			  wCreditExpiryDate DATE,
			  wCapitalAmt NUMERIC(18, 4),
			  wCreditAmt NUMERIC(18, 4),
			  wCreditCapitalAmt NUMERIC(18, 4),
			  wForeignCapitalAmt NUMERIC(18, 4),
			  wMthInterestAmt NUMERIC(18, 4),
			  wCashLoanAmt NUMERIC(18, 4),
			  wCreditAmtYellow NUMERIC(18, 4),
			  wCreditAmtForeign NUMERIC(18, 4) UNIQUE ( wAgentCodeIn ASC )
			);
		DECLARE	@sIOU_OutStandingLst TABLE
			(
			  wAgentCodeIn VARCHAR(14),
			  wOutStanding NUMERIC(18, 4),
			  wOutStandingExpire NUMERIC(18, 4),
			  UNIQUE ( wAgentCodeIn ASC )
			);
		DECLARE	@sLineGrpAgentLst TABLE
			(
			  RowNum INT,
			  wLineGrp NVARCHAR(10),
			  wAgentCodeIn VARCHAR(14),
			  UNIQUE ( wLineGrp ASC, wAgentCodeIn ASC )
			);
		DECLARE	@AgentSummaryDataLst TABLE
			(
			  wAgentCodeIn VARCHAR(14),
			  wAgentCode NVARCHAR(40),
			  wAgentCode_Display NVARCHAR(60),
			  wAgentCName NVARCHAR(60),
			  wAgentLevel INT,
			  wUpLvlAgentCodeIn VARCHAR(14),
			  wUpLvlAgentCode_Display NVARCHAR(60),
			  wUpLvlCName NVARCHAR(60),
			  wCreditAmt NUMERIC(18, 4),
			  wCapitalAmt NUMERIC(18, 4),
			  wMthInterestAmt NUMERIC(18, 4),
			  wCreditCapitalAmt NUMERIC(18, 4),
			  wCashLoanAmt NUMERIC(18, 4),
			  wMasterCasinoCreditAmt NUMERIC(18, 4),
			  wEXPCreditAmt NUMERIC(18, 4),
			  wTTLEXPCreditAmt NUMERIC(18, 4),
			  wCreditAmtYellow NUMERIC(18, 4),
			  wCreditAmtForeign NUMERIC(18, 4),
			  wFreezeAmt NUMERIC(18, 4),
			  wTTLFreezeAmt NUMERIC(18, 4)				

		--凍M(自己)
			  ,
			  wIOUFreezeAmt NUMERIC(18, 4),
			  wIOUFreezeAmt_OD NUMERIC(18, 4)				
		
		--凍M(下線)
			  ,
			  wTTLIOUFreezeAmt NUMERIC(18, 4),
			  wTTLIOUFreezeAmt_OD NUMERIC(18, 4)			

		--個人 未扣凍M 借貸
			  ,
			  wOutstanding_CAP NUMERIC(18, 4),
			  wOutstanding_MTH NUMERIC(18, 4),
			  wOutstanding_MASTER NUMERIC(18, 4),
			  wOutstanding_CREDIT NUMERIC(18, 4),
			  wOutstanding_IOU NUMERIC(18, 4),
			  wOutstanding_CIO NUMERIC(18, 4),
			  wOutstanding_CH NUMERIC(18, 4),
			  wOutstanding_Y NUMERIC(18, 4),
			  wOutstanding_Y_loan NUMERIC(18, 4),
			  wOutstanding_Y_Store NUMERIC(18, 4),
			  wOutstanding_Y_NSettle NUMERIC(18, 4),
			  wOutstanding_F NUMERIC(18, 4),
			  wOutstanding_F_loan NUMERIC(18, 4),
			  wOutstanding_F_Store NUMERIC(18, 4),
			  wOutstanding_F_NSettle NUMERIC(18, 4)		

		--個人 未扣凍M 借貸 -- 未過期
			  ,
			  wOutstanding_CAP_N NUMERIC(18, 4),
			  wOutstanding_MTH_N NUMERIC(18, 4),
			  wOutstanding_MASTER_N NUMERIC(18, 4),
			  wOutstanding_CREDIT_N NUMERIC(18, 4),
			  wOutstanding_IOU_N NUMERIC(18, 4),
			  wOutstanding_CIO_N NUMERIC(18, 4),
			  wOutstanding_CH_N NUMERIC(18, 4),
			  wOutstanding_Y_N NUMERIC(18, 4),
			  wOutstanding_Y_N_loan NUMERIC(18, 4),
			  wOutstanding_F_N NUMERIC(18, 4),
			  wOutstanding_F_N_loan NUMERIC(18, 4)		

		--個人 未扣凍M 借貸 -- 已過期
			  ,
			  wOutstanding_CAP_OD NUMERIC(18, 4),
			  wOutstanding_MTH_OD NUMERIC(18, 4),
			  wOutstanding_MASTER_OD NUMERIC(18, 4),
			  wOutstanding_CREDIT_OD NUMERIC(18, 4),
			  wOutstanding_IOU_OD NUMERIC(18, 4),
			  wOutstanding_CIO_OD NUMERIC(18, 4),
			  wOutstanding_CH_OD NUMERIC(18, 4),
			  wOutstanding_Y_OD NUMERIC(18, 4),
			  wOutstanding_Y_OD_loan NUMERIC(18, 4),
			  wOutstanding_F_OD NUMERIC(18, 4),
			  wOutstanding_F_OD_loan NUMERIC(18, 4)		

	--------------------------------------------	

		--連下線 總 借貸
			  ,
			  wTTLOutstanding_CAP NUMERIC(18, 4),
			  wTTLOutstanding_MTH NUMERIC(18, 4),
			  wTTLOutstanding_MASTER NUMERIC(18, 4),
			  wTTLOutstanding_CREDIT NUMERIC(18, 4),
			  wTTLOutstanding_IOU NUMERIC(18, 4),
			  wTTLOutstanding_CIO NUMERIC(18, 4),
			  wTTLOutstanding_CH NUMERIC(18, 4),
			  wTTLOutstanding_Y NUMERIC(18, 4),
			  wTTLOutstanding_Y_loan NUMERIC(18, 4),
			  wTTLOutstanding_Y_Store NUMERIC(18, 4),
			  wTTLOutstanding_Y_NSettle NUMERIC(18, 4),
			  wTTLOutstanding_F NUMERIC(18, 4),
			  wTTLOutstanding_F_loan NUMERIC(18, 4),
			  wTTLOutstanding_F_Store NUMERIC(18, 4),
			  wTTLOutstanding_F_NSettle NUMERIC(18, 4)	
	
		--連下線 總 借貸 -- 未過期
			  ,
			  wTTLOutstanding_CAP_N NUMERIC(18, 4),
			  wTTLOutstanding_MTH_N NUMERIC(18, 4),
			  wTTLOutstanding_MASTER_N NUMERIC(18, 4),
			  wTTLOutstanding_CREDIT_N NUMERIC(18, 4),
			  wTTLOutstanding_IOU_N NUMERIC(18, 4),
			  wTTLOutstanding_CIO_N NUMERIC(18, 4),
			  wTTLOutstanding_CH_N NUMERIC(18, 4),
			  wTTLOutstanding_Y_N NUMERIC(18, 4),
			  wTTLOutstanding_Y_N_loan NUMERIC(18, 4),
			  wTTLOutstanding_F_N NUMERIC(18, 4),
			  wTTLOutstanding_F_N_loan NUMERIC(18, 4)		

		--連下線 總 借貸 -- 已過期
			  ,
			  wTTLOutstanding_CAP_OD NUMERIC(18, 4),
			  wTTLOutstanding_MTH_OD NUMERIC(18, 4),
			  wTTLOutstanding_MASTER_OD NUMERIC(18, 4),
			  wTTLOutstanding_CREDIT_OD NUMERIC(18, 4),
			  wTTLOutstanding_IOU_OD NUMERIC(18, 4),
			  wTTLOutstanding_CIO_OD NUMERIC(18, 4),
			  wTTLOutstanding_CH_OD NUMERIC(18, 4),
			  wTTLOutstanding_Y_OD NUMERIC(18, 4),
			  wTTLOutstanding_Y_OD_loan NUMERIC(18, 4),
			  wTTLOutstanding_F_OD NUMERIC(18, 4),
			  wTTLOutstanding_F_OD_loan NUMERIC(18, 4)	

	------------------------------------------------

		--連下線 已扣凍M 借貸
			  ,
			  wRealOutstanding_CAP NUMERIC(18, 4),
			  wRealOutstanding_MTH NUMERIC(18, 4),
			  wRealOutstanding_MASTER NUMERIC(18, 4),
			  wRealOutstanding_CREDIT NUMERIC(18, 4),
			  wRealOutstanding_IOU NUMERIC(18, 4),
			  wRealOutstanding_CIO NUMERIC(18, 4),
			  wRealOutstanding_CH NUMERIC(18, 4),
			  wRealOutstanding_Y NUMERIC(18, 4),
			  wRealOutstanding_F NUMERIC(18, 4)			
	
		--連下線 已扣凍M 借貸 -- 未過期
			  ,
			  wRealOutstanding_CAP_N NUMERIC(18, 4),
			  wRealOutstanding_MTH_N NUMERIC(18, 4),
			  wRealOutstanding_MASTER_N NUMERIC(18, 4),
			  wRealOutstanding_CREDIT_N NUMERIC(18, 4),
			  wRealOutstanding_IOU_N NUMERIC(18, 4),
			  wRealOutstanding_CIO_N NUMERIC(18, 4),
			  wRealOutstanding_CH_N NUMERIC(18, 4),
			  wRealOutstanding_Y_N NUMERIC(18, 4),
			  wRealOutstanding_F_N NUMERIC(18, 4)			

		--連下線 已扣凍M 借貸 -- 已過期
			  ,
			  wRealOutstanding_CAP_OD NUMERIC(18, 4),
			  wRealOutstanding_MTH_OD NUMERIC(18, 4),
			  wRealOutstanding_MASTER_OD NUMERIC(18, 4),
			  wRealOutstanding_CREDIT_OD NUMERIC(18, 4),
			  wRealOutstanding_IOU_OD NUMERIC(18, 4),
			  wRealOutstanding_CIO_OD NUMERIC(18, 4),
			  wRealOutstanding_CH_OD NUMERIC(18, 4),
			  wRealOutstanding_Y_OD NUMERIC(18, 4),
			  wRealOutstanding_F_OD NUMERIC(18, 4),
			  UNIQUE ( wAgentCodeIn ASC, wAgentLevel ASC )
			);

		CREATE TABLE #sTmpLevelList
			(
			  wAgentCodeIn VARCHAR(14),
			  wLvlAgentCodeIn VARCHAR(14),
			  wShareLevel INT,
			  wLevel INT
			);
		CREATE INDEX TmpLevelList_idx ON #sTmpLevelList (wAgentCodeIn ASC)

		CREATE TABLE #sTmpLevelList_Marker
			(
			  wAgentCodeIn VARCHAR(14),
			  wLvlAgentCodeIn VARCHAR(14),
			  wShareLevel INT,
			  wLevel INT
			);
		CREATE INDEX TmpLevelList_Marker_idx ON #sTmpLevelList_Marker (wAgentCodeIn ASC)

		CREATE TABLE #sTmpLevelListOwn
			(
			  wAgentCodeIn VARCHAR(14),
			  wAgentCode NVARCHAR(20),
			  wAgentCode_Display NVARCHAR(30),
			  wAgentCName NVARCHAR(50),
			  wSort1 NVARCHAR(20),
			  wSort2 NVARCHAR(20),
			  wSort3 NVARCHAR(20),
			  wShareLevel INT,
			  wLineGrp NVARCHAR(10),
			  wViewGrp NVARCHAR(10),
			);

		DECLARE @sAgentCodeIn VARCHAR(14) = '' --R#48102,OP#16925 直接授信批額過期報表新增過濾器篩選,  暫時不需要Filter wAgentCodeIn

		SET @pDisplayInactiveAccount = CASE WHEN ISNULL(@pDisplayInactiveAccount,'') = '' THEN 'N' ELSE @pDisplayInactiveAccount END;
		SET @pNoBadDebts = CASE WHEN ISNULL(@pNoBadDebts,'') = '' THEN 'N' ELSE @pNoBadDebts END;

	----------------------------------------------------------------------------
		INSERT	INTO #sTmpLevelList
				SELECT
					vs.wAgentCodeIn,
					vs.wLvlAgentCodeIn,
					vs.wShareLevel,
					0 AS mAgentLevel
				FROM
					dbo.fnGetLevelListWithFilter(NULL, @pYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'Y') vs;

		INSERT	INTO #sTmpLevelList_Marker
				SELECT
					vs.wAgentCodeIn,
					vs.wLvlAgentCodeIn,
					vs.wShareLevel,
					0 AS mAgentLevel
				FROM
					dbo.fnGetLevelListWithFilter(NULL, @pYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'Y') vs;

		INSERT	#sTmpLevelListOwn
				SELECT
					vs.wAgentCodeIn,
					m.wAgentCode,
					m.wAgentCode_Display,
					m.wCName,
					m.wSort1,
					m.wSort2,
					m.wSort3,
					vs.wShareLevel,
					m.wLineGrp,
					m.wViewGrp
				FROM
					dbo.mAgentLevel vs
					LEFT JOIN dbo.mAgent m
					ON m.wAgentCodeIn = vs.wAgentCodeIn
				WHERE
					( vs.wEffectYearMth <= @pYearMth
					  AND ( vs.wExpireYearMth = ''
							OR vs.wExpireYearMth >= @pYearMth ) )
					AND vs.wAgentCodeIn = vs.wLvlAgentCodeIn;

	----------------------------------------------------------------------------
		SELECT
			@sCreditExpiryDay = CONVERT(INT, wValue)
		FROM
			dbo.mSysTable
		WHERE
			wItemCode = 'DIRECTCREDITEXPIRYDAY';

		INSERT	INTO @sCurrRateLst
				( wCurrCode,
				  wToCurrCode,
				  wFxRate )
				SELECT
					wCurr AS wCurrCode,
					wToCurr AS wToCurrCode,
					wFxRate
				FROM
					dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now());

		INSERT	INTO @sDirectCreditAccAgentLst
				( wAgentCodeIn,
				  wAgentCode_Display,
				  wAgentCName,
				  wCountry,
				  wLineGrp )
				SELECT
					m.wAgentCodeIn,
					m.wAgentCode_Display,
					m.wCName AS wAgentCName,
					( CASE WHEN ( m.wNationality = 'CHN' ) THEN ISNULL(cd_Pro.wCName, '') + ISNULL(cd_Pro.wCSuffix, '') + ISNULL(cd_City.wCName, '') + ISNULL(cd_City.wCSuffix, '') + 
															     ISNULL(cd_Coun.wCName, '') + ISNULL(cd_Coun.wCSuffix, '') + ISNULL(cd_Street.wCName, '') + ISNULL(cd_Street.wCSuffix, '')
						   ELSE country.wCName
					  END ) AS wCountry,
					m.wLineGrp
				FROM
					dbo.mAgent m
					INNER JOIN dbo.mAgentExt mae
					ON mae.wAgentCodeIn = m.wAgentCodeIn
					LEFT JOIN dbo.mCountry country
					ON m.wNationality = country.wCountryCode
					LEFT JOIN dbo.mCountryDtl cd_Pro
					ON mae.wProvinceCode = cd_Pro.wCountryDtlCode
					LEFT JOIN mCountryDtl cd_City 
					ON mae.wCityCode = cd_City.wCountryDtlCode
					LEFT JOIN mCountryDtl cd_Coun 
					ON mae.wCountyCode = cd_Coun.wCountryDtlCode
					LEFT JOIN mCountryDtl cd_Street 
					ON mae.wStreetCode = cd_Street.wCountryDtlCode
				WHERE
					--m.wIsDirectCreditAcc = 'Y'
					(ISNULL(@pDirectCreditAcc,'') = '' OR m.wIsDirectCreditAcc = @pDirectCreditAcc)
			--AND (@sAgentCodeIn !='' AND m.wAgentCodeIn = @sAgentCodeIn)	-- 20160919, marco, 臨時checking, 必需輸入AgentCodeIn
					AND ( @sAgentCodeIn = ''
						  OR m.wAgentCodeIn = @sAgentCodeIn )
					AND (m.wStatus = 'A'
					      OR (m.wStatus IN ('A', 'I') AND @pDisplayInactiveAccount = 'Y'))
					AND (@pNoBadDebts = 'N' 
						  OR (@pNoBadDebts = 'Y' AND ISNULL(mae.wCreditBlackList, 'N') = 'N'));
		
		;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreditExpiryDate, wCurDateTime, wCapitalAmt, wCreditAmt , wCreditCapitalAmt, wForeignCapitalAmt,
			wMthInterestAmt, wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign, wCurrCode, wStatus
			FROM dbo.eCreditTran AS ect WITH (nolock)
			-- UNION ALL
			-- SELECT RowID, wAgentCodeIn, wCreditExpiryDate, wCurDateTime, wCapitalAmt, wCreditAmt , wCreditCapitalAmt, wForeignCapitalAmt,
			-- wMthInterestAmt, wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign, wCurrCode, wStatus 
			-- FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		INSERT	@sCreditTranLst
				( wAgentCodeIn,
				  wCreditExpiryDate,
				  wCapitalAmt,
				  wCreditAmt,
				  wCreditCapitalAmt,
				  wForeignCapitalAmt,
				  wMthInterestAmt,
				  wCashLoanAmt,
				  wCreditAmtYellow,
				  wCreditAmtForeign )
				SELECT
					ec.wAgentCodeIn,
					ISNULL(MAX(ec.wCreditExpiryDate), CONVERT(DATE, DATEADD(DAY, @sCreditExpiryDay, MAX(ec.wCurDateTime)))) AS wCreditExpiryDate,
					SUM(ISNULL(ec.wCapitalAmt, 0) * crl.wFxRate) AS wCapitalAmt,
					SUM(ISNULL(ec.wCreditAmt, 0) * crl.wFxRate) AS wCreditAmt,
					SUM(ISNULL(ec.wCreditCapitalAmt, 0) * crl.wFxRate) AS wCreditCapitalAmt,
					SUM(ISNULL(ec.wForeignCapitalAmt, 0) * crl.wFxRate) AS wForeignCapitalAmt,
					SUM(ISNULL(ec.wMthInterestAmt, 0) * crl.wFxRate) AS wMthInterestAmt,
					SUM(ISNULL(ec.wCashLoanAmt, 0) * crl.wFxRate) AS wCashLoanAmt,
					SUM(ISNULL(ec.wCreditAmtYellow, 0) * crl.wFxRate) AS wCreditAmtYellow,
					SUM(ISNULL(ec.wCreditAmtForeign, 0) * crl.wFxRate) AS wCreditAmtForeign
				FROM
					cteAllCreditTran ec
					INNER JOIN @sDirectCreditAccAgentLst cdca
					ON cdca.wAgentCodeIn = ec.wAgentCodeIn
					INNER JOIN @sCurrRateLst crl
					ON crl.wCurrCode = ec.wCurrCode
				WHERE
					(@pIncludeAll = 'Y' OR ec.wStatus = 'O')
					AND (ISNULL(ec.wCreditExpiryDate, CONVERT(DATE, DATEADD(DAY, @sCreditExpiryDay, ec.wCurDateTime))) BETWEEN @pFDate AND @pTDate) 
				GROUP BY
					ec.wAgentCodeIn
		;WITH	cteAgentLineGrp
				  AS (
					   SELECT
						wLineGrp
					   FROM
						@sDirectCreditAccAgentLst
					   GROUP BY
						wLineGrp
					 )
			INSERT	INTO @sLineGrpAgentLst
					( RowNum,
					  wLineGrp,
					  wAgentCodeIn )
					SELECT
						ROW_NUMBER() OVER ( ORDER BY m.wAgentCodeIn ) AS RowNum,
						m.wLineGrp,
						m.wAgentCodeIn
					FROM
						dbo.mAgent m
						INNER JOIN cteAgentLineGrp alg
						ON alg.wLineGrp = m.wLineGrp
					WHERE
						m.wAgentLevel = 1
						AND m.wUpLvlAgentCodeIn = ''
						AND (m.wStatus = 'A' OR (m.wStatus IN ('A', 'I') AND @pDisplayInactiveAccount = 'Y'))
						AND m.wType = 'AGENT';

		--2018-05-23 即時唱M太久了，所以改成mAgentCredit，不過要把唱M的時間Get出去
		--DECLARE
		--	@sLoopCount INT = 0,
		--	@sLoopEnd INT,
		--	@sUpAgentCodeIn VARCHAR(14);

		--SELECT
		--	@sLoopEnd = COUNT(wLineGrp)
		--FROM
		--	@sLineGrpAgentLst;

		--WHILE ( @sLoopCount < @sLoopEnd )
		--	BEGIN
		--		SELECT
		--			@sUpAgentCodeIn = wAgentCodeIn
		--		FROM
		--			@sLineGrpAgentLst
		--		WHERE
		--			RowNum = @sLoopCount + 1;

		--		INSERT	INTO @AgentSummaryDataLst
		--				EXEC spq.GetAgentSummaryCredit_Dtl_V3 @sUpAgentCodeIn, 'N', 'A', 'N';

		--		SET @sLoopCount = @sLoopCount + 1;
		--	END
----------------------------------------------------------------
--All RollTran
	--;with cteAllRollTran AS
	--(
	--	Select RowID, wTranNo, wAgentCodeIn, wCustWinLoss, wCurrCode, wPeriodCodeIn, wCageCodeIn from arch.vwRollTran WITH (nolock)
	--	UNION ALL
	--	Select RowID, wTranNo, wAgentCodeIn, wCustWinLoss, wCurrCode, wPeriodCodeIn, wCageCodeIn from dbo.eRollTran WITH (nolock)
	--)
	--SELECT Distinct rt.* INTO #sAllRollTran
	--FROM dbo.mAgent ma WITH (nolock)
	--INNER JOIN #sTmpLevelList stll WITH (nolock) ON stll.wAgentCodeIn = ma.wAgentCodeIn
	--INNER JOIN cteAllRollTran rt WITH (nolock) ON ma.wAgentCodeIn = rt.wAgentCodeIn

	--;with cteAllRollTranDtl AS
	--(
	--	Select RowID, wTranNo, wYear, wMonth, wRolling, wCurrCode
	--	from arch.vwRollTranDtl WITH (nolock)
	--	UNION ALL
	--	Select RowID, wTranNo, wYear, wMonth, wRolling, wCurrCode
	--	from dbo.eRollTranDtl WITH (nolock)
	--)
	--SELECT rtd.* INTO #sAllRollTranDtl
	--FROM #sAllRollTran rt
	--INNER JOIN cteAllRollTranDtl rtd WITH (nolock) ON rt.wTranNo = rtd.wTranNo
	--Where rtd.wYear + rtd.wMonth = @pYearMth
----------------------------------------------------------------
--Return result
	;
	DECLARE @sYearMth VARCHAR(7);

	SELECT @sYearMth = SUBSTRING(@pYearMth, 1, 4) + '-' + SUBSTRING(@pYearMth, 5, 6)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

		;WITH cteAllRollTran AS
	     (
	         Select RowID, wTranNo, wAgentCodeIn, wCustWinLoss, wCurrCode, wPeriodCodeIn, wCageCodeIn from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
	         UNION ALL
	         Select RowID, wTranNo, wAgentCodeIn, wCustWinLoss, wCurrCode, wPeriodCodeIn, wCageCodeIn from dbo.eRollTran WITH (nolock)
	     ), cteAllRollTranDtl AS
	     (
	         Select RowID, wTranNo, wYear, wMonth, wRolling, wCurrCode
	         from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
	         UNION ALL
	         Select RowID, wTranNo, wYear, wMonth, wRolling, wCurrCode
	         from dbo.eRollTranDtl WITH (nolock)
	     ), cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wAmount, wCurrCode, wTranType, wCurDateTime, wReturnType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wAmount, wCurrCode, wTranType, wCurDateTime, wReturnType FROM arch.vwIOUTran AS vit
		),
		cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wAmount, wCurrCode, wTranType, wCurDateTime, wReturnType FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAgentCodeIn, wAmount, wCurrCode, wTranType, wCurDateTime, wReturnType FROM arch.vwSpecialIOUTran AS vsit
		),
		cteIOUTranReturnTypeC
				  AS (
					   -- 現碼回M
		SELECT
			eit.wAgentCodeIn,
			SUM(eit.wAmount * crl.wFxRate) AS wIOUTypeCReturnAmt
		FROM
			cteAllIOUTran eit
			INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = eit.wAgentCodeIn
			INNER JOIN @sCurrRateLst crl
			ON crl.wCurrCode = eit.wCurrCode
		WHERE
			--ma.wIsDirectCreditAcc = 'Y' AND 
			eit.wTranType LIKE '%R'
			--AND msp.wYear + msp.wMonth = @pYearMth
			AND eit.wCurDateTime LIKE '%'+ @sYearMth +'%'
			AND eit.wReturnType = 'C'
		GROUP BY
			eit.wAgentCodeIn
					 ),
				cteSpecialIOUTranReturnTypeC
				  AS (
					   -- 現碼回M
		SELECT
			esit.wAgentCodeIn,
			SUM(esit.wAmount * crl.wFxRate) AS wSpecialIOUTypeCReturnAmt
		FROM
			cteAllSpecialIOUTran esit
			INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = esit.wAgentCodeIn
			INNER JOIN @sCurrRateLst crl
			ON crl.wCurrCode = esit.wCurrCode
		WHERE
			--ma.wIsDirectCreditAcc = 'Y' AND 
			esit.wTranType LIKE '%R'
			--AND msp.wYear + msp.wMonth = @pYearMth
			AND esit.wCurDateTime LIKE '%'+ @sYearMth +'%'
			AND esit.wReturnType = 'C'
		GROUP BY
			esit.wAgentCodeIn
					 ),
				cteRollingList
				  AS (
					   -- 本月轉碼連下線
		SELECT
			ert.wAgentCodeIn,
			SUM(ertd.wRolling * crl.wFxRate) AS wRollingAmt
		FROM
			dbo.mAgent ma
			INNER JOIN #sTmpLevelList stll
			ON ma.wAgentCodeIn = stll.wAgentCodeIn
			INNER JOIN cteAllRollTran ert
			ON ert.wAgentCodeIn = ma.wAgentCodeIn
			INNER JOIN cteAllRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
			INNER JOIN @sCurrRateLst crl
			ON crl.wCurrCode = ertd.wCurrCode
		WHERE
			--ma.wIsDirectCreditAcc = 'Y' AND 
			ertd.wYear + ertd.wMonth = @pYearMth
		GROUP BY
			ert.wAgentCodeIn
					 ),
				cteWinLossList
				  AS (
					   -- 本月輸贏數連下線
		SELECT
			ert.wAgentCodeIn,
			SUM(ISNULL(ert.wCustWinLoss, 0) * crl.wFxRate) AS wCustWinLossAmt
		FROM
			cteAllRollTran ert
			INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = ert.wAgentCodeIn
			INNER JOIN #sTmpLevelList stll
			ON ma.wAgentCodeIn = stll.wAgentCodeIn
			INNER JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
				AND msp.wCageCodeIn = ert.wCageCodeIn
			INNER JOIN @sCurrRateLst crl
			ON crl.wCurrCode = ert.wCurrCode
		WHERE
			--ma.wIsDirectCreditAcc = 'Y' AND 
			msp.wYear + msp.wMonth = @pYearMth
		GROUP BY
			ert.wAgentCodeIn
					 ),
				cteWithDownline
				  AS (
					   SELECT
						stll.wLvlAgentCodeIn,
						SUM(ISNULL(ciou.wIOUTypeCReturnAmt, 0)) AS wIOUTypeCReturnAmt,
						SUM(ISNULL(csiou.wSpecialIOUTypeCReturnAmt, 0)) AS wSpecialIOUTypeCReturnAmt,
						SUM(ISNULL(crl.wRollingAmt, 0)) AS wRollingAmt,
						SUM(ISNULL(cwll.wCustWinLossAmt, 0)) AS wCustWinLossAmt
					   FROM
						dbo.mAgent ma
						INNER JOIN #sTmpLevelList_Marker stll
						ON ma.wAgentCodeIn = stll.wAgentCodeIn

						LEFT JOIN #sTmpLevelListOwn stllo
						ON stllo.wAgentCodeIn = ma.wAgentCodeIn

						LEFT JOIN cteIOUTranReturnTypeC ciou
						ON ciou.wAgentCodeIn = ma.wAgentCodeIn
						LEFT JOIN cteSpecialIOUTranReturnTypeC csiou
						ON csiou.wAgentCodeIn = ma.wAgentCodeIn

						LEFT JOIN cteRollingList crl
						ON crl.wAgentCodeIn = ma.wAgentCodeIn

						LEFT JOIN cteWinLossList cwll
						ON cwll.wAgentCodeIn = ma.wAgentCodeIn
					   WHERE
						ma.wType = 'AGENT'
			--AND ma.wIsDirectCreditAcc = 'Y'
						AND ( stll.wShareLevel IS NULL
							  OR stll.wShareLevel = stllo.wShareLevel )
					   GROUP BY
						stll.wLvlAgentCodeIn
					 )
			SELECT
				ec.wAgentCodeIn,
				cdca.wAgentCode_Display,
				cdca.wAgentCName,
				cdca.wCountry,
				ec.wCapitalAmt,
				ec.wCreditAmt,
				ec.wCreditCapitalAmt,
				ec.wForeignCapitalAmt,
				ec.wMthInterestAmt,
				ec.wCashLoanAmt,
				ec.wCreditAmtYellow,
				ec.wCreditAmtForeign,
				( ec.wCapitalAmt + ec.wCreditAmt + ec.wCreditCapitalAmt + ec.wForeignCapitalAmt + ec.wMthInterestAmt + ec.wCashLoanAmt + ec.wCreditAmtYellow
				  + ec.wCreditAmtForeign ) AS wTotCreditAmt,
				ec.wCreditExpiryDate,
				ISNULL(rd.wTTLFreezeAmt, 0) AS wFreezeAmt,
				ISNULL(rd.wRealOutstanding_CAP, 0) + ISNULL(rd.wRealOutstanding_IOU, 0) + ISNULL(rd.wRealOutstanding_CIO, 0) + ISNULL(rd.wOutstanding_CH, 0)
				+ ISNULL(rd.wRealOutstanding_Y, 0) + ISNULL(rd.wRealOutstanding_F, 0) + ISNULL(rd.wRealOutstanding_POKER, 0) AS wOutStanding,
				ISNULL(rd.wRealOutstanding_CAP_OD, 0) + ISNULL(rd.wRealOutstanding_IOU_OD, 0) + ISNULL(rd.wRealOutstanding_CIO_OD, 0) + ISNULL(rd.wOutstanding_CH_OD, 0)
				+ ISNULL(rd.wOutstanding_Y_OD, 0) + ISNULL(rd.wOutstanding_F_OD, 0) + ISNULL(rd.wOutstanding_POKER_OD, 0) AS wOutStandingExpire,
				( ISNULL(cwdl.wIOUTypeCReturnAmt, 0) + ISNULL(cwdl.wSpecialIOUTypeCReturnAmt, 0) ) AS wIOUTypeCReturnAmt,
				ISNULL(cwdl.wRollingAmt, 0) AS wRollingAmt,
				ISNULL(cwdl.wCustWinLossAmt, 0) AS wCustWinLossAmt,
				rd.wUpdDt --2018-05-23 即時唱M太久了，所以改成mAgentCredit，不過要把唱M的時間Get出去
			FROM
				@sCreditTranLst ec
				INNER JOIN @sDirectCreditAccAgentLst cdca
				ON cdca.wAgentCodeIn = ec.wAgentCodeIn
				INNER JOIN @sLineGrpAgentLst lga
				ON lga.wLineGrp = cdca.wLineGrp
				LEFT JOIN @sIOU_OutStandingLst iosl
				ON iosl.wAgentCodeIn = ec.wAgentCodeIn
				--LEFT JOIN @AgentSummaryDataLst rd
				LEFT JOIN dbo.mAgentCredit rd --2018-05-23 即時唱M太久了，所以改成mAgentCredit，不過要把唱M的時間Get出去
				ON rd.wAgentCodeIn = ec.wAgentCodeIn AND rd.wType = 'LIVE'
				LEFT JOIN cteWithDownline cwdl
				ON cwdl.wLvlAgentCodeIn = ec.wAgentCodeIn
				LEFT JOIN dbo.mAgent AS ma			--20170516 R#30577 加上wLineGrp處理
				ON ma.wAgentCodeIn = ec.wAgentCodeIn
				WHERE @pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp	--20170516 R#30577 加上wLineGrp處理


		IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
			DROP TABLE #sTmpLevelList

		IF OBJECT_ID('tempdb..#sTmpLevelList_Marker') IS NOT NULL 
			DROP TABLE #sTmpLevelList_Marker

		IF OBJECT_ID('tempdb..#sTmpLevelListOwn') IS NOT NULL 
			DROP TABLE #sTmpLevelListOwn
		
	END;




GO
