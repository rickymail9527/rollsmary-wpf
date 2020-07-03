SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetCounterRollInfoV2] (
	@pCompNo INT,
	@pCageCodeIn varchar(14),
	@pDate DATETIME,
	@pShift VARCHAR(2),
	@pLineGrp NVARCHAR(10),
	@pGroupByCardCode AS VARCHAR(1), -- Whether group by card code (Y) or not (N)
	@pChipCode varchar(10),
	@pShowType VARCHAR(3) = '' -- ''=正常, B=B數
	/*
		exec dbo.spqGetCounterRollInfoV2 36, '3600000001', '2015-08-10', '1', '', 'Y', 'PHPA', ''
	*/
	)
AS
-------------------------------------------------------------------------------------------------
DECLARE @sYearMth varchar(6)

-------------------------------------------------------------------------------------------------
SELECT @sYearMth = wYear + wMonth
FROM mSettlePeriod
WHERE wCompNo = @pCompNo
	AND @pDate BETWEEN wStartDate AND wEndDate

IF @pGroupByCardCode = N'Y'
BEGIN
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
		ag.wAgentCodeIn AS rAgentCodeIn,
		ag.wAgentCode AS rAgentCode,
		ag.wAgentCode_Display AS rAgentCode_Display,
		ag.wCName AS rCName,
		ag.wEName AS rEName,
		ag.wSort1 AS rSort1,
		ag.wSort2 AS rSort2,
		ag.wSort3 AS rSort3,
		ag.wLineGrp AS rLineGrp,
		RollDtl.rCardCode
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
		FROM dbo.eRollTran AS a
		INNER JOIN dbo.eRollTranDtl AS b
			ON a.wTranNo = b.wTranNo
				AND a.wCompNo = b.wCompNo
		WHERE b.wDate = @pDate
			AND b.wShift = @pShift
			AND b.wCageCodeIn = @pCageCodeIn
			--AND (b.wCurrCode = @pCurrCode OR @pCurrCode = '')
			--AND ((CASE WHEN cm.wCompNo is null THEN a.wCurrCode ELSE cm.wMapCurrCode END) = @pCurrCode OR @pCurrCode = '')
			AND (
				a.wChipCode = @pChipCode
				OR @pChipCode = ''
				)
			--AND ISNULL(a.wShowType,'') in ('','BX')
			AND (
				(
					ISNULL(a.wShowType, '') IN ('', 'BX', 'E')
					AND @pShowType = ''
					)
				OR (
					@pShowType <> ''
					AND ISNULL(a.wShowType, '') = @pShowType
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
		ag.wAgentCodeIn AS rAgentCodeIn,
		ag.wAgentCode AS rAgentCode,
		ag.wAgentCode_Display AS rAgentCode_Display,
		ag.wCName AS rCName,
		ag.wEName AS rEName,
		ag.wSort1 AS rSort1,
		ag.wSort2 AS rSort2,
		ag.wSort3 AS rSort3,
		ag.wLineGrp AS rLineGrp,
		'' AS rCardCode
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
				) AS rMthBal
		FROM dbo.eRollTran AS a
		INNER JOIN dbo.eRollTranDtl AS b
			ON a.wTranNo = b.wTranNo
				AND a.wCompNo = b.wCompNo
		WHERE b.wDate = @pDate
			AND b.wShift = @pShift
			AND b.wCageCodeIn = @pCageCodeIn
			--AND (b.wCurrCode = @pCurrCode OR @pCurrCode = '')
			--AND ((CASE WHEN cm.wCompNo is null THEN a.wCurrCode ELSE cm.wMapCurrCode END) = @pCurrCode OR @pCurrCode = '')
			AND (
				a.wChipCode = @pChipCode
				OR @pChipCode = ''
				)
			--AND ISNULL(a.wShowType,'') in ('','BX')
			AND (
				(
					ISNULL(a.wShowType, '') IN ('', 'BX', 'E')
					AND @pShowType = ''
					)
				OR (
					@pShowType <> ''
					AND ISNULL(a.wShowType, '') = @pShowType
					)
				)
		GROUP BY b.wCompNo,
			b.wCageCodeIn,
			b.wDate,
			b.wShift,
			a.wCounter,
			b.wCurrCode,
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



GO
