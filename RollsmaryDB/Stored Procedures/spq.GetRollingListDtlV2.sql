SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	轉碼細數列表
*/
CREATE PROCEDURE [spq].[GetRollingListDtlV2]
(
	@pAgentCodeIn 		AS varchar(14) = '',
	@pShowSubLevel		as varchar(1),  -- Y = 下線 / N = 單一
    @pCompNo			AS VARCHAR(200) = '',
    @pShiftDate			AS DATETIME = NULL,
	@pShift	            AS varchar(1) ,
	@pFDate				as datetime = null,
	@pTDate				as datetime,
	@pIncludeOthLineGrp AS varchar(1),			-- Include Other Line Group Counter (Y/N)
	@pYearMth 			AS varchar(6),
	@pLineGrp 			AS nvarchar(10),
	@pGroupByCardCode	AS varchar(1),			-- Whether group by card code (Y) or not (N)
	@pShowTour			AS varchar(1)='',		-- ''= 所有 / N = 非海外團 / T = 海外團 
	@pRtnCur	  		AS VARCHAR(3) = 'HKD',
	@pLocationGrp		AS 	varchar(15) = 'mac01',
	@pCounterChipCode	AS	VARCHAR(10) = '',
	@pShowType			AS	VARCHAR(3)=''			-- ''=正常, 'B'=B數	
)
AS
BEGIN
	SET NOCOUNT ON
	--SET TRANSACTION ISOLATION LEVEL Read uncommitted  
	
	--DECLARE @result TABLE
	--(
	--		wCompName nvarchar(20)
	--		,wAgentCode nvarchar(20)
	--		,wAgentCode_Display nvarchar(20)
	--		,wCardCode nvarchar(20)
	--		,wAgentName nvarchar(30)
	--		,wDate datetime
	--		,wShift nvarchar(2)
	--		,wRollDateTime datetime
	--		,wRolling numeric(18,4)
	--		,wCashAmt numeric(18,4)
	--		,wCapitalAmt numeric(18,4)
	--		,wIOUAmt numeric(18,4)
	--		,wCIOUAmt numeric(18,4)
	--		,wMIOURoll numeric(18,4)
	--		, wUpdateUser  nvarchar(20)
	--		, wCurrCode  nvarchar(20)
	--);	

	--SELECT * FROM @result

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFDate, '1900-01-01'))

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

	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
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
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
	END
	--
    Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null;
    ---------------------------------------------------------------------

	-- SHR_MODE ----------------------------------------------------------------
 	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END

	DECLARE  @sYearMth varchar(6), @sDefaultMainCompNo INT, @sDefaultMainCageCodeIn VARCHAR(14)
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))			
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)	
	SELECT @sDefaultMainCageCodeIn = wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo AND mc.wCageCode = '001'

    Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And convert(date, GETDATE()) between wStartDate And wEndDate         
			
	if (@pAgentCodeIn!='') BEGIN
		Insert into #sTmpLevelList
		Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
		From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn, '0','Y') vs 
			where
			((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
			(@pShowSubLevel ='Y' And wLvlAgentCodeIn = @pAgentCodeIn))

	END
	ELSE BEGIN
		Insert into #sTmpLevelList
		Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
		From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','', '','0','Y') vs 
			where
			((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn ) Or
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
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo, wChipCode, wCardCode, wCurrCode, wFxRate from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo, wChipCode, wCardCode, wCurrCode, wFxRate from dbo.eRollTran WITH (nolock)
	),
	cteAllRollTranDtlForeign AS (
		SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
		UNION ALL
		SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArch = 'Y'
     )
	SELECT rt.* INTO #sAllRollTran
	FROM #sTmpLevelList v
	INNER JOIN cteAllRollTran rt  on v.wAgentCodeIn = rt.wAgentCodeIn
	INNER JOIn @sCompList c ON c.wCompNo = rt.wCompNo
	WHERE (@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
	AND ((ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') IN ('', 'E') and @pShowType ='') 
		OR (@pShowType<>'' and ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') NOT IN ('', 'E') ))

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wYear, wMonth, wDate, wRollDateTime, wShift, wCurrCode, wCompNo, wUpdBy, wRolling 
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select RowID, wTranNo, wYear, wMonth, wDate, wRollDateTime, wShift, wCurrCode, wCompNo, wUpdBy, wRolling 
		from dbo.eRollTranDtl WITH (nolock)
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
		;with cteAllRollTranDtlForeign AS (
		    SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
		    UNION ALL
		    SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArch = 'Y'
	     ),
		cteAllRollTranDtlRatio AS (
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArch = 'Y'
	     ),
		RollRatioSum as (
			select wReferRID, 
				sum(case when rr.wRollTypeCode = 'C' then (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) else 0 end)/10000 as wCashAmt,
				sum(case when rr.wRollTypeCode = 'S' then (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) else 0 end)/10000 as wCapitalAmt,
				sum(case when rr.wRollTypeCode = 'I' then (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) else 0 end)/10000 as wIOUAmt,
				sum(case when rr.wRollTypeCode = 'CI' then (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) else 0 end)/10000 as wCIOUAmt,
				sum(case when rr.wRollTypeCode = 'MI' then (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) else 0 end)/10000 as wMIOURoll,
				
				rd.wCurrCode
			--from eRollTranDtlRatio rr 
			From #sAllRollTranDtl rd 
				INNER JOIN cteAllRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
				INNER JOIN #sAllRollTran rt ON rt.wTranNo = rd.wTranNo
				INNER JOIN mCompany mc on rd.wCompNo = mc.wCompNo
				INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mc.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
			WHERE 
			(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
			AND ((ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') IN ('', 'E') and @pShowType ='') 
				OR (@pShowType<>'' and ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') NOT IN ('', 'E') ))
			group by wReferRID ,rd.wCurrCode
			)
		select c.wCName as wCompName, ag.wAgentCode, ag.wAgentCode_Display, rt.wCardCode, ag.wCName as wAgentName, rd.wDate, rd.wShift, 
			rd.wRollDateTime, (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rd.wRolling ELSE rd.wRolling * rt.wFxRate END ELSE rd.wRolling END) /10000 as wRolling, rs.wCashAmt, rs.wCapitalAmt, rs.wIOUAmt, rs.wCIOUAmt,rs.wMIOURoll, usr.wCName as wUpdateUser
			,(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rs.wCurrCode END) AS wCurrCode
		from #sAllRollTran rt  inner join #sAllRollTranDtl rd  on rt.wTranNo = rd.wTranNo 
			inner join RollRatioSum rs on rs.wReferRID = rd.RowID 
			inner join mAgent ag  on ag.wAgentCodeIn = rt.wAgentCodeIn
			inner join mCompany c  on c.wCompNo = rt.wCompNo
			left join mUsr usr  on usr.RowID = rd.wUpdBy  
			inner join #sTmpLevelList as v on v.wAgentCodeIn=rt.wAgentCodeIn
			inner join mCompany mc on rd.wCompNo = mc.wCompNo
			INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mc.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
		where
			ag.wType = 'agent'
		AND	(ISNULL(@pCompNo,'') = '' OR rt.wCompNo In (Select wCompNo From @sCompList))
		AND	(@pShiftDate is null or (rd.wDate = @pShiftDate and rd.wShift = @pShift))
		AND rd.wYear = (case when @sYear = '' then rd.wYear else @sYear end)
		AND rd.wMonth = (case when @sMonth = '' then rd.wMonth else @sMonth end)
		AND	 (@pYearMth <> '' OR (@pFDate is null or (rd.wRollDateTime between @pFDate and @pTDate)))
		AND	((@pLineGrp = '' AND not exists 
			(select * from #TmpExcludeAgentLst t 
				where t.rAgentCodeIn = rt.wAgentCodeIn and t.rCompNo = rt.wCompNo))
			OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
		And (@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
		AND (rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
		AND ((ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') IN ('', 'E') and @pShowType ='') 
			OR (@pShowType<>'' and ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') NOT IN ('', 'E') ))
		ORDER BY rd.wRollDateTime desc, ag.wAgentCode 
	END
	ELSE BEGIN  
   
		;with cteAllRollTranDtlForeign AS (
		    SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
		    UNION ALL
		    SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArch = 'Y'
	     ),
		cteAllRollTranDtlRatio AS (
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArch = 'Y'
	     ),
		RollRatioSum as (
			select wReferRID, 
				sum(case when rr.wRollTypeCode = 'C' then (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) else 0 end)/10000 as wCashAmt,
				sum(case when rr.wRollTypeCode = 'S' then (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) else 0 end)/10000 as wCapitalAmt,
				sum(case when rr.wRollTypeCode = 'I' then (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) else 0 end)/10000 as wIOUAmt,
				sum(case when rr.wRollTypeCode = 'CI' then (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) else 0 end)/10000 as wCIOUAmt,
				sum(case when rr.wRollTypeCode = 'MI' then (CASE WHEN @pRtnCur = 'HKD' THEN  CASE WHEN mc.wLocationGrp = 'mac01' THEN rr.wRollRatio ELSE rr.wRollRatio * rt.wFxRate END ELSE rr.wRollRatio END) else 0 end)/10000 as wMIOURoll,
				rd.wCurrCode
			--from eRollTranDtlRatio rr 
			From #sAllRollTranDtl rd 
				inner Join cteAllRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
				INNER JOIN #sAllRollTran rt ON rt.wTranNo = rd.wTranNo
				inner join mCompany mc on rd.wCompNo = mc.wCompNo
				INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mc.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
			WHERE 
			(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
			AND ((ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') IN ('', 'E') and @pShowType ='') 
				OR (@pShowType<>'' and ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') NOT IN ('', 'E') ))
			group by wReferRID,rd.wCurrCode)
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

		from #sAllRollTran rt  
			inner join #sAllRollTranDtl rd  on rt.wTranNo = rd.wTranNo 
			inner join RollRatioSum rs on rs.wReferRID = rd.RowID 
			inner join mAgent ag  on ag.wAgentCodeIn = rt.wAgentCodeIn
			inner join mCompany c  on c.wCompNo = rt.wCompNo
			INNER JOIN #sRollCombo rc ON rc.wLocationGrp = c.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')

			left join mUsr usr  on usr.RowID = rd.wUpdBy  
			inner join #sTmpLevelList as v on v.wAgentCodeIn=rt.wAgentCodeIn			
		where
			ag.wType = 'agent'
		AND	(ISNULL(@pCompNo,'') = '' OR rt.wCompNo In (Select wCompNo From @sCompList))
		AND	(@pShiftDate is null or (rd.wDate = @pShiftDate and rd.wShift = @pShift))
		AND rd.wYear = (case when @sYear = '' then rd.wYear else @sYear end)
		AND rd.wMonth = (case when @sMonth = '' then rd.wMonth else @sMonth end)
		AND	 (@pYearMth <> '' OR (@pFDate is null or (rd.wRollDateTime between @pFDate and @pTDate)))
		AND	((@pLineGrp = '' AND not exists 
			(select * from #TmpExcludeAgentLst t 
				where t.rAgentCodeIn = rt.wAgentCodeIn and t.rCompNo = rt.wCompNo))
			OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
		And (@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
		AND (rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
		AND ((ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') IN ('', 'E') and @pShowType ='') 
			OR (@pShowType<>'' and ISNULL(CASE WHEN ((rt.wCompNo = 52 AND rt.wChipCode = 'HKDCNYT') OR (rt.wCompNo = 53)) THEN '' ELSE rt.wShowType END,'') NOT IN ('', 'E') ))
		GROUP BY c.wCName, ag.wAgentCode_Display, ag.wAgentCode, ag.wCName, rd.wDate, rd.wShift, 
			rd.wRollDateTime, 
			usr.wCName,rs.wCurrCode
		ORDER BY rd.wRollDateTime desc, ag.wAgentCode 
	END

	drop table #TmpExcludeAgentLst 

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
