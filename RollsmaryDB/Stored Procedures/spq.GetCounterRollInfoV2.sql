SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCounterRollInfoV2] (
/* 櫃數表 & B數櫃數表 --> Get轉碼記錄
	FROM  [dbo].[spqGetCounterRollInfoV2]*/
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pDate				DATETIME,
	@pShift				VARCHAR(1),
	@pLineGrp			NVARCHAR(10),
	@pGroupByCardCode	varchar(1),			-- Whether group by card code (Y) or not (N)
	@pCounterChipCode	VARCHAR(10),
	@pShowType			VARCHAR(3)=''			-- ''=正常, B=B數
	)
AS
BEGIN
	-------------------------------------------------------------------------------------------------
	DECLARE @sYearMth VARCHAR(6)
	DECLARE @sIsGroupCompSet			VARCHAR(1) = ''
	DECLARE @sGroupCount				INT

	SELECT 
		wLocationGrp
		,wChipCode
		,wCurrCode
		,wShowType
		,wCounterChipCode
	INTO #sRollCombo
	FROM mRollCombo
	GROUP BY wLocationGrp
		,wChipCode
		,wCurrCode
		,wShowType
		,wCounterChipCode

	 --FOR DBML
	--SELECT a.RowID,
	--		a.wCompNo AS rCompNo,
	--		a.wCageCodeIn AS rCageCodeIn,
	--		a.wDate AS rDate,
	--		a.wShift AS rShift,
	--		a.wCounter AS rCounter,
	--		a.wCurrCode AS rCurrCode,
	--		b.wRolling AS rSumRollTot,
	--		b.wRollDateTime AS rLastRollTime,
	--		b.wRolling AS rLastRollAmt,
	--		b.wMthBal AS rMthBal,
	--		a.wCardCode AS rCardCode,
	--		ag.wAgentCodeIn AS rAgentCodeIn,
	--		ag.wAgentCode AS rAgentCode,
	--		ag.wAgentCode_Display AS rAgentCode_Display,
	--		ag.wCName AS rCName,
	--		ag.wEName AS rEName,
	--		ag.wSort1 AS rSort1,
	--		ag.wSort2 AS rSort2,
	--		ag.wSort3 AS rSort3,
	--		ag.wLineGrp AS rLineGrp
	--FROM dbo.eRollTran AS a
	--INNER JOIN dbo.eRollTranDtl AS b ON a.wTranNo = b.wTranNo AND a.wCompNo = b.wCompNo
	--INNER JOIN mAgent ag ON a.wAgentCodeIn = ag.wAgentCodeIn
	--WHERE 1 = 2

	--RETURN
	--------------------------------------------------------------------------------------------------------------------------------

	SELECT @sYearMth = wYear + wMonth
	FROM mSettlePeriod
	WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn
		AND @pDate BETWEEN wStartDate AND wEndDate

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))

	CREATE TABLE #TmpGroupCompSet (
		wCompNo				INT,
		wCounterChipCode	VARCHAR(10)
	)

	-- OP#17948 華克/仁川/悉尼/墨爾本AB數入同一個櫃數表
	-- 用Setting Table去Check, 之後加係table就可以, Set CompNo, 如果有指定ChipCode就入埋, 空白就全個Comp都去晒A櫃	

	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  31, ''				-- 墨爾本皇冠
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  35, ''				-- 韓國華克
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  42, ''				-- 韓國仁川
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  52, 'HKDCNYT'		-- 柬埔寨櫃數表電AB數合併，B數櫃不會出電B
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  53, ''				-- 悉尼星城

	SELECT @sGroupCount = COUNT(*) FROM #TmpGroupCompSet tgcs
	WHERE 
		tgcs.wCompNo = @pCompNo
		AND (tgcs.wCounterChipCode = @pCounterChipCode 
			OR tgcs.wCounterChipCode = '')

	-- @sIsGroupCompSet 空白就係分開AB數, 'Y' 就只入A數櫃
	IF (@sGroupCount > 0)
		SET @sIsGroupCompSet = 'Y'

	IF @pGroupByCardCode = N'Y'
	BEGIN
		 ;WITH cteAllRollTran AS
		 (
			  Select RowID, wAgentCodeIn, wCompNo, wCardCode, wChipCode, wCurrCode, wTranNo, wShowType, wCounter from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
			  UNION ALL
			  Select RowID, wAgentCodeIn, wCompNo, wCardCode, wChipCode, wCurrCode, wTranNo, wShowType, wCounter from dbo.eRollTran WITH (nolock)
		 ), cteAllRollTranDtl AS
		 (
			 Select RowID, wAgentCodeIn, wRolling, wCurrCode, wRollDateTime, wTranNo, wCompNo, wDate, wShift, wCageCodeIn
			 from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
			 UNION ALL
			 Select RowID, wAgentCodeIn, wRolling, wCurrCode, wRollDateTime, wTranNo, wCompNo, wDate, wShift, wCageCodeIn
			 from dbo.eRollTranDtl WITH (nolock)
		 )
		SELECT RollDtl.RowID,
			RollDtl.rCompNo,
			RollDtl.rCageCodeIn,
			RollDtl.rDate,
			RollDtl.rShift,
			RollDtl.rCounter,
			RollDtl.rCurrCode,
			RollDtl.rSumRollTot,
			RollDtl.rLastRollTime,
			RollDtl.rLastRollAmt,
			RollDtl.rMthBal,
			RollDtl.rCardCode,
			ag.wAgentCodeIn AS rAgentCodeIn,
			ag.wAgentCode AS rAgentCode,
			ag.wAgentCode_Display AS rAgentCode_Display,
			ag.wCName AS rCName,
			ag.wEName AS rEName,
			ag.wSort1 AS rSort1,
			ag.wSort2 AS rSort2,
			ag.wSort3 AS rSort3,
			ag.wLineGrp AS rLineGrp
		FROM (
			SELECT TOP 100 MAX(b.RowID) AS RowID,
				a.wAgentCodeIn AS wAgentCodeIn,
				b.wCompNo AS rCompNo,
				b.wCageCodeIn AS rCageCodeIn,
				b.wDate AS rDate,
				b.wShift AS rShift,
				a.wCounter AS rCounter,
				b.wCurrCode AS rCurrCode,
				SUM(b.wRolling) AS rSumRollTot,
				MAX(b.wRollDateTime) AS rLastRollTime,
				(
					SELECT wRolling
					FROM dbo.eRollTranDtl
					WHERE (RowID = MAX(b.RowID))
					) AS rLastRollAmt,
				(
					SELECT wMthBal
					FROM dbo.eRollTranDtl AS eRollTranDtl_1
					WHERE (RowID = MAX(b.RowID))
					) AS rMthBal,
				a.wCardCode AS rCardCode
			FROM cteAllRollTran AS a
			INNER JOIN cteAllRollTranDtl AS b ON a.wTranNo = b.wTranNo AND a.wCompNo = b.wCompNo 
			INNER JOIN dbo.mCompany mcamp ON a.wCompNo = mcamp.wCompNo
			INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = a.wChipCode AND rc.wCurrCode = a.wCurrCode AND rc.wShowType = ISNULL(a.wShowType,'')
			WHERE b.wDate = @pDate
				AND b.wShift = @pShift
				AND b.wCageCodeIn = @pCageCodeIn
				AND	(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				AND (
					((
						ISNULL(a.wShowType, '') IN ('', 'E')
						AND @pShowType = ''
						AND @sIsGroupCompSet = ''
						) OR 
						(@sIsGroupCompSet = 'Y'
							AND @pShowType = ''))
					OR (
						@pShowType <> ''
						AND (ISNULL(a.wShowType, '') = @pShowType OR ISNULL(a.wShowType, '') in ('BX','BG','BE'))
						AND @sIsGroupCompSet = ''
						)					
					)
			GROUP BY b.wCompNo,
				b.wCageCodeIn,
				b.wDate,
				b.wShift,
				a.wCounter,
				b.wCurrCode,
				a.wCardCode,
				a.wAgentCodeIn
			) AS RollDtl
		INNER JOIN dbo.mAgent AS ag
			ON RollDtl.wAgentCodeIn = ag.wAgentCodeIn
		WHERE (
				(
					@pLineGrp = ''
					AND ag.wAgentCodeIn NOT IN (
						SELECT rAgentCodeIn
						FROM dbo.fnCounterExcludeLineGrp_Ym(@pCompNo, @pCageCodeIn, @sYearMth)
						)
					)
				OR (ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp)
				)
	END
	ELSE
	BEGIN
		 ;WITH cteAllRollTran AS
		 (
			  Select RowID, wAgentCodeIn, wCompNo, wCardCode, wChipCode, wCurrCode, wTranNo, wShowType, wCounter from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
			  UNION ALL
			  Select RowID, wAgentCodeIn, wCompNo, wCardCode, wChipCode, wCurrCode, wTranNo, wShowType, wCounter from dbo.eRollTran WITH (nolock)
		 ), cteAllRollTranDtl AS
		 (
			 Select RowID, wAgentCodeIn, wRolling, wCurrCode, wRollDateTime, wTranNo, wCompNo, wDate, wShift, wCageCodeIn
			 from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
			 UNION ALL
			 Select RowID, wAgentCodeIn, wRolling, wCurrCode, wRollDateTime, wTranNo, wCompNo, wDate, wShift, wCageCodeIn
			 from dbo.eRollTranDtl WITH (nolock)
		 )
		SELECT RollDtl.RowID,
			RollDtl.rCompNo,
			RollDtl.rCageCodeIn,
			RollDtl.rDate,
			RollDtl.rShift,
			RollDtl.rCounter,
			RollDtl.rCurrCode,
			RollDtl.rSumRollTot,
			RollDtl.rLastRollTime,
			RollDtl.rLastRollAmt,
			RollDtl.rMthBal,
			RollDtl.rCardCode,
			ag.wAgentCodeIn AS rAgentCodeIn,
			ag.wAgentCode AS rAgentCode,
			ag.wAgentCode_Display AS rAgentCode_Display,
			ag.wCName AS rCName,
			ag.wEName AS rEName,
			ag.wSort1 AS rSort1,
			ag.wSort2 AS rSort2,
			ag.wSort3 AS rSort3,
			ag.wLineGrp AS rLineGrp
		FROM (
			SELECT TOP 100 MAX(b.RowID) AS RowID,
				a.wAgentCodeIn AS wAgentCodeIn,
				b.wCompNo AS rCompNo,
				b.wCageCodeIn AS rCageCodeIn,
				b.wDate AS rDate,
				b.wShift AS rShift,
				a.wCounter AS rCounter,
				b.wCurrCode AS rCurrCode,
				SUM(b.wRolling) AS rSumRollTot,
				MAX(b.wRollDateTime) AS rLastRollTime,
				(
					SELECT wRolling
					FROM dbo.eRollTranDtl
					WHERE (RowID = MAX(b.RowID))
					) AS rLastRollAmt,
				(
					SELECT wMthBal
					FROM dbo.eRollTranDtl AS eRollTranDtl_1
					WHERE (RowID = MAX(b.RowID))
					) AS rMthBal,
					a.wCardCode AS rCardCode
			FROM cteAllRollTran AS a
			INNER JOIN cteAllRollTranDtl AS b ON a.wTranNo = b.wTranNo AND a.wCompNo = b.wCompNo
			INNER JOIN dbo.mCompany mcamp ON a.wCompNo = mcamp.wCompNo
			INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = a.wChipCode AND rc.wCurrCode = a.wCurrCode AND rc.wShowType = ISNULL(a.wShowType,'')
			WHERE b.wDate = @pDate
				AND b.wShift = @pShift
				AND b.wCageCodeIn = @pCageCodeIn
				AND	(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				AND (
					((
						ISNULL(a.wShowType, '') IN ('', 'E')
						AND @pShowType = ''
						AND @sIsGroupCompSet = ''
						) OR 
						(@sIsGroupCompSet = 'Y'
							AND @pShowType = ''))
					OR (
						@pShowType <> ''
						AND (ISNULL(a.wShowType, '') = @pShowType OR ISNULL(a.wShowType, '') in ('BX','BG','BE'))
						AND @sIsGroupCompSet = ''
						)					
					)
			GROUP BY b.wCompNo,
				b.wCageCodeIn,
				b.wDate,
				b.wShift,
				a.wCounter,
				b.wCurrCode,
				a.wCardCode,
				a.wAgentCodeIn
			) AS RollDtl
		INNER JOIN dbo.mAgent AS ag
			ON RollDtl.wAgentCodeIn = ag.wAgentCodeIn
		WHERE (
				(
					@pLineGrp = ''
					AND ag.wAgentCodeIn NOT IN (
						SELECT rAgentCodeIn
						FROM dbo.fnCounterExcludeLineGrp_Ym(@pCompNo, @pCageCodeIn, @sYearMth)
						)
					)
				OR (ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp)
				)

	END


	IF OBJECT_ID('tempdb..#sRollCombo') IS NOT NULL 
		DROP TABLE #sRollCombo
	IF OBJECT_ID('tempdb..#TmpGroupCompSet') IS NOT NULL 
		DROP TABLE #TmpGroupCompSet
END
GO
