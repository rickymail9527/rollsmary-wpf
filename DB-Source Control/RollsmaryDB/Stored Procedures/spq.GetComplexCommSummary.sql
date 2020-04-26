SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetComplexCommSummary] (
	/*
	2020-03-20 OP#37398,綜合出糧管理隱藏外團戶口,R線唔顯示2019-09或之前既記錄, 外OW線唔顯示2020-01或之前既記錄

		exec spqGetComplexCommSummary '201504', '', '', '', 0, null, null, '', '', 'N'
		exec [spq].[GetComplexCommSummary] '201802', '', '', '', 0, null, null, '', '', 'Y'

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
		wType VARCHAR(25),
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
		wType VARCHAR(25),
		wStatus CHAR(1),
		wLocation VARCHAR(50),
		wLocationName NVARCHAR(50),
		wCurrCode VARCHAR(3),
		wCurrCodeCName NVARCHAR(20),
		wPaidComm NUMERIC(18, 4)
		)

	DECLARE @sSettleExcludeLineGrp VARCHAR(30),
	        @sExcludeLineGrp VARCHAR(30) = '[F][Q][V][OJ]'; --2020-03-20 OP#37398,綜合出糧管理隱藏外團戶口

	IF (@pYearMth = '')
	BEGIN
		SELECT @pYearMth = max(s.wYear + s.wMonth)
		FROM dbo.eCompShift cs
		INNER JOIN dbo.mSettlePeriod s
			ON s.wCompNo = cs.wCompNo AND s.wCageCodeIn = cs.wCageCodeIn
				AND cs.wDate BETWEEN s.wStartDate AND s.wEndDate
		WHERE cs.wComplete = 0

		--SELECT @pYearMth
		IF (@pUserLineGrp = '')
		BEGIN
			SELECT TOP 1 @sSettleExcludeLineGrp = mclg.wSettleExcludeLineGrp
			FROM dbo.mCompanyLineGrp mclg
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
		WITH cteAllSettleTran AS (
			SELECT est.wGuid, est.wAgentCodeIn, est.wSettleTranNo, est.wYearMth, est.wStatus, est.wSettleLineGrp, est.wPaidCompNo, est.wPaidDate FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT vst.wGuid, vst.wAgentCodeIn, vst.wSettleTranNo, vst.wYearMth, vst.wStatus, vst.wSettleLineGrp, vst.wPaidCompNo, vst.wPaidDate FROM arch.vwSettleTran AS vst
		), cteAllSettleTranDtlSum AS (
			SELECT estds.RowID, estds.wComm, estds.wGuid, estds.wAgentCodeIn, estds.wSettleTranNo, estds.wTranType, estds.wSettleCurrCode FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT vstds.RowID, vstds.wComm, vstds.wGuid, vstds.wAgentCodeIn, vstds.wSettleTranNo, vstds.wTranType, vstds.wSettleCurrCode FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
		)
		INSERT INTO #sTemp (
			wGuid,
			wAgentCodeIn,
			wCommHKD
			)
		SELECT est.wGuid,
			est.wAgentCodeIn,
			sum(estds.wComm * mcp.wFxRate) AS wCommHKD
		FROM cteAllSettleTran est
		INNER JOIN cteAllSettleTranDtlSum estds
			ON est.wGuid = estds.wGuid
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wTranType IN ('H_Paid','H_Paid_Rewards')
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = est.wAgentCodeIn
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrListByDate('', 'HKD', NULL) -- use 日rate
			) mcp
			ON estds.wSettleCurrCode = mcp.wCurr
		WHERE est.wYearMth = @pYearMth
		    AND (est.wYearMth >= '201910' OR (ISNULL(ma.wViewGrp,'') <> 'R' AND ISNULL(ma.wLineGrp,'') <> 'R'))   --2020-03-20 OP#37398,R線唔顯示2019-09或之前既記錄
			AND (est.wYearMth >= '202002' OR (ISNULL(ma.wViewGrp,'') <> N'外OW' AND ISNULL(ma.wLineGrp,'') <> N'外OW')) --2020-03-20 OP#37398,外OW線唔顯示2020-01或之前既記錄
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
						@sSettleExcludeLineGrp NOT LIKE '%' + est.wSettleLineGrp + '%'
						OR est.wSettleLineGrp = ''
						)
					AND @pUserLineGrp = ''
					)
                 OR ( --2020-03-20 OP#37398,綜合出糧管理隱藏外團戶口
							(@sExcludeLineGrp NOT LIKE '%[' + ISNULL(ma.wViewGrp,'') + ']%' OR ISNULL(ma.wViewGrp,'') = '')
						AND (@sExcludeLineGrp NOT LIKE '%[' + ISNULL(ma.wLineGrp,'') + ']%' OR ISNULL(ma.wLineGrp,'') = '')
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
		;WITH cteAllSettleTran AS (
			SELECT est.wGuid, est.wAgentCodeIn, est.wSettleTranNo, est.wStatus, est.wCompNo FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT vst.wGuid, vst.wAgentCodeIn, vst.wSettleTranNo, vst.wStatus, vst.wCompNo FROM arch.vwSettleTran AS vst
		), cteAllSettleTranDtlSum AS (
			SELECT estds.RowID, estds.wSettleCurrCode, estds.wComm, estds.wGuid, estds.wAgentCodeIn, estds.wSettleTranNo, estds.wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT vstds.RowID, vstds.wSettleCurrCode, vstds.wComm, vstds.wGuid, vstds.wAgentCodeIn, vstds.wSettleTranNo, vstds.wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
		)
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
			mc.wLocation + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN '_rewards' ELSE '' END,
			mlu.wTitle + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN N' - 禮遇金' ELSE N'' END AS wLocationName,
			estds.wSettleCurrCode AS wCurrCode,
			mc2.wCName AS wCurrCodeCName,
			sum(estds.wComm) AS wPaidComm
		FROM cteAllSettleTran est
		INNER JOIN cteAllSettleTranDtlSum estds
			ON est.wGuid = estds.wGuid
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wTranType IN ('H_Paid','H_Paid_Rewards')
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
			mc.wLocation + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN '_rewards' ELSE '' END,
			mlu.wTitle + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN N' - 禮遇金' ELSE N'' END,
			estds.wSettleCurrCode,
			mc2.wCName

		--OP#23106, 綜合出糧管理加入特批佣金差資料
		;WITH cteTempAgentCodeIn AS(
			SELECT cstds.wAgentCodeIn
			FROM #sTemp cstds
			GROUP BY cstds.wAgentCodeIn
		)
		INSERT INTO #rtn (
			wType,
			wStatus,
			wLocation,
			wLocationName,
			wCurrCode,
			wCurrCodeCName,
			wPaidComm
			)
		SELECT CASE WHEN (estisc.wRecType = 'HOLD_COMM') THEN 'HOLD_SPECCOMM_ALL' ELSE 'EXPIRE_SPECCOMM_ALL' END,
			   'C',
			   mc.wLocation,
			   mlu.wTitle,
			   estisc.wCurrCode,
			   mc2.wCName,
			   SUM(estisc.wSpecialComm)
		FROM dbo.eSettleTranIOUSpecialComm estisc
		INNER JOIN cteTempAgentCodeIn ta
			ON ta.wAgentCodeIn = estisc.wAgentCodeIn
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = estisc.wSettleCompNo
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		LEFT JOIN dbo.mCurrency mc2
			ON mc2.wCurrCode = estisc.wCurrCode
		WHERE estisc.wRecType IN ('HOLD_COMM','EXPIRE_COMM')
		GROUP BY estisc.wRecType,
			mc.wLocation,
			mlu.wTitle,
			estisc.wCurrCode,
			mc2.wCName


		----------------------------------------------------------------
		-- Add positive commission 
		;WITH cteAllSettleTran AS (
			SELECT est.wGuid, est.wAgentCodeIn, est.wSettleTranNo, est.wStatus, est.wCompNo FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT vst.wGuid, vst.wAgentCodeIn, vst.wSettleTranNo, vst.wStatus, vst.wCompNo FROM arch.vwSettleTran AS vst
		), cteAllSettleTranDtlSum AS (
			SELECT estds.RowID, estds.wSettleCurrCode, estds.wAgentCodeIn, estds.wComm, estds.wGuid, estds.wSettleTranNo, estds.wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT vstds.RowID, vstds.wSettleCurrCode, vstds.wAgentCodeIn, vstds.wComm, vstds.wGuid, vstds.wSettleTranNo, vstds.wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
		)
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
			SUM(a.wPaidComm) AS wPaidComm
		FROM (
			SELECT estds.wAgentCodeIn,
				est.wStatus,
				mc.wLocation + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN '_rewards' ELSE '' END AS wLocation,
				mlu.wTitle + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN N' - 禮遇金' ELSE N'' END AS wLocationName,
				estds.wSettleCurrCode AS wCurrCode,
				mc2.wCName AS wCurrCodeCName,
				sum(estds.wComm) AS wPaidComm
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds
				ON est.wGuid = estds.wGuid
					AND est.wAgentCodeIn = estds.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wTranType IN ('H_Paid','H_Paid_Rewards')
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
				mc.wLocation + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN '_rewards' ELSE '' END,
				mlu.wTitle + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN N' - 禮遇金' ELSE N'' END,
				estds.wSettleCurrCode,
				mc2.wCName
			HAVING sum(estds.wComm) > 0
			) a
		GROUP BY a.wStatus,
			a.wLocation,
			a.wLocationName,
			a.wCurrCode,
			a.wCurrCodeCName

		--OP#23106, 綜合出糧管理加入特批佣金差資料
		;WITH cteTempAgentCodeIn AS(
			SELECT cstds.wAgentCodeIn
			FROM #sTemp cstds
			GROUP BY cstds.wAgentCodeIn
		)
		INSERT INTO #rtn (
			wType,
			wStatus,
			wLocation,
			wLocationName,
			wCurrCode,
			wCurrCodeCName,
			wPaidComm
			)
		SELECT CASE WHEN (estisc.wRecType = 'HOLD_COMM') THEN 'HOLD_SPECCOMM_POSITIVE' ELSE 'EXPIRE_SPECCOMM_POSITIVE' END,
			   'C',
			   mc.wLocation,
			   mlu.wTitle,
			   estisc.wCurrCode,
			   mc2.wCName,
			   SUM(estisc.wSpecialComm)
		FROM dbo.eSettleTranIOUSpecialComm estisc
		INNER JOIN cteTempAgentCodeIn ta
			ON ta.wAgentCodeIn = estisc.wAgentCodeIn
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = estisc.wSettleCompNo
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		LEFT JOIN dbo.mCurrency mc2
			ON mc2.wCurrCode = estisc.wCurrCode
		WHERE estisc.wRecType IN ('HOLD_COMM','EXPIRE_COMM')
		GROUP BY estisc.wRecType,
			mc.wLocation,
			mlu.wTitle,
			estisc.wCurrCode,
			mc2.wCName
		HAVING SUM(estisc.wSpecialComm) > 0


		----------------------------------------------------------------
		-- Add negative commission 
		;WITH cteAllSettleTran AS (
			SELECT est.wGuid, est.wAgentCodeIn, est.wSettleTranNo, est.wStatus, est.wCompNo FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT vst.wGuid, vst.wAgentCodeIn, vst.wSettleTranNo, vst.wStatus, vst.wCompNo FROM arch.vwSettleTran AS vst
		), cteAllSettleTranDtlSum AS (
			SELECT estds.RowID, estds.wSettleCurrCode, estds.wAgentCodeIn, estds.wComm, estds.wGuid, estds.wSettleTranNo, estds.wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT vstds.RowID, vstds.wSettleCurrCode, vstds.wAgentCodeIn, vstds.wComm, vstds.wGuid, vstds.wSettleTranNo, vstds.wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
		)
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
			SUM(a.wPaidComm) AS wPaidComm
		FROM (
			SELECT estds.wAgentCodeIn,
				est.wStatus,
				mc.wLocation + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN '_rewards' ELSE '' END AS wLocation,
				mlu.wTitle + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN N' - 禮遇金' ELSE N'' END AS wLocationName,
				estds.wSettleCurrCode AS wCurrCode,
				mc2.wCName AS wCurrCodeCName,
				sum(estds.wComm) AS wPaidComm
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds
				ON est.wGuid = estds.wGuid
					AND est.wAgentCodeIn = estds.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wTranType IN ('H_Paid','H_Paid_Rewards')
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
				mc.wLocation + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN '_rewards' ELSE '' END,
				mlu.wTitle + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN N' - 禮遇金' ELSE N'' END,
				estds.wSettleCurrCode,
				mc2.wCName
			HAVING sum(estds.wComm) < 0
			) a
		GROUP BY a.wStatus,
			a.wLocation,
			a.wLocationName,
			a.wCurrCode,
			a.wCurrCodeCName

		--OP#23106, 綜合出糧管理加入特批佣金差資料
		;WITH cteTempAgentCodeIn AS(
			SELECT cstds.wAgentCodeIn
			FROM #sTemp cstds
			GROUP BY cstds.wAgentCodeIn
		)
		INSERT INTO #rtn (
			wType,
			wStatus,
			wLocation,
			wLocationName,
			wCurrCode,
			wCurrCodeCName,
			wPaidComm
			)
		SELECT CASE WHEN (estisc.wRecType = 'HOLD_COMM') THEN 'HOLD_SPECCOMM_NEGATIVE' ELSE 'EXPIRE_SPECCOMM_NEGATIVE' END ,
			   'C',
			   mc.wLocation,
			   mlu.wTitle,
			   estisc.wCurrCode,
			   mc2.wCName,
			   SUM(estisc.wSpecialComm)
		FROM dbo.eSettleTranIOUSpecialComm estisc
		INNER JOIN cteTempAgentCodeIn ta
			ON ta.wAgentCodeIn = estisc.wAgentCodeIn
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = estisc.wSettleCompNo
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		LEFT JOIN dbo.mCurrency mc2
			ON mc2.wCurrCode = estisc.wCurrCode
		WHERE estisc.wRecType IN ('HOLD_COMM','EXPIRE_COMM')
		GROUP BY estisc.wRecType,
			mc.wLocation,
			mlu.wTitle,
			estisc.wCurrCode,
			mc2.wCName
		HAVING SUM(estisc.wSpecialComm) < 0
	END
	ELSE IF (@pIsTryRun = 'Y')
	BEGIN
		-- Filter target agent
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT estds.RowID, estds.wComm, estds.wGuid, estds.wAgentCodeIn, estds.wSettleTranNo, estds.wTranType, estds.wSettleCurrCode FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT vstds.RowID, vstds.wComm, vstds.wGuid, vstds.wAgentCodeIn, vstds.wSettleTranNo, vstds.wTranType, vstds.wSettleCurrCode FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
		),
		cteAllSettleTran_TryRun AS (
			 SELECT esttr.wAgentCodeIn, esttr.wGuid, esttr.wSettleTranNo, esttr.wYearMth, esttr.wStatus, esttr.wSettleLineGrp, esttr.wPaidCompNo, esttr.wPaidDate FROM dbo.eSettleTran_TryRun AS esttr
			 UNION ALL
			 SELECT vsttr.wAgentCodeIn, vsttr.wGuid, vsttr.wSettleTranNo, vsttr.wYearMth, vsttr.wStatus, vsttr.wSettleLineGrp, vsttr.wPaidCompNo, vsttr.wPaidDate FROM arch.vwSettleTran_TryRun AS vsttr
		)
		INSERT INTO #sTemp (
			wGuid,
			wAgentCodeIn,
			wCommHKD
			)
		SELECT est.wGuid,
			est.wAgentCodeIn,
			sum(estds.wComm * mcp.wFxRate) AS wCommHKD
		FROM cteAllSettleTran_TryRun est
		INNER JOIN cteAllSettleTranDtlSum_TryRun estds
			ON est.wGuid = estds.wGuid
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wTranType IN ('H_Paid','H_Paid_Rewards')
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = est.wAgentCodeIn
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrListByDate('', 'HKD', NULL) -- use 日rate
			) mcp
			ON estds.wSettleCurrCode = mcp.wCurr
		WHERE est.wYearMth = @pYearMth
		    AND (est.wYearMth >= '201910' OR (ISNULL(ma.wViewGrp,'') <> 'R' AND ISNULL(ma.wLineGrp,'') <> 'R'))   --2020-03-20 OP#37398,R線唔顯示2019-09或之前既記錄
			AND (est.wYearMth >= '202002' OR (ISNULL(ma.wViewGrp,'') <> N'外OW' AND ISNULL(ma.wLineGrp,'') <> N'外OW')) --2020-03-20 OP#37398,外OW線唔顯示2020-01或之前既記錄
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
						@sSettleExcludeLineGrp NOT LIKE '%' + est.wSettleLineGrp + '%'
						OR est.wSettleLineGrp = ''
						)
					AND @pUserLineGrp = ''
					)
                OR ( --2020-03-20 OP#37398,綜合出糧管理隱藏外團戶口
						(@sExcludeLineGrp NOT LIKE '%[' + ISNULL(ma.wViewGrp,'') + ']%' OR ISNULL(ma.wViewGrp,'') = '')
					AND (@sExcludeLineGrp NOT LIKE '%[' + ISNULL(ma.wLineGrp,'') + ']%' OR ISNULL(ma.wLineGrp,'') = '')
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
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT estds.RowID, estds.wSettleCurrCode, estds.wComm, estds.wGuid, estds.wAgentCodeIn, estds.wSettleTranNo, estds.wTranType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT vstds.RowID, vstds.wSettleCurrCode, vstds.wComm, vstds.wGuid, vstds.wAgentCodeIn, vstds.wSettleTranNo, vstds.wTranType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
		),
		cteAllSettleTran_TryRun AS (
			 SELECT esttr.wAgentCodeIn, esttr.wGuid, esttr.wSettleTranNo, esttr.wStatus, esttr.wCompNo FROM dbo.eSettleTran_TryRun AS esttr
			 UNION ALL
			 SELECT vsttr.wAgentCodeIn, vsttr.wGuid, vsttr.wSettleTranNo, vsttr.wStatus, vsttr.wCompNo FROM arch.vwSettleTran_TryRun AS vsttr
		)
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
			mc.wLocation + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN '_rewards' ELSE '' END,
			mlu.wTitle + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN N' - 禮遇金' ELSE N'' END AS wLocationName,
			estds.wSettleCurrCode AS wCurrCode,
			mc2.wCName AS wCurrCodeCName,
			sum(estds.wComm) AS wPaidComm
		FROM cteAllSettleTran_TryRun est
		INNER JOIN cteAllSettleTranDtlSum_TryRun estds
			ON est.wGuid = estds.wGuid
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wTranType IN ('H_Paid','H_Paid_Rewards')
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
			mc.wLocation + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN '_rewards' ELSE '' END,
			mlu.wTitle + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN N' - 禮遇金' ELSE N'' END,
			estds.wSettleCurrCode,
			mc2.wCName

		--OP#23106, 綜合出糧管理加入特批佣金差資料
		;WITH cteTempAgentCodeIn AS(
			SELECT cstds.wAgentCodeIn
			FROM #sTemp cstds
			GROUP BY cstds.wAgentCodeIn
		)
		INSERT INTO #rtn (
			wType,
			wStatus,
			wLocation,
			wLocationName,
			wCurrCode,
			wCurrCodeCName,
			wPaidComm
			)
		SELECT CASE WHEN (estisctr.wRecType = 'HOLD_COMM') THEN 'HOLD_SPECCOMM_ALL' ELSE 'EXPIRE_SPECCOMM_ALL' END,
			   'C',
			   mc.wLocation,
			   mlu.wTitle,
			   estisctr.wCurrCode,
			   mc2.wCName,
			   SUM(estisctr.wSpecialComm)
		FROM dbo.eSettleTranIOUSpecialComm_TryRun estisctr
		INNER JOIN cteTempAgentCodeIn ta
			ON ta.wAgentCodeIn = estisctr.wAgentCodeIn
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = estisctr.wSettleCompNo
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		LEFT JOIN dbo.mCurrency mc2
			ON mc2.wCurrCode = estisctr.wCurrCode
		WHERE estisctr.wRecType IN ('HOLD_COMM','EXPIRE_COMM')
		GROUP BY estisctr.wRecType,
			mc.wLocation,
			mlu.wTitle,
			estisctr.wCurrCode,
			mc2.wCName

		----------------------------------------------------------------
		-- Add positive commission 
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT estds.RowID, estds.wSettleCurrCode, estds.wAgentCodeIn, estds.wComm, estds.wGuid, estds.wSettleTranNo, estds.wTranType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT vstds.RowID, vstds.wSettleCurrCode, vstds.wAgentCodeIn, vstds.wComm, vstds.wGuid, vstds.wSettleTranNo, vstds.wTranType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
		),
		cteAllSettleTran_TryRun AS (
			 SELECT esttr.wAgentCodeIn, esttr.wGuid, esttr.wSettleTranNo, esttr.wStatus, esttr.wCompNo FROM dbo.eSettleTran_TryRun AS esttr
			 UNION ALL
			 SELECT vsttr.wAgentCodeIn, vsttr.wGuid, vsttr.wSettleTranNo, vsttr.wStatus, vsttr.wCompNo FROM arch.vwSettleTran_TryRun AS vsttr
		)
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
			SUM(a.wPaidComm) AS wPaidComm
		FROM (
			SELECT estds.wAgentCodeIn,
				est.wStatus,
				mc.wLocation + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN '_rewards' ELSE '' END AS wLocation,
				mlu.wTitle + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN N' - 禮遇金' ELSE N'' END AS wLocationName,
				estds.wSettleCurrCode AS wCurrCode,
				mc2.wCName AS wCurrCodeCName,
				sum(estds.wComm) AS wPaidComm
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds
				ON est.wGuid = estds.wGuid
					AND est.wAgentCodeIn = estds.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wTranType IN ('H_Paid','H_Paid_Rewards')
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
				mc.wLocation + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN '_rewards' ELSE '' END,
				mlu.wTitle + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN N' - 禮遇金' ELSE N'' END,
				estds.wSettleCurrCode,
				mc2.wCName
			HAVING sum(estds.wComm) > 0
			) a
		GROUP BY a.wStatus,
			a.wLocation,
			a.wLocationName,
			a.wCurrCode,
			a.wCurrCodeCName

		--OP#23106, 綜合出糧管理加入特批佣金差資料
		;WITH cteTempAgentCodeIn AS(
			SELECT cstds.wAgentCodeIn
			FROM #sTemp cstds
			GROUP BY cstds.wAgentCodeIn
		)
		INSERT INTO #rtn (
			wType,
			wStatus,
			wLocation,
			wLocationName,
			wCurrCode,
			wCurrCodeCName,
			wPaidComm
			)
		SELECT CASE WHEN (estisctr.wRecType = 'HOLD_COMM') THEN 'HOLD_SPECCOMM_POSITIVE' ELSE 'EXPIRE_SPECCOMM_POSITIVE' END,
			   'C',
			   mc.wLocation,
			   mlu.wTitle,
			   estisctr.wCurrCode,
			   mc2.wCName,
			   SUM(estisctr.wSpecialComm)
		FROM dbo.eSettleTranIOUSpecialComm_TryRun estisctr
		INNER JOIN cteTempAgentCodeIn ta
			ON ta.wAgentCodeIn = estisctr.wAgentCodeIn
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = estisctr.wSettleCompNo
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		LEFT JOIN dbo.mCurrency mc2
			ON mc2.wCurrCode = estisctr.wCurrCode
		WHERE estisctr.wRecType IN ('HOLD_COMM','EXPIRE_COMM')
		GROUP BY estisctr.wRecType,
			mc.wLocation,
			mlu.wTitle,
			estisctr.wCurrCode,
			mc2.wCName
		HAVING SUM(estisctr.wSpecialComm) > 0

		----------------------------------------------------------------
		-- Add negative commission 
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT estds.RowID, estds.wSettleCurrCode, estds.wAgentCodeIn, estds.wComm, estds.wGuid, estds.wSettleTranNo, estds.wTranType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT vstds.RowID, vstds.wSettleCurrCode, vstds.wAgentCodeIn, vstds.wComm, vstds.wGuid, vstds.wSettleTranNo, vstds.wTranType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
		),
		cteAllSettleTran_TryRun AS (
			 SELECT esttr.wAgentCodeIn, esttr.wGuid, esttr.wSettleTranNo, esttr.wStatus, esttr.wCompNo FROM dbo.eSettleTran_TryRun AS esttr
			 UNION ALL
			 SELECT vsttr.wAgentCodeIn, vsttr.wGuid, vsttr.wSettleTranNo, vsttr.wStatus, vsttr.wCompNo FROM arch.vwSettleTran_TryRun AS vsttr
		)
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
			SUM(a.wPaidComm) AS wPaidComm
		FROM (
			SELECT estds.wAgentCodeIn,
				est.wStatus,
				mc.wLocation + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN '_rewards' ELSE '' END AS wLocation,
				mlu.wTitle + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN N' - 禮遇金' ELSE N'' END AS wLocationName,
				estds.wSettleCurrCode AS wCurrCode,
				mc2.wCName AS wCurrCodeCName,
				sum(estds.wComm) AS wPaidComm
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds
				ON est.wGuid = estds.wGuid
					AND est.wAgentCodeIn = estds.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wTranType IN ('H_Paid','H_Paid_Rewards')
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
				mc.wLocation + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN '_rewards' ELSE '' END,
				mlu.wTitle + CASE WHEN (estds.wTranType = 'H_Paid_Rewards') THEN N' - 禮遇金' ELSE N'' END,
				estds.wSettleCurrCode,
				mc2.wCName
			HAVING sum(estds.wComm) < 0
			) a
		GROUP BY a.wStatus,
			a.wLocation,
			a.wLocationName,
			a.wCurrCode,
			a.wCurrCodeCName

		--OP#23106, 綜合出糧管理加入特批佣金差資料
		;WITH cteTempAgentCodeIn AS(
			SELECT cstds.wAgentCodeIn
			FROM #sTemp cstds
			GROUP BY cstds.wAgentCodeIn
		)
		INSERT INTO #rtn (
			wType,
			wStatus,
			wLocation,
			wLocationName,
			wCurrCode,
			wCurrCodeCName,
			wPaidComm
			)
		SELECT CASE WHEN (estisctr.wRecType = 'HOLD_COMM') THEN 'HOLD_SPECCOMM_NEGATIVE' ELSE 'EXPIRE_SPECCOMM_NEGATIVE' END,
			   'C',
			   mc.wLocation,
			   mlu.wTitle,
			   estisctr.wCurrCode,
			   mc2.wCName,
			   SUM(estisctr.wSpecialComm)
		FROM dbo.eSettleTranIOUSpecialComm_TryRun estisctr
		INNER JOIN cteTempAgentCodeIn ta
			ON ta.wAgentCodeIn = estisctr.wAgentCodeIn
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = estisctr.wSettleCompNo
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		LEFT JOIN dbo.mCurrency mc2
			ON mc2.wCurrCode = estisctr.wCurrCode
		WHERE estisctr.wRecType IN ('HOLD_COMM','EXPIRE_COMM')
		GROUP BY estisctr.wRecType,
			mc.wLocation,
			mlu.wTitle,
			estisctr.wCurrCode,
			mc2.wCName
		HAVING SUM(estisctr.wSpecialComm) < 0
	END;
	----------------------------------------------
	--Return Result
	SELECT 
		r.wType,
		r.wStatus,
		r.wLocation,
		r.wLocationName,
		r.wCurrCode,
		r.wCurrCodeCName,
		r.wPaidComm
	FROM #rtn r


	IF OBJECT_ID('tempdb..#sTemp') IS NOT NULL
		DROP TABLE #sTemp
	IF OBJECT_ID('tempdb..#rtn') IS NOT NULL
		DROP TABLE #rtn
		
END

GO
