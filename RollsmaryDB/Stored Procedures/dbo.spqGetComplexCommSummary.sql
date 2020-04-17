SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetComplexCommSummary] (
	/*
		exec spqGetComplexCommSummary '201504', '', '', '', 0, null, null, '', '', 'N'
		exec spqGetComplexCommSummary '201506', '', '', '', 0, null, null, '', '', 'Y'

		select wLocation, wLocationGrp,* from mcompany

	*/
	@pYearMth VARCHAR(6),
	@pUserLineGrp NVARCHAR(10),
	@pAgentCodeIn VARCHAR(14),
	@pAgentCName NVARCHAR(30),
	@pPaidCompNo INT,
	@pPaidDateFrom DATETIME,
	@pPaidDateTo DATETIME,
	@pStatus VARCHAR(3),
	@pShowType VARCHAR(10), --BFExp, NoComm, HaveComm
	@pIsTryRun VARCHAR(1)
	)
AS
BEGIN
	SET NOCOUNT ON;

	/* For edmx*/
	/*
	DECLARE @rtn TABLE (
		wType VARCHAR(10),
		wStatus CHAR(1),
		wLocation varchar(50),
		wLocationName NVARCHAR(50),
		wCurrCode VARCHAR(3),
		wCurrCodeCName NVARCHAR(20),
		wPaidComm NUMERIC(18, 4)
		
	)
	SELECT * FROM @rtn
	Return;
	--*/
	--- Get Original data  -------------------------------------
	CREATE TABLE #sTemp (
		wGuid VARCHAR(30),
		wAgentCodeIn VARCHAR(14),
		wCommHKD NUMERIC(18, 4)
		)

	CREATE TABLE #rtn (
		wType VARCHAR(10),
		wStatus CHAR(1),
		wLocation VARCHAR(50),
		wLocationName NVARCHAR(50),
		wCurrCode VARCHAR(3),
		wCurrCodeCName NVARCHAR(20),
		wPaidComm NUMERIC(18, 4)
		)

	DECLARE @sSettleExcludeLineGrp VARCHAR(30)

	IF (@pYearMth = '')
	BEGIN
		SELECT @pYearMth = max(s.wYear + s.wMonth)
		FROM eCompShift cs
		INNER JOIN mSettlePeriod s
			ON s.wCompNo = cs.wCompNo
				AND cs.wDate BETWEEN s.wStartDate AND s.wEndDate
		WHERE wComplete = 0

		--SELECT @pYearMth
		IF (@pUserLineGrp = '')
		BEGIN
			SELECT TOP 1 @sSettleExcludeLineGrp = mclg.wSettleExcludeLineGrp
			FROM mCompanyLineGrp mclg
			WHERE mclg.wLineGrp = @pUserLineGrp
				AND mclg.wEffectYearMth <= @pYearMth
				AND (
					mclg.wExpireYearMth = ''
					OR mclg.wExpireYearMth >= @pYearMth
					)
				--SELECT @sSettleExcludeLineGrp
		END
	END

	IF (@pIsTryRun = 'N')
	BEGIN
		-- Filter target agent
		INSERT INTO #sTemp (
			wGuid,
			wAgentCodeIn,
			wCommHKD
			)
		SELECT est.wGuid,
			est.wAgentCodeIn,
			sum(estds.wComm * mcp.wFxRate) AS wCommHKD
		FROM dbo.eSettleTran est
		INNER JOIN dbo.eSettleTranDtlSum estds
			ON est.wGuid = estds.wGuid
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wTranType = 'H_Paid'
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = est.wAgentCodeIn
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrListByDate('', 'HKD', NULL) -- use 日rate
			) mcp
			ON estds.wSettleCurrCode = mcp.wCurr
		WHERE est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND (
				(
					(
						est.wSettleLineGrp = @pUserLineGrp
						OR ma.wViewGrp = @pUserLineGrp
						)
					AND @pUserLineGrp <> ''
					)
				OR (
					(
						@sSettleExcludeLineGrp NOT LIKE '%' + wSettleLineGrp + '%'
						OR wSettleLineGrp = ''
						)
					AND @pUserLineGrp = ''
					)
				)
			AND (
				est.wAgentCodeIn = @pAgentCodeIn
				OR @pAgentCodeIn = ''
				)
			AND (
				ma.wCName = @pAgentCName
				OR @pAgentCName = ''
				)
			AND (
				est.wPaidCompNo = @pPaidCompNo
				OR @pPaidCompNo = 0
				)
			AND (
				est.wPaidDate >= @pPaidDateFrom
				OR @pPaidDateFrom IS NULL
				)
			AND (
				est.wPaidDate <= @pPaidDateTo
				OR @pPaidDateTo IS NULL
				)
			AND (
				est.wStatus = @pStatus
				OR @pStatus = ''
				)
		GROUP BY est.wGuid,
			est.wAgentCodeIn
		HAVING	(
				(
					(
						@pShowType = 'BFExp'
						AND sum(estds.wComm * mcp.wFxRate) < 0
						)
					OR (
						@pShowType = 'NoComm'
						AND sum(estds.wComm * mcp.wFxRate) = 0
						)
					OR (
						@pShowType = 'HaveComm'
						AND sum(estds.wComm * mcp.wFxRate) > 0
						)
					)
				OR @pShowType = ''
				)

		----------------------------------------------------------------
		-- Add All commission 
		INSERT INTO #rtn (
			wType,
			wStatus,
			wLocation,
			wLocationName,
			wCurrCode,
			wCurrCodeCName,
			wPaidComm
			)
		SELECT 'ALL',
			est.wStatus,
			mc.wLocation,
			mlu.wTitle AS wLocationName,
			estds.wSettleCurrCode AS wCurrCode,
			mc2.wCName AS wCurrCodeCName,
			sum(estds.wComm) AS wPaidComm
		FROM dbo.eSettleTran est
		INNER JOIN dbo.eSettleTranDtlSum estds
			ON est.wGuid = estds.wGuid
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wTranType = 'H_Paid'
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = est.wCompNo
		INNER JOIN #sTemp cstds
			ON cstds.wGuid = est.wGuid
				AND cstds.wAgentCodeIn = est.wAgentCodeIn
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		LEFT JOIN dbo.mCurrency mc2
			ON mc2.wCurrCode = estds.wSettleCurrCode
		WHERE est.wStatus <> 'X'
		GROUP BY est.wStatus,
			mc.wLocation,
			mlu.wTitle,
			estds.wSettleCurrCode,
			mc2.wCName

		----------------------------------------------------------------
		-- Add positive commission 
		INSERT INTO #rtn (
			wType,
			wStatus,
			wLocation,
			wLocationName,
			wCurrCode,
			wCurrCodeCName,
			wPaidComm
			)
		SELECT 'POSITIVE',
			a.wStatus,
			a.wLocation,
			a.wLocationName,
			a.wCurrCode,
			a.wCurrCodeCName,
			SUM(wPaidComm) AS wPaidComm
		FROM (
			SELECT estds.wAgentCodeIn,
				est.wStatus,
				mc.wLocation,
				mlu.wTitle AS wLocationName,
				estds.wSettleCurrCode AS wCurrCode,
				mc2.wCName AS wCurrCodeCName,
				sum(estds.wComm) AS wPaidComm
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtlSum estds
				ON est.wGuid = estds.wGuid
					AND est.wAgentCodeIn = estds.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wTranType = 'H_Paid'
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = est.wCompNo
			INNER JOIN #sTemp cstds
				ON cstds.wGuid = est.wGuid
					AND cstds.wAgentCodeIn = est.wAgentCodeIn
			LEFT JOIN dbo.mLookUp mlu
				ON mlu.wType = 'COUNTRY'
					AND mc.wLocation = mlu.wCode
			LEFT JOIN dbo.mCurrency mc2
				ON mc2.wCurrCode = estds.wSettleCurrCode
			WHERE est.wStatus <> 'X'
			GROUP BY estds.wAgentCodeIn,
				est.wStatus,
				mc.wLocation,
				mlu.wTitle,
				estds.wSettleCurrCode,
				mc2.wCName
			HAVING sum(estds.wComm) > 0
			) a
		GROUP BY a.wStatus,
			a.wLocation,
			a.wLocationName,
			a.wCurrCode,
			a.wCurrCodeCName

		----------------------------------------------------------------
		-- Add negative commission 
		INSERT INTO #rtn (
			wType,
			wStatus,
			wLocation,
			wLocationName,
			wCurrCode,
			wCurrCodeCName,
			wPaidComm
			)
		SELECT 'NEGATIVE',
			a.wStatus,
			a.wLocation,
			a.wLocationName,
			a.wCurrCode,
			a.wCurrCodeCName,
			SUM(wPaidComm) AS wPaidComm
		FROM (
			SELECT estds.wAgentCodeIn,
				est.wStatus,
				mc.wLocation,
				mlu.wTitle AS wLocationName,
				estds.wSettleCurrCode AS wCurrCode,
				mc2.wCName AS wCurrCodeCName,
				sum(estds.wComm) AS wPaidComm
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtlSum estds
				ON est.wGuid = estds.wGuid
					AND est.wAgentCodeIn = estds.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wTranType = 'H_Paid'
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = est.wCompNo
			INNER JOIN #sTemp cstds
				ON cstds.wGuid = est.wGuid
					AND cstds.wAgentCodeIn = est.wAgentCodeIn
			LEFT JOIN dbo.mLookUp mlu
				ON mlu.wType = 'COUNTRY'
					AND mc.wLocation = mlu.wCode
			LEFT JOIN dbo.mCurrency mc2
				ON mc2.wCurrCode = estds.wSettleCurrCode
			WHERE est.wStatus <> 'X'
			GROUP BY estds.wAgentCodeIn,
				est.wStatus,
				mc.wLocation,
				mlu.wTitle,
				estds.wSettleCurrCode,
				mc2.wCName
			HAVING sum(estds.wComm) < 0
			) a
		GROUP BY a.wStatus,
			a.wLocation,
			a.wLocationName,
			a.wCurrCode,
			a.wCurrCodeCName
	END
	ELSE IF (@pIsTryRun = 'Y')
	BEGIN
		-- Filter target agent
		INSERT INTO #sTemp (
			wGuid,
			wAgentCodeIn,
			wCommHKD
			)
		SELECT est.wGuid,
			est.wAgentCodeIn,
			sum(estds.wComm * mcp.wFxRate) AS wCommHKD
		FROM dbo.eSettleTran_TryRun est
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
			ON est.wGuid = estds.wGuid
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wTranType = 'H_Paid'
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = est.wAgentCodeIn
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrListByDate('', 'HKD', NULL) -- use 日rate
			) mcp
			ON estds.wSettleCurrCode = mcp.wCurr
		WHERE est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND (
				(
					(
						est.wSettleLineGrp = @pUserLineGrp
						OR ma.wViewGrp = @pUserLineGrp
						)
					AND @pUserLineGrp <> ''
					)
				OR (
					(
						@sSettleExcludeLineGrp NOT LIKE '%' + wSettleLineGrp + '%'
						OR wSettleLineGrp = ''
						)
					AND @pUserLineGrp = ''
					)
				)
			AND (
				est.wAgentCodeIn = @pAgentCodeIn
				OR @pAgentCodeIn = ''
				)
			AND (
				ma.wCName = @pAgentCName
				OR @pAgentCName = ''
				)
			AND (
				est.wPaidCompNo = @pPaidCompNo
				OR @pPaidCompNo = 0
				)
			AND (
				est.wPaidDate >= @pPaidDateFrom
				OR @pPaidDateFrom IS NULL
				)
			AND (
				est.wPaidDate <= @pPaidDateTo
				OR @pPaidDateTo IS NULL
				)
			AND (
				est.wStatus = @pStatus
				OR @pStatus = ''
				)
		GROUP BY est.wGuid,
			est.wAgentCodeIn
		HAVING	(
				(
					(
						@pShowType = 'BFExp'
						AND sum(estds.wComm * mcp.wFxRate) < 0
						)
					OR (
						@pShowType = 'NoComm'
						AND sum(estds.wComm * mcp.wFxRate) = 0
						)
					OR (
						@pShowType = 'HaveComm'
						AND sum(estds.wComm * mcp.wFxRate) > 0
						)
					)
				OR @pShowType = ''
				)

		----------------------------------------------------------------
		-- Add All commission 
		INSERT INTO #rtn (
			wType,
			wStatus,
			wLocation,
			wLocationName,
			wCurrCode,
			wCurrCodeCName,
			wPaidComm
			)
		SELECT 'ALL',
			est.wStatus,
			mc.wLocation,
			mlu.wTitle AS wLocationName,
			estds.wSettleCurrCode AS wCurrCode,
			mc2.wCName AS wCurrCodeCName,
			sum(estds.wComm) AS wPaidComm
		FROM dbo.eSettleTran_TryRun est
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
			ON est.wGuid = estds.wGuid
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wTranType = 'H_Paid'
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = est.wCompNo
		INNER JOIN #sTemp cstds
			ON cstds.wGuid = est.wGuid
				AND cstds.wAgentCodeIn = est.wAgentCodeIn
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		LEFT JOIN dbo.mCurrency mc2
			ON mc2.wCurrCode = estds.wSettleCurrCode
		WHERE est.wStatus <> 'X'
		GROUP BY est.wStatus,
			mc.wLocation,
			mlu.wTitle,
			estds.wSettleCurrCode,
			mc2.wCName

		----------------------------------------------------------------
		-- Add positive commission 
		INSERT INTO #rtn (
			wType,
			wStatus,
			wLocation,
			wLocationName,
			wCurrCode,
			wCurrCodeCName,
			wPaidComm
			)
		SELECT 'POSITIVE',
			a.wStatus,
			a.wLocation,
			a.wLocationName,
			a.wCurrCode,
			a.wCurrCodeCName,
			SUM(wPaidComm) AS wPaidComm
		FROM (
			SELECT estds.wAgentCodeIn,
				est.wStatus,
				mc.wLocation,
				mlu.wTitle AS wLocationName,
				estds.wSettleCurrCode AS wCurrCode,
				mc2.wCName AS wCurrCodeCName,
				sum(estds.wComm) AS wPaidComm
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
				ON est.wGuid = estds.wGuid
					AND est.wAgentCodeIn = estds.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wTranType = 'H_Paid'
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = est.wCompNo
			INNER JOIN #sTemp cstds
				ON cstds.wGuid = est.wGuid
					AND cstds.wAgentCodeIn = est.wAgentCodeIn
			LEFT JOIN dbo.mLookUp mlu
				ON mlu.wType = 'COUNTRY'
					AND mc.wLocation = mlu.wCode
			LEFT JOIN dbo.mCurrency mc2
				ON mc2.wCurrCode = estds.wSettleCurrCode
			WHERE est.wStatus <> 'X'
			GROUP BY estds.wAgentCodeIn,
				est.wStatus,
				mc.wLocation,
				mlu.wTitle,
				estds.wSettleCurrCode,
				mc2.wCName
			HAVING sum(estds.wComm) > 0
			) a
		GROUP BY a.wStatus,
			a.wLocation,
			a.wLocationName,
			a.wCurrCode,
			a.wCurrCodeCName

		----------------------------------------------------------------
		-- Add negative commission 
		INSERT INTO #rtn (
			wType,
			wStatus,
			wLocation,
			wLocationName,
			wCurrCode,
			wCurrCodeCName,
			wPaidComm
			)
		SELECT 'NEGATIVE',
			a.wStatus,
			a.wLocation,
			a.wLocationName,
			a.wCurrCode,
			a.wCurrCodeCName,
			SUM(wPaidComm) AS wPaidComm
		FROM (
			SELECT estds.wAgentCodeIn,
				est.wStatus,
				mc.wLocation,
				mlu.wTitle AS wLocationName,
				estds.wSettleCurrCode AS wCurrCode,
				mc2.wCName AS wCurrCodeCName,
				sum(estds.wComm) AS wPaidComm
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
				ON est.wGuid = estds.wGuid
					AND est.wAgentCodeIn = estds.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wTranType = 'H_Paid'
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = est.wCompNo
			INNER JOIN #sTemp cstds
				ON cstds.wGuid = est.wGuid
					AND cstds.wAgentCodeIn = est.wAgentCodeIn
			LEFT JOIN dbo.mLookUp mlu
				ON mlu.wType = 'COUNTRY'
					AND mc.wLocation = mlu.wCode
			LEFT JOIN dbo.mCurrency mc2
				ON mc2.wCurrCode = estds.wSettleCurrCode
			WHERE est.wStatus <> 'X'
			GROUP BY estds.wAgentCodeIn,
				est.wStatus,
				mc.wLocation,
				mlu.wTitle,
				estds.wSettleCurrCode,
				mc2.wCName
			HAVING sum(estds.wComm) < 0
			) a
		GROUP BY a.wStatus,
			a.wLocation,
			a.wLocationName,
			a.wCurrCode,
			a.wCurrCodeCName
	END;
	----------------------------------------------
	--Return Result
	SELECT  r.wType,
		r.wStatus,
		r.wLocation,
		r.wLocationName,
		r.wCurrCode,
		r.wCurrCodeCName,
		r.wPaidComm
	FROM dbo.#rtn r
	

	IF OBJECT_ID('tempdb..#sTemp') IS NOT NULL
		DROP TABLE #sTemp
	IF OBJECT_ID('tempdb..#rtn') IS NOT NULL
		DROP TABLE #rtn
		
END
GO
