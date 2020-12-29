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
		@pLang = 'en-GB', -- varchar(10)
		@pIncludeInactiveAccount = 'N' --varchar(1)
*/
CREATE PROCEDURE [spq].[GetRptRollingLstDtl]
(
	@pAgentCodeIn 		varchar(14) = '',
	@pShowSubLevel		varchar(1),  -- Y = 下線 / N = 單一
    @pCompNoXML				XML,
    --@pCompNo				VARCHAR(200) = NULL,
	@pCageXML				XML,
	--@pCageCodeIn			VARCHAR(2000) = NULL,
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
	@pAgentCodeIn_CompRelate AS VARCHAR(14) = '',
	@pLang				VARCHAR(10),
	@pIncludeInactiveAccount AS			VARCHAR(1),
	@pIsExcludePropsChipAcctRolling AS VARCHAR(1) = 'N', --2019-04-10 R#57369,OP#56821,轉碼報表 5 份,加上一個CHECKBOX 叫 "不包括柴戶口轉碼",意思不顯示JJ88889, JJ88888 的轉碼數
	@pIncludeProgramRolling AS VARCHAR(1) = 'N' --OP#36774,介面&報表加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
)
AS
BEGIN
	SET NOCOUNT ON
	
	-- DBML
	/*DECLARE @sRtnLst TABLE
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
		wSettleCurrCode VARCHAR(3),
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wRefNoBPlay varchar(200),
		wRemark varchar(100),
		wShowType VARCHAR(3)
    );
	SELECT * from @sRtnLst; 
	RETURN */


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
		wRemark nvarchar(100),
		wShowType VARCHAR(3)
	)

	CREATE TABLE #sPropsChipAcct
	(
		wAgentCodeIn VARCHAR(14)
	)

	CREATE TABLE #sTelebetTranAPlayBEX
	(
		AdmissionID BIGINT
	)

	Declare @sYear varchar(4), @sMonth varchar(2)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);

	SET @pIsExcludePropsChipAcctRolling = (CASE WHEN ISNULL(@pIsExcludePropsChipAcctRolling,'')='' THEN 'N' ELSE @pIsExcludePropsChipAcctRolling END)

	INSERT INTO #sPropsChipAcct(wAgentCodeIn)
	SELECT wValue
	FROM dbo.mSysTable 
	WHERE wItemCode IN ('PROPS_CHIP_ACCT','PROPS_CHIP_ACCT_SCMV3') --JJ88888 和 JJ88889

	--2019-04-15 E城碼特別Handle BE 的B數偷食算A數
	INSERT INTO #sTelebetTranAPlayBEX(AdmissionID)
	SELECT tt.AdmissionID
	FROM SUNERP.dbo.TelebetTran tt WITH(NOLOCK)
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK) ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN dbo.eBPlayTran ebpt WITH(NOLOCK) ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN dbo.eBPlayTranAgent ebpta WITH(NOLOCK) ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0
	GROUP BY tt.AdmissionID;

	-- DBML
	
	/*DECLARE @sRtnLst TABLE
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
		wSettleCurrCode VARCHAR(3),
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wRefNoBPlay varchar(200),
		wRemark varchar(100),
		wShowType VARCHAR(3)
    );
	SELECT * from @sRtnLst; 
	RETURN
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
		from dbo.mCage ca
		inner join @sCompList sc ON sc.wCompNo = ca.wCompNo
	END

	INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
		SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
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
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END

	DECLARE  @sYearMth varchar(6), @sDefaultMainCompNo INT, @sDefaultMainCage VARCHAR(14)
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))			
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)
    Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And convert(date, GETDATE()) between wStartDate And wEndDate         
		
	-- UAT mSettlePeriod 會無數
	SET	@sYearMth = ISNULL(@sYearMth, FORMAT(dbo.fnUTC8Now(),'yyyyMM'))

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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)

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
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wDate, wRolling, wShift, wRollDateTime, wYear, wMonth, wFxRate, wFxRateChip, wUpdBy, wRemark
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd WITH (nolock)
	INNER JOIN @sCompList c ON c.wCompNo = rtd.wCompNo
	INNER JOIN @sCageList ca ON ca.wCageCodeIn = rtd.wCageCodeIn
	WHERE((@pShiftDate IS NOT NULL AND rtd.wDate = @pShiftDate and rtd.wShift = @pShift)
	OR (@pFDate IS NOT NULL AND @pTDate IS NOT NULL AND (rtd.wRollDateTime between @pFDate and @pTDate))
	OR (@pYearMth <> '' AND rtd.wYear + rtd.wMonth = @pYearMth))

	;WITH cteAllRollTran AS
	(
		Select RowID, wCompNo, wCageCodeIn, wRefNoBPlay, wCardCode, wAgentCodeIn, wTranNo, wShowType, wPlayType, wCustType, wChipCode, wCurrCode, wSettleCurrCode, wTelbSessionID
		from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wRefNoBPlay, wCardCode, wAgentCodeIn, wTranNo, wShowType, wPlayType, wCustType, wChipCode, wCurrCode, wSettleCurrCode, wTelbSessionID
		from dbo.eRollTran WITH (nolock)
		WHERE ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
	),
	cteAllRollTranDtlForeign AS (
	   SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
	   UNION ALL
	   SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
	)
	SELECT DISTINCT rt.* INTO #sAllRollTran
	FROM #sAllRollTranDtl rtd WITH (nolock)
	INNER JOIN cteAllRollTran rt ON rt.wTranNo = rtd.wTranNo
	inner join #sTmpLevelList as v on v.wAgentCodeIn=rt.wAgentCodeIn
	LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID
	WHERE (@pChipType = '' OR 
	(@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR
	(@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL))))
	AND (@pPlayType = '' or @pPlayType = rt.wPlayType)
	AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
	AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
	AND (@pCustType = '' or @pCustType = rt.wCustType)
	And (@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )

	IF @pGroupByCardCode = N'Y'
	BEGIN		
		;with cteAllRollTranDtlForeign AS (
			 SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
			 UNION ALL
			 SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
		),
		cteAllRollTranDtlRatio AS (
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	     ),
		RollRatioSum as (
			select wReferRID, 
				sum(case when rr.wRollTypeCode = 'C' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wCashAmt,
				sum(case when rr.wRollTypeCode = 'S' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wCapitalAmt,
				sum(case when rr.wRollTypeCode = 'I' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wIOUAmt,
				sum(case when rr.wRollTypeCode = 'CI' then (CASE WHEN @pRtnCur = 'HKD' THEN  rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wCIOUAmt,
				sum(case when rr.wRollTypeCode = 'MI' then (CASE WHEN @pRtnCur = 'HKD' THEN  rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wMIOUAmt,
				rt.wCurrCode,
				rt.wSettleCurrCode,
				wCustType = ISNULL(rt.wCustType,''),
				wPlayType = ISNULL(rt.wPlayType,''),
				wChipCode = ISNULL(rt.wChipCode,''),
				wShowType = IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')) --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
			From #sAllRollTranDtl rd 
				inner Join cteAllRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
				INNER JOIN #sAllRollTran rt ON rd.wTranNo = rt.wTranNo
				inner join #sTmpLevelList as v on v.wAgentCodeIn=rt.wAgentCodeIn
				INNER JOIN @sCompList c ON c.wCompNo = rd.wCompNo
				INNER JOIN @sCageList ca ON ca.wCageCodeIn = rd.wCageCodeIn
				LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-15 E城碼特別Handle BE 的B數偷食算A數
			WHERE 	
				(@pChipType = '' OR 
					(@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
					(@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL)))) --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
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
				--AND	(ISNULL(@pCompNo,'') = '' OR rd.wCompNo In (Select wCompNo From @sCompList))
				--AND	(ISNULL(@pCageCodeIn,'') = '' OR rd.wCageCodeIn In (Select wCageCodeIn From @sCageList))
				And (@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
			group by wReferRID , rt.wCurrCode, rt.wCustType, rt.wPlayType, rt.wChipCode, rt.wSettleCurrCode, IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,''))
			)
		INSERT INTO #sTmpRollingList
				( wCompNo, wAgentCodeIn, wCageCodeIn, wCardCode, wDate, wShift, wRollDateTime, wRolling, wCashAmt, wCapitalAmt, wIOUAmt,
					wCIOUAmt, wMIOUAmt, wUpdBy, wCurrCode, wPlayType, wChipCode, wRefNoBPlay, wRemark, wSettleCurrCode, wShowType)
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
			rd.wRemark,
			rs.wSettleCurrCode,
			rs.wShowType
		from #sAllRollTran rt  
			inner join #sAllRollTranDtl rd  on rt.wTranNo = rd.wTranNo 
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
		with cteAllRollTranDtlForeign AS (
			 SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
			 UNION ALL
			 SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
		),
		cteAllRollTranDtlRatio AS (
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	     ),
		RollRatioSum as (
			select wReferRID, 
				sum(case when rr.wRollTypeCode = 'C' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wCashAmt,
				sum(case when rr.wRollTypeCode = 'S' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wCapitalAmt,
				sum(case when rr.wRollTypeCode = 'I' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wIOUAmt,
				sum(case when rr.wRollTypeCode = 'CI' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wCIOUAmt,
				sum(case when rr.wRollTypeCode = 'MI' then (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) else 0 end)/10000 as wMIOUAmt,
				rt.wCurrCode,
				rt.wSettleCurrCode,
				wCustType = ISNULL(rt.wCustType,''),
				wPlayType = ISNULL(rt.wPlayType,''),
				wChipCode = ISNULL(rt.wChipCode,''),
				wShowType = IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')) --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
			From #sAllRollTranDtl rd 
				inner Join cteAllRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
				INNER JOIN #sAllRollTran rt ON rd.wTranNo = rt.wTranNo
				inner join #sTmpLevelList as v on v.wAgentCodeIn=rt.wAgentCodeIn
				INNER JOIN @sCompList c ON c.wCompNo = rd.wCompNo
				INNER JOIN @sCageList ca ON ca.wCageCodeIn = rd.wCageCodeIn
				LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-15 E城碼特別Handle BE 的B數偷食算A數
			WHERE 	
				(@pChipType = '' OR 
					(@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
					(@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL)))) --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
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
				--AND	(ISNULL(@pCompNo,'') = '' OR rt.wCompNo In (Select wCompNo From @sCompList))
				--AND	(ISNULL(@pCageCodeIn,'') = '' OR rd.wCageCodeIn In (Select wCageCodeIn From @sCageList))
				And 
					(@pShowTour ='' or 
					(@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
					(@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
			group by wReferRID, rt.wCurrCode, rt.wCustType, rt.wPlayType, rt.wChipCode, rt.wSettleCurrCode,IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')))
		INSERT INTO #sTmpRollingList
				( wCompNo, wAgentCodeIn, wCageCodeIn, wCardCode, wDate, wShift, wRollDateTime, wRolling, wCashAmt, wCapitalAmt, wIOUAmt,
					wCIOUAmt, wMIOUAmt, wUpdBy, wCurrCode, wPlayType, wChipCode, wRefNoBPlay, wRemark, wSettleCurrCode, wShowType)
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
			'' AS wRemark,
			rs.wSettleCurrCode,
			rs.wShowType
		from #sAllRollTran rt  
			inner join #sAllRollTranDtl rd  on rt.wTranNo = rd.wTranNo 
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
			rt.wRefNoBPlay,
			rs.wSettleCurrCode,
			rs.wShowType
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
		strl.wSettleCurrCode,
		strl.wPlayType, 
		strl.wChipCode, 
		strl.wRefNoBPlay, 
		strl.wRemark,
		strl.wShowType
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
	LEFT JOIN #sPropsChipAcct pca 
		ON pca.wAgentCodeIn = strl.wAgentCodeIn
	WHERE (ag.wStatus='A' OR @pIncludeInactiveAccount='Y') AND
		  (pca.wAgentCodeIn IS NULL OR @pIsExcludePropsChipAcctRolling = 'N')
	ORDER BY 
		strl.wRollDateTime desc, 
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

	IF OBJECT_ID('tempdb..#sPropsChipAcct') IS NOT NULL
		DROP TABLE #sPropsChipAcct

	IF OBJECT_ID('tempdb..#sTelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #sTelebetTranAPlayBEX

	EXEC sp_xml_removedocument @sDocHandle
END

GO
