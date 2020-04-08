SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMMarketingAgent] (
	@pName NVARCHAR(30),
	--@pMatchTarget NVARCHAR(2) = 'Y',
	@pMatchTarget VARCHAR(2) = '',
	@pMoreThan NUMERIC(18, 4) = 0,
	@pLessThan NUMERIC(18, 4) = 99999999999999.99,
	@pCondition VARCHAR(3) = '1',
	@pFromDate DATETIME2(7),
	@pToDate DATETIME2(7),
	@pShowSubLevel CHAR(1) = 'N'
	/*
		EXEC [dbo].[spqGetCRMMarketingAgent] 'MonthlyInterest','N',0,0,NULL,NULL
		EXEC [dbo].[spqGetCRMMarketingAgent] 'MonthlyInterest','Y',0,100,NULL, NULL
		EXEC [dbo].[spqGetCRMMarketingAgent] 'CREDIT','Y',0,100, '1', NULL, NULL
		EXEC [dbo].[spqGetCRMMarketingAgent] 'MonthlyInterest','Y',10000,500000,'1',NULL, NULL
		EXEC [spq].[GetCRMMarketingAgent] 'Rolling','Y',100,500000,NULL,'2015-01-01','2015-01-31', 'Y'
		EXEC [spq].[GetCRMMarketingAgent] 'CREDIT','Y',100,500000,NULL,'2015-01-01','2015-01-31', 'N'
		EXEC [dbo].[spqGetCRMMarketingAgent] 'WinLoss','Y',10,500000,NULL,'2014-01-01','2014-4-30', NULL
		EXEC [dbo].[spqGetCRMMarketingAgent] 'Capital','Y',100,50000,NULL,'2015-01-01','2015-1-31', NULL
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @pFromDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;
	/*
	DECLARE @Result TABLE (
		wAgentCodeIn  NVARCHAR(20)
		)
	SELECT * FROM @Result
	*/

	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)

	DECLARE @sBaseAmt DECIMAL(18, 4) = 10000
	DECLARE @sYearMth VARCHAR(6)
	DECLARE @sToDate DATETIME2(7)
	DECLARE @sDefaultMainCompNo int
	DECLARE @sDefaultMainCageCodeIn varchar(14)

	IF (@pCondition = '1')
	BEGIN
		SELECT @sYearMth = CONVERT(VARCHAR(6), FORMAT(GETDATE(), 'yyyyMM'))
	END
	ELSE IF (@pCondition = '2')
	BEGIN
		SELECT @sYearMth = CONVERT(VARCHAR(6), FORMAT(DATEADD(MONTH, - 1, GETDATE()), 'yyyyMM'))
	END
	ELSE IF (@pCondition = '3')
	BEGIN
		SELECT @sYearMth = CONVERT(VARCHAR(6), FORMAT(DATEADD(MONTH, - 2, GETDATE()), 'yyyyMM'))
	END
	ELSE -- @pCondition = null, use daterange
	BEGIN
		SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(NULL, '') 
		Select @sDefaultMainCageCodeIn From mCage where wCompNo = @sDefaultMainCompNo And wCageCode ='001'
		
		SELECT @sYearMth = wYear + wMonth from mSettlePeriod 
			where wCompNo = @sDefaultMainCompNo And wCageCodeIn = @sDefaultMainCageCodeIn
			 and @pFromDate between wStartDate and wEndDate 

	END

	--SET @sYearMth = '201410'

	IF @pToDate is not NULL -- add 23:59:59:999
	BEGIN
		SET @sToDate = DATEADD(d, DATEDIFF(d, 0, @pToDate) + 1, 0) 
		SET @sToDate = DATEADD(ms, -1, @sToDate) 
	END

	IF @pShowSubLevel = 'Y'
	BEGIN
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as mAgentLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','','',0,'Y') vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
				where
				((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
				(@pShowSubLevel = 'Y'))
	END

	IF @pMatchTarget = ''
	BEGIN
		SET @pMatchTarget = 'Y'
	END

	IF @pName in ('Rolling','WinLoss','Capital')
	BEGIN
		-- All RollTran
		;WITH cteAllRollTran AS
		(
			Select RowID, wInDateTime, wShowType, wAgentCodeIn, wFxRate, wRollingKey, wCustWinLoss from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wInDateTime, wShowType, wAgentCodeIn, wFxRate, wRollingKey, wCustWinLoss from dbo.eRollTran WITH (nolock)
		)
		SELECT rt.* INTO #sAllRollTran
		FROM cteAllRollTran rt
		WHERE wInDateTime BETWEEN @pFromDate AND @sToDate

		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wRollDateTime, wAgentCodeIn, wFxRate, wRolling
			from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wRollDateTime, wAgentCodeIn, wFxRate, wRolling
			from dbo.eRollTranDtl WITH (nolock)
		)
		SELECT rtd.* INTO #sAllRollTranDtl
		FROM cteAllRollTranDtl rtd WITH (nolock)
		WHERE wRollDateTime BETWEEN @pFromDate AND @sToDate
	END
	--
	IF @pName = 'MonthlyInterest'
	BEGIN
		SELECT ma.wAgentCodeIn
		FROM mAgent ma
		LEFT JOIN (
			SELECT mab.wAgentCodeIn,
				SUM(ISNULL(mab.wMthInterestAmt, 0) * ISNULL(mcp.wFxRate, 1)) / @sBaseAmt AS wMthInterestAmt
			FROM mAgentBal mab
			LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
				) mcp
				ON mab.wCurrCode = mcp.wCurr
			GROUP BY mab.wAgentCodeIn
			) mab
			ON ma.wAgentCodeIn = mab.wAgentCodeIn
		WHERE ma.wStatus = 'A'
			AND ma.wType = 'AGENT'
			AND (
				(
					@pMatchTarget = 'N'
					AND (
						mab.wAgentCodeIn IS NULL
						OR mab.wMthInterestAmt = 0
						)
					)
				OR (
					@pMatchTarget = 'Y'
					AND (
						mab.wMthInterestAmt > @pMoreThan
						AND mab.wMthInterestAmt < @pLessThan
						)
					)
				)
	END

	IF @pName = 'Credit'
	BEGIN
		;WITH cteAllCapitalTranFreezeDtl AS (
			SELECT RowID, wIOUAgentCodeIn, wFreezeAmtHKD, wSettleAmtHKD FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
			UNION ALL
			SELECT RowID, wIOUAgentCodeIn, wFreezeAmtHKD, wSettleAmtHKD FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
		), cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCreditAmt, wCapitalAmt, wCashLoanAmt, wCreditCapitalAmt, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
			-- UNION ALL
			-- SELECT RowID, wAgentCodeIn, wCreditAmt, wCapitalAmt, wCashLoanAmt, wCreditCapitalAmt, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		SELECT ma.wAgentCodeIn
		FROM mAgent ma
		LEFT JOIN (
			SELECT ect.wAgentCodeIn,
				SUM(ISNULL(mab.wMthInterestAmt, 0) + ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCapitalAmt, 0) + ISNULL(ect.wCashLoanAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ef.wFreezeAmt, 0)) / @sBaseAmt AS wCreditAmt
			FROM cteAllCreditTran ect
			LEFT JOIN (
				SELECT mab.wAgentCodeIn,
					SUM(ISNULL(mab.wMthInterestAmt, 0) * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmt
				FROM mAgentBal mab
				LEFT JOIN (
					SELECT *
					FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
					) mcp
					ON mab.wCurrCode = mcp.wCurr
				GROUP BY mab.wAgentCodeIn
				) mab
				ON mab.wAgentCodeIn = ect.wAgentCodeIn
			LEFT JOIN (
				SELECT wAgentCodeIn = ectfd.wIOUAgentCodeIn,
					wFreezeAmt = SUM(ectfd.wFreezeAmtHKD - ectfd.wSettleAmtHKD)
				FROM cteAllCapitalTranFreezeDtl ectfd
				GROUP BY ectfd.wIOUAgentCodeIn
				) ef
				ON ef.wAgentCodeIn = ect.wAgentCodeIn
			WHERE ect.wStatus = 'O'
			GROUP BY ect.wAgentCodeIn
			) mab
			ON ma.wAgentCodeIn = mab.wAgentCodeIn
		WHERE ma.wStatus = 'A'
			AND ma.wType = 'AGENT'
			AND (
				(
					@pMatchTarget = 'N'
					AND (
						mab.wAgentCodeIn IS NULL
						OR mab.wCreditAmt = 0
						)
					)
				OR (
					@pMatchTarget = 'Y'
					AND (
						mab.wCreditAmt > @pMoreThan
						AND mab.wCreditAmt < @pLessThan
						)
					)
				)
	END

	IF @pName = 'Rolling'
	BEGIN
		IF @pShowSubLevel = 'Y' -- 包括下線
		BEGIN
			SELECT ma.wAgentCodeIn
			FROM mAgent ma
			LEFT JOIN (
				--SELECT mabrm.wAgentCodeIn,
				--	SUM(ISNULL(mabrm.wRollingHKD, 0)) / @sBaseAmt AS wRolling
				--FROM mAgentBalRollingMth mabrm
				--WHERE mabrm.wYearMth = @sYearMth
				--GROUP BY mabrm.wAgentCodeIn
				--HAVING (
				--		SUM(ISNULL(mabrm.wRollingHKD, 0)) / @sBaseAmt > @pMoreThan
				--		AND SUM(ISNULL(mabrm.wRollingHKD, 0)) / @sBaseAmt < @pLessThan
				--		)
				SELECT l.wLvlAgentCodeIn as wAgentCodeIn,
					SUM(wRolling * wFxRate) / @sBaseAmt AS wRolling
					FROM #sAllRollTranDtl rt WITH (NOLOCK)
					inner join #sTmpLevelList l on l.wAgentCodeIn = rt.wAgentCodeIn
					WHERE wRollDateTime BETWEEN @pFromDate AND @sToDate
					GROUP BY l.wLvlAgentCodeIn
					HAVING (
						SUM(wRolling * wFxRate) / @sBaseAmt > @pMoreThan
						AND SUM(wRolling * wFxRate) / @sBaseAmt < @pLessThan
						)
				) mab
				ON ma.wAgentCodeIn = mab.wAgentCodeIn
			LEFT JOIN (SELECT * FROM dbo.fnAccountTypeReq()) AS mTarget ON ma.wAccountType = mTarget.wAccountType
			AND mab.wRolling >= mTarget.wAmount
			WHERE ma.wStatus = 'A'
				AND ma.wType = 'AGENT'
				--AND (
				--	(
				--		@pMatchTarget = 'N'
				--		AND (
				--			mab.wAgentCodeIn IS NULL
				--			OR mab.wRolling = 0
				--			)
				--		)
				--	OR (
				--		@pMatchTarget = 'Y'
				--		AND mab.wAgentCodeIn IS NOT NULL
				--		)
				--	)
				AND (
					(
						@pMatchTarget = 'N'
						AND (
							mTarget.wAccountType IS NULL
						
							)
						)
					OR (
						@pMatchTarget = 'Y'
						AND mTarget.wAccountType  IS NOT NULL
						)
					OR
						(@pMatchTarget = '')
					)
		END
		ELSE -- 不包括下線
		BEGIN
			SELECT ma.wAgentCodeIn
			FROM mAgent ma
			LEFT JOIN (
				SELECT wAgentCodeIn,
					SUM(wRolling * wFxRate) / @sBaseAmt AS wRolling
					FROM #sAllRollTranDtl WITH (NOLOCK)
					WHERE wRollDateTime BETWEEN @pFromDate AND @sToDate
					GROUP BY wAgentCodeIn
					HAVING (
						SUM(wRolling * wFxRate) / @sBaseAmt > @pMoreThan
						AND SUM(wRolling * wFxRate) / @sBaseAmt < @pLessThan
						)
				) mab
				ON ma.wAgentCodeIn = mab.wAgentCodeIn
			LEFT JOIN (SELECT * FROM dbo.fnAccountTypeReq()) AS mTarget ON ma.wAccountType = mTarget.wAccountType
			AND mab.wRolling >= mTarget.wAmount
			WHERE ma.wStatus = 'A'
				AND ma.wType = 'AGENT'
				AND (
					(
						@pMatchTarget = 'N'
						AND (
							mTarget.wAccountType IS NULL
						
							)
						)
					OR (
						@pMatchTarget = 'Y'
						AND mTarget.wAccountType  IS NOT NULL
						)
					OR
						(@pMatchTarget = '')
					)
		END

	END

	IF @pName = 'WinLoss'
	BEGIN
		SELECT ma.wAgentCodeIn
		FROM mAgent ma
		LEFT JOIN (
			SELECT wAgentCodeIn,
				SUM(wCustWinLoss * wFxRate) / @sBaseAmt AS wWinLoss
				FROM #sAllRollTran WITH (NOLOCK)
				WHERE wInDateTime BETWEEN @pFromDate AND @sToDate
				GROUP BY wAgentCodeIn
			) mab
			ON ma.wAgentCodeIn = mab.wAgentCodeIn
		WHERE ma.wStatus = 'A'
			AND ma.wType = 'AGENT'
			AND 
				(@pMatchTarget = 'Y' AND (mab.wWinLoss >= @pMoreThan AND mab.wWinLoss <= @pLessThan))
				OR
				(@pMatchTarget = 'N' AND (mab.wWinLoss < @pMoreThan AND mab.wWinLoss > @pLessThan))
	END

	IF @pName = 'Capital' -- 進場本金
	BEGIN
		SELECT ma.wAgentCodeIn
		FROM mAgent ma
		LEFT JOIN 
		(
			SELECT wAgentCodeIn,
				wCapital = SUM(wRollingKey * ISNULL(wFxRate, 1)) / @sBaseAmt
			FROM #sAllRollTran
			WHERE
				wInDateTime BETWEEN @pFromDate AND @sToDate	 
				AND ISNULL(wShowType,'') in ('','BX','E')
			GROUP BY wAgentCodeIn
		) cap

			ON ma.wAgentCodeIn = cap.wAgentCodeIn
		WHERE ma.wStatus = 'A'
			AND ma.wType = 'AGENT'
			AND 
				(@pMatchTarget = 'Y' AND (cap.wCapital >= @pMoreThan AND cap.wCapital <= @pLessThan))
				OR
				(@pMatchTarget = 'N' AND (cap.wCapital < @pMoreThan AND cap.wCapital > @pLessThan))
	END

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
		DROP TABLE #sTmpLevelList

END





GO
