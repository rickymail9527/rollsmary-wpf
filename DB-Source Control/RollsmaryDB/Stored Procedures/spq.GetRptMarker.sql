SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	借貸現況表
*/
CREATE PROCEDURE [spq].[GetRptMarker]
(
	/*
	Remark (for Testing) :	
	大股東 (包括下線) Total Amount <> 股東組 (包括下線) because 股東組 (包括下線) will show same iou twice time if it is 2線股東的IOU or CIOU
	股東組 (包括下線) Total Amount = 股東 (包括下線) Total Amount
	大股東 (包括下線) Total Amount = 代理 (單一) Total Amount
	2020-05-12 OP#38394,HIDE前外團櫃數報表記錄 
	2020-05-18 OP#38394,HIDE前外團櫃只是外線館的外線記錄,不是全部場館的,要加上外線團的判斷
	2020-06-01_15:35:23 OP#38394, OP#38832 原本INNER JOIN mSettlePeriod改爲LEFT JOIN因爲有一些Period不齊全,會拿不出來.
	-- AgentLevel =0
		 exec [spq].[GetRptMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '09/01/2012','3', '0', '', 'Y', -5, '', 'IOU'
		 exec [spq].[GetRptMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '09/09/2013','3', '0', '', 'Y', -5, '', '','IOU'
		 exec [spq].[GetRptMarker] '1000010180', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/14/2012','3', '0', '', 'Y', null, ''	, 'IOU'
		 exec [spq].[GetRptMarker] '1000010180', 'N','O','Y','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '09/09/2013','3', '0', '', 'Y', null, ''	, 'IOU'
	-- AgentLevel >0 
		 exec [spq].[GetRptMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/14/2012','3', '3', '', 'Y', null, ''
		 exec [spq].[GetRptMarker] '', 'N','O','G','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '11/14/2012','3', '1', '', 'Y', null, '','IOU'


		 exec [spq].[GetRptMarker] '', 'N','O','N','N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90','', '9/8/2012','', '0', '', 'Y', 0, '','IOU','',''

	---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		 declare @sCompNoXML xml
			set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
			declare @sCageXML xml
			set @sCageXML=convert(xml,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="6200000001"/><Record wCageCodeIn="1800000001"/><Record wCageCodeIn="6100000001"/><Record wCageCodeIn="7000000001"/></DataSet>')

		 EXEC spq.GetRptMarker @pAgentCodeIn = '', -- varchar(14)
			@pIOUType = 'N', -- varchar(10)
			@pTranType = 'O', -- varchar(10)
			@pShowSubLevel = 'N', -- varchar(1)
			@pShowOverDueOnly = 'N', -- varchar(1)
			@pCompNoXML = @sCompNoXML,
			@pCageXML = @sCageXML,
			@pRefNo = '', -- varchar(15)
			@pDate = '09/01/2014', -- datetime
			@pShift = '3', -- varchar(1)
			@pShowLevel = '0', -- varchar(2)
			@pShowLineGrp = N'', -- nvarchar(10)
			@pIncludeOthLineGrp = 'Y', -- varchar(1)
			@pOverDueDays = null, -- int
			@pLineGrp = N'', -- nvarchar(10)
			@pType = 'IOU', -- varchar(5)
			@pRollSource = '', -- varchar(10)
			@pLang = 'en-GB', -- varchar(10)
			@pIncludeInactiveAccount = ''
			
	*/

	@pAgentCodeIn			AS 			VARCHAR(14) = null,
	@pIOUType				AS			VARCHAR(10) = NULL,		-- 歸還資料 (Y = 顯示, N = 不顯示)
	@pTranType				AS			VARCHAR(10) = NULL,		-- 搜尋類型 (O = 顯示未歸還, C = 顯示已歸還)
	@pShowSubLevel			AS			varchar(1) = null,		-- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
	@pShowOverDueOnly		AS			varchar(1),				-- Y = 只顯示過期M / N= 全部
	@pCompNoXML				AS			XML,
	--@pCompNo				AS			VARCHAR(200) = NULL,
	@pCageXML				AS			XML,
	--@pCageCodeIn			AS			VARCHAR(2000) = NULL,
	@pRefNo					AS			VARCHAR(15) = NULL,
	@pDate					AS			DATETIME = NULL,
	@pShift					AS			VARCHAR(1) ,
	@pShowLevel				AS			VARCHAR(2),				-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pShowLineGrp			AS			NVARCHAR(10),			-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp		AS			VARCHAR(1),				-- Include Other Line Group Counter (Y/N)	
	@pOverDueDays			AS			INT,					--  (-5) 5 日後到期
	@pLineGrp				AS			NVARCHAR(10),
	@pType					AS			VARCHAR(5),				-- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
	@pRollSource			AS			VARCHAR(10),	
	@pLang					AS			VARCHAR(10),
	@pIncludeInactiveAccount AS			VARCHAR(1)

)
AS
BEGIN
	SET NOCOUNT ON	

	DECLARE	@sDocHandle INT;

	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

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

	--外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC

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
	-------------------------------------------------------------

    Create table #sAfterRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0
    );

	Create table #sAfterSpecialRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0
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
	/*
	 --For DBML/EDMX
	Declare  @MarkerReport table(
		RowID bigint,
		wDate datetime,
		wCurDateTime datetime,
		wCName nvarchar(10) , 
		wCName_LANG	nvarchar(100),
		wCompCName NVARCHAR(30),
		wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wRefNo varchar(15) , 
		wTranType varchar(5) , 
		wIOUType nvarchar(10) , 
		wAgentCodeIn varchar(14) , 
		wAgentCode nvarchar(20) , 
		wAgentCName nvarchar(50) ,
		wAgentCode_Display nvarchar(40) ,  
		wDnAgentCode nvarchar(20) , 		
		wDnAgentCName nvarchar(50) ,
		wDnAgentCode_Display nvarchar(40) , 
		wLineGrp nvarchar(10) , 
		wBorrower nvarchar(100) , 
		wDueDate datetime,
		wCurrCode varchar(3) , 
		wCurrCode_LANG nvarchar(100),
		wAmount NUMERIC(18,4),
		wOutstanding NUMERIC(18,4),
		wOverdueDay int,
		wRemark  nvarchar(500) , 
		wTranGroup nvarchar(5) , 
		wAgentCodeInRoll varchar(18) , 
		wAgentRoll nvarchar(20) , 
		wAgentRollCName nvarchar(30) , 
		wOrgDate datetime,
		wCreditDay int,
		wPassDays int,
		wUpdateUser  nvarchar(30),
		wUsrId nvarchar(15),
		wRollSource VARCHAR(15),
		wFreezeAmt NUMERIC(18,4) ,
	    wRealCustName NVARCHAR(30),
		wSettleCurrCode VARCHAR(3)
		--ag1Sort1 nvarchar(20) ,
		--ag1Sort2 nvarchar(20) ,
		--ag1Sort3 nvarchar(20) ,
		--ag2Sort1 nvarchar(20) ,
		--ag2Sort2 nvarchar(20) ,
		--ag2Sort3 nvarchar(20) ,
	);
	  Select * from @MarkerReport;
	return;
	--*/
	
	Create   table #Markertmp(
		RowID bigint identity(1,1) primary key,
		wDate datetime,
		wCurDateTime datetime,
		wCName nvarchar(10) , 
		wCName_LANG nvarchar(100),
		wCompCName NVARCHAR(30),
		wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wRefNo varchar(15) , 
		wTranType varchar(5) , 
		wIOUType varchar(10) , 
		wAgentCodeIn varchar(14) , 
		wAgentCode nvarchar(20) ,  
		wAgentCName nvarchar(50) ,
		wAgentCode_Display nvarchar(40) , 
		wDnAgentCode nvarchar(20) , 		
		wDnAgentCName nvarchar(50) ,
		wDnAgentCode_Display nvarchar(40) , 
		wLineGrp nvarchar(10) , 
		wBorrower nvarchar(100) , 
		wDueDate datetime,
		wCurrCode varchar(3) , 
		wCurrCode_LANG nvarchar(100),
		wAmount NUMERIC(18,4),
		wOutstanding NUMERIC(18,4),
		wOverdueDay int,
		wRemark  nvarchar(500) , 
		wTranGroup nvarchar(5) , 
		wAgentCodeInRoll varchar(18) , 
		wAgentRoll nvarchar(20) , 
		wAgentRollCName nvarchar(30) , 
		wOrgDate datetime,
		wCreditDay int,
		wPassDays int,
		wUpdateUser  nvarchar(30),
		wUsrId nvarchar(15),
		wRollSource VARCHAR(15),
		wFreezeAmt NUMERIC(18,4),
		wRealCustName NVARCHAR(30),
		wSettleCurrCode VARCHAR(3)
		--ag1Sort1 nvarchar(20) ,
		--ag1Sort2 nvarchar(20) ,
		--ag1Sort3 nvarchar(20) ,
		--ag2Sort1 nvarchar(20) ,
		--ag2Sort2 nvarchar(20) ,
		--ag2Sort3 nvarchar(20) 
	);
	Create   table #MarkerReport(
		RowID bigint,
		wDate datetime,
		wCurDateTime datetime,
		wCompNo int,
		wCageCodeIn VARCHAR(14),
		wCName nvarchar(10) , 
		wCompCName NVARCHAR(30),
		wCageCName NVARCHAR(30),
		wRefNo varchar(15) , 
		wTranType varchar(5) , 
		wIOUType varchar(10) , 
		wAgentCodeIn varchar(14) , 
		wAgentCode nvarchar(20) , 
		wAgentCode_Display nvarchar(40) , 
		wAgentCName nvarchar(50) , 
		wDnAgentCode nvarchar(20) , 		
		wDnAgentCName nvarchar(50) ,
		wDnAgentCode_Display nvarchar(40) , 
		wLineGrp nvarchar(10) , 
		wBorrower nvarchar(100) , 
		wDueDate datetime,
		wCurrCode varchar(3) , 
		wAmount NUMERIC(18,4),
		wOutstanding NUMERIC(18,4),
		wOverdueDay int,
		wRemark  nvarchar(500) , 
		wTranGroup nvarchar(5) , 
		wAgentCodeInRoll varchar(18) , 
		wAgentRoll nvarchar(20) , 
		wAgentRollCName nvarchar(30) , 
		wOrgDate datetime,
		wCreditDay int,
		wPassDays int,
		wUpdateUser  nvarchar(30) ,
		wUsrId nvarchar(15),
		ag2Sort1 nvarchar(20) ,
		ag2Sort2 nvarchar(20) ,
		ag2Sort3 nvarchar(20) ,
		ag1Sort1 nvarchar(20) ,
		ag1Sort2 nvarchar(20) ,
		ag1Sort3 nvarchar(20) ,
		wRollSource VARCHAR(15) ,
		wRealCustName NVARCHAR(30),
		wSettleCurrCode VARCHAR(3) --OP#25229，報表加入"結算貨幣"
	);
    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime
	Declare @stmpAgentCodeIn varchar(14)=''  
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6)
    Declare @sDefaultMainCompNo INT
    Declare @sDefaultMainCageCodeIn VARCHAR(14)
	Declare @sLocationGrp varchar(15)
	--Declare @sType nvarchar(5) = 'IOU'
	--IF (@pType = 'C') BEGIN
	--	Set @sType = 'CH'
	--END
	--SET @sType ='';
	
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;
	--		
	SET @sLocationGrp = (Select top 1 wLocationGrp From dbo.mCompany Where wCompNo In (Select wCompNo From @sCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)
	SELECT @sDefaultMainCageCodeIn = mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo AND mc.wCageCode = '001'
	
	IF (@pIncludeOthLineGrp = 'N') begin
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			--SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
               FROM @sCompList c
               FOR XML PATH(''), TYPE).value('.', 'varchar(200)'),1,1,'')))	


	END
    ----
    --Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
	--Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is NULL
    -------------------------------------------------------------------------------
	--Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------
    -- Get AgentLevel List
	declare @sCompShiftDate datetime
	Select @sYearMth=wYear+wMonth from dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from dbo.eCompShift where wcompno = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn and wComplete=0)
		Select @sYearMth=wYear+wMonth from dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And Convert(date, @sCompShiftDate) between wStartDate And wEndDate 		
	end

	----
	 -- SHR_MODE ---------------------------------------------------------------- 
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N' 
    DECLARE @sSHRMode VARCHAR(1) = 'N'
    SELECT @sSHRMode = wValue FROM dbo.mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL'  
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y'  Or (@pShowLevel=1 AND @sSHRMode = 'Y') BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END    
    ----------------------------------------------------------------------------

	if @pShowLevel = 0 begin
			Insert into #sTmpLevelList
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 as wLevel
				From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,@pShowLevel,'Y') vs 
				Where ((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
					    (@pShowSubLevel In ('Y','G')))
	end
	else begin
			Insert into #sTmpLevelList
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 as wLevel
				From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,@pShowLevel,'Y') vs 
				 where
					((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or 
					@pShowSubLevel In ('Y','G'))
	end
	-- Get Return IOU List after the cutoffDate
	-- Normal Marker

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchIOUTran VARCHAR(1),
				@sUseArchSpecialIOUTran VARCHAR(1);

		SET @sTable = 'eIOUTran';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchIOUTran OUTPUT;	--varchar(1)

		SET @sTable = 'eSpecialIOUTran';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSpecialIOUTran OUTPUT;	--varchar(1)

    ;WITH cteAllIOUTran AS (
		  SELECT wRefNo, wAgentCodeIn, wAmount, wTranType, wCurDateTime, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wRefNo, wAgentCodeIn, wAmount, wTranType, wCurDateTime, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArchIOUTran = 'Y'
	)
    Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmount) From cteAllIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
			Convert(date, e.wCurDateTime) > @pDate
			And e.wTranType IN ('SR','IR','CIR','PR') 
			And (@pType = '' Or e.wIOUType = @pType)
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn

	-- Special Marker
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wType, wCurDateTime, wCurrCode FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wType, wCurDateTime, wCurrCode FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran = 'Y'
		)
		Insert into #sAfterSpecialRtnList
			Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD) From cteAllSpecialIOUTran e
				inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
			Where 
				--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
				e.wType In ('F','Y')
				And Convert(date, e.wCurDateTime) > @pDate
				And e.wTranType IN ('SR','IR','CIR','TSR','CWR') 
				And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
	END
	---SHR Mode----


	------
--Select * from #sAfterRtnList order by wRefNo
--Select * from @sCompList
--Select * from @sAgentList
--select * from #sTmpLevelList
--RETURN;
    ---------------------------------------------------------------------
    if @pShowLevel = 0 begin
		-- Normarl Marker
		WITH cteAllIOUTran AS (
			SELECT wDate, wCurDateTime, wCompNo, wCageCodeIn, wCreditDay, wCurrCode, wAmount, wTotSetAmt, wCheckOutDateTime, wRemark, wTranType, 
			wRefNo, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wUpdBy, wCustomerRid, wRollSource, wOrgDate, wStatus, wLastSettleDate, wSourceCurrCode,wPeriodCodeIn FROM dbo.eIOUTran AS eit
			UNION ALL
			SELECT wDate, wCurDateTime, wCompNo, wCageCodeIn, wCreditDay, wCurrCode, wAmount, wTotSetAmt, wCheckOutDateTime, wRemark, wTranType, 
			wRefNo, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wUpdBy, wCustomerRid, wRollSource, wOrgDate, wStatus, wLastSettleDate, wSourceCurrCode,wPeriodCodeIn FROM arch.vwIOUTran AS vit WHERE @sUseArchIOUTran = 'Y'
		)
		Insert into #MarkerReport
			SELECT
				ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
				iou.wDate, iou.wCurDateTime, iou.wCompNo, iou.wCageCodeIn, mca.wShortName AS wCName, comp.wCName AS wCompCName, mca.wCName AS wCageCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, 
				ag.wAgentCode as wAgentCode, ag.wCName as wAgentCName, ag.wAgentCode_Display AS wAgentCode_Display,
				ag.wAgentCode as wDnAgentCode, ag.wCName as wDnAgentCName, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wLineGrp
				, 
				isnull(mc.wCustCName,'') as wBorrower, DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) AS wDueDate,
				iou.wCurrCode, 
				(iou.wAmount / 10000) AS wAmount,        
				((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000) AS wOutstanding,
				(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay as wOverdueDay,
				iou.wRemark,
				dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
				iou.wAgentCodeInRoll, m2.wAgentCode_Display as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay, 
				--datediff(day, iou.wdate, getdate()) + 1 as wPassDays, 
				datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
				 usr.wCName as wUpdateUser, usr.wUsrId, ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3,
				 iou.wRollSource, CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName, iou.wSourceCurrCode --OP#25229，報表加入"結算貨幣"
			FROM
				cteAllIOUTran iou		
				inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
				INNER JOIN dbo.mCage mca ON iou.wCageCodeIn = mca.wCageCodeIn
				inner join #sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
				inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
				inner join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
				LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
				Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
				LEFT JOIN dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
				INNER JOIN @sCompList AS scl ON scl.wCompNo = iou.wCompNo
				INNER JOIN @sCageList AS scl2 ON scl2.wCageCodeIn = iou.wCageCodeIn
				LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory eicduh ON iou.wRefNo = eicduh.wIOURefNo
				LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn --2020-06-01_15:35:23 OP#38394 改爲LEFT JOIN因爲有一些Period不齊全,會拿不出來.
				OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
			WHERE		
				(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And 
				( ag2.wLineGrp=@pShowLineGrp or @pShowLineGrp='' )
			And
				(iou.wTranType In ('IO','CIO','PO') or  
					(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND
				(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','PO'))
			AND				
				--(ISNULL(@pCompNo,'') = '' OR iou.wCompNo In (Select wCompNo From @sCompList)
				--iou.wCompNo In (Select wCompNo From @sCompList)
			--AND 
				--(ISNULL(@pCageCodeIn,'') = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
				--iou.wCageCodeIn In (Select wCageCodeIn From @sCageList)
			--AND
				(@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
			AND
				(ISNULL(@pRefNo,'') = '' OR iou.wRefNo = @pRefNo)
			AND
				Convert(date, iou.wCurDateTime) <= @pDate
			AND
				((@pLineGrp = '' and not exists (select * from #TmpExcludeAgentLst tmp where tmp.rAgentCodeIn = iou.wAgentCodeIn and tmp.rCompNo=iou.wCompNo) )
				or 
				ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp)
			AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄 
			AND	
				--((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) > 
				--(case when @pShowOverDueOnly = 'N' then ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) -1) else 0 end))
				((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 
				(case when @pShowOverDueOnly = 'N' then 
					((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) -1) 
				 else 0 end))
			AND 
				(@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			And 
				(@pType = '' Or iou.wIOUType = @pType)
			AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)
			AND (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
			--	AND (ag.wStatus='I' OR @pIncludeInactiveAccount)
			--ORDER BY
			--	ag.wSort1,ag.wSort2,ag.wSort3, dbo.fnIOUTranGroup(iou.wTranType), m2.wAgentCode, iou.wCurDateTime
		-- Special Marker
	    -- 外線唔顯示SHR MODE的營運借貸數
		IF (@sSHRInterfaceOn = 'Y' AND ISNULL(@pLineGrp,'') = '') BEGIN
			;WITH cteAllSpecialIOUTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmountHKD, wTotSetAmt, wTranType, wRemark,
				wCreditDay, wCurrCode, wAgentCodeIn, wCustomerRid, wType, wStatus, wLastSettleDate, wDate, wCheckOutDateTime, wOrgDate,
				wAgentCodeInRoll, wUpdBy, wIOUType, wSettleCurrCode,wPeriodCodeIn
				FROM dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmountHKD, wTotSetAmt, wTranType, wRemark,
				wCreditDay, wCurrCode, wAgentCodeIn, wCustomerRid, wType, wStatus, wLastSettleDate, wDate, wCheckOutDateTime, wOrgDate,
				wAgentCodeInRoll, wUpdBy, wIOUType, wSettleCurrCode,wPeriodCodeIn
				FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran = 'Y'
			)
			Insert into #MarkerReport
				SELECT
					ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
					iou.wDate, iou.wCurDateTime, iou.wCompNo, iou.wCageCodeIn, mca.wShortName AS wCName, comp.wCName AS wCompCName, mca.wCName AS wCageCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, 
					ag.wAgentCode as wAgentCode, ag.wAgentCode_Display as wAgentCode_Display, ag.wCName as wAgentCName, 
					ag.wAgentCode as wDnAgentCode, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wCName as wDnAgentCName, ag.wLineGrp
					,
					isnull(mc.wCustCName,'') as wBorrower, DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) AS wDueDate,
					iou.wCurrCode, 
					convert(decimal(18,4), (iou.wAmountHKD / 10000)) AS wAmount,        
					convert(decimal(18,4), ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
					(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay as wOverdueDay,
					iou.wRemark,        
					dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
					iou.wAgentCodeInRoll, m2.wAgentCode_Display as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay, 
					datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
					usr.wCName as wUpdateUser, usr.wUsrId,
					ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3,
					iou.wRollSource, CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName, iou.wSettleCurrCode --OP#25229，報表加入"結算貨幣"
				FROM
					cteAllSpecialIOUTran iou	
					inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
					INNER JOIN dbo.mCage mca ON iou.wCageCodeIn = mca.wCageCodeIn
					inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
					inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
					inner join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
					left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
					LEFT JOIN #sAfterSpecialRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
					Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
					LEFT JOIN dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
					INNER JOIN @sCompList AS scl ON scl.wCompNo = iou.wCompNo
					INNER JOIN @sCageList AS scl2 ON scl2.wCageCodeIn = iou.wCageCodeIn
					LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory eicduh ON iou.wRefNo = eicduh.wIOURefNo
					LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
					OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							    WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
				WHERE		
					iou.wType In ('F','Y')
				And
					(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
				And 
					( ag2.wLineGrp=@pShowLineGrp or @pShowLineGrp='' )
				And
					(iou.wTranType In ('IO','CIO') or  
						(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
				AND
					(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','TSO','CWO'))
				AND
				--	(ISNULL(@pCompNo,'') = '' OR iou.wCompNo In (Select wCompNo From @sCompList)
				--	iou.wCompNo In (Select wCompNo From @sCompList)
				--AND 
				--	(ISNULL(@pCageCodeIn,'') = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
				--	iou.wCageCodeIn In (Select wCageCodeIn From @sCageList)
				--AND
					(@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
				AND
					(ISNULL(@pRefNo,'') = '' OR iou.wRefNo = @pRefNo)
				AND
					Convert(date, iou.wCurDateTime) <= @pDate
				AND
					((@pLineGrp = '' and not exists (select * from #TmpExcludeAgentLst tmp where tmp.rAgentCodeIn = iou.wAgentCodeIn and tmp.rCompNo=iou.wCompNo) )
					or 
					ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp)
			    AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
				AND	
					((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 
					(case when @pShowOverDueOnly = 'N' then 
						((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) -1) 
					 else 0 end))
				AND 
					(@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
				AND 
					(@pRollSource = '' OR iou.wRollSource = @pRollSource)
				AND (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
			END


			;WITH cteGroupResult AS (			
				SELECT rpt.wDate ,
						rpt.wCurDateTime ,
						rpt.wCName , 
						short.wTitle as wCName_LANG,
						rpt.wCompCName,
						comp.wTitle AS wCompCName_TT,
						rpt.wCageCName,
						cage.wTitle AS wCageCName_TT,
						rpt.wRefNo, 
						rpt.wTranType , 
						rpt.wIOUType , 
						rpt.wAgentCodeIn, 
						rpt.wAgentCode , 
						rpt.wAgentCode_Display, 
						rpt.wAgentCName , 
						rpt.wDnAgentCode , 		
						rpt.wDnAgentCName ,
						rpt.wDnAgentCode_Display, 
						rpt.wLineGrp, 
						rpt.wBorrower, 
						rpt.wDueDate ,
						rpt.wCurrCode, 
						curr.wTitle as wCurrCode_LANG,
						rpt.wAmount ,
						rpt.wOutstanding ,
						rpt.wOverdueDay ,
						rpt.wRemark , 
						rpt.wTranGroup , 
						rpt.wAgentCodeInRoll, 
						rpt.wAgentRoll, 
						rpt.wAgentRollCName , 
						rpt.wOrgDate ,
						rpt.wCreditDay ,
						rpt.wPassDays ,
						rpt.wUpdateUser,
						rpt.wUsrId,
						rpt.wRollSource,
						rpt.ag1Sort1,
						rpt.ag1Sort2,
						rpt.ag1Sort3,
						rpt.wRealCustName,
						rpt.wSettleCurrCode
				FROM #MarkerReport rpt
					left join dbo.mLookUpLang curr on curr.wType = 'TT_CURRENCY' and curr.wCode = rpt.wCurrCode and curr.wLang = @pLang
					left join dbo.mLookUpLang short on short.wType = 'TT_COMP' and short.wCode = rpt.wCompNo and short.wLang = @pLang
					LEFT JOIN dbo.mLookUpLang comp ON comp.wType = 'TT_COMPANY' AND comp.wCode = rpt.wCompNo AND comp.wLang = @pLang
					LEFT JOIN dbo.mLookUpLang cage ON cage.wType = 'TT_CAGE' AND cage.wCode = rpt.wCageCodeIn AND cage.wLang = @pLang
				GROUP BY rpt.wDate ,
						rpt.wCurDateTime ,
						rpt.wCName , 
						short.wTitle,
						rpt.wCompCName,
						comp.wTitle,
						rpt.wCageCName,
						cage.wTitle,
						rpt.wRefNo, 
						rpt.wTranType , 
						rpt.wIOUType , 
						rpt.wAgentCodeIn, 
						rpt.wAgentCode , 
						rpt.wAgentCode_Display, 
						rpt.wAgentCName , 
						rpt.wDnAgentCode , 		
						rpt.wDnAgentCName ,
						rpt.wDnAgentCode_Display, 
						rpt.wLineGrp, 
						rpt.wBorrower, 
						rpt.wDueDate ,
						rpt.wCurrCode, 
						curr.wTitle,
						rpt.wAmount ,
						rpt.wOutstanding ,
						rpt.wOverdueDay ,
						rpt.wRemark , 
						rpt.wTranGroup , 
						rpt.wAgentCodeInRoll, 
						rpt.wAgentRoll, 
						rpt.wAgentRollCName , 
						rpt.wOrgDate ,
						rpt.wCreditDay ,
						rpt.wPassDays ,
						rpt.wUpdateUser,
						rpt.wUsrId,
						rpt.wRollSource,
						rpt.ag1Sort1,
						rpt.ag1Sort2,
						rpt.ag1Sort3,
						rpt.wRealCustName,
						rpt.wSettleCurrCode
			),cteAllCapitalTranFreezeDtl AS (
				SELECT ectfd.RowID, ectfd.wIOURefNo, ectfd.wFreezeAmt, ectfd.wSettleAmt, ectfd.wCurrCode FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
				UNION ALL
				SELECT vctfd.RowID, vctfd.wIOURefNo, vctfd.wFreezeAmt, vctfd.wSettleAmt, vctfd.wCurrCode FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
			)


			-- Return Result
			insert into #Markertmp 
			Select 				
				rpt.wDate ,
				rpt.wCurDateTime ,
				rpt.wCName , 
				rpt.wCName_LANG,
				rpt.wCompCName,
				rpt.wCompCName_TT,
				rpt.wCageCName,
				rpt.wCageCName_TT,				
				rpt.wRefNo, 
				rpt.wTranType , 
				rpt.wIOUType , 
				rpt.wAgentCodeIn, 
				rpt.wAgentCode , 
				rpt.wAgentCode_Display, 
				rpt.wAgentCName , 
				rpt.wDnAgentCode , 		
				rpt.wDnAgentCName ,
				rpt.wDnAgentCode_Display, 
				rpt.wLineGrp, 
				rpt.wBorrower, 
				rpt.wDueDate ,
				rpt.wCurrCode, 
				rpt.wCurrCode_LANG,
				rpt.wAmount ,
				rpt.wOutstanding ,
				rpt.wOverdueDay ,
				rpt.wRemark , 
				rpt.wTranGroup , 
				rpt.wAgentCodeInRoll, 
				rpt.wAgentRoll, 
				rpt.wAgentRollCName , 
				rpt.wOrgDate ,
				rpt.wCreditDay ,
				rpt.wPassDays ,
				rpt.wUpdateUser,
				rpt.wUsrId,
				rpt.wRollSource,
				SUM(ISNULL(ectfd.wFreezeAmt,0) - ISNULL(ectfd.wSettleAmt,0)) /10000 AS wFreezeAmt,
				rpt.wRealCustName,
				rpt.wSettleCurrCode
			from 
				cteGroupResult rpt
			LEFT JOIN cteAllCapitalTranFreezeDtl ectfd
					ON ectfd.wIOURefNo = rpt.wRefNo AND ectfd.wCurrCode = rpt.wCurrCode
			GROUP BY rpt.wDate ,
				rpt.wCurDateTime ,
				rpt.wCName , 
				rpt.wCName_LANG,
				rpt.wCompCName,
				rpt.wCompCName_TT,
				rpt.wCageCName,
				rpt.wCageCName_TT,				
				rpt.wRefNo, 
				rpt.wTranType , 
				rpt.wIOUType , 
				rpt.wAgentCodeIn, 
				rpt.wAgentCode , 
				rpt.wAgentCode_Display, 
				rpt.wAgentCName , 
				rpt.wDnAgentCode , 		
				rpt.wDnAgentCName ,
				rpt.wDnAgentCode_Display, 
				rpt.wLineGrp, 
				rpt.wBorrower, 
				rpt.wDueDate ,
				rpt.wCurrCode, 
				rpt.wCurrCode_LANG,
				rpt.wAmount ,
				rpt.wOutstanding ,
				rpt.wOverdueDay ,
				rpt.wRemark , 
				rpt.wTranGroup , 
				rpt.wAgentCodeInRoll, 
				rpt.wAgentRoll, 
				rpt.wAgentRollCName , 
				rpt.wOrgDate ,
				rpt.wCreditDay ,
				rpt.wPassDays ,
				rpt.wUpdateUser,
				rpt.wUsrId,
				rpt.wRollSource,
				rpt.ag1Sort1,rpt.ag1Sort2,rpt.ag1Sort3,
				rpt.wRealCustName,
				rpt.wSettleCurrCode
			ORDER BY
    			rpt.ag1Sort1,rpt.ag1Sort2,rpt.ag1Sort3, rpt.wAgentRoll, dbo.fnIOUTranGroup(rpt.wTranType), rpt.wCurDateTime
	end
    else begin
		-- Normal Marker
		WITH cteAllIOUTran AS (
			SELECT wDate, wCurDateTime, wCompNo, wCageCodeIn, wCreditDay, wCurrCode, wAmount, wTotSetAmt, wCheckOutDateTime, wRemark, wTranType, 
			wRefNo, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wUpdBy, wCustomerRid, wRollSource, wOrgDate, wStatus, wLastSettleDate, wSourceCurrCode,wPeriodCodeIn FROM dbo.eIOUTran AS eit
			UNION ALL
			SELECT wDate, wCurDateTime, wCompNo, wCageCodeIn, wCreditDay, wCurrCode, wAmount, wTotSetAmt, wCheckOutDateTime, wRemark, wTranType, 
			wRefNo, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wUpdBy, wCustomerRid, wRollSource, wOrgDate, wStatus, wLastSettleDate, wSourceCurrCode,wPeriodCodeIn FROM arch.vwIOUTran AS vit WHERE @sUseArchIOUTran = 'Y'
		)
		Insert into #MarkerReport
			SELECT
				ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
    			iou.wDate, iou.wCurDateTime, iou.wCompNo, iou.wCageCodeIn, mca.wShortName AS wCName, comp.wCName AS wCompCName, mca.wCName AS wCageCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn,
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode, 
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode_Display ELSE ag.wAgentCode_Display END) as wAgentCode_Display, 
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wCName ELSE ag.wCName END) as wAgentCName, 
				ag.wAgentCode as wDnAgentCode, ag.wCName as wDnAgentCName, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wLineGrp
				,
				isnull(mc.wCustCName,'') as wBorrower, DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) AS wDueDate,
				iou.wCurrCode,
				(iou.wAmount / 10000) AS wAmount,        
				((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000) AS wOutstanding,
				(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay as wOverdueDay,
				iou.wRemark,        
				dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
				iou.wAgentCodeInRoll, m2.wAgentCode_Display as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay, 
				--datediff(day, iou.wdate, getdate()) + 1 as wPassDays, 
				datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
				usr.wCName as wUpdateUser, usr.wUsrId, ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3,
				iou.wRollSource, CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName, iou.wSourceCurrCode --OP#25229，報表加入"結算貨幣"
			FROM
				cteAllIOUTran iou		
				inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
				INNER JOIN dbo.mCage mca ON iou.wCageCodeIn = mca.wCageCodeIn
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
				inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
				Left join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
				LEFT JOIN #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
				Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll 
				LEFT JOIN dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
				INNER JOIN @sCompList AS scl ON scl.wCompNo = iou.wCompNo
				INNER JOIN @sCageList AS scl2 ON scl2.wCageCodeIn = iou.wCageCodeIn
				LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory eicduh ON iou.wRefNo = eicduh.wIOURefNo
				LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
				OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
			WHERE
    			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And 
				( ag2.wLineGrp=@pShowLineGrp or @pShowLineGrp='' )
			And
				(iou.wTranType In ('IO','CIO','PO') or  
					(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND
				(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','PO'))
			AND
			--	(ISNULL(@pCompNo,'') = '' OR iou.wCompNo In (Select wCompNo From @sCompList)
			--	iou.wCompNo In (Select wCompNo From @sCompList)
			--AND 
			--	(ISNULL(@pCageCodeIn,'') = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
			--	iou.wCageCodeIn In (Select wCageCodeIn From @sCageList)
			--AND
    			(@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
			AND
    			(ISNULL(@pRefNo,'') = '' OR iou.wRefNo = @pRefNo)
			AND
				Convert(date, iou.wCurDateTime) <= @pDate
			AND
				((@pLineGrp = '' and not exists (select * from #TmpExcludeAgentLst tmp where tmp.rAgentCodeIn = iou.wAgentCodeIn and tmp.rCompNo=iou.wCompNo) )
				or 
				ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp)
			AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
			AND	
				--((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) > 
				--(case when @pShowOverDueOnly = 'N' then ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) -1) else 0 end))
				((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 
				(case when @pShowOverDueOnly = 'N' then 
					((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) -1) 
				 else 0 end))
			AND 
				(@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			AND
				(@pType = '' Or iou.wIOUType = @pType)
			
			AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)
			AND (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
		-- Special Marker
        -- 外線不用 SHR 包含外海營運單
		IF (@sSHRInterfaceOn = 'Y' AND ISNULL(@pLineGrp, '') = '') BEGIN
			;WITH cteAllSpecialIOUTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmountHKD, wTotSetAmt, wTranType, wRemark,
				wCreditDay, wCurrCode, wAgentCodeIn, wCustomerRid, wType, wStatus, wLastSettleDate, wDate, wCheckOutDateTime, wOrgDate,
				wAgentCodeInRoll, wUpdBy, wIOUType, wSettleCurrCode, wPeriodCodeIn
				FROM dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmountHKD, wTotSetAmt, wTranType, wRemark,
				wCreditDay, wCurrCode, wAgentCodeIn, wCustomerRid, wType, wStatus, wLastSettleDate, wDate, wCheckOutDateTime, wOrgDate,
				wAgentCodeInRoll, wUpdBy, wIOUType, wSettleCurrCode, wPeriodCodeIn
				FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran = 'Y'
			)
			Insert into #MarkerReport
			SELECT
				ROW_NUMBER() OVER (ORDER BY ag2.wSort1, ag2.wSort2, ag2.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wRefNo ASC, iou.wIOUType ASC) AS RowID,
    			iou.wDate, iou.wCurDateTime, iou.wCompNo, iou.wCageCodeIn, mca.wShortName AS wCName, comp.wCName AS wCompCName, mca.wCName AS wCageCName, iou.wRefNo, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn,
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode ELSE ag.wAgentCode END) as wAgentCode, 
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wAgentCode_Display ELSE ag.wAgentCode_Display END) as wAgentCode_Display, 
				(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wCName ELSE ag.wCName END) as wAgentCName, 
				ag.wAgentCode as wDnAgentCode, ag.wAgentCode_Display as wDnAgentCode_Display, ag.wCName as wDnAgentCName, ag.wLineGrp
				,
				isnull(mc.wCustCName,'') as wBorrower, DATEADD(DAY, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) AS wDueDate,
				iou.wCurrCode,
				convert(decimal(18,4), (iou.wAmountHKD / 10000)) AS wAmount,        
		 		convert(decimal(18,4), ((iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) / 10000)) AS wOutstanding,
				(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCutOffDate)) + 1-iou.wCreditDay as wOverdueDay,
				iou.wRemark,        
				dbo.fnIOUTranGroup(iou.wTranType) as wTranGroup,
				iou.wAgentCodeInRoll, m2.wAgentCode_Display as wAgentRoll, m2.wCName as wAgentRollCName, iou.wOrgDate, iou.wCreditDay,
				datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
				usr.wCName as wUpdateUser, usr.wUsrId,
				ag2.wSort1 as ag2Sort1, ag2.wSort2 as ag2Sort2, ag2.wSort3 as ag2Sort3, ag.wSort1 as ag1Sort1, ag.wSort2 as ag1Sort2, ag.wSort3 as ag1Sort3,
				iou.wRollSource,
				CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName,
				iou.wSettleCurrCode
			FROM

				cteAllSpecialIOUTran iou		
				inner join dbo.mCompany comp on iou.wCompNo = comp.wCompNo 
				INNER JOIN dbo.mCage mca ON iou.wCageCodeIn = mca.wCageCodeIn
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn 
				inner join dbo.mAgent ag on ag.wAgentCodeIn = v.wAgentCodeIn 
				Left join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
				left join dbo.mUsr usr on iou.wUpdBy = usr.RowID 
				LEFT JOIN #sAfterSpecialRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
				Left join dbo.mAgent m2 on m2.wAgentCodeIn = iou.wAgentCodeInRoll and iou.wAgentCodeIn <> iou.wAgentCodeInRoll
				Left Join dbo.mCustomer mc on mc.RowID = iou.wCustomerRid
				INNER JOIN @sCompList AS scl ON scl.wCompNo = iou.wCompNo
				INNER JOIN @sCageList AS scl2 ON scl2.wCageCodeIn = iou.wCageCodeIn
				LEFT JOIN	dbo.eIOUNewCreditDayUpdateHistory eicduh ON iou.wRefNo = eicduh.wIOURefNo
				LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
				OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
			WHERE
				iou.wType In ('F','Y')
			And
    			(@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And 
				( ag2.wLineGrp=@pShowLineGrp or @pShowLineGrp='' )
			And
				(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			AND
				(@pIOUType = 'Y' OR iou.wTranType IN ('SO','IO','CIO','TSO','CWO'))
			AND
			--	(ISNULL(@pCompNo,'') = '' OR iou.wCompNo In (Select wCompNo From @sCompList)
			--	iou.wCompNo In (Select wCompNo From @sCompList)
			--AND 
			--	(ISNULL(@pCageCodeIn,'') = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
			--	iou.wCageCodeIn In (Select wCageCodeIn From @sCageList)
			--AND
    			(@pTranType = 'C' or  (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate))	
			AND
    			(ISNULL(@pRefNo,'') = '' OR iou.wRefNo = @pRefNo)
			AND
				Convert(date, iou.wCurDateTime) <= @pDate
			AND
				((@pLineGrp = '' and not exists (select * from #TmpExcludeAgentLst tmp where tmp.rAgentCodeIn = iou.wAgentCodeIn and tmp.rCompNo=iou.wCompNo) )
				or 
				ag.wLineGrp = @pLineGrp or ag.wViewGrp = @pLineGrp)
			AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
			AND	
				((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) > 
				(case when @pShowOverDueOnly = 'N' then 
					((datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay) -1) 
				 else 0 end))
			AND 
				(@pOverDueDays is null or (datediff(day, CONVERT(date, iou.wCurDateTime), @sCutOffDate)+1-iou.wCreditDay)=@pOverDueDays)
			AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)
		    AND (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
			
			--ORDER BY
	  --  		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort1 ELSE ag.wSort1 END), 
	  --  		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort2 ELSE ag.wSort2 END), 
	  --  		(CASE WHEN @pShowSubLevel = 'G' THEN ag2.wSort3 ELSE ag.wSort3 END),     		
	  --  		dbo.fnIOUTranGroup(iou.wTranType), ag.wSort1,ag.wSort2,ag.wSort3, iou.wCurDateTime
		END

		;WITH cteAllCapitalTranFreezeDtl AS (
			SELECT ectfd.RowID, ectfd.wIOURefNo, ectfd.wFreezeAmt, ectfd.wSettleAmt, ectfd.wCurrCode FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
			UNION ALL
			SELECT vctfd.RowID, vctfd.wIOURefNo, vctfd.wFreezeAmt, vctfd.wSettleAmt, vctfd.wCurrCode FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
		), cteGroupResult AS (	
		
			SELECT  rpt.wDate ,
					rpt.wCurDateTime ,
					rpt.wCName , 
					short.wTitle as wCName_LANG,
					rpt.wCompCName,
					comp.wTitle AS wCompCName_TT,
					rpt.wCageCName,
					cage.wTitle AS wCageCName_TT,
					rpt.wRefNo, 
					rpt.wTranType , 
					rpt.wIOUType , 
					rpt.wAgentCodeIn, 
					rpt.wAgentCode , 
					rpt.wAgentCode_Display, 
					rpt.wAgentCName , 
					rpt.wDnAgentCode , 		
					rpt.wDnAgentCName ,
					rpt.wDnAgentCode_Display, 
					rpt.wLineGrp, 
					rpt.wBorrower, 
					rpt.wDueDate ,
					rpt.wCurrCode, 
					curr.wTitle as wCurrCode_LANG,
					rpt.wAmount ,
					rpt.wOutstanding ,
					rpt.wOverdueDay ,
					rpt.wRemark , 
					rpt.wTranGroup , 
					rpt.wAgentCodeInRoll, 
					rpt.wAgentRoll, 
					rpt.wAgentRollCName , 
					rpt.wOrgDate ,
					rpt.wCreditDay ,
					rpt.wPassDays ,
					rpt.wUpdateUser,
					rpt.wUsrId,
					rpt.wRollSource,
					rpt.ag1Sort1,
					rpt.ag1Sort2,
					rpt.ag1Sort3,
					rpt.ag2Sort1,
					rpt.ag2Sort2,
					rpt.ag2Sort3,
					SUM(ISNULL(ectfd.wFreezeAmt,0) - ISNULL(ectfd.wSettleAmt,0)) /10000 AS wFreezeAmt,
					rpt.wRealCustName,
					rpt.wSettleCurrCode		
			FROM #MarkerReport rpt
				left join dbo.mLookUpLang curr on curr.wType = 'TT_CURRENCY' and curr.wCode = rpt.wCurrCode and curr.wLang = @pLang
				left join dbo.mLookUpLang short on short.wType = 'TT_COMP' and short.wCode = rpt.wCompNo and short.wLang = @pLang 
				LEFT JOIN dbo.mLookUpLang comp ON comp.wType = 'TT_COMPANY' AND comp.wCode = rpt.wCompNo AND comp.wLang = @pLang
				LEFT JOIN dbo.mLookUpLang cage ON cage.wType = 'TT_CAGE' AND cage.wCode = rpt.wCageCodeIn AND cage.wLang = @pLang
				LEFT JOIN cteAllCapitalTranFreezeDtl ectfd
					ON ectfd.wIOURefNo = rpt.wRefNo AND ectfd.wCurrCode = rpt.wCurrCode
			GROUP BY rpt.wDate ,
					rpt.wCurDateTime ,
					rpt.wCName , 
					short.wTitle,
					rpt.wCompCName,
					comp.wTitle,
					rpt.wCageCName,
					cage.wTitle,
					rpt.wRefNo, 
					rpt.wTranType , 
					rpt.wIOUType , 
					rpt.wAgentCodeIn, 
					rpt.wAgentCode , 
					rpt.wAgentCode_Display, 
					rpt.wAgentCName , 
					rpt.wDnAgentCode , 		
					rpt.wDnAgentCName ,
					rpt.wDnAgentCode_Display, 
					rpt.wLineGrp, 
					rpt.wBorrower, 
					rpt.wDueDate ,
					rpt.wCurrCode, 
					curr.wTitle,
					rpt.wAmount ,
					rpt.wOutstanding ,
					rpt.wOverdueDay ,
					rpt.wRemark , 
					rpt.wTranGroup , 
					rpt.wAgentCodeInRoll, 
					rpt.wAgentRoll, 
					rpt.wAgentRollCName , 
					rpt.wOrgDate ,
					rpt.wCreditDay ,
					rpt.wPassDays ,
					rpt.wUpdateUser,
					rpt.wUsrId,
					rpt.wRollSource,
					rpt.ag1Sort1,
					rpt.ag1Sort2,
					rpt.ag1Sort3,
					rpt.ag2Sort1,
					rpt.ag2Sort2,
					rpt.ag2Sort3,
					rpt.wRealCustName,
					rpt.wSettleCurrCode
		)

		-- Return Result
		insert into #Markertmp
		Select 
				cteGroupResult.wDate ,
				cteGroupResult.wCurDateTime ,
				cteGroupResult.wCName , 
				cteGroupResult.wCName_LANG,
				cteGroupResult.wCompCName,
				cteGroupResult.wCompCName_TT,
				cteGroupResult.wCageCName,
				cteGroupResult.wCageCName_TT,
				cteGroupResult.wRefNo, 
				cteGroupResult.wTranType , 
				cteGroupResult.wIOUType , 
				cteGroupResult.wAgentCodeIn, 
				cteGroupResult.wAgentCode , 
				cteGroupResult.wAgentCode_Display, 
				cteGroupResult.wAgentCName , 
				cteGroupResult.wDnAgentCode , 		
				cteGroupResult.wDnAgentCName ,
				cteGroupResult.wDnAgentCode_Display, 
				cteGroupResult.wLineGrp, 
				cteGroupResult.wBorrower, 
				cteGroupResult.wDueDate ,
				cteGroupResult.wCurrCode, 
				cteGroupResult.wCurrCode_LANG,
				cteGroupResult.wAmount ,
				cteGroupResult.wOutstanding ,
				cteGroupResult.wOverdueDay ,
				cteGroupResult.wRemark , 
				cteGroupResult.wTranGroup , 
				cteGroupResult.wAgentCodeInRoll, 
				cteGroupResult.wAgentRoll, 
				cteGroupResult.wAgentRollCName , 
				cteGroupResult.wOrgDate ,
				cteGroupResult.wCreditDay ,
				cteGroupResult.wPassDays ,
				cteGroupResult.wUpdateUser,
				cteGroupResult.wUsrId,
				cteGroupResult.wRollSource,
				cteGroupResult.wFreezeAmt,
				cteGroupResult.wRealCustName,
				cteGroupResult.wSettleCurrCode
		from 
			cteGroupResult
		ORDER BY			
			(CASE WHEN @pShowSubLevel = 'G' THEN cteGroupResult.ag2Sort1 ELSE cteGroupResult.ag1Sort1 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN cteGroupResult.ag2Sort2 ELSE cteGroupResult.ag1Sort2 END), 
    		(CASE WHEN @pShowSubLevel = 'G' THEN cteGroupResult.ag2Sort3 ELSE cteGroupResult.ag1Sort3 END),     		
    		cteGroupResult.wAgentRoll, dbo.fnIOUTranGroup(cteGroupResult.wTranType), cteGroupResult.ag1Sort1,cteGroupResult.ag1Sort2,cteGroupResult.ag1Sort3, cteGroupResult.wCurDateTime
   end

	---- Return Result List
	Select * From #Markertmp Order by RowID

	IF OBJECT_ID('tempdb..#Markertmp') IS NOT NULL
		DROP TABLE #Markertmp
	IF OBJECT_ID('tempdb..#MarkerReport') IS NOT NULL
		DROP TABLE #MarkerReport
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#sAfterSpecialRtnList') IS NOT NULL
		DROP TABLE #sAfterSpecialRtnList
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sCompanyLineGrp') is not null
	    DROP TABLE #sCompanyLineGrp;

	EXEC sys.sp_xml_removedocument @sDocHandle
END







GO
