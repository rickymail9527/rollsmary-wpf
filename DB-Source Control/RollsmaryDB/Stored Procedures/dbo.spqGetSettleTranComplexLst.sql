SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetSettleTranComplexLst] (
	/*
		exec dbo.spqGetSettleTranComplexLst '201504', '', '', '3000010218', '', '', 'Y'
		exec dbo.spqGetSettleTranComplexLst '201504', '', '3000010218', '', 0, null, null, 'C', '', 'N'
		exec [test].[spqGetMthEndInfo_Mark] '201510', '', '', '', 0, null, null, 'O', '', 'Y'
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
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	/*
	DECLARE @sTmp TABLE (
		RowID bigint,
		wYearMth VARCHAR(6),
		wShift CHAR(1),
		wAgentCodeIn VARCHAR(14),
		wStatus CHAR(1),
		wPaidCompNo INT,
		wPaidDate DATE,
		wPaidShift VARCHAR(1),
		wPaidBy BIGINT,
		wPaidDt DATETIME2(7),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wSettleLineGrp NVARCHAR(10),
		wRecBy NVARCHAR(20),
		wRemark NVARCHAR(500),
		wRemarkCancel NVARCHAR(500),
		wCentralUpdBy BIGINT,
		wAuthBy BIGINT,
		wIVRAuthBy VARCHAR(14),
		wIVRAuthDt DATETIME2(7),
		wCustomerRid BIGINT,
		wGuid VARCHAR(30),
		wAgentCode NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wRealCommissionCutoffHKD numeric(18, 4),
		wSalaryStr nvarchar(500),
		wIOUAmt NUMERIC(18, 4),
		wBFExpAmt NUMERIC(18, 4),
		wPaidByCName nvarchar(30) ,
		wPaidByEName nvarchar(40),
		wPaidCompCName nvarchar(30),
		wPaidCompEName nvarchar(40),
		wAgentEName nvarchar(40),
		wViewGrp nvarchar(10),
		wAgentCode_Display nvarchar(30),
		wCentralUpdbyCName nvarchar(30),
		wAuthByCName nvarchar(30),
		wIVRAuthByCName nvarchar(30),
		wRecByCName NVARCHAR(30)
		)

	SELECT *
	FROM @sTmp

	RETURN;

	--*/
	----------------------------------------------------------
	CREATE TABLE #sSettleTranLst (
		wYearMth VARCHAR(6),
		wShift CHAR(1),
		wAgentCodeIn VARCHAR(14),
		wStatus CHAR(1),
		wPaidCompNo INT,
		wPaidDate DATE,
		wPaidShift VARCHAR(1),
		wPaidBy BIGINT,
		wPaidDt DATETIME2(7),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wSettleLineGrp NVARCHAR(10),
		wRecBy NVARCHAR(20),
		wRemark NVARCHAR(500),
		wRemarkCancel NVARCHAR(500),
		wCentralUpdBy BIGINT,
		wAuthBy BIGINT,
		wIVRAuthBy VARCHAR(14),
		wIVRAuthDt DATETIME2(7),
		wCustomerRid BIGINT,
		wGuid VARCHAR(30),
		wAgentCode NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wRealCommissionCutoffHKD NUMERIC(18, 4)
		)

	CREATE TABLE #sTemp (
		wGuid VARCHAR(30),
		wAgentCodeIn VARCHAR(14),
		wCommHKD NUMERIC(18, 4)
		)

	DECLARE @sSettleExcludeLineGrp VARCHAR(30)

	----------------------------------------------------------
	

	-- Get Settle tran data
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
		INSERT INTO #sTemp (
			wGuid,
			wAgentCodeIn,
			wCommHKD
			)
		SELECT est.wGuid,
			est.wAgentCodeIn,
			sum(ISNULL(estds.wComm, 0) * mcp.wFxRate) AS wCommHKD
		FROM dbo.eSettleTran est
		LEFT JOIN dbo.eSettleTranDtlSum estds
			ON est.wGuid = estds.wGuid
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wTranType = 'H_Paid'
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrListByDate('', 'HKD', NULL) -- use 日rate
			) mcp
			ON estds.wSettleCurrCode = mcp.wCurr
		WHERE est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
		GROUP BY est.wGuid,
			est.wAgentCodeIn
 
		INSERT INTO #sSettleTranLst (
			wYearMth,
			wShift,
			wAgentCodeIn,
			wStatus,
			wPaidCompNo,
			wPaidDate,
			wPaidShift,
			wPaidBy,
			wPaidDt,
			wUpdBy,
			wUpdDt,
			wSettleLineGrp,
			wRecBy,
			wRemark,
			wRemarkCancel,
			wCentralUpdBy,
			wAuthBy,
			wIVRAuthBy,
			wIVRAuthDt,
			wCustomerRid,
			wGuid,
			wAgentCode,
			wAgentCName,
			wRealCommissionCutoffHKD
			)
		SELECT est.wYearMth,
			est.wShift,
			est.wAgentCodeIn,
			est.wStatus,
			est.wPaidCompNo,
			est.wPaidDate,
			est.wPaidShift,
			est.wPaidBy,
			est.wPaidDt,
			est.wUpdBy,
			est.wUpdDt,
			est.wSettleLineGrp,
			est.wRecBy,
			est.wRemark,
			est.wRemarkCancel,
			est.wCentralUpdBy,
			est.wAuthBy,
			est.wIVRAuthBy,
			est.wIVRAuthDt,
			est.wCustomerRid,
			est.wGuid,
			ma.wAgentCode,
			ma.wCName AS wAgentCName,
			cstds.wCommHKD AS wRealCommissionCutoffHKD
		FROM dbo.eSettleTran est
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = est.wAgentCodeIn
		INNER JOIN #sTemp cstds
			ON cstds.wGuid = est.wGuid
				AND cstds.wAgentCodeIn = est.wAgentCodeIn
		WHERE est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND est.wGuid IS NOT NULL
			AND est.wYearMth > '201508'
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
				est.wPaidDt >= @pPaidDateFrom
				OR @pPaidDateFrom IS NULL
				)
			AND (
				est.wPaidDt <= @pPaidDateTo
				OR @pPaidDateTo IS NULL
				)
			AND (
				est.wStatus = @pStatus
				OR @pStatus = ''
				)
			AND (
				(
					(
						@pShowType = 'BFExp'
						AND cstds.wCommHKD < 0
						)
					OR (
						@pShowType = 'NoComm'
						AND cstds.wCommHKD = 0
						)
					OR (
						@pShowType = 'HaveComm'
						AND cstds.wCommHKD > 0
						)
					)
				OR @pShowType = ''
				)
		GROUP BY est.wYearMth,
			est.wShift,
			est.wAgentCodeIn,
			est.wStatus,
			est.wPaidCompNo,
			est.wPaidDate,
			est.wPaidShift,
			est.wPaidBy,
			est.wPaidDt,
			est.wUpdBy,
			est.wUpdDt,
			est.wSettleLineGrp,
			est.wRecBy,
			est.wRemark,
			est.wRemarkCancel,
			est.wCentralUpdBy,
			est.wAuthBy,
			est.wIVRAuthBy,
			est.wIVRAuthDt,
			est.wCustomerRid,
			est.wGuid,
			ma.wAgentCode,
			ma.wCName,
			cstds.wCommHKD
	END
	ELSE IF (@pIsTryRun = 'Y')
	BEGIN
		INSERT INTO #sTemp (
			wGuid,
			wAgentCodeIn,
			wCommHKD
			)
		SELECT est.wGuid,
			est.wAgentCodeIn,
			sum(isnull(estds.wComm, 0) * mcp.wFxRate) AS wCommHKD
		FROM dbo.eSettleTran_TryRun est
		LEFT JOIN dbo.eSettleTranDtlSum_TryRun estds
			ON est.wGuid = estds.wGuid
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wTranType = 'H_Paid'
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrListByDate('', 'HKD', NULL) -- use 日rate
			) mcp
			ON estds.wSettleCurrCode = mcp.wCurr
		WHERE est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
		GROUP BY est.wGuid,
			est.wAgentCodeIn

			
		INSERT INTO #sSettleTranLst (
			wYearMth,
			wShift,
			wAgentCodeIn,
			wStatus,
			wPaidCompNo,
			wPaidDate,
			wPaidShift,
			wPaidBy,
			wPaidDt,
			wUpdBy,
			wUpdDt,
			wSettleLineGrp,
			wRecBy,
			wRemark,
			wRemarkCancel,
			wCentralUpdBy,
			wAuthBy,
			wIVRAuthBy,
			wIVRAuthDt,
			wCustomerRid,
			wGuid,
			wAgentCode,
			wAgentCName,
			wRealCommissionCutoffHKD
			)
		SELECT est.wYearMth,
			est.wShift,
			est.wAgentCodeIn,
			est.wStatus,
			est.wPaidCompNo,
			est.wPaidDate,
			est.wPaidShift,
			est.wPaidBy,
			est.wPaidDt,
			est.wUpdBy,
			est.wUpdDt,
			est.wSettleLineGrp,
			est.wRecBy,
			est.wRemark,
			est.wRemarkCancel,
			est.wCentralUpdBy,
			est.wAuthBy,
			est.wIVRAuthBy,
			est.wIVRAuthDt,
			est.wCustomerRid,
			est.wGuid,
			ma.wAgentCode,
			ma.wCName AS wAgentCName,
			cstds.wCommHKD AS wRealCommissionCutoffHKD
		FROM dbo.eSettleTran_TryRun est
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = est.wAgentCodeIn
		INNER JOIN #sTemp cstds
			ON cstds.wGuid = est.wGuid
				AND cstds.wAgentCodeIn = est.wAgentCodeIn
		WHERE est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND est.wGuid IS NOT NULL
			AND est.wYearMth > '201508'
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
						OR est.wSettleLineGrp = ''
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
				est.wPaidDt >= @pPaidDateFrom
				OR @pPaidDateFrom IS NULL
				)
			AND (
				est.wPaidDt <= @pPaidDateTo
				OR @pPaidDateTo IS NULL
				)
			AND (
				est.wStatus = @pStatus
				OR @pStatus = ''
				)
			AND (
				(
					(
						@pShowType = 'BFExp'
						AND cstds.wCommHKD < 0
						)
					OR (
						@pShowType = 'NoComm'
						AND cstds.wCommHKD = 0
						)
					OR (
						@pShowType = 'HaveComm'
						AND cstds.wCommHKD > 0
						)
					)
				OR @pShowType = ''
				)
		GROUP BY est.wYearMth,
			est.wShift,
			est.wAgentCodeIn,
			est.wStatus,
			est.wPaidCompNo,
			est.wPaidDate,
			est.wPaidShift,
			est.wPaidBy,
			est.wPaidDt,
			est.wUpdBy,
			est.wUpdDt,
			est.wSettleLineGrp,
			est.wRecBy,
			est.wRemark,
			est.wRemarkCancel,
			est.wCentralUpdBy,
			est.wAuthBy,
			est.wIVRAuthBy,
			est.wIVRAuthDt,
			est.wCustomerRid,
			est.wGuid,
			ma.wAgentCode,
			ma.wCName,
			cstds.wCommHKD
	END

	----------------------------------------------------------
	--SELECT * FROM dbo.#sSettleTranLst sstl RETURN;
	-- Response
	IF (@pIsTryRun = 'N')
	BEGIN
		SELECT (
				ROW_NUMBER() OVER (
					ORDER BY estl.wAgentCodeIn
					)
				) AS RowID,
			estl.wYearMth,
			estl.wShift,
			estl.wAgentCodeIn,
			estl.wStatus,
			estl.wPaidCompNo,
			estl.wPaidDate,
			estl.wPaidShift,
			estl.wPaidBy,
			estl.wPaidDt,
			estl.wUpdBy,
			estl.wUpdDt,
			estl.wSettleLineGrp,
			estl.wRecBy,
			estl.wRemark,
			estl.wRemarkCancel,
			estl.wCentralUpdBy,
			estl.wAuthBy,
			estl.wIVRAuthBy,
			estl.wIVRAuthDt,
			estl.wCustomerRid,
			estl.wGuid,
			estl.wAgentCode,
			estl.wAgentCName,
			ISNULL(estl.wRealCommissionCutoffHKD, 0) AS wRealCommissionCutoffHKD,
			ISNULL((
				SELECT cast(dSum.wCurrCName AS NVARCHAR) + ':' + cast(cast(dSum.wComm / 10000 AS NUMERIC(18, 4)) AS NVARCHAR) + ' '
				FROM (
					SELECT estds.wAgentCodeIn,
						estds.wSettleCurrCode AS wCurrCode,
						mc.wCName AS wCurrCName,
						sum(estds.wComm) AS wComm
					FROM eSettleTran sstl
					LEFT JOIN dbo.eSettleTranDtlSum estds
						ON --sstl.wGuid = estds.wGuid
							--AND 
							sstl.wAgentCodeIn = estds.wAgentCodeIn
							AND estds.wSettleTranNo = sstl.wSettleTranNo
							AND wTranType = 'H_Paid'
					INNER JOIN dbo.mCurrency mc
						ON mc.wCurrCode = estds.wSettleCurrCode
					WHERE sstl.wAgentCodeIn = estl.wAgentCodeIn
						AND sstl.wYearMth = estl.wYearMth
						AND sstl.wSettleLineGrp = estl.wSettleLineGrp
						AND sstl.wStatus <> 'X'
					GROUP BY estds.wAgentCodeIn,
						estds.wSettleCurrCode,
						mc.wCName
					) dSum
				FOR XML PATH('')
				), '') AS wSalaryStr,
			ISNULL(iou.wIOUAmt, 0) AS wIOUAmt,
			ISNULL(bfexp.wBFExpAmt, 0) AS wBFExpAmt,
			u.wCName AS wPaidByCName,
			u.wName AS wPaidByEName,
			c.wCName AS wPaidCompCName,
			c.wEName AS wPaidCompEName,
			a.wEName AS wAgentEName,
			a.wViewGrp,
			a.wAgentCode_Display,
			cent.wCName AS wCentralUpdbyCName,
			auth.wCName AS wAuthByCName,
			ivr.wCName AS wIVRAuthByCName,
			(CASE WHEN estl.wCustomerRid IS NULL THEN estl.wRecBy ELSE cust.wCustCName END) AS wRecByCName
		FROM dbo.#sSettleTranLst estl
		LEFT JOIN mAgent a
			ON estl.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN mUsr u
			ON estl.wPaidBy = u.RowID
		LEFT JOIN (
			SELECT wAgentCodeIn,
				SUM(wAmountHKD - wTotSetAmtHKD) AS wIOUAmt
			FROM eIOUTran
			WHERE wTranType IN ('IO', 'SO', 'CIO','PO')
				AND wStatus = 'O'
			GROUP BY wAgentCodeIn
			) AS iou
			ON iou.wAgentCodeIn = estl.wAgentCodeIn
		LEFT JOIN mCompany c
			ON estl.wPaidCompNo = c.wCompNo
		LEFT JOIN mUsr cent
			ON estl.wCentralUpdBy = cent.RowID
		LEFT JOIN mUsr auth
			ON estl.wAuthBy = auth.RowID
		LEFT JOIN mAgent ivr
			ON estl.wIVRAuthBy = ivr.wAgentCodeIn
		LEFT JOIN mCustomer cust
			ON estl.wCustomerRid = cust.RowID
		LEFT JOIN (
			SELECT wAgentCodeIn,
				SUM(wInAmtHKD - wTotSetAmtHKD) AS wBFExpAmt
			FROM eBFTran
			WHERE wItemGrp = 'BFEXP'
				AND wStatus = 'O'
			GROUP BY wAgentCodeIn
			) AS bfexp
			ON bfexp.wAgentCodeIn = estl.wAgentCodeIn
	END
	ELSE
	BEGIN
		SELECT (
				ROW_NUMBER() OVER (
					ORDER BY estl.wAgentCodeIn
					)
				) AS RowID,
			estl.wYearMth,
			estl.wShift,
			estl.wAgentCodeIn,
			estl.wStatus,
			estl.wPaidCompNo,
			estl.wPaidDate,
			estl.wPaidShift,
			estl.wPaidBy,
			estl.wPaidDt,
			estl.wUpdBy,
			estl.wUpdDt,
			estl.wSettleLineGrp,
			estl.wRecBy,
			estl.wRemark,
			estl.wRemarkCancel,
			estl.wCentralUpdBy,
			estl.wAuthBy,
			estl.wIVRAuthBy,
			estl.wIVRAuthDt,
			estl.wCustomerRid,
			estl.wGuid,
			estl.wAgentCode,
			estl.wAgentCName,
			ISNULL(estl.wRealCommissionCutoffHKD, 0) AS wRealCommissionCutoffHKD,
			ISNULL((
				SELECT cast(dSum.wCurrCName AS NVARCHAR) + ':' + cast(cast(dSum.wComm / 10000 AS NUMERIC(18, 4)) AS NVARCHAR) + ' '
				FROM (
					SELECT estds.wAgentCodeIn,
						estds.wSettleCurrCode AS wCurrCode,
						mc.wCName AS wCurrCName,
						sum(estds.wComm) AS wComm
					FROM eSettleTran_TryRun sstl
					LEFT JOIN dbo.eSettleTranDtlSum_TryRun estds
						ON --sstl.wGuid = estds.wGuid
							--AND 
							sstl.wAgentCodeIn = estds.wAgentCodeIn
							AND estds.wSettleTranNo = sstl.wSettleTranNo
							AND wTranType = 'H_Paid'
					INNER JOIN dbo.mCurrency mc
						ON mc.wCurrCode = estds.wSettleCurrCode
					WHERE sstl.wAgentCodeIn = estl.wAgentCodeIn
						AND sstl.wYearMth = estl.wYearMth
						AND sstl.wSettleLineGrp = estl.wSettleLineGrp
						AND sstl.wStatus <> 'X'
					GROUP BY estds.wAgentCodeIn,
						estds.wSettleCurrCode,
						mc.wCName
					) dSum
				FOR XML PATH('')
				), '') AS wSalaryStr,
			ISNULL(iou.wIOUAmt, 0) AS wIOUAmt,
			ISNULL(bfexp.wBFExpAmt, 0) AS wBFExpAmt,
			u.wCName AS wPaidByCName,
			u.wName AS wPaidByEName,
			c.wCName AS wPaidCompCName,
			c.wEName AS wPaidCompEName,
			a.wEName AS wAgentEName,
			a.wViewGrp,
			a.wAgentCode_Display,
			cent.wCName AS wCentralUpdbyCName,
			auth.wCName AS wAuthByCName,
			ivr.wCName AS wIVRAuthByCName,
			(CASE WHEN estl.wCustomerRid IS NULL THEN estl.wRecBy ELSE cust.wCustCName END) AS wRecByCName
		FROM dbo.#sSettleTranLst estl
		LEFT JOIN mAgent a
			ON estl.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN mUsr u
			ON estl.wPaidBy = u.RowID
		LEFT JOIN (
			SELECT wAgentCodeIn,
				SUM(wAmountHKD - wTotSetAmtHKD) AS wIOUAmt
			FROM eIOUTran
			WHERE wTranType IN ('IO', 'SO', 'CIO','PO')
				AND wStatus = 'O'
			GROUP BY wAgentCodeIn
			) AS iou
			ON iou.wAgentCodeIn = estl.wAgentCodeIn
		LEFT JOIN mCompany c
			ON estl.wPaidCompNo = c.wCompNo
		LEFT JOIN mUsr cent
			ON estl.wCentralUpdBy = cent.RowID
		LEFT JOIN mUsr auth
			ON estl.wAuthBy = auth.RowID
		LEFT JOIN mAgent ivr
			ON estl.wIVRAuthBy = ivr.wAgentCodeIn
		LEFT JOIN mCustomer cust
			ON estl.wCustomerRid = cust.RowID
		LEFT JOIN (
			SELECT wAgentCodeIn,
				SUM(wInAmtHKD - wTotSetAmtHKD) AS wBFExpAmt
			FROM eBFTran
			WHERE wItemGrp = 'BFEXP'
				AND wStatus = 'O'
			GROUP BY wAgentCodeIn
			) AS bfexp
			ON bfexp.wAgentCodeIn = estl.wAgentCodeIn
	END

	----------------------------------------------------------
	IF OBJECT_ID('tempdb..#sSettleTranLst') IS NOT NULL
		DROP TABLE #sSettleTranLst
	IF OBJECT_ID('tempdb..#sTemp') IS NOT NULL
		DROP TABLE #sTemp
END
GO
