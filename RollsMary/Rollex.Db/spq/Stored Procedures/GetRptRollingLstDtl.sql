/*
	轉碼細數列表
	EXEC spq.GetRptRollingLstDtl 
		@pAgentCodeIn = '', -- varchar(14)
		@pShowSubLevel = 'N', -- varchar(1)
		@pCompNo = '10,10,40,50,90,27,16,86,19,21,29,24,22,60,70,61,18,15,23,26,25,80,28,85,62,95', -- varchar(200)
		@pCageCodeIn = '1000000001,1000000002,1500000001,1600000001,1800000001,1900000001,2100000001,2200000001,2300000001,2400000001,2500000001,2600000001,2700000001,2800000001,2900000001,4000000001,5000000001,6000000001,6100000001,6200000001,7000000001,8000000001,8500000001,8600000001,9000000001,9500000001',
		@pShiftDate = null, -- datetime
		@pShift = '', -- varchar(1)
		@pFDate = '2016-03-09 11:26:24', -- datetime
		@pTDate = '2016-08-05 17:35:58', -- datetime
		@pIncludeOthLineGrp = 'N', -- varchar(10)
		@pYearMth = '', -- varchar(6)
		@pLineGrp = N'', -- nvarchar(10)
		@pGroupByCardCode = 'Y', -- varchar(1)
		@pShowTour = '', -- varchar(1)
		@pRtnCur = 'N', -- varchar(3)
		@pLocationGrp = 'mac01', -- varchar(15)
		@pChipType = '', -- varchar(1)
		@pChipCode = '', -- varchar(10)
		@pCurrCode = '', -- varchar(3)
		@pPlayType = '', -- varchar(10)
		@pCustType = '', -- varchar(1)
		@pLang = 'en-GB' -- varchar(10)

*/
CREATE PROCEDURE [spq].[GetRptRollingLstDtl]
(
	@pAgentCodeIn 		varchar(14) = '',
	@pShowSubLevel		varchar(1),  -- Y = 下線 / N = 單一
    @pCompNo			VARCHAR(200) = '',
	@pCageCodeIn		VARCHAR(2000) = '',
    @pShiftDate			DATETIME = NULL,
	@pShift	            varchar(1) ,
	@pFDate				datetime = null,
	@pTDate				datetime,
	@pIncludeOthLineGrp	varchar(10),			-- Include Other Line Group Counter (Y/N)
	@pYearMth 			varchar(6),
	@pLineGrp 			nvarchar(10),
	@pGroupByCardCode	varchar(1),			-- Whether group by card code (Y) or not (N)
	@pShowTour			varchar(1)='',		-- ''= 所有 / N = 非海外團 / T = 海外團 
	@pRtnCur			VARCHAR(3) = '',
	@pLocationGrp 		varchar(15) = 'mac01',	
	@pChipType			VARCHAR(1) = '',
	@pChipCode 			varchar(10) = '',
	@pCurrCode 			varchar(3) = '',
	@pPlayType			VARCHAR(10) = '',
	@pCustType			VARCHAR(1) = '',
	@pLang				VARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON
	--SET TRANSACTION ISOLATION LEVEL Read uncommitted  
		
	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

    --DECLARE @TmpExcludeAgentLst TABLE
   	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	) 
	CREATE INDEX ExcludeAgentLst_idx ON #TmpExcludeAgentLst (rCompNo ASC,rAgentCodeIn ASC)

	CREATE TABLE #sTmpRollingList
	(
		wCompNo int,
		wAgentCodeIn varchar(14),
		wCageCodeIn varchar(14),
		wCardCode nvarchar(5),
		wDate date,
		wShift char(1),
		wRollDateTime datetime2(7),
		wRolling decimal(38,13),
		wCashAmt decimal(38,10),
		wCapitalAmt decimal(38,10),
		wIOUAmt decimal(38,10),
		wCIOUAmt decimal(38,10),
		wMIOUAmt decimal(38,10),
		wUpdBy BIGINT,
		wCurrCode varchar(3),
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wRefNoBPlay varchar(200),
		wRemark nvarchar(100)
	)


	Declare @sYear varchar(4), @sMonth varchar(2)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);

	-- DBML
	/*
	DECLARE @sRtnLst TABLE
    (
		wCompName nvarchar(30),
		wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wCardCode nvarchar(5),
		wAgentName nvarchar(30),
		wDate date,
		wShift char(1),
		wRollDateTime datetime2(7),
		wRolling decimal(38,13),
		wCashAmt decimal(38,10),
		wCapitalAmt decimal(38,10),
		wIOUAmt decimal(38,10),
		wCIOUAmt decimal(38,10),
		wMIOUAmt decimal(38,10),
		wUpdateUser nvarchar(30),
		wUsrId varchar(15),
		wCurrCode varchar(3),
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wRefNoBPlay varchar(200),
		wRemark varchar(100)
    );
	SELECT * from @sRtnLst; return
	--*/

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
	Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------

	-- SHR_MODE ----------------------------------------------------------------
 	--DECLARE @sTmpLevelList TABLE
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);
	CREATE INDEX TmpLevelList_idx ON #sTmpLevelList (wAgentCodeIn ASC,wLvlAgentCodeIn ASC)

	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END

	DECLARE  @sYearMth varchar(6), @sDefaultMainCompNo INT, @sDefaultMainCage VARCHAR(14)
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))			
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)
    Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And convert(date, GETDATE()) between wStartDate And wEndDate         
			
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


	IF @pGroupByCardCode = N'Y'
	BEGIN		
		;with RollRatioSum as (
			select wReferRID, 
				sum(case when rr.wRollTypeCode = 'C' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wCashAmt,
				sum(case when rr.wRollTypeCode = 'S' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wCapitalAmt,
				sum(case when rr.wRollTypeCode = 'I' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wIOUAmt,
				sum(case when rr.wRollTypeCode = 'CI' then (CASE WHEN @pRtnCur = 'HKD' THEN  rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wCIOUAmt,
				sum(case when rr.wRollTypeCode = 'MI' then (CASE WHEN @pRtnCur = 'HKD' THEN  rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wMIOUAmt,
				rt.wCurrCode,
				wCustType = ISNULL(rt.wCustType,''),
				wPlayType = ISNULL(rt.wPlayType,''),
				wChipCode = ISNULL(rt.wChipCode,'')
			From eRollTranDtl rd 
				inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
				INNER JOIN eRollTran rt ON rd.wTranNo = rt.wTranNo
				inner join #sTmpLevelList as v on v.wAgentCodeIn=rt.wAgentCodeIn
			WHERE 	
				(@pChipType = '' OR 
					(@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX')) OR
					(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG')))
				AND (@pPlayType = '' or @pPlayType = rt.wPlayType)
				AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
				AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
				AND (@pCustType = '' or @pCustType = rt.wCustType)
				AND	(
					(@pShiftDate IS NOT NULL AND rd.wDate = @pShiftDate and rd.wShift = @pShift)
					OR
                    (@pFDate IS NOT NULL AND @pTDate IS NOT NULL AND (rd.wRollDateTime between @pFDate and @pTDate))
					OR 
					(@pYearMth <> '' AND rd.wYear + rd.wMonth = @pYearMth))
				AND	(ISNULL(@pCompNo,'') = '' OR rd.wCompNo In (Select wCompNo From @sCompList))
				AND	(ISNULL(@pCageCodeIn,'') = '' OR rd.wCageCodeIn In (Select wCageCodeIn From @sCageList))
				And (@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from eRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from eRollTranDtlForeign)) )
			group by wReferRID , rt.wCurrCode, rt.wCustType, rt.wPlayType, rt.wChipCode
			)
		INSERT INTO #sTmpRollingList
				( wCompNo, wAgentCodeIn, wCageCodeIn, wCardCode, wDate, wShift, wRollDateTime, wRolling, wCashAmt, wCapitalAmt, wIOUAmt,
					wCIOUAmt, wMIOUAmt, wUpdBy, wCurrCode, wPlayType, wChipCode, wRefNoBPlay, wRemark )
		select 
			rt.wCompNo, 
			rt.wAgentCodeIn,
			rt.wCageCodeIn,
			rt.wCardCode, 			
			rd.wDate, 
			rd.wShift, 
			rd.wRollDateTime,
			((CASE WHEN @pRtnCur = 'HKD' THEN rd.wRolling * rd.wFxRate * rd.wFxRateChip ELSE rd.wRolling END)) /10000 as wRolling, 
			rs.wCashAmt, 
			rs.wCapitalAmt, 
			rs.wIOUAmt, 
			rs.wCIOUAmt, 
			rs.wMIOUAmt,
			rd.wUpdBy,
			(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rs.wCurrCode END) AS wCurrCode,
			rs.wPlayType,
			rs.wChipCode,
			rt.wRefNoBPlay,
			rd.wRemark
		from eRollTran rt  
			inner join eRollTranDtl rd  on rt.wTranNo = rd.wTranNo 
			inner join RollRatioSum rs on rs.wReferRID = rd.RowID 
			inner join mAgent ag  on ag.wAgentCodeIn = rt.wAgentCodeIn
		where
			ag.wType = 'agent'
			AND	((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = rt.wAgentCodeIn and t.rCompNo = rt.wCompNo))
				OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
	END
	ELSE BEGIN
		with RollRatioSum as (
			select wReferRID, 
				sum(case when rr.wRollTypeCode = 'C' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wCashAmt,
				sum(case when rr.wRollTypeCode = 'S' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wCapitalAmt,
				sum(case when rr.wRollTypeCode = 'I' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wIOUAmt,
				sum(case when rr.wRollTypeCode = 'CI' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wCIOUAmt,
				sum(case when rr.wRollTypeCode = 'MI' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wMIOUAmt,
				rt.wCurrCode,
				wCustType = ISNULL(rt.wCustType,''),
				wPlayType = ISNULL(rt.wPlayType,''),
				wChipCode = ISNULL(rt.wChipCode,'')
			From eRollTranDtl rd 
				inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
				INNER JOIN eRollTran rt ON rd.wTranNo = rt.wTranNo
				inner join #sTmpLevelList as v on v.wAgentCodeIn=rt.wAgentCodeIn
			WHERE 	
				(@pChipType = '' OR 
					(@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX')) OR
					(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG')))
				AND (@pPlayType = '' or @pPlayType = rt.wPlayType)
				AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
				AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
				AND (@pCustType = '' or @pCustType = rt.wCustType)
				AND	(
					(@pShiftDate IS NOT NULL AND rd.wDate = @pShiftDate and rd.wShift = @pShift)
					OR
                    (@pFDate IS NOT NULL AND @pTDate IS NOT NULL AND (rd.wRollDateTime between @pFDate and @pTDate))
					OR 
					(@pYearMth <> '' AND rd.wYear + rd.wMonth = @pYearMth))
				AND	(ISNULL(@pCompNo,'') = '' OR rt.wCompNo In (Select wCompNo From @sCompList))
				AND	(ISNULL(@pCageCodeIn,'') = '' OR rd.wCageCodeIn In (Select wCageCodeIn From @sCageList))
				And 
					(@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from eRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from eRollTranDtlForeign)) )
			group by wReferRID, rt.wCurrCode, rt.wCustType, rt.wPlayType, rt.wChipCode)
		INSERT INTO #sTmpRollingList
				( wCompNo, wAgentCodeIn, wCageCodeIn, wCardCode, wDate, wShift, wRollDateTime, wRolling, wCashAmt, wCapitalAmt, wIOUAmt,
					wCIOUAmt, wMIOUAmt, wUpdBy, wCurrCode, wPlayType, wChipCode, wRefNoBPlay, wRemark )
		select 
			rt.wCompNo,
			rt.wAgentCodeIn, 
			rt.wCageCodeIn,
			N'Y' as wCardCode, 			
			rd.wDate, 
			rd.wShift, 
			rd.wRollDateTime, 
			SUM((CASE WHEN @pRtnCur = 'HKD' THEN rd.wRolling * rd.wFxRate * rd.wFxRateChip ELSE rd.wRolling END))/10000 as wRolling, 
			SUM(rs.wCashAmt) AS wCashAmt, 
			SUM(rs.wCapitalAmt) AS wCapitalAmt, 
			SUM(rs.wIOUAmt) AS wIOUAmt, 
			SUM(rs.wCIOUAmt) AS wCIOUAmt,
			SUM(rs.wMIOUAmt) AS wMIOUAmt,
			rd.wUpdBy,
			(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rs.wCurrCode END) AS wCurrCode,
			rs.wPlayType,
			rs.wChipCode,
			rt.wRefNoBPlay,
			'' AS wRemark
		from eRollTran rt  
			inner join eRollTranDtl rd  on rt.wTranNo = rd.wTranNo 
			inner join RollRatioSum rs on rs.wReferRID = rd.RowID 
			inner join mAgent ag  on ag.wAgentCodeIn = rt.wAgentCodeIn
		where
			ag.wType = 'agent'
			AND	((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = rt.wAgentCodeIn and t.rCompNo = rt.wCompNo))
				OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
		GROUP BY
			rt.wCompNo,
			rt.wAgentCodeIn, 
			rt.wCageCodeIn,
			rd.wDate, 
			rd.wShift, 
			rd.wRollDateTime, 
			rd.wUpdBy, 
			rs.wPlayType, 
			rs.wChipCode, 
			rs.wCurrCode,
			rt.wRefNoBPlay
	END


	SELECT 
		c.wCName as wCompName,
		comp.wTitle AS wCompCName_TT,
		mc.wCName AS wCageCName,
		cage.wTitle AS wCageCName_TT,
		ag.wAgentCode, 
		ag.wAgentCode_Display,  
		strl.wCardCode, 
		ag.wCName as wAgentName, 
		strl.wDate, 
		strl.wShift, 
		strl.wRollDateTime, 
		strl.wRolling,
		strl.wCashAmt, 
		strl.wCapitalAmt, 
		strl.wIOUAmt, 
		strl.wCIOUAmt, 
		strl.wMIOUAmt, 
		usr.wCName as wUpdateUser,
		usr.wUsrId, 
		strl.wCurrCode,
		strl.wPlayType, 
		strl.wChipCode, 
		strl.wRefNoBPlay, 
		strl.wRemark
	FROM #sTmpRollingList strl
	inner join mAgent ag  
		ON ag.wAgentCodeIn = strl.wAgentCodeIn
	inner join mCompany c  
		ON c.wCompNo = strl.wCompNo
	INNER JOIN dbo.mCage mc
		ON mc.wCageCodeIn = strl.wCageCodeIn
	left join mUsr usr  
		ON usr.RowID = strl.wUpdBy 
	LEFT JOIN dbo.mLookUpLang comp 
		ON comp.wType = 'TT_COMPANY' AND comp.wCode = strl.wCompNo AND comp.wLang = @pLang
	LEFT JOIN dbo.mLookUpLang cage 
		ON cage.wType = 'TT_CAGE' AND cage.wCode = strl.wCageCodeIn AND cage.wLang = @pLang
	ORDER BY 
		strl.wRollDateTime desc, 
		ag.wAgentCode
	
	

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst

	IF OBJECT_ID('tempdb..#sTmpRollingList') IS NOT NULL
		DROP TABLE #sTmpRollingList
END