SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸現況表(營運/海外)
*/
CREATE PROCEDURE [spq].[GetRptSpecialMarker]
(
	/*
	版面:	報表->轉碼系統->營運借貸報表->借貸現況表
	2020-05-12 OP#38394,HIDE前外團櫃數報表記錄
	2020-05-18 OP#38394,HIDE前外團櫃只是外線館的外線記錄,不是全部場館的,要加上外線團的判斷
	2020-06-01_15:35:23  OP#38394, OP#38832  原本INNER JOIN mSettlePeriod改爲LEFT JOIN因爲有一些Period不齊全,會拿不出來.
	Remark:  		@ExportExcelReport @ExportPDFReport  function

	-- AgentLevel =0
		exec [spq].[GetRptSpecialMarker] '1000010188', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '2013-10-11','3', '0', '', 'Y', null, '','F', null, null, 'N', '','N'
		exec [spq].[GetRptSpecialMarker] '1000010188', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/10/2013','3', '0', '', 'Y', null, '','F', '2013-10-02 00:00:00.000', '2013-10-10 00:00:00.000', 'N'	, ''

		exec [spq].[GetRptSpecialMarker] N'', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90',N'', '2014-04-20','3', '0', N'', 'Y', 0, N'','F', null, null, 'N',''
		exec [spq].[GetRptSpecialMarker] '1000010188', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/10/2013','3', '0', '', 'Y', null, '','F'	
		exec [spq].[GetRptSpecialMarker] '1000010188', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/10/2013','3', '0', '', 'Y', null, '','Y'	
		
		exec [spq].[GetRptSpecialMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '5/5/2014','3', '0', '', 'N', null, '','F',null,null,'N'	,''
	-- AgentLevel >0 
		exec [spq].[GetRptSpecialMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/10/2013','3', '3', '', 'Y', null, '','F'
		exec [spq].[GetRptSpecialMarker] '', 'N','O','G','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/10/2013','3', '1', '', 'Y', null, '','F'


		exec [spq].[GetRptSpecialMarker] '', 
		'N', 'O', 'N', 'N', 
		'10,40,50,90,27,16,86,19,21,24,29,22,60,70,18,61,15,23,25,26,80,28,85,62,95',
		 '','', '2015-09-17', '1', '0','', 'N', null, '', 'Y', null, null, 'N', '', '','en-GB','N'

		---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		 declare @sCompNoXML xml
			set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
			declare @sCageXML xml
			set @sCageXML=convert(xml,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="6200000001"/><Record wCageCodeIn="1800000001"/><Record wCageCodeIn="6100000001"/><Record wCageCodeIn="7000000001"/></DataSet>')

		 EXEC spq.GetRptSpecialMarker 
			@pAgentCodeIn = '', -- varchar(14)
			@pIOUType = 'N', -- varchar(10)
			@pTranType = 'O', -- varchar(10)
			@pShowSubLevel = 'N', -- varchar(1)
			@pShowOverDueOnly = 'N', -- varchar(1)
			@pCompNoXML = @sCompNoXML,
			@pCageXML = @sCageXML,
			@pRefNo = '', -- varchar(15)
			@pDate = '09/17/2015', -- datetime
			@pShift = '1', -- varchar(1)
			@pShowLevel = '0', -- varchar(2)
			@pShowLineGrp = N'', -- nvarchar(10)
			@pIncludeOthLineGrp = 'N', -- varchar(1)
			@pOverDueDays = null, -- int
			@pLineGrp = N'', -- nvarchar(10)
			@pType = 'Y', -- varchar(5)
			@pFromDate = NULL,
			@pToDate = NULL,
			@pShowNonSettle	= 'N',
			@pOperateRefNo = '',
			@pForeignTourNo	= '',
			@pLang = 'en-GB', -- varchar(10),
			@pIncludeNonSettle ='N',
			@pIncludeInactiveAccount='Y'
	*/
	@pAgentCodeIn			AS VARCHAR(14) = NULL,
	@pIOUType				AS VARCHAR(10) = NULL, -- 歸還資料 (Y = 顯示, N = 不顯示)
	@pTranType				AS VARCHAR(10) = NULL, -- 搜尋類型 (O = 顯示未歸還, C = 顯示已歸還)
	@pShowSubLevel			AS VARCHAR(1) = NULL,  -- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
	@pShowOverDueOnly		AS VARCHAR(1),		 -- Y = 只顯示過期M / N= 全部
	@pCompNoXML				AS XML,
    --@pCompNo				VARCHAR(200) = NULL,
	@pCageXML				AS XML,
	--@pCageCodeIn			VARCHAR(2000) = NULL,
	@pRefNo					AS VARCHAR(15) = NULL,
	@pDate					AS DATETIME = NULL,
	@pShift					AS VARCHAR(1) ,
	@pShowLevel				AS VARCHAR(2),	-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pShowLineGrp			AS NVARCHAR(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp		AS VARCHAR(1),			-- Include Other Line Group Counter (Y/N)	
	@pOverDueDays			AS INT,				--  (-5) 5 日後到期
	@pLineGrp				AS NVARCHAR(10),
	@pType					AS VARCHAR(1), --Y is 營運,F 海外, C 現金借貸
	@pFromDate				AS DATETIME = NULL,
	@pToDate				AS DATETIME = NULL,
	@pShowNonSettle			AS VARCHAR(1),
	@pOperateRefNo			AS VARCHAR(20) = NULL,
	@pForeignTourNo			AS VARCHAR(20) = NULL,   -- 海外團號
	@pLang					AS VARCHAR(10),
	@pIncludeNonSettle      AS VARCHAR(1),   --  Y 包括未結算 
    @pIncludeInactiveAccount AS			VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pDate, '1900-01-01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSpecialIOUTran  VARCHAR(1);


		SET @sTable = 'eSpecialIOUTran ';
		SET @sDateTime = ISNULL(@pDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSpecialIOUTran  OUTPUT;	--varchar(1)

	DECLARE	@sDocHandle INT;

	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

    Create table #sAfterRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt numeric(18, 4) default 0
    );
    
   	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	) 
	
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	--外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC

	--For DBML/EDMX
	
	/*Declare @SpecialMarkerReport table(
		RowID BIGINT,
		wDate DATE,
		wCurDateTime DATETIME2,
		wCName NVARCHAR(10) , 
		wCName_LANG NVARCHAR(100),
		wCompCName NVARCHAR(30),
		wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wRefNo VARCHAR(50) , 
		wTranType VARCHAR(50) , 
		wIOUType VARCHAR(50) , 
		wAgentCodeIn VARCHAR(14) , 
		wAgentCode nvarchar(20) , 
		wAgentCName NVARCHAR(50) ,
		wAgentCode_Display NVARCHAR(40) ,  
		wDnAgentCode NVARCHAR(20) , 		
		wDnAgentCName NVARCHAR(50) ,
		wDnAgentCode_Display NVARCHAR(40) , 
		wLineGrp NVARCHAR(10) , 
		wBorrower NVARCHAR(100) , 
		wDueDate DATE,
		wCurrCode VARCHAR(3) , 
		wCurrCode_LANG NVARCHAR(100),
		wSettleCurrCode VARCHAR(3),
		wSettleCurrCode_LANG NVARCHAR(100),
		wAmount NUMERIC(18,4),
		wOutstanding NUMERIC(18,4),
		wOverdueDay INT,
		wRemark NVARCHAR(500), 
		wTranGroup NVARCHAR(5), 
		wAgentCodeInRoll VARCHAR(14) , 
		wAgentRoll NVARCHAR(20) , 
		wAgentRollCName NVARCHAR(30) , 
		wOrgDate DATETIME2,
		wCreditDay INT,
		wPassDays INT,
		wPenaltyRate NUMERIC(18,4),
		wUpdateUser NVARCHAR(30),
		wUsrId NVARCHAR(15),
		wSiteCName NVARCHAR(30),
		wType VARCHAR(50),
		wSite VARCHAR(30),
		wFxRate NUMERIC(12,6),
		wInputDateTime DATETIME2,
		wLoanDateTime DATETIME2,
		wCheckOutDateTime DATETIME2,
		wBetLocation NVARCHAR(30),
		wOperateRefNo VARCHAR(20),
		wStatus VARCHAR(1),
		wForeignTourNo VARCHAR(20),
		AmountForeign NUMERIC(18,4)
	);
	  Select * from @SpecialMarkerReport;
	 return;
	--*/

	CREATE TABLE #SpecialMarkertmp(
		RowID BIGINT,
		wDate DATE,
		wCurDateTime DATETIME2,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCName NVARCHAR(10) , 
		--wCName_LANG NVARCHAR(100),
		wCompCName NVARCHAR(30),
		--wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		--wCageCName_TT NVARCHAR(100),
		wRefNo VARCHAR(50) , 
		wTranType VARCHAR(50) , 
		wIOUType VARCHAR(50) , 
		wAgentCodeIn VARCHAR(14) , 
		wAgentCode nvarchar(20) , 
		wAgentCName NVARCHAR(50) ,
		wAgentCode_Display NVARCHAR(40) ,  
		wDnAgentCode NVARCHAR(20) , 		
		wDnAgentCName NVARCHAR(50) ,
		wDnAgentCode_Display NVARCHAR(40) , 
		wLineGrp NVARCHAR(10) , 
		wBorrower NVARCHAR(100) , 
		wDueDate DATE,
		wCurrCode VARCHAR(3) , 
		--wCurrCode_LANG NVARCHAR(100),
		wSettleCurrCode VARCHAR(3),
		--wSettleCurrCode_LANG NVARCHAR(100),
		wAmount NUMERIC(18,4),
		wOutstanding NUMERIC(18,4),
		wOverdueDay INT,
		wRemark NVARCHAR(500), 
		wTranGroup NVARCHAR(5), 
		wAgentCodeInRoll VARCHAR(14) , 
		wAgentRoll NVARCHAR(20) , 
		wAgentRollCName NVARCHAR(30) , 
		wOrgDate DATETIME2,
		wCreditDay INT,
		wPassDays INT,
		wPenaltyRate NUMERIC(18,4),
		wUpdateUser NVARCHAR(30),
		wUsrId NVARCHAR(15),
		wSiteCName NVARCHAR(30),
		wType VARCHAR(50),
		wSite VARCHAR(30),
		wFxRate NUMERIC(12,6),
		wInputDateTime DATETIME2,
		wLoanDateTime DATETIME2,
		wCheckOutDateTime DATETIME2,
		wBetLocation NVARCHAR(30),
		wOperateRefNo VARCHAR(20),
		wStatus VARCHAR(1),
		wForeignTourNo VARCHAR(20),
		AmountForeign NUMERIC(18,4)
	);

    -------------------------------------------------------------------------------
	--Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    --Delete from @sCompList Where wCompNo is null
    -------------------------------------------------------------------------------
	--Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    --Delete from @sCageList Where wCageCodeIn is NULL
	EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
	    
	INSERT INTO
		@sCompList
	SELECT distinct
		*	
	FROM
		OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCompNo INT
	    );

	EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pCageXML;
	    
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
	--Vaildate if company & cage filter is empty, Add all available company & cage into temp table 
	IF NOT EXISTS (SELECT 1 from @sCompList)
	BEGIN
		INSERT INTO
			@sCompList
		SELECT distinct
			c.wCompNo
		FROM
			dbo.mCompany c
		WHERE
			c.wStatus = 'A'
	END

	--Handle No Cage Input from API Problem
	IF NOT EXISTS (SELECT 1 from @sCageList) 
	BEGIN
		IF EXISTS (SELECT 1 from @sCompList)
			BEGIN
				INSERT INTO @sCageList
				SELECT distinct ca.wCageCodeIn
				from dbo.mCage ca
				INNER JOIN @sCompList sc ON sc.wCompNo = ca.wCompNo
			END
		ELSE BEGIN
			INSERT INTO
					@sCageList
			SELECT distinct
					ca.wCageCodeIn
			FROM
					dbo.mCage ca
			WHERE
				ca.wStatus = 'A'
		END
	END 
    -------------------------------------------------------------------------------

    Declare @sAgentCount int, @sEndDateTime as datetime
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6)
    Declare @sDefaultMainCompNo INT
	Declare @sDefaultMainCageCodeIn VARCHAR(14)
	Declare @sLocationGrp varchar(15)
	DECLARE @sOpNewDbFlow  VARCHAR(1);
	--
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;	
	SET @sLocationGrp = (Select top 1 wLocationGrp From dbo.mCompany Where wCompNo In (Select wCompNo From @sCompList))	
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)	
	SELECT @sDefaultMainCageCodeIn = mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo AND mc.wCageCode = '001'
	SET @sOpNewDbFlow =  dbo.fnGetIsOpNewDbFlow();	

	IF (@pIncludeOthLineGrp = 'N') begin
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
               FROM @sCompList c
               FOR XML PATH(''), TYPE).value('.', 'varchar(200)'),1,1,'')))	
	END

	SELECT fgcla.wCurrCode AS wCurrCode, fgcla.wToCurrCode AS wToCurrCode, fgcla.wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrList_All('', 'HKD', '', '') fgcla

    -------------------------------------------------------------------------------    
    -- Get AgentLevel List
	declare @sCompShiftDate datetime
	Select @sYearMth=wYear+wMonth from dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo And convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from dbo.eCompShift where wcompno =@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn AND wComplete=0)
		SELECT @sYearMth=wYear+wMonth FROM dbo.mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn AND CONVERT(DATE, @sCompShiftDate) BETWEEN wStartDate AND wEndDate 		
	END
	----
	if @pShowLevel = 0 begin
		if (@pAgentCodeIn = '') begin
			Insert #sTmpLevelList 
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From dbo.mAgentLevel vs
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth))And
						((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y','G'))
		end
		ELSE BEGIN
			INSERT #sTmpLevelList
				SELECT vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 FROM dbo.mAgentLevel vs
				WHERE (vs.wEffectYearMth <= @sYearMth AND (vs.wExpireYearMth ='' OR vs.wExpireYearMth >= @sYearMth)) AND
						((@pShowSubLevel = 'N' AND vs.wAgentCodeIn = vs.wLvlAgentCodeIn AND vs.wLvlAgentCodeIn = @pAgentCodeIn) OR
						(@pShowSubLevel IN ('Y','G') AND vs.wLvlAgentCodeIn = @pAgentCodeIn))
		END							
	END
	ELSE BEGIN
		IF (@pAgentCodeIn = '') begin
			Insert #sTmpLevelList 
				Select wAgentCodeIn, wLvlAgentCodeIn, wLevel From dbo.fnGetLevelList(null, @sYearMth, 'N', 'N') 
				Where wLevel = @pShowLevel And
						((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y','G'))
		end
		ELSE BEGIN
			INSERT #sTmpLevelList 
				SELECT wAgentCodeIn, wLvlAgentCodeIn, wLevel FROM dbo.fnGetLevelList(NULL, @sYearMth, 'N', 'N') 
				WHERE wLevel = @pShowLevel AND
						((@pShowSubLevel = 'N' AND wAgentCodeIn = wLvlAgentCodeIn AND wLvlAgentCodeIn = @pAgentCodeIn) OR
						(@pShowSubLevel IN ('Y','G') AND wLvlAgentCodeIn = @pAgentCodeIn))
		END	
	END

	-- Get Return IOU List after the cutoffDate
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmount, wType, wDate FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmount, wType, wDate FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran  = 'Y'
	)
    Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn,convert(decimal(18,4), sum(e.wAmount)) From cteAllSpecialIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where e.wDate > @pDate --Convert(date, e.wCheckOutDateTime) > @pDate --Change by mark OP#2960 
			And e.wTranType IN ('SR','IR','CIR','TSR')
			And e.wType = @pType
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
    ---------------------------------------------------------------------


    if @pShowLevel = 0 BEGIN
		WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.wStatus FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.wStatus FROM arch.vwOperateTran AS vot
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wDate, wCurDateTime, wCompNo, wCageCodeIn, wRefNo, wTranType, wIOUType, wAgentCodeIn, wCreditDay, wCheckOutDateTime,
			wCurrCode, wSettleCurrCode, wAmount, wTotSetAmt, wRemark, wAgentCodeInRoll, wOrgDate, wPenaltyRate, wType, wSite,
			wRateType, wFxRateHKD, wInputDateTime, wLoanDateTime, wBetLocation, wOperateRefNo, wForeignRefNo, wForeignTourNo,
			wAmountForeign, wUpdBy, wCustomerRid, wStatus, wLastSettleDate, wPeriodCodeIn
			FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wDate, wCurDateTime, wCompNo, wCageCodeIn, wRefNo, wTranType, wIOUType, wAgentCodeIn, wCreditDay, wCheckOutDateTime,
			wCurrCode, wSettleCurrCode, wAmount, wTotSetAmt, wRemark, wAgentCodeInRoll, wOrgDate, wPenaltyRate, wType, wSite,
			wRateType, wFxRateHKD, wInputDateTime, wLoanDateTime, wBetLocation, wOperateRefNo, wForeignRefNo, wForeignTourNo,
			wAmountForeign, wUpdBy, wCustomerRid, wStatus, wLastSettleDate, wPeriodCodeIn
			FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran  = 'Y'
		)
		INSERT INTO #SpecialMarkertmp
				( RowID, wDate, wCurDateTime, wCompNo, wCageCodeIn, wCName, wCompCName, wCageCName, wRefNo, wTranType, wIOUType,
					wAgentCodeIn, wAgentCode, wAgentCName, wAgentCode_Display, wDnAgentCode, wDnAgentCName, wDnAgentCode_Display,
					wLineGrp, wBorrower, wDueDate, wCurrCode, wSettleCurrCode, wAmount, wOutstanding, wOverdueDay, wRemark,
					wTranGroup, wAgentCodeInRoll, wAgentRoll, wAgentRollCName, wOrgDate, wCreditDay, wPassDays, wPenaltyRate,
					wUpdateUser, wUsrId, wSiteCName, wType, wSite, wFxRate, wInputDateTime, wLoanDateTime, wCheckOutDateTime,
					wBetLocation, wOperateRefNo, wStatus, wForeignTourNo, AmountForeign )
		SELECT
			ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
			iou.wDate, 
			iou.wCurDateTime, 
			iou.wCompNo,
			iou.wCageCodeIn,
			mca.wShortName AS wCName,
			comp.wCName AS wCompCName,
			mca.wCName AS wCageCName,
			iou.wRefNo,	
			iou.wTranType, 
			iou.wIOUType, 
			iou.wAgentCodeIn, 
			ag.wAgentCode as wAgentCode, 
			ag.wCName as wAgentCName, 
			ag.wAgentCode_Display as wAgentCode_Display, 
			ag.wAgentCode as wDnAgentCode, 
			ag.wCName as wDnAgentCName,
			ag.wAgentCode_Display as wDnAgentCode_Display,
			ag.wLineGrp,
			mc.wCustCName as wBorrower, 
			DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, iou.wCheckOutDateTime)) AS wDueDate,
			iou.wCurrCode AS wCurrCode, 
			iou.wSettleCurrCode AS wSettleCurrCode, 
			convert(decimal(18,4), (iou.wAmount / 10000)) AS wAmount,        
			convert(decimal(18,4), ((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
			(datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)) + 1-iou.wCreditDay as wOverdueDay,
			iou.wRemark,        
			dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
			iou.wAgentCodeInRoll, 
			m2.wAgentCode as wAgentRoll, 
			m2.wCName as wAgentRollCName, 
			iou.wOrgDate, 
			iou.wCreditDay, 
			datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCurrentDate) + 1 as wPassDays, 
			convert(decimal(18,4), iou.wPenaltyRate) as wPenaltyRate, 
			usr.wCName as wUpdateUser,
			usr.wUsrId,
			lk.wTitle as wSiteCName,
			iou.wType,
			iou.wSite, 
			CASE WHEN iou.wRateType = 'D' THEN scr.wFxRate ELSE iou.wFxRateHKD END AS wFxRate,
			iou.wInputDateTime,
			iou.wLoanDateTime,
			iou.wCheckOutDateTime,
			iou.wBetLocation, 
			iou.wOperateRefNo, 
			(CASE WHEN @sOpNewDbFlow='Y' THEN CAST(NULL AS CHAR(1)) ELSE eo.wStatus END)AS wStatus,
			 iou.wForeignTourNo,
			convert(decimal(18,4), (iou.wAmountForeign / 10000)) AS wAmountForeign		
		FROM
			cteAllSpecialIOUTran iou
		INNER JOIN dbo.mCompany comp
			ON iou.wCompNo = comp.wCompNo
		INNER JOIN dbo.mCage mca 
			ON iou.wCageCodeIn = mca.wCageCodeIn
		INNER JOIN #sTmpLevelList v
			ON v.wAgentCodeIn = iou.wAgentCodeIn
		INNER JOIN dbo.mAgent ag
			ON ag.wAgentCodeIn = v.wAgentCodeIn
		INNER JOIN dbo.mAgent ag2
			ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
		LEFT JOIN #sCurrRate scr 
			ON iou.wCurrCode = scr.wCurrCode
		LEFT JOIN dbo.mLookUp lk
			ON lk.wCode = iou.wSite
			AND lk.wType IN ( 'IOUSITE', 'F_GAMESITE' )
		LEFT JOIN dbo.mUsr usr
			ON iou.wUpdBy = usr.RowID
		LEFT JOIN #sAfterRtnList ir
			ON ir.wTranType = iou.wTranType
			AND ir.wRefNo = iou.wRefNo
			AND ir.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN dbo.mAgent m2
			ON m2.wAgentCodeIn = iou.wAgentCodeInRoll
			AND iou.wAgentCodeIn <> iou.wAgentCodeInRoll
		LEFT JOIN dbo.mCustomer mc
			ON mc.RowID = iou.wCustomerRid
		LEFT JOIN cteAllOperateTran eo
			ON eo.wRefNo = iou.wOperateRefNo
		INNER JOIN @sCompList c
			ON c.wCompNo = iou.wCompNo
		LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
		OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
		WHERE
				(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And 
				(@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
			And
				(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND
				(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','TSO','CWO'))
			AND
			--	(ISNULL(@pCompNo,'') = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
			--AND
				(@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
			AND
				(ISNULL(@pRefNo,'') = '' OR iou.wRefNo = @pRefNo)
			AND
				Convert(date,iou.wLoanDateTime) <= @pDate
			AND
				((@pLineGrp = '' and not exists (select * from #TmpExcludeAgentLst tmp where tmp.rAgentCodeIn = iou.wAgentCodeIn and tmp.rCompNo=iou.wCompNo) )
				or 
				ag.wLineGrp = @pLineGrp 
				OR ag.wViewGrp = @pLineGrp --20170505  R#30577 加上wLineGrp處理
				)
			AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
			AND	
				((datediff(day, CONVERT(date, isnull(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay) > 
				(case when @pShowOverDueOnly = 'N' then 
					((datediff(day, CONVERT(date,  isnull(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay) -1) 
				 else 0 end))
			AND 
				(@pOverDueDays is null or (datediff(day, CONVERT(date, isnull(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			AND
				((@pType = 'F' and lk.wType IN ('IOUSITE','F_GAMESITE') and lk.wActive='Y' and iou.wType='F') or iou.wType=@pType)
			AND
				(
					(@pShowNonSettle = 'N' 
					AND 
					  (	
						(@pFromDate is null OR iou.wCheckOutDateTime >= @pFromDate)
					   AND --2018-07-02 Fix case. 顯示所有(@pShowNonSettle='N') , 結算日期不選(@pFromDate is null) 未結算的沒有顯示的Bug
						(@pToDate is null OR iou.wCheckOutDateTime <= @pToDate OR (iou.wCheckOutDateTime IS NULL AND @pFromDate IS NULL AND DATEDIFF(DAY,CONVERT(DATE,@pToDate),CONVERT(DATE,dbo.fnUTC8Now())) = 0))
					   )
					AND (iou.wCheckOutDateTime IS NOT NULL OR @pIncludeNonSettle = 'Y')
					)
					OR					
					(@pShowNonSettle = 'Y' AND iou.wCheckOutDateTime is null))
			AND 
				(ISNULL(@pOperateRefNo,'') = '' OR iou.wOperateRefNo = @pOperateRefNo)
			AND 
				(ISNULL(@pForeignTourNo,'') = '' OR iou.wForeignTourNo = @pForeignTourNo)
			AND 
			    (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
		ORDER BY
			ag.wSort1,
			ag.wSort2,
			ag.wSort3, 
			dbo.fnIOUTranGroup(iou.wTranType), 
			m2.wAgentCode, 
			iou.wCurDateTime
	end
    ELSE BEGIN
		WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.wStatus FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.wStatus FROM arch.vwOperateTran AS vot
		), cteAllSpecialIOUTran AS (
			SELECT RowID, wDate, wCurDateTime, wCompNo, wCageCodeIn, wRefNo, wTranType, wIOUType, wAgentCodeIn, wCreditDay, wCheckOutDateTime,
			wCurrCode, wSettleCurrCode, wAmount, wTotSetAmt, wRemark, wAgentCodeInRoll, wOrgDate, wPenaltyRate, wType, wSite,
			wRateType, wFxRateHKD, wInputDateTime, wLoanDateTime, wBetLocation, wOperateRefNo, wForeignRefNo, wForeignTourNo,
			wAmountForeign, wUpdBy, wCustomerRid, wStatus, wLastSettleDate, wPeriodCodeIn
			FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wDate, wCurDateTime, wCompNo, wCageCodeIn, wRefNo, wTranType, wIOUType, wAgentCodeIn, wCreditDay, wCheckOutDateTime,
			wCurrCode, wSettleCurrCode, wAmount, wTotSetAmt, wRemark, wAgentCodeInRoll, wOrgDate, wPenaltyRate, wType, wSite,
			wRateType, wFxRateHKD, wInputDateTime, wLoanDateTime, wBetLocation, wOperateRefNo, wForeignRefNo, wForeignTourNo,
			wAmountForeign, wUpdBy, wCustomerRid, wStatus, wLastSettleDate, wPeriodCodeIn
			FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran  = 'Y'
		)
		INSERT INTO #SpecialMarkertmp
				( RowID, wDate, wCurDateTime, wCompNo, wCageCodeIn, wCName, wCompCName, wCageCName, wRefNo, wTranType, wIOUType,
					wAgentCodeIn, wAgentCode, wAgentCName, wAgentCode_Display, wDnAgentCode, wDnAgentCName, wDnAgentCode_Display,
					wLineGrp, wBorrower, wDueDate, wCurrCode, wSettleCurrCode, wAmount, wOutstanding, wOverdueDay, wRemark,
					wTranGroup, wAgentCodeInRoll, wAgentRoll, wAgentRollCName, wOrgDate, wCreditDay, wPassDays, wPenaltyRate,
					wUpdateUser, wUsrId, wSiteCName, wType, wSite, wFxRate, wInputDateTime, wLoanDateTime, wCheckOutDateTime,
					wBetLocation, wOperateRefNo, wStatus, wForeignTourNo, AmountForeign )
		SELECT
			ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
    		iou.wDate, 
			iou.wCurDateTime, 
			iou.wCompNo,
			iou.wCageCodeIn,
			mca.wShortName AS wCName, 
			comp.wCName AS wCompCName,
			mca.wCName AS wCageCName,
			iou.wRefNo, 
			iou.wTranType, 
			iou.wIOUType, 
			iou.wAgentCodeIn,
		    (CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode ELSE ag.wAgentCode END) AS wAgentCode, 
			(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode_Display ELSE ag.wAgentCode_Display END) AS wAgentCode_Display, 
		    (CASE WHEN @pShowSubLevel = 'G' THEN ag2.wCName ELSE ag.wCName END) AS wAgentCName, 
			ag.wAgentCode AS wDnAgentCode, 
			ag.wAgentCode_Display AS wDnAgentCode_Display, 
			ag.wCName AS wDnAgentCName, 
			ag.wLineGrp,
			mc.wCustCName AS wBorrower, 
			DATEADD(DAY, iou.wCreditDay-1, CONVERT(DATE, iou.wCheckOutDateTime)) AS wDueDate,
			iou.wCurrCode AS wCurrCode, 
			iou.wSettleCurrCode AS wSettleCurrCode, 
			CONVERT(DECIMAL(18,4), (iou.wAmount / 10000)) AS wAmount,        
		 	CONVERT(DECIMAL(18,4), ((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + ISNULL(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
			(DATEDIFF(DAY, CONVERT(DATE, iou.wCheckOutDateTime), @sCutOffDate)) + 1-iou.wCreditDay AS wOverdueDay,
			iou.wRemark,        
			dbo.fnIOUTranGroup(iou.wTranType) AS wTranGroup,
			iou.wAgentCodeInRoll, 
			m2.wAgentCode AS wAgentRoll, 
			m2.wCName AS wAgentRollCName, 
			iou.wOrgDate, 
			iou.wCreditDay,
			DATEDIFF(DAY, CONVERT(DATE, iou.wCheckOutDateTime), @sCurrentDate) + 1 AS wPassDays, 
			CONVERT(DECIMAL(18,4), iou.wPenaltyRate) AS wPenaltyRate, 
			usr.wCName AS wUpdateUser,
			usr.wUsrId,
			lk.wTitle AS wSiteCName,
			iou.wType,
			iou.wSite, 
			scr.wFxRate,
			iou.wInputDateTime,
			iou.wLoanDateTime,
			iou.wCheckOutDateTime,
			iou.wBetLocation, 
			iou.wOperateRefNo,
			(CASE WHEN @sOpNewDbFlow='Y' THEN CAST(NULL AS CHAR(1)) ELSE eo.wStatus END)AS wStatus,
			iou.wForeignTourNo ,
			CONVERT(DECIMAL(18,4), (iou.wAmountForeign / 10000)) AS wAmountForeign
		FROM			
			cteAllSpecialIOUTran iou		
		INNER JOIN dbo.mCompany comp
			ON iou.wCompNo = comp.wCompNo
		INNER JOIN dbo.mCage mca 
			ON iou.wCageCodeIn = mca.wCageCodeIn
		INNER JOIN #sTmpLevelList v
			ON v.wAgentCodeIn = iou.wAgentCodeIn
		INNER JOIN dbo.mAgent ag
			ON ag.wAgentCodeIn = v.wAgentCodeIn
		LEFT JOIN dbo.mAgent ag2
			ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
		LEFT JOIN dbo.mLookUp lk
			ON lk.wCode = iou.wSite
			AND lk.wType IN ( 'IOUSITE', 'F_GAMESITE' )
		LEFT JOIN dbo.mUsr usr
			ON iou.wUpdBy = usr.RowID
		LEFT JOIN #sAfterRtnList ir
			ON ir.wTranType = iou.wTranType
			AND ir.wRefNo = iou.wRefNo
			AND ir.wAgentCodeIn = iou.wAgentCodeIn
		LEFT JOIN dbo.mAgent m2
			ON m2.wAgentCodeIn = iou.wAgentCodeInRoll
			AND iou.wAgentCodeIn <> iou.wAgentCodeInRoll
		LEFT JOIN #sCurrRate scr 
			ON iou.wCurrCode = scr.wCurrCode
		LEFT JOIN dbo.mCustomer mc
			ON mc.RowID = iou.wCustomerRid
		LEFT JOIN cteAllOperateTran eo
			ON eo.wRefNo = iou.wOperateRefNo
		INNER JOIN @sCompList c
			ON c.wCompNo = iou.wCompNo
		LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
		OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
		WHERE
    			(@pAgentCodeIn = '' OR v.wLvlAgentCodeIn = @pAgentCodeIn)
			AND 
				(@pShowLineGrp='' OR ag2.wLineGrp=@pShowLineGrp)
			AND
				(iou.wTranType IN ('IO','CIO') OR  
					(iou.wTranType IN ('SO','TSO','CWO') AND ag2.wShareLevel = ag.wShareLevel) OR ag2.wShareLevel IS NULL)
			AND
				(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','TSO','CWO'))
			AND
			--	(ISNULL(@pCompNo,'') = '' OR iou.wCompNo IN (SELECT wCompNo FROM @sCompList))
			--AND
    			(@pTranType = 'C' OR  (iou.wStatus = 'O' OR CONVERT(DATE, iou.wLastSettleDate) > @pDate))	
			AND
    			(ISNULL(@pRefNo,'') = '' OR iou.wRefNo = @pRefNo)
			AND
				CONVERT(DATE,iou.wLoanDateTime) <= @pDate
			AND
				((@pLineGrp = '' AND NOT EXISTS (SELECT * FROM #TmpExcludeAgentLst tmp WHERE tmp.rAgentCodeIn = iou.wAgentCodeIn AND tmp.rCompNo=iou.wCompNo) )
				OR 
				ag.wLineGrp = @pLineGrp
				OR ag.wViewGrp = @pLineGrp --20170505  R#30577 加上wLineGrp處理
				)
		    AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
			AND	
				((DATEDIFF(DAY, CONVERT(DATE,  ISNULL(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay) > 
				(CASE WHEN @pShowOverDueOnly = 'N' THEN 
					((DATEDIFF(DAY, CONVERT(DATE,  ISNULL(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay) -1) 
				 ELSE 0 END))
			AND 
				(@pOverDueDays IS NULL OR (DATEDIFF(DAY, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,@pDate)), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			AND
				((@pType = 'F' AND lk.wType IN ('IOUSITE','F_GAMESITE') AND lk.wActive='Y' AND iou.wType='F') OR iou.wType=@pType)
			AND 
				(
					(@pShowNonSettle = 'N' 
					AND 
					  (
						(@pFromDate is null OR iou.wCheckOutDateTime >= @pFromDate)
					   AND --2018-07-02 Fix case. 顯示所有(@pShowNonSettle='N') , 結算日期不選(@pFromDate is null) 未結算的沒有顯示的Bug
						(@pToDate is null OR iou.wCheckOutDateTime <= @pToDate OR (iou.wCheckOutDateTime IS NULL AND @pFromDate IS NULL AND DATEDIFF(DAY,CONVERT(DATE,@pToDate),CONVERT(DATE,dbo.fnUTC8Now())) = 0))
					  )
					AND (iou.wCheckOutDateTime IS NOT NULL OR @pIncludeNonSettle = 'Y')
					) 
					OR					
					(@pShowNonSettle = 'Y' AND iou.wCheckOutDateTime is null))
			AND 
				(ISNULL(@pOperateRefNo,'') = '' OR iou.wOperateRefNo = @pOperateRefNo)
			AND 
				(ISNULL(@pForeignTourNo,'') = '' OR iou.wForeignTourNo = @pForeignTourNo)
			AND 
			    (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
		ORDER BY
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort1 ELSE ag.wSort1 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort2 ELSE ag.wSort2 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort3 ELSE ag.wSort3 END),     		
    		dbo.fnIOUTranGroup(iou.wTranType), 
			ag.wSort1,
			ag.wSort2,
			ag.wSort3, 
			iou.wCurDateTime
   END

	SELECT 
		rpt.RowID, 
		rpt.wDate, 
		rpt.wCurDateTime, 
		rpt.wCName,
		short.wTitle AS wCName_LANG, 
		rpt.wCompCName, 
		comp.wTitle AS wCompCName_TT,
		rpt.wCageCName, 
		cage.wTitle AS wCageCName_TT,
		rpt.wRefNo, 
		rpt.wTranType,
		rpt.wIOUType, 
		rpt.wAgentCodeIn, 
		rpt.wAgentCode, 
		rpt.wAgentCName, 
		rpt.wAgentCode_Display, 
		rpt.wDnAgentCode,
		rpt.wDnAgentCName, 
		rpt.wDnAgentCode_Display, 
		rpt.wLineGrp, 
		rpt.wBorrower, 
		rpt.wDueDate, 
		rpt.wCurrCode,
		curr.wTitle AS wCurrCode_LANG,
		rpt.wSettleCurrCode, 
		curr2.wTitle AS wSettleCurrCode_LANG,
		rpt.wAmount, 
		rpt.wOutstanding, 
		rpt.wOverdueDay, 
		rpt.wRemark, 
		rpt.wTranGroup,
		rpt.wAgentCodeInRoll, 
		rpt.wAgentRoll, 
		rpt.wAgentRollCName, 
		rpt.wOrgDate, 
		rpt.wCreditDay, 
		rpt.wPassDays,
		rpt.wPenaltyRate, 
		rpt.wUpdateUser, 
		rpt.wUsrId, 
		rpt.wSiteCName, 
		rpt.wType, 
		rpt.wSite, 
		rpt.wFxRate,
		rpt.wInputDateTime, 
		rpt.wLoanDateTime, 
		rpt.wCheckOutDateTime, 
		rpt.wBetLocation, 
		rpt.wOperateRefNo, 
		rpt.wStatus,
		rpt.wForeignTourNo, 
		rpt.AmountForeign 
	FROM 
		#SpecialMarkertmp rpt
	LEFT JOIN dbo.mLookUpLang curr ON curr.wType = 'TT_CURRENCY' AND curr.wCode = rpt.wCurrCode AND curr.wLang = @pLang
	LEFT JOIN dbo.mLookUpLang curr2 ON curr2.wType = 'TT_CURRENCY' AND curr2.wCode = rpt.wSettleCurrCode AND curr2.wLang = @pLang
	LEFT JOIN dbo.mLookUpLang short ON short.wType = 'TT_COMP' AND short.wCode = rpt.wCompNo AND short.wLang = @pLang 
	LEFT JOIN dbo.mLookUpLang comp ON comp.wType = 'TT_COMPANY' AND comp.wCode = rpt.wCompNo AND comp.wLang = @pLang
	LEFT JOIN dbo.mLookUpLang cage ON cage.wType = 'TT_CAGE' AND cage.wCode = rpt.wCageCodeIn AND cage.wLang = @pLang
 
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL 
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sCompanyLineGrp') is not null
	    DROP TABLE #sCompanyLineGrp;

	EXEC sys.sp_xml_removedocument @sDocHandle
END





GO
