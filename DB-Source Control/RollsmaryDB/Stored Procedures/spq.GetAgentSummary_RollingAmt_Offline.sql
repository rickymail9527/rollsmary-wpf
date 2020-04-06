SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_RollingAmt_Offline] (
	/*
		exec spqGetAgentSummary_RollingAmt '1000010180', '201410', 0, ''
		exec spqGetAgentSummary_RollingAmt '1000010180', '201410', 0, 'mac01'
		exec spqGetAgentSummary_RollingAmt '1000010180', '201410', 10, 'mac01'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6),
	@pCompNo INT,
	@pLocationGrp VARCHAR(15),
	@pPlayMethod VARCHAR(15),
	@pShowSubLevel	VARCHAR(1)	= 'N'	-- 單一:N,  B包下線: Y	-- OP#17347 [查數易]轉碼概況加入包下線選項20180322 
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

	/*for demo
	SELECT * FROM @rtn RETURN;
	*/

	--OP#17347 [查數易]轉碼概況加入包下線選項20180322 
	CREATE TABLE #sAgentCodeIn (
		wAgentCodeIn	VARCHAR(14),
		wEffectYearMth	VARCHAR(6),
		wExpireYearMth	VARCHAR(6)
	)

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SET @sYear = LEFT(@pYearMth,4)
	SET @sMonth = RIGHT(@pYearMth,2)
	SET @pShowSubLevel = ISNULL(@pShowSubLevel,'N')

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);


	SET @sTable = 'eRollTran';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;

	-- OP#17347 [查數易]轉碼概況加入包下線選項20180322 
	IF	ISNULL(@pShowSubLevel,'N') = 'Y' BEGIN
		
		INSERT INTO #sAgentCodeIn
		        ( wAgentCodeIn,wEffectYearMth,wExpireYearMth)
		SELECT wAgentCodeIn ,mal.wEffectYearMth,mal.wExpireYearMth
		FROM RollsMary.dbo.mAgentLevel mal
		WHERE  
			mal.wLvlAgentCodeIn = @pAgentCodeIn
		GROUP BY mal.wAgentCodeIn,mal.wEffectYearMth,mal.wExpireYearMth

	END
	ELSE BEGIN
		INSERT INTO #sAgentCodeIn
		        ( wAgentCodeIn,wEffectYearMth,wExpireYearMth )
		SELECT wAgentCodeIn ,mal.wEffectYearMth,mal.wExpireYearMth
		FROM RollsMary.dbo.mAgentLevel AS mal
		WHERE  mal.wAgentCodeIn = @pAgentCodeIn
		GROUP BY mal.wAgentCodeIn,mal.wEffectYearMth,mal.wExpireYearMth
	END


	/* Group by chip code */
	;
	;With cteAllWriteRollTran AS
	(
		Select RowID, wShowType, wCurrCode, wChipCode, wTranNo, wAgentCodeIn, wTelbSessionID from RollsMary_Offline.arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wShowType, wCurrCode, wChipCode, wTranNo, wAgentCodeIn, wTelbSessionID from RollsMary_Offline.dbo.eRollTran WITH (nolock)
	), cteAllReadRollTran AS
	(
		Select vrt.RowID, vrt.wShowType, vrt.wCurrCode, vrt.wChipCode, vrt.wTranNo, vrt.wAgentCodeIn, vrt.wTelbSessionID from RollsMary.arch.vwRollTran vrt WITH (nolock) 
    LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo    
    WHERE wrt.wTranNo IS NULL
    AND @sUseArcheRollTran = 'Y'
		UNION ALL
		Select ert.RowID, ert.wShowType, ert.wCurrCode, ert.wChipCode, ert.wTranNo, ert.wAgentCodeIn, ert.wTelbSessionID from RollsMary.dbo.eRollTran ert WITH (nolock)
    LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo    
    WHERE wrt.wTranNo IS NULL    
	), cteAllRollTran AS
	(
		Select RowID, wShowType, wCurrCode, wChipCode, wTranNo, wAgentCodeIn, wTelbSessionID from cteAllWriteRollTran
		UNION ALL
		Select RowID, wShowType, wCurrCode, wChipCode, wTranNo, wAgentCodeIn, wTelbSessionID from cteAllReadRollTran
	), cteAllRollTranDtl AS
	(
		Select RowID, wRolling, wRollingHKD, wFxRateChip, wTranNo, wCompNo, wCageCodeIn, wCurrCode, wYear, wMonth from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wRolling, wRollingHKD, wFxRateChip, wTranNo, wCompNo, wCageCodeIn, wCurrCode, wYear, wMonth from RollsMary.dbo.eRollTranDtl WITH (nolock)
    UNION ALL
    Select RowID, wRolling, wRollingHKD, wFxRateChip, wTranNo, wCompNo, wCageCodeIn, wCurrCode, wYear, wMonth from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wRolling, wRollingHKD, wFxRateChip, wTranNo, wCompNo, wCageCodeIn, wCurrCode, wYear, wMonth from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)
	),
	cteRollingAmtDtl
	AS (
		SELECT (CASE WHEN ISNULL(ert.wShowType, '') IN ('', 'BX', 'E') THEN 'A' WHEN ISNULL(ert.wShowType, '') IN ('B','BG', 'BE') THEN 'B' ELSE '' END) AS wCounter,
			ISNULL(ert.wShowType, '') AS wShowType,
			ert.wCurrCode,
			mcc.wCName AS wCurrCName,
			ert.wChipCode,
			mc.wCName AS wChipCName,
			SUM(isnull(ertd.wRolling, 0)) AS wRolling,
			SUM(isnull((ertd.wRolling), 0) * ertd.wFxRateChip) AS wRollingCurrAmt,
			SUM(isnull(ertd.wRollingHKD, 0)) AS wRollingHKD
		FROM cteAllRollTran ert WITH (nolock)
		LEFT JOIN cteAllRollTranDtl ertd WITH (nolock)
			ON ert.wTranNo = ertd.wTranNo
		LEFT JOIN RollsMary.dbo.mCompany mcom
			ON ertd.wCompNo = mcom.wCompNo
		LEFT JOIN RollsMary.dbo.mChip mc
			ON ertd.wCompNo = mc.wCompNo
				AND mc.wCageCodeIn = ertd.wCageCodeIn
				AND ert.wChipCode = mc.wChipCode
				AND mc.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.mCurrency mcc
			ON mcc.wCurrCode = ertd.wCurrCode
		INNER JOIN #sAgentCodeIn mal		--OP#17347 [查數易]轉碼概況加入包下線選項20180322 	
			ON mal.wAgentCodeIn = ert.wAgentCodeIn     
				AND (mal.wEffectYearMth <= (ertd.wYear+ertd.wMonth) AND 
					(((ertd.wYear+ertd.wMonth) <= mal.wExpireYearMth)  OR mal.wExpireYearMth = ''))
		WHERE -- ert.wAgentCodeIn = @pAgentCodeIn  AND	--OP#17347 [查數易]轉碼概況加入包下線選項20180322 	
			 ertd.wYear = @sYear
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
GO
