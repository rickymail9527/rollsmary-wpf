SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸歸還類別表
*/
CREATE PROCEDURE [test].[GetRptMarkerReturnTypeLst]
(
	/*
		exec spq.GetRptMarkerReturnTypeLst '', 'N', '10,40,50,90,27,16,86,19,21,24,29,22,60,70,18,61,15,23,25,26,80,28,85,62,95', '2015-09-14 00:00:00', '2015-11-15 00:00:00', '', '', 'N', '', '', 'Y', '2015-11-15 00:00:00',''

		exec spqGetMarkerReturnTypeList '', 'N', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '08/01/2012', '09/28/2012', '', '', 'Y', '', ''
		exec spqGetMarkerReturnTypeList '1000010180', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '08/01/2012', '09/28/2012', '', '', 'Y', '', ''
		exec spqGetMarkerReturnTypeList '1000048649', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '01/01/2015', '02/28/2015', '', '', 'Y', '', ''
	*/
	@pAgentCodeIn varchar(14) = null,
	@pShowSubLevel      AS			varchar(1) = null,		-- Y = 下線 / N = 單一
    @pCompNo			AS			VARCHAR(200) = NULL,
	@pFDate				as			datetime = null,		-- 還款日期 (from)
	@pTDate				as			datetime = null,		-- 還款日期 (to)
	@pRefNo varchar(15) = NULL,
	@pReturnType	    as			varchar(10),			-- 歸還類 ('' = 全部, R= 存M還M, M= M還M, C= 現碼還M, W= 贏錢回舊M, S= 佣金回M )
	@pUseCurDateTimeFilter	AS VARCHAR(1) = 'Y',	-- use account date (Y - wDate, N - wCurDateTime)
	@pLineGrp nvarchar(10),
	@pType			AS VARCHAR(5), -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
	@pMarkerType    AS varchar(1) = 'N', --N Normal, F 海外, Y 營運
	@pCutOffDate		AS  DATETIME = NULL,
	@pRollSource AS Varchar(10)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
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

	Create table #MarkerReturnTypeList (		
		wCompNo int,
		wCompanyName nvarchar(30),
		wAgentCode nvarchar(18),
		wAgentCode_Display nvarchar(40),
		wAgentCode_Old nvarchar(40),
		wAgentCodeIn varchar(14),
		wAgentName nvarchar(40),
		wBorrower nvarchar(100),
		wRefNo varchar(15),
		wRollSource VARCHAR(15),
		wIOUDate datetime,
		wTranType varchar(5),
		wTranTypeName nvarchar(20),
		wIOUAmount NUMERIC(18,4),
		wIOUAmountHKD NUMERIC(18,4),
		wRtnAmt NUMERIC(18,4),
		wRtnAmtHKD NUMERIC(18,4),
		wDeposit_toM NUMERIC(18,4),
		wReturnM_toM NUMERIC(18,4),
		wCashChip_toM NUMERIC(18,4),
		wWinCash_toM NUMERIC(18,4),
		wComm_toM NUMERIC(18,4),
		wRtnDate datetime,
		wUpdBy bigint,
		wUpdByName nvarchar(30),
		wCurrCode varchar(3) NULL DEFAULT '',
		wPassDays int,
		wCreditDay int,
		wOverDueDays int,
		wRtnDays		int default(0),
		wRefTable		varchar(1),
		wRID			bigint,
		wNoOfOverDue	int default(0)
	);
	Create table #sRtnNoOfOverDueList
	(		
		wRefTable		varchar(1), 		
		wRtnRID			bigint,
		wRefNo			varchar(15), 	
		wCreditDay		int,
		wRtnDate		datetime,
		wRtnDays		int,
		wIsLateRtn		int default(0),
		wNoOfOverDue	int default(0)
	);
	/*
	 -- for dbml edmx
	Declare  @MarkerReturnTypeList table (		
		wCompNo int,
		wCompanyName nvarchar(30),
		wAgentCode nvarchar(18),
		wAgentCode_Display nvarchar(40),
		wAgentCode_Old nvarchar(40),
		wAgentCodeIn varchar(14),
		wAgentName nvarchar(40),
		wBorrower nvarchar(100),
		wRefNo varchar(15),
		wRollSource varchar(8),
		wIOUDate datetime,
		wTranType varchar(5),
		wTranTypeName nvarchar(20),
		wIOUAmount NUMERIC(18,4),
		wIOUAmountHKD NUMERIC(18,4),
		wRtnAmt NUMERIC(18,4),
		wRtnAmtHKD NUMERIC(18,4),
		wDeposit_toM NUMERIC(18,4),
		wReturnM_toM NUMERIC(18,4),
		wCashChip_toM NUMERIC(18,4),
		wWinCash_toM NUMERIC(18,4),
		wComm_toM NUMERIC(18,4),
		wRtnDate datetime,
		wUpdBy bigint,
		wUpdByName nvarchar(30),
		wCurrCode varchar(3) NULL DEFAULT '',
		wPassDays int,
		wCreditDay int,
		wOverDueDays int,
		wRtnDays int,
		wNoOfOverDue	int default(0)
	)
	SELECT * FROM @MarkerReturnTypeList; return;
	*/
	---SHR Mode-------------------------------------------------------------------------------------------------	
    Declare @sAgentCount int, @sEndDateTime as datetime
	declare @sYearMth varchar(6), @sDefaultMainCompNo int	
	Declare @sSHRInterfaceOn VARCHAR(1)='N'
	Declare @sCurrentDate Datetime
	Set @sCurrentDate = (CASE WHEN @pCutOffDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pCutOffDate END)
			
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN 
		SET @sSHRInterfaceOn='Y'
	END
	---------------
	--
	INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
		SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
    --
    Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null  	
	---------------------------------------------------------------------------------------------------	
    -- Get AgentLevel List
    declare @sCompShiftDate datetime
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)	
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, GETDATE()) between wStartDate And wEndDate 
	if (@sYearMth is null) begin
		SET @sCompShiftDate = (Select max(wDate) from eCompShift where wcompno =@sDefaultMainCompNo and wComplete=0)
		Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, @sCompShiftDate) between wStartDate And wEndDate 		
	end
	----
	if (@pAgentCodeIn = '') begin
		Insert #sTmpLevelList 
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 From mAgentLevel vs
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))And
					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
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
		---------------------------------------------
	end  
	select * from #sTmpLevelList   
	---------------------------------------------------------------------------------------------------	
	--- Normal Marker
	if( @pMarkerType = 'N') BEGIN
	Insert into #MarkerReturnTypeList (wCompNo,	wCompanyName, wAgentCode, wAgentCode_Display, wAgentCode_Old, wAgentCodeIn, wAgentName,	wBorrower, wRefNo, wRollSource, wIOUDate,
										wTranType, wTranTypeName, wIOUAmount, wIOUAmountHKD, wRtnAmt, wRtnAmtHKD, wDeposit_toM, wReturnM_toM, wCashChip_toM, wWinCash_toM, wComm_toM,
										wRtnDate, wUpdBy, wUpdByName, wCurrCode, wPassDays, wCreditDay,	wOverDueDays, wRtnDays, wRefTable, wRID, wNoOfOverDue)
	select rtn.wCompNo, comp.wCName as wCompanyName, ag.wAgentCode, ag.wAgentCode_Display, ag.wAgentCode_Old, rtn.wAgentCodeIn, ag.wCName as wAgentName, isnull(mc.wCustCName,'') as wBorrower, 
			rtn.wRefNo,rtn.wRollSource, iou.wCurDateTime as wIOUDate, iou.wTranType, 
			(case iou.wTranType 
				when 'IO' then N'IOU'
				when 'SO' then N'股本'
				when 'CIO' then N'公司IOU'
				else iou.wTranType 
				end) as wTranTypeName,
			iou.wAmount as wIOUAmount, 
			iou.wAmountHKD as wIOUAmountHKD,
			rtn.wAmount as wRtnAmt,
			rtn.wAmountHKD as wRtnAmtHKD,
			(case when rtn.wReturnType='R' then 1 else 0 end) * rtn.wAmount as wDeposit_toM,
			(case when rtn.wReturnType='M' then 1 else 0 end) * rtn.wAmount as wReturnM_toM,
			(case when rtn.wReturnType='C' then 1 else 0 end) * rtn.wAmount as wCashChip_toM,
			(case when rtn.wReturnType='W' then 1 else 0 end) * rtn.wAmount as wWinCash_toM,
			(case when rtn.wReturnType='S' then 1 else 0 end) * rtn.wAmount as wComm_toM,
			rtn.wCurDateTime as wRtnDate, rtn.wUpdBy, usr.wCName as wUpdByName,
			rtn.wCurrCode,
			datediff(day, CONVERT(date, ISNULL(rtn.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
			rtn.wCreditDay,
			--(datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) as wOverDueDays
			(datediff(day, CONVERT(date, ISNULL(rtn.wCheckOutDateTime, rtn.wCurDateTime)), @pCutOffDate)) + 1-rtn.wCreditDay as wOverDueDays,
			datediff(day, iou.wCurDateTime, rtn.wCurDateTime) + 1 as wRtnDays,
			'N' as wRefTable, 
			rtn.RowID as wRID, 
			0 as wNoOfOverDue 
		from eIOUTran rtn 
			inner join eIOUTran iou on rtn.wRefNo = iou.wRefNo and iou.wTranType in ('SO','IO','CIO')
			inner join #sTmpLevelList v on v.wAgentCodeIn=rtn.wAgentCodeIn
			inner join mAgent ag on rtn.wAgentCodeIn = ag.wAgentCodeIn 			
			inner join mCompany comp on comp.wCompNo=rtn.wCompNo 
			left join mUsr usr on usr.RowID = rtn.wUpdBy 
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
			LEFT JOIN mCustomer mc on rtn.wCustomerRid=mc.RowID
			Left Join #TmpExcludeAgentLst at on at.rAgentCodeIn = rtn.wAgentCodeIn and at.rCompNo = rtn.wCompNo
		where 
			rtn.wTranType in ('SR', 'IR', 'CIR')
		AND
			rtn.wCurDateTime between @pFDate and @pTDate
			--Convert(date, (CASE WHEN @pUseCurDateTimeFilter='Y' THEN iou.wCurDateTime ELSE rtn.wDate END)) between Convert(date, @pFDate) and Convert(date, @pTDate  )
		AND
			(@pCompNo = '' OR rtn.wCompNo In (Select wCompNo From @sCompList))
		AND
    		(@pRefNo = '' OR rtn.wRefNo = @pRefNo)
		AND 
			(@pReturnType='' OR @pReturnType = rtn.wReturnType )
		AND
			((@pLineGrp = '' AND at.rAgentCodeIn is null) OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
		And	(iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		And 
			(@pType = '' Or iou.wIOUType = @pType)
		
		AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)
	END

	select * from #MarkerReturnTypeList
	--- Special Marker
	IF (@sSHRInterfaceOn = 'Y' OR @pMarkerType != 'N') BEGIN
		Insert into #MarkerReturnTypeList (wCompNo,	wCompanyName, wAgentCode, wAgentCode_Display, wAgentCode_Old, wAgentCodeIn, wAgentName,	wBorrower, wRefNo, wRollSource, wIOUDate,
											wTranType, wTranTypeName, wIOUAmount, wIOUAmountHKD, wRtnAmt, wRtnAmtHKD, wDeposit_toM, wReturnM_toM, wCashChip_toM, wWinCash_toM, wComm_toM,
											wRtnDate, wUpdBy, wUpdByName, wCurrCode, wPassDays, wCreditDay,	wOverDueDays, wRtnDays, wRefTable, wRID, wNoOfOverDue)
		select rtn.wCompNo, comp.wCName as wCompanyName, ag.wAgentCode, ag.wAgentCode_Display, ag.wAgentCode_Old, rtn.wAgentCodeIn, ag.wCName as wAgentName, isnull(mc.wCustCName,'') as wBorrower, 
				rtn.wRefNo,rtn.wRollSource, iou.wCurDateTime as wIOUDate, iou.wTranType, 
				(case iou.wTranType 
					when 'IO' then N'IOU'
					when 'SO' then N'股本'
					when 'CIO' then N'公司IOU'
					when 'TSO' then N'暫存'
					when 'CWO' then N'客人未取'
					else iou.wTranType 
					end) as wTranTypeName,
				iou.wAmount as wIOUAmount, 
				iou.wAmountHKD as wIOUAmountHKD,
				rtn.wAmount as wRtnAmt,
				rtn.wAmountHKD as wRtnAmtHKD,
				(case when rtn.wReturnType='R' then 1 else 0 end) * rtn.wAmountHKD as wDeposit_toM,
				(case when rtn.wReturnType='M' then 1 else 0 end) * rtn.wAmountHKD as wReturnM_toM,
				(case when rtn.wReturnType='C' then 1 else 0 end) * rtn.wAmountHKD as wCashChip_toM,
				(case when rtn.wReturnType='W' then 1 else 0 end) * rtn.wAmountHKD as wWinCash_toM,
				(case when rtn.wReturnType='S' then 1 else 0 end) * rtn.wAmountHKD as wComm_toM,
				rtn.wCurDateTime as wRtnDate, rtn.wUpdBy, usr.wCName as wUpdByName,
				rtn.wCurrCode,
				datediff(day, CONVERT(date, ISNULL(rtn.wCheckOutDateTime, iou.wCurDateTime)), @sCurrentDate) + 1 as wPassDays, 
				rtn.wCreditDay,
				--(datediff(day, iou.wdate, getdate())+1-iou.wCreditDay) as wOverDueDays
				(datediff(day, CONVERT(date, ISNULL(rtn.wCheckOutDateTime, rtn.wCurDateTime)), @pCutOffDate)) + 1-rtn.wCreditDay as wOverDueDays,
				datediff(day, iou.wCurDateTime, rtn.wCurDateTime) + 1 as wRtnDays,
				'S' as wRefTable, 
				rtn.RowID as wRID, 
				0 as wNoOfOverDue 							
			from eSpecialIOUTran rtn 
				inner join eSpecialIOUTran iou on rtn.wType = iou.wType And rtn.wRefNo = iou.wRefNo and iou.wTranType in ('SO','IO','CIO','TSO','CWO')
				inner join #sTmpLevelList v on v.wAgentCodeIn=rtn.wAgentCodeIn
				inner join mAgent ag on rtn.wAgentCodeIn = ag.wAgentCodeIn 			
				inner join mCompany comp on comp.wCompNo=rtn.wCompNo 
				left join mUsr usr on usr.RowID = rtn.wUpdBy 
				Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
				LEFT JOIN mCustomer mc on rtn.wCustomerRid=mc.RowID
				Left Join #TmpExcludeAgentLst at on at.rAgentCodeIn = rtn.wAgentCodeIn and at.rCompNo = rtn.wCompNo
			where 
				((rtn.wType In ('F','Y') AND @pMarkerType = 'N') OR @pMarkerType = rtn.wType)
			And
				rtn.wTranType in ('SR', 'IR', 'CIR','TSR','CWR')
			AND
				rtn.wCurDateTime between @pFDate and @pTDate
				--Convert(date, (CASE WHEN @pUseCurDateTimeFilter='Y' THEN iou.wCurDateTime ELSE rtn.wDate END)) between Convert(date, @pFDate) and Convert(date, @pTDate  )
			AND
				(@pCompNo = '' OR rtn.wCompNo In (Select wCompNo From @sCompList))
			AND
    			(@pRefNo = '' OR rtn.wRefNo = @pRefNo)
			AND 
				(@pReturnType='' OR @pReturnType = rtn.wReturnType )
			AND
				((@pLineGrp = '' AND at.rAgentCodeIn is null) OR ag.wLineGrp = @pLineGrp)
			And	(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)	
					
		
		AND 
				(@pRollSource = '' OR iou.wRollSource = @pRollSource)	
	END

	--- 借貸單過期次數: 借貸單還款日數>限期, 計 +1 次過 期
	insert into #sRtnNoOfOverDueList (wRefTable, wRtnRID, wRefNo, wCreditDay, wRtnDate,	wRtnDays)
		select
			lst.wRefTable, 		
			rtn.RowID as wRtnRID,
			rtn.wRefNo, 	
			rtn.wCreditDay,
			rtn.wCurDateTime,
			datediff(day, iou.wCurDateTime, rtn.wCurDateTime) + 1 as wRtnDays
		from 
			dbo.eIOUTran rtn with (nolock)		
		inner join 
			dbo.eIOUTran iou with (nolock) on iou.wRefNo =rtn.wRefNo  and iou.wTranType in ('SO','IO','CIO')
		inner join 
			#MarkerReturnTypeList lst on lst.wRefNo=rtn.wRefNo and lst.wRefTable='N'
		where 
			rtn.wTranType in ('SR', 'IR', 'CIR')
		union all
		select
			lst.wRefTable, 		
			rtn.RowID as wRtnRID,
			rtn.wRefNo, 	
			rtn.wCreditDay,
			rtn.wCurDateTime,
			datediff(day, iou.wCurDateTime, rtn.wCurDateTime) + 1 as wRtnDays
		from 
			dbo.eSpecialIOUTran rtn with (nolock)		
		inner join 
			dbo.eSpecialIOUTran iou with (nolock) on iou.wRefNo =rtn.wRefNo  and iou.wTranType in ('SO','IO','CIO','TSO','CWO')
		inner join 
			#MarkerReturnTypeList lst on lst.wRefNo=rtn.wRefNo and lst.wRefTable='S'
		where 
			rtn.wTranType in ('SR', 'IR', 'CIR','TSR','CWR')

	
	update t set 
		t.wIsLateRtn=1
	from 
		#sRtnNoOfOverDueList t
	where 
		wRtnDays>wCreditDay

	;with cteTran as (		
		SELECT 
			t.wRefTable,
			t.wRtnRID,
			ROW_NUMBER() OVER (PARTITION BY wRefTable, wRefNo ORDER BY wRefTable, wRefNo, wRtnDate) as wNoOfOverDue
		from 
			#sRtnNoOfOverDueList t
		where 
			t.wIsLateRtn =1

	)
	update t set 
		t.wNoOfOverDue=c.wNoOfOverDue
	from 
		#MarkerReturnTypeList t
	inner join 
		cteTran c on c.wRefTable=t.wRefTable and c.wRtnRID=t.wRID
	----------------------------------------------------------------------------------------------

	--- return Result
	Select 
		wCompNo, wCompanyName, wAgentCode, wAgentCode_Display, wAgentCode_Old, wAgentCodeIn, wAgentName,	wBorrower, wRefNo, wRollSource, wIOUDate,
		wTranType, wTranTypeName, wIOUAmount, wIOUAmountHKD, wRtnAmt, wRtnAmtHKD, wDeposit_toM, wReturnM_toM, wCashChip_toM, wWinCash_toM, wComm_toM,
		wRtnDate, wUpdBy, wUpdByName, wCurrCode, wPassDays, wCreditDay,	wOverDueDays, wRtnDays, wNoOfOverDue
	from 
		#MarkerReturnTypeList

	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#MarkerReturnTypeList') IS NOT NULL
		DROP TABLE #MarkerReturnTypeList
	IF OBJECT_ID('tempdb..#sRtnNoOfOverDueList') IS NOT NULL
		DROP TABLE #sRtnNoOfOverDueList		
END



GO
