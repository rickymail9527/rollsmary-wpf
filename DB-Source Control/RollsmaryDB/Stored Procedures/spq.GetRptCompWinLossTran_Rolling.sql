SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*賭場上下數報表*/
CREATE PROCEDURE [spq].[GetRptCompWinLossTran_Rolling] (
	@pCompNo INT = 0,
	@pLocation VARCHAR(50) = '',
	@pYearMth varchar(6) = '',
	@pCurrCode varchar(3) = 'HKD'
	)
AS
BEGIN
	SET NOCOUNT ON;

	--dbml
	/*
	DECLARE @sRtnLst TABLE
    (
			wDate Date,
			wCompNo int,
			wType VARCHAR(10),
			wCounterType VARCHAR(1),
			wCurrCode VARCHAR(3),
			wCurrCName NVARCHAR(10),
			wChipCode VARCHAR(10),
			wChipCName NVARCHAR(10),
			wRolling NUMERIC(18, 4),
			wRollingCurrAmt NUMERIC(18, 4),
			wRollingHKD NUMERIC(18, 4),
			wRollingToCurrAmt NUMERIC(18, 4)
   );
	SELECT * from @sRtnLst; return --*/

		CREATE TABLE #tmpRolling(
			wDate Date,
			wCompNo int,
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

		--DECLARE @stmpRolling TABLE(
		--	wDate Date,
		--	wCompNo int,
		--	wType VARCHAR(10),
		--	wCounterType VARCHAR(1),
		--	wCurrCode VARCHAR(3),
		--	wCurrCName NVARCHAR(10),
		--	wChipCode VARCHAR(10),
		--	wChipCName NVARCHAR(10),
		--	wRolling NUMERIC(18, 4),
		--	wRollingCurrAmt NUMERIC(18, 4),
		--	wRollingHKD NUMERIC(18, 4)
		--	)

		--SELECT *, wRolling AS wRollingToCurrAmt FROM @stmpRolling tr
		--RETURN; 

		DECLARE @sYear VARCHAR(4)
		DECLARE @sMonth VARCHAR(2)

		SET @sYear = SUBSTRING(@pYearMth, 1, 4)
		SET @sMonth = SUBSTRING(@pYearMth, 5, 2)

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchMthEndFxRate VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eMthEndFxRate';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchMthEndFxRate OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

		/* Group by chip code */

		;WITH cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wShowType, wCurrCode, wChipCode from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wShowType, wCurrCode, wChipCode from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wCompNo, wDate, wRolling, wRollingHKD, wFxRateChip, wCurrCode, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wCompNo, wDate, wRolling, wRollingHKD, wFxRateChip, wCurrCode, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		), cteRollingAmtDtl
		AS (
			SELECT ertd.wDate, ert.wCompNo, (CASE WHEN ISNULL(ert.wShowType, '') IN ('', 'BX', 'E') THEN 'A' WHEN ISNULL(ert.wShowType, '') IN ('B','BG', 'BE') THEN 'B' ELSE '' END) AS wCounter,
				ISNULL(ert.wShowType, '') AS wShowType,
				ert.wCurrCode,
				mcc.wCName AS wCurrCName,
				ert.wChipCode,
				mc.wCName AS wChipCName,
				SUM(isnull(ertd.wRolling, 0)) AS wRolling,
				SUM(isnull((ertd.wRolling), 0) * ertd.wFxRateChip) AS wRollingCurrAmt,
				SUM(isnull(ertd.wRollingHKD, 0)) AS wRollingHKD
			FROM cteAllRollTran ert
			LEFT JOIN cteAllRollTranDtl ertd
				ON ert.wTranNo = ertd.wTranNo
			LEFT JOIN dbo.mCompany mcom
				ON ertd.wCompNo = mcom.wCompNo
			LEFT JOIN dbo.mChip mc
				ON ertd.wCompNo = mc.wCompNo
					AND ert.wChipCode = mc.wChipCode
					AND mc.wStatus = 'A'
			LEFT JOIN dbo.mCurrency mcc
				ON mcc.wCurrCode = ertd.wCurrCode
			WHERE ertd.wYear = @sYear
				AND ertd.wMonth = @sMonth
				AND (
					mcom.wLocation = @pLocation
					OR @pLocation = ''
					)
				AND (
					ertd.wCompNo = @pCompNo
					OR @pCompNo = 0
					)
			GROUP BY 
				ertd.wDate,
				ert.wCompNo,
				ISNULL(ert.wShowType, ''),
				ert.wCurrCode,
				ert.wChipCode,
				mc.wCName,
				mcc.wCName
			)
		INSERT INTO #tmpRolling (
			wDate,
			wCompNo,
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
		SELECT 
			ertd.wDate,
			ertd.wCompNo,
			'Chip', 
			ertd.wCounter,
			ertd.wCurrCode,
			ertd.wCurrCName,
			ertd.wChipCode,
			ertd.wChipCName,
			SUM(isnull(ertd.wRolling, 0)) AS wRolling,
			SUM(isnull((ertd.wRollingCurrAmt), 0)) AS wRollingCurrAmt,
			SUM(isnull(ertd.wRollingHKD, 0)) AS wRollingHKD
		FROM cteRollingAmtDtl ertd
		GROUP BY 
			ertd.wDate,
			ertd.wCompNo,
			ertd.wCounter,
			ertd.wCurrCode,
			ertd.wCurrCName,
			ertd.wChipCode,
			ertd.wChipCName

	     ;WITH cteAllMthEndFxRate AS 
		(
			SELECT emefr.wFxRate, emefr.wCurrCode, emefr.wToCurrCode, emefr.wYearMth FROM dbo.eMthEndFxRate AS emefr
			UNION ALL
			SELECT vmefr.wFxRate, vmefr.wCurrCode, vmefr.wToCurrCode, vmefr.wYearMth FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArchMthEndFxRate = 'Y'
		)
		SELECT tr.wDate, tr.wCompNo, tr.wCounterType, tr.wCurrCode, tr.wCurrCName, tr.wChipCode, tr.wChipCName, tr.wRolling, tr.wRollingCurrAmt, tr.wRollingHKD, tr.wRollingCurrAmt * ISNULL(emefr.wFxRate, 1) AS wRollingToCurrAmt
		FROM #tmpRolling tr
		LEFT JOIN cteAllMthEndFxRate emefr ON emefr.wCurrCode = tr.wCurrCode AND emefr.wToCurrCode = @pCurrCode AND emefr.wYearMth = @pYearMth


		IF OBJECT_ID('tempdb..#tmpRolling') IS NOT NULL
		DROP TABLE #tmpRolling
END
GO
