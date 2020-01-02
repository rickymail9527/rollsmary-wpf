SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	轉碼細數列表
	declare @sCompNoXML xml
	set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
	declare @sCageXML xml
	set @sCageXML=convert(xml,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="6200000001"/><Record wCageCodeIn="1800000001"/><Record wCageCodeIn="6100000001"/><Record wCageCodeIn="7000000001"/></DataSet>')
	EXEC spq.GetRptRollingLstDtl 
		@pAgentCodeIn = '', -- varchar(14)
		@pShowSubLevel = 'N', -- varchar(1)
		@pCompNoXML = @sCompNoXML,
		@pCageXML = @sCageXML,		@pShiftDate = null, -- datetime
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
CREATE PROCEDURE [spq].[GetRptRollingLstDtl_Offline]
(
	@pAgentCodeIn 		VARCHAR(14) = '',
	@pShowSubLevel		VARCHAR(1),  -- Y = 下線 / N = 單一
    @pCompNoXML				XML,
    --@pCompNo				VARCHAR(200) = NULL,
	@pCageXML				XML,
	--@pCageCodeIn			VARCHAR(2000) = NULL,
    @pShiftDate			DATETIME = NULL,
	@pShift	            VARCHAR(1) ,
	@pFDate				DATETIME = NULL,
	@pTDate				DATETIME,
	@pIncludeOthLineGrp	VARCHAR(10),			-- Include Other Line Group Counter (Y/N)
	@pYearMth 			VARCHAR(6),
	@pLineGrp 			NVARCHAR(10),
	@pGroupByCardCode	VARCHAR(1),			-- Whether group by card code (Y) or not (N)
	@pShowTour			VARCHAR(1)='',		-- ''= 所有 / N = 非海外團 / T = 海外團 
	@pRtnCur			VARCHAR(3) = '',
	@pLocationGrp 		VARCHAR(15) = 'mac01',	
	@pChipType			VARCHAR(1) = '',
	@pChipCode 			VARCHAR(10) = '',
	@pCurrCode 			VARCHAR(3) = '',
	@pPlayType			VARCHAR(10) = '',
	@pCustType			VARCHAR(1) = '',
	@pAgentCodeIn_CompRelate AS VARCHAR(14) = '',
	@pLang				VARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE	@sDocHandle INT;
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
		wSettleCurrCode VARCHAR(3),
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
		wRemark varchar(100),
		wSettleCurrCode VARCHAR(3)
    );
	SELECT * from @sRtnLst; return
	--*/

    ---------------------------------------------------------------------
    --Declare @sAgentCount int, @sEndDateTime as datetime
	--
    --Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    --Delete from @sCompList Where wCompNo is null;
    ---------------------------------------------------------------------
	--Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    --Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------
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

	--Handle No Cage Input from API Problem
	IF NOT EXISTS (SELECT 1 from @sCageList) 
	BEGIN
		INSERT INTO @sCageList
		SELECT distinct ca.wCageCodeIn
		from RollsMary.dbo.mCage ca
		inner join @sCompList sc ON sc.wCompNo = ca.wCompNo
	END

	INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
		SELECT rAgentCodeIn,rCompNo FROM RollsMary.dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
               FROM @sCompList c
               FOR XML PATH(''), TYPE).value('.', 'varchar(200)'),1,1,'')))

	-- SHR_MODE ----------------------------------------------------------------
 	--DECLARE @sTmpLevelList TABLE
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);
	CREATE INDEX TmpLevelList_idx ON #sTmpLevelList (wAgentCodeIn ASC,wLvlAgentCodeIn ASC)

	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF RollsMary.dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END

	DECLARE  @sYearMth varchar(6), @sDefaultMainCompNo INT, @sDefaultMainCage VARCHAR(14)
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From RollsMary.dbo.mCompany Where wCompNo In (Select wCompNo From @sCompList))			
	SET @sDefaultMainCompNo=RollsMary.dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM RollsMary.dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)

	IF ((Select COUNT(*) from RollsMary_Offline.dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And convert(date, GETDATE()) between wStartDate And wEndDate) > 0)
	BEGIN
	   Select @sYearMth=wYear+wMonth from RollsMary_Offline.dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And convert(date, GETDATE()) between wStartDate And wEndDate
	END
	ELSE
	BEGIN
	   Select @sYearMth=wYear+wMonth from RollsMary.dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And convert(date, GETDATE()) between wStartDate And wEndDate          
	END    
		
	-- UAT mSettlePeriod 會無數
	SET	@sYearMth = ISNULL(@sYearMth, FORMAT(dbo.fnUTC8Now(),'yyyyMM'))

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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(@pFDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	-- All RollTran
	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wDate, wRolling, wShift, wRollDateTime, wYear, wMonth, wFxRate, wFxRateChip, wUpdBy, wRemark
		from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wDate, wRolling, wShift, wRollDateTime, wYear, wMonth, wFxRate, wFxRateChip, wUpdBy, wRemark
		from RollsMary.dbo.eRollTranDtl WITH (nolock)
		UNION ALL
        Select RowID, wTranNo, wCompNo, wCageCodeIn, wDate, wRolling, wShift, wRollDateTime, wYear, wMonth, wFxRate, wFxRateChip, wUpdBy, wRemark
		from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wDate, wRolling, wShift, wRollDateTime, wYear, wMonth, wFxRate, wFxRateChip, wUpdBy, wRemark
		from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd WITH (nolock)
	INNER JOIN @sCompList c ON c.wCompNo = rtd.wCompNo
	INNER JOIN @sCageList ca ON ca.wCageCodeIn = rtd.wCageCodeIn
	WHERE((@pShiftDate IS NOT NULL AND rtd.wDate = @pShiftDate and rtd.wShift = @pShift)
	OR (@pFDate IS NOT NULL AND @pTDate IS NOT NULL AND (rtd.wRollDateTime between @pFDate and @pTDate))
	OR (@pYearMth <> '' AND rtd.wYear + rtd.wMonth = @pYearMth))

	;WITH cteAllWriteRollTran AS
	(
		Select RowID, wCompNo, wCageCodeIn, wRefNoBPlay, wCardCode, wAgentCodeIn, wTranNo, wShowType, wPlayType, wCustType, wChipCode, wCurrCode, wSettleCurrCode
		from RollsMary_Offline.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wRefNoBPlay, wCardCode, wAgentCodeIn, wTranNo, wShowType, wPlayType, wCustType, wChipCode, wCurrCode, wSettleCurrCode
		from RollsMary_Offline.dbo.eRollTran WITH (nolock)
	), cteAllReadRollTran AS
	(
		Select vrt.RowID, vrt.wCompNo, vrt.wCageCodeIn, vrt.wRefNoBPlay, vrt.wCardCode, vrt.wAgentCodeIn, vrt.wTranNo, vrt.wShowType, vrt.wPlayType, vrt.wCustType, vrt.wChipCode, vrt.wCurrCode, vrt.wSettleCurrCode
		from RollsMary.arch.vwRollTran vrt WITH (nolock)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
		WHERE wrt.wTranNo IS NULL
		AND @sUseArchRollTran = 'Y'
		UNION ALL
		Select ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wRefNoBPlay, ert.wCardCode, ert.wAgentCodeIn, ert.wTranNo, ert.wShowType, ert.wPlayType, ert.wCustType, ert.wChipCode, ert.wCurrCode, ert.wSettleCurrCode
		from RollsMary.dbo.eRollTran ert WITH (nolock)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
		WHERE wrt.wTranNo IS NULL
	), cteAllRollTran AS
	(
		Select RowID, wCompNo, wCageCodeIn, wRefNoBPlay, wCardCode, wAgentCodeIn, wTranNo, wShowType, wPlayType, wCustType, wChipCode, wCurrCode, wSettleCurrCode
		from cteAllWriteRollTran
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wRefNoBPlay, wCardCode, wAgentCodeIn, wTranNo, wShowType, wPlayType, wCustType, wChipCode, wCurrCode, wSettleCurrCode
		from cteAllReadRollTran
	),
	cteAllRollTranDtlForeign AS (
	   SELECT wTranNo FROM RollsMary.dbo.eRollTranDtlForeign AS ertdf
	   UNION ALL
	   SELECT wTranNo FROM RollsMary.arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
	)
	SELECT DISTINCT rt.* INTO #sAllRollTran
	FROM #sAllRollTranDtl rtd WITH (nolock)
	INNER JOIN cteAllRollTran rt ON rt.wTranNo = rtd.wTranNo
	inner join #sTmpLevelList as v on v.wAgentCodeIn=rt.wAgentCodeIn
	WHERE (@pChipType = '' OR 
	(@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
	(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))
	AND (@pPlayType = '' or @pPlayType = rt.wPlayType)
	AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
	AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
	AND (@pCustType = '' or @pCustType = rt.wCustType)
	And (@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )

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
				SUM(CASE WHEN rr.wRollTypeCode = 'C' THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wCashAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'S' THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wCapitalAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'I' THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wIOUAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'CI' THEN (CASE WHEN @pRtnCur = 'HKD' THEN  rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wCIOUAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'MI' THEN (CASE WHEN @pRtnCur = 'HKD' THEN  rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wMIOUAmt,
				rt.wCurrCode,
				rt.wSettleCurrCode,
				wCustType = ISNULL(rt.wCustType,''),
				wPlayType = ISNULL(rt.wPlayType,''),
				wChipCode = ISNULL(rt.wChipCode,'')
			FROM #sAllRollTranDtl rd 
				INNER JOIN cteAllRollTranDtlRatio rr	ON rd.RowID = rr.wReferRid
				INNER JOIN #sAllRollTran rt ON rd.wTranNo = rt.wTranNo
				INNER JOIN #sTmpLevelList AS v ON v.wAgentCodeIn=rt.wAgentCodeIn
				INNER JOIN @sCompList c ON c.wCompNo = rd.wCompNo
				INNER JOIN @sCageList ca ON ca.wCageCodeIn = rd.wCageCodeIn
			WHERE 	
				(@pChipType = '' OR 
					(@pChipType = 'A' AND ISNULL(rt.wShowType,'') IN ('','BX','E')) OR
					(@pChipType = 'B' AND ISNULL(rt.wShowType,'') IN ('B','BG','BE')))
				AND (@pPlayType = '' OR @pPlayType = rt.wPlayType)
				AND (@pChipCode = '' OR @pChipCode = rt.wChipCode)
				AND (@pCurrCode = '' OR @pCurrCode = rt.wCurrCode)
				AND (@pCustType = '' OR @pCustType = rt.wCustType)
				AND	(
					(@pShiftDate IS NOT NULL AND rd.wDate = @pShiftDate AND rd.wShift = @pShift)
					OR
                    (@pFDate IS NOT NULL AND @pTDate IS NOT NULL AND (rd.wRollDateTime BETWEEN @pFDate AND @pTDate))
					OR 
					(@pYearMth <> '' AND rd.wYear + rd.wMonth = @pYearMth))
				--AND	(ISNULL(@pCompNo,'') = '' OR rd.wCompNo In (Select wCompNo From @sCompList))
				--AND	(ISNULL(@pCageCodeIn,'') = '' OR rd.wCageCodeIn In (Select wCageCodeIn From @sCageList))
				AND (@pShowTour ='' OR 
					(@pShowTour ='N' AND rt.wTranNo NOT IN (SELECT DISTINCT wTranNo FROM cteAllRollTranDtlForeign)) OR
					(@pShowTour ='T' AND rt.wTranNo IN (SELECT DISTINCT wTranNo FROM cteAllRollTranDtlForeign)) )
			GROUP BY wReferRID , rt.wCurrCode, rt.wCustType, rt.wPlayType, rt.wChipCode, rt.wSettleCurrCode
			)
		INSERT INTO #sTmpRollingList
				( wCompNo, wAgentCodeIn, wCageCodeIn, wCardCode, wDate, wShift, wRollDateTime, wRolling, wCashAmt, wCapitalAmt, wIOUAmt,
					wCIOUAmt, wMIOUAmt, wUpdBy, wCurrCode, wPlayType, wChipCode, wRefNoBPlay, wRemark, wSettleCurrCode )
		SELECT 
			rt.wCompNo, 
			rt.wAgentCodeIn,
			rt.wCageCodeIn,
			rt.wCardCode, 			
			rd.wDate, 
			rd.wShift, 
			rd.wRollDateTime,
			((CASE WHEN @pRtnCur = 'HKD' THEN rd.wRolling * rd.wFxRate * rd.wFxRateChip ELSE rd.wRolling END)) /10000 AS wRolling, 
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
			rd.wRemark,
			rs.wSettleCurrCode
		FROM #sAllRollTran rt  
			INNER JOIN #sAllRollTranDtl rd  ON rt.wTranNo = rd.wTranNo 
			INNER JOIN RollRatioSum rs ON rs.wReferRID = rd.RowID 
			INNER JOIN RollsMary.dbo.mAgent ag  ON ag.wAgentCodeIn = rt.wAgentCodeIn
		WHERE
			ag.wType = 'agent'
			AND	((@pLineGrp = '' AND NOT EXISTS 
				(SELECT * FROM #TmpExcludeAgentLst t 
					WHERE t.rAgentCodeIn = rt.wAgentCodeIn AND t.rCompNo = rt.wCompNo))
				OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
	END
	ELSE BEGIN
		WITH cteAllRollTranDtlForeign AS (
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
				SUM(CASE WHEN rr.wRollTypeCode = 'C' THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wCashAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'S' THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wCapitalAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'I' THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wIOUAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'CI' THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wCIOUAmt,
				SUM(CASE WHEN rr.wRollTypeCode = 'MI' THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)/10000 AS wMIOUAmt,
				rt.wCurrCode,
				rt.wSettleCurrCode,
				wCustType = ISNULL(rt.wCustType,''),
				wPlayType = ISNULL(rt.wPlayType,''),
				wChipCode = ISNULL(rt.wChipCode,'')
			FROM #sAllRollTranDtl rd 
				INNER JOIN cteAllRollTranDtlRatio rr	ON rd.RowID = rr.wReferRid
				INNER JOIN #sAllRollTran rt ON rd.wTranNo = rt.wTranNo
				INNER JOIN #sTmpLevelList AS v ON v.wAgentCodeIn=rt.wAgentCodeIn
				INNER JOIN @sCompList c ON c.wCompNo = rd.wCompNo
				INNER JOIN @sCageList ca ON ca.wCageCodeIn = rd.wCageCodeIn
			WHERE 	
				(@pChipType = '' OR 
					(@pChipType = 'A' AND ISNULL(rt.wShowType,'') IN ('','BX','E')) OR
					(@pChipType = 'B' AND ISNULL(rt.wShowType,'') IN ('B','BG','BE')))
				AND (@pPlayType = '' OR @pPlayType = rt.wPlayType)
				AND (@pChipCode = '' OR @pChipCode = rt.wChipCode)
				AND (@pCurrCode = '' OR @pCurrCode = rt.wCurrCode)
				AND (@pCustType = '' OR @pCustType = rt.wCustType)
				AND	(
					(@pShiftDate IS NOT NULL AND rd.wDate = @pShiftDate AND rd.wShift = @pShift)
					OR
                    (@pFDate IS NOT NULL AND @pTDate IS NOT NULL AND (rd.wRollDateTime BETWEEN @pFDate AND @pTDate))
					OR 
					(@pYearMth <> '' AND rd.wYear + rd.wMonth = @pYearMth))
				--AND	(ISNULL(@pCompNo,'') = '' OR rt.wCompNo In (Select wCompNo From @sCompList))
				--AND	(ISNULL(@pCageCodeIn,'') = '' OR rd.wCageCodeIn In (Select wCageCodeIn From @sCageList))
				AND 
					(@pShowTour ='' OR 
					(@pShowTour ='N' AND rt.wTranNo NOT IN (SELECT DISTINCT wTranNo FROM cteAllRollTranDtlForeign)) OR
					(@pShowTour ='T' AND rt.wTranNo IN (SELECT DISTINCT wTranNo FROM cteAllRollTranDtlForeign)) )
			group by wReferRID, rt.wCurrCode, rt.wCustType, rt.wPlayType, rt.wChipCode, rt.wSettleCurrCode)
		INSERT INTO #sTmpRollingList
				( wCompNo, wAgentCodeIn, wCageCodeIn, wCardCode, wDate, wShift, wRollDateTime, wRolling, wCashAmt, wCapitalAmt, wIOUAmt,
					wCIOUAmt, wMIOUAmt, wUpdBy, wCurrCode, wPlayType, wChipCode, wRefNoBPlay, wRemark, wSettleCurrCode)
		SELECT 
			rt.wCompNo,
			rt.wAgentCodeIn, 
			rt.wCageCodeIn,
			N'Y' AS wCardCode, 			
			rd.wDate, 
			rd.wShift, 
			rd.wRollDateTime, 
			SUM((CASE WHEN @pRtnCur = 'HKD' THEN rd.wRolling * rd.wFxRate * rd.wFxRateChip ELSE rd.wRolling END))/10000 AS wRolling, 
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
			'' AS wRemark,
			rs.wSettleCurrCode
		FROM #sAllRollTran rt  
			INNER JOIN #sAllRollTranDtl rd  ON rt.wTranNo = rd.wTranNo 
			INNER JOIN RollRatioSum rs ON rs.wReferRID = rd.RowID 
			INNER JOIN RollsMary_Offline.dbo.mAgent ag  ON ag.wAgentCodeIn = rt.wAgentCodeIn
		WHERE
			ag.wType = 'agent'
			AND	((@pLineGrp = '' AND NOT EXISTS 
				(SELECT * FROM #TmpExcludeAgentLst t 
					WHERE t.rAgentCodeIn = rt.wAgentCodeIn AND t.rCompNo = rt.wCompNo))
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
			rt.wRefNoBPlay,
			rs.wSettleCurrCode
	END


	SELECT 
		c.wCName AS wCompName,
		comp.wTitle AS wCompCName_TT,
		mc.wCName AS wCageCName,
		cage.wTitle AS wCageCName_TT,
		ag.wAgentCode, 
		ag.wAgentCode_Display,  
		strl.wCardCode, 
		ag.wCName AS wAgentName, 
		strl.wDate, 
		strl.wShift, 
		strl.wRollDateTime, 
		strl.wRolling,
		strl.wCashAmt, 
		strl.wCapitalAmt, 
		strl.wIOUAmt, 
		strl.wCIOUAmt, 
		strl.wMIOUAmt, 
		usr.wCName AS wUpdateUser,
		usr.wUsrId, 
		strl.wCurrCode,
		strl.wSettleCurrCode,
		strl.wPlayType, 
		strl.wChipCode, 
		strl.wRefNoBPlay, 
		strl.wRemark
	FROM #sTmpRollingList strl
	INNER JOIN RollsMary.dbo.mAgent ag  
		ON ag.wAgentCodeIn = strl.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mCompany c  
		ON c.wCompNo = strl.wCompNo
	INNER JOIN RollsMary.dbo.mCage mc
		ON mc.wCageCodeIn = strl.wCageCodeIn
	LEFT JOIN RollsMary.dbo.mUsr usr  
		ON usr.RowID = strl.wUpdBy 
	LEFT JOIN RollsMary.dbo.mLookUpLang comp 
		ON comp.wType = 'TT_COMPANY' AND comp.wCode = strl.wCompNo AND comp.wLang = @pLang
	LEFT JOIN RollsMary.dbo.mLookUpLang cage 
		ON cage.wType = 'TT_CAGE' AND cage.wCode = strl.wCageCodeIn AND cage.wLang = @pLang
	ORDER BY 
		strl.wRollDateTime DESC, 
		ag.wAgentCode
	
	

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst

	IF OBJECT_ID('tempdb..#sTmpRollingList') IS NOT NULL
		DROP TABLE #sTmpRollingList

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran

	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
	EXEC sp_xml_removedocument @sDocHandle
END


GO
