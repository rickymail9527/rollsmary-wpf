SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_ForAgentDataRpt]
	(
	  /*
		exec spq.GetAgentSummary '','aa10', '',''
		exec [spq].[GetAgentSummary_ForAgentDataRpt] '','','','','1000010180',''
	*/
	  @pCageCodeIn VARCHAR(14),
	  @pAgentCode AS NVARCHAR(20),
	  @pAgentCName AS NVARCHAR(60),
	  @pAgentEName AS NVARCHAR(80),
	  @pAgentCodeIn VARCHAR(14),
	  @pLocation NVARCHAR(50)
	)
AS
	BEGIN
		SET NOCOUNT ON;
		SET FMTONLY OFF;

	-- SHR_MODE ----------------------------------------------------------------
		DECLARE
			@sDefaultMainCompNo INT,
			@sDefaultMainCageCodeIn Varchar(14),
			@sLocationGrp VARCHAR(15);
		DECLARE
			@sYearMth VARCHAR(6),
			@sYear VARCHAR(4),
			@sMonth VARCHAR(2);
		DECLARE	@sSHRInterfaceOn VARCHAR(1) = 'N';

		SET @pAgentCode = ISNULL(@pAgentCode, '');
		SET @pAgentCName = ISNULL(@pAgentCName, '');
		SET @pAgentEName = ISNULL(@pAgentEName, '');


		IF ISNULL(@pAgentCodeIn, '') = ''
			AND ( NOT ISNULL(@pAgentCode, '') = ''
				  OR NOT ISNULL(@pAgentCName, '') = ''
				  OR NOT ISNULL(@pAgentEName, '') = '' )
			BEGIN
				SELECT TOP 1
					@pAgentCodeIn = wAgentCodeIn
				FROM
					mAgent
				WHERE
					wStatus IN ( 'A', 'I' )
					AND ( wAgentCode = @pAgentCode
						  OR wAgentCode_Old = @pAgentCode
						  OR wAgentCode_Src = @pAgentCode
						  OR wCName = @pAgentCName
						  OR wEName = @pAgentEName )
					AND wType NOT IN ( 'AUTH' );
			END;

		SET @sLocationGrp = (
							  SELECT TOP 1
								wLocationGrp
							  FROM
								mCompany
							  WHERE
								wLocation = @pLocation
							);
		SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp);
		Select @sDefaultMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaultMainCompNo 
			AND wCageCode ='001'

		SELECT
			@sYear = wYear,
			@sMonth = wMonth,
			@sYearMth = wYear + wMonth
		FROM
			mSettlePeriod s
			INNER JOIN (
						 SELECT
							wDate
						 FROM
							eCompShift
						 WHERE
							wCompNo = @sDefaultMainCompNo
							AND wCageCodeIn = @sDefaultMainCageCodeIn
							AND wComplete = 0
					   ) f
			ON f.wDate BETWEEN s.wStartDate AND s.wEndDate
			   AND s.wCompNo = @sDefaultMainCompNo
			   AND s.wCageCodeIn = @sDefaultMainCageCodeIn;
			   

	--PRINT @sYearMth;
	--SELECT * FROM #sAgentCodeIn;
	--RETURN;
	----------------------------------------------------------------------------
		DECLARE
			@sIOUPenalty NUMERIC(18, 4),
			@sIOUPenaltyForeignHKD NUMERIC(18, 4);
		DECLARE
			@sIOUYPenalty NUMERIC(18, 4),
			@sIOUYPenaltyForeignHKD NUMERIC(18, 4);
		DECLARE
			@sIOUFPenalty NUMERIC(18, 4),
			@sIOUFPenaltyForeignHKD NUMERIC(18, 4);

	-- Remark: if location is macau, then need to include foreign Penalty (in HKD)
		IF @sSHRInterfaceOn = 'Y'
			BEGIN
				WITH cteAllIOUPenalty AS (
				    SELECT RowID, wMType, wCurPenalty, wCurPenaltyHKD, wTotSettleAmtHKD, wTotSettleAmt, wCompNo, wCageCodeIn,
					wActionType, wDisable_Current, wDisable_Permanent, wStatus, wAgentCodeIn 
					FROM dbo.eIOUPenalty AS eip
				    -- UNION ALL
				    -- SELECT RowID, wMType, wCurPenalty, wCurPenaltyHKD, wTotSettleAmtHKD, wTotSettleAmt, wCompNo, wCageCodeIn,
					-- wActionType, wDisable_Current, wDisable_Permanent, wStatus, wAgentCodeIn  
					-- FROM arch.vwIOUPenalty AS vip
			     )
				SELECT
					@sIOUPenalty = SUM(CASE	WHEN wMType = 'IOU'
												 AND mc.wLocation = @pLocation THEN ( ISNULL(ip.wCurPenalty, 0) - ISNULL(ip.wTotSettleAmt, 0) )
											ELSE 0
									   END),
					@sIOUYPenalty = SUM(CASE WHEN wMType = 'Y'
												  AND mc.wLocation = @pLocation THEN ( ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0) )
											 ELSE 0
										END),
					@sIOUFPenalty = SUM(CASE WHEN wMType = 'F'
												  AND mc.wLocation = @pLocation THEN ( ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0) )
											 ELSE 0
										END),
					@sIOUPenaltyForeignHKD = SUM(CASE WHEN wMType = 'IOU'
														   AND mc.wLocation != @pLocation THEN ( ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0) )
													  ELSE 0
												 END),
					@sIOUYPenaltyForeignHKD = SUM(CASE WHEN wMType = 'Y'
															AND mc.wLocation != @pLocation
													   THEN ( ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0) )
													   ELSE 0
												  END),
					@sIOUFPenaltyForeignHKD = SUM(CASE WHEN wMType = 'F'
															AND mc.wLocation != @pLocation
													   THEN ( ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0) )
													   ELSE 0
												  END)
				FROM
					cteAllIOUPenalty ip
					LEFT JOIN mCompany mc
					ON ip.wCompNo = mc.wCompNo
					LEFT JOIN mCage cg
					ON cg.wCageCodeIn = ip.wCageCodeIn
				WHERE
					ip.wActionType = ''
					AND ip.wDisable_Current != 1
					AND ip.wDisable_Permanent != 1
					AND ip.wStatus = 'O'
					AND ip.wAgentCodeIn = @pAgentCodeIn
					AND ( @pLocation IN ( '', 'macau' )
						  OR mc.wLocation = @pLocation );
			END;

		DECLARE	@sCountAuth INT;
		DECLARE	@sAgentCode NVARCHAR(20);

		SELECT
			@sAgentCode = wAgentCode
		FROM
			mAgent
		WHERE
			wAgentCodeIn = @pAgentCodeIn;

		SELECT
			@sCountAuth = COUNT(*)
		FROM
			mAgent
		WHERE
			wAgentCode = @sAgentCode
			AND wType = 'AUTH'
			AND wStatus = 'A';

	--INSERT INTO @temp SELECT wAgentCodeIn FROM mAgentLevel WHERE wLvlAgentCodeIn = @pAgentCodeIn;
		DECLARE	@sAgentTypeRatioV2 AS TABLE
			(
			  [wAgentCodeIn] VARCHAR(14),
			  [wAgentCount] INT,
			  [wGamblersCount] INT,
			  [wAgentCapital] DECIMAL(22, 4),
			  [wGamblersCapital] DECIMAL(22, 4),
			  [wAgentType] VARCHAR(15)
			);

		INSERT	INTO @sAgentTypeRatioV2
				( wAgentCodeIn,
				  wAgentCount,
				  wGamblersCount,
				  wAgentCapital,
				  wGamblersCapital,
				  wAgentType )
				EXEC [spq].[GetAgentTypeRatioV2] @pAgentCodeIn, '', '', 0;

        /********************************************************************************************************************************************************************/

		DECLARE	@sNow DATETIME2 = dbo.fnUTC8Now();

		SELECT
			*
		INTO
			#sCurrList
		FROM
			dbo.fnGetCurrList_All('', 'HKD', '', '');

		SELECT
			ma.wAgentCodeIn,
			wDayPassed = MAX(CASE WHEN miou.wMType NOT IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
								  ELSE 0
							 END),
			wDayPassed_Y = MAX(CASE	WHEN miou.wMType IN ( 'Y' )
									THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
									ELSE 0
							   END),
			wDayPassed_F = MAX(CASE	WHEN miou.wMType IN ( 'F' )
									THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
									ELSE 0
							   END)
		INTO
			#sDayPassedLst
		FROM
			dbo.mAgent ma
			LEFT JOIN mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn
		WHERE
			miou.wCheckOutDateTime IS NOT NULL
			AND ISNULL(miou.wBadDebt, 'N') = 'N'
			AND ma.wAgentCodeIn = @pAgentCodeIn
		GROUP BY
			ma.wAgentCodeIn;

		SELECT
			mab.wAgentCodeIn,
			SUM(mab.wStoreCashChip * fgcla.wFxRate) AS wBAmount,
			SUM(wHoldChipAmt * fgcla.wFxRate) AS wHoldChipAmt
		INTO
			#sAgentSummary_Amount
		FROM
			dbo.mAgentBal mab
			LEFT JOIN #sCurrList AS fgcla
			ON fgcla.wCurrCode = mab.wCurrCode
		WHERE
			mab.wAgentCodeIn = @pAgentCodeIn
		GROUP BY
			mab.wAgentCodeIn;

        ;WITH cteAllCreditTranPreset AS (
			SELECT RowID, wCreditCapitalAmt, wCurrCode, wAgentCodeIn, wStatus FROM dbo.eCreditTranPreset AS ectp WITH (nolock)
			-- UNION ALL
			-- SELECT RowID, wCreditCapitalAmt, wCurrCode, wAgentCodeIn, wStatus FROM arch.vwCreditTranPreset AS vctp WITH (nolock)
		)
		SELECT
			@pAgentCodeIn AS wAgentCodeIn,
			ISNULL(SUM(ectp.wCreditCapitalAmt * fgcla.wFxRate), 0) AS wCreditCapitalAmt
		INTO
			#sCreditPreset
		FROM
			cteAllCreditTranPreset AS ectp
			LEFT JOIN #sCurrList AS fgcla
			ON fgcla.wCurrCode = ectp.wCurrCode
		WHERE
			ectp.wAgentCodeIn = @pAgentCodeIn
			AND ectp.wStatus = 'A';

		CREATE TABLE #sAgentSummaryCredit
			(
			  [wAgentCodeIn] VARCHAR(14),
			  [wAgentCode] NVARCHAR(40),
			  [wAgentCode_Display] NVARCHAR(60),
			  [wCName] NVARCHAR(60),
			  [wAgentLevel] INT,
			  [wIsDirectCreditAcc] CHAR(1),
			  [wUpLvlAgentCodeIn] VARCHAR(14),
			  [wUpLvlAgentCode_Display] NVARCHAR(60),
			  [wUpLvlCName] NVARCHAR(60),
			  [wURemark] VARCHAR(20),
			  [wCreditAmt] DECIMAL(18, 4),
			  [wCapitalAmt] DECIMAL(18, 4),
			  [wMthInterestAmt] DECIMAL(18, 4),
			  [wCreditCapitalAmt] DECIMAL(18, 4),
			  [wCashLoanAmt] DECIMAL(18, 4),
			  [wMasterCasinoCreditAmt] DECIMAL(18, 4),
			  [wEXPCreditAmt] DECIMAL(18, 4),
			  [wTTLEXPCreditAmt] DECIMAL(18, 4),
			  [wCreditAmtYellow] DECIMAL(18, 4),
			  [wCreditAmtForeign] DECIMAL(18, 4),
			  [wPokerCreditAmt] DECIMAL(18, 4),
			  [wFreezeAmt] DECIMAL(18, 4),
			  [wTTLFreezeAmt] DECIMAL(18, 4),
			  [wIOUFreezeAmt] DECIMAL(18, 4),
			  [wIOUFreezeAmt_OD] DECIMAL(18, 4),
			  [wTTLIOUFreezeAmt] DECIMAL(18, 4),
			  [wTTLIOUFreezeAmt_OD] DECIMAL(18, 4),
			  [wOutstanding_CAP] DECIMAL(18, 4),
			  [wOutstanding_MTH] DECIMAL(18, 4),
			  [wOutstanding_MASTER] DECIMAL(18, 4),
			  [wOutstanding_CREDIT] DECIMAL(18, 4),
			  [wOutstanding_IOU] DECIMAL(18, 4),
			  [wOutstanding_CIO] DECIMAL(18, 4),
			  [wOutstanding_CH] DECIMAL(18, 4),
			  [wOutstanding_Y] DECIMAL(18, 4),
			  [wOutstanding_Y_loan] DECIMAL(18, 4),
			  [wOutstanding_Y_Store] DECIMAL(18, 4),
			  [wOutstanding_Y_NSettle] DECIMAL(18, 4),
			  [wOutstanding_F] DECIMAL(18, 4),
			  [wOutstanding_F_loan] DECIMAL(18, 4),
			  [wOutstanding_F_Store] DECIMAL(18, 4),
			  [wOutstanding_F_NSettle] DECIMAL(18, 4),
			  [wOutstanding_POKER] DECIMAL(18, 4),
			  [wOutstanding_CAP_N] DECIMAL(18, 4),
			  [wOutstanding_MTH_N] DECIMAL(18, 4),
			  [wOutstanding_MASTER_N] DECIMAL(18, 4),
			  [wOutstanding_CREDIT_N] DECIMAL(18, 4),
			  [wOutstanding_IOU_N] DECIMAL(18, 4),
			  [wOutstanding_CIO_N] DECIMAL(18, 4),
			  [wOutstanding_CH_N] DECIMAL(18, 4),
			  [wOutstanding_Y_N] DECIMAL(18, 4),
			  [wOutstanding_Y_N_loan] DECIMAL(18, 4),
			  [wOutstanding_F_N] DECIMAL(18, 4),
			  [wOutstanding_F_N_loan] DECIMAL(18, 4),
			  [wOutstanding_POKER_N] DECIMAL(18, 4),
			  [wOutstanding_CAP_OD] DECIMAL(18, 4),
			  [wOutstanding_MTH_OD] DECIMAL(18, 4),
			  [wOutstanding_MASTER_OD] DECIMAL(18, 4),
			  [wOutstanding_CREDIT_OD] DECIMAL(18, 4),
			  [wOutstanding_IOU_OD] DECIMAL(18, 4),
			  [wOutstanding_CIO_OD] DECIMAL(18, 4),
			  [wOutstanding_CH_OD] DECIMAL(18, 4),
			  [wOutstanding_Y_OD] DECIMAL(18, 4),
			  [wOutstanding_Y_OD_loan] DECIMAL(18, 4),
			  [wOutstanding_F_OD] DECIMAL(18, 4),
			  [wOutstanding_F_OD_loan] DECIMAL(18, 4),
			  [wOutstanding_POKER_OD] DECIMAL(18, 4),
			  [wTTLOutstanding_CAP] DECIMAL(18, 4),
			  [wTTLOutstanding_MTH] DECIMAL(18, 4),
			  [wTTLOutstanding_MASTER] DECIMAL(18, 4),
			  [wTTLOutstanding_CREDIT] DECIMAL(18, 4),
			  [wTTLOutstanding_IOU] DECIMAL(18, 4),
			  [wTTLOutstanding_CIO] DECIMAL(18, 4),
			  [wTTLOutstanding_CH] DECIMAL(18, 4),
			  [wTTLOutstanding_Y] DECIMAL(18, 4),
			  [wTTLOutstanding_Y_loan] DECIMAL(18, 4),
			  [wTTLOutstanding_Y_Store] DECIMAL(18, 4),
			  [wTTLOutstanding_Y_NSettle] DECIMAL(18, 4),
			  [wTTLOutstanding_F] DECIMAL(18, 4),
			  [wTTLOutstanding_F_loan] DECIMAL(18, 4),
			  [wTTLOutstanding_F_Store] DECIMAL(18, 4),
			  [wTTLOutstanding_F_NSettle] DECIMAL(18, 4),
			  [wTTLOutstanding_POKER] DECIMAL(18, 4),
			  [wTTLOutstanding_CAP_N] DECIMAL(18, 4),
			  [wTTLOutstanding_MTH_N] DECIMAL(18, 4),
			  [wTTLOutstanding_MASTER_N] DECIMAL(18, 4),
			  [wTTLOutstanding_CREDIT_N] DECIMAL(18, 4),
			  [wTTLOutstanding_IOU_N] DECIMAL(18, 4),
			  [wTTLOutstanding_CIO_N] DECIMAL(18, 4),
			  [wTTLOutstanding_CH_N] DECIMAL(18, 4),
			  [wTTLOutstanding_Y_N] DECIMAL(18, 4),
			  [wTTLOutstanding_Y_N_loan] DECIMAL(18, 4),
			  [wTTLOutstanding_F_N] DECIMAL(18, 4),
			  [wTTLOutstanding_F_N_loan] DECIMAL(18, 4),
			  [wTTLOutstanding_POKER_N] DECIMAL(18, 4),
			  [wTTLOutstanding_CAP_OD] DECIMAL(18, 4),
			  [wTTLOutstanding_MTH_OD] DECIMAL(18, 4),
			  [wTTLOutstanding_MASTER_OD] DECIMAL(18, 4),
			  [wTTLOutstanding_CREDIT_OD] DECIMAL(18, 4),
			  [wTTLOutstanding_IOU_OD] DECIMAL(18, 4),
			  [wTTLOutstanding_CIO_OD] DECIMAL(18, 4),
			  [wTTLOutstanding_CH_OD] DECIMAL(18, 4),
			  [wTTLOutstanding_Y_OD] DECIMAL(18, 4),
			  [wTTLOutstanding_Y_OD_loan] DECIMAL(18, 4),
			  [wTTLOutstanding_F_OD] DECIMAL(18, 4),
			  [wTTLOutstanding_F_OD_loan] DECIMAL(18, 4),
			  [wTTLOutstanding_POKER_OD] DECIMAL(18, 4),
			  [wRealOutstanding_CAP] DECIMAL(18, 4),
			  [wRealOutstanding_MTH] DECIMAL(18, 4),
			  [wRealOutstanding_MASTER] DECIMAL(18, 4),
			  [wRealOutstanding_CREDIT] DECIMAL(18, 4),
			  [wRealOutstanding_IOU] DECIMAL(18, 4),
			  [wRealOutstanding_CIO] DECIMAL(18, 4),
			  [wRealOutstanding_CH] DECIMAL(18, 4),
			  [wRealOutstanding_Y] DECIMAL(18, 4),
			  [wRealOutstanding_F] DECIMAL(18, 4),
			  [wRealOutstanding_POKER] DECIMAL(18, 4),
			  [wRealOutstanding_CAP_N] DECIMAL(18, 4),
			  [wRealOutstanding_MTH_N] DECIMAL(18, 4),
			  [wRealOutstanding_MASTER_N] DECIMAL(18, 4),
			  [wRealOutstanding_CREDIT_N] DECIMAL(18, 4),
			  [wRealOutstanding_IOU_N] DECIMAL(18, 4),
			  [wRealOutstanding_CIO_N] DECIMAL(18, 4),
			  [wRealOutstanding_CH_N] DECIMAL(18, 4),
			  [wRealOutstanding_Y_N] DECIMAL(18, 4),
			  [wRealOutstanding_F_N] DECIMAL(18, 4),
			  [wRealOutstanding_POKER_N] DECIMAL(18, 4),
			  [wRealOutstanding_CAP_OD] DECIMAL(18, 4),
			  [wRealOutstanding_MTH_OD] DECIMAL(18, 4),
			  [wRealOutstanding_MASTER_OD] DECIMAL(18, 4),
			  [wRealOutstanding_CREDIT_OD] DECIMAL(18, 4),
			  [wRealOutstanding_IOU_OD] DECIMAL(18, 4),
			  [wRealOutstanding_CIO_OD] DECIMAL(18, 4),
			  [wRealOutstanding_CH_OD] DECIMAL(18, 4),
			  [wRealOutstanding_Y_OD] DECIMAL(18, 4),
			  [wRealOutstanding_F_OD] DECIMAL(18, 4),
			  [wRealOutstanding_POKER_OD] DECIMAL(18, 4),
			  [wIOUPenalty] DECIMAL(18, 4),
			  [wIOUPenalty_Y] DECIMAL(18, 4),
			  [wIOUPenalty_F] DECIMAL(18, 4),
			  [wTTLIOUPenalty] DECIMAL(18, 4),
			  [wTTLIOUPenalty_Y] DECIMAL(18, 4),
			  [wTTLIOUPenalty_F] DECIMAL(18, 4),
	　　		  [wIOUPenalty_CH] NUMERIC(18,4),
			  [wTTLIOUPenalty_CH] NUMERIC(18,4),
			  [wIOUPenalty_CH_ExpiryDate] DATE,     
			  [wDnLvlAgentCodeIn] VARCHAR(18)
			);

		INSERT	INTO #sAgentSummaryCredit
		(
		    wAgentCodeIn,
		    wAgentCode,
		    wAgentCode_Display,
		    wCName,
		    wAgentLevel,
		    wIsDirectCreditAcc,
		    wUpLvlAgentCodeIn,
		    wUpLvlAgentCode_Display,
		    wUpLvlCName,
		    wURemark,
		    wCreditAmt,
		    wCapitalAmt,
		    wMthInterestAmt,
		    wCreditCapitalAmt,
		    wCashLoanAmt,
		    wMasterCasinoCreditAmt,
		    wEXPCreditAmt,
		    wTTLEXPCreditAmt,
		    wCreditAmtYellow,
		    wCreditAmtForeign,
		    wPokerCreditAmt,
		    wFreezeAmt,
		    wTTLFreezeAmt,
		    wIOUFreezeAmt,
		    wIOUFreezeAmt_OD,
		    wTTLIOUFreezeAmt,
		    wTTLIOUFreezeAmt_OD,
		    wOutstanding_CAP,
		    wOutstanding_MTH,
		    wOutstanding_MASTER,
		    wOutstanding_CREDIT,
		    wOutstanding_IOU,
		    wOutstanding_CIO,
		    wOutstanding_CH,
		    wOutstanding_Y,
		    wOutstanding_Y_loan,
		    wOutstanding_Y_Store,
		    wOutstanding_Y_NSettle,
		    wOutstanding_F,
		    wOutstanding_F_loan,
		    wOutstanding_F_Store,
		    wOutstanding_F_NSettle,
		    wOutstanding_POKER,
		    wOutstanding_CAP_N,
		    wOutstanding_MTH_N,
		    wOutstanding_MASTER_N,
		    wOutstanding_CREDIT_N,
		    wOutstanding_IOU_N,
		    wOutstanding_CIO_N,
		    wOutstanding_CH_N,
		    wOutstanding_Y_N,
		    wOutstanding_Y_N_loan,
		    wOutstanding_F_N,
		    wOutstanding_F_N_loan,
		    wOutstanding_POKER_N,
		    wOutstanding_CAP_OD,
		    wOutstanding_MTH_OD,
		    wOutstanding_MASTER_OD,
		    wOutstanding_CREDIT_OD,
		    wOutstanding_IOU_OD,
		    wOutstanding_CIO_OD,
		    wOutstanding_CH_OD,
		    wOutstanding_Y_OD,
		    wOutstanding_Y_OD_loan,
		    wOutstanding_F_OD,
		    wOutstanding_F_OD_loan,
		    wOutstanding_POKER_OD,
		    wTTLOutstanding_CAP,
		    wTTLOutstanding_MTH,
		    wTTLOutstanding_MASTER,
		    wTTLOutstanding_CREDIT,
		    wTTLOutstanding_IOU,
		    wTTLOutstanding_CIO,
		    wTTLOutstanding_CH,
		    wTTLOutstanding_Y,
		    wTTLOutstanding_Y_loan,
		    wTTLOutstanding_Y_Store,
		    wTTLOutstanding_Y_NSettle,
		    wTTLOutstanding_F,
		    wTTLOutstanding_F_loan,
		    wTTLOutstanding_F_Store,
		    wTTLOutstanding_F_NSettle,
		    wTTLOutstanding_POKER,
		    wTTLOutstanding_CAP_N,
		    wTTLOutstanding_MTH_N,
		    wTTLOutstanding_MASTER_N,
		    wTTLOutstanding_CREDIT_N,
		    wTTLOutstanding_IOU_N,
		    wTTLOutstanding_CIO_N,
		    wTTLOutstanding_CH_N,
		    wTTLOutstanding_Y_N,
		    wTTLOutstanding_Y_N_loan,
		    wTTLOutstanding_F_N,
		    wTTLOutstanding_F_N_loan,
		    wTTLOutstanding_POKER_N,
		    wTTLOutstanding_CAP_OD,
		    wTTLOutstanding_MTH_OD,
		    wTTLOutstanding_MASTER_OD,
		    wTTLOutstanding_CREDIT_OD,
		    wTTLOutstanding_IOU_OD,
		    wTTLOutstanding_CIO_OD,
		    wTTLOutstanding_CH_OD,
		    wTTLOutstanding_Y_OD,
		    wTTLOutstanding_Y_OD_loan,
		    wTTLOutstanding_F_OD,
		    wTTLOutstanding_F_OD_loan,
		    wTTLOutstanding_POKER_OD,
		    wRealOutstanding_CAP,
		    wRealOutstanding_MTH,
		    wRealOutstanding_MASTER,
		    wRealOutstanding_CREDIT,
		    wRealOutstanding_IOU,
		    wRealOutstanding_CIO,
		    wRealOutstanding_CH,
		    wRealOutstanding_Y,
		    wRealOutstanding_F,
		    wRealOutstanding_POKER,
		    wRealOutstanding_CAP_N,
		    wRealOutstanding_MTH_N,
		    wRealOutstanding_MASTER_N,
		    wRealOutstanding_CREDIT_N,
		    wRealOutstanding_IOU_N,
		    wRealOutstanding_CIO_N,
		    wRealOutstanding_CH_N,
		    wRealOutstanding_Y_N,
		    wRealOutstanding_F_N,
		    wRealOutstanding_POKER_N,
		    wRealOutstanding_CAP_OD,
		    wRealOutstanding_MTH_OD,
		    wRealOutstanding_MASTER_OD,
		    wRealOutstanding_CREDIT_OD,
		    wRealOutstanding_IOU_OD,
		    wRealOutstanding_CIO_OD,
		    wRealOutstanding_CH_OD,
		    wRealOutstanding_Y_OD,
		    wRealOutstanding_F_OD,
		    wRealOutstanding_POKER_OD,
		    wIOUPenalty,
		    wIOUPenalty_Y,
		    wIOUPenalty_F,
		    wTTLIOUPenalty,
		    wTTLIOUPenalty_Y,
		    wTTLIOUPenalty_F,
			wIOUPenalty_CH,
			wTTLIOUPenalty_CH,
			wIOUPenalty_CH_ExpiryDate,
		    wDnLvlAgentCodeIn
		)
				EXEC [spq].[GetAgentSummaryCredit_UpLvl_V3] @pAgentCodeIn,'N','A','HKD';

        /********************************************************************************************************************************************************************/
		WITH cteAllCapitalTran AS (
			SELECT RowID, wAgentCodeIn, wCurDateTime, wStatus, wTranType FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurDateTime, wStatus, wTranType FROM arch.vwCapitalTran AS vct WITH (nolock)
		),
				cteAgentBal
				  AS (
					   SELECT
						ab.wAgentCodeIn,
						wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
						wHoldChipAmt = SUM(wHoldChipAmt * ISNULL(cp.wFxRate, 1)),
						wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1)),
						wCapitalAmt = SUM(( ab.wCapitalAmt + ab.wForeignCapitalAmt ) * ISNULL(cp.wFxRate, 1))
					   FROM
						mAgentBal ab WITH ( NOLOCK )
						LEFT JOIN #sCurrList AS cp
						ON ab.wCurrCode = cp.wCurrCode
						INNER JOIN dbo.mCompany mc
						ON ab.wCompNo = mc.wCompNo
						INNER JOIN dbo.mCage cg
						ON cg.wCageCodeIn = ab.wCageCodeIn
						INNER JOIN (
									 SELECT
										wAgentCodeIn,
										wUpLvlAgentCodeIn
									 FROM
										mAgent
									 WHERE
										wAgentCodeIn = @pAgentCodeIn
								   ) AS aFil
						ON ab.wAgentCodeIn = aFil.wAgentCodeIn
						   OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
					   GROUP BY
						ab.wAgentCodeIn
					 )
			SELECT
				a.RowID,
				a.wCompNo,
				a.wCageCodeIn,
				a.wGroupNo,
				a.wAgentNo,
		--a.wAgentCode,
				( CASE WHEN a.wLineGrp = 'V' THEN a.wAgentCode_Old
					   ELSE a.wAgentCode
				  END ) AS wAgentCode,
				a.wAgentCode_Src,
				a.wAgentCode_Old,
		--a.wAgentCode_Display,
				( CASE WHEN a.wLineGrp = 'V' THEN '(' + a.wAgentCode_Old + ')' + a.wAgentCode
					   ELSE a.wAgentCode_Display
				  END ) AS wAgentCode_Display,
				--a.wSubCode,
				a.wAgentCodeIn,
				a.wCName,
				a.wEName,
				--a.wNickName,
				a.wSex,
				null AS wBirthDate, -- OP#35847 a.wBirthDate,
				--a.wAddress,
				'********' AS wTel,--a.wTel,
				--a.wTelSMS,
				--a.wTelSMS_Roll,
				'*' AS wIDType, --OP#35847 a.wIDType,
				'*' AS wIDNo, --OP#35847 a.wIDNo,
				a.wNationality,
				country.wCName + (CASE WHEN (a.wNationality = 'CHN') THEN ISNULL(cd_Pro.wCName, '') + ISNULL(cd_Pro.wCSuffix, '') + ISNULL(cd_City.wCName, '') + ISNULL(cd_City.wCSuffix, '') + 
															     ISNULL(cd_Coun.wCName, '') + ISNULL(cd_Coun.wCSuffix, '') + ISNULL(cd_Street.wCName, '') + ISNULL(cd_Street.wCSuffix, '') ELSE '' END) AS wProvince,
				a.wCounty,
				a.wLang1,
				a.wLang2,
				--a.wRemark,
				--a.wWebPassword,
				a.wAgentLevel,
				--a.wUpLvlAgentCodeIn,
		--a.wIntroducerCodeIn, a.wIntroducerCodeIn2, a.wAllLevelAgentCodeIn, 
		--		a.wAuComm, a.wAuStore, a.wAuIOU, a.wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, 
				--a.wRelateAgentCodeIn,
				a.wAccountType,
				a.wCreateDate,
				a.wTerminateDate,
				a.wStatus,
				a.wType,
				--a.wSort1,
				--a.wSort2,
				--a.wSort3,
				--a.wShareJoinDate,
				--a.wIsShareGrp,
				a.wShareLevel,
				a.wLineGrp,
		--		a.wUpdBy,
		--		a.wUpdDt,
		--		a.wPassptExpiry,
		--		wHasIVRPwd = CASE WHEN ISNULL(a.wIVRPwd, '') != '' THEN 'Y'
		--						  ELSE 'N'
		--					 END,
		----upLv.wAgentCode AS wUpLvAgentCode,
		--		( CASE WHEN upLv.wLineGrp = 'V' THEN upLv.wAgentCode_Old
		--			   ELSE upLv.wAgentCode
		--		  END ) AS wUpLvAgentCode,
		--		upLv.wCName AS wUpLvAgentCName,
		--		wUpLvCreateDate = upLv.wCreateDate,
		--		aI.wAgentCode AS wIAgentCode,
		--		aI.wCName AS wIAgentCName,
		--		aI2.wAgentCode AS wI2AgentCode,
		--		aI2.wCName AS wI2AgentCName,
				ISNULL(@sCountAuth, 0) AS wCountAuth,
				c.wCName AS wCageCName,
				comp.wCName AS wCompCName,
				al.wCName AS wLang1CName,
				ac.wCardNo,
				country.wCName AS wCountryCName,
				cd_Pro.wCName + cd_Pro.wCSuffix AS wProvinceName,
				wAgentType = luAgentType.wTitle,
				wAgentType2 = luAgentType2.wTitle,
				wLevelType = luLevelType.wTitle,
				wAccountTypeName = luAccountType.wTitle + ISNULL(luAccountTypeName.wTitle, ''),
				ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip,
				ISNULL(ab.wHoldChipAmt, 0) AS wHoldChipAmt,
				ISNULL(ab.wCapitalAmt, 0) AS wCapitalAmt,
				--wUpLvStoreCashChip = ISNULL(abUpLv.wStoreCashChip, 0),
				--wUpLvHoldChipAmt = ISNULL(abUpLv.wHoldChipAmt, 0),
				--wUpLvCapitalAmt = ISNULL(abUpLv.wCapitalAmt, 0),
				--wUpLvMthInterestAmt = ISNULL(abUpLv.wMthInterestAmt, 0),
				ISNULL(@sIOUPenalty, 0) + ISNULL(@sIOUPenaltyForeignHKD, 0) AS wIOUPenalty,
				ISNULL(@sIOUYPenalty, 0) + ISNULL(@sIOUYPenaltyForeignHKD, 0) AS wIOUYPenalty,
				ISNULL(@sIOUFPenalty, 0) + ISNULL(@sIOUFPenaltyForeignHKD, 0) AS wIOUFPenalty,
				--( ISNULL(a.wIDExpireDate, a.wPassptExpiry) ) AS wIDExpireDate,
				--a.wIsDirectCreditAcc AS wIsDirectCreditAcc,
				--a.wExpTerminate AS wExpTerminate,
				--a.wExpAutoTransfer AS wExpAutoTransfer,
				--( CASE WHEN ass.wMainResponseStaff IS NULL
				--			AND ass.wBdGroup IS NULL
				--			AND ass.wMarketResponseStaff IS NULL
				--			AND ass.wOverseaResponseStaff IS NULL THEN ''
				--	   ELSE ISNULL(ass.wMainResponseStaff, '') + ' | ' + ISNULL(ass.wBdGroup, '') + ' | ' + ISNULL(ass.wMarketResponseStaff, '') + ' | '
				--			+ ISNULL(ass.wOverseaResponseStaff, '')
				--  END ) AS wFollowGroup,
				--ISNULL(ass.wMainResponseStaff, '') AS wMainResponseStaff,
				--ISNULL(ass.wBdGroup, '') AS wBdGroup,
				--ISNULL(ass.wMarketResponseStaff, '') AS wMarketResponseStaff,
				--ISNULL(ass.wOverseaResponseStaff, '') AS wOverseaResponseStaff,
				--wRatioGambler = CAST(@sRatioGambler AS INT),
				wGrpTotAmt_Cash = ISNULL(ab.wStoreCashChip, 0),
				wMthInterestAmt = ISNULL(ab.wMthInterestAmt, 0),
				a.wShareGrp,
				--wStopM = ISNULL(ae.wStopM, 'N'),
				--wStopSettleTran = ISNULL(ae.wStopSettleTran, 'N'),
				wMarketLevelType = ISNULL(luMarketLevelType.wTitle, ''),
				ascr.wURemark,
				ascr.wCreditAmt,
				ascr.wCapitalAmt,
				ascr.wMthInterestAmt,
				ascr.wCreditCapitalAmt,
				ascr.wCashLoanAmt,
				ascr.wMasterCasinoCreditAmt,
				ascr.wEXPCreditAmt,
				ascr.wTTLEXPCreditAmt,
				ascr.wCreditAmtYellow,
				ascr.wCreditAmtForeign,
				ascr.wPokerCreditAmt,
				ascr.wFreezeAmt,
				ascr.wTTLFreezeAmt,
				ascr.wIOUFreezeAmt,
				ascr.wIOUFreezeAmt_OD,
				ascr.wTTLIOUFreezeAmt,
				ascr.wTTLIOUFreezeAmt_OD,
				ascr.wOutstanding_CAP,
				ascr.wOutstanding_MTH,
				ascr.wOutstanding_MASTER,
				ascr.wOutstanding_CREDIT,
				ascr.wOutstanding_IOU,
				ascr.wOutstanding_CIO,
				ascr.wOutstanding_CH,
				ascr.wOutstanding_Y,
				ascr.wOutstanding_Y_loan,
				ascr.wOutstanding_Y_Store,
				ascr.wOutstanding_Y_NSettle,
				ascr.wOutstanding_F,
				ascr.wOutstanding_F_loan,
				ascr.wOutstanding_F_Store,
				ascr.wOutstanding_F_NSettle,
				ascr.wOutstanding_POKER,
				ascr.wOutstanding_CAP_N,
				ascr.wOutstanding_MTH_N,
				ascr.wOutstanding_MASTER_N,
				ascr.wOutstanding_CREDIT_N,
				ascr.wOutstanding_IOU_N,
				ascr.wOutstanding_CIO_N,
				ascr.wOutstanding_CH_N,
				ascr.wOutstanding_Y_N,
				ascr.wOutstanding_Y_N_loan,
				ascr.wOutstanding_F_N,
				ascr.wOutstanding_F_N_loan,
				ascr.wOutstanding_POKER_N,
				ascr.wOutstanding_CAP_OD,
				ascr.wOutstanding_MTH_OD,
				ascr.wOutstanding_MASTER_OD,
				ascr.wOutstanding_CREDIT_OD,
				ascr.wOutstanding_IOU_OD,
				ascr.wOutstanding_CIO_OD,
				ascr.wOutstanding_CH_OD,
				ascr.wOutstanding_Y_OD,
				ascr.wOutstanding_Y_OD_loan,
				ascr.wOutstanding_F_OD,
				ascr.wOutstanding_F_OD_loan,
				ascr.wOutstanding_POKER_OD,
				ascr.wTTLOutstanding_CAP,
				ascr.wTTLOutstanding_MTH,
				ascr.wTTLOutstanding_MASTER,
				ascr.wTTLOutstanding_CREDIT,
				ascr.wTTLOutstanding_IOU,
				ascr.wTTLOutstanding_CIO,
				ascr.wTTLOutstanding_CH,
				ascr.wTTLOutstanding_Y,
				ascr.wTTLOutstanding_Y_loan,
				ascr.wTTLOutstanding_Y_Store,
				ascr.wTTLOutstanding_Y_NSettle,
				ascr.wTTLOutstanding_F,
				ascr.wTTLOutstanding_F_loan,
				ascr.wTTLOutstanding_F_Store,
				ascr.wTTLOutstanding_F_NSettle,
				ascr.wTTLOutstanding_POKER,
				ascr.wTTLOutstanding_CAP_N,
				ascr.wTTLOutstanding_MTH_N,
				ascr.wTTLOutstanding_MASTER_N,
				ascr.wTTLOutstanding_CREDIT_N,
				ascr.wTTLOutstanding_IOU_N,
				ascr.wTTLOutstanding_CIO_N,
				ascr.wTTLOutstanding_CH_N,
				ascr.wTTLOutstanding_Y_N,
				ascr.wTTLOutstanding_Y_N_loan,
				ascr.wTTLOutstanding_F_N,
				ascr.wTTLOutstanding_F_N_loan,
				ascr.wTTLOutstanding_POKER_N,
				ascr.wTTLOutstanding_CAP_OD,
				ascr.wTTLOutstanding_MTH_OD,
				ascr.wTTLOutstanding_MASTER_OD,
				ascr.wTTLOutstanding_CREDIT_OD,
				ascr.wTTLOutstanding_IOU_OD,
				ascr.wTTLOutstanding_CIO_OD,
				ascr.wTTLOutstanding_CH_OD,
				ascr.wTTLOutstanding_Y_OD,
				ascr.wTTLOutstanding_Y_OD_loan,
				ascr.wTTLOutstanding_F_OD,
				ascr.wTTLOutstanding_F_OD_loan,
				ascr.wTTLOutstanding_POKER_OD,
				ascr.wRealOutstanding_CAP,
				ascr.wRealOutstanding_MTH,
				ascr.wRealOutstanding_MASTER,
				ascr.wRealOutstanding_CREDIT,
				ascr.wRealOutstanding_IOU,
				ascr.wRealOutstanding_CIO,
				ascr.wRealOutstanding_CH,
				ascr.wRealOutstanding_Y,
				ascr.wRealOutstanding_F,
				ascr.wRealOutstanding_POKER,
				ascr.wRealOutstanding_CAP_N,
				ascr.wRealOutstanding_MTH_N,
				ascr.wRealOutstanding_MASTER_N,
				ascr.wRealOutstanding_CREDIT_N,
				ascr.wRealOutstanding_IOU_N,
				ascr.wRealOutstanding_CIO_N,
				ascr.wRealOutstanding_CH_N,
				ascr.wRealOutstanding_Y_N,
				ascr.wRealOutstanding_F_N,
				ascr.wRealOutstanding_POKER_N,
				ascr.wRealOutstanding_CAP_OD,
				ascr.wRealOutstanding_MTH_OD,
				ascr.wRealOutstanding_MASTER_OD,
				ascr.wRealOutstanding_CREDIT_OD,
				ascr.wRealOutstanding_IOU_OD,
				ascr.wRealOutstanding_CIO_OD,
				ascr.wRealOutstanding_CH_OD,
				ascr.wRealOutstanding_Y_OD,
				ascr.wRealOutstanding_F_OD,
				ascr.wRealOutstanding_POKER_OD,
				ascr.wIOUPenalty,
				ascr.wIOUPenalty_Y,
				ascr.wIOUPenalty_F,
				ascr.wTTLIOUPenalty,
				ascr.wTTLIOUPenalty_Y,
				ascr.wTTLIOUPenalty_F,
				ascr.wDnLvlAgentCodeIn,
				sasabcc.wBAmount,
				sasabcc.wHoldChipAmt,
				sdpl.wDayPassed,
				sdpl.wDayPassed_Y,
				sdpl.wDayPassed_F,
				scp.wCreditCapitalAmt AS wCreditCapitalPresetAmt,
				mcdt.wLastCapitalDateTime
			FROM
				(
				  SELECT
					*
				  FROM
					mAgent(NOLOCK)
				  WHERE
					wAgentCodeIn = @pAgentCodeIn
				) AS a
				LEFT JOIN mAgent aI
				ON a.wIntroducerCodeIn = aI.wAgentCodeIn
				LEFT JOIN mAgent aI2
				ON a.wIntroducerCodeIn2 = aI2.wAgentCodeIn
				LEFT JOIN mAgent upLv
				ON a.wUpLvlAgentCodeIn = upLv.wAgentCodeIn
				LEFT JOIN mAgentExt ae ( NOLOCK )
				ON a.wAgentCodeIn = ae.wAgentCodeIn
				LEFT JOIN mAgentIdentity mi 
				ON a.wAgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
				LEFT JOIN mCage c
				ON a.wCageCodeIn = c.wCageCodeIn
				LEFT JOIN mCompany comp
				ON a.wCompNo = comp.wCompNo
				LEFT JOIN mAgentLang al
				ON a.wLang1 = al.wLangCode
				LEFT JOIN mAgentCard ac
				ON a.wAgentCodeIn = ac.wAgentCodeIn
				   AND ac.wType = 30
				   AND ac.wStatus = 'A'
				LEFT JOIN mCountry country
				ON a.wNationality = country.wCountryCode
				LEFT JOIN mCountryDtl cd_Pro 
				ON ae.wProvinceCode = cd_Pro.wCountryDtlCode
				LEFT JOIN mCountryDtl cd_City 
				ON ae.wCityCode = cd_City.wCountryDtlCode
				LEFT JOIN mCountryDtl cd_Coun 
				ON ae.wCountyCode = cd_Coun.wCountryDtlCode
				LEFT JOIN mCountryDtl cd_Street 
				ON ae.wStreetCode = cd_Street.wCountryDtlCode
				LEFT JOIN @sAgentTypeRatioV2 AS satrv
				ON satrv.wAgentCodeIn = a.wAgentCodeIn
				LEFT JOIN mLookUp luAgentType
				ON a.wAgentType = luAgentType.wCode
				   AND luAgentType.wType = 'AGENTTYPE'
				   AND luAgentType.wActive = 'Y'
				LEFT JOIN mLookUp luAgentType2
				ON satrv.wAgentType = luAgentType2.wCode
				   AND luAgentType2.wType = 'AGENTTYPE'
				   AND luAgentType2.wActive = 'Y'
				LEFT JOIN mLookUp luLevelType
				ON a.wLevelType = luLevelType.wCode
				   AND luLevelType.wType = 'AGENTLEVEL'
				   AND luLevelType.wActive = 'Y'
				LEFT JOIN mLookUp luAccountType
				ON a.wAccountType = luAccountType.wCode
				   AND luAccountType.wType = 'AGENT_ACCT_TYPE'
				   AND luAccountType.wActive = 'Y'
				LEFT JOIN mLookUp luAccountTypeName
				ON a.wAccountType = luAccountTypeName.wCode
				   AND luAccountTypeName.wType = 'ACCT_TYPE_AMT'
				   AND luAccountTypeName.wActive = 'Y'
				LEFT JOIN cteAgentBal ab
				ON ab.wAgentCodeIn = a.wAgentCodeIn
				LEFT JOIN cteAgentBal abUpLv
				ON abUpLv.wAgentCodeIn = a.wUpLvlAgentCodeIn
				LEFT JOIN mAgentAssistance ass
				ON ass.wAgentCodeIn = a.wAgentCodeIn				
				LEFT JOIN mLookUp luMarketLevelType
				ON (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = luMarketLevelType.wCode
				   AND luMarketLevelType.wType = 'MarketLevelType'
				   AND luMarketLevelType.wActive = 'Y'
				   AND luMarketLevelType.wCode = 'STAR'
				INNER JOIN #sAgentSummaryCredit AS ascr
				ON ascr.wAgentCode = a.wAgentCode
				INNER JOIN #sAgentSummary_Amount AS sasabcc
				ON sasabcc.wAgentCodeIn = a.wAgentCodeIn
				INNER JOIN #sDayPassedLst AS sdpl
				ON sdpl.wAgentCodeIn = a.wAgentCodeIn
				INNER JOIN #sCreditPreset AS scp
				ON scp.wAgentCodeIn = a.wAgentCodeIn
				LEFT JOIN (
							SELECT
								ect.wAgentCodeIn,
								MAX(ect.wCurDateTime) AS wLastCapitalDateTime
							FROM
								cteAllCapitalTran AS ect
							WHERE
								ect.wAgentCodeIn = @pAgentCodeIn
								AND ect.wStatus = 'O'
								AND ect.wTranType = 'CS'
							GROUP BY
								ect.wAgentCodeIn
						  ) AS mcdt
				ON mcdt.wAgentCodeIn = a.wAgentCodeIn;




		IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
			DROP TABLE #sTmpLevelList;
		IF OBJECT_ID('tempdb..#sAgentSummaryCredit') IS NOT NULL
			DROP TABLE #sAgentSummaryCredit;
		IF OBJECT_ID('tempdb..#sDayPassedLst') IS NOT NULL
			DROP TABLE #sDayPassedLst;
		IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
			DROP TABLE #sCurrList;
		IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
			DROP TABLE #sCreditPreset;
	END;





GO
