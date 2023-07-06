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

CREATE PROCEDURE [spq].[GetRptRollingSumDaily]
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
			@pLang = 'en-GB', -- varchar(10)
			@pIncludeInactiveAccount ='N'  -- varchar(1)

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
			@pLang = 'en-GB', -- varchar(10)
			@pIncludeInactiveAccount ='N'  -- varchar(1)
	*/



	@pAgentLevel		as	int,		-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pAgentCodeIn		AS	varchar(14),       -- (available if @pAgentLevel = 0 else set empty)	
	@pShowLineGrp		AS  nvarchar(10),		-- 只顯示 one line Group (A-Z)
	@pShowSubLevel      AS	varchar(1),		-- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
    @pCompNoXML				XML,
    --@pCompNo				VARCHAR(200) = NULL,
	@pCageXML				XML,
	--@pCageCodeIn			VARCHAR(2000) = NULL,
    @pDate				AS	DATE = NULL,
	@pIncludeOthLineGrp AS	varchar(1),			-- Include Other Line Group Counter (Y/N)
	@pLineGrp			AS	nvarchar(10),
	@pGroupByCardCode	AS	varchar(1),			-- Whether group by card code (Y) or not (N)
	@pShowTour			AS	varchar(1)='',		-- ''= 所有 / N = 非海外團 / T = 海外團 
	@pRtnCur			AS	VARCHAR(3) = '',
	@pLocationGrp		AS	VARCHAR(15) = 'mac01',
	@pChipType			AS	VARCHAR(1) = '',
	@pChipCode			AS	VARCHAR(10) = '',
	@pCurrCode			AS	VARCHAR(3) = '',
	@pPlayType			AS	VARCHAR(10) = '',
	@pCustType			AS	VARCHAR(1) = '',
	@pIsCompAcc			AS	VARCHAR(1) = 'N',
	@pAgentCodeIn_CompRelate AS VARCHAR(14) = '',
	@pLang				AS	VARCHAR(10),
	@pIsIncludeSecLine	AS  VARCHAR(1) = 'N', --2018-10-19 OP#20931,優化轉碼報表連下線條件， 加CHECKBOX包下線連二線
	@pIncludeInactiveAccount AS			VARCHAR(1) ='N',
	@pIsExcludePropsChipAcctRolling AS VARCHAR(1) = 'N', --2019-04-10 R#57369,OP#56821,轉碼報表 5 份,加上一個CHECKBOX 叫 "不包括柴戶口轉碼",意思不顯示JJ88889, JJ88888 的轉碼數
	@pIncludeProgramRolling AS VARCHAR(1) = 'N', --OP#36774,介面&報表加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
	@pWithHiddenPlay AS VARCHAR(1) = 'N' --OP#44929,保密玩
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
	SET @pIsExcludePropsChipAcctRolling = (CASE WHEN ISNULL(@pIsExcludePropsChipAcctRolling,'')='' THEN 'N' ELSE @pIsExcludePropsChipAcctRolling END)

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
		wAgentCName nvarchar(50),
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
		wAgentCName nvarchar(50),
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
		wAgentCName nvarchar(50),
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
		wAgentCName nvarchar(50),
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

	CREATE TABLE #sPropsChipAcct
	(
		wAgentCodeIn VARCHAR(14)
	)

	CREATE TABLE #sTelebetTranAPlayBEX
	(
		AdmissionID BIGINT
	)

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
		from dbo.mCage ca
		INNER JOIN #sCompList sc ON sc.wCompNo = ca.wCompNo
	END 
    -------------------------------------------------------------------------------
	IF (@sIncludeOthLineGrp = 'N') begin
		Insert into #sExcludeAgentLst (wCompNo, wAgentCodeIn)
			select rCompNo, rAgentCodeIn FROM dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
               FROM #sCompList c
               FOR XML PATH(''), TYPE).value('.', 'varchar(200)'),1,1,'')))
	END

	INSERT INTO 
    	#sSettlePeriod (wCompNo, wCageCodeIn, wStartDate, wEndDate, wYearMth, wPeriodCodeIn)
	SELECT 
    	ms.wCompNo, ms.wCageCodeIn, wStartDate, wEndDate, wYear + wMonth, wPeriodCodeIn
    FROM 
    	mSettlePeriod ms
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
   	SELECT @sSHRMode = wValue FROM mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL'    	
	--
	IF dbo.fnSHRInterfaceOn(@sAgentCodeIn)  = 'Y' OR (@sAgentLevel=1 AND @sSHRMode = 'Y') BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END

    ----------------------------------------------------------------------------    
	if @sAgentLevel = 0 begin
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as mAgentLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@sAgentCodeIn,@sAgentLevel,'Y') vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
				where
				((@sShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
				(@sShowSubLevel In ('Y','G')))

		Insert #sTmpLevelListOwn
			Select vs.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, vs.wShareLevel, m.wLineGrp, m.wViewGrp
				From mAgentLevel vs
					Left Join mAgent m on m.wAgentCodeIn = vs.wAgentCodeIn 
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
						vs.wAgentCodeIn = vs.wLvlAgentCodeIn
	end
	else begin
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0, wLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@sAgentCodeIn,@sAgentLevel,'Y') vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
				where wLevel = @sAgentLevel And
				((@sShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
				(@sShowSubLevel In ('Y','G')))
	end

	---------------------------------------------------------------------
	--Add company account list in temp table.
	INSERT INTO #sCompAccLst (wAgentCodeIn)
	SELECT mac.wValue
	FROM dbo.mAgentCategory mac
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

	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode, wCageCodeIn, wPlayType, wChipCode, wCustType,wIsHiddenPlay
		, wCompNo, wCardCode, wRefNoForeign, wTelbSessionID
		from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode, wCageCodeIn, wPlayType, wChipCode, wCustType,wIsHiddenPlay
		, wCompNo, wCardCode, wRefNoForeign, wTelbSessionID
		from dbo.eRollTran WITH (nolock)
		WHERE ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
	)
	,cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
		wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
		wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from dbo.eRollTranDtl WITH (nolock)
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
		mAgent a ON rt.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		#sExcludeAgentLst fil ON rt.wCompNo = fil.wCompNo AND rt.wAgentCodeIn = fil.wAgentCodeIn
	LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID
	AND 
    	(@sChipType = '' OR 
		(@sChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR
		(@sChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL))))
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
		(@sChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR
		(@sChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL))))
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
	AND (rt.wIsHiddenPlay = 'N' OR @pWithHiddenPlay = 'Y')--OP#44929,保密玩

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
		wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
		wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from dbo.eRollTranDtl WITH (nolock)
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
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	     ),
		cteRollTranDtlRatio AS (
			SELECT 
				wReferRID, S = SUM(ISNULL([s], 0)), C = SUM(ISNULL([C], 0)), I=SUM(ISNULL([I], 0)), CI = SUM(ISNULL([CI], 0)),MI=SUM(ISNULL([MI],0))
			FROM 
				(Select rr.* from #sAllRollTranDtl rd 
					inner join cteAllRollTranDtlRatio rr on rr.wReferRID=rd.RowID
					inner join #sSettlePeriod sp on sp.wCompNo = rd.wCompNo AND sp.wCageCodeIn = rd.wCageCodeIn
					Where 
						rd.wDate between sp.wStartDate and @sDate
						AND	rd.wCompNo In (Select wCompNo From #sCompList)
						AND rd.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
				) as rr
				PIVOT(SUM(wRollRatio) FOR wRollTypeCode IN ([S],[C],[I],[CI],[MI])) AS pt
			GROUP BY
				wReferRID
		)
		, RollSum as (
				Select rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn,
					-- Day Rolling Sum
					Sum(case When rd.wDate = @sDate THEN rr.S *
							(CASE WHEN @sRtnCur = 'HKD' THEN  rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						else
							0
						end) as wDayCashRollS,
					Sum(case When rd.wDate = @sDate THEN rr.c * 				
							(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						else
							0
						end) as wDayCashRollC,
					Sum(case When rd.wDate = @sDate then rr.i * 
							(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						else
							0
						end) as wDayIOURoll,
					Sum(case When rd.wDate = @sDate THEN rr.ci * 
							(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						else
							0
						end) as wDayCIOURoll,
					Sum(case When rd.wDate = @sDate THEN rr.mi * 
							(CASE WHEN @sRtnCur = 'HKD' THEN rd.wFxRate * rd.wFxRateChip ELSE 1 END)
						else
							0
						end) as wDayMIOURoll,
					-- Month Rolling Sum
					Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.s * rd.wFxRate * rd.wFxRateChip ELSE rr.s END)) as wMthCashRollS,
					Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.c * rd.wFxRate * rd.wFxRateChip ELSE rr.c END)) as wMthCashRollC,
					Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.i * rd.wFxRate * rd.wFxRateChip ELSE rr.i END)) as wMthIOURoll,
					Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.ci * rd.wFxRate * rd.wFxRateChip ELSE rr.ci END)) as wMthCIOURoll,
					Sum((CASE WHEN @sRtnCur = 'HKD' THEN rr.mi * rd.wFxRate * rd.wFxRateChip ELSE rr.mi END)) as wMthMIOURoll,
										
					(CASE WHEN @sRtnCur = 'HKD' THEN 'HKD' ELSE rt.wCurrCode END) AS wCurrCode,
					wCustType = ISNULL(rt.wCustType,''),
					wPlayType = ISNULL(rt.wPlayType,''),
					wChipCode = ISNULL(rt.wChipCode,'')
				From #sAllRollTranDtl rd 
					INNER JOIN #sRollTranNo filRT ON rd.wTranNo = filRT.wTranNo
					inner Join cteRollTranDtlRatio rr ON rd.RowID = rr.wReferRid
					inner Join #sAllRollTran rt on rt.wTranNo = rd.wTranNo
					inner join #sSettlePeriod sp on sp.wCompNo = rt.wCompNo AND sp.wCageCodeIn = rd.wCageCodeIn
				Where 
					rd.wDate between sp.wStartDate and @sDate
					AND	rd.wCompNo In (Select wCompNo From #sCompList)
					AND rd.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
				Group by rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn, rt.wCurrCode, rt.wPlayType, rt.wChipCode, rt.wCustType)
		----
		Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, 
				wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll,wDayMIOURoll, wDayTotRollAmt,
				wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll,wMthMIOURoll, wMthTotRollAmt, wSort1, wSort2, wSort3, wCurrCode)
			Select rs.wCompNo, rs.wCageCodeIn,
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wAgentCodeIn ELSE m.wAgentCodeIn END) as wAgentCodeIn, 
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wAgentCode ELSE m.wAgentCode END) as wAgentCode, 
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wAgentCode_Display ELSE m.wAgentCode_Display END) as wAgentCode_Display, 
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wCName ELSE m.wAgentCName END) as wCName, 
				m.wLineGrp, m.wViewGrp,
				rs.wDayCashRollS, rs.wDayCashRollC, rs.wDayIOURoll, rs.wDayCIOURoll,rs.wDayMIOURoll, (rs.wDayCashRollS + rs.wDayCashRollC + rs.wDayIOURoll + rs.wDayCIOURoll+rs.wDayMIOURoll),
				rs.wMthCashRollS, rs.wMthCashRollC, rs.wMthIOURoll, rs.wMthCIOURoll,rs.wMthMIOURoll, (rs.wMthCashRollS + rs.wMthCashRollC + rs.wMthIOURoll + rs.wMthCIOURoll+rs.wMthMIOURoll),
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wSort1 ELSE m.wSort1 END) as wSort1,
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wSort2 ELSE m.wSort2 END) as wSort2,
				(CASE WHEN @sShowSubLevel = 'G' THEN m2.wSort3 ELSE m.wSort3 END) as wSort3,
				rs.wCurrCode
			From RollSum rs 
				inner Join #sTmpLevelList v on v.wAgentCodeIn = rs.wAgentCodeIn				
				Left Join #sTmpLevelListOwn m on m.wAgentCodeIn = rs.wAgentCodeIn
				Left Join mAgent m2 on m2.wAgentCodeIn = v.wLvlAgentCodeIn	
				LEFT JOIN #sPropsChipAcct pca ON pca.wAgentCodeIn = rs.wAgentCodeIn	
			Where (@sShowLineGrp='' or m2.wLineGrp=@sShowLineGrp)
				AND (@sLineGrp = '' OR m2.wLineGrp = @sLineGrp OR m2.wViewGrp = @sLineGrp)
				And (v.wShareLevel is null or v.wShareLevel=m.wShareLevel OR @pIsIncludeSecLine = 'Y') --2018-10-19 OP#20931,優化轉碼報表連下線條件， 加CHECKBOX包下線連二線
				AND m2.wAgentCodeIn IS NOT NULL and (m2.wStatus='A' OR @pIncludeInactiveAccount='Y')
				AND (pca.wAgentCodeIn IS NULL OR @pIsExcludePropsChipAcctRolling = 'N')
	end
	-- for case of AgentLevel > 0
	else begin
		-- 不包括下線
		if @sShowSubLevel ='N' begin
			;with cteAllRollTranDtlRatio AS (
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
				UNION ALL
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
				),
				RollSum as (
					Select rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn,
						-- Day Rolling Sum
						Sum(case When rd.wDate = @sDate then
								(CASE WHEN rr.wRollTypeCode = 'S' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							else
								0
							end) as wDayCashRollS,
						Sum(case When rd.wDate = @sDate then					
								(CASE WHEN rr.wRollTypeCode = 'C' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							else
								0
							end) as wDayCashRollC,
						Sum(case When rd.wDate = @sDate then
								(CASE WHEN rr.wRollTypeCode = 'I' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							else
								0
							end) as wDayIOURoll,
						Sum(case When rd.wDate = @sDate then
								(CASE WHEN rr.wRollTypeCode = 'CI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							else
								0
							end) as wDayCIOURoll,
						Sum(case When rd.wDate = @sDate then
								(CASE WHEN rr.wRollTypeCode = 'MI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							else
								0
							end) as wDayMIOURoll,

						-- Month Rolling Sum
						Sum((CASE WHEN rr.wRollTypeCode = 'S' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wMthCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode = 'C' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wMthCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode = 'I' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wMthIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode = 'CI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wMthCIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode = 'MI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wMthMIOURoll,
						(CASE WHEN @sRtnCur = 'HKD' THEN 'HKD' ELSE rt.wCurrCode END) AS wCurrCode,
						wCustType = ISNULL(rt.wCustType,''),
						wPlayType = ISNULL(rt.wPlayType,''),
						wChipCode = ISNULL(rt.wChipCode,'')
					From #sAllRollTranDtl rd 
						INNER JOIN #sRollTranNo fil ON rd.wTranNo = fil.wTranNo
						INNER Join cteAllRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
						inner Join #sAllRollTran rt on rt.wTranNo = rd.wTranNo
						inner join #sSettlePeriod sp on sp.wCompNo = rt.wCompNo AND sp.wCageCodeIn = rd.wCageCodeIn						
					Where 
						rd.wDate between sp.wStartDate and @sDate
						AND	rd.wCompNo In (Select wCompNo From #sCompList)
						AND rd.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
					Group by rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn, rt.wCurrCode, rt.wPlayType, rt.wCustType, rt.wChipCode)
			----
			Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp,
					wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll,wDayMIOURoll, wDayTotRollAmt,
					wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll,wMthMIOURoll, wMthTotRollAmt, wSort1, wSort2, wSort3, wCurrCode)
				Select rs.wCompNo, rs.wCageCodeIn, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, m.wViewGrp,
					rs.wDayCashRollS, rs.wDayCashRollC, rs.wDayIOURoll, rs.wDayCIOURoll,rs.wDayMIOURoll, (rs.wDayCashRollS + rs.wDayCashRollC + rs.wDayIOURoll + rs.wDayCIOURoll+rs.wDayMIOURoll),
					rs.wMthCashRollS, rs.wMthCashRollC, rs.wMthIOURoll, rs.wMthCIOURoll,rs.wMthMIOURoll, (rs.wMthCashRollS + rs.wMthCashRollC + rs.wMthIOURoll + rs.wMthCIOURoll+rs.wMthMIOURoll),
					m.wSort1, m.wSort2, m.wSort3,
					rs.wCurrCode
				From RollSum rs 
					Left Join mAgent m on m.wAgentCodeIn = rs.wAgentCodeIn
					LEFT JOIN #sPropsChipAcct pca ON pca.wAgentCodeIn = rs.wAgentCodeIn	
				Where (@sShowLineGrp='' or m.wLineGrp=@sShowLineGrp)
					AND (@sLineGrp = '' OR m.wLineGrp = @sLineGrp OR m.wViewGrp = @sLineGrp)
				    AND m2.wAgentCodeIn IS NOT NULL and (m2.wStatus='A' OR @pIncludeInactiveAccount='Y')
					AND (pca.wAgentCodeIn IS NULL OR @pIsExcludePropsChipAcctRolling = 'N')
		end		
		-- 包括下線, 不需顯示下線 (ie agent rolling amount included all sub-agent)
		else if @sShowSubLevel ='G' begin

			;with cteAllRollTranDtlRatio AS (
				  SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
				  UNION ALL
				  SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
			     ),
				RollSum as (
					Select rd.wCompNo, rd.wCageCodeIn, l.wLvlAgentCodeIn as wAgentCodeIn,
						-- Day Rolling Sum
						Sum(case When rd.wDate = @sDate then
								(CASE WHEN rr.wRollTypeCode = 'S' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							else
								0
							end) as wDayCashRollS,
						Sum(case When rd.wDate = @sDate then					
								(CASE WHEN rr.wRollTypeCode = 'C' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							else
								0
							end) as wDayCashRollC,
						Sum(case When rd.wDate = @sDate then
								(CASE WHEN rr.wRollTypeCode = 'I' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							else
								0
							end) as wDayIOURoll,
						Sum(case When rd.wDate = @sDate then
								(CASE WHEN rr.wRollTypeCode = 'CI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							else
								0
							end) as wDayCIOURoll,
						Sum(case When rd.wDate = @sDate then
								(CASE WHEN rr.wRollTypeCode = 'MI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)
							else
								0
							end) as wDayMIOURoll,

						-- Month Rolling Sum
						Sum((CASE WHEN rr.wRollTypeCode = 'S' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wMthCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode = 'C' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wMthCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode = 'I' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wMthIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode = 'CI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wMthCIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode = 'MI' THEN (CASE WHEN @sRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END) ELSE 0 END)) as wMthMIOURoll,
						(CASE WHEN @sRtnCur = 'HKD' THEN 'HKD' ELSE rt.wCurrCode END) AS wCurrCode,
						wCustType = ISNULL(rt.wCustType,''),
						wPlayType = ISNULL(rt.wPlayType,''),
						wChipCode = ISNULL(rt.wChipCode,'')
					From #sAllRollTranDtl rd 
						INNER JOIN #sRollTranNo fil ON rd.wTranNo = fil.wTranNo
						INNER Join cteAllRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
						inner Join #sAllRollTran rt on rt.wTranNo = rd.wTranNo
						inner join #sTmpLevelList l on l.wAgentCodeIn = rt.wAgentCodeIn
						inner join #sSettlePeriod sp on sp.wCompNo = rt.wCompNo AND sp.wCageCodeIn = rd.wCageCodeIn
					Where 
						rd.wDate between sp.wStartDate and @sDate
						AND	rd.wCompNo In (Select wCompNo From #sCompList)
						AND rd.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
					Group by rd.wCompNo,rd.wCageCodeIn, l.wLvlAgentCodeIn, rt.wCurrCode, rt.wPlayType, rt.wCustType, rt.wChipCode )
			----
			Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp,
					wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll,wDayMIOURoll, wDayTotRollAmt,
					wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll,wMthMIOURoll, wMthTotRollAmt, wSort1, wSort2, wSort3, wCurrCode)
				Select rs.wCompNo, rs.wCageCodeIn, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, m.wViewGrp,
					rs.wDayCashRollS, rs.wDayCashRollC, rs.wDayIOURoll, rs.wDayCIOURoll,rs.wDayMIOURoll, (rs.wDayCashRollS + rs.wDayCashRollC + rs.wDayIOURoll + rs.wDayCIOURoll+rs.wDayMIOURoll),
					rs.wMthCashRollS, rs.wMthCashRollC, rs.wMthIOURoll, rs.wMthCIOURoll,rs.wMthMIOURoll, (rs.wMthCashRollS + rs.wMthCashRollC + rs.wMthIOURoll + rs.wMthCIOURoll+rs.wMthMIOURoll),
					m.wSort1, m.wSort2, m.wSort3, rs.wCurrCode
				From RollSum rs
					Left Join mAgent m on m.wAgentCodeIn = rs.wAgentCodeIn
					LEFT JOIN #sPropsChipAcct pca ON pca.wAgentCodeIn = rs.wAgentCodeIn	
				Where (@sShowLineGrp='' or m.wLineGrp=@sShowLineGrp)
					AND (@sLineGrp = '' OR m.wLineGrp = @sLineGrp OR m.wViewGrp = @sLineGrp)
					AND (pca.wAgentCodeIn IS NULL OR @pIsExcludePropsChipAcctRolling = 'N')
		end
	end -- end of case of AgentLevel > 0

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
	else begin	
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
				SUM(wMthMIOURoll) AS wMthMIOURoll, SUM(wMthTotRollAmt) as wMthTotRollAmt,
				N'' as wCardCode, m.wCurrCode
			From #sRollList m 
		Group by m.wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode_Display, wAgentCode, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode
	end

	select 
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
	left join mCompany mp 
		ON m.wCompNo = mp.wCompNo
	left JOIN dbo.mCage mc
		ON mc.wCageCodeIn = m.wCageCodeIn
	LEFT JOIN dbo.mLookUpLang comp 
		ON comp.wType = 'TT_COMPANY' AND comp.wCode = m.wCompNo AND comp.wLang = @pLang
	LEFT JOIN dbo.mLookUpLang cage 
		ON cage.wType = 'TT_CAGE' AND cage.wCode = m.wCageCodeIn AND cage.wLang = @pLang
	order by RecType, m.wCompNo, wAgentCode, m.wSort1, m.wSort2, m.wSort3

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

	IF OBJECT_ID('tempdb..#sPropsChipAcct') IS NOT NULL
		DROP TABLE #sPropsChipAcct

	IF OBJECT_ID('tempdb..#sTelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #sTelebetTranAPlayBEX

	EXEC sp_xml_removedocument @sDocHandle
END
GO
