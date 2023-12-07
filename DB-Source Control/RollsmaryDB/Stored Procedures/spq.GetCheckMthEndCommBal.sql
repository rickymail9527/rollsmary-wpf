SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCheckMthEndCommBal] (
	/*	
		exec dbo.spqCheckMthEndCommBal 0, '201404', 'N', 'N', '', '', 'mac01','Y','N'
		exec dbo.spqCheckMthEndCommBal 0, '201504', 'Y', 'Y', 
			'星|HKD|HKD||110;葡|HKD|HKD||115;威|HKD|HKD||110;濠30|HKD|HKD||110;M|HKD|HKD||110;M33|HKD|HKD||110;銀|HKD|HKD||110;銀2|HKD|HKD||110;蘭|HKD|HKD||115;季|HKD|HKD||110;凱2|HKD|HKD||125;凱1|HKD|HKD||125;金|HKD|HKD||110;沙|HKD|HKD||124;鉅|HKD|HKD||100;永1|HKD|HKD||100;永2|HKD|HKD||100;永3|HKD|HKD||100'
			,'', 'mac01','Y','Y'
		--- Other Line
		exec dbo.spqCheckMthEndCommBal 0, '201404', 'Y', 'Y', 
			'星|110;葡|115;威|110;濠|110;濠30|110;M|110;M33|110;銀|110;蘭|115;季|110;凱2|120;凱1|120;金|110;鉅|100;永1|100;永2|100;永3|100'
			,'Q', 'mac01','Y','N'
	*/
	@pCompNo INT,
	@pYearMth VARCHAR(6),
	@pShowDiffRateList VARCHAR(1), -- Show Comm Rate different with default setting
	@pShowDiffCommProblemList VARCHAR(1), -- Show 差額有問題之戶口 (sometime may be roundup problem, show all list)
	@pRateCheckList NVARCHAR(max), -- '星|124;葡|115' [ShortName|Comm Rate] 
	@pLineGrp NVARCHAR(10) = '',
	@pLocationGrp VARCHAR(15) = '',
	@pIsTryRun VARCHAR(1) = 'N',
	@pIsShowResultInOneGrid VARCHAR(1) = 'Y'
	)
AS
BEGIN
	SET NOCOUNT ON

	/* For edmx
	declare @sDiffCommList table (
		wRid int identity(1,1) primary key,
		wReportType varchar(30),
		---- For RATE & COMM DIFF
		---- Show 差額有問題之戶口 (Having Rolling but Commission Rate is zero) 
		---- Show Different commission Setting Use of Rolling Existed at this Period	
		wCName nvarchar(30),
		wAgentCode_Old nvarchar(20),
		wAgentCode nvarchar(20),
		wCompNo int,
		wAgentCodeIn VARCHAR(14),
		wRollTypeCode varchar(5),
		wRollTypeDesc nvarchar(10),
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wCurr varchar(3),
		wRolling NUMERIC(22,4) default 0,
		wCommRate NUMERIC(18,4) default 0,
		wDefCommRate NUMERIC(18,4) default 0,
		wComm NUMERIC(18,4) default 0,
		wDefComm NUMERIC(18,4) default 0,
		wCommDiff NUMERIC(18,4) default 0,
		---- For COMP SUMMARY
		---- Compare Month End Commission with Default Commission 
		wCS_CompNo int,
		WCS_CName nvarchar(30),
		wCS_TotRoll NUMERIC(22,4) default 0,
		wCS_TotComm NUMERIC(18,4) default 0,
		wCS_CommExDiff NUMERIC(18,4) default 0,
		wCS_DiffRateComm NUMERIC(18,4) default 0,
		wCS_TotDefComm NUMERIC(18,4) default 0,
		wCS_CommDiff NUMERIC(18,4) default 0,
		wCS_CommRateC NUMERIC(18,4) default 0, 
		wCS_CommRateS NUMERIC(18,4) default 0, 
		wCS_CommRateI NUMERIC(18,4) default 0,
		wCS_CommRateCI NUMERIC(18,4) default 0,
		wCS_CommRateMI NUMERIC(18,4) default 0,
		wCS_TotDefCommC NUMERIC(18,4) default 0, 
		wCS_TotDefCommS NUMERIC(18,4) default 0, 
		wCS_TotDefCommI NUMERIC(18,4) default 0, 
		wCS_TotDefCommCI NUMERIC(18,4) default 0,
		wCS_TotDefCommMI NUMERIC(18,4) default 0,
		wCS_C_Comm NUMERIC(18,4) default 0, 
		wCS_S_Comm NUMERIC(18,4) default 0, 
		wCS_I_Comm NUMERIC(18,4) default 0, 
		wCS_CI_Comm NUMERIC(18,4) default 0,
		wCS_MI_Comm NUMERIC(18,4) default 0,
		wShowType VARCHAR(3),
		wPlayTypeName nvarchar(30),
		wCustType CHAR(1)
    );
	Select * from @sDiffCommList;return;
	--*/

	CREATE TABLE #sCurrList (
		wCurr VARCHAR(3),
		wCName NVARCHAR(20),
		wEName NVARCHAR(20),
		wFxRate NUMERIC(12,6) DEFAULT 0,
		wFxRateDivide NUMERIC(12,6) DEFAULT 0,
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
		wAgentCodeIn VARCHAR(14),
		wRollTypeCode VARCHAR(5),
		wRollTypeDesc NVARCHAR(10),
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wCurr VARCHAR(3),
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
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wCurr VARCHAR(3),
		wCheckCommRate NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #sAgentRoll (
		wCompNo INT,
		wAgentCodeIn VARCHAR(14),
		wRollTypeCode VARCHAR(5),
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wCurr VARCHAR(3),
		wRolling NUMERIC(22, 4) DEFAULT 0,
		wCommRate NUMERIC(18, 6) DEFAULT 0, -- for BPlay
		wComm NUMERIC(18, 4) DEFAULT 0, -- for BPlay
		wShowType VARCHAR(3),
		wCustType Char(1) ,
		);

	CREATE TABLE #sAgentRoll_Comp (
		wCompNo INT,
		wDrinkGrp INT,
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wCurr VARCHAR(3),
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
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wCurr VARCHAR(3),
		wRollTypeCode VARCHAR(5),
		wDefCommRate NUMERIC(18, 4) DEFAULT 0,
		wDefDrinkRate NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #sDefCommRate_Comp (
		wCompNo INT,
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wCurr VARCHAR(3),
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
		wAgentCodeIn VARCHAR(14),
		wRollTypeCode NVARCHAR(10),
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wCurr VARCHAR(3),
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
		[wSettleTranNo] [varchar](15),
		[wYearMth] [varchar](6),
		[wDate] [datetime],
		[wCurDateTime] [datetime],
		[wShift] [char](1),
		[wSettleType] [varchar](1),
		[wSettleCompNo] [int],
		[wAgentCodeIn] [varchar](14),
		[wDnAgentCodeIn] [varchar](14),
		[wCurrCode] [varchar](3),
		[wCurrCodeLocal] [varchar](3),
		[wFxRateCurrToLocal] [numeric](12,6),
		[wFxRateDivideCurrToLocal] [numeric](12,6),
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
		[wUpdDt] [datetime],
		[wCurTotExp_Card] [numeric](18, 4),
		[wDrinkGrp] [int],
		[wSettleLevel] [int],
		[wSettleLineGrp] [nvarchar](10),
		[wBonusType] [varchar](10),
		[wCondition] [varchar](5),
		[wCurTotDrinkRemain] [numeric](18, 4),
		[wDrinkToCashRate] [numeric](18, 4),
		[wLocationGrp] [nvarchar](15),
		[wCurTotExp_Org] [numeric](18, 4),
		[wCurTotExp_CardOrg] [numeric](18, 4),
		[wCurTotExpFxRate] [numeric](12,6),
		[wGlobalPointUse_InHKD] [numeric](18, 4),
		[wGlobalPointUse_InForeignCurr] [numeric](18, 4),
		[wGlobalPointFxRateToLocal] [numeric](12,6),
		[wFxRateCurrToHKD] [numeric](12,6),
		[wFxRateDivideCurrToHKD] [numeric](12,6),
		[wCommissionCutoffHKD] [numeric](18, 4),
		[wPlayType] [varchar](10),
		[wChipCode] [varchar](10),
		[wShowType] [varchar](3),
		[wCustType] [char](1),
		
		)

	CREATE TABLE #sExcludeRollingCurr (wCurrCode NVARCHAR(10));

	-----------------------------------------------------------------------------------	
	DECLARE @sYear VARCHAR(4),
		@sMonth VARCHAR(2),
		@sBase INT,
		@sDefaultMainCompNo INT

	SET @sBase = 10000;
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	SET @sYear = LEFT(@pYearMth, 4);
	SET @sMonth = RIGHT(@pYearMth, 2)

	---- IF 卡卡灣, exclude all PHP Rolling
	IF (@pLocationGrp = 'philip01')
	BEGIN
		INSERT INTO #sExcludeRollingCurr (wCurrCode)
		SELECT 'PHP'
	END

	-----------------------------------------------------------------------------------
	--- Get Check Rate List
	IF @pRateCheckList != ''
	BEGIN
		INSERT INTO #sRateCheckList (wItem)
		SELECT item
		FROM dbo.fnSplit(@pRateCheckList, ';')

		--Update #sRateCheckList Set 
		--		wCompNo = c.wCompNo,
		--		wCheckCommRate = substring(wItem, (select PATINDEX('%|%', wItem)) +1 ,10)
		--	From #sRateCheckList rc left join
		--		mCompany c on c.wShortName = substring(wItem, 1, (select PATINDEX('%|%', wItem)) - 1)
		--	Where witem is not null
		UPDATE #sRateCheckList
		SET wCompNo = c.wCompNo
		FROM #sRateCheckList rc
		LEFT JOIN mCompany c
			ON c.wShortName = substring(wItem, 1, (
						SELECT PATINDEX('%|%', wItem)
						) - 1)
		WHERE witem IS NOT NULL

		DECLARE @sCompNo INT
		DECLARE @sItem NVARCHAR(MAX)
		DECLARE @sPlayType VARCHAR(10)
		DECLARE @sChipCode VARCHAR(10)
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
			SELECT @sPlayType = [4],
				@sChipCode = [2],
				@sCurr = [3],
				@sCheckCommRate = [5]
			FROM (
				SELECT item,
					wRecNum
				FROM cteItem ci
				) AS SourceTable
			PIVOT(MAX(item) FOR wRecNum IN ([1], [2], [3], [4], [5])) AS PivotTable

			UPDATE rcl
			SET wChipCode = @sChipCode,
				wCurr = @sCurr,
				wPlayType = @sPlayType,
				wCheckCommRate = @sCheckCommRate
			FROM #sRateCheckList rcl
			WHERE wCompNo = @sCompNo

			FETCH NEXT
			FROM LoopComp
			INTO @sCompNo,
				@sItem
		END

		CLOSE LoopComp;

		DEALLOCATE LoopComp;
	END

 --select * from #sRateCheckList;return;
	-----------------------------------------------------------------------------------	
	--- Get Currency FxRate (default Setting & Period Setting)
	DECLARE @sDefaultCurr VARCHAR(3)

	SET @sDefaultCurr = isnull((
				SELECT TOP 1 wCurrCode
				FROM mCompany
				WHERE wCompNo = @sDefaultMainCompNo
				), '')

	INSERT INTO #sCurrList
	EXEC dbo.spqGetCurrList '',
		@sDefaultCurr,
		@pYearMth,
		''

	-----------------------------------------------------------------------------------
	-- Find Agent Rolling (A數)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1),
			@sUseArcheSettleItemSet VARCHAR(1),
			@sUseArcheSettleTran_TryRun VARCHAR(1),
			@sUseArcheSettleTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT; 	

	SET @sTable = 'eSettleItemSet';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleItemSet OUTPUT; 	

	SET @sTable = 'eSettleTran_TryRun';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT; 	

	SET @sTable = 'eSettleTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran OUTPUT; 	

	;With cteAllRollTran AS
	(
		Select RowID,wAgentCodeIn, wTranNo, wCompNo, wPlayType, wChipCode, wCurrCode, wCustType, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y' AND wIsCheckOutSettle = 'N' AND ISNULL(wProgramCentreRID, 0) = 0
		UNION ALL
		Select RowID,wAgentCodeIn, wTranNo, wCompNo, wPlayType, wChipCode, wCurrCode, wCustType, wShowType  from dbo.eRollTran WITH (nolock) WHERE wIsCheckOutSettle = 'N' AND ISNULL(wProgramCentreRID, 0) = 0
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wFxRateChip, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wFxRateChip, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	), cteAllRollTranDtlRatio AS (
		 SELECT wRollTypeCode, wRollRatio, wReferRID FROM dbo.eRollTranDtlRatio AS ertdr
		 UNION ALL
		 SELECT wRollTypeCode, wRollRatio, wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArcheRollTran = 'Y'
	)
	INSERT INTO #sAgentRoll
	SELECT t.wCompNo,
		t.wAgentCodeIn,
		rr.wRollTypeCode,
		t.wPlayType,
		t.wChipCode,
		t.wCurrCode,
		SUM(rr.wRollRatio * isnull(rd.wFxRateChip, 1)) AS wRolling,
		NULL AS wCommRate,
		NULL AS wComm,
		isnull(t.wShowType, ''),
		ISNULL(t.wCustType,'N')
	FROM cteAllRollTranDtl rd
	INNER JOIN cteAllRollTran t
		ON t.wTranNo = rd.wTranNo
	INNER JOIN cteAllRollTranDtlRatio rr
		ON rr.wReferRID = rd.RowID
	INNER JOIN mAgent m
		ON m.wAgentCodeIn = t.wAgentCodeIn
	INNER JOIN mCompany c
		ON c.wCompNo = t.wCompNo
			AND ( c.wLocationGrp = @pLocationGrp or (@pLocationGrp = 'philip02'  and (c.wLocationGrp = 'philip02' or c.wLocationGrp = 'philip01')))
	WHERE rd.wYear = @sYear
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
		AND t.wCurrCode NOT IN (
			SELECT wCurrCode
			FROM #sExcludeRollingCurr
			)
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

	-----
	-- Rolling (B/BX數)
	/*
	;With cteBPlayComm as (
		Select bpd.wCompNo, bpd.wAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('','CM') THEN 'C' ELSE bpd.wCapitalType END) as wRollTypeCode, 
				rt.wChipCode, bpd.wCapitalCurrCode as wCurr, rd.wFxRateChip, (bps.wCommRate * 100) as wCommRate, sum(isnull(bps.wCapitalCommission,0)) as wComm, isnull(rt.wShowType, '') as wShowType, 
				bpd.wBPlayTranRID
			From eBPlayTranSettle bps
				inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
				inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID			
				inner join eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
				inner join eRollTran rt on rt.wTranNo = rd.wTranNo
				inner join mCompany lc on lc.wCompNo= rt.wCompNo
				Left Join mAgent m on m.wAgentCodeIn = rt.wAgentCodeIn		
			Where bps.wRollTranYearMth = @sYear + @sMonth 
					And ((ISNULL(rt.wShowType,'')='B' And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
					And ((@pLineGrp = '' 
							And m.wLineGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
							And m.wViewGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
						  ) 
						 Or
						 (@pLineGrp != '' And (m.wLineGrp=@pLineGrp Or m.wViewGrp=@pLineGrp))
						)
					And (@pCompNo = 0 or rt.wCompNo=@pCompNo)
					And ((ISNULL(rt.wShowType,'')='B' And bps.wType='MTHCOMM') Or
						 (ISNULL(rt.wShowType,'')='BX' And bps.wType In ('CUST','MTHCOMM')))
					And lc.wLocationGrp = @pLocationGrp
					And rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
			Group by bpd.wCompNo, bpd.wAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('','CM') THEN 'C' ELSE bpd.wCapitalType END),
						rt.wChipCode, bpd.wCapitalCurrCode, bps.wCommRate, isnull(rt.wShowType, ''), bpd.wBPlayTranRID
	)
	Insert into #sAgentRoll
		Select bpc.wCompNo, bpc.wAgentCodeIn, bpc.wRollTypeCode, bpc.wCurr, (bp.wRolling * bpc.wFxRateChip) as wRolling, bpc.wCommRate, bpc.wComm, bpc.wShowType
			from cteBPlayComm bpc
			inner join eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID
	*/
	-- Rolling base on CompNo
	INSERT INTO #sAgentRoll_Comp
	SELECT s1.wCompNo,
		c.wDrinkGrp,
		s1.wPlayType,
		s1.wChipCode,
		s1.wCurr,
		s1.wShowType,
		c.wSortSeq,
		max(isnull([C], 0)) AS wRoll_C,
		max(isnull([S], 0)) AS wRoll_S,
		max(isnull([I], 0)) AS wRoll_I,
		max(isnull([CI], 0)) AS wRoll_CI,
		max(isnull([MI], 0)) AS wRoll_MI,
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
	LEFT JOIN mCompany c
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
	   SELECT wCompNo, wPlayType, wChipCode, wCurrCode, wRollTypeCode, wType, wLineGrp, wEffectYearMth, wExpireYearMth,
		wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02,
		wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02
	   FROM dbo.eSettleItemSet AS esis
	   UNION ALL
	   SELECT wCompNo, wPlayType, wChipCode, wCurrCode, wRollTypeCode, wType, wLineGrp, wEffectYearMth, wExpireYearMth,
		wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02,
		wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02 
	   FROM arch.vwSettleItemSet AS vsis WHERE @sUseArcheSettleItemSet = 'Y'
	)
	INSERT INTO #sDefCommRate
	SELECT wCompNo,
		wPlayType ,
		wChipCode ,
		wCurrCode ,
		wRollTypeCode,
		(wCompCommRate + wCommRate01 + wCommRate02 + wCommRate03 + wCommRate04 + wCommRate05 + wCommRate06 + wCommRate07 + wCommRate08 + wCommRate09 + wCommRate10 + wIntroCommRate01 + wIntroCommRate02) AS wDefCommRate,
		(wCompDrinkRate + wDrinkRate01 + wDrinkRate02 + wDrinkRate03 + wDrinkRate04 + wDrinkRate05 + wDrinkRate06 + wDrinkRate07 + wDrinkRate08 + wDrinkRate09 + wDrinkRate10 + wIntroDrinkRate01 + wIntroDrinkRate02) AS wDefDrinkRate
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
	UPDATE dc
	SET wDefCommRate = rc.wCheckCommRate
	FROM #sDefCommRate dc
	INNER JOIN #sRateCheckList rc
		ON rc.wCompNo = dc.wCompNo AND
		
		((SELECT Count(*) FROM dbo.fnGetManilaLocationGrp() fgmlg WHERE fgmlg.wLocationGrp = @pLocationGrp ) = 0
		
		OR 
		(ISNULL(rc.wChipCode,'') = ISNULL(dc.wChipCode,'') AND ISNULL(rc.wCurr,'') = ISNULL(dc.wCurr,'') And ISNULL(rc.wPlayType,'') = ISNULL(dc.wPlayType,''))
		)

	-- Default Commission base on Company
	INSERT INTO #sDefCommRate_Comp
	        ( wCompNo ,
	          wPlayType ,
	          wChipCode ,
	          wCurr ,
	          wCommRateC ,
	          wCommRateS ,
	          wCommRateI ,
	          wCommRateCI ,
	          wCommRateMI ,
	          wDrinkRateC ,
	          wDrinkRateS ,
	          wDrinkRateI ,
	          wDrinkRateCI ,
	          wDrinkRateMI
	        )
	SELECT wCompNo,
		wPlayType,
		wChipCode,
		wCurr,
		max(isnull([C], 0)) AS wCommRateC,
		max(isnull([S], 0)) AS wCommRateS,
		max(isnull([I], 0)) AS wCommRateI,
		max(isnull([CI], 0)) AS wCommRateCI,
		max(isnull([MI], 0)) AS wCommRateMI,
		max(isnull([C_D], 0)) AS wDrinkRateC,
		max(isnull([S_D], 0)) AS wDrinkRateS,
		max(isnull([I_D], 0)) AS wDrinkRateI,
		max(isnull([CI_D], 0)) AS wDrinkRateCI,
		max(isnull([MI_D], 0)) AS wDrinkRateMI
	FROM (
		SELECT wCompNo,
			wPlayType,
			wChipCode,
			wCurr,
			wRollTypeCode,
			(wRollTypeCode + '_D') AS wRollTypeCode_D,
			wDefCommRate AS wCommRate,
			wDefDrinkRate AS wDrinkRate
		FROM #sDefCommRate
		) AS p
	pivot(max(wCommRate) FOR wRollTypeCode IN ([C], [S], [I], [CI], [MI])) AS s1
	pivot(max(wDrinkRate) FOR wRollTypeCode_D IN ([C_D], [S_D], [I_D], [CI_D], [MI_D])) AS s2
	GROUP BY wCompNo,wPlayType,wChipCode,wCurr

	-----------------------------------------------------------------------------------
	-- Agent Commission Rate List
	;WITH cteAllSettleItemSet AS (
	   SELECT wCompNo, wPlayType, wChipCode, wCurrCode, wRollTypeCode, wType, wLineGrp, wEffectYearMth, wExpireYearMth, wAgentCodeIn, wStatus,
		wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02,
		wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02
	   FROM dbo.eSettleItemSet AS esis
	   UNION ALL
	   SELECT wCompNo, wPlayType, wChipCode, wCurrCode, wRollTypeCode, wType, wLineGrp, wEffectYearMth, wExpireYearMth, wAgentCodeIn, wStatus,
		wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02,
		wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02 
	   FROM arch.vwSettleItemSet AS vsis WHERE @sUseArcheSettleItemSet = 'Y'
	)
	INSERT INTO #sAgentCommRate
	SELECT r.wCompNo,
		r.wAgentCodeIn,
		r.wPlayType,
		r.wChipCode,
		r.wRollTypeCode,
		r.wCurr,
		r.wShowType,
		r.wRolling,
		(CASE WHEN r.wShowType = '' THEN isnull((wCompCommRate + wCommRate01 + wCommRate02 + wCommRate03 + wCommRate04 + wCommRate05 + wCommRate06 + wCommRate07 + wCommRate08 + wCommRate09 + wCommRate10 + wIntroCommRate01 + wIntroCommRate02), 0) ELSE r.wCommRate END) AS wCommRate,
		(CASE WHEN r.wShowType = '' THEN isnull((wCompDrinkRate + wDrinkRate01 + wDrinkRate02 + wDrinkRate03 + wDrinkRate04 + wDrinkRate05 + wDrinkRate06 + wDrinkRate07 + wDrinkRate08 + wDrinkRate09 + wDrinkRate10 + wIntroDrinkRate01 + wIntroDrinkRate02), 0) ELSE 0 END) AS wDrinkRate,
		(CASE WHEN r.wShowType = '' THEN r.wRolling * (isnull((wCompCommRate + wCommRate01 + wCommRate02 + wCommRate03 + wCommRate04 + wCommRate05 + wCommRate06 + wCommRate07 + wCommRate08 + wCommRate09 + wCommRate10 + wIntroCommRate01 + wIntroCommRate02), 0) / @sBase) ELSE r.wComm END) AS wComm,
		(CASE WHEN r.wShowType = '' THEN r.wRolling * (isnull((wCompDrinkRate + wDrinkRate01 + wDrinkRate02 + wDrinkRate03 + wDrinkRate04 + wDrinkRate05 + wDrinkRate06 + wDrinkRate07 + wDrinkRate08 + wDrinkRate09 + wDrinkRate10 + wIntroDrinkRate01 + wIntroDrinkRate02), 0) / @sBase) ELSE 0 END) AS wDrink,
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
				(ISNULL(r.wChipCode,'') = ISNULL(s.wChipCode,'') AND ISNULL(r.wCurr,'') = ISNULL(s.wCurrCode,'') And ISNULL(r.wPlayType,'') = ISNULL(s.wPlayType,''))
			)
			AND s.wStatus = 'C'

	--select * from #sAgentRoll ac where ac.wCompNo=@pCompNo And ac.wAgentCodeIn='5000015988';
	--select * from eSettleItemSet s where s.wCompNo=@pCompNo And s.wAgentCodeIn='5000015988' 
	--	And s.wType!='D' And s.wLineGrp='' And (s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)) And s.wStatus='C'
	--select * from #sAgentCommRate ac where ac.wCompNo=@pCompNo And ac.wAgentCodeIn='5000015988';
	-----------------------------------------------------------------------------------
	IF (@pIsTryRun = 'Y')
	BEGIN
		;WITH cteAllSettleTranDtl_TryRun AS (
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
			wMI_CommRate,
			wMI_DrinkRate,
			wMI_RollOrg,
			wMI_Comm,
			wMI_Drink,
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
			wFxRateCurrToHKD,
			wFxRateDivideCurrToHKD,
			wCommissionCutoffHKD,
			wPlayType,
			wChipCode,
			wShowType,
			wCustType 
			FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			UNION ALL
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
			wMI_CommRate,
			wMI_DrinkRate,
			wMI_RollOrg,
			wMI_Comm,
			wMI_Drink,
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
			wFxRateCurrToHKD,
			wFxRateDivideCurrToHKD,
			wCommissionCutoffHKD,
			wPlayType,
			wChipCode,
			wShowType,
			wCustType  
			FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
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
			wMI_CommRate,
			wMI_DrinkRate,
			wMI_RollOrg,
			wMI_Comm,
			wMI_Drink,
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
			wFxRateCurrToHKD,
			wFxRateDivideCurrToHKD,
			wCommissionCutoffHKD,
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
		;WITH cteAllSettleTranDtl AS (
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
			wMI_CommRate,
			wMI_DrinkRate,
			wMI_RollOrg,
			wMI_Comm,
			wMI_Drink,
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
			wFxRateCurrToHKD,
			wFxRateDivideCurrToHKD,
			wCommissionCutoffHKD,
			wPlayType,
			wChipCode,
			wShowType,
			wCustType 
			FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			UNION ALL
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
			wMI_CommRate,
			wMI_DrinkRate,
			wMI_RollOrg,
			wMI_Comm,
			wMI_Drink,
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
			wFxRateCurrToHKD,
			wFxRateDivideCurrToHKD,
			wCommissionCutoffHKD,
			wPlayType,
			wChipCode,
			wShowType,
			wCustType 
			FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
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
			wMI_CommRate,
			wMI_DrinkRate,
			wMI_RollOrg,
			wMI_Comm,
			wMI_Drink,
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
			wFxRateCurrToHKD,
			wFxRateDivideCurrToHKD,
			wCommissionCutoffHKD,
			wPlayType,
			wChipCode,
			wShowType,
			wCustType
		FROM cteAllSettleTranDtl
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
		(CASE WHEN isnull(wAgentCode_Old, '') = '' THEN wAgentCode ELSE wAgentCode_Old END),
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
			AND 
			((SELECT Count(*) FROM dbo.fnGetManilaLocationGrp() fgmlg WHERE fgmlg.wLocationGrp = @pLocationGrp ) = 0
		
				OR 
			(ISNULL(ac.wChipCode,'') = ISNULL(dc.wChipCode,'') AND ISNULL(ac.wCurr,'') = ISNULL(dc.wCurr,'') And ISNULL(ac.wPlayType,'') = ISNULL(dc.wPlayType,''))
			)
	LEFT JOIN mCompany c
		ON c.wCompNo = ac.wCompNo
	LEFT JOIN mAgent m
		ON m.wAgentCodeIn = ac.wAgentCodeIn
	LEFT JOIN #sRateCheckList cr
		ON cr.wCompNo = ac.wCompNo
		AND 
			((SELECT Count(*) FROM dbo.fnGetManilaLocationGrp() fgmlg WHERE fgmlg.wLocationGrp = @pLocationGrp ) = 0
		
				OR 
			(ISNULL(ac.wChipCode,'') = ISNULL(cr.wChipCode,'') AND ISNULL(ac.wCurr,'') = ISNULL(cr.wCurr,'') And ISNULL(ac.wPlayType,'') = ISNULL(cr.wPlayType,''))
			)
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


	SELECT * FROM #sDiffCommList
	-----------------------------------------------------------------------------------
	/**********************************************************************************/
	--- Show 差額有問題之戶口 (Having Rolling but Commission Rate is zero)
	IF (@pShowDiffCommProblemList = 'Y')
	BEGIN
		--- Get Currency FxRate (default Setting & Period Setting)
			;

		WITH TmpSettle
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
				sum((d.wC_Comm + d.wI_Comm + d.wS_Comm + d.wCI_Comm + d.wMI_Comm)*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal) AS wTotComm,
				sum(d.wC_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal) AS wC_TotComm,
				sum(d.wI_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal) AS wI_TotComm,
				sum(d.wS_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal) AS wS_TotComm,
				sum(d.wCI_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal) AS wCI_TotComm,
				sum(d.wMI_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal) AS wMI_TotComm,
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
			AND
				((SELECT Count(*) FROM dbo.fnGetManilaLocationGrp() fgmlg WHERE fgmlg.wLocationGrp = @pLocationGrp ) = 0
		
				OR 
				(ISNULL(r.wChipCode,'') = ISNULL(d.wChipCode,'') AND ISNULL(r.wCurr,'') = ISNULL(d.wCurrCode,'') And ISNULL(r.wPlayType,'') = ISNULL(d.wPlayType,''))
				)
			WHERE d.wYearMth = @pYearMth
				AND d.wTranType = 'D'
				AND d.wSettleLineGrp = ''
				AND (
					@pCompNo = 0
					OR d.wSettleCompNo = @pCompNo
					)
				AND (d.wSettleLineGrp = @pLineGrp)
			GROUP BY wSettleCompNo,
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
			LEFT JOIN mCompany c
				ON c.wCompNo = s.wSettleCompNo
			LEFT JOIN mAgent m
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
			LEFT JOIN mCompany c
				ON c.wCompNo = s.wSettleCompNo
			LEFT JOIN mAgent m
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
			LEFT JOIN mCompany c
				ON c.wCompNo = s.wSettleCompNo
			LEFT JOIN mAgent m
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
			LEFT JOIN mCompany c
				ON c.wCompNo = s.wSettleCompNo
			LEFT JOIN mAgent m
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
			LEFT JOIN mCompany c
				ON c.wCompNo = s.wSettleCompNo
			LEFT JOIN mAgent m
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
		LEFT JOIN mCompany c
			ON c.wCompNo = ts.wCompNo
		LEFT JOIN mAgent m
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
			SELECT wAgentCodeIn,
				wCurr
			FROM #sDiffCommList c
			WHERE wReportType = 'rComm_DiffList'
			) cd
			ON cd.wAgentCodeIn = rd.wAgentCodeIn
				AND cd.wCurr = rd.wCurr
		WHERE rd.wReportType = 'rRate_DiffList';
			/*	
			Select s.wSettleCompNo, c.wCName, s.wDnAgentCodeIn, m.wAgentCode, s.wCurrCode, (s.wC_Roll+s.wI_Roll+s.wS_Roll+s.wCI_Roll) as wTotRoll,
				   s.wTotComm, (s.wC_Comm_Def+s.wI_Comm_Def+s.wS_Comm_Def+s.wCI_Comm_Def) as wTotComm_Def, wFxRateDivide,
				   s.wC_CommRate, s.wI_CommRate, s.wS_CommRate, s.wCI_CommRate,
				   s.wC_CommRateDef, s.wI_CommRateDef, s.wS_CommRateDef, s.wCI_CommRateDef
			From TmpSettle s
				 Left Join mCompany c on c.wCompNo = s.wSettleCompNo
				 Left Join mAgent m on m.wAgentCodeIn = s.wDnAgentCodeIn
			Where ((s.wC_Roll <>0 And s.wC_CommRate <=0) or (s.wI_Roll <>0 And s.wI_CommRate <=0) or 
				  (s.wS_Roll <>0 And s.wS_CommRate <=0) or (s.wCI_Roll <>0 And s.wCI_CommRate <=0) or
				  (s.wC_TotComm <> s.wC_Comm_Def or s.wI_TotComm <> s.wI_Comm_Def or s.wS_TotComm <> s.wS_Comm_Def or s.wCI_TotComm <> s.wCI_Comm_Def))
				  And (@pCompNo =0 Or s.wSettleCompNo=@pCompNo)
			Order by c.wDrinkGrp, c.wSortSeq, m.wShareGrp, m.wSort2
		*/
	END
			--select * from #sDiffCommList s where s.wCompNo=@pCompNo And wAgentCodeIn='1600032478';return;
			--select * from #sRateCheckList
			-----------------------------------------------------------------------------------		
			/**********************************************************************************/
			-- Calculate Default Commission

			
			;

	WITH TmpMthEndDefComm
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
			AND
			((SELECT Count(*) FROM dbo.fnGetManilaLocationGrp() fgmlg WHERE fgmlg.wLocationGrp = @pLocationGrp ) = 0
		
				OR 
			(ISNULL(r.wChipCode,'') = ISNULL(s.wChipCode,'') AND ISNULL(r.wCurr,'') = ISNULL(s.wCurr,'') And ISNULL(r.wPlayType,'') = ISNULL(s.wPlayType,''))
			)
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
			sum(wC_Roll + wS_Roll + wI_Roll + wCI_Roll + wMI_Roll) / @sBase AS wTotRoll
		FROM #sSettleTranDtl d
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = d.wAgentCodeIn
		WHERE wYearMth = @pYearMth
			AND wTranType = 'D'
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
				OR d.wSettleCompNo = @pCompNo
				)
		GROUP BY d.wSettleCompNo,d.wPlayType,d.wChipCode,d.wCurrCode,isnull(d.wShowType, ''),ISNULL(d.wCustType,'N') 
		)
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
		ad.wTotRoll,
		a.wTotComm,
		dc.wCommExDiff,
		isnull(rd.wDiffRateComm, 0) AS wDiffRateComm,
		dc.wTotDefComm,
		(a.wTotComm - (dc.wTotDefComm + dc.wCommExDiff + isnull(rd.wDiffRateComm, 0))) AS wCommDiff,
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
		SELECT wSettleCompNo AS wCompNo,
			c.wCName,
			c.wDrinkGrp,
			c.wSortSeq,
			s.wCurrCode,
			ISNULL(s.wShowType,'') as wShowType,
			ISNULL(s.wCustType,'N') AS wCustType,
			SUM((wC_Comm + wS_Comm + wI_Comm + wCI_Comm + wMI_Comm)  * wFxRateDivideCurrToLocal / wFxRateCurrToLocal)  AS wTotComm,
			SUM((wC_Drink + wS_Drink + wI_Drink + wCI_Drink + wMI_Drink)) AS wTotDrink,
			--SUM((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)-round(((wC_Comm+wS_Comm+wI_Comm+wCI_Comm) * u.wFxRateDivide),0)) as wCommExDiff,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wC_Roll END)) AS wC_Roll,
			sum(s.wC_Comm  * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wC_Comm,
			SUM((CASE WHEN  s.wBonusType = 'BONUS' THEN 0 ELSE s.wS_Roll END)) AS wS_Roll,
			sum(s.wS_Comm  * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wS_Comm,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wI_Roll END)) AS wI_Roll,
			sum(s.wI_Comm  * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wI_Comm,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wCI_Roll END)) AS wCI_Roll,
			sum(s.wCI_Comm  * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wCI_Comm,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wMI_Roll END)) AS wMI_Roll,
			sum(s.wMI_Comm  * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wMI_Comm,
			s.wPlayType,
			s.wChipCode
			
		FROM #sSettleTranDtl s
		LEFT JOIN mCompany c
			ON c.wCompNo = s.wSettleCompNo
		LEFT JOIN mAgent m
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
				OR c.wCompNo = @pCompNo
				)
			AND c.wLocationGrp = @pLocationGrp
		GROUP BY wSettleCompNo,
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
		 AND
			(
			 --@pLocationGrp != 'philip02' 
		
				--OR 
		 (a.wPlayType = ad.wPlayType AND a.wChipCode = ad.wChipCode AND a.wCurrCode = ad.wCurrCode))
	LEFT JOIN TmpMthEndDefCommTotal dc
		ON dc.wCompNo = a.wCompNo 
		AND a.wShowType = dc.wShowType AND a.wCustType = dc.wCustType
		AND
			( 
			--@pLocationGrp != 'philip02' 
		
			--	OR  
				(dc.wCurr =a.wCurrCode AND a.wPlayType = dc.wPlayType AND a.wChipCode = dc.wChipCode )
				)
	LEFT JOIN TmpDiffRateCommList rd
		ON rd.wCompNo = a.wCompNo 
		AND a.wShowType = rd.wShowType AND a.wCustType = rd.wCustType
		AND
			( 
			--@pLocationGrp != 'philip02' 
		
			--	OR 
				( rd.wCurr =a.wCurrCode AND a.wPlayType = rd.wPlayType AND a.wChipCode = rd.wChipCode )
				)
	ORDER BY a.wDrinkGrp,
		a.wSortSeq
		
	/*
			Select wSettleCompNo as wCompNo, c.wCName, c.wDrinkGrp, c.wSortSeq,
				SUM((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)) as wTotComm, 
				SUM(round(((wC_Comm+wS_Comm+wI_Comm+wCI_Comm) / u.wFxRateDivide),0)),
				SUM((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)-round(((wC_Comm+wS_Comm+wI_Comm+wCI_Comm) / u.wFxRateDivide),0)) as wCommExDiff,
				SUM(round((wC_Drink+wS_Drink+wI_Drink+wCI_Drink) / u.wFxRateDivide,0)) as wTotDrink,
				SUM((CASE WHEN s.wBonusType='BONUS' THEN 0 ELSE s.wC_Roll END)) as wC_Roll, sum(s.wC_Comm) as wC_Comm,
				SUM((CASE WHEN s.wBonusType='BONUS' THEN 0 ELSE s.wS_Roll END)) as wS_Roll, sum(s.wS_Comm) as wS_Comm,
				SUM((CASE WHEN s.wBonusType='BONUS' THEN 0 ELSE s.wI_Roll END)) as wI_Roll, sum(s.wI_Comm) as wI_Comm,
				SUM((CASE WHEN s.wBonusType='BONUS' THEN 0 ELSE s.wCI_Roll END)) as wCI_Roll, sum(s.wCI_Comm) as wCI_Comm
			from #sSettleTranDtl s	
				Left Join mCompany c on c.wCompNo=s.wSettleCompNo
				Left Join mAgent m on m.wAgentCodeIn =s.wAgentCodeIn  
				Left Join #sCurrList u on u.wCurr = s.wCurrCode				
			Where s.wYearMth = @pYearMth and s.wTranType ='D'
				And ((@pLineGrp = '' 
						And m.wLineGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
						And m.wViewGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
					  ) 
					 Or
					 (@pLineGrp != '' And (m.wLineGrp=@pLineGrp Or m.wViewGrp=@pLineGrp))
					)
				And (@pCompNo = 0 or c.wCompNo=@pCompNo)
				And c.wLocationGrp = @pLocationGrp				
			Group by s.wSettleCompNo, c.wCName, s.wDnAgentCodeIn, s.wCurrCode, s.wFxRateCurrToLocal , s.wFxRateDivideCurrToLocal, c.wDrinkGrp, c.wSortSeq
		*/
	-----------------------------------------------------------------------------------
	IF (@pIsShowResultInOneGrid = 'Y')
	BEGIN
		SELECT *,ml.wTitle as wPlayTypeName
		FROM #sDiffCommList sd
		LEFT JOIN mLookup ml on sd.wPlayType = ml.wCode  and ml.wType = 'PLAYTYPE'
	END
	ELSE
	BEGIN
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
		WHERE (
				@pShowDiffRateList = 'Y'
				AND wReportType = 'rRate_DiffList'
				)
			OR (
				@pShowDiffCommProblemList = 'Y'
				AND wReportType = 'rComm_DiffList'
				)
		ORDER BY wRid

		------------------------------------------------
		SELECT wCS_CompNo,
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
			wCS_MI_Comm
		FROM #sDiffCommList
		WHERE wReportType = 'rCompCommDiffSummary'
			------------------------------------------------
			--if (@pRateCheckList != '') begin
			--	 return;
			--end
	END

	/*
	-----------------------------------------------------------------------------------------------------
	/****** Use to check if commission 差額 have problem after deduct 與預設不同差額 ***/
		declare @pYearMth nvarchar(6)='201405'
	declare @pLineGrp nvarchar(6)=''
	declare @pLocationGrp nvarchar(6)='mac01'
	declare @pCompNo int=23
	Select s.wSettleCompNo as wCompNo, s.wDnAgentCodeIn, s.wCurrCode, s.wFxRateCurrToLocal, s.wFxRateDivideCurrToLocal, 
				max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) as wOrgRoll,
				max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) * s.wFxRateCurrToLocal/ s.wFxRateDivideCurrToLocal as wExRoll , 
				(max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) * 110/10000) as wDefOrgTotComm, 
				sum((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)) as wTotComm, 
				round(((max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) * s.wFxRateCurrToLocal/ s.wFxRateDivideCurrToLocal) * 110/10000),0) as wDefExTotComm, 
				sum((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)) - (max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) * 110/10000) as wExCommDiff, 
				sum((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)) -
					round(((max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) * s.wFxRateCurrToLocal/ s.wFxRateDivideCurrToLocal) * 110/10000),0)-
					(sum((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)) - (max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) * 110/10000)) as wCommDiff
			From eSettleTranDtl_TryRun s	
				Left Join mCompany c on c.wCompNo=s.wSettleCompNo
				Left Join mAgent m on m.wAgentCodeIn =s.wAgentCodeIn  
			Where s.wYearMth = @pYearMth and s.wTranType ='D'
				And ((@pLineGrp = '' 
						And m.wLineGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
						And m.wViewGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
					  ) 
					 Or
					 (@pLineGrp != '' And (m.wLineGrp=@pLineGrp Or m.wViewGrp=@pLineGrp))
					)
				And (@pCompNo = 0 or c.wCompNo=@pCompNo)
				And c.wLocationGrp = @pLocationGrp		
			Group by s.wSettleCompNo, s.wDnAgentCodeIn, s.wCurrCode, s.wFxRateCurrToLocal , s.wFxRateDivideCurrToLocal
			Order by s.wCurrCode	
	-----------------------------------------------------------------------------------------------------
	/****** Use to check commission setting at empty agent field if not balacne *******/
		;With TmpRollAgent as (
			Select t.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, SUM(rr.wRollRatio) as wRolling 
				From eRollTranDtl rd 
					inner join eRollTran t on t.wTranNo = rd.wTranNo
					inner join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID
					inner Join mAgent m on m.wAgentCodeIn = t.wAgentCodeIn 
				Where rd.wYear + rd.wMonth = '201302' 
					And m.wLineGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', '201302', @pLocationGrp) Where wLineGrp != '')
					And m.wViewGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', '201302', @pLocationGrp) Where wLineGrp != '')
				Group by t.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode
				Having SUM(rr.wRollRatio) <>0
		)
		Select s.wCompNo, r.wAgentCodeIn, r.wRollTypeCode, r.wRolling,
				isnull((wCompCommRate+wCommRate01+wCommRate02+wCommRate03+wCommRate04+wCommRate05+wCommRate06+wCommRate07+wIntroCommRate01+wIntroCommRate02),0) as wCommRate,
				isnull((wCompDrinkRate+wDrinkRate01+wDrinkRate02+wDrinkRate03+wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+wIntroDrinkRate01+wIntroDrinkRate02),0) as wDrinkRate,
				r.wRolling * (isnull((wCompCommRate+wCommRate01+wCommRate02+wCommRate03+wCommRate04+wCommRate05+wCommRate06+wCommRate07+
									wIntroCommRate01+wIntroCommRate02),0)/10000) as wComm,
				r.wRolling * (isnull((wCompDrinkRate+wDrinkRate01+wDrinkRate02+wDrinkRate03+wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+
									wIntroDrinkRate01+wIntroDrinkRate02),0)/10000) as wDrink
			From TmpRollAgent r
				Left Join eSettleItemSet s on r.wCompNo=s.wCompNo and r.wAgentCodeIn=s.wAgentCodeIn And r.wRollTypeCode=s.wRollTypeCode
		Where s.wType!='D' And s.wLineGrp='' And (s.wEffectYearMth <= '201302' And (s.wExpireYearMth='' or s.wExpireYearMth>= '201302'))
			And ((wCompCodeIn = '' And (wCompCommRate + wCompDrinkRate) <>0) or (wAgentCodeIn01 = '' And (wCommRate01 + wDrinkRate01) <>0) or
				 (wAgentCodeIn02 = '' And (wCommRate02 + wDrinkRate02) <>0) or (wAgentCodeIn03 = '' And (wCommRate03 + wDrinkRate03) <>0) or 
				 (wAgentCodeIn04 = '' And (wCommRate04 + wDrinkRate04) <>0) or (wAgentCodeIn05 = '' And (wCommRate05 + wDrinkRate05) <>0) or 
				 (wAgentCodeIn06 = '' And (wCommRate06 + wDrinkRate06) <>0) or (wAgentCodeIn07 = '' And (wCommRate07 + wDrinkRate07) <>0) or 
				 (wIntroducerCodeIn01 = '' And (wIntroCommRate01 + wIntroDrinkRate01) <>0) or (wIntroducerCodeIn02 = '' And (wIntroCommRate02 + wIntroDrinkRate02) <>0))		

	-----------------------------------------------------------------------------------------------------
	/****** Use to Check the rolling amount if not balance ***************/
		;With TmpCompAgentRoll as (
			Select s1.wCompNo, s1.wAgentCodeIn, c.wDrinkGrp, c.wSortSeq,
					max(isnull([C],0))/10000 as wRoll_C, max(isnull([S],0))/10000 as wRoll_S, max(isnull([I],0))/10000 as wRoll_I, max(isnull([CI],0))/10000 as wRoll_CI
				From (
					Select t.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, SUM(rr.wRollRatio) as wRolling from eRollTranDtl rd 
						inner join eRollTran t on t.wTranNo = rd.wTranNo
						inner join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID
						inner Join mAgent m on m.wAgentCodeIn = t.wAgentCodeIn 
					Where rd.wYear + rd.wMonth ='201302' And rd.wCompNo = 25
						And m.wLineGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', '201302', @pLocationGrp) Where wLineGrp != '')
						And m.wViewGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', '201302', @pLocationGrp) Where wLineGrp != '')
					Group by t.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode
				) as p
				pivot (max(wRolling) for wRollTypeCode In ([C], [S], [I], [CI])) as s1
				Left Join mCompany c on c.wCompNo=s1.wCompNo
				Group by s1.wCompNo, s1.wAgentCodeIn, c.wDrinkGrp, c.wSortSeq
		)
		,TmpRoll as (
			Select wSettleCompNo, wDnAgentCodeIn as wAgentCodeIn, 
				max(s.wC_Roll)/ 10000 as wC_Roll, sum(s.wC_CommRate) as wC_CommRate, 
				max(s.wS_Roll)/ 10000 as wS_Roll, sum(s.wS_CommRate) as wS_CommRate, 
				max(s.wI_Roll)/ 10000 as wI_Roll, sum(s.wI_CommRate) as wI_CommRate, 
				max(s.wCI_Roll)/ 10000 as wCI_Roll, sum(s.wCI_CommRate) as wCI_CommRate, 
				(max(s.wC_Roll) * sum(s.wC_CommRate))+(max(s.wS_Roll) * sum(s.wS_CommRate))+(max(s.wI_Roll) * sum(s.wI_CommRate))+(max(s.wCI_Roll) * sum(s.wCI_CommRate)) as wTotComm1, 
				sum(s.wCurTotComm) wTotComm2, (max(s.wC_Roll) * sum(s.wC_CommRate))+(max(s.wS_Roll) * sum(s.wS_CommRate))+(max(s.wI_Roll) * sum(s.wI_CommRate))+(max(s.wCI_Roll) * 
					sum(s.wCI_CommRate)) - sum(s.wCurTotComm) as wDiff
				from eSettleTranDtl s
				Where s.wSettleCompNo = 25 And s.wYearMth ='201302' And s.wTranType ='D'	
				Group by s.wSettleCompNo, s.wDnAgentCodeIn 
		)
		Select r.wAgentCodeIn, m.wAgentCode, r.wRoll_C, r.wRoll_S, r.wRoll_I, r.wRoll_CI, s.wC_Roll, s.wS_Roll, s.wI_Roll, s.wCI_Roll 
			from TmpCompAgentRoll r
			Left join TmpRoll s on r.wCompNo = s.wSettleCompNo And r.wAgentCodeIn = s.wAgentCodeIn
			Left Join mAgent m on m.wAgentCodeIn = r.wAgentCodeIn
			Where (s.wC_Roll <> r.wRoll_C or s.wS_Roll <> r.wRoll_S or s.wI_Roll <> r.wRoll_I or s.wCI_Roll <> r.wRoll_CI) or s.wAgentCodeIn is null
	*/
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
END



GO
