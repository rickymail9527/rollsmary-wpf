SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	轉碼細數列表
  2018-08-13 OP#20985 好E投櫃數表  1. A,B櫃 的籌碼 不用FILTER 走E, BE 的SHOWTYPE  2.好E投 EB 籌碼 一定要包 E+BE 的SHOWTYPE (Save到eCounterBal.wShowType='BE')
*/
CREATE PROCEDURE [spq].[GetRollingListDtlV2_Offline]
(
	@pAgentCodeIn 		AS varchar(14) = '',
	@pShowSubLevel		as varchar(1),  -- Y = 下線 / N = 單一
	@pCompNoXML				XML,
    --@pCompNo			AS VARCHAR(200) = '',
	@pCageXML			AS	XML,
    @pShiftDate			AS DATETIME = NULL,
	@pShift	            AS VARCHAR(1) ,
	@pFDate				AS DATETIME = NULL,
	@pTDate				AS DATETIME,
	@pIncludeOthLineGrp AS VARCHAR(1),			-- Include Other Line Group Counter (Y/N)
	@pYearMth 			AS VARCHAR(6),
	@pLineGrp 			AS NVARCHAR(10),
	@pGroupByCardCode	AS VARCHAR(1),			-- Whether group by card code (Y) or not (N)
	@pShowTour			AS VARCHAR(1)='',		-- ''= 所有 / N = 非海外團 / T = 海外團 
	@pRtnCur	  		AS VARCHAR(3) = 'HKD',
	@pLocationGrp		AS 	VARCHAR(15) = 'mac01',
	@pCounterChipCode	AS	VARCHAR(10) = '',
	@pShowType			AS	VARCHAR(3)=''			-- ''=正常, B=B數, EAB=好E投(但Save到eCounterBal.wShowType='BE')  
)
AS
BEGIN
	SET NOCOUNT ON
	--SET TRANSACTION ISOLATION LEVEL Read uncommitted  
	
	DECLARE @result TABLE
	(
			wCompName nvarchar(20)
			,wAgentCode nvarchar(20)
			,wAgentCode_Display nvarchar(20)
			,wCardCode nvarchar(20)
			,wAgentName nvarchar(30)
			,wDate datetime
			,wShift nvarchar(2)
			,wRollDateTime datetime
			,wRolling numeric(18,4)
			,wCashAmt numeric(18,4)
			,wCapitalAmt numeric(18,4)
			,wIOUAmt numeric(18,4)
			,wCIOUAmt numeric(18,4)
			,wMIOURoll numeric(18,4)
			, wUpdateUser  nvarchar(20)
			, wCurrCode  nvarchar(20)
	);	

	SELECT * FROM @result
	return

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(ISNULL(@pFDate, '1900-01-01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);


		SET @sTable = 'eRollTran';
		SET @sDateTime = ISNULL(@pFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	DECLARE	@sDocHandle INT;

	SELECT 
	wLocationGrp
	,wChipCode
	,wCurrCode
	,wShowType
	,wCounterChipCode
	INTO #sRollCombo
	FROM RollsMary.dbo.mRollCombo
	GROUP BY wLocationGrp
	,wChipCode
	,wCurrCode
	,wShowType
	,wCounterChipCode

	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );
    
	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	);

   	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	) 
	
	--Create table #sCurrListTemp
 --   (	
	--	wCurr nvarchar(10),
	--	wCName nvarchar(20),
	--	wEName nvarchar(20),
	--	wFxRate NUMERIC(18,4) default 0,
	--	wFxRateDivide numeric(18,4) default 0,
	--	wToCurr nvarchar(10)		
 --   );
	--Create table #sCurrList
 --   (	
	--	wYearMth varchar(6),
	--	wCurr nvarchar(10),
	--	wCName nvarchar(20),
	--	wEName nvarchar(20),
	--	wFxRate NUMERIC(18,4) default 0,
	--	wFxRateDivide numeric(18,4) default 0,
	--	wToCurr nvarchar(10)		
 --   );

	
	Declare @sYear varchar(4), @sMonth varchar(2)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);

    ---------------------------------------------------------------------
    --Declare @sAgentCount int, @sEndDateTime as datetime
    IF (@pIncludeOthLineGrp = 'N') begin
		--INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
		--	SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM RollsMary.dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
				   FROM @sCompList c
				   FOR XML PATH(''), TYPE).value('.', 'varchar(200)'),1,1,'')))
	END
	--
    --Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    --Delete from @sCompList Where wCompNo is null;

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
	    
	INSERT INTO
		@sCompList
	SELECT distinct
		*	
	FROM
		OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCompNo INT
	    );

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCageXML;
	    
	INSERT INTO
		@sCageList
	SELECT distinct
		*	
	FROM
		OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCageCodeIn VARCHAR(14)
	    );

	delete from @sCompList where wCompNo = '';
	delete from @sCageList where wCageCodeIn = '';

	--Handle No Cage Input 
	IF NOT EXISTS (SELECT 1 from @sCageList) 
	BEGIN
		INSERT INTO @sCageList
		SELECT distinct ca.wCageCodeIn
		from RollsMary.dbo.mCage ca
		inner join @sCompList sc ON sc.wCompNo = ca.wCompNo
	END
    ---------------------------------------------------------------------

	-- SHR_MODE ----------------------------------------------------------------
 	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF RollsMary.dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END

	DECLARE  @sYearMth varchar(6), @sDefaultMainCompNo INT, @sDefaultMainCageCodeIn VARCHAR(14)
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From RollsMary.dbo.mCompany Where wCompNo In (Select wCompNo From @sCompList))			
	SET @sDefaultMainCompNo=RollsMary.dbo.fnGetMainCompNo(null, @sLocationGrp)	
	SELECT @sDefaultMainCageCodeIn = wCageCodeIn FROM RollsMary.dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo AND mc.wCageCode = '001'

	if ((Select COUNT(*) from RollsMary_Offline.dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And convert(date, GETDATE()) between wStartDate And wEndDate) > 0)
		BEGIN
			SELECT @sYearMth=wYear+wMonth from RollsMary_Offline.dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And convert(date, GETDATE()) between wStartDate And wEndDate
		END
	ELSE
		BEGIN
			SELECT @sYearMth=wYear+wMonth FROM RollsMary.dbo.mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn AND CONVERT(DATE, GETDATE()) BETWEEN wStartDate AND wEndDate
		END    
			
	if (@pAgentCodeIn!='') BEGIN
		Insert into #sTmpLevelList
		Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
		From RollsMary.dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn, '0','Y') vs 
			where
			((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
			(@pShowSubLevel ='Y' And wLvlAgentCodeIn = @pAgentCodeIn))

	END
	ELSE BEGIN
		INSERT INTO #sTmpLevelList
		SELECT wAgentCodeIn, wLvlAgentCodeIn, 0 AS wLevel
		FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y','', '','0','Y') vs 
			WHERE
			((@pShowSubLevel = 'N' AND wAgentCodeIn = wLvlAgentCodeIn ) OR
			(@pShowSubLevel ='Y'))
	END

---------------------Get Currency------------------------------
	--IF @pYearMth <> '' BEGIN 
	--	--YearMth
	--	Insert into #sCurrListTemp (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
	--		EXEC dbo.spqGetCurrList '', '', @pYearMth, '';
	--	Insert into #sCurrList
	--		Select @pYearMth, wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr from #sCurrListTemp
	--END
	--ELSE IF @pFDate <> ''
	--BEGIN
	--	-- Date Range
	--	Declare @sTmpFromDate DATETIME2 = DATEADD(MONTH,-1,@pFDate),
	--	@sTmpYearMth varchar(6)

	--	WHILE(CONVERT(NVARCHAR(6),@sTmpFromDate,112) <= CONVERT(NVARCHAR(6),DATEADD(MONTH,+1,@pTDate),112))
	--	BEGIN
	--		SET @sTmpYearMth = CONVERT(NVARCHAR(6),@sTmpFromDate,112)

	--		Delete from #sCurrListTemp
	--		Insert into #sCurrListTemp (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
	--			EXEC dbo.spqGetCurrList '', '', @sTmpYearMth , '';
	--		Insert into #sCurrList
	--			Select @sTmpYearMth, wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr from #sCurrListTemp

	--		SET @sTmpFromDate = DATEADD(MONTH,1,@sTmpFromDate)
	--	END
	--END
	--ELSE
	--BEGIN
	--	-- Date Range
	--	Declare @sTmpShiftDate DATETIME2 = DATEADD(MONTH,-1,@pShiftDate),
	--	@sTmpShiftYearMth varchar(6)

	--	WHILE(CONVERT(NVARCHAR(6),@sTmpShiftDate,112) <= CONVERT(NVARCHAR(6),DATEADD(MONTH,+1,@pShiftDate),112))
	--	BEGIN
	--		SET @sTmpShiftYearMth = CONVERT(NVARCHAR(6),@sTmpShiftDate,112)

	--		Delete from #sCurrListTemp
	--		Insert into #sCurrListTemp (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
	--			EXEC dbo.spqGetCurrList '', '', @sTmpShiftYearMth , '';
	--		Insert into #sCurrList
	--			Select @sTmpShiftYearMth, wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr from #sCurrListTemp

	--		SET @sTmpShiftDate = DATEADD(MONTH,1,@sTmpShiftDate)
	--	END
	--END

	--Select * from #sCurrList return
	
	-- Copy from spqGetMthEndInfo
	--- if RMB Use wFxRateDivide, others use wFxRate
	--Update #sCurrList Set wFxRate=isnull(wFxRate, 1), wFxRateDivide=isnull(wFxRateDivide, 1)
	--Update #sCurrList Set wFxRate=1 Where wCurr In ('HKD','RMB')
	--Update #sCurrList Set wFxRateDivide=1 Where wCurr Not In ('HKD','RMB')

	---- SEPCIAL for @pLocationGrp = mac01 then HKD = RMB
	--Update #sCurrList Set wFxRate=1,wFxRateDivide=1  Where wCurr In ('HKD','RMB') and wToCurr in ('HKD','RMB')
	--and @pLocationGrp = 'mac01'

    ----------------------------------------------------------------------------
	-- All Roll Tran
	;With cteAllWriteRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo,wCageCodeIn, wChipCode, wCardCode, wCurrCode, wFxRate from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo,wCageCodeIn, wChipCode, wCardCode, wCurrCode, wFxRate from RollsMary_Offline.dbo.eRollTran WITH (nolock)
	), cteAllReadRollTran AS
	(
		Select vrt.RowID, vrt.wAgentCodeIn, vrt.wTranNo, vrt.wShowType, vrt.wCompNo,vrt.wCageCodeIn, vrt.wChipCode, vrt.wCardCode, vrt.wCurrCode, vrt.wFxRate from RollsMary.arch.vwRollTran vrt WITH (nolock) 
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo	
		WHERE wrt.wTranNo IS NULL
		AND @sUseArchRollTran = 'Y'
		UNION ALL
		Select ert.RowID, ert.wAgentCodeIn, ert.wTranNo, ert.wShowType, ert.wCompNo,ert.wCageCodeIn, ert.wChipCode, ert.wCardCode, ert.wCurrCode, ert.wFxRate from RollsMary.dbo.eRollTran ert WITH (nolock)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo	
		WHERE wrt.wTranNo IS NULL
	), cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo,wCageCodeIn, wChipCode, wCardCode, wCurrCode, wFxRate from cteAllWriteRollTran
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo,wCageCodeIn, wChipCode, wCardCode, wCurrCode, wFxRate from cteAllReadRollTran
	),
	cteAllRollTranDtlForeign AS (
		SELECT wTranNo FROM RollsMary.dbo.eRollTranDtlForeign AS ertdf
		UNION ALL
		SELECT wTranNo FROM RollsMary.arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
     )
	SELECT rt.* INTO #sAllRollTran
	FROM #sTmpLevelList v
	INNER JOIN cteAllRollTran rt  on v.wAgentCodeIn = rt.wAgentCodeIn
	INNER JOIN @sCompList c ON c.wCompNo = rt.wCompNo
	INNER JOIN @sCageList ca ON ca.wCageCodeIn = rt.wCageCodeIn
	WHERE (@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
	AND ((ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') IN ('', 'E') and @pShowType ='') 
		    OR ((@pShowType = 'EAB' OR @pShowType = 'TAB') and   rt.wShowType IN ('BE', 'E') ) -- 2018-08-13 OP#20985 好E投櫃數表
		OR (@pShowType<>'' AND @pShowType <> 'EAB' AND @pShowType <> 'TAB' and ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') NOT IN ('', 'E') ))

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wYear, wMonth, wDate, wRollDateTime, wShift, wCurrCode, wCompNo, wUpdBy, wRolling 
		from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wYear, wMonth, wDate, wRollDateTime, wShift, wCurrCode, wCompNo, wUpdBy, wRolling 
		from RollsMary.dbo.eRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wYear, wMonth, wDate, wRollDateTime, wShift, wCurrCode, wCompNo, wUpdBy, wRolling 
		from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wYear, wMonth, wDate, wRollDateTime, wShift, wCurrCode, wCompNo, wUpdBy, wRolling 
		from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM #sAllRollTran rt
	INNER JOIN cteAllRollTranDtl rtd  on rtd.wTranNo = rt.wTranNo
	WHERE (@pShiftDate is null or (rtd.wDate = @pShiftDate and rtd.wShift = @pShift))
	AND rtd.wYear = (case when @sYear = '' then rtd.wYear else @sYear end)
	AND rtd.wMonth = (case when @sMonth = '' then rtd.wMonth else @sMonth end)
	AND	 (@pYearMth <> '' OR (@pFDate is null or (rtd.wRollDateTime between @pFDate and @pTDate)))

	----------------------------------------------------------------------------

	IF @pGroupByCardCode = N'Y'
	BEGIN		
		;WITH cteAllRollTranDtlForeign AS (
		    SELECT wTranNo FROM RollsMary.dbo.eRollTranDtlForeign AS ertdf
		    UNION ALL
		    SELECT wTranNo FROM RollsMary.arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
	     ),
		cteAllRollTranDtlRatio AS (
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
			UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.dbo.eRollTranDtlRatio AS ertdr
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'            
	     ),
		RollRatioSum AS (
			SELECT wReferRID, 
				SUM(CASE WHEN rr.wRollTypeCode = 'C' THEN (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wCashAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'S' THEN (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wCapitalAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'I' THEN (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wIOUAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'CI' THEN (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wCIOUAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'MI' THEN (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wMIOURoll,
				
				rd.wCurrCode
			--from eRollTranDtlRatio rr 
			FROM #sAllRollTranDtl rd 
				INNER JOIN cteAllRollTranDtlRatio rr	ON rd.RowID = rr.wReferRid
				INNER JOIN #sAllRollTran rt ON rt.wTranNo = rd.wTranNo
				INNER JOIN RollsMary.dbo.mCompany mc ON rd.wCompNo = mc.wCompNo
				INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mc.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
			WHERE 
			(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
			AND ((ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') IN ('', 'E') AND @pShowType ='') 
				OR ((@pShowType = 'EAB' OR @pShowType = 'TAB') and  rt.wShowType   IN ('BE', 'E') ) ----2018-08-13 OP#20985 好E投櫃數表
				OR (@pShowType<>''  AND @pShowType <> 'EAB' AND @pShowType <> 'TAB'  and ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') NOT IN ('', 'E') ))
			GROUP BY wReferRID ,rd.wCurrCode
			)
		SELECT c.wCName AS wCompName, ag.wAgentCode, ag.wAgentCode_Display, rt.wCardCode, ag.wCName AS wAgentName, rd.wDate, rd.wShift, 
			rd.wRollDateTime, (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rd.wRolling ELSE rd.wRolling * rt.wFxRate END ELSE rd.wRolling END) /10000 AS wRolling, rs.wCashAmt, rs.wCapitalAmt, rs.wIOUAmt, rs.wCIOUAmt,rs.wMIOURoll, usr.wCName AS wUpdateUser
			,(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rs.wCurrCode END) AS wCurrCode
		FROM #sAllRollTran rt  INNER JOIN #sAllRollTranDtl rd  ON rt.wTranNo = rd.wTranNo 
			INNER JOIN RollRatioSum rs ON rs.wReferRID = rd.RowID 
			INNER JOIN RollsMary.dbo.mAgent ag  ON ag.wAgentCodeIn = rt.wAgentCodeIn
			INNER JOIN RollsMary.dbo.mCompany c  ON c.wCompNo = rt.wCompNo
			LEFT JOIN RollsMary.dbo.mUsr usr  ON usr.RowID = rd.wUpdBy  
			INNER JOIN #sTmpLevelList AS v ON v.wAgentCodeIn=rt.wAgentCodeIn
			INNER JOIN RollsMary.dbo.mCompany mc ON rd.wCompNo = mc.wCompNo
			INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mc.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
			INNER JOIN @sCompList cp ON cp.wCompNo = rt.wCompNo
			INNER JOIN @sCageList ca ON ca.wCageCodeIn = rt.wCageCodeIn
		WHERE
			ag.wType = 'agent'
		--AND	(ISNULL(@pCompNo,'') = '' OR rt.wCompNo In (Select wCompNo From @sCompList))
		AND	(@pShiftDate IS NULL OR (rd.wDate = @pShiftDate AND rd.wShift = @pShift))
		AND rd.wYear = (CASE WHEN @sYear = '' THEN rd.wYear ELSE @sYear END)
		AND rd.wMonth = (CASE WHEN @sMonth = '' THEN rd.wMonth ELSE @sMonth END)
		AND	 (@pYearMth <> '' OR (@pFDate IS NULL OR (rd.wRollDateTime BETWEEN @pFDate AND @pTDate)))
		AND	((@pLineGrp = '' AND NOT EXISTS 
			(SELECT * FROM #TmpExcludeAgentLst t 
				WHERE t.rAgentCodeIn = rt.wAgentCodeIn AND t.rCompNo = rt.wCompNo))
			OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
		AND (@pShowTour ='' OR 
					(@pShowTour ='N' AND rt.wTranNo NOT IN (SELECT DISTINCT wTranNo FROM cteAllRollTranDtlForeign)) OR
					(@pShowTour ='T' AND rt.wTranNo IN (SELECT DISTINCT wTranNo FROM cteAllRollTranDtlForeign)) )
		AND (rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
		AND ((ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') IN ('', 'E') AND @pShowType ='') 
			OR ((@pShowType = 'EAB' OR @pShowType = 'TAB')  and rt.wShowType IN ('BE', 'E') ) --2018-08-13 OP#20985 好E投櫃數表
			OR (@pShowType<>''  AND @pShowType <> 'EAB' AND @pShowType <> 'TAB'  and ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') NOT IN ('', 'E') ))

		ORDER BY rd.wRollDateTime DESC, ag.wAgentCode 
	END
	ELSE BEGIN  
   
		;WITH cteAllRollTranDtlForeign AS (
		    SELECT wTranNo FROM RollsMary.dbo.eRollTranDtlForeign AS ertdf
		    UNION ALL
		    SELECT wTranNo FROM RollsMary.arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
	     ),
		cteAllRollTranDtlRatio AS (
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.dbo.eRollTranDtlRatio AS ertdr
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'            
	     ),
		RollRatioSum AS (
			SELECT wReferRID, 
				SUM(CASE WHEN rr.wRollTypeCode = 'C' THEN (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wCashAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'S' THEN (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wCapitalAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'I' THEN (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wIOUAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'CI' THEN (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wCIOUAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'MI' THEN (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wMIOURoll,
				rd.wCurrCode
			--from eRollTranDtlRatio rr 
			FROM #sAllRollTranDtl rd 
				INNER JOIN cteAllRollTranDtlRatio rr	ON rd.RowID = rr.wReferRid
				INNER JOIN #sAllRollTran rt ON rt.wTranNo = rd.wTranNo
				INNER JOIN RollsMary.dbo.mCompany mc ON rd.wCompNo = mc.wCompNo
				INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mc.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
			WHERE 
			(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
			AND ((ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') IN ('', 'E') AND @pShowType ='') 
				OR ((@pShowType = 'EAB' OR @pShowType = 'TAB') and  rt.wShowType   IN ('BE', 'E') )--2018-08-13 OP#20985 好E投櫃數表
				OR (@pShowType<>''  AND @pShowType <> 'EAB' AND @pShowType <> 'TAB'  and ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') NOT IN ('', 'E') ))
			GROUP BY wReferRID,rd.wCurrCode)
		SELECT c.wCName AS wCompName
			,ag.wAgentCode
			,ag.wAgentCode_Display
			,N'Y' AS wCardCode
			,ag.wCName AS wAgentName
			,rd.wDate
			,rd.wShift
			,rd.wRollDateTime
			,SUM((CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN c.wLocationGrp = 'mac01' THEN rd.wRolling ELSE rd.wRolling * rt.wFxRate END ELSE rd.wRolling END)) / 10000 AS wRolling
			,SUM(rs.wCashAmt) AS wCashAmt
			,SUM(rs.wCapitalAmt) AS wCapitalAmt
			,SUM(rs.wIOUAmt) AS wIOUAmt
			,SUM(rs.wCIOUAmt) AS wCIOUAmt
			,SUM(rs.wMIOURoll) AS wMIOURoll
			,usr.wCName AS wUpdateUser
			,(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rs.wCurrCode END) AS wCurrCode

		FROM #sAllRollTran rt  
			INNER JOIN #sAllRollTranDtl rd  ON rt.wTranNo = rd.wTranNo 
			INNER JOIN RollRatioSum rs ON rs.wReferRID = rd.RowID 
			INNER JOIN RollsMary.dbo.mAgent ag  ON ag.wAgentCodeIn = rt.wAgentCodeIn
			INNER JOIN RollsMary.dbo.mCompany c  ON c.wCompNo = rt.wCompNo
			INNER JOIN #sRollCombo rc ON rc.wLocationGrp = c.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')

			LEFT JOIN RollsMary.dbo.mUsr usr  ON usr.RowID = rd.wUpdBy  
			INNER JOIN #sTmpLevelList AS v ON v.wAgentCodeIn=rt.wAgentCodeIn			
			INNER JOIN @sCompList cp ON cp.wCompNo = rt.wCompNo
			INNER JOIN @sCageList ca ON ca.wCageCodeIn = rt.wCageCodeIn		
		WHERE
			ag.wType = 'agent'
		--AND	(ISNULL(@pCompNo,'') = '' OR rt.wCompNo In (Select wCompNo From @sCompList))
		AND	(@pShiftDate is null or (rd.wDate = @pShiftDate and rd.wShift = @pShift))
		AND rd.wYear = (case when @sYear = '' then rd.wYear else @sYear end)
		AND rd.wMonth = (case when @sMonth = '' then rd.wMonth else @sMonth end)
		AND	 (@pYearMth <> '' OR (@pFDate is null or (rd.wRollDateTime between @pFDate and @pTDate)))
		AND	((@pLineGrp = '' AND not exists 
			(select * from #TmpExcludeAgentLst t 
				where t.rAgentCodeIn = rt.wAgentCodeIn and t.rCompNo = rt.wCompNo))
			OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
		AND (@pShowTour ='' OR 
					(@pShowTour ='N' AND rt.wTranNo NOT IN (SELECT DISTINCT wTranNo FROM cteAllRollTranDtlForeign)) OR
					(@pShowTour ='T' AND rt.wTranNo IN (SELECT DISTINCT wTranNo FROM cteAllRollTranDtlForeign)) )
		AND (rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
		AND ((ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') IN ('', 'E') AND @pShowType ='') 
			OR ((@pShowType = 'EAB' OR @pShowType = 'TAB') and  rt.wShowType  IN ('BE', 'E') ) --2018-08-13 OP#20985 好E投櫃數表
			OR (@pShowType<>''  AND @pShowType <> 'EAB' AND @pShowType <> 'TAB'  and ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') NOT IN ('', 'E') ))
		GROUP BY c.wCName, ag.wAgentCode_Display, ag.wAgentCode, ag.wCName, rd.wDate, rd.wShift, 
			rd.wRollDateTime, 
			usr.wCName,rs.wCurrCode
		ORDER BY rd.wRollDateTime DESC, ag.wAgentCode 
	END

	DROP TABLE #TmpExcludeAgentLst 

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

	IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
		DROP TABLE #sCurrListTemp
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList

	IF OBJECT_ID('tempdb..#sRollCombo') IS NOT NULL 
		DROP TABLE #sRollCombo
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
END

GO
