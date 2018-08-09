SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸還款列表
*/
CREATE PROCEDURE [test].[spqGetMarkerListTranTest]
(
	/*
		exec test.spqGetMarkerListTranTest '', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', '10/01/2013', '10/30/2013', '', ''
		exec test.spqGetMarkerListTranTest '1000010295', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '10/01/2013', '10/30/2013', '', ''
		exec test.spqGetMarkerListTranTest '1000010180', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '03/01/2013', '10/31/2013', '', ''
		exec test.spqGetMarkerListTranTest '1000010016', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '06/01/2013', '10/30/2013', '', ''
	*/
	@pAgentCodeIn	    as			varchar(18) = null,
	@pShowSubLevel      AS			nvarchar(1) = null,  -- Y = 下線 / N = 單一
    @pCompNo			AS			NVARCHAR(200) = NULL,
	@pFDate				as			datetime = null,
	@pTDate				as			datetime = null,
	@pRefNo				AS			NVARCHAR(15) = NULL,
	@pLineGrp NVARCHAR(10)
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
		wTotSetAmt		float )
	
	create table #taSpecialRtnList(
		wAgentCodeIn	nvarchar(20),
		wTranType       nvarchar(5) ,
		wRefNo			nvarchar(15),
		wCurDateTime	dateTime,
		wLastSettleDate datetime,
		wTotSetAmt		float )
		
    Create table #sTmpIOUList (		
		wAgentCodeIn varchar(18),
		wCurDateTime datetime,
		wTranType nvarchar(5),
		wAmount float,
		wPreviousOutAmt float,
		wRefNo		nvarchar(15)
	);

	Create table #sTmpSpecialIOUList (		
		wAgentCodeIn varchar(18),
		wCurDateTime datetime,
		wTranType nvarchar(5),
		wAmount float,
		wPreviousOutAmt float,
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
		wPreviousOutAmt float
	);

	Create table #sTmpSpecialIouBfList(
		wAgentCodeIn varchar(18),
		wCurDateTime dateTime,
		wPreviousOutAmt float,
		wPreviousOutAmt_S float,
		wTotal float
	);

	Create table #MarkerListTran(
		wCName nvarchar(30),
		wAgentCode nvarchar(18),
		wAgentCode_Display nvarchar(40),
		wAgentCName nvarchar(40),
		wBorrower nvarchar(100),
		wCurDateTime datetime,
		wRefNo nvarchar(15),
		wAmount float,
		wTotSetAmt float,		
		wOutstanding float,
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
	----	wAmount float,
	----	wTotSetAmt float,		
	----	wOutstanding float,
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
    ---------------------------------------------------------------------------------------------------	
	Declare @iouBF float
	Declare @speicalIouBF float
    Declare @sAgentCount int, @sEndDateTime as datetime
	declare @sYearMth nvarchar(6), @sDefaltMainCompNo int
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
    SET @sDefaltMainCompNo=(Select wCompNo From mCompany Where wMain=1)
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaltMainCompNo And CONVERT(date, GETDATE()) between wStartDate And wEndDate 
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
	  Group By
	          iou.wAgentCodeIn, iou.wRefNo,iou.wTranType,iou.wCurDateTime,iou.wAmount
			
   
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
						and b.wRefNo = a.wRefNo ) 
					) as rtn on os.wAgentCodeIn = rtn.wAgentCodeIn and os.wRefNo=rtn.wRefNo 
			WHERE 
			     (os.wStatus in ('O','C') AND ( convert(date, os.wLastSettleDate) is null or (convert(date, os.wLastSettleDate) between @pFDate and  @pTDate))) 
	  --Group By
	  --        os.wAgentCodeIn, os.wRefNo,os.wTranType,os.wCurDateTime,rtn.wCurDateTime,rtn.wAmount


------------------------------------------------------------------------------------------------------------------------
	--select * from #taRtnList order by wAgentCodeIn,wRefNo,wCurDateTime --all the O record which has ever been settled fully or partly or is not settled
------------------------------------------------------------------------------------------------------------------------

	-- Special Marker
	IF (@sSHRInterfaceOn ='Y') BEGIN
		insert into #taSpecialRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt )
			select iou.wAgentCodeIn, iou.wRefNo,iou.wTranType,iou.wCurDateTime, iou.wCurDateTime as wLastSettleDate, isnull(iou.wAmount,0)
				from eSpecialIOUTran iou
					inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
					inner join #sCompList c on c.wCompNo = iou.wCompNo
				where wType In ('F','Y')
				AND
					wTranType in ('SR', 'IR', 'CIR','TSR')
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
					iou.wTranType in ('SO', 'IO', 'CIO','TSO')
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
				    (CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN 0 ELSE isnull(rtn.wAmount,0) END )  as wTotSetAmt
				from OSSpecialIOU os
					left join (
						select a.wAgentCodeIn, a.wRefNo, a.wCurDateTime, a.wAmount  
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
--------------------------------------------------------------------------------------------------------------------------
--	--select * from #taSpecialRtnList order by wAgentCodeIn,wRefNo,wCurDateTime --all the O record which has ever been settled fully or partly or is not settled
--------------------------------------------------------------------------------------------------------------------------
	-- get iou which relate base on taRtnList
	--- Normal Marker
	insert into #sTmpIOUList
		Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmount,0,r.wRefNo   from eIOUTran e
			inner join #taRtnList r on r.wAgentCodeIn=e.wAgentCodeIn And r.wRefNo=e.wRefNo 
			    -- where ((convert(date,r.wCurDateTime) between @pFDate and @pTDate) or (convert(date,r.wLastSettleDate) between @pFDate and @pTDate)) 
				 where ((convert(date,e.wLastSettleDate) between @pFDate and @pTDate and right(e.wTranType,1) = 'O') 
				    OR  (convert(date,e.wCurDateTime) between @pFDate and @pTDate and right(e.wTranType,1) = 'R') 
					OR  (convert(date,e.wCurDateTime) between @pFDate and @pTDate and right(e.wTranType,1) = 'O')) 
			  order by e.wCurDateTime
	
	--Special Marker
	IF (@sSHRInterfaceOn ='Y') BEGIN
		insert into #sTmpSpecialIOUList
			--Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmount,0,r.wRefNo from eSpecialIOUTran e
			--	inner join #taSpecialRtnList r on r.wAgentCodeIn=e.wAgentCodeIn And r.wRefNo=e.wRefNo
			--Where e.wType In ('F','Y') order by e.wCurDateTime
			Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmount,0,r.wRefNo from eSpecialIOUTran e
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
	declare @wPreviousOutAmt_IOUBF float
	declare @wAgentCodeIn_IOUBF varchar(18)
	declare @wCurDateTime_IOUBF dateTime

	DECLARE cuTranIOUBF CURSOR local static read_only		
		FOR 
			SELECT wAgentCodeIn, wCurDateTime, wPreviousOutAmt FROM #sTmpIouBfList 
		
		OPEN cuTranIOUBF
		FETCH NEXT FROM cuTranIOUBF INTO @wAgentCodeIn_IOUBF, @wCurDateTime_IOUBF, @wPreviousOutAmt_IOUBF
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			
			set @wPreviousOutAmt_IOUBF = 0
			select @wPreviousOutAmt_IOUBF = sum((case when wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * wAmount) from eIOUTran
									 where wCurDateTime < convert(datetime,@wCurDateTime_IOUBF) and wAgentCodeIn = @wAgentCodeIn_IOUBF
									 group by wAgentCodeIn

			Update #sTmpIouBfList set wPreviousOutAmt = @wPreviousOutAmt_IOUBF 
						  	  where wAgentCodeIn = @wAgentCodeIn_IOUBF and wCurDateTime = convert(datetime,@wCurDateTime_IOUBF)
	                     

			FETCH NEXT FROM cuTranIOUBF INTO @wAgentCodeIn_IOUBF, @wCurDateTime_IOUBF,@wPreviousOutAmt_IOUBF
		END
		CLOSE cuTranIOUBF
		DEALLOCATE cuTranIOUBF

--------------------------------------------------------------------------------------------------------------------------
    --select * from #sTmpIouBfList order by wAgentCodeIn-- after looping ,each agentCodeIn has the BF amount according to the wCurDateTime in #sTmpIouBfList
--------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------
   --select * from #sTmpIOUList
--------------------------------------------------------------------------------------------------------------------------
--	----For normal maker add on 2013/11/01
--	------------------------------------------------------------------------------------------------------------------
Update #sTmpIOUList set wPreviousOutAmt =
					 isnull((Select sum((case when t.wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * wAmount) from eIOUTran t
					 where  t.wCurDateTime >= convert(datetime, mi.wCurDateTime_Min) and t.wCurDateTime <= convert(datetime, s.wCurDateTime) and t.wAgentCodeIn = s.wAgentCodeIn
					 group by wAgentCodeIn),0) + isnull(bf.wPreviousOutAmt,0)
		From #sTmpIOUList s
		Left Join (Select wAgentCodeIn, min(wCurDateTime) as wCurDateTime_Min from #sTmpIOUList group by wAgentCodeIn) as  mi on mi.wAgentCodeIn = s.wAgentCodeIn
		Left Join (Select wAgentCodeIn, max(wPreviousOutAmt) as wPreviousOutAmt FROM #sTmpIouBfList Group by wAgentCodeIn) as  bf on mi.wAgentCodeIn = s.wAgentCodeIn
--select 1;
--return;
	--declare @outStandingAmt float
	--declare @wPreviousOutAmt float
	--declare @wAgentCodeIn varchar(18)
	--declare @wCurDateTime dateTime
	--declare @wRefNo nvarchar(15)
	--declare @wTranType NVARCHAR(5)
	--declare @wAmount float
	--DECLARE cuTran CURSOR local static read_only		
	--	FOR 
	--		SELECT wAgentCodeIn, wCurDateTime, wTranType,wAmount,wPreviousOutAmt,wRefNo FROM #sTmpIOUList 
		
	--	OPEN cuTran
	--	FETCH NEXT FROM cuTran INTO @wAgentCodeIn, @wCurDateTime, @wTranType,@wAmount,@wPreviousOutAmt,@wRefNo
	--	WHILE (@@FETCH_STATUS = 0)
	--	BEGIN
			
	--		Declare @wCurDateTime_Min dateTime
	--		select @wCurDateTime_Min = min(wCurDateTime) from #sTmpIOUList where wAgentCodeIn = @wAgentCodeIn group by wAgentCodeIn

	--		set @outStandingAmt = 0
	--		--To calculate the difference amount between the timeline from the #sTmpIOUList by each agent
	--		select @outStandingAmt = sum((case when wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * wAmount) from eIOUTran
	--								 where  wCurDateTime >= convert(datetime,@wCurDateTime_Min) and wCurDateTime <= convert(datetime,@wCurDateTime) and wAgentCodeIn = @wAgentCodeIn
	--								 group by wAgentCodeIn
			

	--		Update #sTmpIOUList set wPreviousOutAmt = (@outStandingAmt + (select wPreviousOutAmt FROM #sTmpIouBfList where wAgentCodeIn = @wAgentCodeIn))
	--					  	  where wAgentCodeIn = @wAgentCodeIn and wRefNo = @wRefNo and wCurDateTime = convert(datetime,@wCurDateTime) and wTranType=@wTranType
	                     

	--		FETCH NEXT FROM cuTran INTO @wAgentCodeIn, @wCurDateTime, @wTranType,@wAmount,@wPreviousOutAmt,@wRefNo
	--	END
	--	CLOSE cuTran
	--	DEALLOCATE cuTran

----------------------------------------------------------------------------------------------------------------------------	
	--select * from #sTmpIOUList  order by wAgentCodeIn ,wRefNo,wCurDateTime
	--select * from #taRtnList order by wAgentCodeIn ,wRefNo,wCurDateTime
----------------------------------------------------------------------------------------------------------------------------	
--	--	----------------------------------------------------------------------------------------------------------------
----	---- Normal Marker
	Insert into #MarkerListTran
	SELECT 
			comp.wCName, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentCName,isnull(mc.wCustCName,'') as wBorrower, 
			iou.wCurDateTime, iou.wRefNo, iou.wAmount, s.wTotSetAmt,
			wOutstanding = (case
				when s.wLastSettleDate is null then 
					--(select  sum((case when tot.wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * tot.wAmount) from #sTmpIOUList tot
					--	where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime<=iou.wCurDateTime)
					(select  sum(tot.wPreviousOutAmt) from #sTmpIOUList tot
						where tot.wAgentCodeIn=s.wAgentCodeIn and tot.wCurDateTime = s.wCurDateTime and tot.wRefNo = s.wRefNo and tot.wTranType = s.wTranType)
						
				else
					--(select sum((case when tot.wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * tot.wAmount) from #sTmpIOUList tot
					--	where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime<=s.wLastSettleDate) 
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
			usr.wCName as wGuarantor,ag.wSort1, ag.wSort2, ag.wSort3
		FROM
			eIOUTran iou
			inner join #taRtnList s on ((s.wAgentCodeIn = iou.wAgentCodeIn and s.wRefNo = iou.wRefNo ) )--or iou.wLastSettleDate is null)
			--inner join #sTmpIOUList sTmp on ((sTmp.wAgentCodeIn = iou.wAgentCodeIn and s.wRefNo = iou.wRefNo and sTmp.wCurDateTime = iou.wCurDateTime))--or iou.wLastSettleDate is null) --remark on 20131122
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
			iou.wTranType in ('SO', 'IO', 'CIO')
		--AND
		--	s.wLastSettleDate is not null and s.wLastSettleDate between @pFDate and @pTDate 
		AND
			((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
				OR ag.wLineGrp = @pLineGrp)
		And	(iou.wTranType In ('IO','CIO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
	
    ORDER BY
    	ag.wSort1, ag.wSort2, ag.wSort3, wLastSettleDate, wRefNo

----	----add on 2131105 to calculate the special IOU List Brought Forward of each agent from the #sTmpSpecialIOUList
----	-------------------------------------------------------------------------------------------------------
	IF (@sSHRInterfaceOn ='Y') BEGIN

	insert into #sTmpSpecialIouBfList
	  select distinct e.wAgentCodeIn, min(e.wCurDateTime), 0,0,0 from #sTmpSpecialIOUList e group by e.wAgentCodeIn

--	-------------------------------------------------------------------------------------------------------
	--select * from #sTmpSpecialIouBfList order by wAgentCodeIn
--	-------------------------------------------------------------------------------------------------------
	--declare @wPreviousOutAmt_IOUBF float
	declare @wPreviousOutAmt_sIOUBF float
	declare @wTotal_sIOUBF float
	declare @wAgentCodeIn_sIOUBF varchar(18)
	declare @wCurDateTime_sIOUBF dateTime

	DECLARE cuTran_sIOUBF CURSOR local static read_only		
		FOR 
			SELECT wAgentCodeIn, wCurDateTime, wPreviousOutAmt,wPreviousOutAmt_S,wTotal FROM #sTmpSpecialIouBfList 
		
		OPEN cuTran_sIOUBF
		FETCH NEXT FROM cuTran_sIOUBF INTO @wAgentCodeIn_sIOUBF, @wCurDateTime_sIOUBF,@wPreviousOutAmt_IOUBF, @wPreviousOutAmt_sIOUBF,@wTotal_sIOUBF
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
					
			set @wPreviousOutAmt_IOUBF  = 0
			set @wPreviousOutAmt_sIOUBF = 0
			select @wPreviousOutAmt_IOUBF = sum((case when wTranType in ('SO', 'IO', 'CIO') then 1 else -1 end) * wAmount) from eIOUTran
									 where wCurDateTime < convert(datetime,@wCurDateTime_sIOUBF) and wAgentCodeIn = @wAgentCodeIn_sIOUBF
									 group by wAgentCodeIn

			select @wPreviousOutAmt_sIOUBF = sum((case when wTranType in ('SO', 'IO', 'CIO','TSO') then 1 else -1 end) * wAmount) from eSpecialIOUTran
									 where wCurDateTime < convert(datetime,@wCurDateTime_sIOUBF) and wAgentCodeIn = @wAgentCodeIn_sIOUBF
									 group by wAgentCodeIn

			Update #sTmpSpecialIouBfList set wPreviousOutAmt = @wPreviousOutAmt_IOUBF ,wPreviousOutAmt_S = @wPreviousOutAmt_sIOUBF,wTotal = (@wPreviousOutAmt_IOUBF+@wPreviousOutAmt_sIOUBF)
						  	  where wAgentCodeIn = @wAgentCodeIn_sIOUBF and wCurDateTime = convert(datetime,@wCurDateTime_sIOUBF)
	                     

			FETCH NEXT FROM cuTran_sIOUBF INTO @wAgentCodeIn_sIOUBF, @wCurDateTime_sIOUBF,@wPreviousOutAmt_IOUBF, @wPreviousOutAmt_sIOUBF,@wTotal_sIOUBF
		END
		CLOSE cuTran_sIOUBF
		DEALLOCATE cuTran_sIOUBF


	------------------------------------------------------------------------------------------------------------------------
	--select * from #sTmpSpecialIouBfList
	--select * from #sTmpSpecialIOUList
	----------------------------------------------------------------------------------------------------------------
	END




 --   --For special maker add on 2013/11/01
	------------------------------------------------------------------------------------------------------------------
	IF (@sSHRInterfaceOn ='Y') BEGIN
		declare @outStandingAmt_S float
		declare @wPreviousOutAmt_S float
		declare @wAgentCodeIn_S varchar(18)
		declare @wCurDateTime_S dateTime
		declare @wRefNo_S nvarchar(15)
		declare @wTranType_S NVARCHAR(5)
		declare @wAmount_S float
		DECLARE cuTran_S CURSOR local static read_only		
			FOR 
				SELECT wAgentCodeIn, wCurDateTime, wTranType,wAmount,wPreviousOutAmt,wRefNo FROM #sTmpSpecialIOUList 

		
			OPEN cuTran_S
			FETCH NEXT FROM cuTran_S INTO @wAgentCodeIn_S, @wCurDateTime_S, @wTranType_S,@wAmount_S,@wPreviousOutAmt_S,@wRefNo_S
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				
				--to the the minimal time of the agent from the #sTmpSpecialIOUList
				Declare @wCurDateTime_sMin dateTime
				select @wCurDateTime_sMin = min(wCurDateTime) from #sTmpSpecialIouBfList where wAgentCodeIn = @wAgentCodeIn_S group by wAgentCodeIn
			
				set @outStandingAmt_S = 0
				select @outStandingAmt_S = sum((case when wTranType in ('SO', 'IO', 'CIO','TSO') then 1 else -1 end) * wAmount) from eSpecialIOUTran
										 where (wCurDateTime >=  convert(dateTime,@wCurDateTime_sMin) and wCurDateTime <= convert(datetime,@wCurDateTime_S) )
										 and wAgentCodeIn = @wAgentCodeIn_S
										 group by wAgentCodeIn

				set @outStandingAmt_S = @outStandingAmt_S + (select wPreviousOutAmt from #sTmpSpecialIouBfList where wAgentCodeIn = @wAgentCodeIn_S) +
										(select wPreviousOutAmt_S from #sTmpSpecialIouBfList where wAgentCodeIn = @wAgentCodeIn_S)

				Update #sTmpSpecialIOUList set wPreviousOutAmt = @outStandingAmt_S   
						  		  where wAgentCodeIn = @wAgentCodeIn_S and wRefNo = @wRefNo_S and wCurDateTime = convert(datetime,@wCurDateTime_S) and  wTranType=@wTranType_S
	                     

				FETCH NEXT FROM cuTran_S INTO @wAgentCodeIn_S, @wCurDateTime_S, @wTranType_S,@wAmount_S,@wPreviousOutAmt_S,@wRefNo_S
			END
			CLOSE cuTran_S
			DEALLOCATE cuTran_S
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
				iou.wCurDateTime, iou.wRefNo, iou.wAmount, s.wTotSetAmt,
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
				iou.wTranType in ('SO', 'IO', 'CIO','TSO')
			--AND
			--	s.wLastSettleDate is not null and s.wLastSettleDate between @pFDate and @pTDate 
			AND
				((@pLineGrp = '' AND not exists 
					(select * from #TmpExcludeAgentLst t 
						where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
					OR ag.wLineGrp = @pLineGrp)
			And	(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO','TSO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		END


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
		--where (wLastSettleDate >= @pFDate and  wLastSettleDate <= @pTDate)
		--where wRefNo in ('97798')
		ORDER BY
    	wSort1, wSort2,wSort3,wRefNo, wLastSettleDate
END




GO
