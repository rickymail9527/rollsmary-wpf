SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	借貸現況列表
*/
CREATE PROCEDURE [test].[GetRptMarkerList]
(	
	/*
	   2020-05-12 OP#38394,HIDE前外團櫃數報表記錄
	   2020-05-18 OP#38394,HIDE前外團櫃只是外線館的外線記錄,不是全部場館的,要加上外線團的判斷
	   2020-06-01_15:35:23  OP#38394, OP#38832  原本INNER JOIN mSettlePeriod改爲LEFT JOIN因爲有一些Period不齊全,會拿不出來.
		declare @sCompNoXML xml
			set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
			declare @sCageXML xml
			set @sCageXML=convert(xml,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="6200000001"/><Record wCageCodeIn="1800000001"/><Record wCageCodeIn="6100000001"/><Record wCageCodeIn="7000000001"/></DataSet>')

		exec [spq].[GetRptMarkerList] 
			@pAgentCodeIn = '1000010180', 
			@pShowSubLevel = 'Y', 
			@pCompNoXML = @sCompNoXML,
			@pCageXML = @sCageXML,
			@pRefNo = '', 
			@pShowOverDueOnly = 'N', 
			@pCutOffDate = '09/07/2020', 
			@pShowLineGrp = '', 
			@pIncludeOthLineGrp = 'Y', 
			@pLineGrp = '', 
			@pType = '', 
			@pRollSource = '',
			@pLang = 'en-GB',
			@pIncludeInactiveAccount='N'
	*/
	

	@pAgentCodeIn			VARCHAR(14) = null,
	@pShowSubLevel			VARCHAR(1) = null,  -- Y = 下線 / N = 單一
	@pCompNoXML				XML,
    --@pCompNo				VARCHAR(200) = NULL,
	@pCageXML				AS			XML,
	--@pCageCodeIn			VARCHAR(2000) = NULL,
    @pRefNo					VARCHAR(15) = NULL,
	@pShowOverDueOnly		VARCHAR(1),		 -- Y = 只顯示過期M / N= 全部
	@pCutOffDate			DATETIME = NULL,
	@pShowLineGrp			NVARCHAR(10),		-- 只顯示 one line Group (A-Z)	
	@pIncludeOthLineGrp		VARCHAR(1),			-- Include Other Line Group Counter (Y/N)	
	@pLineGrp				NVARCHAR(10),
	@pType					VARCHAR(5), -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
	@pRollSource			VARCHAR(10),
	@pLang					VARCHAR(10),
	@pIncludeInactiveAccount AS	VARCHAR(1),
	@pIncludeShareS2		 AS	VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON

	--dbml

	--DECLARE  @RtnResult TABLE  
	--(
	--	wCName nvarchar(30),
	--	wCompCName_TT NVARCHAR(100),
	--	wCageCName NVARCHAR(30),
	--	wCageCName_TT NVARCHAR(100),
	--	wShareCode nvarchar(20),
	--	wShareName nvarchar(30),
	--	wAgentCode  nvarchar(20),
	--	wAgentCode_Display nvarchar(40),
	--	wAgentCName nvarchar(50),
	--	wBorrower nvarchar(100),
	--	wCurDateTime datetime2,
	--	wRefNo varchar(15),
	--	wOutstanding NUMERIC(18,4),
	--	wParentAgent nvarchar(40),
	--	wTranType varchar(5),
	--	wTranTypeDesc nvarchar(50),
	--	wRemark nvarchar(500),
	--	wPassDays int,
	--	wCreditDay int,
	--	wOverDueDays int,
	--	wCurrCode varchar(3) NULL,
	--	wRollSource VARCHAR(15),
	--	wFreezeAmt NUMERIC(18,4),
	--	wRealCustName NVARCHAR(30),
	--	wHoldYearMth VARCHAR(6)
	--)

	--SELECT * FROM @RtnResult
	--RETURN



	----- use for create complex type at wcf
	-- declare @TmpExcludeAgentLst table (
	--	rCompNo			INT,
	--	rAgentCodeIn varchar(14)
	--) 	

	--declare @sTmpLevelList table (		
	--	wAgentCodeIn varchar(14),
	--	wLvlAgentCodeIn varchar(14),
	--	wLevel int
	--);

	--declare @sTmpShareLevelList table (		
	--	wAgentCodeIn varchar(14),
	--	wLvlAgentCodeIn varchar(14),
	--	wAgentCode nvarchar(20),
	--	wAgentCName nvarchar(50),
	--	wSort1 nvarchar(20),
	--	wSort2 nvarchar(20),
	--	wSort3 nvarchar(20)
	--);    

	DECLARE	@sDocHandle INT;

	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

   	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	) 	

	Create table #sAfterRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0,
		wCurrCode varchar(3) NULL DEFAULT ''
    );
	Create table #sAfterSpecialRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0,
		wCurrCode varchar(3) NULL DEFAULT ''
    );

	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	Create table #MarkerList(
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wShareCode nvarchar(20),
		wShareName nvarchar(30),
		wAgentCode  nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(50),
		wBorrower nvarchar(30),
		wCurDateTime DATETIME2(7),
		wRefNo varchar(15),
		wRollSource VARCHAR(15),
		wOutstanding NUMERIC(18,4),
		wParentAgent nvarchar(50),
		wTranType varchar(5),
		wTranTypeDesc nvarchar(50),
		wRemark nvarchar(1500),
		wPassDays int,
		wCreditDay int,
		wOverDueDays int,
		wSort1 nvarchar(30),
		wSort2 nvarchar(30),
		wSort3 nvarchar(30),
		wCurrCode varchar(3) NULL DEFAULT '',
		wRealCustName NVARCHAR(30),
		wHoldYearMth VARCHAR(6)
	);

	--外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC
    
	--Declare  @MarkerList table(
	--	wCName nvarchar(30),
	--	wShareCode nvarchar(20),
	--	wShareName nvarchar(30),
	--	wAgentCode  nvarchar(20),
	--	wAgentCode_Display nvarchar(40),
	--	wAgentCName nvarchar(50),
	--	wBorrower nvarchar(100),
	--	wCurDateTime datetime,
	--	wRefNo varchar(15),
	--	wOutstanding NUMERIC(18,4),
	--	wParentAgent nvarchar(30),
	--	wTranType varchar(5),
	--	wTranTypeDesc nvarchar(50),
	--	wRemark nvarchar(500),
	--	wPassDays int,
	--	wCreditDay int,
	--	wOverDueDays int,
	----	wSort1 nvarchar(30),
	----	wSort2 nvarchar(30),
	----	wSort3 nvarchar(30)
	--  wCurrCode varchar(3) NULL DEFAULT ''
	--);
	--select * from @MarkerList
    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime
    Declare @sCurrentDate Datetime
	Declare @stmpAgentCodeIn varchar(14)=''  
	--Declare @sType nvarchar(5) = 'IOU'
	--IF (@pType = 'C') BEGIN
	--	Set @sType = 'CH'
	--END
	--SET @sType = '';
	Set @sCurrentDate = (CASE WHEN @pCutOffDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pCutOffDate END)

	--
    --Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    --Delete from @sCompList Where wCompNo is null    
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

	IF (@pIncludeOthLineGrp = 'N') begin
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			--SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)	
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
               FROM @sCompList c
               FOR XML PATH(''), TYPE).value('.', 'varchar(200)'),1,1,'')))	
	END
	-------------------------------------------------------------------------------
	--Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    --Delete from @sCageList Where wCageCodeIn is NULL
	---------------------------------------------------------------------------------------------------	
	declare @sYearMth varchar(6), @sDefaultMainCompNo int, @sCompShiftDate datetime, @sDefaultMainCage VARCHAR(14)
    -- Get AgentLevel List
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From dbo.mCompany Where wCompNo In (Select wCompNo From @sCompList))
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)
	Select @sYearMth=wYear+wMonth from dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And Convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from dbo.eCompShift where wcompno =@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage and wComplete=0)
		Select @sYearMth=wYear+wMonth from dbo.mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And Convert(date, @sCompShiftDate) between wStartDate And wEndDate 		
	end
	----
	if (@pAgentCodeIn = '') begin		
			Insert #sTmpLevelList 
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From dbo.mAgentLevel vs
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth))And
						((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y'))
	end
	else begin
		-------------SHR--MODE-------------------
		Insert into #sTmpLevelList
		Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
		From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y')
		 where
			((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
			(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
		----------------------------------------------------------------------------
	end	

	-- SHR_MODE ---------------------------------------------------------------- 
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N' 
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END    
    ----------------------------------------------------------------------------
--select * from #sTmpLevelList
--select * from #sTmpShareLevelList
	---------------------------------------------------------------------
	-- Get Return IOU List after the cutoffDate

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pCutOffDate, '1900-01-01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchIOUTran VARCHAR(1),
				@sUseArchSpecialIOUTran VARCHAR(1);

		SET @sTable = 'eIOUTran';
		SET @sDateTime = ISNULL(@pCutOffDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchIOUTran OUTPUT;	--varchar(1)

		SET @sTable = 'eSpecialIOUTran';
		SET @sDateTime = ISNULL(@pCutOffDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSpecialIOUTran OUTPUT;	--varchar(1)

    ;WITH cteAllIOUTran AS (
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmount, wCurrCode, wCurDateTime, wIOUType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wTranType, wRefNo, wAgentCodeIn, wAmount, wCurrCode, wCurDateTime, wIOUType FROM arch.vwIOUTran AS vit WHERE @sUseArchIOUTran = 'Y'
    )
    Insert into #sAfterRtnList
		Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmount), e.wCurrCode 
		From cteAllIOUTran e
		inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
		Where 
			--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
			Convert(date, e.wCurDateTime) > @pCutOffDate
			And e.wTranType IN ('SR','IR','CIR') 
			And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pType ='' Or e.wIOUType = @pType)
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn, e.wCurrCode
--Select * from #sAfterRtnList order by wRefNo		
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wType, wCurDateTime, wCurrCode FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wTranType, wRefNo, wAgentCodeIn, wAmountHKD, wType, wCurDateTime, wCurrCode FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran = 'Y'
		)
		Insert into #sAfterSpecialRtnList
			Select replace(e.wTranType, 'R', 'O'), e.wRefNo, e.wAgentCodeIn, sum(e.wAmountHKD), 'HKD' as wCurrCode 
			From cteAllSpecialIOUTran e
			inner join #sTmpLevelList v on v.wAgentCodeIn=e.wAgentCodeIn
			Where 
				--(wDate > @pDate or (wDate = @pDate and wShift > @pShift))
				e.wType In ('F','Y')
				And Convert(date, e.wCurDateTime) > @pCutOffDate
				And e.wTranType IN ('SR','IR','CIR','TSR','CWR') 
				And (@pAgentCodeIn = '' or v.wLvlAgentCodeIn = @pAgentCodeIn)
			Group by e.wTranType, e.wRefNo, e.wAgentCodeIn, e.wCurrCode
	END

	SELECT * FROM #sTmpLevelList AS stll WHERE stll.wAgentCodeIn = '55000000010285' OR stll.wLvlAgentCodeIn = '55000000010285'

	---------------------------------------------------------------------------------------------------   
	-- Normal Marker
	;WITH cteAllIOUTran AS (
		  SELECT wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmount, wTotSetAmt, wTranType, wRemark, wCheckOutDateTime, wCreditDay, 
		  wCurrCode, wAgentCodeIn, wCustomerRid, wLastSettleDate, wIOUType, wStatus, wPeriodCodeIn, eit.wHoldYearMth FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmount, wTotSetAmt, wTranType, wRemark, wCheckOutDateTime, wCreditDay, 
		  wCurrCode, wAgentCodeIn, wCustomerRid, wLastSettleDate, wIOUType, wStatus, wPeriodCodeIn, vit.wHoldYearMth FROM arch.vwIOUTran AS vit WHERE @sUseArchIOUTran = 'Y'
     )
	Insert into #MarkerList
			( wCompNo, wCageCodeIn, wShareCode, wShareName, wAgentCode, wAgentCode_Display, wAgentCName, wBorrower,
				wCurDateTime, wRefNo, wRollSource, wOutstanding, wParentAgent, wTranType, wTranTypeDesc, wRemark, wPassDays,
				wCreditDay, wOverDueDays, wSort1, wSort2, wSort3, wCurrCode, wRealCustName, wHoldYearMth  )		
    SELECT
		DISTINCT
        iou.wCompNo,
		iou.wCageCodeIn,
        '' as wShareCode,
        '' as wShareName,
        ag.wAgentCode,
		ag.wAgentCode_Display,
        ag.wCName as wAgentCName,
		isnull(mc.wCustCName,'') as wBorrower, 
        iou.wCurDateTime,
        iou.wRefNo,
		iou.wRollSource,
		(iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) AS wOutstanding,
		--(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode 
		--		else agParent.wAgentCode + '/' + agParent.wCName end) as wParentAgent,
		(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
				else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
        iou.wTranType, 
		dbo.fnIOUTranTypeDesc(iou.wTranType) as wTranTypeDesc,
        iou.wRemark,
		--datediff(day, iou.wdate, getdate())+1 as wPassDays, 
		datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
		iou.wCreditDay,
		--(datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) as wOverDueDays
		(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @pCutOffDate)) + 1-iou.wCreditDay as wOverDueDays ,
		ag.wSort1, ag.wSort2, ag.wSort3,
		iou.wCurrCode,
		CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName,
		iou.wHoldYearMth
    FROM
        cteAllIOUTran iou
        inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
		inner join dbo.mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
		inner join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
		left join dbo.mAgent agParent on agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
		Left Join #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
		LEFT JOIN 	dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
		INNER JOIN @sCompList c ON iou.wCompNo = c.wCompNo
		INNER JOIN @sCageList ca ON iou.wCageCodeIn = ca.wCageCodeIn
		LEFT JOIN	dbo.eIOUNewCreditDayUpdateHistory eicduh ON iou.wRefNo = eicduh.wIOURefNo
		LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
		OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
		--Left Join #sTmpShareLevelList vs on vs.wAgentCodeIn = v.wAgentCodeIn		
    WHERE
		--	(@pCompNo = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
		--AND
		--	(@pCageCodeIn = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
		--AND 
			iou.wTranType in ('SO', 'IO', 'CIO','PO')
		AND
    		(iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pCutOffDate)
		AND
    		(@pRefNo = '' OR iou.wRefNo = @pRefNo)
		AND
			((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
			 OR (ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp))
		AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
		--AND ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) > 
		--	(case when @pShowOverDueOnly = 'N' then ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) -1) else 0 end))
		AND ((datediff(day, CONVERT(date, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) > 
			(case when @pShowOverDueOnly = 'N' then 
				((datediff(day, CONVERT(date, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) -1) 
			 else 0 end))
		And	(iou.wTranType In ('IO','CIO','PO') or  
				(iou.wTranType IN ('SO') and (@pIncludeShareS2='Y' OR ag2.wShareLevel = ag.wShareLevel)) or ag2.wShareLevel is null)	
		AND
			Convert(date, iou.wCurDateTime) <= @pCutOffDate	
		And 
			(@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
		And 
			(@pType ='' Or iou.wIOUType = @pType)
		
		AND 
			(@pRollSource = '' OR iou.wRollSource = @pRollSource)
		AND 
		    (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
  --  ORDER BY
		--ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurDateTime desc	
		----vs.wSort1, vs.wSort2, vs.wSort3, ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurDateTime desc	






		;WITH cteAllIOUTran AS (
			  SELECT wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmount, wTotSetAmt, wTranType, wRemark, wCheckOutDateTime, wCreditDay, 
			  wCurrCode, wAgentCodeIn, wCustomerRid, wLastSettleDate, wIOUType, wStatus, wPeriodCodeIn, eit.wHoldYearMth FROM dbo.eIOUTran AS eit
			  UNION ALL
			  SELECT wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmount, wTotSetAmt, wTranType, wRemark, wCheckOutDateTime, wCreditDay, 
			  wCurrCode, wAgentCodeIn, wCustomerRid, wLastSettleDate, wIOUType, wStatus, wPeriodCodeIn, vit.wHoldYearMth FROM arch.vwIOUTran AS vit WHERE @sUseArchIOUTran = 'Y'
		 )
		SELECT
		ag2.wShareLevel, *,
        iou.wCompNo,
		iou.wCageCodeIn,
        '' as wShareCode,
        '' as wShareName,
        ag.wAgentCode,
		ag.wAgentCode_Display,
        ag.wCName as wAgentCName,
		isnull(mc.wCustCName,'') as wBorrower, 
        iou.wCurDateTime,
        iou.wRefNo,
		iou.wRollSource,
		(iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) AS wOutstanding,
		--(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode 
		--		else agParent.wAgentCode + '/' + agParent.wCName end) as wParentAgent,
		(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
				else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
        iou.wTranType, 
		dbo.fnIOUTranTypeDesc(iou.wTranType) as wTranTypeDesc,
        iou.wRemark,
		--datediff(day, iou.wdate, getdate())+1 as wPassDays, 
		datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
		iou.wCreditDay,
		--(datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) as wOverDueDays
		(datediff(day, CONVERT(date, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)), @pCutOffDate)) + 1-iou.wCreditDay as wOverDueDays ,
		ag.wSort1, ag.wSort2, ag.wSort3,
		iou.wCurrCode,
		CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName,
		iou.wHoldYearMth
    FROM
        cteAllIOUTran iou
        inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
		inner join dbo.mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
		inner join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
		left join dbo.mAgent agParent on agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
		Left Join #sAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
		LEFT JOIN 	dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
		INNER JOIN @sCompList c ON iou.wCompNo = c.wCompNo
		INNER JOIN @sCageList ca ON iou.wCageCodeIn = ca.wCageCodeIn
		LEFT JOIN	dbo.eIOUNewCreditDayUpdateHistory eicduh ON iou.wRefNo = eicduh.wIOURefNo
		LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
		OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
		--Left Join #sTmpShareLevelList vs on vs.wAgentCodeIn = v.wAgentCodeIn		
    WHERE
		--	(@pCompNo = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
		--AND
		--	(@pCageCodeIn = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
		--AND 
			iou.wTranType in ('SO', 'IO', 'CIO','PO')
		AND
    		(iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pCutOffDate)
		AND
    		(@pRefNo = '' OR iou.wRefNo = @pRefNo)
		AND
			((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
			 OR (ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp))
		AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
		--AND ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) > 
		--	(case when @pShowOverDueOnly = 'N' then ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) -1) else 0 end))
		AND ((datediff(day, CONVERT(date, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) > 
			(case when @pShowOverDueOnly = 'N' then 
				((datediff(day, CONVERT(date, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) -1) 
			 else 0 end))
		And	(iou.wTranType In ('IO','CIO','PO') or  
				(iou.wTranType IN ('SO') and (@pIncludeShareS2='Y' OR ag2.wShareLevel = ag.wShareLevel)) or ag2.wShareLevel is null)	
		AND
			Convert(date, iou.wCurDateTime) <= @pCutOffDate	
		And 
			(@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
		And 
			(@pType ='' Or iou.wIOUType = @pType)
		
		AND 
			(@pRollSource = '' OR iou.wRollSource = @pRollSource)
		AND 
		    (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
		AND iou.wRefNo = 'C000166'












	------------------------------------------------------------------------------------------------------------
	-- Special Marker
    -- 外線唔顯示SHR MODE的營運借貸數
	IF (@sSHRInterfaceOn = 'Y' AND ISNULL(@pLineGrp,'') = '') BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmountHKD, wTotSetAmt, wTranType, wRemark,
			wCreditDay, wCurrCode, wAgentCodeIn, wCustomerRid, wType, wStatus, wLastSettleDate, wPeriodCodeIn 
			FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmountHKD, wTotSetAmt, wTranType, wRemark,
			wCreditDay, wCurrCode, wAgentCodeIn, wCustomerRid, wType, wStatus, wLastSettleDate, wPeriodCodeIn  
			FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchIOUTran = 'Y'
		)
		Insert into #MarkerList
				( wCompNo, wCageCodeIn, wShareCode, wShareName, wAgentCode, wAgentCode_Display, wAgentCName, wBorrower,
					wCurDateTime, wRefNo, wRollSource, wOutstanding, wParentAgent, wTranType, wTranTypeDesc, wRemark, wPassDays,
					wCreditDay, wOverDueDays, wSort1, wSort2, wSort3, wCurrCode, wRealCustName )
		SELECT
			DISTINCT
			iou.wCompNo,
			iou.wCageCodeIn,
			'' as wShareCode,
			'' as wShareName,
			ag.wAgentCode,
			ag.wAgentCode_Display,
			ag.wCName as wAgentCName,
			isnull(mc.wCustCName,'') as wBorrower, 
			iou.wCurDateTime,
			iou.wRefNo,
			iou.wRollSource,
			(iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0)) AS wOutstanding,
			--(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode 
			--		else agParent.wAgentCode + '/' + agParent.wCName end) as wParentAgent,
			(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
					else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
			iou.wTranType, 
			dbo.fnIOUTranTypeDesc(iou.wTranType) as wTranTypeDesc,
			iou.wRemark,
			--datediff(day, iou.wdate, getdate())+1 as wPassDays, 
			datediff(day, CONVERT(date, iou.wCurDateTime), @sCurrentDate) + 1 as wPassDays, 
			iou.wCreditDay,
			--(datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) as wOverDueDays
			(datediff(day, CONVERT(date, iou.wCurDateTime), @pCutOffDate)) + 1-iou.wCreditDay as wOverDueDays ,
			ag.wSort1, ag.wSort2, ag.wSort3,
			iou.wCurrCode,
			CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName
		FROM
			cteAllSpecialIOUTran iou
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
			inner join dbo.mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
			inner join dbo.mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
			left join dbo.mAgent agParent on agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
			Left Join #sAfterSpecialRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn
			LEFT JOIN 	dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
			INNER JOIN @sCompList c ON iou.wCompNo = c.wCompNo
			INNER JOIN @sCageList ca ON iou.wCageCodeIn = ca.wCageCodeIn
			LEFT JOIN	dbo.eIOUNewCreditDayUpdateHistory eicduh ON iou.wRefNo = eicduh.wIOURefNo
			LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
			OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
			--Left Join #sTmpShareLevelList vs on vs.wAgentCodeIn = v.wAgentCodeIn		
		WHERE
			iou.wType In ('F','Y')
		--AND
		--	(@pCompNo = '' OR iou.wCompNo In (Select wCompNo From @sCompList))
		--AND
		--	(@pCageCodeIn = '' OR iou.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList))
		AND
			iou.wTranType in ('SO', 'IO', 'CIO','TSO','CWO')
		AND
    		(iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pCutOffDate)
		AND
    		(@pRefNo = '' OR iou.wRefNo = @pRefNo)
		AND
			((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
			 OR ag.wLineGrp = @pLineGrp
				OR ag.wLineGrp = @pLineGrp  --20170503  R#30577 加上wLineGrp處理
			 )
		AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
		--AND ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) > 
		--	(case when @pShowOverDueOnly = 'N' then ((datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) -1) else 0 end))
		AND ((datediff(day, CONVERT(date, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) > 
			(case when @pShowOverDueOnly = 'N' then 
				((datediff(day, CONVERT(date, iou.wCurDateTime), @pCutOffDate)+1-iou.wCreditDay) -1) 
			 else 0 end))
		And	(iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO','TSO','CWO') and (@pIncludeShareS2='Y' OR ag2.wShareLevel = ag.wShareLevel)) or ag2.wShareLevel is null)	
		AND
			Convert(date, iou.wCurDateTime) <= @pCutOffDate	
		And 
			(@pShowLineGrp='' or ag2.wLineGrp=@pShowLineGrp)
		
		AND 
			(@pRollSource = '' OR iou.wRollSource = @pRollSource)
		AND 
		    (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')

	END

	SELECT * FROM #MarkerList AS ml
	WHERE ml.wRefNo = 'C000166'

	;WITH cteAllCapitalTranFreezeDtl AS (
		SELECT ectfd.RowID, ectfd.wFreezeAmt, ectfd.wSettleAmt, ectfd.wIOURefNo, ectfd.wCurrCode FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT vctfd.RowID, vctfd.wFreezeAmt, vctfd.wSettleAmt, vctfd.wIOURefNo, vctfd.wCurrCode FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	)
	Select 
		mc.wCName,
		comp.wTitle AS wCompCName_TT,
		mc2.wCName AS wCageCName,
		cage.wTitle AS wCageCName_TT,
		m.wShareCode,
		m.wShareName,
		m.wAgentCode,
		m.wAgentCode_Display,
		m.wAgentCName,
		m.wBorrower,
		m.wCurDateTime,
		m.wRefNo ,
		m.wOutstanding ,
		m.wParentAgent,
		m.wTranType,
		m.wTranTypeDesc,
		m.wRemark,
		m.wPassDays,
		m.wCreditDay,
		m.wOverDueDays,
		m.wCurrCode,
		m.wRollSource,
		SUM(ISNULL(ectfd.wFreezeAmt,0) - ISNULL(ectfd.wSettleAmt,0)) AS wFreezeAmt,		
		m.wRealCustName,
		ISNULL(m.wHoldYearMth, '') AS wHoldYearMth
	from 
		#MarkerList m
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = m.wCompNo
	INNER JOIN dbo.mCage mc2
		ON mc2.wCageCodeIn = m.wCageCodeIn
	LEFT JOIN dbo.mLookUpLang comp 
		ON comp.wType = 'TT_COMPANY' AND comp.wCode = m.wCompNo AND comp.wLang = @pLang
	LEFT JOIN dbo.mLookUpLang cage 
		ON cage.wType = 'TT_CAGE' AND cage.wCode = m.wCageCodeIn AND cage.wLang = @pLang
	LEFT JOIN cteAllCapitalTranFreezeDtl ectfd
		ON ectfd.wIOURefNo = m.wRefNo AND ectfd.wCurrCode = m.wCurrCode    
	GROUP BY mc.wCName,
		comp.wTitle,mc2.wCName,cage.wTitle,m.wShareCode,m.wShareName,m.wAgentCode,m.wAgentCode_Display,m.wAgentCName,
		m.wBorrower,m.wCurDateTime,m.wRefNo ,m.wOutstanding ,m.wParentAgent,m.wTranType,m.wTranTypeDesc,m.wRemark,
		m.wPassDays,m.wCreditDay,m.wOverDueDays,m.wCurrCode,m.wRollSource,m.wSort1, m.wSort2, m.wSort3, m.wRealCustName, m.wHoldYearMth
	ORDER BY
		m.wSort1, 
		m.wSort2, 
		m.wSort3, 
		m.wCurDateTime DESC
        
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList
	IF OBJECT_ID('tempdb..#sAfterSpecialRtnList') IS NOT NULL
		DROP TABLE #sAfterSpecialRtnList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#MarkerList') IS NOT NULL
		DROP TABLE #MarkerList
	IF OBJECT_ID('tempdb..#sCompanyLineGrp') is not null
	    DROP TABLE #sCompanyLineGrp;
	/*
	SELECT  '' as wCName, '' as wShareCode, '' as wShareName,'' as wAgentCode, '' as wAgentCode_Display,'' as wAgentCName,
		'' as wBorrower,Convert(date,'09/01/2012') as wCurDateTime, '' as wRefNo,0 as wOutstanding, '' as wParentAgent,
		'' as wTranType,'' as wTranTypeDesc,'' as wRemark,0 as wPassDays,0 as wCreditDay,0 as wOverDueDays,'' as wCurrCode
	*/

	EXEC sys.sp_xml_removedocument @sDocHandle
END








GO
