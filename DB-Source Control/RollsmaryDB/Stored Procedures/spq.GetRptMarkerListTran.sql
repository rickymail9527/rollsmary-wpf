SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	借貸還款列表
*/
CREATE PROCEDURE [spq].[GetRptMarkerListTran]
(
	/*
	  2020-05-12 OP#38394,HIDE前外團櫃數報表記錄
	  2020-05-18 OP#38394,HIDE前外團櫃只是外線館的外線記錄,不是全部場館的,要加上外線團的判斷
	  2020-06-01_15:35:23  OP#38394, OP#38832  原本INNER JOIN mSettlePeriod改爲LEFT JOIN因爲有一些Period不齊全,會拿不出來.
		declare @sCompNoXML xml
				set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
				declare @sCageXML xml
				set @sCageXML=convert(xml,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="6200000001"/><Record wCageCodeIn="1800000001"/><Record wCageCodeIn="6100000001"/><Record wCageCodeIn="7000000001"/></DataSet>')

		EXEC spq.GetRptMarkerListTran 
		@pAgentCodeIn = '', -- varchar(14)
		@pShowSubLevel = 'N', -- varchar(1)
		@pCompNoXML = @sCompNoXML,
		@pCageXML = @sCageXML,
		@pFDate = '03/01/2014', -- datetime
		@pTDate = '03/10/2014', -- datetime
		@pRefNo = '', -- varchar(15)
		@pLineGrp = N'', -- nvarchar(10)
		@pType = '', -- varchar(5)
		@pRollSource = '', -- varchar(10)
		@pLang = 'en-GB', -- varchar(10),
		@pIncludeInactiveAccount = 'N'

		Remark : sunCity doesnt' show the record with wTotSetAMt is zero
				 outbound line show the record with  wTotSetAMt is zero because staff need the record to calculate the marker penalty interest
	*/
	
	
	

	@pAgentCodeIn		VARCHAR(14) = NULL,
	@pShowSubLevel		VARCHAR(1) = NULL,  -- Y = 下線 / N = 單一
	@pCompNoXML			AS XML,
    --@pCompNo			VARCHAR(200) = NULL,
	@pCageXML			AS XML,
	--@pCageCodeIn		VARCHAR(2000) = NULL,
	@pFDate				DATETIME = NULL,
	@pTDate				DATETIME = NULL,
	@pRefNo				VARCHAR(15) = NULL,
	@pLineGrp			NVARCHAR(10),
	@pType				VARCHAR(5), -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
	@pRollSource		VARCHAR(10),
	@pLang				VARCHAR(10),
    @pIncludeInactiveAccount AS			VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE	@sDocHandle INT;

	create table #sCompList
    (
        wCompNo int primary key,
        wCName	NVARCHAR(30)
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

   	create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	) 

	create table #taRtnList(
		wAgentCodeIn varchar(14),
		wTranType varchar(5) ,
		wRefNo varchar(15),
		wCurDateTime	dateTime,
		wLastSettleDate datetime,
		wTotSetAmt		NUMERIC(18,4) ,
		wCurrCode varchar(3) NULL DEFAULT ''
		)
	
	create table #taSpecialRtnList(
		wAgentCodeIn varchar(14),
		wTranType varchar(5) ,
		wRefNo varchar(15),
		wCurDateTime	dateTime,
		wLastSettleDate datetime,

		wTotSetAmt		NUMERIC(18,4),
		wCurrCode varchar(3) NULL DEFAULT ''
		)
		
    Create table #sTmpIOUList (		
		wAgentCodeIn varchar(14),
		wCurDateTime datetime,
		wTranType varchar(5),
		wAmount NUMERIC(18,4),
		wPreviousOutAmt NUMERIC(18,4),
		wRefNo varchar(15),
		wCurrCode varchar(3) NULL DEFAULT ''
	);

	Create table #sTmpSpecialIOUList (		
		wAgentCodeIn varchar(14),
		wCurDateTime datetime,
		wTranType varchar(5),
		wAmount NUMERIC(18,4),
		wPreviousOutAmt NUMERIC(18,4),
		wRefNo varchar(15),
		wCurrCode varchar(3) NULL DEFAULT ''
	);
    
    Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	Create table #sTmpIouBfList(
		wAgentCodeIn varchar(14),
		wCurDateTime dateTime,
		wPreviousOutAmt NUMERIC(18,4),
		wCurrCode varchar(3) NULL DEFAULT ''
	);

	Create table #sTmpSpecialIouBfList(
		wAgentCodeIn varchar(14),
		wCurDateTime dateTime,
		wPreviousOutAmt NUMERIC(18,4),
		wPreviousOutAmt_S NUMERIC(18,4),
		wTotal NUMERIC(18,4),
		wCurrCode varchar(3) NULL DEFAULT ''
	);

	Create table #MarkerListTran(
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wAgentCode nvarchar(14),
		wAgentCode_Display nvarchar(40),
		wAgentCName nvarchar(50),
		wBorrower nvarchar(100),
		wCurDateTime datetime,
		wRefNo varchar(15),
		wRollSource VARCHAR(15),
		wAmount NUMERIC(18,4),
		wTotSetAmt NUMERIC(18,4),		
		wOutstanding NUMERIC(18,4),
		wParentAgent nvarchar(51),
		wTranType varchar(5),
		wTranTypeDesc nvarchar(50),
		wRemark nvarchar(500),
		wLastSettleDate datetime,
		wGuarantor nvarchar(30),
		wUsrId nvarchar(15),
		wSort1 nvarchar(30),
		wSort2 nvarchar(30),
		wSort3 nvarchar(30),
		wCurrCode varchar(3) NULL DEFAULT '',
		wRealCustName nvarchar(30)
	);

	--外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC

	--dbml
	/*
	Declare @MarkerListTran table(
		wCName nvarchar(30),
		wCompCName_TT NVARCHAR(100),
		wCageCName NVARCHAR(30),
		wCageCName_TT NVARCHAR(100),
		wAgentCode nvarchar(18),
		wAgentCode_Display nvarchar(40),
		wAgentCName nvarchar(50),
		wBorrower nvarchar(100),
		wCurDateTime datetime,
		wRefNo varchar(15),
		wRollSource VARCHAR(15),
		wAmount NUMERIC(18,4),
		wTotSetAmt NUMERIC(18,4),		
		wOutstanding NUMERIC(18,4),
		wParentAgent nvarchar(51),
		wTranType varchar(5),
		wTranTypeDesc nvarchar(50),
		wRemark nvarchar(500),
		wLastSettleDate datetime,
		wGuarantor nvarchar(30),
		wUsrId nvarchar(14),
		wCurrCode varchar(3) NULL DEFAULT '',
		wRealCustName nvarchar(30)
	)
	select * from @MarkerListTran
	return
	--*/
    ---------------------------------------------------------------------------------------------------	
	Declare @iouBF NUMERIC(18,4)
	Declare @speicalIouBF NUMERIC(18,4)
    Declare @sAgentCount int, @sEndDateTime as datetime
	declare @sYearMth varchar(6), @sDefaultMainCompNo int, @sDefaultMainCage VARCHAR(14)
	 -- SHR_MODE ---------------------------------------------------------------- 
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N' 
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END    

    ----------------------------------------------------------------------------
	----
	--INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
	--	SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
 --   ----
 --   if (@pCompNo != '') BEGIN
	--	Insert into #sCompList Select distinct item, '' from dbo.fnSplit(@pCompNo, ',');
	--	Delete from #sCompList Where wCompNo is null  
	--	UPDATE #sCompList SET wCName=c.wCName FROM #sCompList tc LEFT JOIN mCompany c ON c.wCompNo=tc.wCompNo
 --   END
 --   ELSE BEGIN
	--	Insert into #sCompList Select distinct wCompNo, wCName from mCompany Where wStatus ='A';
 --   END    
	-------------------------------------------------------------------------------
	--Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
 --   Delete from @sCageList Where wCageCodeIn is NULL

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
	    
	INSERT INTO
		#sCompList (wCompNo)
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

	UPDATE #sCompList SET wCName=c.wCName FROM #sCompList tc LEFT JOIN mCompany c ON c.wCompNo=tc.wCompNo

	INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
		SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
               FROM #sCompList c
               FOR XML PATH(''), TYPE).value('.', 'varchar(200)'),1,1,'')))	

	-------------------------------------------------------------
	---------------------------------------------------------------------------------------------------	
    -- Get AgentLevel List
    declare @sCompShiftDate datetime
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From #sCompList))
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
	SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And CONVERT(date, GETDATE()) between wStartDate And wEndDate     
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno =@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage and wComplete=0)
		SELECT @sYearMth=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage AND CONVERT(DATE, @sCompShiftDate) BETWEEN wStartDate AND wEndDate 		
	END
	----
	if (@pAgentCodeIn = '') begin
		Insert #sTmpLevelList 
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))And
					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
					@pShowSubLevel In ('Y'))
	end
	ELSE BEGIN
	-------------SHR--MODE-------------------
		INSERT INTO #sTmpLevelList
		SELECT wAgentCodeIn, wLvlAgentCodeIn, 0 AS wLevel
		FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y')
		WHERE
			((@pShowSubLevel = 'N' AND wAgentCodeIn = wLvlAgentCodeIn AND wLvlAgentCodeIn = @pAgentCodeIn) OR
			(@pShowSubLevel IN ('Y') AND wLvlAgentCodeIn = @pAgentCodeIn))
	------------------------------------------
	END
	---------------------------------------------------------------------------------------------------
	-- found those iou made payment within the selected period

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFDate, '1900-01-01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchIOUTran VARCHAR(1),
				@sUseArchSpecialIOUTran VARCHAR(1);

		SET @sTable = 'eIOUTran';
		SET @sDateTime = ISNULL(@pFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchIOUTran OUTPUT;	--varchar(1)

		SET @sTable = 'eSpecialIOUTran';
		SET @sDateTime = ISNULL(@pFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSpecialIOUTran OUTPUT;	--varchar(1)

	;WITH cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wRefNo, wTranType, wCurDateTime, wAmount, wCurrCode, wCompNo, wCageCodeIn, wIOUType, wRollSource FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wRefNo, wTranType, wCurDateTime, wAmount, wCurrCode, wCompNo, wCageCodeIn, wIOUType, wRollSource FROM arch.vwIOUTran AS vit WHERE @sUseArchIOUTran = 'Y'
	)
	insert into #taRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt, wCurrCode )
		select iou.wAgentCodeIn, iou.wRefNo,iou.wTranType,iou.wCurDateTime, iou.wCurDateTime as wLastSettleDate, isnull(iou.wAmount,0), wCurrCode
			from cteAllIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join #sCompList c on c.wCompNo = iou.wCompNo
				INNER JOIN @sCageList scl ON scl.wCageCodeIn = iou.wCageCodeIn
			where wTranType in ('SR', 'IR', 'CIR','PR')
			AND
				convert(date, iou.wCurDateTime) between @pFDate and @pTDate 
			AND
    			(@pRefNo = '' OR iou.wRefNo = @pRefNo) 
			And 
				(@pType ='' Or iou.wIOUType = @pType)   
			AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)
			--AND
   -- 			(@pAgentCodeIn = '' or
			--	(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
			--	(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN 
			--		(SELECT l.wAgentCodeIn FROM mAgentLevel l
			--			WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
			--			And l.wEffectYearMth <= SUBSTRING(iou.wPeriodCodeIn,4,6) 
			--			And (l.wExpireYearMth='' or l.wExpireYearMth>=  SUBSTRING(iou.wPeriodCodeIn,4,6)) )))
   
   -----------------------------------------------------------------------------------------------------------------------
   --select * from #taRtnList order by wRefNo
   ------------------------------------------------------------------------------------------------------------------------
	-- found those unsettled iou but not paid within the selected period
	--found those O record is not ever settled or find those O record is settled totally or partly during the selected period
	;with cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wCompNo, wCageCodeIn, wTranType, wStatus, wCurDateTime, wLastSettleDate, wRefNo, wIOUType, wRollSource, wAmount, wCurrCode FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wCompNo, wCageCodeIn, wTranType, wStatus, wCurDateTime, wLastSettleDate, wRefNo, wIOUType, wRollSource, wAmount, wCurrCode FROM arch.vwIOUTran AS vit
	),
	OsIOU as (
		select iou.* -- iou.wAgentCodeIn, iou.wRefNo
			from cteAllIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join #sCompList c on c.wCompNo = iou.wCompNo
				INNER JOIN @sCageList scl ON scl.wCageCodeIn = iou.wCageCodeIn
			where iou.wTranType in ('SO', 'IO', 'CIO','PO')
			and
		 		--(iou.wStatus = 'O' AND ( convert(date, iou.wLastSettleDate) is null or (convert(date, iou.wLastSettleDate) between @pFDate and  @pTDate))) 
				   ((iou.wStatus in ('O') AND  (convert(date, iou.wCurDateTime) between @pFDate and  @pTDate) AND convert(date, iou.wLastSettleDate) is null ) OR 
				   (iou.wStatus in ('O','C') AND (convert(date, iou.wLastSettleDate) between @pFDate and  @pTDate)))
			AND
    			(@pRefNo = '' OR iou.wRefNo = @pRefNo) 
			And 
				(@pType ='' Or iou.wIOUType = @pType)  
			AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)	
			--and 
			--	not exists (select wAgentCodeIn from @taRtnList r where r.wAgentCodeIn = iou.wAgentCodeIn and r.wRefNo = iou.wRefNo)
			--AND
			-- 	(@pAgentCodeIn = '' or
			--	(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
			--	(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN 
			--		(SELECT l.wAgentCodeIn FROM mAgentLevel l
			--			WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
			--			And l.wEffectYearMth <= SUBSTRING(iou.wPeriodCodeIn,4,6) 
			--			And (l.wExpireYearMth='' or l.wExpireYearMth>=  SUBSTRING(iou.wPeriodCodeIn,4,6)) )))					
		)
	------------------------------------------------------------------------------------------------------------------------
	--select * from OsIOU --to get the O record where is not settled totally or settled partly or totally
	------------------------------------------------------------------------------------------------------------------------
	-- found those unsettled iou but not paid within the selected period
	insert into #taRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt, wCurrCode )	
		select os.wAgentCodeIn, os.wRefNo,os.wTranType, os.wCurDateTime,
				(CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN null ELSE rtn.wCurDateTime END ) as wLastSettleDate, 
				(CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN 0 ELSE isnull(rtn.wAmount,0) END )  as wTotSetAmt, os.wCurrCode
			from OsIOU os
				left join (
					select a.wAgentCodeIn, a.wRefNo, a.wCurDateTime, a.wAmount, a.wCurrCode
					from cteAllIOUTran a 
					where wCurDateTime = (
						select max(b.wCurDateTime)
						from cteAllIOUTran b
						where b.wTranType in ('SR', 'IR', 'CIR','PR') and convert(date, b.wCurDateTime) <= @pTDate 
						--where b.wTranType in ('SR', 'IR', 'CIR') and convert(date, b.wCurDateTime) between @pFDate and @pTDate
						and b.wAgentCodeIn = a.wAgentCodeIn
						and b.wRefNo = a.wRefNo 
						And (@pType ='' Or b.wIOUType = @pType)) 
					) as rtn on os.wAgentCodeIn = rtn.wAgentCodeIn and os.wRefNo=rtn.wRefNo  AND rtn.wCurrCode = os.wCurrCode
			WHERE 
			     (os.wStatus in ('O','C') AND ( convert(date, os.wLastSettleDate) is null or (convert(date, os.wLastSettleDate) between @pFDate and  @pTDate))) 
				

------------------------------------------------------------------------------------------------------------------------
	--select * from #taRtnList order by wAgentCodeIn,wRefNo,wCurDateTime --all the O record which has ever been settled fully or partly or is not settled
------------------------------------------------------------------------------------------------------------------------

	-- Special Marker
	IF (@sSHRInterfaceOn ='Y') BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wRefNo, wTranType, wCurDateTime, wCompNo, wCageCodeIn, wType, wRollSource, wAmount, wCurrCode FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAgentCodeIn, wRefNo, wTranType, wCurDateTime, wCompNo, wCageCodeIn, wType, wRollSource, wAmount, wCurrCode FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran = 'Y'
		)
		insert into #taSpecialRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt, wCurrCode )
			select iou.wAgentCodeIn, iou.wRefNo,iou.wTranType,iou.wCurDateTime, iou.wCurDateTime as wLastSettleDate, ISNULL(iou.wAmount, 0) AS wAmount, iou.wCurrCode as wCurrCode
				from cteAllSpecialIOUTran iou
					inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
					inner join #sCompList c on c.wCompNo = iou.wCompNo
					INNER JOIN @sCageList scl ON scl.wCageCodeIn = iou.wCageCodeIn
				where wType In ('F','Y')
				AND
					wTranType in ('SR', 'IR', 'CIR','TSR','CWR')
				AND
					convert(date, iou.wCurDateTime) between @pFDate and @pTDate 
				AND
    				(@pRefNo = '' OR iou.wRefNo = @pRefNo) 
				AND 
					(@pRollSource = '' OR iou.wRollSource = @pRollSource)
		----
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wType, wTranType, wStatus, wCurDateTime, wLastSettleDate, wRefNo,
			wRollSource, wCurrCode, wAmount 
			FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wType, wTranType, wStatus, wCurDateTime, wLastSettleDate, wRefNo,
			wRollSource, wCurrCode, wAmount  
			FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran = 'Y'
		), OsSpecialIOU AS (
			SELECT iou.* -- iou.wAgentCodeIn, iou.wRefNo
				FROM cteAllSpecialIOUTran iou
					INNER JOIN #sTmpLevelList v ON v.wAgentCodeIn=iou.wAgentCodeIn
					INNER JOIN #sCompList c ON c.wCompNo = iou.wCompNo
					INNER JOIN @sCageList scl ON scl.wCageCodeIn = iou.wCageCodeIn
				WHERE iou.wType IN ('F','Y')
				AND
					iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO')
				--and
		 	--		(iou.wStatus = 'O' and convert(date, iou.wLastSettleDate) <= @pTDate)
				AND
		 			--(iou.wStatus = 'O' AND ( convert(date, iou.wLastSettleDate) is null or (convert(date, iou.wLastSettleDate) between @pFDate and  @pTDate))) 
					  ((iou.wStatus IN ('O') AND  (CONVERT(DATE, iou.wCurDateTime) BETWEEN @pFDate AND  @pTDate) AND CONVERT(DATE, iou.wLastSettleDate) IS NULL ) OR 
				   (iou.wStatus IN ('O','C') AND (CONVERT(DATE, iou.wLastSettleDate) BETWEEN @pFDate AND  @pTDate)))
				AND
    				(@pRefNo = '' OR iou.wRefNo = @pRefNo)  
				AND 
					(@pRollSource = '' OR iou.wRollSource = @pRollSource)
				--and 
				--	not exists (select wAgentCodeIn from @taRtnList r where r.wAgentCodeIn = iou.wAgentCodeIn and r.wRefNo = iou.wRefNo)
				--AND
				-- 	(@pAgentCodeIn = '' or
				--	(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
				--	(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN 
				--		(SELECT l.wAgentCodeIn FROM mAgentLevel l
				--			WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
				--			And l.wEffectYearMth <= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn, 'N', 'N') 
				--			And (l.wExpireYearMth='' or l.wExpireYearMth>= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N')) )))					
			)
		INSERT INTO #taSpecialRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt, wCurrCode )	
			SELECT os.wAgentCodeIn, os.wRefNo,os.wTranType,os.wCurDateTime, 
					--os.wCurDateTime,rtn.wCurDateTime as wLastSettleDate, --remark on 20131121
					--isnull(rtn.wAmount,0) as wTotSetAmt --remark on 20131121
					(CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN NULL ELSE rtn.wCurDateTime END ) AS wLastSettleDate, 
				    (CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN 0 ELSE ISNULL(rtn.wAmount,0) END )  AS wTotSetAmt,
					os.wCurrCode AS wCurrCode					
				FROM OSSpecialIOU os
					LEFT JOIN (
						SELECT a.wAgentCodeIn, a.wRefNo, a.wCurDateTime, a.wAmount  
						FROM cteAllSpecialIOUTran a 
						WHERE wCurDateTime = (
							SELECT MAX(b.wCurDateTime)
							FROM cteAllSpecialIOUTran b
							WHERE b.wTranType IN ('SR', 'IR', 'CIR') AND CONVERT(DATE, b.wCurDateTime) <= @pTDate 
							--where b.wTranType in ('SR', 'IR', 'CIR') and convert(date, b.wCurDateTime) between @pFDate and @pTDate 
							AND b.wAgentCodeIn = a.wAgentCodeIn
							AND b.wRefNo = a.wRefNo ) 
						) AS rtn ON os.wAgentCodeIn = rtn.wAgentCodeIn AND os.wRefNo=rtn.wRefNo
			   WHERE 
			     (os.wStatus IN ('O','C') AND ( CONVERT(DATE, os.wLastSettleDate) IS NULL OR (CONVERT(DATE, os.wLastSettleDate) BETWEEN @pFDate AND  @pTDate)))  	
	END
--------------------------------------------------------------------------------------------------------------------------
--	--select * from #taSpecialRtnList order by wAgentCodeIn,wRefNo,wCurDateTime --all the O record which has ever been settled fully or partly or is not settled
--------------------------------------------------------------------------------------------------------------------------
	-- get iou which relate base on taRtnList
	--- Normal Marker
	;WITH cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wCurDateTime, wTranType, wAmount, wRefNo, wLastSettleDate FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wCurDateTime, wTranType, wAmount, wRefNo, wLastSettleDate FROM arch.vwIOUTran AS vit WHERE @sUseArchIOUTran = 'Y'
	)
	insert into #sTmpIOUList (wAgentCodeIn , wCurDateTime , wTranType, wAmount, wPreviousOutAmt, wRefNo, wCurrCode)
		Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmount,0,r.wRefNo, r.wCurrCode from cteAllIOUTran e
			inner join #taRtnList r on r.wAgentCodeIn=e.wAgentCodeIn And r.wRefNo=e.wRefNo 
			    -- where ((convert(date,r.wCurDateTime) between @pFDate and @pTDate) or (convert(date,r.wLastSettleDate) between @pFDate and @pTDate)) 
				 where ((convert(date,e.wLastSettleDate) between @pFDate and @pTDate and right(e.wTranType,1) = 'O') 
				    OR  (convert(date,e.wCurDateTime) between @pFDate and @pTDate and right(e.wTranType,1) = 'R') 
					OR  (convert(date,e.wCurDateTime) between @pFDate and @pTDate and right(e.wTranType,1) = 'O')) 
			  order by e.wCurDateTime
	
	--Special Marker
	IF (@sSHRInterfaceOn ='Y') BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wAgentCodeIn, wCurDateTime, wTranType, wAmount, wCurrCode, wLastSettleDate, wType, wRefNo FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurDateTime, wTranType, wAmount, wCurrCode, wLastSettleDate, wType, wRefNo FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran = 'Y'
		)
		insert into #sTmpSpecialIOUList
			--Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmount,0,r.wRefNo from eSpecialIOUTran e
			--	inner join #taSpecialRtnList r on r.wAgentCodeIn=e.wAgentCodeIn And r.wRefNo=e.wRefNo
			--Where e.wType In ('F','Y') order by e.wCurDateTime
			Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmount as wAmount,0,r.wRefNo, e.wCurrCode as wCurrCode from cteAllSpecialIOUTran e
				inner join #taSpecialRtnList r on r.wAgentCodeIn=e.wAgentCodeIn And r.wRefNo=e.wRefNo
			Where e.wType In ('F','Y') 
			  and ((convert(date,e.wLastSettleDate) between @pFDate and @pTDate and right(e.wTranType,1) = 'O') 
				    OR  (convert(date,e.wCurDateTime) between @pFDate and @pTDate and right(e.wTranType,1) = 'R') 
					OR  (convert(date,e.wCurDateTime) between @pFDate and @pTDate and right(e.wTranType,1) = 'O')) 
	     order by e.wCurDateTime
	END
--------------------------------------------------------------------------------------------------------------------------
	--select * from #sTmpIOUList order by wAgentCodein,wCurDateTime--get all the R record with the lastSettleDate fall between pFDate and pTDate 
	                           --and get the corresponding O record by inner join with the R record which has the max wCurDateTime group by wRefNo 
							   --and get the O record which has been return partly or fully according to wLastSettleDate and get the R record according to wCurDateTime 
							   --during the pFDate and pTDate
	--select * from #sTmpSpecialIOUList order by wAgentCodein,wCurDateTime
--------------------------------------------------------------------------------------------------------------------------

	----add on 20131105 for calculate the brought forward of each agent from the #sTmpIOUList
	--------------------------------------------------------------------------------------------------------------------
	insert into #sTmpIouBfList
	  select distinct e.wAgentCodeIn, min(e.wCurDateTime), 0, e.wCurrCode from #sTmpIOUList e group by e.wAgentCodeIn, e.wCurrCode order by e.wAgentCodein
--------------------------------------------------------------------------------------------------------------------	
	--select * from #sTmpIouBfList order by wAgentCodeIn -- to get the agentCodeIn with min wCurDAteTime from #sTmpIOUList
--------------------------------------------------------------------------------------------------------------------	
	
	---------------------------------------------------------------------------------------------------------------
	  --to calculate the bf for the each agent in the #sTmpIouBfList(eIOUTran)
    ;WITH cteAllIOUTran AS (
		  SELECT wTranType, wAmount, wCurDateTime, wAgentCodeIn, wCurrCode FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wTranType, wAmount, wCurDateTime, wAgentCodeIn, wCurrCode FROM arch.vwIOUTran AS vit
	)
    update s set s.wPreviousOutAmt = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * e.wAmount),0) from cteAllIOUTran e
									 where e.wCurDateTime < s.wCurDateTime and e.wAgentCodeIn = s.wAgentCodeIn and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn)
	from #sTmpIouBfList s;
	
	update #sTmpIouBfList set wPreviousOutAmt =isnull(wPreviousOutAmt,0) 

	;WITH cteAllIOUTran AS (
		  SELECT wAmount, wCurDateTime, wAgentCodeIn, wCurrCode, wTranType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAmount, wCurDateTime, wAgentCodeIn, wCurrCode, wTranType FROM arch.vwIOUTran AS vit
	)
     UPDATE s set s.wPreviousOutAmt = (select sum((case when e.wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * e.wAmount) from cteAllIOUTran e
									 where  e.wCurDateTime >= convert(datetime,mi.wCurDateTime_Min) and e.wCurDateTime <= convert(datetime,mx.wCurDateTime_Max) and e.wAgentCodeIn = s.wAgentCodeIn  and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn) + bf.wPreviousOutAmt
   from #sTmpIOUList s 
   left join  (Select wAgentCodeIn,min(wCurDateTime) as wCurDateTime_Min, wCurrCode from #sTmpIOUList group by wAgentCodeIn, wCurrCode) as  mi on mi.wAgentCodeIn = s.wAgentCodeIn and mi.wCurrCode = s.wCurrCode
   right join  (Select wAgentCodeIn,wCurDateTime as wCurDateTime_Max,wRefNo, wCurrCode from #sTmpIOUList group by wAgentCodeIn,wRefno,wCurDateTime, wCurrCode) as  mx 
          on  mx.wAgentCodeIn = s.wAgentCodeIn and mx.wCurDateTime_Max = s.wCurDateTime and mx.wRefNo =s.wRefNo  and mx.wCurrCode = s.wCurrCode
   inner join  #sTmpIouBfList bf on s.wAgentCodeIn = bf.wAgentCodeIn

--------------------------------------------------------------------------------------------------------------------------
    --select * from #sTmpIouBfList order by wAgentCodeIn-- after looping ,each agentCodeIn has the BF amount according to the wCurDateTime in #sTmpIouBfList
--------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------
   --select * from #sTmpIOUList
--------------------------------------------------------------------------------------------------------------------------
--	----For normal maker add on 2013/11/01
--	------------------------------------------------------------------------------------------------------------------
	
----------------------------------------------------------------------------------------------------------------------------	
	--select * from #sTmpIOUList order by wAgentCodeIn ,wRefNo,wCurDateTime
	--select * from #taRtnList order by wAgentCodeIn ,wRefNo,wCurDateTime
----------------------------------------------------------------------------------------------------------------------------	
--	--	----------------------------------------------------------------------------------------------------------------
----	---- Normal Marker
     ;WITH cteAllIOUTran AS (
		  SELECT wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmount, wTranType, wCurrCode, wAgentCodeIn, wRemark, wUpdBy, wCustomerRid, wIOUType, wPeriodCodeIn FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmount, wTranType, wCurrCode, wAgentCodeIn, wRemark, wUpdBy, wCustomerRid, wIOUType, wPeriodCodeIn FROM arch.vwIOUTran AS vit
	)
	Insert into #MarkerListTran (wCompNo, wCageCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wBorrower, wCurDateTime, wRefNo,wRollSource, 
								 wAmount, wTotSetAmt, wOutstanding, wParentAgent, wTranType, wTranTypeDesc, wRemark, 
								 wLastSettleDate, wGuarantor, wUsrId, wSort1, wSort2, wSort3, wCurrCode, wRealCustName)
		SELECT 
			iou.wCompNo, iou.wCageCodeIn, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentCName,isnull(mc.wCustCName,'') as wBorrower, 
			iou.wCurDateTime, iou.wRefNo,iou.wRollSource, iou.wAmount, s.wTotSetAmt,
			wOutstanding = (case
				when s.wLastSettleDate is null then 
					--(select  sum((case when tot.wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * tot.wAmount) from #sTmpIOUList tot
					--	where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime<=iou.wCurDateTime)
					--(select  tot.wPreviousOutAmt from #sTmpIOUList tot
					--	where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime = iou.wCurDateTime and tot.wRefNo = iou.wRefNo )
					(select  sum(tot.wPreviousOutAmt) from #sTmpIOUList tot
						where tot.wAgentCodeIn=s.wAgentCodeIn and tot.wCurDateTime = s.wCurDateTime and tot.wRefNo = s.wRefNo and tot.wTranType = s.wTranType)
							
				else
					--(select sum((case when tot.wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * tot.wAmount) from #sTmpIOUList tot
					--	where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime<=s.wLastSettleDate) 
					--(select tot.wPreviousOutAmt from #sTmpIOUList tot
					 --where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime = s.wLastSettleDate and tot.wRefNo = iou.wRefNo ) 
					 (select sum(tot.wPreviousOutAmt) from #sTmpIOUList tot
						where tot.wAgentCodeIn=s.wAgentCodeIn and tot.wCurDateTime = s.wLastSettleDate and tot.wRefNo = s.wRefNo  and tot.wTranType = s.wTranType)
					
				end ),
			--iou.wAmount - s.wTotSetAmt as wOutstanding,
			--(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode 
			--		else agParent.wAgentCode + '/' + agParent.wCName end) as wParentAgent,
			(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
					else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
			iou.wTranType, 
			(CASE WHEN REPLACE(iou.wTranType, 'R', 'O') = 'CIO' THEN N'公司 U'	 
				  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'IO' THEN N'IOU'
				  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'SO' THEN N'股本' ELSE iou.wTranType END) as wTranTypeDesc,
			iou.wRemark,	
			(case when s.wLastSettleDate is not null then s.wLastSettleDate else iou.wCurDateTime end) as wLastSettleDate,	
			usr.wCName as wGuarantor, usr.wUsrId, ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurrCode, 
			CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName
		FROM
			cteAllIOUTran iou
			inner join #taRtnList s on ((s.wAgentCodeIn = iou.wAgentCodeIn and s.wRefNo = iou.wRefNo) )--or iou.wLastSettleDate is null)
			--inner join #sTmpIOUList sTmp on ((sTmp.wAgentCodeIn = iou.wAgentCodeIn and s.wRefNo = iou.wRefNo and sTmp.wCurDateTime = iou.wCurDateTime))--or iou.wLastSettleDate is null) --remark on 20131122
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
			inner join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn  and ag.wType ='AGENT'
			inner join #sCompList comp on iou.wCompNo = comp.wCompNo 
			INNER JOIN @sCageList scl ON scl.wCageCodeIn = iou.wCageCodeIn
			--inner join mAgentLevel al on al.wAgentCodeIn = ag.wAgentCodeIn and al.wAgentLevel = ag.wAgentLevel - 1
			--	and al.wEffectYearMth <= SUBSTRING(iou.wPeriodCodeIn,4,6)
			--	and (al.wExpireYearMth='' or al.wExpireYearMth>= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N'))
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
			Left join mAgent agParent on agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
			LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory eicduh ON iou.wRefNo = eicduh.wIOURefNo
			LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
			OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
		WHERE
			iou.wTranType in ('SO', 'IO', 'CIO','PO')
		--AND
		--	s.wLastSettleDate is not null and s.wLastSettleDate between @pFDate and @pTDate 
		AND
			((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
				OR (ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp))
        AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
		And	(iou.wTranType In ('IO','CIO','PO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		And 
			(@pType ='' Or iou.wIOUType = @pType)
		And	
			((@pLineGrp = '' and isnull(s.wTotSetAmt,0)!=0) or (@pLineGrp != '' ))
		And iou.wAgentCodeIn+iou.wRefNo in (Select wAgentCodeIn+wRefNo from #taRtnList)
		and ag.wType ='AGENT' 
		AND 
		   (@pRollSource = '' OR iou.wRollSource = @pRollSource)
		AND
		   (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
    --ORDER BY
    --	ag.wSort1, ag.wSort2, ag.wSort3, wLastSettleDate, wRefNo

--	----add on 2131105 to calculate the special IOU List Brought Forward of each agent from the #sTmpSpecialIOUList
--	-------------------------------------------------------------------------------------------------------
	IF (@sSHRInterfaceOn ='Y') BEGIN

	insert into #sTmpSpecialIouBfList
	  select distinct e.wAgentCodeIn, min(e.wCurDateTime), 0,0,0, e.wCurrCode as wCurrCode from #sTmpSpecialIOUList e group by e.wAgentCodeIn, e.wCurrCode

--	-------------------------------------------------------------------------------------------------------
	--select * from #sTmpSpecialIouBfList order by wAgentCodeIn
--	-------------------------------------------------------------------------------------------------------
	  ;WITH cteAllIOUTran AS (
		  SELECT wTranType, wAmount, wCurDateTime, wAgentCodeIn, wCurrCode FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wTranType, wAmount, wCurDateTime, wAgentCodeIn, wCurrCode FROM arch.vwIOUTran AS vit
	  ), cteAllSpecialIOUTran AS (
			SELECT RowID, wTranType, wAgentCodeIn, wCurDateTime, wAmount, wType, wCurrCode FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wTranType, wAgentCodeIn, wCurDateTime, wAmount, wType, wCurrCode FROM arch.vwSpecialIOUTran AS vsit
		)
	  update s set s.wPreviousOutAmt = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * e.wAmount),0) from cteAllIOUTran e
									 where e.wCurDateTime < convert(datetime,s.wCurDateTime) and e.wAgentCodeIn = s.wAgentCodeIn  and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn),
			   s.wPreviousOutAmt_S = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO','TSO','CWO') then 1 else -1 end) * e.wAmount),0) from cteAllSpecialIOUTran e
									 where e.wCurDateTime < convert(datetime,s.wCurDateTime) and e.wAgentCodeIn = s.wAgentCodeIn and e.wType in ('F','Y') and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn, wCurrCode)

	from #sTmpSpecialIouBfList s 

	UPDATE  #sTmpSpecialIouBfList SET wPreviousOutAmt = ISNULL(wPreviousOutAmt,0), wPreviousOutAmt_S = ISNULL(wPreviousOutAmt_S,0)

	------------------------------------------------------------------------------------------------------------------------
	--select * from #sTmpSpecialIouBfList
	--select * from #sTmpSpecialIOUList
	----------------------------------------------------------------------------------------------------------------
	END


 --   --For special maker add on 2013/11/01
	------------------------------------------------------------------------------------------------------------------
	IF (@sSHRInterfaceOn ='Y') BEGIN
		
		 WITH cteAllIOUTran AS (
			 SELECT wCurDateTime, wAgentCodeIn, wCurrCode, wTranType, wAmount FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT wCurDateTime, wAgentCodeIn, wCurrCode, wTranType, wAmount FROM arch.vwIOUTran AS vit
	      ), cteAllSpecialIOUTran AS (
			SELECT RowID, wTranType, wAgentCodeIn, wCurDateTime, wAmount, wType, wCurrCode FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wTranType, wAgentCodeIn, wCurDateTime, wAmount, wType, wCurrCode FROM arch.vwSpecialIOUTran AS vsit WHERE @sUseArchSpecialIOUTran = 'Y'
		)
		 update s set s.wPreviousOutAmt = (isnull((select sum((case when e.wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * e.wAmount) from cteAllIOUTran e
									 where  e.wCurDateTime >= convert(datetime,mi.wCurDateTime_Min) and e.wCurDateTime <= convert(datetime,mx.wCurDateTime_Max) and e.wAgentCodeIn = s.wAgentCodeIn and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn),0) + 
									 isnull((select sum((case when e.wTranType in ('SO', 'IO', 'CIO','TSO','CWO') then 1 else -1 end) * e.wAmount) from cteAllSpecialIOUTran e
									 where  e.wCurDateTime >= convert(datetime,mi.wCurDateTime_Min) and e.wCurDateTime <= convert(datetime,mx.wCurDateTime_Max) and e.wAgentCodeIn = s.wAgentCodeIn  and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn),0) + bf.wPreviousOutAmt + bf.wPreviousOutAmt_S)
		from #sTmpSpecialIOUList s 
		left join  (Select wAgentCodeIn,min(wCurDateTime) as wCurDateTime_Min, wCurrCode from #sTmpSpecialIOUList group by wAgentCodeIn, wCurrCode) as  mi on mi.wAgentCodeIn = s.wAgentCodeIn 
		right join  (Select wAgentCodeIn,wCurDateTime as wCurDateTime_Max,wRefNo, wCurrCode from #sTmpSpecialIOUList group by wAgentCodeIn,wRefno,wCurDateTime, wCurrCode) as  mx 
          on  mx.wAgentCodeIn = s.wAgentCodeIn and mx.wCurDateTime_Max = s.wCurDateTime and mx.wRefNo =s.wRefNo and mx.wCurrCode = s.wCurrCode
		inner join  #sTmpSpecialIouBfList bf on s.wAgentCodeIn = bf.wAgentCodeIn and bf.wCurrCode = s.wCurrCode
--------------------------------------------------------------------------------------------------------------------------
			--select * from #sTmpSpecialIOUList --where wRefNo ='YS000054'
   -- 	    select * from #taSpecialRtnList --where wRefNo ='YS000054'
--------------------------------------------------------------------------------------------------------------------------
	END

--	----- Special Marker
	IF (@sSHRInterfaceOn ='Y') BEGIN
	
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmount, wAgentCodeIn, wTranType, wUpdBy, wType,
			wRemark, wCurrCode, wCustomerRid, wPeriodCodeIn
			FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wRefNo, wRollSource, wAmount, wAgentCodeIn, wTranType, wUpdBy, wType,
			wRemark, wCurrCode, wCustomerRid, wPeriodCodeIn 
			FROM arch.vwSpecialIOUTran AS vsit
		)
		Insert into #MarkerListTran
				( wCompNo, wCageCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wBorrower, wCurDateTime, wRefNo,
					wRollSource, wAmount, wTotSetAmt, wOutstanding, wParentAgent, wTranType, wTranTypeDesc, wRemark,
					wLastSettleDate, wGuarantor, wUsrId, wSort1, wSort2, wSort3, wCurrCode, wRealCustName )			
		SELECT 
				iou.wCompNo, iou.wCageCodeIn, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentCName,isnull(mc.wCustCName,'') as wBorrower, 
				iou.wCurDateTime, iou.wRefNo,iou.wRollSource, iou.wAmount, s.wTotSetAmt,
				wOutstanding = (case 
					when s.wLastSettleDate is null then 
						--(select sum((case when tot.wTranType in ('SO', 'IO', 'CIO','TSO') then 1 else -1 end) * tot.wAmount) from #sTmpSpecialIOUList tot
						--	where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime<=iou.wCurDateTime)
						(select  tot.wPreviousOutAmt from #sTmpSpecialIOUList tot
						where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime =iou.wCurDateTime and tot.wRefNo = iou.wRefNo and tot.wTranType = iou.wTranType)
						
					else
						--(select sum((case when tot.wTranType in ('SO', 'IO', 'CIO','TSO') then 1 else -1 end) * tot.wAmount) from #sTmpSpecialIOUList tot
						--	where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime<=s.wLastSettleDate)
						(select tot.wPreviousOutAmt from #sTmpSpecialIOUList tot
						where (tot.wAgentCodeIn = s.wAgentCodeIn and tot.wCurDateTime = s.wCurDateTime AND tot.wRefNo = s.wRefNo and tot.wTranType = s.wTranType))
					
					
					end ),
				--iou.wAmount - s.wTotSetAmt as wOutstanding,
				--(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode 
				--		else agParent.wAgentCode + '/' + agParent.wCName end) as wParentAgent,
				(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
						else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
				iou.wTranType, 
				(CASE WHEN REPLACE(iou.wTranType, 'R', 'O') = 'CIO' THEN N'公司 U'	 
					  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'IO' THEN N'IOU'
					  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'TSO' THEN N'暫存'
					  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'CWO' THEN N' 客人未取'
					  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'SO' THEN N'股本' ELSE iou.wTranType END) as wTranTypeDesc,
				iou.wRemark,	
				(case when s.wLastSettleDate is not null then s.wLastSettleDate else iou.wCurDateTime end) as wLastSettleDate,	
				usr.wCName as wGuarantor, usr.wUsrId, ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurrCode as wCurrCode, 
				CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName
			FROM
				cteAllSpecialIOUTran iou
				inner join #taSpecialRtnList s on ((s.wAgentCodeIn = iou.wAgentCodeIn and s.wRefNo = iou.wRefNo and s.wCurDateTime = iou.wCurDateTime) )--or iou.wLastSettleDate is null)
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn and ag.wType ='AGENT'
				inner join #sCompList comp on iou.wCompNo = comp.wCompNo 
				--inner join mAgentLevel al on al.wAgentCodeIn = ag.wAgentCodeIn and al.wAgentLevel = ag.wAgentLevel - 1
				--	and al.wEffectYearMth <= SUBSTRING(iou.wPeriodCodeIn,4,6)
				--	and (al.wExpireYearMth='' or al.wExpireYearMth>= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N'))
				Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
				Left join mAgent agParent on agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
				left join mUsr usr on iou.wUpdBy = usr.RowID 
				LEFT JOIN dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
				LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory eicduh ON iou.wRefNo = eicduh.wIOURefNo
				LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
				OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
							WHERE ag.wLineGrp = mclg.wLineGrp
								AND iou.wCompNo = mclg.wCompNo 
								AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg
			WHERE
				iou.wType In ('F','Y')
			AND
				iou.wTranType in ('SO', 'IO', 'CIO','TSO','CWO')
			--AND
			--	s.wLastSettleDate is not null and s.wLastSettleDate between @pFDate and @pTDate 
			AND
				((@pLineGrp = '' AND not exists 
					(select * from #TmpExcludeAgentLst t 
						where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
					OR ag.wLineGrp = @pLineGrp
					 OR ag.wViewGrp = @pLineGrp --20170503  R#30577 加上wLineGrp處理
					)
			AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg.RowID IS NOT NULL)  --2020-05-18 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
			And	(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
			And exists (Select * from #taSpecialRtnList where wAgentCodeIn = iou.wAgentCodeIn and wRefNo = iou.wRefNo and wCurDateTime = iou.wCurDateTime)
			and ag.wType ='AGENT' 
			
		
			AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)
			AND
		        (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
		END


		--- Return Result
		SELECT 
			mc.wCName,
			comp.wTitle AS wCompCName_TT,
			mc2.wCName AS wCageCName,
			cage.wTitle AS wCageCName_TT,
			m.wAgentCode,
			m.wAgentCode_Display ,
			m.wAgentCName ,
			m.wBorrower ,
			m.wCurDateTime ,
			m.wRefNo ,
			m.wRollSource,
			m.wAmount ,
			m.wTotSetAmt ,		
			m.wOutstanding ,
			m.wParentAgent,
			m.wTranType ,
			m.wTranTypeDesc,
			m.wRemark ,
			m.wLastSettleDate ,
			m.wGuarantor,
			m.wUsrId,
			m.wCurrCode,
			m.wRealCustName
		FROM #MarkerListTran m
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = m.wCompNo
		INNER JOIN dbo.mCage mc2
			ON mc2.wCageCodeIn = m.wCageCodeIn
		LEFT JOIN dbo.mLookUpLang comp 
			ON comp.wType = 'TT_COMPANY' AND comp.wCode = m.wCompNo AND comp.wLang = @pLang
		LEFT JOIN dbo.mLookUpLang cage 
			ON cage.wType = 'TT_CAGE' AND cage.wCode = m.wCageCodeIn AND cage.wLang = @pLang
		ORDER BY
    		m.wSort1, 
			m.wSort2,
			m.wSort3,
			m.wRefNo, 
			m.wLastSettleDate

	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#taRtnList') IS NOT NULL
		DROP TABLE #taRtnList
	IF OBJECT_ID('tempdb..#taSpecialRtnList') IS NOT NULL
		DROP TABLE #taSpecialRtnList
	IF OBJECT_ID('tempdb..#sTmpIOUList') IS NOT NULL
		DROP TABLE #sTmpIOUList
	IF OBJECT_ID('tempdb..#sTmpSpecialIOUList') IS NOT NULL
		DROP TABLE #sTmpSpecialIOUList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sTmpIouBfList') IS NOT NULL
		DROP TABLE #sTmpIouBfList
	IF OBJECT_ID('tempdb..#sTmpSpecialIouBfList') IS NOT NULL
		DROP TABLE #sTmpSpecialIouBfList
	IF OBJECT_ID('tempdb..#MarkerListTran') IS NOT NULL
		DROP TABLE #MarkerListTran
	IF OBJECT_ID('tempdb..#sCompanyLineGrp') is not null
	    DROP TABLE #sCompanyLineGrp;

	EXEC sp_xml_removedocument @sDocHandle
END







GO
