SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸還款列表
*/
CREATE PROCEDURE [test].[spqGetMarkerListTran2_Test]
(
	/*  exec spqGetMarkerListTran2 '', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', '03/01/2014', '03/30/2014', '', '',''
	    exec test.spqGetMarkerListTran2_test '', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', '03/01/2014', '03/30/2014', '', '',''
		
		Remark : sunCity doesnt' show the record with wTotSetAMt is zero
				 outbound line show the record with  wTotSetAMt is zero because staff need the record to calculate the marker penalty interest
	*/
	@pAgentCodeIn	    as			varchar(18) = null,
	@pShowSubLevel      AS			nvarchar(1) = null,  -- Y = 下線 / N = 單一
    @pCompNo			AS			NVARCHAR(200) = NULL,
	@pFDate				as			datetime = null,
	@pTDate				as			datetime = null,
	@pRefNo				AS			NVARCHAR(15) = NULL,
	@pLineGrp NVARCHAR(10),
	@pType				AS NVARCHAR(5) -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
)
AS
BEGIN
	SET NOCOUNT ON
	create table #sCompList
    (
        wCompNo int primary key,
        wCName	NVARCHAR(30)
    );
   	create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn	NVARCHAR(20)
	) 

	create table #taRtnList(
		wAgentCodeIn	nvarchar(20),
		wTranType       nvarchar(5) ,
		wRefNo			nvarchar(15),
		wCurDateTime	dateTime,
		wLastSettleDate datetime,
		wTotSetAmt		NUMERIC(18,4) )
	
	create table #taSpecialRtnList(
		wAgentCodeIn	nvarchar(20),
		wTranType       nvarchar(5) ,
		wRefNo			nvarchar(15),
		wCurDateTime	dateTime,
		wLastSettleDate datetime,
		wTotSetAmt		NUMERIC(18,4) )
		
    Create table #sTmpIOUList (		
		wAgentCodeIn varchar(18),
		wCurDateTime datetime,
		wTranType nvarchar(5),
		wAmount NUMERIC(18,4),
		wPreviousOutAmt NUMERIC(18,4),
		wRefNo		nvarchar(15),
		wCurDateTime_Min datetime,
		wCurDateTime_Max datetime
	);
	 Create table #sTmpIOUList_OS (		
		wAgentCodeIn varchar(18),
		wAmount NUMERIC(18,4)		
	);

	Create table #sTmpSpecialIOUList (		
		wAgentCodeIn varchar(18),
		wCurDateTime datetime,
		wTranType nvarchar(5),
		wAmount NUMERIC(18,4),
		wPreviousOutAmt NUMERIC(18,4),
		wRefNo		nvarchar(15)
	);
    
    Create table #sTmpLevelList (		
		wAgentCodeIn varchar(18),
		wLvlAgentCodeIn varchar(18),
		wLevel int
	);

	Create table #sTmpIouBfList(
		wAgentCodeIn varchar(18),
		wCurDateTime dateTime,
		wPreviousOutAmt NUMERIC(18,4)
	);

	Create table #sTmpSpecialIouBfList(
		wAgentCodeIn varchar(18),
		wCurDateTime dateTime,
		wPreviousOutAmt NUMERIC(18,4),
		wPreviousOutAmt_S NUMERIC(18,4),
		wTotal NUMERIC(18,4)
	);

	Create table #MarkerListTran(
		wCName nvarchar(30),
		wAgentCode nvarchar(18),
		wAgentCode_Display nvarchar(40),
		wAgentCName nvarchar(40),
		wBorrower nvarchar(100),
		wCurDateTime datetime,
		wRefNo nvarchar(15),
		wAmount NUMERIC(18,4),
		wTotSetAmt NUMERIC(18,4),		
		wOutstanding NUMERIC(18,4),
		wParentAgent nvarchar(51),
		wTranType nvarchar(5),
		wTranTypeDesc nvarchar(50),
		wRemark nvarchar(500),
		wLastSettleDate datetime,
		wGuarantor nvarchar(30),
		wSort1 nvarchar(30),
		wSort2 nvarchar(30),
		wSort3 nvarchar(30)
	);
	----Declare  @MarkerListTran table(
	----	wCName nvarchar(30),
	----	wAgentCode nvarchar(18),
	----	wAgentCode_Display nvarchar(40),
	----	wAgentCName nvarchar(40),
	----	wBorrower nvarchar(100),
	----	wCurDateTime datetime,
	----	wRefNo nvarchar(15),
	----	wAmount NUMERIC(18,4),
	----	wTotSetAmt NUMERIC(18,4),		
	----	wOutstanding NUMERIC(18,4),
	----	wParentAgent nvarchar(51),
	----	wTranType nvarchar(5),
	----	wTranTypeDesc nvarchar(50),
	----	wRemark nvarchar(500),
	----	wLastSettleDate datetime,
	----	wGuarantor nvarchar(30),
	----	wSort1 nvarchar(30),
	----	wSort2 nvarchar(30),
	----	wSort3 nvarchar(30)
	----)

	--Select 'Start:' + convert(nvarchar(30), getdate(), 113)
    ---------------------------------------------------------------------------------------------------	
	Declare @iouBF NUMERIC(18,4)
	Declare @speicalIouBF NUMERIC(18,4)
    Declare @sAgentCount int, @sEndDateTime as datetime
	declare @sYearMth nvarchar(6), @sDefaultMainCompNo int
	 -- SHR_MODE ---------------------------------------------------------------- 
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N' 
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END    
    ----------------------------------------------------------------------------
	----
	INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
		SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
    ----
    if (@pCompNo != '') BEGIN
		Insert into #sCompList Select item, '' from dbo.fnSplit(@pCompNo, ',');
		Delete from #sCompList Where wCompNo is null  
		Update #sCompList Set wCName=c.wCName From #sCompList tc Left Join mCompany c on c.wCompNo=tc.wCompNo
    END
    ELSE BEGIN
		Insert into #sCompList Select wCompNo, wCName from mCompany Where wStatus ='A';
    END    
	---------------------------------------------------------------------------------------------------	
    -- Get AgentLevel List
    declare @sCompShiftDate datetime
	Declare @sLocationGrp nvarchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From #sCompList))
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And CONVERT(date, GETDATE()) between wStartDate And wEndDate     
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
	------------------------------------------
	end
	---------------------------------------------------------------------------------------------------
	-- found those iou made payment within the selected period

	--Select 'P1:' + convert(nvarchar(30), getdate(), 113)
	insert into #taRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt )
		select iou.wAgentCodeIn, iou.wRefNo,iou.wTranType,iou.wCurDateTime, iou.wCurDateTime as wLastSettleDate, isnull(iou.wAmount,0)
			from eIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join #sCompList c on c.wCompNo = iou.wCompNo
			where wTranType in ('SR', 'IR', 'CIR')
			AND
				convert(date, iou.wCurDateTime) between @pFDate and @pTDate 
			AND
    			(@pRefNo = '' OR iou.wRefNo = @pRefNo) 
			And 
				(@pType ='' Or iou.wIOUType = @pType)   
			--AND
   -- 			(@pAgentCodeIn = '' or
			--	(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
			--	(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN 
			--		(SELECT l.wAgentCodeIn FROM mAgentLevel l
			--			WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
			--			And l.wEffectYearMth <= SUBSTRING(iou.wPeriodCodeIn,4,6) 
			--			And (l.wExpireYearMth='' or l.wExpireYearMth>=  SUBSTRING(iou.wPeriodCodeIn,4,6)) )))
   --Select 'P2:' + convert(nvarchar(30), getdate(), 113)
   -----------------------------------------------------------------------------------------------------------------------
   --select * from #taRtnList order by wRefNo
   ------------------------------------------------------------------------------------------------------------------------
	-- found those unsettled iou but not paid within the selected period
	--found those O record is not ever settled or find those O record is settled totally or partly during the selected period
	;with OsIOU as (
		select iou.* -- iou.wAgentCodeIn, iou.wRefNo
			from eIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join #sCompList c on c.wCompNo = iou.wCompNo
			where iou.wTranType in ('SO', 'IO', 'CIO')
			and
		 		--(iou.wStatus = 'O' AND ( convert(date, iou.wLastSettleDate) is null or (convert(date, iou.wLastSettleDate) between @pFDate and  @pTDate))) 
				   ((iou.wStatus in ('O') AND  (convert(date, iou.wCurDateTime) between @pFDate and  @pTDate) AND convert(date, iou.wLastSettleDate) is null ) OR 
				   (iou.wStatus in ('O','C') AND (convert(date, iou.wLastSettleDate) between @pFDate and  @pTDate)))
			AND
    			(@pRefNo = '' OR iou.wRefNo = @pRefNo) 
			And 
				(@pType ='' Or iou.wIOUType = @pType)   	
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
	insert into #taRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt )	
		select os.wAgentCodeIn, os.wRefNo,os.wTranType, os.wCurDateTime,
				(CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN null ELSE rtn.wCurDateTime END ) as wLastSettleDate, 
				(CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN 0 ELSE isnull(rtn.wAmount,0) END )  as wTotSetAmt
			from OsIOU os
				left join (
					select a.wAgentCodeIn, a.wRefNo, a.wCurDateTime, a.wAmount  
					from eIOUTran a 
					where wCurDateTime = (
						select max(b.wCurDateTime)
						from eIOUTran b
						where b.wTranType in ('SR', 'IR', 'CIR') and convert(date, b.wCurDateTime) <= @pTDate 
						--where b.wTranType in ('SR', 'IR', 'CIR') and convert(date, b.wCurDateTime) between @pFDate and @pTDate
						and b.wAgentCodeIn = a.wAgentCodeIn
						and b.wRefNo = a.wRefNo 
						And (@pType ='' Or b.wIOUType = @pType)) 
					) as rtn on os.wAgentCodeIn = rtn.wAgentCodeIn and os.wRefNo=rtn.wRefNo 
			WHERE 
			     (os.wStatus in ('O','C') AND ( convert(date, os.wLastSettleDate) is null or (convert(date, os.wLastSettleDate) between @pFDate and  @pTDate))) 
	--Select 'P3:' + convert(nvarchar(30), getdate(), 113)
------------------------------------------------------------------------------------------------------------------------
	--select * from #taRtnList order by wAgentCodeIn,wRefNo,wCurDateTime --all the O record which has ever been settled fully or partly or is not settled
------------------------------------------------------------------------------------------------------------------------

	-- Special Marker
	IF (@sSHRInterfaceOn ='Y') BEGIN
		insert into #taSpecialRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt )
			select iou.wAgentCodeIn, iou.wRefNo,iou.wTranType,iou.wCurDateTime, iou.wCurDateTime as wLastSettleDate, isnull(iou.wAmountHKD,0)
				from eSpecialIOUTran iou
					inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
					inner join #sCompList c on c.wCompNo = iou.wCompNo
				where wType In ('F','Y')
				AND
					wTranType in ('SR', 'IR', 'CIR','TSR','CWR')
				AND
					convert(date, iou.wCurDateTime) between @pFDate and @pTDate 
				AND
    				(@pRefNo = '' OR iou.wRefNo = @pRefNo) 
		----
		;with OsSpecialIOU as (
			select iou.* -- iou.wAgentCodeIn, iou.wRefNo
				from eSpecialIOUTran iou
					inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
					inner join #sCompList c on c.wCompNo = iou.wCompNo
				where iou.wType In ('F','Y')
				AND
					iou.wTranType in ('SO', 'IO', 'CIO','TSO','CWO')
				--and
		 	--		(iou.wStatus = 'O' and convert(date, iou.wLastSettleDate) <= @pTDate)
				and
		 			--(iou.wStatus = 'O' AND ( convert(date, iou.wLastSettleDate) is null or (convert(date, iou.wLastSettleDate) between @pFDate and  @pTDate))) 
					  ((iou.wStatus in ('O') AND  (convert(date, iou.wCurDateTime) between @pFDate and  @pTDate) AND convert(date, iou.wLastSettleDate) is null ) OR 
				   (iou.wStatus in ('O','C') AND (convert(date, iou.wLastSettleDate) between @pFDate and  @pTDate)))
				AND
    				(@pRefNo = '' OR iou.wRefNo = @pRefNo)  
		  	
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
		insert into #taSpecialRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt )	
			select os.wAgentCodeIn, os.wRefNo,os.wTranType,os.wCurDateTime, 
					--os.wCurDateTime,rtn.wCurDateTime as wLastSettleDate, --remark on 20131121
					--isnull(rtn.wAmount,0) as wTotSetAmt --remark on 20131121
					(CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN null ELSE rtn.wCurDateTime END ) as wLastSettleDate, 
				    (CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN 0 ELSE isnull(rtn.wAmountHKD,0) END )  as wTotSetAmt
				from OSSpecialIOU os
					left join (
						select a.wAgentCodeIn, a.wRefNo, a.wCurDateTime, a.wAmountHKD  
						from eSpecialIOUTran a 
						where wCurDateTime = (
							select max(b.wCurDateTime)
							from eSpecialIOUTran b
							where b.wTranType in ('SR', 'IR', 'CIR') and convert(date, b.wCurDateTime) <= @pTDate 
							--where b.wTranType in ('SR', 'IR', 'CIR') and convert(date, b.wCurDateTime) between @pFDate and @pTDate 
							and b.wAgentCodeIn = a.wAgentCodeIn
							and b.wRefNo = a.wRefNo ) 
						) as rtn on os.wAgentCodeIn = rtn.wAgentCodeIn and os.wRefNo=rtn.wRefNo
			   WHERE 
			     (os.wStatus in ('O','C') AND ( convert(date, os.wLastSettleDate) is null or (convert(date, os.wLastSettleDate) between @pFDate and  @pTDate)))  	
	END
	--Select 'P4:' + convert(nvarchar(30), getdate(), 113)
--------------------------------------------------------------------------------------------------------------------------
--	--select * from #taSpecialRtnList order by wAgentCodeIn,wRefNo,wCurDateTime --all the O record which has ever been settled fully or partly or is not settled
--------------------------------------------------------------------------------------------------------------------------
	-- get iou which relate base on taRtnList
	--- Normal Marker
	insert into #sTmpIOUList (wAgentCodeIn , wCurDateTime , wTranType, wAmount, wPreviousOutAmt, wRefNo)	
		Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmount,0,r.wRefNo   from eIOUTran e
			inner join #taRtnList r on r.wAgentCodeIn=e.wAgentCodeIn And r.wRefNo=e.wRefNo 
			    -- where ((convert(date,r.wCurDateTime) between @pFDate and @pTDate) or (convert(date,r.wLastSettleDate) between @pFDate and @pTDate)) 
				 where ((convert(date,e.wLastSettleDate) between @pFDate and @pTDate and right(e.wTranType,1) = 'O') 
				    OR  (convert(date,e.wCurDateTime) between @pFDate and @pTDate and right(e.wTranType,1) = 'R') 
					OR  (convert(date,e.wCurDateTime) between @pFDate and @pTDate and right(e.wTranType,1) = 'O')) 
			  order by e.wCurDateTime
	
	--Select 'P5:' + convert(nvarchar(30), getdate(), 113)
	--Special Marker
	IF (@sSHRInterfaceOn ='Y') BEGIN
		insert into #sTmpSpecialIOUList
			--Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmount,0,r.wRefNo from eSpecialIOUTran e
			--	inner join #taSpecialRtnList r on r.wAgentCodeIn=e.wAgentCodeIn And r.wRefNo=e.wRefNo
			--Where e.wType In ('F','Y') order by e.wCurDateTime
			Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmountHKD as wAmount,0,r.wRefNo from eSpecialIOUTran e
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
	  select distinct e.wAgentCodeIn, min(e.wCurDateTime), 0 from #sTmpIOUList e group by e.wAgentCodeIn  order by e.wAgentCodein
--------------------------------------------------------------------------------------------------------------------	
	--select * from #sTmpIouBfList order by wAgentCodeIn -- to get the agentCodeIn with min wCurDAteTime from #sTmpIOUList
--------------------------------------------------------------------------------------------------------------------	
	
	-- Select 'P5.5:' + convert(nvarchar(30), getdate(), 113)
	---------------------------------------------------------------------------------------------------------------
	  --to calculate the bf for the each agent in the #sTmpIouBfList(eIOUTran)
  --  update s set s.wPreviousOutAmt = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * e.wAmount),0) from eIOUTran e
		--							 where (convert(datetime,e.wCurDateTime) < convert(datetime,s.wCurDateTime)) and e.wAgentCodeIn = s.wAgentCodeIn
		--							 group by e.wAgentCodeIn)
		--from #sTmpIouBfList s 
	update s set s.wPreviousOutAmt = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * e.wAmount),0) from eIOUTran e
									 where e.wCurDateTime < s.wCurDateTime and e.wAgentCodeIn = s.wAgentCodeIn
									 group by e.wAgentCodeIn)
		from #sTmpIouBfList s 
	--Select 'P5.6:' + convert(nvarchar(30), getdate(), 113)
	update #sTmpIouBfList set wPreviousOutAmt =isnull(wPreviousOutAmt,0) 

	/*
	update t set t.wCurDateTime_Min = mi.wCurDateTime_Min,
	  		     t.wCurDateTime_Max = mx.wCurDateTime_Max				 
	from #sTmpIOUList t 
	left join (Select wAgentCodeIn, min(wCurDateTime) as wCurDateTime_Min from #sTmpIOUList group by wAgentCodeIn) as mi on mi.wAgentCodeIn = t.wAgentCodeIn 
    right join (Select wAgentCodeIn, wCurDateTime as wCurDateTime_Max, wRefNo from #sTmpIOUList group by wAgentCodeIn,wRefno,wCurDateTime) as  mx 
          on  mx.wAgentCodeIn = t.wAgentCodeIn and mx.wCurDateTime_Max = t.wCurDateTime and mx.wRefNo =t.wRefNo
	
	--Select 'P5.61:' + convert(nvarchar(30), getdate(), 113)
	Insert into #sTmpIOUList_OS (wAgentCodeIn, wAmount)
		select e.wAgentCodeIn, sum((case when e.wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * e.wAmount) 
		from eIOUTran e
		inner join #sTmpIOUList t on t.wAgentCodeIn =e.wAgentCodeIn  and e.wCurDateTime between t.wCurDateTime_Min and t.wCurDateTime_Max 
		where e.wAgentCodeIn  in (Select wAgentCodeIn from #sTmpIOUList) --and e.wCurDateTime between @pFDate and @pTDate+'23:59:59.997' 		
		group by e.wAgentCodeIn
*/
	--Select 'P5.62:' + convert(nvarchar(30), getdate(), 113)

    update s set s.wPreviousOutAmt = (select sum((case when wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * wAmount) from eIOUTran e
									 where  e.wCurDateTime between mi.wCurDateTime_Min and mx.wCurDateTime_Max and e.wAgentCodeIn = s.wAgentCodeIn
									 group by e.wAgentCodeIn) + bf.wPreviousOutAmt
   from #sTmpIOUList s 
   left join  (Select wAgentCodeIn,min(wCurDateTime) as wCurDateTime_Min from #sTmpIOUList group by wAgentCodeIn) as  mi on mi.wAgentCodeIn = s.wAgentCodeIn
   right join  (Select wAgentCodeIn,wCurDateTime as wCurDateTime_Max,wRefNo from #sTmpIOUList group by wAgentCodeIn,wRefno,wCurDateTime) as  mx 
          on  mx.wAgentCodeIn = s.wAgentCodeIn and mx.wCurDateTime_Max = s.wCurDateTime and mx.wRefNo =s.wRefNo
   inner join  #sTmpIouBfList bf on s.wAgentCodeIn = bf.wAgentCodeIn
   
   /*
   update s set s.wPreviousOutAmt = isnull(iou.wAmount,0) + bf.wPreviousOutAmt
   from #sTmpIOUList s
   left join #sTmpIOUList_OS as iou  on iou.wAgentCodeIn =s.wAgentCodeIn 
   inner join  #sTmpIouBfList bf on s.wAgentCodeIn = bf.wAgentCodeIn
   */

   --Select 'P6:' + convert(nvarchar(30), getdate(), 113)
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
	Insert into #MarkerListTran (wCName, wAgentCode, wAgentCode_Display, wAgentCName, wBorrower, wCurDateTime, wRefNo, 
								 wAmount, wTotSetAmt, wOutstanding, wParentAgent, wTranType, wTranTypeDesc, wRemark, 
								 wLastSettleDate, wGuarantor,wSort1, wSort2, wSort3)
	SELECT 
			comp.wCName, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentCName,isnull(mc.wCustCName,'') as wBorrower, 
			iou.wCurDateTime, iou.wRefNo, iou.wAmount, s.wTotSetAmt,
			wOutstanding= (case
				when s.wLastSettleDate is null then 
					(select  sum(tot.wPreviousOutAmt) from #sTmpIOUList tot
						where tot.wAgentCodeIn=s.wAgentCodeIn and tot.wCurDateTime = s.wCurDateTime and tot.wRefNo = s.wRefNo and tot.wTranType = s.wTranType)
							
				else
					 (select sum(tot.wPreviousOutAmt) from #sTmpIOUList tot
						where tot.wAgentCodeIn=s.wAgentCodeIn and tot.wCurDateTime = s.wLastSettleDate and tot.wRefNo = s.wRefNo  and tot.wTranType = s.wTranType)
					
				end )
		
				,(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
					else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
			iou.wTranType, 
			(CASE WHEN REPLACE(iou.wTranType, 'R', 'O') = 'CIO' THEN N'公司 U'	 
				  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'IO' THEN N'IOU'
				  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'SO' THEN N'股本' ELSE iou.wTranType END) as wTranTypeDesc,
			iou.wRemark,	
			(case when s.wLastSettleDate is not null then s.wLastSettleDate else iou.wCurDateTime end) as wLastSettleDate,	
			usr.wCName as wGuarantor,ag.wSort1, ag.wSort2, ag.wSort3 
		FROM
			eIOUTran iou
			inner join #taRtnList s on ((s.wAgentCodeIn = iou.wAgentCodeIn and s.wRefNo = iou.wRefNo) )--or iou.wLastSettleDate is null)
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
			inner join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn and ag.wType ='AGENT'
			inner join #sCompList comp on iou.wCompNo = comp.wCompNo			
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn 
			Left join mAgent agParent on agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn 
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
		WHERE
			iou.wTranType in ('SO', 'IO', 'CIO')
		AND
			((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
				OR ag.wLineGrp = @pLineGrp)
		And	(iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		And 
			(@pType ='' Or iou.wIOUType = @pType)
		And	
			((@pLineGrp = '' and isnull(s.wTotSetAmt,0)!=0) or (@pLineGrp != '' ))
		And iou.wAgentCodeIn+iou.wRefNo in (Select wAgentCodeIn+wRefNo from #taRtnList)
	--	And iou.wAgentCodeIn in (Select wAgentCodeIn from #sTmpLevelList)
		and ag.wType ='AGENT' 
		

  
--	----add on 2131105 to calculate the special IOU List Brought Forward of each agent from the #sTmpSpecialIOUList
--	-------------------------------------------------------------------------------------------------------
	--Select 'P7:' + convert(nvarchar(30), getdate(), 113)

	IF (@sSHRInterfaceOn ='Y') BEGIN

	insert into #sTmpSpecialIouBfList
	  select distinct e.wAgentCodeIn, min(e.wCurDateTime), 0,0,0 from #sTmpSpecialIOUList e group by e.wAgentCodeIn

--	-------------------------------------------------------------------------------------------------------
	--select * from #sTmpSpecialIouBfList order by wAgentCodeIn
--	-------------------------------------------------------------------------------------------------------
	
	  update s set s.wPreviousOutAmt = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * e.wAmount),0) from eIOUTran e
									 where e.wCurDateTime < convert(datetime,s.wCurDateTime) and e.wAgentCodeIn = s.wAgentCodeIn
									 group by e.wAgentCodeIn),
			   s.wPreviousOutAmt_S = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO','TSO','CWO') then 1 else -1 end) * e.wAmountHKD),0) from eSpecialIOUTran e
									 where e.wCurDateTime < convert(datetime,s.wCurDateTime) and e.wAgentCodeIn = s.wAgentCodeIn and e.wType in ('F','Y')
									 group by e.wAgentCodeIn)

	from #sTmpSpecialIouBfList s 
	--Select 'P8:' + convert(nvarchar(30), getdate(), 113)

	update  #sTmpSpecialIouBfList set wPreviousOutAmt = isnull(wPreviousOutAmt,0), wPreviousOutAmt_S = isnull(wPreviousOutAmt_S,0)

	------------------------------------------------------------------------------------------------------------------------
	--select * from #sTmpSpecialIouBfList
	--select * from #sTmpSpecialIOUList
	----------------------------------------------------------------------------------------------------------------
	END


 --   --For special maker add on 2013/11/01
	------------------------------------------------------------------------------------------------------------------
	IF (@sSHRInterfaceOn ='Y') BEGIN
		
		 update s set s.wPreviousOutAmt = (isnull((select sum((case when wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * wAmount) from eIOUTran e
									 where  e.wCurDateTime >= convert(datetime,mi.wCurDateTime_Min) and e.wCurDateTime <= convert(datetime,mx.wCurDateTime_Max) and e.wAgentCodeIn = s.wAgentCodeIn
									 group by e.wAgentCodeIn),0) + 
									 isnull((select sum((case when wTranType in ('SO', 'IO', 'CIO','TSO','CWO') then 1 else -1 end) * wAmountHKD) from eSpecialIOUTran e
									 where  e.wCurDateTime >= convert(datetime,mi.wCurDateTime_Min) and e.wCurDateTime <= convert(datetime,mx.wCurDateTime_Max) and e.wAgentCodeIn = s.wAgentCodeIn
									 group by e.wAgentCodeIn),0) + bf.wPreviousOutAmt + bf.wPreviousOutAmt_S)
		from #sTmpSpecialIOUList s 
		left join  (Select wAgentCodeIn,min(wCurDateTime) as wCurDateTime_Min from #sTmpSpecialIOUList group by wAgentCodeIn) as  mi on mi.wAgentCodeIn = s.wAgentCodeIn
		right join  (Select wAgentCodeIn,wCurDateTime as wCurDateTime_Max,wRefNo from #sTmpSpecialIOUList group by wAgentCodeIn,wRefno,wCurDateTime) as  mx 
          on  mx.wAgentCodeIn = s.wAgentCodeIn and mx.wCurDateTime_Max = s.wCurDateTime and mx.wRefNo =s.wRefNo
		inner join  #sTmpSpecialIouBfList bf on s.wAgentCodeIn = bf.wAgentCodeIn
--------------------------------------------------------------------------------------------------------------------------
			--select * from #sTmpSpecialIOUList --where wRefNo ='YS000054'
   -- 	    select * from #taSpecialRtnList --where wRefNo ='YS000054'
--------------------------------------------------------------------------------------------------------------------------
	END

--	----- Special Marker
	IF (@sSHRInterfaceOn ='Y') BEGIN
	
		Insert into #MarkerListTran
		SELECT 
				comp.wCName, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentCName,isnull(mc.wCustCName,'') as wBorrower, 
				iou.wCurDateTime, iou.wRefNo, iou.wAmountHKD, s.wTotSetAmt,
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
				usr.wCName as wGuarantor,ag.wSort1, ag.wSort2, ag.wSort3
			FROM
				eSpecialIOUTran iou
				inner join #taSpecialRtnList s on ((s.wAgentCodeIn = iou.wAgentCodeIn and s.wRefNo = iou.wRefNo and s.wCurDateTime = iou.wCurDateTime) )--or iou.wLastSettleDate is null)
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
				inner join #sCompList comp on iou.wCompNo = comp.wCompNo 
				--inner join mAgentLevel al on al.wAgentCodeIn = ag.wAgentCodeIn and al.wAgentLevel = ag.wAgentLevel - 1
				--	and al.wEffectYearMth <= SUBSTRING(iou.wPeriodCodeIn,4,6)
				--	and (al.wExpireYearMth='' or al.wExpireYearMth>= SUBSTRING(iou.wPeriodCodeIn,4,6))
				Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
				Left join mAgent agParent on agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
				left join mUsr usr on iou.wUpdBy = usr.RowID 
				LEFT JOIN mCustomer mc on iou.wCustomerRid=mc.RowID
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
					OR ag.wLineGrp = @pLineGrp)
			And	(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		END

	--	Select 'P9:' + convert(nvarchar(30), getdate(), 113)
		--- Return Result
		Select 
			wCName,
			wAgentCode,
			wAgentCode_Display ,
			wAgentCName ,
			wBorrower ,
			wCurDateTime ,
			wRefNo ,
			wAmount ,
			wTotSetAmt ,		
			wOutstanding ,
			wParentAgent,
			wTranType ,
			wTranTypeDesc,
			wRemark ,
			wLastSettleDate ,
			wGuarantor
		from #MarkerListTran
		ORDER BY
    	wSort1, wSort2,wSort3,wRefNo, wLastSettleDate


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
	IF OBJECT_ID('tempdb..#sTmpIOUList_OS') IS NOT NULL
		DROP TABLE #sTmpIOUList_OS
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
END





GO
