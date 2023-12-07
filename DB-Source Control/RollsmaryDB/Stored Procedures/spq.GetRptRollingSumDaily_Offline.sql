SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

----------------------------------------------------------------------------------------------------------------
/* 
	轉碼日報表

	Note :
	if ShowSubLevel is 'Y' must input the agentcode

	if AgentLevel = 0 ,
	-	allow to select AgentCode
	-   AgentCode not allow empty
	-	ShowSubLevel allow N & Y

	if AgentLevel is 1 or 2
	-	allow to select AgentCode
	-	showSubLevel must be 'G'

	if AgentLevel is 3 or 4
	-	allow to select AgentCode
	-	showSubLevel can be 'N' or 'G'
*/

CREATE PROCEDURE [spq].[GetRptRollingSumDaily_Offline]
(	
-- AgentLevel =0
	-- exec [spq].[GetRptRollingSumDaily] 0, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '09/02/2012', 'Y', '', 'Y'
	-- exec [spq].[GetRptRollingSumDaily] 0, '1000010180', '', 'Y', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '09/02/2012', 'N', 'V', 'N'	
-- exec [spq].[GetRptRollingSumDaily] 0, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '12/31/2014', 'N', '', 'Y'	


-- AgentLevel >0 
	-- exec [spq].[GetRptRollingSumDaily] 3, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '09/02/2012', 'Y', '', 'N'
	-- exec [spq].[GetRptRollingSumDaily] 3, '1000033701', '', 'G', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '01/30/2013', 'Y', '', 'N'
	-- exec [spq].[GetRptRollingSumDaily] 1, '', '', 'G', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '09/02/2012', 'Y', '', 'N'

	-- exec [spq].[GetRptRollingSumDaily] 2, '', '', 'G', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '06/09/2015', 'Y', '', 'Y', '', 'HKD', '', 'A', '', '', '', ''


	/*

		declare @sCompNoXML xml
		set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
		declare @sCageXML xml
		set @sCageXML=convert(xml,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="6200000001"/><Record wCageCodeIn="1800000001"/><Record wCageCodeIn="6100000001"/><Record wCageCodeIn="7000000001"/></DataSet>')

		-- AgentLevel =0
		EXEC spq.GetRptRollingSumDaily 
			@pAgentLevel = 0, -- int
			@pAgentCodeIn = '', -- varchar(14)
			@pShowLineGrp = N'', -- nvarchar(10)
			@pShowSubLevel = 'N', -- varchar(1)
			@pCompNoXML = @sCompNoXML,
			@pCageXML = @sCageXML,				
			@pDate = '09/02/2012', -- date
			@pIncludeOthLineGrp = 'Y', -- varchar(1)
			@pLineGrp = N'', -- nvarchar(10)
			@pGroupByCardCode = 'Y', -- varchar(1)
			@pShowTour = '', -- varchar(1)
			@pRtnCur = '', -- varchar(3)
			@pLocationGrp = '', -- varchar(15)
			@pChipType = '', -- varchar(1)
			@pChipCode = '', -- varchar(10)
			@pCurrCode = '', -- varchar(3)
			@pPlayType = '', -- varchar(10)
			@pCustType = '', -- varchar(1)
			@pIsCompAcc = 'N', -- varchar(1)
			@pLang = 'en-GB' -- varchar(10)

		-- AgentLevel >0 
		EXEC spq.GetRptRollingSumDaily 
			@pAgentLevel = 3, -- int
			@pAgentCodeIn = '', -- varchar(14)
			@pShowLineGrp = N'', -- nvarchar(10)
			@pShowSubLevel = 'N', -- varchar(1)
			@pCompNoXML = @sCompNoXML,
			@pCageXML = @sCageXML,	
			@pDate = '09/02/2012', -- date
			@pIncludeOthLineGrp = 'Y', -- varchar(1)
			@pLineGrp = N'', -- nvarchar(10)
			@pGroupByCardCode = 'N', -- varchar(1)
			@pShowTour = '', -- varchar(1)
			@pRtnCur = '', -- varchar(3)
			@pLocationGrp = '', -- varchar(15)
			@pChipType = '', -- varchar(1)
			@pChipCode = '', -- varchar(10)
			@pCurrCode = '', -- varchar(3)
			@pPlayType = '', -- varchar(10)
			@pCustType = '', -- varchar(1)
			@pIsCompAcc = 'N', -- varchar(1)
			@pLang = 'en-GB' -- varchar(10)
	*/



	@pAgentLevel		AS	INT,		-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pAgentCodeIn		AS	VARCHAR(14),       -- (available if @pAgentLevel = 0 else set empty)	
	@pShowLineGrp		AS  NVARCHAR(10),		-- 只顯示 one line Group (A-Z)
	@pShowSubLevel      AS	VARCHAR(1),		-- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
    @pCompNoXML				XML,
    --@pCompNo				VARCHAR(200) = NULL,
	@pCageXML				XML,
	--@pCageCodeIn			VARCHAR(2000) = NULL,
    @pDate				AS	DATE = NULL,
	@pIncludeOthLineGrp AS	VARCHAR(1),			-- Include Other Line Group Counter (Y/N)
	@pLineGrp			AS	NVARCHAR(10),
	@pGroupByCardCode	AS	VARCHAR(1),			-- Whether group by card code (Y) or not (N)
	@pShowTour			AS	VARCHAR(1)='',		-- ''= 所有 / N = 非海外團 / T = 海外團 
	@pRtnCur			AS	VARCHAR(3) = '',
	@pLocationGrp		AS	VARCHAR(15) = 'mac01',
	@pChipType			AS	VARCHAR(1) = '',
	@pChipCode			AS	VARCHAR(10) = '',
	@pCurrCode			AS	VARCHAR(3) = '',
	@pPlayType			AS	VARCHAR(10) = '',
	@pCustType			AS	VARCHAR(1) = '',
	@pIsCompAcc			AS	VARCHAR(1) = 'N',
	@pAgentCodeIn_CompRelate AS VARCHAR(14) = '',
	@pLang				AS	VARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE	@sDocHandle INT;

	-- Handle Parameter sniffing
	declare 
	@sAgentLevel as	int,
	@sAgentCodeIn AS varchar(14),
	@sShowLineGrp as nvarchar(10),
	@sShowSubLevel as varchar(1),
	@sCompNo as XML, 
	@sDate as DATE,
	@sIncludeOthLineGrp as varchar(1),
	@sLineGrp as nvarchar(10),
	@sGroupByCardCode AS varchar(1),
	@sShowTour AS varchar(1),
	@sRtnCur AS VARCHAR(3),	
	@sChipType AS VARCHAR(1),
	@sChipCode AS VARCHAR(10),
	@sCurrCode AS VARCHAR(3),
	@sPlayType AS VARCHAR(10),
	@sCustType AS VARCHAR(1);


	SET @pCustType = Replace(@pCustType,',','')

	set @sAgentLevel = @pAgentLevel;
	set @sAgentCodeIn = @pAgentCodeIn;
	set @sShowLineGrp = @pShowLineGrp;
	set @sShowSubLevel = @pShowSubLevel
	set @sCompNo = @pCompNoXML;
	set @sDate = @pDate;
	set @sIncludeOthLineGrp = @pIncludeOthLineGrp;
	set @sLineGrp = @pLineGrp;
	set @sGroupByCardCode = @pGroupByCardCode;
	set @sShowTour = @pShowTour;
	set @sRtnCur = @pRtnCur;
	set @sChipType = @pChipType;
	set @sChipCode = @pChipCode;
	set @sCurrCode = @pCurrCode;
	set @sPlayType = @pPlayType;
	set @sCustType = @pCustType;

	DECLARE 
    	@sYearMth VARCHAR(6);

	--for edmx	
	/*
	DECLARE @sRollList TABLE
    (		
		RecType varchar(2),		
		wCompNo int,
		wCageCodeIn varchar(14),
		wCompName nvarchar(30),
		wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wLineGrp nvarchar(10),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),		
		wDayCashRollS NUMERIC(22,4) default 0, 
		wDayCashRollC NUMERIC(22,4) default 0, 
		wDayIOURoll NUMERIC(22,4) default 0, 
		wDayCIOURoll NUMERIC(22,4) default 0, 
		wDayMIOURoll NUMERIC(22,4) default 0,
		wDayTotRollAmt NUMERIC(22,4) default 0,
		wMthCashRollS NUMERIC(22,4) default 0, 
		wMthCashRollC NUMERIC(22,4) default 0, 
		wMthIOURoll NUMERIC(22,4) default 0, 
		wMthCIOURoll NUMERIC(22,4) default 0, 
		wMthMIOURoll NUMERIC(22,4) default 0,
		wMthTotRollAmt NUMERIC(22,4) default 0,
		wCardCode nvarchar(20),	
		wCurrCode varchar(3)
    );
	Select * from @sRollList return
	--*/

	-------------------------------------
	create table #sCompList
	(
		wCompNo Int
	);

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

	Create table #sRollList (
		wRowID int IDENTITY(1,1) NOT NULL,
		wCompNo int,
		wCageCodeIn VARCHAR(14),
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wLineGrp nvarchar(10),
		wViewGrp nvarchar(10),
		wDayCashRollS NUMERIC(22,4) default 0,		-- Daily Rolling Amount
		wDayCashRollC NUMERIC(22,4) default 0,
		wDayIOURoll NUMERIC(22,4) default 0,
		wDayCIOURoll NUMERIC(22,4) default 0,
		wDayMIOURoll NUMERIC(22,4) DEFAULT 0,
        wDayTotRollAmt NUMERIC(22,4) default 0,
		wMthCashRollS NUMERIC(22,4) default 0,		-- Month Rolling Amount
		wMthCashRollC NUMERIC(22,4) default 0,
		wMthIOURoll NUMERIC(22,4) default 0,
		wMthCIOURoll NUMERIC(22,4) default 0,
		wMthMIOURoll NUMERIC(22,4) DEFAULT 0,
		wMthTotRollAmt NUMERIC(22,4) default 0,
        wRecType varchar(2),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wCurrCode varchar(3) NULL DEFAULT ''
	)
	CREATE CLUSTERED INDEX idx_tmp_RollList ON #sRollList(wRowID)

	CREATE TABLE #sTmpResult (
		RecType varchar(2),		
		wCompNo int,
		wCageCodeIn varchar(14),
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wLineGrp nvarchar(10),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),		
		wDayCashRollS NUMERIC(22,4) default 0, 
		wDayCashRollC NUMERIC(22,4) default 0, 
		wDayIOURoll NUMERIC(22,4) default 0, 
		wDayCIOURoll NUMERIC(22,4) default 0, 
		wDayMIOURoll NUMERIC(22,4) default 0,
		wDayTotRollAmt NUMERIC(22,4) default 0,
		wMthCashRollS NUMERIC(22,4) default 0, 
		wMthCashRollC NUMERIC(22,4) default 0, 
		wMthIOURoll NUMERIC(22,4) default 0, 
		wMthCIOURoll NUMERIC(22,4) default 0, 
		wMthMIOURoll NUMERIC(22,4) default 0,
		wMthTotRollAmt NUMERIC(22,4) default 0,
		wCardCode nvarchar(20),	
		wCurrCode varchar(3)
	)
	CREATE CLUSTERED INDEX idx_tmp_TmpResult ON #sTmpResult(wAgentCodeIn)

	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)
	CREATE CLUSTERED INDEX idx_tmp_taTmpLevelList ON #sTmpLevelList(wAgentCodeIn)

	Create table #sTmpLevelListOwn (		
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wShareLevel int,
		wLineGrp nvarchar(10),
		wViewGrp nvarchar(10)
	)
	CREATE CLUSTERED INDEX idx_tmp_taTmpLevelListOwn ON #sTmpLevelListOwn(wAgentCodeIn)

   	Create table #sExcludeAgentLst
	(
		wCompNo			INT,
		wAgentCodeIn	VARCHAR(14),
		unique (wCompNo, wAgentCodeIn)
	) 

	Create table #sSettlePeriod
	(
		wCompNo			INT,
		wCageCodeIn		VARCHAR(14),
		wStartDate		DATE,
		wEndDate		DATE,
		wYearMth		VARCHAR(6),
        wPeriodCodeIn	VARCHAR(14)
	)
     CREATE CLUSTERED INDEX idx_tmp_taSettlePeriod ON #sSettlePeriod(wCompNo, wCageCodeIn)

    CREATE TABLE #sRollTranNo (
    	wTranNo			VARCHAR(14) 
    )
	 CREATE CLUSTERED INDEX idx_tmp_taRollTranNo ON #sRollTranNo(wTranNo)

	CREATE TABLE #sCompAccLst (
		wAgentCodeIn VARCHAR(14)
	)
	-------------------------------------------------------------------------------
	--Insert into #sCompList (wCompNo) Select item from dbo.fnSplit(@sCompNo, ',') WHERE item != '';
	-------------------------------------------------------------------------------
	--Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    --Delete from @sCageList Where wCageCodeIn is NULL
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
	    
	INSERT INTO
		#sCompList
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

	--Handle No Cage Input from API Problem
	IF NOT EXISTS (SELECT 1 from @sCageList where wCageCodeIn != '') 
	BEGIN
		INSERT INTO @sCageList
		SELECT distinct ca.wCageCodeIn
		from RollsMary.dbo.mCage ca
		INNER JOIN #sCompList sc ON sc.wCompNo = ca.wCompNo
	END 
    -------------------------------------------------------------------------------
	IF (@sIncludeOthLineGrp = 'N') begin
		Insert into #sExcludeAgentLst (wCompNo, wAgentCodeIn)
			select rCompNo, rAgentCodeIn FROM RollsMary.dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
               FROM #sCompList c
               FOR XML PATH(''), TYPE).value('.', 'varchar(200)'),1,1,'')))
	END;

	WITH cteAllWriteSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary_Offline.dbo.mSettlePeriod msp
	), cteAllReadSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary.dbo.mSettlePeriod msp
		LEFT JOIN cteAllWriteSettlePeriod wsp
		ON wsp.wCompNo = msp.wCompNo
		AND wsp.wCageCodeIn = msp.wCageCodeIn
		AND wsp.wPeriodCodeIn = msp.wPeriodCodeIn
		WHERE wsp.wCompNo IS NULL
		AND wsp.wCageCodeIn IS NULL
		AND wsp.wperiodCodeIn IS NULL
	), cteAllSettlePeriod AS (
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllWriteSettlePeriod
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllReadSettlePeriod
	)
	INSERT INTO 
    	#sSettlePeriod (wCompNo, wCageCodeIn, wStartDate, wEndDate, wYearMth, wPeriodCodeIn)
	SELECT 
    	ms.wCompNo, ms.wCageCodeIn, wStartDate, wEndDate, wYear + wMonth, wPeriodCodeIn
    FROM 
    	cteAllSettlePeriod ms
    INNER JOIN
    	#sCompList sc ON sc.wCompNo = ms.wCompNo
	INNER JOIN 
		@sCageList scl ON scl.wCageCodeIn = ms.wCageCodeIn
	WHERE
		@sDate BETWEEN wStartDate and wEndDate

	SELECT TOP 1 @sYearMth = wYearMth FROM #sSettlePeriod

	-- SHR_MODE ----------------------------------------------------------------
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    DECLARE @sSHRMode VARCHAR(1) = 'N'
   	SELECT @sSHRMode = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL'    	
	--
	IF RollsMary.dbo.fnSHRInterfaceOn(@sAgentCodeIn)  = 'Y' OR (@sAgentLevel=1 AND @sSHRMode = 'Y') BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END

    ----------------------------------------------------------------------------    
	if @sAgentLevel = 0 begin
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as mAgentLevel
			From RollsMary.dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@sAgentCodeIn,@sAgentLevel,'Y') vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
				where
				((@sShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
				(@sShowSubLevel In ('Y','G')))

		INSERT #sTmpLevelListOwn
			SELECT vs.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, vs.wShareLevel, m.wLineGrp, m.wViewGrp
				FROM RollsMary.dbo.mAgentLevel vs
					LEFT JOIN RollsMary.dbo.mAgent m ON m.wAgentCodeIn = vs.wAgentCodeIn 
				WHERE (vs.wEffectYearMth <= @sYearMth AND (vs.wExpireYearMth ='' OR vs.wExpireYearMth >= @sYearMth)) AND
						vs.wAgentCodeIn = vs.wLvlAgentCodeIn
	END
	ELSE BEGIN
		INSERT INTO #sTmpLevelList
			SELECT vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0, wLevel
			FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y','',@sAgentCodeIn,@sAgentLevel,'Y') vs 
				LEFT JOIN RollsMary.dbo.mAgent ag ON ag.wAgentCodeIn=vs.wAgentCodeIn
				WHERE wLevel = @sAgentLevel AND
				((@sShowSubLevel = 'N' AND vs.wAgentCodeIn = vs.wLvlAgentCodeIn) OR
				(@sShowSubLevel IN ('Y','G')))
	END

	---------------------------------------------------------------------
	--Add company account list in temp table.
	INSERT INTO #sCompAccLst (wAgentCodeIn)
	SELECT mac.wValue
	FROM RollsMary.dbo.mAgentCategory mac
	WHERE mac.wType = 'COMP_ACC'
		AND mac.wYearMth = @sYearMth


	--------------------------------------------------------------------------------------
 	-- All RollTran	
    --------------------------------------------------------------------------------------	

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))

			DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);


		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllWriteRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode, wCageCodeIn, wPlayType, wChipCode, wCustType
		, wCompNo, wCardCode, wRefNoForeign
		from RollsMary_Offline.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode, wCageCodeIn, wPlayType, wChipCode, wCustType
		, wCompNo, wCardCode, wRefNoForeign
		from RollsMary_Offline.dbo.eRollTran WITH (nolock)
	)
	, cteAllReadRollTran AS
	(
		Select vrt.RowID, vrt.wTranNo, vrt.wAgentCodeIn, vrt.wShowType, vrt.wCurrCode, vrt.wCageCodeIn, vrt.wPlayType, vrt.wChipCode, vrt.wCustType
		, vrt.wCompNo, vrt.wCardCode, vrt.wRefNoForeign
		from RollsMary.arch.vwRollTran vrt WITH (nolock) 
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
		WHERE wrt.wTranNo IS NULL
		AND @sUseArchRollTran = 'Y'
		UNION ALL
		Select ert.RowID, ert.wTranNo, ert.wAgentCodeIn, ert.wShowType, ert.wCurrCode, ert.wCageCodeIn, ert.wPlayType, ert.wChipCode, ert.wCustType
		, ert.wCompNo, ert.wCardCode, ert.wRefNoForeign
		from RollsMary.dbo.eRollTran ert WITH (nolock)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
		WHERE wrt.wTranNo IS NULL
	)
	, cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode, wCageCodeIn, wPlayType, wChipCode, wCustType
		, wCompNo, wCardCode, wRefNoForeign
		from cteAllWriteRollTran
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode, wCageCodeIn, wPlayType, wChipCode, wCustType
		, wCompNo, wCardCode, wRefNoForeign
		from cteAllReadRollTran
	)
	,cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
		wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
		wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from RollsMary.dbo.eRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
		wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
		wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)        
	)
	SELECT DISTINCT rt.* INTO #sAllRollTran
	FROM cteAllRollTran rt
	INNER JOIN
		#sTmpLevelList filAgent ON rt.wAgentCodeIn = filAgent.wAgentCodeIn 
	INNER JOIN
		cteAllRollTranDtl rd ON rt.wTranNo = rd.wTranNo
	INNER JOIN
		#sCompList c ON rd.wCompNo = c.wCompNo
	INNER JOIN
		@sCageList scl ON rd.wCageCodeIn = scl.wCageCodeIn
	INNER JOIN
		RollsMary.dbo.mAgent a ON rt.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		#sExcludeAgentLst fil ON rt.wCompNo = fil.wCompNo AND rt.wAgentCodeIn = fil.wAgentCodeIn
	AND 
    	(@sChipType = '' OR 
		(@sChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
		(@sChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))
    AND (@sPlayType = '' or @sPlayType = rt.wPlayType)
    AND (@sChipCode = '' or @sChipCode = rt.wChipCode)
    AND (@sCurrCode = '' or @sCurrCode = rt.wCurrCode)
    AND (@sCustType = '' or @sCustType = rt.wCustType)
	WHERE
		(@sShowTour ='' or 
		(@sShowTour ='N' and rt.wRefNoForeign = '') or
		(@sShowTour ='T' and rt.wRefNoForeign != ''))
	AND 
    	(@sChipType = '' OR 
		(@sChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
		(@sChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))
    AND (@sPlayType = '' or @sPlayType = rt.wPlayType)
    AND (@sChipCode = '' or @sChipCode = rt.wChipCode)
    AND (@sCurrCode = '' or @sCurrCode = rt.wCurrCode)
    AND (@sCustType = '' or @sCustType = rt.wCustType)
	AND (@pIsCompAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)))    
	AND (
			(@pLineGrp = '' AND fil.wCompNo IS NULL)
		OR
			(@pLineGrp != '' AND (a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp))
		)   	 

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
		wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
		wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from RollsMary.dbo.eRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
		wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
		wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)        
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd WITH (nolock)	
	inner join #sAllRollTran rt ON rt.wTranNo = rtd.wTranNo
	inner join #sSettlePeriod sp on sp.wCompNo = rt.wCompNo AND sp.wCageCodeIn = rtd.wCageCodeIn
	WHERE rtd.wDate between sp.wStartDate and @sDate
	AND	rtd.wCompNo In (Select wCompNo From #sCompList)
	AND rtd.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)


    --------------------------------------------------------------------------------------
 	-- Target RollTranNo
    --------------------------------------------------------------------------------------
    INSERT INTO
    	#sRollTranNo (wTranNo)
    SELECT 
    	wTranNo
    FROM
    	#sAllRollTran rt
	--INNER JOIN
	--	#sTmpLevelList filAgent ON rt.wAgentCodeIn = filAgent.wAgentCodeIn 
	--INNER JOIN
	--	#sCompList c ON rt.wCompNo = c.wCompNo
	--INNER JOIN
	--	@sCageList scl ON scl.wCageCodeIn = rt.wCageCodeIn
	--LEFT JOIN
	--	#sExcludeAgentLst fil ON rt.wCompNo = fil.wCompNo AND rt.wAgentCodeIn = fil.wAgentCodeIn  
	--INNER JOIN
	--	mAgent a ON rt.wAgentCodeIn = a.wAgentCodeIn
 --   WHERE
	--	(@sShowTour ='' or 
	--	(@sShowTour ='N' and rt.wRefNoForeign = '') or
	--	(@sShowTour ='T' and rt.wRefNoForeign != ''))
	--AND 
 --   	(@sChipType = '' OR 
	--	(@sChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
	--	(@sChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))
 --   AND (@sPlayType = '' or @sPlayType = rt.wPlayType)
 --   AND (@sChipCode = '' or @sChipCode = rt.wChipCode)
 --   AND (@sCurrCode = '' or @sCurrCode = rt.wCurrCode)
 --   AND (@sCustType = '' or @sCustType = rt.wCustType)
	--AND (
	--		(@pLineGrp = '' AND fil.wCompNo IS NULL)
	--	OR
	--		(@pLineGrp != '' AND (a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp))
	--	)   
	--AND (@pIsCompAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)))   
	GROUP BY
		wTranNo  
	ORDER BY
		wTranNo 
    --------------------------------------------------------------------------------------

	if @sAgentLevel = 0 begin
		;WITH cteAllRollTranDtlRatio AS (
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
			UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.dbo.eRollTranDtlRatio AS ertdr
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'            
	     ),
		cteRollTranDtlRatio AS (
			SELECT 
				wReferRID, S = SUM(ISNULL([s], 0)), C = SUM(ISNULL([C], 0)), I=SUM(ISNULL([I], 0)), CI = SUM(ISNULL([CI], 0)),MI=SUM(ISNULL([MI],0))
			FROM 
				(SELECT rr.* FROM #sAllRollTranDtl rd 
					INNER JOIN cteAllRollTranDtlRatio rr ON rr.wReferRID=rd.RowID
					INNER JOIN #sSettlePeriod sp ON sp.wCompNo = rd.wCompNo AND sp.wCageCodeIn = rd.wCageCodeIn
					WHERE 
						rd.wDate BETWEEN sp.wStartDate AND @sDate
						AND	rd.wCompNo IN (SELECT wCompNo FROM #sCompList)
						AND rd.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
				) AS rr
				PIVOT(SUM(wRollRatio) FOR wRollTypeCode IN ([S],[C],[I],[CI],[MI])) AS pt
			GROUP BY
				wReferRID
		)
		, RollSum AS (
				SELECT rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn,
					-- Day Rolling Sum
					SUM(CASE WHEN rd.wDate = @sDate THEN rr.S *
							(CASE WHEN @sRtnCur = 'HKD' THEN  rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						ELSE
							0
						END) AS wDayCashRollS,
					SUM(CASE WHEN rd.wDate = @sDate THEN rr.c * 				
							(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						ELSE
							0
						END) AS wDayCashRollC,
					SUM(CASE WHEN rd.wDate = @sDate THEN rr.i * 
							(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						ELSE
							0
						END) AS wDayIOURoll,
					SUM(CASE WHEN rd.wDate = @sDate THEN rr.ci * 
							(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						ELSE
							0
						END) AS wDayCIOURoll,
					SUM(CASE WHEN rd.wDate = @sDate THEN rr.mi * 
							(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						ELSE
							0
						END) AS wDayMIOURoll,
					-- Month Rolling Sum
					SUM((CASE WHEN @sRtnCur = 'HKD' THEN rr.s * rd.wFxRate * rd.wFxRateChip ELSE rr.s END)) AS wMthCashRollS,
					SUM((CASE WHEN @sRtnCur = 'HKD' THEN rr.c * rd.wFxRate * rd.wFxRateChip ELSE rr.c END)) AS wMthCashRollC,
					SUM((CASE WHEN @sRtnCur = 'HKD' THEN rr.i * rd.wFxRate * rd.wFxRateChip ELSE rr.i END)) AS wMthIOURoll,
					SUM((CASE WHEN @sRtnCur = 'HKD' THEN rr.ci * rd.wFxRate * rd.wFxRateChip ELSE rr.ci END)) AS wMthCIOURoll,
					SUM((CASE WHEN @sRtnCur = 'HKD' THEN rr.mi * rd.wFxRate * rd.wFxRateChip ELSE rr.mi END)) AS wMthMIOURoll,
										
					(CASE WHEN @sRtnCur = 'HKD' THEN 'HKD' ELSE rt.wCurrCode END) AS wCurrCode,
					wCustType = ISNULL(rt.wCustType,''),
					wPlayType = ISNULL(rt.wPlayType,''),
					wChipCode = ISNULL(rt.wChipCode,'')
				FROM #sAllRollTranDtl rd 
					INNER JOIN #sRollTranNo filRT ON rd.wTranNo = filRT.wTranNo
					INNER JOIN cteRollTranDtlRatio rr ON rd.RowID = rr.wReferRid
					INNER JOIN #sAllRollTran rt ON rt.wTranNo = rd.wTranNo
					INNER JOIN #sSettlePeriod sp ON sp.wCompNo = rt.wCompNo AND sp.wCageCodeIn = rd.wCageCodeIn
				WHERE 
					rd.wDate BETWEEN sp.wStartDate AND @sDate
					AND	rd.wCompNo IN (SELECT wCompNo FROM #sCompList)
					AND rd.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
				GROUP BY rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn, rt.wCurrCode, rt.wPlayType, rt.wChipCode, rt.wCustType)
		----
		INSERT INTO #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, 
				wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll,wDayMIOURoll, wDayTotRollAmt,
				wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll,wMthMIOURoll, wMthTotRollAmt, wSort1, wSort2, wSort3, wCurrCode)
			SELECT rs.wCompNo, rs.wCageCodeIn,
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wAgentCodeIn ELSE m.wAgentCodeIn END) AS wAgentCodeIn, 
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wAgentCode ELSE m.wAgentCode END) AS wAgentCode, 
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wAgentCode_Display ELSE m.wAgentCode_Display END) AS wAgentCode_Display, 
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wCName ELSE m.wAgentCName END) AS wCName, 
				m.wLineGrp, m.wViewGrp,
				rs.wDayCashRollS, rs.wDayCashRollC, rs.wDayIOURoll, rs.wDayCIOURoll,rs.wDayMIOURoll, (rs.wDayCashRollS + rs.wDayCashRollC + rs.wDayIOURoll + rs.wDayCIOURoll+rs.wDayMIOURoll),
				rs.wMthCashRollS, rs.wMthCashRollC, rs.wMthIOURoll, rs.wMthCIOURoll,rs.wMthMIOURoll, (rs.wMthCashRollS + rs.wMthCashRollC + rs.wMthIOURoll + rs.wMthCIOURoll+rs.wMthMIOURoll),
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wSort1 ELSE m.wSort1 END) AS wSort1,
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wSort2 ELSE m.wSort2 END) AS wSort2,
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wSort3 ELSE m.wSort3 END) AS wSort3,
				rs.wCurrCode
			FROM RollSum rs 
				INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn = rs.wAgentCodeIn				
				LEFT JOIN #sTmpLevelListOwn m ON m.wAgentCodeIn = rs.wAgentCodeIn
				LEFT JOIN RollsMary_Offline.dbo.mAgent m2 ON m2.wAgentCodeIn = v.wLvlAgentCodeIn				
			WHERE (@sShowLineGrp='' OR m2.wLineGrp=@sShowLineGrp)
				AND (@sLineGrp = '' OR m2.wLineGrp = @sLineGrp OR m2.wViewGrp = @sLineGrp)
				AND (v.wShareLevel IS NULL OR v.wShareLevel=m.wShareLevel)
	END
	-- for case of AgentLevel > 0
	ELSE BEGIN
		-- 不包括下線
		IF @sShowSubLevel ='N' begin
			;WITH cteAllRollTranDtlRatio AS (
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
				UNION ALL
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
				UNION ALL
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.dbo.eRollTranDtlRatio AS ertdr
				UNION ALL
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'                
				),
				RollSum AS (
					SELECT rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn,
						-- Day Rolling Sum
						SUM(CASE WHEN rd.wDate = @sDate THEN
								(CASE WHEN rr.wRollTypeCode = 'S' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							ELSE
								0
							END) AS wDayCashRollS,
						SUM(CASE WHEN rd.wDate = @sDate THEN					
								(CASE WHEN rr.wRollTypeCode = 'C' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							ELSE
								0
							END) AS wDayCashRollC,
						SUM(CASE WHEN rd.wDate = @sDate THEN
								(CASE WHEN rr.wRollTypeCode = 'I' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							ELSE
								0
							END) AS wDayIOURoll,
						SUM(CASE WHEN rd.wDate = @sDate THEN
								(CASE WHEN rr.wRollTypeCode = 'CI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							ELSE
								0
							END) AS wDayCIOURoll,
						SUM(CASE WHEN rd.wDate = @sDate THEN
								(CASE WHEN rr.wRollTypeCode = 'MI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							ELSE
								0
							END) AS wDayMIOURoll,

						-- Month Rolling Sum
						SUM((CASE WHEN rr.wRollTypeCode = 'S' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) AS wMthCashRollS,
						SUM((CASE WHEN rr.wRollTypeCode = 'C' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) AS wMthCashRollC,
						SUM((CASE WHEN rr.wRollTypeCode = 'I' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) AS wMthIOURoll,
						SUM((CASE WHEN rr.wRollTypeCode = 'CI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) AS wMthCIOURoll,
						SUM((CASE WHEN rr.wRollTypeCode = 'MI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) AS wMthMIOURoll,
						(CASE WHEN @sRtnCur = 'HKD' THEN 'HKD' ELSE rt.wCurrCode END) AS wCurrCode,
						wCustType = ISNULL(rt.wCustType,''),
						wPlayType = ISNULL(rt.wPlayType,''),
						wChipCode = ISNULL(rt.wChipCode,'')
					FROM #sAllRollTranDtl rd 
						INNER JOIN #sRollTranNo fil ON rd.wTranNo = fil.wTranNo
						INNER JOIN cteAllRollTranDtlRatio rr	ON rd.RowID = rr.wReferRid
						INNER JOIN #sAllRollTran rt ON rt.wTranNo = rd.wTranNo
						INNER JOIN #sSettlePeriod sp ON sp.wCompNo = rt.wCompNo AND sp.wCageCodeIn = rd.wCageCodeIn						
					WHERE 
						rd.wDate BETWEEN sp.wStartDate AND @sDate
						AND	rd.wCompNo IN (SELECT wCompNo FROM #sCompList)
						AND rd.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
					GROUP BY rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn, rt.wCurrCode, rt.wPlayType, rt.wCustType, rt.wChipCode)
			----
			INSERT INTO #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp,
					wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll,wDayMIOURoll, wDayTotRollAmt,
					wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll,wMthMIOURoll, wMthTotRollAmt, wSort1, wSort2, wSort3, wCurrCode)
				SELECT rs.wCompNo, rs.wCageCodeIn, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, m.wViewGrp,
					rs.wDayCashRollS, rs.wDayCashRollC, rs.wDayIOURoll, rs.wDayCIOURoll,rs.wDayMIOURoll, (rs.wDayCashRollS + rs.wDayCashRollC + rs.wDayIOURoll + rs.wDayCIOURoll+rs.wDayMIOURoll),
					rs.wMthCashRollS, rs.wMthCashRollC, rs.wMthIOURoll, rs.wMthCIOURoll,rs.wMthMIOURoll, (rs.wMthCashRollS + rs.wMthCashRollC + rs.wMthIOURoll + rs.wMthCIOURoll+rs.wMthMIOURoll),
					m.wSort1, m.wSort2, m.wSort3,
					rs.wCurrCode
				FROM RollSum rs 
					LEFT JOIN RollsMary.dbo.mAgent m ON m.wAgentCodeIn = rs.wAgentCodeIn
				WHERE (@sShowLineGrp='' OR m.wLineGrp=@sShowLineGrp)
					AND (@sLineGrp = '' OR m.wLineGrp = @sLineGrp OR m.wViewGrp = @sLineGrp)
		END		
		-- 包括下線, 不需顯示下線 (ie agent rolling amount included all sub-agent)
		ELSE IF @sShowSubLevel ='G' BEGIN

			;WITH cteAllRollTranDtlRatio AS (
				  SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
				  UNION ALL
				  SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
				  UNION ALL
				  SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.dbo.eRollTranDtlRatio AS ertdr
				  UNION ALL
				  SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary_Offline.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'                  
			     ),
				RollSum AS (
					SELECT rd.wCompNo, rd.wCageCodeIn, l.wLvlAgentCodeIn AS wAgentCodeIn,
						-- Day Rolling Sum
						SUM(CASE WHEN rd.wDate = @sDate THEN
								(CASE WHEN rr.wRollTypeCode = 'S' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							ELSE
								0
							END) AS wDayCashRollS,
						SUM(CASE WHEN rd.wDate = @sDate THEN					
								(CASE WHEN rr.wRollTypeCode = 'C' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							ELSE
								0
							END) AS wDayCashRollC,
						SUM(CASE WHEN rd.wDate = @sDate THEN
								(CASE WHEN rr.wRollTypeCode = 'I' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							ELSE
								0
							END) AS wDayIOURoll,
						SUM(CASE WHEN rd.wDate = @sDate THEN
								(CASE WHEN rr.wRollTypeCode = 'CI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							ELSE
								0
							END) AS wDayCIOURoll,
						SUM(CASE WHEN rd.wDate = @sDate THEN
								(CASE WHEN rr.wRollTypeCode = 'MI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							ELSE
								0
							END) AS wDayMIOURoll,

						-- Month Rolling Sum
						SUM((CASE WHEN rr.wRollTypeCode = 'S' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) AS wMthCashRollS,
						SUM((CASE WHEN rr.wRollTypeCode = 'C' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) AS wMthCashRollC,
						SUM((CASE WHEN rr.wRollTypeCode = 'I' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) AS wMthIOURoll,
						SUM((CASE WHEN rr.wRollTypeCode = 'CI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) AS wMthCIOURoll,
						SUM((CASE WHEN rr.wRollTypeCode = 'MI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) AS wMthMIOURoll,
						(CASE WHEN @sRtnCur = 'HKD' THEN 'HKD' ELSE rt.wCurrCode END) AS wCurrCode,
						wCustType = ISNULL(rt.wCustType,''),
						wPlayType = ISNULL(rt.wPlayType,''),
						wChipCode = ISNULL(rt.wChipCode,'')
					FROM #sAllRollTranDtl rd 
						INNER JOIN #sRollTranNo fil ON rd.wTranNo = fil.wTranNo
						INNER JOIN cteAllRollTranDtlRatio rr	ON rd.RowID = rr.wReferRid
						INNER JOIN #sAllRollTran rt ON rt.wTranNo = rd.wTranNo
						INNER JOIN #sTmpLevelList l ON l.wAgentCodeIn = rt.wAgentCodeIn
						INNER JOIN #sSettlePeriod sp ON sp.wCompNo = rt.wCompNo AND sp.wCageCodeIn = rd.wCageCodeIn
					WHERE 
						rd.wDate BETWEEN sp.wStartDate AND @sDate
						AND	rd.wCompNo IN (SELECT wCompNo FROM #sCompList)
						AND rd.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
					GROUP BY rd.wCompNo,rd.wCageCodeIn, l.wLvlAgentCodeIn, rt.wCurrCode, rt.wPlayType, rt.wCustType, rt.wChipCode )
			----
			INSERT INTO #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp,
					wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll,wDayMIOURoll, wDayTotRollAmt,
					wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll,wMthMIOURoll, wMthTotRollAmt, wSort1, wSort2, wSort3, wCurrCode)
				SELECT rs.wCompNo, rs.wCageCodeIn, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, m.wViewGrp,
					rs.wDayCashRollS, rs.wDayCashRollC, rs.wDayIOURoll, rs.wDayCIOURoll,rs.wDayMIOURoll, (rs.wDayCashRollS + rs.wDayCashRollC + rs.wDayIOURoll + rs.wDayCIOURoll+rs.wDayMIOURoll),
					rs.wMthCashRollS, rs.wMthCashRollC, rs.wMthIOURoll, rs.wMthCIOURoll,rs.wMthMIOURoll, (rs.wMthCashRollS + rs.wMthCashRollC + rs.wMthIOURoll + rs.wMthCIOURoll+rs.wMthMIOURoll),
					m.wSort1, m.wSort2, m.wSort3, rs.wCurrCode
				FROM RollSum rs
					LEFT JOIN RollsMary.dbo.mAgent m ON m.wAgentCodeIn = rs.wAgentCodeIn
				WHERE (@sShowLineGrp='' OR m.wLineGrp=@sShowLineGrp)
					AND (@sLineGrp = '' OR m.wLineGrp = @sLineGrp OR m.wViewGrp = @sLineGrp)
		END
	END -- end of case of AgentLevel > 0

	delete from #sRollList
		from #sRollList m 
		where not ((@sLineGrp = '' and not exists (select * from #sExcludeAgentLst tmp where tmp.wCompNo=m.wCompNo and tmp.wAgentCodeIn=m.wAgentCodeIn))
				or
					(m.wLineGrp =  @sLineGrp OR m.wViewGrp = @sLineGrp)
				)

	-- Output the result
	if (select count(*) from #sCompList ) > 1 BEGIN
		INSERT INTO #sTmpResult
				( RecType, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wSort1,
					wSort2, wSort3, wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll, wDayMIOURoll, wDayTotRollAmt,
					wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll, wMthMIOURoll, wMthTotRollAmt, wCardCode, wCurrCode )
		Select 'D' as RecType, m.wCompNo, m.wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
				sum(wDayCashRollS) as wDayCashRollS, sum(wDayCashRollC) as wDayCashRollC, 
				sum(wDayIOURoll) as wDayIOURoll, sum(wDayCIOURoll) as wDayCIOURoll,
				SUM(wDayMIOURoll) AS wDayMIOURoll, sum(wDayTotRollAmt) as wDayTotRollAmt,
				sum(wMthCashRollS) as wMthCashRollS, sum(wMthCashRollC) as wMthCashRollC, 
				sum(wMthIOURoll) as wMthIOURoll, sum(wMthCIOURoll) as wMthCIOURoll,
				SUM(wMthMIOURoll) AS wMthMIOURoll, sum(wMthTotRollAmt) as wMthTotRollAmt,
				N'' as wCardCode, m.wCurrCode
			From #sRollList m 
			Group by m.wCompNo, m.wCageCodeIn, wAgentCodeIn, wAgentCode_Display, wAgentCode, wAgentCName, wLineGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode
		union all
		Select 'S' as RecType, 0, '' as wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
				sum(wDayCashRollS), sum(wDayCashRollC), sum(wDayIOURoll), sum(wDayCIOURoll),SUM(wDayMIOURoll), sum(wDayTotRollAmt),
				sum(wMthCashRollS), sum(wMthCashRollC), sum(wMthIOURoll), sum(wMthCIOURoll),SUM(wMthMIOURoll), sum(wMthTotRollAmt),
				N'' as wCardCode, m.wCurrCode
			From #sRollList m
			Group by wAgentCodeIn, wAgentCode_Display, wAgentCode, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode
	end
	ELSE BEGIN	
		INSERT INTO #sTmpResult
				( RecType, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wSort1,
					wSort2, wSort3, wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll, wDayMIOURoll, wDayTotRollAmt,
					wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll, wMthMIOURoll, wMthTotRollAmt, wCardCode, wCurrCode )	
		SELECT 'D' AS RecType, m.wCompNo, m.wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
				SUM(wDayCashRollS) AS wDayCashRollS, SUM(wDayCashRollC) AS wDayCashRollC, 
				SUM(wDayIOURoll) AS wDayIOURoll, SUM(wDayCIOURoll) AS wDayCIOURoll,
				SUM(wDayMIOURoll) AS wDayMIOURoll, SUM(wDayTotRollAmt) AS wDayTotRollAmt,
				SUM(wMthCashRollS) AS wMthCashRollS, SUM(wMthCashRollC) AS wMthCashRollC, 
				SUM(wMthIOURoll) AS wMthIOURoll, SUM(wMthCIOURoll) AS wMthCIOURoll, 
				SUM(wMthMIOURoll) AS wMthMIOURoll, SUM(wMthTotRollAmt) AS wMthTotRollAmt,
				N'' AS wCardCode, m.wCurrCode
			FROM #sRollList m 
		GROUP BY m.wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode_Display, wAgentCode, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode
	END

	SELECT 
		m.RecType, 
		ISNULL(mp.wCName, N'集團') AS wCompName, 
		comp.wTitle AS wCompCName_TT,
		ISNULL(mc.wCName, N'集團') AS wCageCName,
		cage.wTitle AS wCageCName_TT,
		m.wCageCodeIn, 
		m.wAgentCodeIn, 
		m.wAgentCode, 
		m.wAgentCode_Display, 
		m.wAgentCName,
		m.wLineGrp, 
		m.wSort1, 
		m.wSort2, 
		m.wSort3, 
		m.wDayCashRollS, 
		m.wDayCashRollC, 
		m.wDayIOURoll, 
		m.wDayCIOURoll,
		m.wDayMIOURoll, 
		m.wDayTotRollAmt, 
		m.wMthCashRollS, 
		m.wMthCashRollC, 
		m.wMthIOURoll, 
		m.wMthCIOURoll,
		m.wMthMIOURoll, 
		m.wMthTotRollAmt, 
		m.wCardCode, 
		m.wCurrCode
	FROM #sTmpResult m
	LEFT JOIN RollsMary.dbo.mCompany mp 
		ON m.wCompNo = mp.wCompNo
	LEFT JOIN RollsMary.dbo.mCage mc
		ON mc.wCageCodeIn = m.wCageCodeIn
	LEFT JOIN RollsMary.dbo.mLookUpLang comp 
		ON comp.wType = 'TT_COMPANY' AND comp.wCode = m.wCompNo AND comp.wLang = @pLang
	LEFT JOIN RollsMary.dbo.mLookUpLang cage 
		ON cage.wType = 'TT_CAGE' AND cage.wCode = m.wCageCodeIn AND cage.wLang = @pLang
	ORDER BY RecType, m.wCompNo, wAgentCode, m.wSort1, m.wSort2, m.wSort3

	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList

	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
		DROP TABLE #sTmpLevelList

	IF OBJECT_ID('tempdb..#sTmpLevelListOwn') IS NOT NULL 
		DROP TABLE #sTmpLevelListOwn
		
	IF OBJECT_ID('tempdb..#sExcludeAgentLst') IS NOT NULL 
		DROP TABLE #sExcludeAgentLst

	IF OBJECT_ID('tempdb..#sCompAccLst') IS NOT NULL 
		DROP TABLE #sCompAccLst

	IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
		DROP TABLE #sSettlePeriod

	IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
		DROP TABLE #sTmpResult

	IF OBJECT_ID('tempdb..#sRollTranNo') IS NOT NULL
 		DROP TABLE #sRollTranNo

	EXEC sp_xml_removedocument @sDocHandle
END

GO
