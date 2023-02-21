
CREATE PROCEDURE [spq].[GetAgentSummary_RollingAmt] (
	/*
		exec spqGetAgentSummary_RollingAmt '1000010180', '201410', 0, ''
		exec spqGetAgentSummary_RollingAmt '1000010180', '201410', 0, 'mac01'
		exec spqGetAgentSummary_RollingAmt '1000010180', '201410', 10, 'mac01'
	*/
	@pAgentCodeIn varchar(14),
	@pYearMth VARCHAR(6),
	@pCompNo INT,
	@pLocationGrp varchar(15),
	@pPlayMethod varchar(15)
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @rtn TABLE (
		RowID BIGINT,
		wType VARCHAR(10),
		wCounterType VARCHAR(1),
		wCurrCode VARCHAR(3),
		wCurrCName NVARCHAR(10),
		wChipCode VARCHAR(10),
		wChipCName NVARCHAR(10),
		wRolling NUMERIC(18, 4),
		wRollingCurrAmt NUMERIC(18, 4),
		wRollingHKD NUMERIC(18, 4)
		)
	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SET @sYear = SUBSTRING(@pYearMth, 1, 4)
	SET @sMonth = SUBSTRING(@pYearMth, 5, 2)

	/* Group by chip code */
	;

	WITH cteRollingAmtDtl
	AS (
		SELECT (CASE WHEN ISNULL(ert.wShowType, '') IN ('', 'BX') THEN 'A' WHEN ISNULL(ert.wShowType, '') IN ('B','BG') THEN 'B' ELSE '' END) AS wCounter,
			ISNULL(ert.wShowType, '') AS wShowType,
			ert.wCurrCode,
			mcc.wCName AS wCurrCName,
			ert.wChipCode,
			mc.wCName AS wChipCName,
			SUM(isnull(ertd.wRolling, 0)) AS wRolling,
			SUM(isnull((ertd.wRolling), 0) * ertd.wFxRateChip) AS wRollingCurrAmt,
			SUM(isnull(ertd.wRollingHKD, 0)) AS wRollingHKD
		FROM dbo.eRollTran ert
		LEFT JOIN dbo.eRollTranDtl ertd
			ON ert.wTranNo = ertd.wTranNo
		LEFT JOIN dbo.mCompany mcom
			ON ertd.wCompNo = mcom.wCompNo
		LEFT JOIN dbo.mChip mc
			ON ertd.wCompNo = mc.wCompNo
				AND ert.wChipCode = mc.wChipCode
				AND mc.wStatus = 'A'
		LEFT JOIN dbo.mCurrency mcc
			ON mcc.wCurrCode = ertd.wCurrCode
		WHERE ert.wAgentCodeIn = @pAgentCodeIn
			AND ertd.wYear = @sYear
			AND ertd.wMonth = @sMonth
			AND (
				mcom.wLocationGrp = @pLocationGrp
				OR @pLocationGrp = ''
				)
			AND (
				ertd.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND(
				ISNULL(@pPlayMethod,'') = ''
				OR (@pPlayMethod = 'LIVE' and isnull(ert.wTelbSessionID, 0) = 0)
				OR (@pPlayMethod = 'SCM' and isnull(ert.wTelbSessionID, 0) <> 0) 
				)
		GROUP BY ISNULL(ert.wShowType, ''),
			ert.wCurrCode,
			ert.wChipCode,
			mc.wCName,
			mcc.wCName
		)
	INSERT INTO @rtn (
		wType,
		wCounterType,
		wCurrCode,
		wCurrCName,
		wChipCode,
		wChipCName,
		wRolling,
		wRollingCurrAmt,
		wRollingHKD
		)
	SELECT 'Chip', 
		wCounter,
		ertd.wCurrCode,
		ertd.wCurrCName,
		ertd.wChipCode,
		ertd.wChipCName,
		SUM(isnull(ertd.wRolling, 0)) AS wRolling,
		SUM(isnull((ertd.wRollingCurrAmt), 0)) AS wRollingCurrAmt,
		SUM(isnull(ertd.wRollingHKD, 0)) AS wRollingHKD
	FROM cteRollingAmtDtl ertd
	GROUP BY wCounter,
		ertd.wCurrCode,
		ertd.wCurrCName,
		ertd.wChipCode,
		ertd.wChipCName
	
	/* Group by curr code */	
	;
	SELECT * FROM @rtn
	/*
	WITH cteRollingAmtTotal
	AS (
		SELECT (CASE WHEN ISNULL(ert.wShowType, '') IN ('', 'BX') THEN 'A' WHEN ISNULL(ert.wShowType, '') IN ('B') THEN 'B' ELSE '' END) AS wCounter,
			ISNULL(ert.wShowType, '') AS wShowType,
			ert.wCurrCode,
			mcc.wCName AS wCurrCName,
			SUM(isnull(ertd.wRolling, 0)) AS wRolling,
			SUM(isnull((ertd.wRolling), 0) * ertd.wFxRateChip) AS wRollingCurrAmt,
			SUM(isnull(ertd.wRollingHKD, 0)) AS wRollingHKD
		FROM dbo.eRollTran ert
		LEFT JOIN dbo.eRollTranDtl ertd
			ON ert.wTranNo = ertd.wTranNo
		LEFT JOIN dbo.mCompany mcom
			ON ertd.wCompNo = mcom.wCompNo
		LEFT JOIN dbo.mCurrency mcc
			ON mcc.wCurrCode = ertd.wCurrCode
		WHERE ert.wAgentCodeIn = @pAgentCodeIn
			AND ertd.wYear = @sYear
			AND ertd.wMonth = @sMonth
			AND (
				mcom.wLocationGrp = @pLocationGrp
				OR @pLocationGrp = ''
				)
			AND (
				ertd.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
		GROUP BY ISNULL(ert.wShowType, ''),
			ert.wCurrCode,
			mcc.wCName
		)
	--SELECT * FROM cteRollingAmtTotal
		
	INSERT INTO @rtn (
		wType,
		wCounterType,
		wCurrCode,
		wCurrCName,
		wChipCode,
		wChipCName,
		wRolling,
		wRollingCurrAmt,
		wRollingHKD
		)
	SELECT 'Curr', 
		wCounter,
		ertd.wCurrCode,
		ertd.wCurrCName,
		'',
		'',
		SUM(isnull(ertd.wRolling, 0)) AS wRolling,
		SUM(isnull((ertd.wRollingCurrAmt), 0)) AS wRollingCurrAmt,
		SUM(isnull(ertd.wRollingHKD, 0)) AS wRollingHKD
	FROM cteRollingAmtTotal ertd
	GROUP BY wCounter,
		ertd.wCurrCode,
		ertd.wCurrCName
    --SELECT * FROM @rtn

	/* Group by Counter */
	INSERT INTO @rtn (
		wType,
		wCounterType,
		wRollingHKD
		)
	SELECT 
		'Counter',
		wCounterType,
		SUM(wRollingHKD)
	FROM @rtn r
	WHERE r.wType = 'Curr'
	GROUP BY r.wCounterType

	---------------------------------------------------------------------------------------------
	SELECT ROW_NUMBER() OVER (
			ORDER BY wType, wCounterType,
				r.wCurrCode
			) AS RowID,
		wType,
		wCounterType,
		wCurrCode,
		wCurrCName,
		wChipCode,
		wChipCName,
		wRolling,
		wRollingCurrAmt,
		wRollingHKD
	FROM @rtn r
	*/
END