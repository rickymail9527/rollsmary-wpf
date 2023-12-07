SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCheckMthEndCommBal_Step02]
(
	/*		
		-- Preview
		exec util.spzCheckMthEndCommBal 0, '201605', '', 'philip02', 'N', 'Y'
		
		2020-07-30, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2， 去掉wChipCode，wPlayType
	*/
	@pCompNo INT,
	@pYearMth VARCHAR(6),
	@pLineGrp NVARCHAR(10) = '',
	@pLocationGrp varchar(15) = 'philip02',
	@pIsTryRun VARCHAR(1) = 'N',
	@pShowDiff VARCHAR(1) = 'N' -- N / Show all records, Y / Only Show Diff records
)
AS
BEGIN
	SET NOCOUNT OFF;	
    
    CREATE TABLE #sCurrList (
		wCurr varchar(3),
		wCName NVARCHAR(20),
		wEName NVARCHAR(20),
		wFxRate NUMERIC(12, 6) DEFAULT 0,
		wFxRateDivide NUMERIC(12, 6) DEFAULT 0,
		wToCurr VARCHAR(3)
		);

	CREATE TABLE #sDiffCommList (
		wRid INT identity(1, 1) PRIMARY KEY,
		wReportType VARCHAR(30),
		---- For RATE & COMM DIFF
		---- Show 差額有問題之戶口 (Having Rolling but Commission Rate is zero) 
		---- Show Different commission Setting Use of Rolling Existed at this Period	
		wCName NVARCHAR(30),
		wAgentCode_Old NVARCHAR(20),
		wAgentCode NVARCHAR(20),
		wCompNo INT,
		wAgentCodeIn varchar(14),
		wRollTypeCode VARCHAR(10),
		wRollTypeDesc NVARCHAR(10),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurr varchar(3),
		wRolling NUMERIC(22, 4) DEFAULT 0,
		wCommRate NUMERIC(18, 4) DEFAULT 0,
		wDefCommRate NUMERIC(18, 4) DEFAULT 0,
		wComm NUMERIC(18, 4) DEFAULT 0,
		wDefComm NUMERIC(18, 4) DEFAULT 0,
		wCommDiff NUMERIC(18, 4) DEFAULT 0,
		---- For COMP SUMMARY
		---- Compare Month End Commission with Default Commission 
		wCS_CompNo INT,
		WCS_CName NVARCHAR(30),
		wCS_TotRoll NUMERIC(22, 4) DEFAULT 0,
		wCS_TotComm NUMERIC(18, 4) DEFAULT 0,
		wCS_CommExDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_DiffRateComm NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefComm NUMERIC(18, 4) DEFAULT 0,
		wCS_CommDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateC NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateS NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateI NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateCI NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateMI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommC NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommS NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommCI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommMI NUMERIC(18, 4) DEFAULT 0,
		wCS_C_Comm NUMERIC(18, 4) DEFAULT 0,
		wCS_S_Comm NUMERIC(18, 4) DEFAULT 0,
		wCS_I_Comm NUMERIC(18, 4) DEFAULT 0,
		wCS_CI_Comm NUMERIC(18, 4) DEFAULT 0,
		wCS_MI_Comm NUMERIC(18, 4) DEFAULT 0,
		wShowType VARCHAR(3),
		wCustType Char(1)
		);

	CREATE TABLE #sRateCheckList (
		wItem NVARCHAR(50),
		wCompNo INT,
		--wPlayType varchar(10),
		--wChipCode varchar(10),
		wCurr varchar(3),
		wCheckCommRate NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #sAgentRoll (
		wCompNo INT,
		wAgentCodeIn varchar(14),
		wRollTypeCode VARCHAR(10),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurr varchar(3),
		wRolling NUMERIC(22, 4) DEFAULT 0,
		wCommRate NUMERIC(18, 6) DEFAULT 0, -- for BPlay
		wComm NUMERIC(18, 4) DEFAULT 0, -- for BPlay
		wShowType VARCHAR(3),
		wCustType Char(1) ,
		);

	CREATE TABLE #sAgentRoll_Comp (
		wCompNo INT,
		wDrinkGrp INT,
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurr varchar(3),
		wShowType VARCHAR(3),
		wSortSeq INT,
		wRoll_C NUMERIC(22, 4) DEFAULT 0,
		wRoll_S NUMERIC(22, 4) DEFAULT 0,
		wRoll_I NUMERIC(22, 4) DEFAULT 0,
		wRoll_CI NUMERIC(22, 4) DEFAULT 0,
		wRoll_MI NUMERIC(22, 4) DEFAULT 0,
		wCustType Char(1),
		);

	CREATE TABLE #sDefCommRate (
		wCompNo INT,
		--wPlayType varchar(10),
		--wChipCode varchar(10),
		wCurr varchar(3),
		wRollTypeCode VARCHAR(10),
		wDefCommRate NUMERIC(18, 4) DEFAULT 0,
		wDefDrinkRate NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #sDefCommRate_Comp (
		wCompNo INT,
		--wPlayType varchar(10),
		--wChipCode varchar(10),
		wCurr varchar(3),
		wCommRateC NUMERIC(18, 4) DEFAULT 0,
		wCommRateS NUMERIC(18, 4) DEFAULT 0,
		wCommRateI NUMERIC(18, 4) DEFAULT 0,
		wCommRateCI NUMERIC(18, 4) DEFAULT 0,
		wCommRateMI NUMERIC(18, 4) DEFAULT 0,
		wDrinkRateC NUMERIC(18, 4) DEFAULT 0,
		wDrinkRateS NUMERIC(18, 4) DEFAULT 0,
		wDrinkRateI NUMERIC(18, 4) DEFAULT 0,
		wDrinkRateCI NUMERIC(18, 4) DEFAULT 0,
		wDrinkRateMI NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #sAgentCommRate (
		wCompNo INT,
		wAgentCodeIn varchar(14),
		wRollTypeCode VARCHAR(10),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurr varchar(3),
		wShowType VARCHAR(3),
		wRolling NUMERIC(22, 4) DEFAULT 0,
		wCommRate NUMERIC(18, 4) DEFAULT 0,
		wDrinkRate NUMERIC(18, 4) DEFAULT 0,
		wComm NUMERIC(18, 4) DEFAULT 0,
		wDrink NUMERIC(18, 4) DEFAULT 0,
		wCustType Char(1),
		);

	CREATE TABLE #sSettleTranDtl (
		[RowID] [bigint] PRIMARY KEY,
		[wCompNo] [int],
		[wCageCodeIn] [varchar](14),
		[wSettleTranNo] [varchar](14),
		[wYearMth] [varchar](6),
		[wDate] [date],
		[wCurDateTime] DATETIME2(7),
		[wShift] [varchar](1),
		[wSettleType] [varchar](1),
		[wSettleCompNo] [int],
		[wAgentCodeIn] [varchar](14),
		[wDnAgentCodeIn] [varchar](14),
		[wCurrCode] [varchar](3),
		[wCurrCodeLocal] [varchar](3),
		[wFxRateCurrToLocal] [numeric](12, 6),
		[wFxRateDivideCurrToLocal] [numeric](12, 6),
		[wC_Roll] [numeric](18, 4),
		[wC_CommRate] [numeric](18, 6),
		[wC_DrinkRate] [numeric](18, 6),
		[wC_Comm] [numeric](18, 4),
		[wC_Drink] [numeric](18, 4),
		[wS_Roll] [numeric](18, 4),
		[wS_CommRate] [numeric](18, 6),
		[wS_DrinkRate] [numeric](18, 6),
		[wS_Comm] [numeric](18, 4),
		[wS_Drink] [numeric](18, 4),
		[wI_Roll] [numeric](18, 4),
		[wI_CommRate] [numeric](18, 6),
		[wI_DrinkRate] [numeric](18, 6),
		[wI_Comm] [numeric](18, 4),
		[wI_Drink] [numeric](18, 4),
		[wCI_CommRate] [numeric](18, 6),
		[wCI_DrinkRate] [numeric](18, 6),
		[wCI_Roll] [numeric](18, 4),
		[wCI_Comm] [numeric](18, 4),
		[wCI_Drink] [numeric](18, 4),
		[wMI_CommRate] [numeric](18, 6),
		[wMI_DrinkRate] [numeric](18, 6),
		[wMI_Roll] [numeric](18, 4),
		[wMI_Comm] [numeric](18, 4),
		[wMI_Drink] [numeric](18, 4),
		[wBFDrink] [numeric](18, 4),
		[wBFDrinkDeduct] [numeric](18, 4),
		[wBFExp] [numeric](18, 4),
		[wBFExpDeduct] [numeric](18, 4),
		[wPenalty] [numeric](18, 4),
		[wPenaltyDeduct] [numeric](18, 4),
		[wCurTotComm] [numeric](18, 4),
		[wCurTotDrink] [numeric](18, 4),
		[wCurTotExp] [numeric](18, 4),
		[wDrinkToNextMonth] [numeric](18, 4),
		[wDrinkToCash] [numeric](18, 4),
		[wDrinkRemain] [numeric](18, 4),
		[wExpRemain] [numeric](18, 4),
		[wCommission] [numeric](18, 4),
		[wCommissionCutoff] [numeric](18, 4),
		[wTranType] [varchar](3),
		[wStatus] [varchar](2),
		[wUpdBy] [bigint],
		[wUpdDt] datetime2(7),
		[wCurTotExp_Card] [numeric](18, 4),
		[wDrinkGrp] [int],
		[wSettleLevel] [int],
		[wSettleLineGrp] [nvarchar](10),
		[wBonusType] [varchar](10),
		[wCondition] [varchar](5),
		[wCurTotDrinkRemain] [numeric](18, 4),
		[wDrinkToCashRate] [numeric](18, 4),
		[wLocationGrp] [varchar](15),
		[wCurTotExp_Org] [numeric](18, 4),
		[wCurTotExp_CardOrg] [numeric](18, 4),
		[wCurTotExpFxRate] [numeric](18, 4),
		[wGlobalPointUse_InHKD] [numeric](18, 4),
		[wGlobalPointUse_InForeignCurr] [numeric](18, 4),
		[wGlobalPointFxRateToLocal] [numeric](18, 4),
		[wFxRateCurrToHKD] [numeric](18, 4),
		[wFxRateDivideCurrToHKD] [numeric](18, 4),
		[wCommissionCutoffHKD] [numeric](18, 4),
		[wPlayType] [varchar](10),
		[wChipCode] [varchar](10),
		[wShowType] [varchar](3),
		[wCustType] [char](1),
		
		)

	 Create table #sExcludeRollingCurr
    (	
		wCompNo INT,
        wCurrCode VARCHAR(3) 
    );

	-----------------------------------------------------------------------------------	
	DECLARE @sYear VARCHAR(4),
			@sMonth VARCHAR(2),
			@sBase INT,
			@sDefaultMainCompNo INT,
			@pRateCheckList NVARCHAR(MAX) = ''

	SET @sBase = 10000;
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	SET @sYear = LEFT(@pYearMth, 4);
	SET @sMonth = RIGHT(@pYearMth, 2);

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleItemSet VARCHAR(1),
				@sUseArchSettleTran_TryRun VARCHAR(1),
				@sUseArchSettleTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eSettleItemSetV2';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleItemSet OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTran_TryRun';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	---- IF 卡卡灣, exclude all PHP Rolling
	IF (@pLocationGrp = 'philip02')
	BEGIN
		Insert into #sExcludeRollingCurr (wCompNo,wCurrCode)
			Select 30,'PHP'
	END

	;WITH cteAllSettleItemSet AS (
			 SELECT RowID, wLineGrp, wEffectYearMth, wExpireYearMth, wCurrCode, wCommRate01, wCommRate02,--, wChipCode, wPlayType
			 wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02,
			 wCompNo, wType, wRollTypeCode FROM dbo.eSettleItemSetV2 AS esis
			 UNION ALL
			 SELECT RowID, wLineGrp, wEffectYearMth, wExpireYearMth, wCurrCode, wCommRate01, wCommRate02,--, wChipCode, wPlayType
			 wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02,
			 wCompNo, wType, wRollTypeCode FROM arch.vwSettleItemSetV2 AS vsis
		), vwTemp
		AS(
		SELECT  s.RowID,  c.wLocationGrp, s.wLineGrp, c.wDrinkGrp, c.wCName as wCompCName, c.wShortName as wCompShortName, s.wEffectYearMth, s.wExpireYearMth,
				--(CASE WHEN ISNULL(s.wChipCode,'') != '' THEN  s.wChipCode ELSE '' END + 
				--CASE WHEN ISNULL(s.wCurrCode,'')!='' THEN ',' +  s.wCurrCode ELSE '' END + 
				--CASE WHEN ISNULL(s.wPlayType,'') != '' THEN ',' + ml.wTitle ELSE ''END )AS wDisplayType,
				--s.wChipCode,
				s.wCurrCode,
				--ISNULL(s.wPlayType, '') AS wPlayType,
                CAST(ISNULL(s.wCommRate01,0) + isnull(s.wCommRate02,0) + isnull(s.wCommRate03,0) + isnull(s.wCommRate04,0) + isnull(s.wCommRate05,0) + 
				 isnull(s.wCommRate06,0) + isnull(s.wCommRate07,0) + isnull(s.wCommRate08,0) + isnull(s.wCommRate09,0) + isnull(s.wCommRate10,0) + 
				 isnull(s.wIntroCommRate01,0) + isnull(s.wIntroCommRate02,0) AS INT) AS wCommRate, c.wCompNo, c.wSortSeq
		FROM   cteAllSettleItemSet AS s 
			INNER JOIN dbo.mCompany AS c ON c.wCompNo = s.wCompNo
			--LEFT JOIN dbo.mLookUp AS ml ON ml.wCode  = s.wPlayType AND ml.wType = 'PLAYTYPE'
		WHERE  s.wType = 'D' AND s.wRollTypeCode = 'C'
		)
	SELECT @pRateCheckList = COALESCE(@pRateCheckList, '') + vwTemp.wCompCName + '|' + vwTemp.wCurrCode + '|' + CAST(vwTemp.wCommRate AS VARCHAR(20)) + ';' 
	FROM vwTemp 
	WHERE 
		(vwTemp.wLineGrp = @pLineGrp) 
		AND (@pLocationGrp = '' OR vwTemp.wLocationGrp = @pLocationGrp) 
		AND ((vwTemp.wEffectYearMth <= @pYearMth) 
		AND (vwTemp.wExpireYearMth = '' OR vwTemp.wExpireYearMth >= @pYearMth ))

	IF LEN(ISNULL(@pRateCheckList, '')) > 0 BEGIN
		SET @pRateCheckList = SUBSTRING(@pRateCheckList, 0, LEN(@pRateCheckList)-1);
	END    

	-----------------------------------------------------------------------------------
	--- Get Check Rate List
	IF @pRateCheckList != ''
	BEGIN
		INSERT INTO #sRateCheckList (wItem)
		SELECT item
		FROM dbo.fnSplit(@pRateCheckList, ';')

		UPDATE #sRateCheckList
		SET wCompNo = c.wCompNo
		FROM #sRateCheckList rc
		LEFT JOIN dbo.mCompany c
			ON c.wShortName = substring(rc.wItem, 1, (
						SELECT PATINDEX('%|%', rc.wItem)
						) - 1)
		WHERE rc.wItem IS NOT NULL

		DECLARE @sCompNo INT
		DECLARE @sItem NVARCHAR(MAX)
		--DECLARE @sPlayType varchar(10)
		--DECLARE @sChipCode VARCHAR(10)
		DECLARE @sCurr VARCHAR(3)
		DECLARE @sCheckCommRate NUMERIC(18, 4)

		DECLARE LoopComp CURSOR
		FOR
		SELECT wCompNo,
			wItem
		FROM #sRateCheckList

		OPEN LoopComp

		FETCH NEXT
		FROM LoopComp
		INTO @sCompNo,
			@sItem

		WHILE @@FETCH_STATUS = 0
		BEGIN
			WITH cteItem
			AS (
				SELECT ROW_NUMBER() OVER (
						ORDER BY GETDATE()
						) AS wRecNum,
					item
				FROM dbo.fnSplit(@sItem, '|')
				)
			SELECT 
				--@sChipCode = PivotTable.[2],
				@sCurr = PivotTable.[2],
				--@sPlayType = PivotTable.[4],
				@sCheckCommRate = PivotTable.[3]
			FROM (
				SELECT ci.item,
					ci.wRecNum
				FROM cteItem ci
				) AS SourceTable
			PIVOT(MAX(item) FOR wRecNum IN ([1], [2], [3])) AS PivotTable

			UPDATE rcl
			SET --rcl.wChipCode = @sChipCode,
				rcl.wCurr = @sCurr,
				--rcl.wPlayType = @sPlayType,
				rcl.wCheckCommRate = @sCheckCommRate
			FROM #sRateCheckList rcl
			WHERE rcl.wCompNo = @sCompNo
				AND rcl.wItem = @sItem

			FETCH NEXT
			FROM LoopComp
			INTO @sCompNo,
				@sItem
		END

		CLOSE LoopComp;

		DEALLOCATE LoopComp;
	END

	UPDATE fn SET 
	--fn.wPlayType = '',
	--fn.wChipCode = '',
	fn.wCurr = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurr ELSE '' END
	FROM #sRateCheckList fn INNER JOIN dbo.mCompany mc ON fn.wCompNo = mc.wCompNo
	WHERE mc.wLocationGrp NOT IN ('philip01','philip02')
 --select * from #sRateCheckList;return;
	-----------------------------------------------------------------------------------	
	--- Get Currency FxRate (default Setting & Period Setting)
	DECLARE @sDefaultCurr VARCHAR(3)

	SET @sDefaultCurr = isnull((
				SELECT TOP 1 wCurrCode
				FROM dbo.mCompany
				WHERE wCompNo = @sDefaultMainCompNo
				), '')

	INSERT INTO #sCurrList
	EXEC dbo.spqGetCurrList '',
		@sDefaultCurr,
		@pYearMth,
		''

	-----------------------------------------------------------------------------------
	-- Find Agent Rolling (A數)
	;WITH cteAllRollTran AS (
		  SELECT
			 ert.wTranNo,
			 ert.wCompNo,
			 ert.wAgentCodeIn,
			 ert.wPlayType,
			 ert.wChipCode,
			 ert.wCurrCode,
			 ert.wShowType,
			 ert.wCustType
		  FROM dbo.eRollTran AS ert
		  WHERE (	@pCompNo = 0
				  OR ert.wCompNo = @pCompNo
			   ) AND ISNULL(ert.wShowType, '') = ''
		  UNION
		  SELECT
			 vrt.wTranNo,
			 vrt.wCompNo,
			 vrt.wAgentCodeIn,
			 vrt.wPlayType,
			 vrt.wChipCode,
			 vrt.wCurrCode,
			 vrt.wShowType,
			 vrt.wCustType
		  FROM arch.vwRollTran AS vrt
		   WHERE @sUseArchRollTran = 'Y'
			  AND (	@pCompNo = 0
				  OR vrt.wCompNo = @pCompNo
			   ) AND ISNULL(vrt.wShowType, '') = ''
		),
		cteAllRollTranDtl AS (
		  SELECT ertd.RowID, wCompNo, wCageCodeIn, ertd.wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal
		  , wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, ertd.wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid
		  FROM dbo.eRollTranDtl AS ertd 
		--  LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ertd.RowID WHERE ertd.wYear = @sYear AND ertd.wMonth = @sMonth		  
		  UNION
		  SELECT vrtd.RowID, wCompNo, wCageCodeIn,vrtd.wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, vrtd.wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid
		  FROM arch.vwRollTranDtl AS vrtd  
		--  LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=vrtd.RowID
		  WHERE @sUseArchRollTran = 'Y' AND vrtd.wYear = @sYear AND vrtd.wMonth = @sMonth
	),
	cteAllRollTranDtlRatio AS (
	   SELECT wRollTypeCode, wRollRatio, wReferRID FROM dbo.eRollTranDtlRatio AS ertdr
	   UNION ALL
	   SELECT wRollTypeCode, wRollRatio, wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	)
	INSERT INTO #sAgentRoll 
	(
		wCompNo, 
		wAgentCodeIn, 
		wRollTypeCode,
		wPlayType,
		wChipCode,
		wCurr,
		wRolling,
		wCommRate,
		wComm,
		wShowType,
		wCustType
	)
	SELECT 
		t.wCompNo,
		t.wAgentCodeIn,
		rr.wRollTypeCode,
		t.wPlayType,
		t.wChipCode,
		t.wCurrCode,
		SUM(rr.wRollRatio * isnull(rd.wFxRateChip, 1)) AS wRolling,
		NULL AS wCommRate,
		NULL AS wComm,
		isnull(t.wShowType, '') AS wShowType,
		ISNULL(t.wCustType,'N') AS wCustType
	FROM cteAllRollTranDtl rd
	INNER JOIN cteAllRollTran t
		ON t.wTranNo = rd.wTranNo
	INNER JOIN cteAllRollTranDtlRatio rr
		ON rr.wReferRID = rd.RowID
	INNER JOIN dbo.mAgent m
		ON m.wAgentCodeIn = t.wAgentCodeIn
	INNER JOIN dbo.mCompany c
		ON c.wCompNo = t.wCompNo
			AND ( c.wLocationGrp = @pLocationGrp or (@pLocationGrp = 'philip02'  and (c.wLocationGrp = 'philip02' or c.wLocationGrp = 'philip01')))
	LEFT JOIN #sExcludeRollingCurr er 
		ON t.wCompNo = er.wCompNo AND er.wCurrCode = t.wCurrCode
	WHERE 
		rd.wYear = @sYear
		AND rd.wMonth = @sMonth
		AND (
			(
				@pLineGrp = ''
				AND isnull(m.wLineGrp, '') NOT IN (
					SELECT wLineGrp
					FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
					WHERE wLineGrp != ''
					)
				AND isnull(m.wViewGrp, '') NOT IN (
					SELECT wLineGrp
					FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
					WHERE wLineGrp != ''
					)
				)
			OR (
				@pLineGrp != ''
				AND (
					m.wLineGrp = @pLineGrp
					OR m.wViewGrp = @pLineGrp
					)
				)
			)
		AND (
			@pCompNo = 0
			OR t.wCompNo = @pCompNo
			)

		AND er.wCompNo IS NULL
		AND ISNULL(t.wShowType, '') = ''
	GROUP BY t.wCompNo,
		t.wAgentCodeIn,
		rr.wRollTypeCode,
		t.wPlayType,
		t.wChipCode,
		t.wCurrCode,
		isnull(t.wShowType, ''),
		ISNULL(t.wCustType,'N')
	HAVING SUM(rr.wRollRatio) <> 0;


	-- Rolling base on CompNo
	INSERT INTO #sAgentRoll_Comp 
	(
		wCompNo,
		wDrinkGrp,
		wPlayType,
		wChipCode,
		wCurr,
		wShowType,
		wSortSeq,
		wRoll_C,
		wRoll_S,
		wRoll_I,
		wRoll_CI,
		wRoll_MI,
		wCustType
	)
	SELECT 
		s1.wCompNo,
		c.wDrinkGrp,
		s1.wPlayType,
		s1.wChipCode,
		s1.wCurr,
		s1.wShowType,
		c.wSortSeq,
		max(isnull(s1.C, 0)) AS wRoll_C,
		max(isnull(s1.S, 0)) AS wRoll_S,
		max(isnull(s1.I, 0)) AS wRoll_I,
		max(isnull(s1.CI, 0)) AS wRoll_CI,
		max(isnull(s1.MI, 0)) AS wRoll_MI,
		s1.wCustType
	FROM (
		SELECT rr.wCompNo,
			rr.wCurr,
			rr.wShowType,
			rr.wRollTypeCode,
			rr.wPlayType,
			rr.wChipCode,
			rr.wCustType,
			SUM(rr.wRolling) AS wRolling
		FROM #sAgentRoll rr
		GROUP BY rr.wCompNo,
			rr.wCurr,
			rr.wShowType,
			rr.wRollTypeCode,
			rr.wPlayType,
			rr.wChipCode,
			rr.wCustType
		) AS p
	pivot(max(wRolling) FOR wRollTypeCode IN ([C], [S], [I], [CI], [MI])) AS s1
	LEFT JOIN dbo.mCompany c
		ON c.wCompNo = s1.wCompNo
	GROUP BY s1.wCompNo,
		c.wDrinkGrp,
		s1.wCurr,
		s1.wShowType,
		c.wSortSeq,
		s1.wPlayType,
		s1.wChipCode,
		s1.wCustType

	-----------------------------------------------------------------------------------
	-- Find Default Commission Rate
	;WITH cteAllSettleItemSet AS (
		 SELECT RowID, wLineGrp, wEffectYearMth, wExpireYearMth, wCurrCode, wCommRate01, wCommRate02,--, wChipCode, wPlayType
		 wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02,
		 wCompNo, wType, wRollTypeCode, wCompCommRate, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, 
		 wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02
		 FROM dbo.eSettleItemSetV2 AS esis
		 UNION ALL
		 SELECT RowID, wLineGrp, wEffectYearMth, wExpireYearMth, wCurrCode, wCommRate01, wCommRate02,--, wChipCode, wPlayType
		 wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02,
		 wCompNo, wType, wRollTypeCode, wCompCommRate, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, 
		 wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02
		 FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArchSettleItemSet = 'Y'
	)
	INSERT INTO #sDefCommRate 
	(
		wCompNo,
		--wPlayType,
		--wChipCode,
		wCurr,
		wRollTypeCode,
		wDefCommRate,
		wDefDrinkRate
	)
	SELECT 
		s.wCompNo,
		--s.wPlayType ,
		--s.wChipCode ,
		s.wCurrCode ,
		s.wRollTypeCode,
		(s.wCompCommRate + s.wCommRate01 + s.wCommRate02 + s.wCommRate03 + s.wCommRate04 + s.wCommRate05 + s.wCommRate06 + s.wCommRate07 + s.wCommRate08 + s.wCommRate09 + s.wCommRate10 + s.wIntroCommRate01 + s.wIntroCommRate02) AS wDefCommRate,
		(s.wCompDrinkRate + s.wDrinkRate01 + s.wDrinkRate02 + s.wDrinkRate03 + s.wDrinkRate04 + s.wDrinkRate05 + s.wDrinkRate06 + s.wDrinkRate07 + s.wDrinkRate08 + s.wDrinkRate09 + s.wDrinkRate10 + s.wIntroDrinkRate01 + s.wIntroDrinkRate02) AS wDefDrinkRate
	FROM cteAllSettleItemSet s
	WHERE s.wType = 'D'
		AND s.wLineGrp = @pLineGrp
		AND (
			s.wEffectYearMth <= @pYearMth
			AND (
				s.wExpireYearMth = ''
				OR s.wExpireYearMth >= @pYearMth
				)
			)
		AND (
			@pCompNo = 0
			OR s.wCompNo = @pCompNo
			);

	-- Replace default commission rate with CheckList

	UPDATE fn SET 
	--fn.wPlayType = '',
	--fn.wChipCode = '',
	fn.wCurr = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurr ELSE '' END
	FROM #sDefCommRate fn INNER JOIN dbo.mCompany mc ON fn.wCompNo = mc.wCompNo
	WHERE mc.wLocationGrp NOT IN ('philip01','philip02')

	UPDATE dc
	SET dc.wDefCommRate = rc.wCheckCommRate
	FROM #sDefCommRate dc
	INNER JOIN #sRateCheckList rc
		ON rc.wCompNo = dc.wCompNo

		--AND ( dc.wPlayType = rc.wPlayType)
		--AND (dc.wChipCode = rc.wChipCode ) 
		AND ( dc.wCurr = rc.wCurr)

	-- Default Commission base on Company
	INSERT INTO #sDefCommRate_Comp 
	(
		wCompNo,
		--wPlayType,
		--wChipCode, 
		wCurr, 
		wCommRateC, 
		wCommRateS, 
		wCommRateI, 
		wCommRateCI, 
		wCommRateMI, 
		wDrinkRateC, 
		wDrinkRateS, 
		wDrinkRateI, 
		wDrinkRateCI, 
		wDrinkRateMI
	)
	SELECT 
		s2.wCompNo,
		--s2.wPlayType,
		--s2.wChipCode,
		s2.wCurr,
		max(isnull([C], 0)) AS wCommRateC,
		max(isnull([S], 0)) AS wCommRateS,
		max(isnull([I], 0)) AS wCommRateI,
		max(isnull([CI], 0)) AS wCommRateCI,
		max(isnull([MI], 0)) AS wCommRateMI,
		max(isnull(s2.C_D, 0)) AS wDrinkRateC,
		max(isnull(s2.S_D, 0)) AS wDrinkRateS,
		max(isnull(s2.I_D, 0)) AS wDrinkRateI,
		max(isnull(s2.CI_D, 0)) AS wDrinkRateCI,
		max(isnull(s2.MI_D, 0)) AS wDrinkRateMI
	FROM (
		SELECT wCompNo,
			--wPlayType,
			--wChipCode,
			wCurr,
			wRollTypeCode,
			(wRollTypeCode + '_D') AS wRollTypeCode_D,
			wDefCommRate AS wCommRate,
			wDefDrinkRate AS wDrinkRate
		FROM #sDefCommRate
		) AS p
	pivot(max(wCommRate) FOR wRollTypeCode IN ([C], [S], [I], [CI], [MI])) AS s1
	pivot(max(wDrinkRate) FOR wRollTypeCode_D IN ([C_D], [S_D], [I_D], [CI_D], [MI_D])) AS s2
	GROUP BY s2.wCompNo,s2.wCurr--,s2.wPlayType,s2.wChipCode

	UPDATE fn SET 
	--fn.wPlayType = '',
	--fn.wChipCode = '',
	fn.wCurr = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurr ELSE '' END
	FROM #sDefCommRate_Comp fn INNER JOIN dbo.mCompany mc ON fn.wCompNo = mc.wCompNo
	WHERE mc.wLocationGrp NOT IN ('philip01','philip02')
	-----------------------------------------------------------------------------------
	-- Agent Commission Rate List
	;WITH cteAllSettleItemSet AS (
		 SELECT RowID, wLineGrp, wEffectYearMth, wExpireYearMth, wCurrCode, wCommRate01, wCommRate02,--, wChipCode, wPlayType
		 wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02,
		 wCompNo, wType, wRollTypeCode, wCompCommRate, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, 
		 wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wAgentCodeIn, wStatus
		 FROM dbo.eSettleItemSetV2 AS esis
		 UNION ALL
		 SELECT RowID, wLineGrp, wEffectYearMth, wExpireYearMth, wCurrCode, wCommRate01, wCommRate02,--, wChipCode, wPlayType
		 wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02,
		 wCompNo, wType, wRollTypeCode, wCompCommRate, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, 
		 wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wAgentCodeIn, wStatus
		 FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArchSettleItemSet = 'Y'
	)
	INSERT INTO #sAgentCommRate
	(
		wCompNo,
		wAgentCodeIn,
		wRollTypeCode,
		wPlayType,
		wChipCode,
		wCurr,
		wShowType,
		wRolling,
		wCommRate,
		wDrinkRate,
		wComm,
		wDrink,
		wCustType
	)
	SELECT r.wCompNo,
		r.wAgentCodeIn,
		r.wRollTypeCode,
		r.wPlayType,
		r.wChipCode,		
		r.wCurr,
		r.wShowType,
		r.wRolling,
		(CASE WHEN r.wShowType = '' THEN isnull((s.wCompCommRate + s.wCommRate01 + s.wCommRate02 + s.wCommRate03 + s.wCommRate04 + s.wCommRate05 + s.wCommRate06 + s.wCommRate07 + s.wCommRate08 + s.wCommRate09 + s.wCommRate10 + s.wIntroCommRate01 + s.wIntroCommRate02), 0) ELSE r.wCommRate END) AS wCommRate,
		(CASE WHEN r.wShowType = '' THEN isnull((s.wCompDrinkRate + s.wDrinkRate01 + s.wDrinkRate02 + s.wDrinkRate03 + s.wDrinkRate04 + s.wDrinkRate05 + s.wDrinkRate06 + s.wDrinkRate07 + s.wDrinkRate08 + s.wDrinkRate09 + s.wDrinkRate10 + s.wIntroDrinkRate01 + s.wIntroDrinkRate02), 0) ELSE 0 END) AS wDrinkRate,
		(CASE WHEN r.wShowType = '' THEN r.wRolling * (isnull((s.wCompCommRate + s.wCommRate01 + s.wCommRate02 + s.wCommRate03 + s.wCommRate04 + s.wCommRate05 + s.wCommRate06 + s.wCommRate07 + s.wCommRate08 + s.wCommRate09 + s.wCommRate10 + s.wIntroCommRate01 + s.wIntroCommRate02), 0) / @sBase) ELSE r.wComm END) AS wComm,
		(CASE WHEN r.wShowType = '' THEN r.wRolling * (isnull((s.wCompDrinkRate + s.wDrinkRate01 + s.wDrinkRate02 + s.wDrinkRate03 + s.wDrinkRate04 + s.wDrinkRate05 + s.wDrinkRate06 + s.wDrinkRate07 + s.wDrinkRate08 + s.wDrinkRate09 + s.wDrinkRate10 + s.wIntroDrinkRate01 + s.wIntroDrinkRate02), 0) / @sBase) ELSE 0 END) AS wDrink,
		r.wCustType
	FROM #sAgentRoll r
	LEFT JOIN cteAllSettleItemSet s
		ON r.wCompNo = s.wCompNo
			AND r.wAgentCodeIn = s.wAgentCodeIn
			AND r.wRollTypeCode = s.wRollTypeCode
			AND s.wType != 'D'
			AND (
				s.wEffectYearMth <= @pYearMth
				AND (
					s.wExpireYearMth = ''
					OR s.wExpireYearMth >= @pYearMth
					)
				)
			AND
			((SELECT Count(*) FROM dbo.fnGetManilaLocationGrp() fgmlg WHERE fgmlg.wLocationGrp = @pLocationGrp ) = 0
		
			OR 
				--(ISNULL(r.wChipCode,'') = ISNULL(s.wChipCode,'') AND 
				ISNULL(r.wCurr,'') = ISNULL(s.wCurrCode,'') 
				--And ISNULL(r.wPlayType,'') = ISNULL(s.wPlayType,''))
			)
			AND (@pLocationGrp != 'mac01' OR ISNULL(r.wCurr,'') = ISNULL(s.wCurrCode,''))
			AND s.wStatus = 'C'

	UPDATE fn SET 
	fn.wPlayType = '',
	fn.wChipCode = '',
	fn.wCurr = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurr ELSE '' END
	FROM #sAgentCommRate fn INNER JOIN dbo.mCompany mc ON fn.wCompNo = mc.wCompNo
	WHERE mc.wLocationGrp NOT IN ('philip01','philip02')

	-----------------------------------------------------------------------------------
	IF (@pIsTryRun = 'Y')
	BEGIN
		WITH cteAllSettleTranDtl_TryRun AS (
		  SELECT
			 RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode,
			 wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wC_RollOrg, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_RollOrg, wS_CommRate,
			 wS_DrinkRate, wS_Comm, wS_Drink, wI_RollOrg, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_RollOrg, wCI_Comm, wCI_Drink,
			 wMI_CommRate, wMI_DrinkRate, wMI_RollOrg, wMI_Comm, wMI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm,
			 wCurTotDrink, wCurTotExp, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt,
			 wCurTotExp_Card, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, wDrinkToCashRate, wLocationGrp, wCurTotExp_Org,
			 wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD,
			 wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wPlayType, wChipCode, wShowType, wCustType
		  FROM dbo.eSettleTranDtl_TryRun AS estdtr
		  UNION ALL
		  SELECT
			 RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode,
			 wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wC_RollOrg, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_RollOrg, wS_CommRate,
			 wS_DrinkRate, wS_Comm, wS_Drink, wI_RollOrg, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_RollOrg, wCI_Comm, wCI_Drink,
			 wMI_CommRate, wMI_DrinkRate, wMI_RollOrg, wMI_Comm, wMI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm,
			 wCurTotDrink, wCurTotExp, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt,
			 wCurTotExp_Card, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, wDrinkToCashRate, wLocationGrp, wCurTotExp_Org,
			 wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD,
			 wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wPlayType, wChipCode, wShowType, wCustType
		  FROM arch.vwSettleTranDtl_TryRun AS vstdtr WHERE @sUseArchSettleTran_TryRun = 'Y'
		)
		INSERT INTO #sSettleTranDtl
		SELECT RowID,
			wCompNo,
			wCageCodeIn,
			wSettleTranNo,
			wYearMth,
			wDate,
			wCurDateTime,
			wShift,
			wSettleType,
			wSettleCompNo,
			wAgentCodeIn,
			wDnAgentCodeIn,
			wCurrCode,
			wCurrCodeLocal,
			wFxRateCurrToLocal,
			wFxRateDivideCurrToLocal,
			wC_RollOrg,
			wC_CommRate,
			wC_DrinkRate,
			wC_Comm,
			wC_Drink,
			wS_RollOrg,
			wS_CommRate,
			wS_DrinkRate,
			wS_Comm,
			wS_Drink,
			wI_RollOrg,
			wI_CommRate,
			wI_DrinkRate,
			wI_Comm,
			wI_Drink,
			wCI_CommRate,
			wCI_DrinkRate,
			wCI_RollOrg,
			wCI_Comm,
			wCI_Drink,
			ISNULL(wMI_CommRate, 0),
			ISNULL(wMI_DrinkRate, 0),
			ISNULL(wMI_RollOrg, 0),
			ISNULL(wMI_Comm, 0),
			ISNULL(wMI_Drink, 0),
			wBFDrink,
			wBFDrinkDeduct,
			wBFExp,
			wBFExpDeduct,
			wPenalty,
			wPenaltyDeduct,
			wCurTotComm,
			wCurTotDrink,
			wCurTotExp,
			wDrinkToNextMonth,
			wDrinkToCash,
			wDrinkRemain,
			wExpRemain,
			wCommission,
			wCommissionCutoff,
			wTranType,
			wStatus,
			wUpdBy,
			wUpdDt,
			wCurTotExp_Card,
			wDrinkGrp,
			wSettleLevel,
			wSettleLineGrp,
			wBonusType,
			wCondition,
			wCurTotDrinkRemain,
			wDrinkToCashRate,
			wLocationGrp,
			wCurTotExp_Org,
			wCurTotExp_CardOrg,
			wCurTotExpFxRate,
			wGlobalPointUse_InHKD,
			wGlobalPointUse_InForeignCurr,
			wGlobalPointFxRateToLocal,
			ISNULL(wFxRateCurrToHKD, 0),
			ISNULL(wFxRateDivideCurrToHKD, 0),
			ISNULL(wCommissionCutoffHKD, 0),
			wPlayType,
			wChipCode,
			wShowType,
			wCustType
		FROM cteAllSettleTranDtl_TryRun
		WHERE wYearMth = @pYearMth
			AND wLocationGrp = @pLocationGrp
	END
	ELSE
	BEGIN
		WITH cteAllSettleTranDtl AS (
		  SELECT
			 RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode,
			 wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wC_RollOrg, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_RollOrg, wS_CommRate,
			 wS_DrinkRate, wS_Comm, wS_Drink, wI_RollOrg, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_RollOrg, wCI_Comm, wCI_Drink,
			 wMI_CommRate, wMI_DrinkRate, wMI_RollOrg, wMI_Comm, wMI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm,
			 wCurTotDrink, wCurTotExp, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt,
			 wCurTotExp_Card, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, wDrinkToCashRate, wLocationGrp, wCurTotExp_Org,
			 wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD,
			 wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wPlayType, wChipCode, wShowType, wCustType
		  FROM dbo.eSettleTranDtl AS estdtr
		  UNION ALL
		  SELECT
			 RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode,
			 wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wC_RollOrg, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_RollOrg, wS_CommRate,
			 wS_DrinkRate, wS_Comm, wS_Drink, wI_RollOrg, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_RollOrg, wCI_Comm, wCI_Drink,
			 wMI_CommRate, wMI_DrinkRate, wMI_RollOrg, wMI_Comm, wMI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm,
			 wCurTotDrink, wCurTotExp, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt,
			 wCurTotExp_Card, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, wDrinkToCashRate, wLocationGrp, wCurTotExp_Org,
			 wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD,
			 wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wPlayType, wChipCode, wShowType, wCustType
		  FROM arch.vwSettleTranDtl AS vstdtr WHERE @sUseArchSettleTran = 'Y'
		)
		INSERT INTO #sSettleTranDtl
		SELECT RowID,
			wCompNo,
			wCageCodeIn,
			wSettleTranNo,
			wYearMth,
			wDate,
			wCurDateTime,
			wShift,
			wSettleType,
			wSettleCompNo,
			wAgentCodeIn,
			wDnAgentCodeIn,
			wCurrCode,
			wCurrCodeLocal,
			wFxRateCurrToLocal,
			wFxRateDivideCurrToLocal,
			wC_RollOrg,
			wC_CommRate,
			wC_DrinkRate,
			wC_Comm,
			wC_Drink,
			wS_RollOrg,
			wS_CommRate,
			wS_DrinkRate,
			wS_Comm,
			wS_Drink,
			wI_RollOrg,
			wI_CommRate,
			wI_DrinkRate,
			wI_Comm,
			wI_Drink,
			wCI_CommRate,
			wCI_DrinkRate,
			wCI_RollOrg,
			wCI_Comm,
			wCI_Drink,
			ISNULL(wMI_CommRate, 0),
			ISNULL(wMI_DrinkRate, 0),
			ISNULL(wMI_RollOrg, 0),
			ISNULL(wMI_Comm, 0),
			ISNULL(wMI_Drink, 0),
			wBFDrink,
			wBFDrinkDeduct,
			wBFExp,
			wBFExpDeduct,
			wPenalty,
			wPenaltyDeduct,
			wCurTotComm,
			wCurTotDrink,
			wCurTotExp,
			wDrinkToNextMonth,
			wDrinkToCash,
			wDrinkRemain,
			wExpRemain,
			wCommission,
			wCommissionCutoff,
			wTranType,
			wStatus,
			wUpdBy,
			wUpdDt,
			wCurTotExp_Card,
			wDrinkGrp,
			wSettleLevel,
			wSettleLineGrp,
			wBonusType,
			wCondition,
			wCurTotDrinkRemain,
			wDrinkToCashRate,
			wLocationGrp,
			wCurTotExp_Org,
			wCurTotExp_CardOrg,
			wCurTotExpFxRate,
			wGlobalPointUse_InHKD,
			wGlobalPointUse_InForeignCurr,
			wGlobalPointFxRateToLocal,
			ISNULL(wFxRateCurrToHKD, 0),
			ISNULL(wFxRateDivideCurrToHKD, 0),
			ISNULL(wCommissionCutoffHKD, 0),
			wPlayType,
			wChipCode,
			wShowType,
			wCustType
		FROM dbo.eSettleTranDtl
		WHERE wYearMth = @pYearMth
			AND wLocationGrp = @pLocationGrp
	END

	-----------------------------------------------------------------------------------
	/**********************************************************************************/
	-- Show Different commission Setting Use of Rolling Existed at this Period	
	-- if Commission Different, may be the eIOUBonus - Status = 'P'
	INSERT INTO #sDiffCommList (
		wReportType,
		wCName,
		wAgentCode_Old,
		wAgentCode,
		wCompNo,
		wAgentCodeIn,
		wRollTypeCode,
		wRollTypeDesc,
		wPlayType,
		wChipCode,
		wCurr,
		wRolling,
		wCommRate,
		wDefCommRate,
		wComm,
		wDefComm,
		wCommDiff,
		wShowType,
		wCustType
		)
	SELECT 'rRate_DiffList' AS wReportType,
		c.wCName,
		(CASE WHEN isnull(m.wAgentCode_Old, '') = '' THEN m.wAgentCode ELSE m.wAgentCode_Old END),
		m.wAgentCode,
		ac.wCompNo,
		ac.wAgentCodeIn,
		ac.wRollTypeCode,
		(CASE WHEN ac.wRollTypeCode = 'C' THEN N'現金' 
			  WHEN ac.wRollTypeCode = 'I' THEN 'IOU' 
			  WHEN ac.wRollTypeCode = 'S' THEN N'股本' 
			  WHEN ac.wRollTypeCode = 'CI' THEN N'公U' 
			  WHEN ac.wRollTypeCode = 'MI' THEN N'月息' 
			  END) AS wRollTypeDesc,
		ac.wPlayType,
		ac.wChipCode,
		ac.wCurr,
		ac.wRolling,
		ac.wCommRate,
		(CASE WHEN @pRateCheckList != '' THEN cr.wCheckCommRate ELSE dc.wDefCommRate END) AS wDefCommRate,
		ac.wComm,
		(ac.wRolling * ((CASE WHEN @pRateCheckList != '' THEN cr.wCheckCommRate ELSE dc.wDefCommRate END) / @sBase)) AS wDefComm,
		round(isnull(ac.wComm, 0) - isnull(ac.wRolling * ((CASE WHEN @pRateCheckList != '' THEN cr.wCheckCommRate ELSE dc.wDefCommRate END) / @sBase), 0), 0) AS wCommDiff,
		ac.wShowType,
		ac.wCustType
	FROM #sAgentCommRate ac
	LEFT JOIN #sDefCommRate dc
		ON dc.wCompNo = ac.wCompNo
			AND dc.wRollTypeCode = ac.wRollTypeCode
			--AND ( dc.wPlayType = ac.wPlayType)
			--AND (dc.wChipCode = ac.wChipCode ) 
			AND ( dc.wCurr = ac.wCurr)
			
	LEFT JOIN dbo.mCompany c
		ON c.wCompNo = ac.wCompNo
	LEFT JOIN dbo.mAgent m
		ON m.wAgentCodeIn = ac.wAgentCodeIn
	LEFT JOIN #sRateCheckList cr
		ON cr.wCompNo = ac.wCompNo
		--AND ( cr.wPlayType = ac.wPlayType)
		--	AND (cr.wChipCode = ac.wChipCode ) 
		AND ( cr.wCurr = ac.wCurr)
	WHERE (
			@pRateCheckList != ''
			AND cr.wCompNo IS NOT NULL
			AND (isnull(ac.wCommRate, 0) - ISNULL(cr.wCheckCommRate, 0)) <> 0
			)
		OR (
			@pRateCheckList = ''
			AND (isnull(ac.wCommRate, 0) - ISNULL(dc.wDefCommRate, 0)) <> 0
			)
	ORDER BY c.wDrinkGrp,
		c.wSortSeq,
		m.wShareGrp,
		m.wSort2,
		ac.wRolling

	-----------------------------------------------------------------------------------
	/**********************************************************************************/
	--- Show 差額有問題之戶口 (Having Rolling but Commission Rate is zero)
	--- Get Currency FxRate (default Setting & Period Setting)
	;WITH TmpSettle
	AS (
		SELECT d.wSettleCompNo,
			d.wDnAgentCodeIn,
			d.wCurrCode,
			sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wC_Roll ELSE 0 END)) AS wC_Roll,
			sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wI_Roll ELSE 0 END)) AS wI_Roll,
			sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wS_Roll ELSE 0 END)) AS wS_Roll,
			sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wCI_Roll ELSE 0 END)) AS wCI_Roll,
			sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wMI_Roll ELSE 0 END)) AS wMI_Roll,
			max(d.wC_CommRate) * @sBase AS wC_CommRate,
			max(d.wI_CommRate) * @sBase AS wI_CommRate,
			max(d.wS_CommRate) * @sBase AS wS_CommRate,
			max(d.wCI_CommRate) * @sBase AS wCI_CommRate,
			max(d.wMI_CommRate) * @sBase AS wMI_CommRate,
			round(sum((d.wC_Comm + d.wI_Comm + d.wS_Comm + d.wCI_Comm + d.wMI_Comm)*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wTotComm,
			round(sum(d.wC_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wC_TotComm,
			round(sum(d.wI_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wI_TotComm,
			round(sum(d.wS_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wS_TotComm,
			round(sum(d.wCI_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wCI_TotComm,
			round(sum(d.wMI_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wMI_TotComm,
			max(u.wFxRateDivide) AS wFxRateDivide,
			max(r.wCommRateC) AS wC_CommRateDef,
			max(r.wCommRateS) AS wS_CommRateDef,
			max(r.wCommRateI) AS wI_CommRateDef,
			max(r.wCommRateCI) AS wCI_CommRateDef,
			max(r.wCommRateMI) AS wMI_CommRateDef,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wC_Roll ELSE 0 END)) * max(r.wCommRateC)/ @sBase, 0) AS wC_Comm_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wI_Roll ELSE 0 END)) * max(r.wCommRateI)/ @sBase, 0) AS wI_Comm_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wS_Roll ELSE 0 END)) * max(r.wCommRateS)/ @sBase, 0) AS wS_Comm_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wCI_Roll ELSE 0 END)) * max(r.wCommRateCI)/ @sBase, 0) AS wCI_Comm_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wMI_Roll ELSE 0 END)) * max(r.wCommRateMI)/ @sBase, 0) AS wMI_Comm_Def,
			d.wPlayType,
			d.wChipCode,
			ISNULL(d.wShowType,'') as wShowType,
			ISNULL(d.wCustType,'N') AS wCustType

		FROM #sSettleTranDtl d
		LEFT JOIN #sCurrList u
			ON u.wCurr = d.wCurrCode
		LEFT JOIN #sDefCommRate_Comp r
			ON r.wCompNo = d.wSettleCompNo

		--AND (r.wPlayType = '' OR r.wPlayType = d.wPlayType)
		--			AND (r.wChipCode = '' OR  r.wChipCode = d.wChipCode ) 
					AND (r.wCurr = '' OR r.wCurr = d.wCurrCode)
		WHERE d.wYearMth = @pYearMth
			AND d.wTranType = 'D'
			AND d.wSettleLineGrp = ''
			AND (
				@pCompNo = 0
				OR d.wSettleCompNo = @pCompNo
				)
			AND (d.wSettleLineGrp = @pLineGrp)
		GROUP BY d.wSettleCompNo,
			d.wDnAgentCodeIn,
			d.wCurrCode,
			d.wPlayType,
			d.wChipCode,
			d.wShowType,
			d.wCustType
		)
	INSERT INTO #sDiffCommList (
		wReportType,
		wCName,
		wAgentCode_Old,
		wAgentCode,
		wCompNo,
		wAgentCodeIn,
		wRollTypeCode,
		wRollTypeDesc,
		wPlayType,
		wChipCode,
		wCurr,
		wRolling,
		wCommRate,
		wDefCommRate,
		wComm,
		wDefComm,
		wCommDiff,
		wShowType,
		wCustType
		)
	SELECT 'rComm_DiffList' AS wReportType,
		c.wCName,
		(CASE WHEN isnull(m.wAgentCode_Old, '') = '' THEN m.wAgentCode ELSE m.wAgentCode_Old END) AS wAgentCode_Old,
		m.wAgentCode,
		ts.wCompNo,
		ts.wAgentCodeIn,
		ts.wRollTypeCode,
		(CASE WHEN ts.wRollTypeCode = 'C' THEN N'現金' 
				WHEN ts.wRollTypeCode = 'I' THEN 'IOU' 
				WHEN ts.wRollTypeCode = 'S' THEN N'股本' 
				WHEN ts.wRollTypeCode = 'CI' THEN N'公U' 
				WHEN ts.wRollTypeCode = 'MI' THEN N'月息' 
				END) AS wRollTypeDesc,
		ts.wPlayType,
		ts.wChipCode,
		ts.wCurrCode,
		ts.wRolling,
		ts.wCommRate,
		ts.wDefCommRate,
		ts.wComm,
		ts.wDefComm,
		ts.wCommDiff,
		ts.wShowType,
		ts.wCustType
	FROM (
		SELECT s.wSettleCompNo AS wCompNo,
			s.wDnAgentCodeIn AS wAgentCodeIn,
			'C' AS wRollTypeCode,
			s.wPlayType,
			s.wChipCode,
			s.wCurrCode,
			s.wC_Roll AS wRolling,
			s.wC_CommRate AS wCommRate,
			s.wC_CommRateDef AS wDefCommRate,
			s.wC_TotComm AS wComm,
			s.wC_Comm_Def AS wDefComm,
			(s.wC_TotComm - s.wC_Comm_Def) AS wCommDiff,
			s.wShowType,
			s.wCustType
		FROM TmpSettle s
		LEFT JOIN dbo.mCompany c
			ON c.wCompNo = s.wSettleCompNo
		LEFT JOIN dbo.mAgent m
			ON m.wAgentCodeIn = s.wDnAgentCodeIn
		WHERE (
				(
					s.wC_Roll <> 0
					AND s.wC_CommRate <= 0
					)
				OR (s.wC_TotComm <> s.wC_Comm_Def)
				)
			AND (
				@pCompNo = 0
				OR s.wSettleCompNo = @pCompNo
				)
			
		UNION ALL
			
		SELECT s.wSettleCompNo AS wCompNo,
			s.wDnAgentCodeIn AS wAgentCodeIn,
			'I' AS wRollTypeCode,
			s.wPlayType,
			s.wChipCode,
			s.wCurrCode,
			s.wI_Roll AS wRolling,
			s.wI_CommRate AS wCommRate,
			s.wI_CommRateDef AS wDefCommRate,
			s.wI_TotComm AS wComm,
			s.wI_Comm_Def AS wDefComm,
			(s.wI_TotComm - s.wI_Comm_Def) AS wCommDiff,
			s.wShowType,
			s.wCustType
		FROM TmpSettle s
		LEFT JOIN dbo.mCompany c
			ON c.wCompNo = s.wSettleCompNo
		LEFT JOIN dbo.mAgent m
			ON m.wAgentCodeIn = s.wDnAgentCodeIn
		WHERE (
				(
					s.wI_Roll <> 0
					AND s.wI_CommRate <= 0
					)
				OR (s.wI_TotComm <> s.wI_Comm_Def)
				)
			AND (
				@pCompNo = 0
				OR s.wSettleCompNo = @pCompNo
				)
			
		UNION ALL
			
		SELECT s.wSettleCompNo AS wCompNo,
			s.wDnAgentCodeIn AS wAgentCodeIn,
			'S' AS wRollTypeCode,
			s.wPlayType,
			s.wChipCode,
			s.wCurrCode,
			s.wS_Roll AS wRolling,
			s.wS_CommRate AS wCommRate,
			s.wS_CommRateDef AS wDefCommRate,
			s.wS_TotComm AS wComm,
			s.wS_Comm_Def AS wDefComm,
			(s.wS_TotComm - s.wS_Comm_Def) AS wCommDiff,
			s.wShowType,
			s.wCustType
		FROM TmpSettle s
		LEFT JOIN dbo.mCompany c
			ON c.wCompNo = s.wSettleCompNo
		LEFT JOIN dbo.mAgent m
			ON m.wAgentCodeIn = s.wDnAgentCodeIn
		WHERE (
				(
					s.wS_Roll <> 0
					AND s.wS_CommRate <= 0
					)
				OR (s.wS_TotComm <> s.wS_Comm_Def)
				)
			AND (
				@pCompNo = 0
				OR s.wSettleCompNo = @pCompNo
				)
			
		UNION ALL
			
		SELECT s.wSettleCompNo AS wCompNo,
			s.wDnAgentCodeIn AS wAgentCodeIn,
			'CI' AS wRollTypeCode,
			s.wPlayType,
			s.wChipCode,
			s.wCurrCode,
			s.wCI_Roll AS wRolling,
			s.wCI_CommRate AS wCommRate,
			s.wCI_CommRateDef AS wDefCommRate,
			s.wCI_TotComm AS wComm,
			s.wCI_Comm_Def AS wDefComm,
			(s.wCI_TotComm - s.wCI_Comm_Def) AS wCommDiff,
			s.wShowType,
			s.wCustType
		FROM TmpSettle s
		LEFT JOIN dbo.mCompany c
			ON c.wCompNo = s.wSettleCompNo
		LEFT JOIN dbo.mAgent m
			ON m.wAgentCodeIn = s.wDnAgentCodeIn
		WHERE (
				(
					s.wCI_Roll <> 0
					AND s.wCI_CommRate <= 0
					)
				OR (s.wCI_TotComm <> s.wCI_Comm_Def)
				)
			AND (
				@pCompNo = 0
				OR s.wSettleCompNo = @pCompNo
				)
			
		UNION ALL
			
		SELECT s.wSettleCompNo AS wCompNo,
			s.wDnAgentCodeIn AS wAgentCodeIn,
			'MI' AS wRollTypeCode,
			s.wPlayType,
			s.wChipCode,
			s.wCurrCode,
			s.wMI_Roll AS wRolling,
			s.wMI_CommRate AS wCommRate,
			s.wMI_CommRateDef AS wDefCommRate,
			s.wMI_TotComm AS wComm,
			s.wMI_Comm_Def AS wDefComm,
			(s.wMI_TotComm - s.wMI_Comm_Def) AS wCommDiff,
			s.wShowType,
			s.wCustType
		FROM TmpSettle s
		LEFT JOIN dbo.mCompany c
			ON c.wCompNo = s.wSettleCompNo
		LEFT JOIN dbo.mAgent m
			ON m.wAgentCodeIn = s.wDnAgentCodeIn
		WHERE (
				(
					s.wMI_Roll <> 0
					AND s.wMI_CommRate <= 0
					)
				OR (s.wMI_TotComm <> s.wMI_Comm_Def)
				)
			AND (
				@pCompNo = 0
				OR s.wSettleCompNo = @pCompNo
				)
		) AS ts
	LEFT JOIN dbo.mCompany c
		ON c.wCompNo = ts.wCompNo
	LEFT JOIN dbo.mAgent m
		ON m.wAgentCodeIn = ts.wAgentCodeIn
	LEFT JOIN #sDiffCommList cts
		ON cts.wCompNo = ts.wCompNo
			AND cts.wAgentCodeIn = ts.wAgentCodeIn
			AND cts.wRollTypeCode = ts.wRollTypeCode
			AND cts.wCurr = ts.wCurrCode
			AND cts.wReportType = 'rRate_DiffList'
	WHERE isnull(cts.wRolling, 0) <> isnull(ts.wRolling, 0)
		OR isnull(cts.wCommDiff, 0) <> isnull(ts.wCommDiff, 0)
	ORDER BY c.wDrinkGrp,
		c.wSortSeq,
		m.wShareGrp,
		m.wSort2,
		ts.wRolling

	----
	DELETE
	FROM #sDiffCommList
	FROM #sDiffCommList rd
	INNER JOIN (
		SELECT c.wAgentCodeIn,
			c.wCurr,c.wCompNo,c.wPlayType,c.wChipCode
		FROM #sDiffCommList c
		WHERE c.wReportType = 'rComm_DiffList'
		) cd
		ON cd.wAgentCodeIn = rd.wAgentCodeIn
			AND cd.wCurr = rd.wCurr AND cd.wCompNo =rd.wCompNo AND cd.wPlayType =rd.wPlayType AND cd.wChipCode= rd.wChipCode
	WHERE rd.wReportType = 'rRate_DiffList';

	-----------------------------------------------------------------------------------		
	/**********************************************************************************/
	-- Calculate Default Commission

			
	;WITH TmpMthEndDefComm
	AS (
		SELECT s.wCompNo,
			s.wPlayType ,
			s.wChipCode,
			s.wCurr ,
			isnull(s.wShowType, '') AS wShowType,
			ISNULL(s.wCustType,'N') AS wCustType,
			((s.wRoll_C * r.wCommRateC) + (s.wRoll_S * r.wCommRateS) + (s.wRoll_I * r.wCommRateI) + (s.wRoll_CI * r.wCommRateCI) + (s.wRoll_MI * r.wCommRateMI)) / @sBase AS wTotDefComm,
			((s.wRoll_C * r.wDrinkRateC) + (s.wRoll_S * r.wDrinkRateS) + (s.wRoll_I * r.wDrinkRateI) + (s.wRoll_CI * r.wDrinkRateCI) + (s.wRoll_MI * r.wDrinkRateMI)) / @sBase AS wTotDefDrink,
			round(((s.wRoll_C * r.wCommRateC) + (s.wRoll_S * r.wCommRateS) + (s.wRoll_I * r.wCommRateI) + (s.wRoll_CI * r.wCommRateCI) + (s.wRoll_MI * r.wCommRateMI))  / @sBase, 0) AS wTotExDefComm,
			round(((s.wRoll_C * r.wDrinkRateC) + (s.wRoll_S * r.wDrinkRateS) + (s.wRoll_I * r.wDrinkRateI) + (s.wRoll_CI * r.wDrinkRateCI) + (s.wRoll_MI * r.wDrinkRateMI))  / @sBase, 0) AS wTotExDefDrink,
			(s.wRoll_C * r.wCommRateC) / @sBase AS wTotDefCommC,
			(s.wRoll_S * r.wCommRateS) / @sBase AS wTotDefCommS,
			(s.wRoll_I * r.wCommRateI) / @sBase AS wTotDefCommI,
			(s.wRoll_CI * r.wCommRateCI) / @sBase AS wTotDefCommCI,
			(s.wRoll_MI * r.wCommRateMI) / @sBase AS wTotDefCommMI,
			r.wCommRateC,
			r.wCommRateS,
			r.wCommRateI,
			r.wCommRateCI,
			r.wCommRateMI
		FROM #sAgentRoll_Comp s  
		LEFT JOIN #sCurrList u
			ON u.wCurr =  s.wCurr 
		INNER JOIN #sDefCommRate_Comp r
			ON r.wCompNo = s.wCompNo  
			--AND (r.wPlayType = '' OR s.wPlayType = r.wPlayType)
			--AND (r.wChipCode = '' OR  r.wChipCode = s.wChipCode ) 
			AND (r.wCurr = '' OR r.wCurr = s.wCurr)
		),
	TmpMthEndDefCommTotal
	AS (
		SELECT s.wCompNo,
			s.wPlayType,
			s.wChipCode,
			s.wCurr,
			isnull(s.wShowType, '') AS wShowType,
			ISNULL(s.wCustType,'N') AS wCustType,
			sum(s.wTotDefComm) AS wTotDefComm,
			sum(s.wTotDefDrink) AS wTotDefDrink,
			sum(s.wTotExDefComm) AS wTotExDefComm,
			sum(s.wTotExDefDrink) AS wTotExDefDrink,
			sum(s.wTotDefCommC) AS wTotDefCommC,
			sum(s.wTotDefCommS) AS wTotDefCommS,
			sum(s.wTotDefCommI) AS wTotDefCommI,
			sum(s.wTotDefCommCI) AS wTotDefCommCI,
			sum(s.wTotDefCommMI) AS wTotDefCommMI,
			max(s.wCommRateC) AS wCommRateC,
			max(s.wCommRateS) AS wCommRateS,
			max(s.wCommRateI) AS wCommRateI,
			max(s.wCommRateCI) AS wCommRateCI,
			max(s.wCommRateMI) AS wCommRateMI,
			(sum(s.wTotExDefComm) - sum(s.wTotDefComm)) AS wCommExDiff
		FROM TmpMthEndDefComm s
		GROUP BY s.wCompNo	,s.wPlayType,s.wChipCode,s.wCurr,s.wShowType,s.wCustType)
		-- Get Month End Commission
		,
	TmpMthEndRolling
	AS (
		SELECT d.wSettleCompNo AS wCompNo,	d.wPlayType,
			d.wChipCode,
			d.wCurrCode,
			isnull(d.wShowType, '') AS wShowType,
			ISNULL(d.wCustType,'N') AS wCustType,
			sum(d.wC_Roll + d.wS_Roll + d.wI_Roll + d.wCI_Roll + d.wMI_Roll) / @sBase AS wTotRoll
		FROM #sSettleTranDtl d
		LEFT JOIN dbo.mAgent m
			ON m.wAgentCodeIn = d.wAgentCodeIn
		WHERE d.wYearMth = @pYearMth
			AND d.wTranType = 'D'
			AND d.wAgentCodeIn = d.wDnAgentCodeIn
			AND d.wBonusType != 'BONUS'
			AND (
				(
					@pLineGrp = ''
					AND isnull(m.wLineGrp, '') NOT IN (
						SELECT wLineGrp
						FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
						WHERE wLineGrp != ''
						)
					AND isnull(m.wViewGrp, '') NOT IN (
						SELECT wLineGrp
						FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
						WHERE wLineGrp != ''
						)
					)
				OR (
					@pLineGrp != ''
					AND (
						m.wLineGrp = @pLineGrp
						OR m.wViewGrp = @pLineGrp
						)
					)
				)
			AND (
				@pCompNo = 0
				OR d.wSettleCompNo = @pCompNo)
		GROUP BY d.wSettleCompNo,d.wPlayType,d.wChipCode,d.wCurrCode,isnull(d.wShowType, ''),ISNULL(d.wCustType,'N'))
		-- Sum all Different Rate 's Commission Different
		,
	TmpDiffRateCommList
	AS (
		SELECT wCompNo,wCurr,wPlayType,wChipCode,isnull(wShowType, '') AS wShowType,
			ISNULL(wCustType,'N') AS wCustType,
			isnull(SUM(wCommDiff), 0) AS wDiffRateComm
		FROM #sDiffCommList
		WHERE wReportType = 'rRate_DiffList'
		GROUP BY wCompNo,wCurr,wPlayType,wChipCode,wShowType,wCustType
		)

	-- Compare Month End Commission with Default Commission 
	-- wCommExDiff (其他貨幣差額)
	INSERT INTO #sDiffCommList (
		wReportType,
		wCS_CompNo,
		WCS_CName,
		wCurr,
		wCS_TotRoll,
		wCS_TotComm,
		wCS_CommExDiff,
		wCS_DiffRateComm,
		wCS_TotDefComm,
		wCS_CommDiff,
		wCS_CommRateC,
		wCS_CommRateS,
		wCS_CommRateI,
		wCS_CommRateCI,
		wCS_CommRateMI,
		wCS_TotDefCommC,
		wCS_TotDefCommS,
		wCS_TotDefCommI,
		wCS_TotDefCommCI,
		wCS_TotDefCommMI,
		wCS_C_Comm,
		wCS_S_Comm,
		wCS_I_Comm,
		wCS_CI_Comm,
		wCS_MI_Comm,
		wPlayType,
		wChipCode,
		wShowType,
		wCustType
		)
	SELECT 'rCompCommDiffSummary' AS wReportType,
		a.wCompNo,
		a.wCName,
		a.wCurrCode,
		ISNULL(ad.wTotRoll, 0) AS wTotRoll,
		ISNULL(a.wTotComm, 0) AS wTotComm,
		dc.wCommExDiff,
		isnull(rd.wDiffRateComm, 0) AS wDiffRateComm,
		dc.wTotDefComm,
		(isnull(a.wTotComm, 0) - (isnull(dc.wTotDefComm, 0) + isnull(dc.wCommExDiff, 0) + isnull(rd.wDiffRateComm, 0))) AS wCommDiff,
		dc.wCommRateC,
		dc.wCommRateS,
		dc.wCommRateI,
		dc.wCommRateCI,
		dc.wCommRateMI,
		dc.wTotDefCommC,
		dc.wTotDefCommS,
		dc.wTotDefCommI,
		dc.wTotDefCommCI,
		dc.wTotDefCommMI,
		a.wC_Comm,
		a.wS_Comm,
		a.wI_Comm,
		a.wCI_Comm,
		a.wMI_Comm,
		a.wPlayType,
		a.wChipCode,
		a.wShowType,
		a.wCustType
	FROM (
		SELECT s.wSettleCompNo AS wCompNo,
			c.wCName,
			c.wDrinkGrp,
			c.wSortSeq,
			s.wCurrCode,
			ISNULL(s.wShowType,'') as wShowType,
			ISNULL(s.wCustType,'N') AS wCustType,
			SUM((s.wC_Comm + s.wS_Comm + s.wI_Comm + s.wCI_Comm + s.wMI_Comm)  * s.wFxRateDivideCurrToLocal / s.wFxRateCurrToLocal)  AS wTotComm,
			SUM((s.wC_Drink + s.wS_Drink + s.wI_Drink + s.wCI_Drink + s.wMI_Drink)) AS wTotDrink,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wC_Roll END)) AS wC_Roll,
			sum(s.wC_Comm  * s.wFxRateDivideCurrToLocal / s.wFxRateCurrToLocal) AS wC_Comm,
			SUM((CASE WHEN  s.wBonusType = 'BONUS' THEN 0 ELSE s.wS_Roll END)) AS wS_Roll,
			sum(s.wS_Comm  * s.wFxRateDivideCurrToLocal / s.wFxRateCurrToLocal) AS wS_Comm,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wI_Roll END)) AS wI_Roll,
			sum(s.wI_Comm  * s.wFxRateDivideCurrToLocal / s.wFxRateCurrToLocal) AS wI_Comm,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wCI_Roll END)) AS wCI_Roll,
			sum(s.wCI_Comm  * s.wFxRateDivideCurrToLocal / s.wFxRateCurrToLocal) AS wCI_Comm,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wMI_Roll END)) AS wMI_Roll,
			sum(s.wMI_Comm  * s.wFxRateDivideCurrToLocal / s.wFxRateCurrToLocal) AS wMI_Comm,
			s.wPlayType,
			s.wChipCode
			
		FROM #sSettleTranDtl s
		LEFT JOIN dbo.mCompany c
			ON c.wCompNo = s.wSettleCompNo
		LEFT JOIN dbo.mAgent m
			ON m.wAgentCodeIn = s.wAgentCodeIn
		LEFT JOIN #sCurrList u
			ON u.wCurr = s.wCurrCode
		WHERE s.wYearMth = @pYearMth
			AND s.wTranType = 'D'
			AND (
				(
					@pLineGrp = ''
					AND isnull(m.wLineGrp, '') NOT IN (
						SELECT wLineGrp
						FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
						WHERE wLineGrp != ''
						)
					AND isnull(m.wViewGrp, '') NOT IN (
						SELECT wLineGrp
						FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
						WHERE wLineGrp != ''
						)
					)
				OR (
					@pLineGrp != ''
					AND (
						m.wLineGrp = @pLineGrp
						OR m.wViewGrp = @pLineGrp
						)
					)
				)
			AND (
				@pCompNo = 0
				OR c.wCompNo = @pCompNo)
			AND ( c.wLocationGrp = @pLocationGrp or (@pLocationGrp = 'philip02'  and (c.wLocationGrp = 'philip02' or c.wLocationGrp = 'philip01')))

		GROUP BY s.wSettleCompNo,
			c.wCName,
			c.wDrinkGrp,
			c.wSortSeq,
			s.wCurrCode,
			s.wPlayType,
			s.wChipCode,
			ISNULL(s.wShowType,'') ,
			ISNULL(s.wCustType,'N') 
		) a
	LEFT JOIN TmpMthEndRolling ad
		ON ad.wCompNo = a.wCompNo 
		 AND a.wShowType = ad.wShowType AND a.wCustType = ad.wCustType 
		 AND (a.wPlayType = ad.wPlayType AND a.wChipCode = ad.wChipCode AND a.wCurrCode = ad.wCurrCode)
	LEFT JOIN TmpMthEndDefCommTotal dc
		ON dc.wCompNo = a.wCompNo 
		AND a.wShowType = dc.wShowType AND a.wCustType = dc.wCustType
		AND	(dc.wCurr =a.wCurrCode AND a.wPlayType = dc.wPlayType AND a.wChipCode = dc.wChipCode )
	LEFT JOIN TmpDiffRateCommList rd
		ON rd.wCompNo = a.wCompNo 
		AND a.wShowType = rd.wShowType AND a.wCustType = rd.wCustType
		AND	(rd.wCurr =a.wCurrCode AND a.wPlayType = rd.wPlayType)
	ORDER BY a.wDrinkGrp,
		a.wSortSeq

	-----------------------------------------------------------------------------------
	/*
	SELECT wReportType,
		wCName,
		wAgentCode_Old,
		wAgentCode,
		(CASE WHEN wRollTypeCode = 'C' THEN N'現金' 
				WHEN wRollTypeCode = 'I' THEN 'IOU' 
				WHEN wRollTypeCode = 'S' THEN N'股本' 
				WHEN wRollTypeCode = 'CI' THEN N'公U' 
				WHEN wRollTypeCode = 'MI' THEN N'月息' 
				END) AS wRollTypeDesc,
		wPlayType,
		wChipCode,
		wCurr,
		wRolling,
		wDefCommRate,
		wCommRate,
		wDefComm,
		wComm,
		wCommDiff,
		wCompNo,
		wAgentCodeIn,
		ml.wTitle as wPlayTypeName
	FROM #sDiffCommList	sd
	LEFT JOIN mLookup ml on sd.wPlayType = ml.wCode  and ml.wType = 'PLAYTYPE'
	WHERE ((
			@pShowDiffRateList = 'Y'
			AND wReportType = 'rRate_DiffList'
			)
		OR (
			@pShowDiffCommProblemList = 'Y'
			AND wReportType = 'rComm_DiffList'
			))
	ORDER BY wRid
	*/
	------------------------------------------------
	;WITH cteTotalRolling AS (
		-- Total 轉碼數
		SELECT 
			wCompNo, 
			wCurr, 
			wChipCode, 
			wPlayType, 
			CAST((wRoll_C + wRoll_S + wRoll_I + wRoll_CI + wRoll_MI) / @sBase AS NUMERIC(18, 4)) AS wRoll_Tot 
		FROM #sAgentRoll_Comp
	),
	cteComm_DiffList AS (
		SELECT 
		sd.wReportType,
		sd.wPlayType,
		sd.wChipCode,
		sd.wCurr,
		SUM(sd.wRolling) / @sBase AS wRolling,			
		SUM(sd.wCommDiff) AS wCommDiff,
		sd.wCompNo		
	FROM #sDiffCommList	sd		
	WHERE 
		sd.wReportType = 'rComm_DiffList'
	GROUP BY
		sd.wReportType,
		sd.wCompNo,
		sd.wCurr,
		sd.wPlayType,
		sd.wChipCode			
	)
	SELECT 
		dc.wCS_CompNo,
		dc.WCS_CName,
		dc.wCurr,
		dc.wChipCode,
		dc.wPlayType,
		dc.wCS_TotRoll AS wMthEnd_TotRoll,
		ISNULL(ctr.wRoll_Tot, 0) AS wTot_Toll,
		ISNULL(ctr.wRoll_Tot, 0) - dc.wCS_TotRoll AS wRoll_Diff,
		dc.wCS_TotComm AS wMthEnd_TotCom,
		dc.wCS_DiffRateComm,
		dc.wCS_TotDefComm,
		round(dc.wCS_CommDiff, 0) AS wCS_CommDiff,
		round(ISNULL(ccd.wCommDiff, 0), 0) AS wTot_CommDiff
	FROM #sDiffCommList dc
	LEFT JOIN cteTotalRolling ctr
		ON ctr.wCompNo = dc.wCS_CompNo
		AND ctr.wCurr = dc.wCurr
		AND ctr.wChipCode = dc.wChipCode
		AND ctr.wPlayType = dc.wPlayType
	LEFT JOIN cteComm_DiffList ccd
		ON ccd.wCompNo = dc.wCS_CompNo
		AND ccd.wCurr = dc.wCurr
		AND ccd.wChipCode = dc.wChipCode
		AND ccd.wPlayType = dc.wPlayType
	WHERE 
		dc.wReportType = 'rCompCommDiffSummary'
		AND 
		(	
			@pShowDiff = 'N'
			OR 
			(
				@pShowDiff = 'Y'
				AND 
					(ISNULL(ctr.wRoll_Tot, 0) - dc.wCS_TotRoll > 0
					OR round(dc.wCS_CommDiff, 0) - round(ISNULL(ccd.wCommDiff, 0), 0) > 0))
			)

	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList

	IF OBJECT_ID('tempdb..#sDiffCommList') IS NOT NULL
		DROP TABLE #sDiffCommList

	IF OBJECT_ID('tempdb..#sRateCheckList') IS NOT NULL
		DROP TABLE #sRateCheckList

	IF OBJECT_ID('tempdb..#sAgentRoll') IS NOT NULL
		DROP TABLE #sAgentRoll

	IF OBJECT_ID('tempdb..#sAgentRoll_Comp') IS NOT NULL
		DROP TABLE #sAgentRoll_Comp

	IF OBJECT_ID('tempdb..#sDefCommRate') IS NOT NULL
		DROP TABLE #sDefCommRate

	IF OBJECT_ID('tempdb..#sDefCommRate_Comp') IS NOT NULL
		DROP TABLE #sDefCommRate_Comp

	IF OBJECT_ID('tempdb..#sAgentCommRate') IS NOT NULL
		DROP TABLE #sAgentCommRate

	IF OBJECT_ID('tempdb..#sSettleTranDtl') IS NOT NULL
		DROP TABLE #sSettleTranDtl

	IF OBJECT_ID('tempdb..#sExcludeRollingCurr') IS NOT NULL
		DROP TABLE #sExcludeRollingCurr

END
GO
