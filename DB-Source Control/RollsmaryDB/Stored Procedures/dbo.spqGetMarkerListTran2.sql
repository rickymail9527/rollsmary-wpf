SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸還款列表
*/
CREATE PROCEDURE [dbo].[spqGetMarkerListTran2]
(
	/*
		exec spqGetMarkerListTran2 '', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', '03/01/2014', '03/30/2014', '', '',''
		exec spqGetMarkerListTran2 '', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', '12/11/2013', '12/31/2013', '', 'V',''
		exec spqGetMarkerListTran2 '', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', '12/24/2013', '12/24/2013', '', '',''
		exec spqGetMarkerListTran2 '1000010295', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '10/01/2013', '10/30/2013', '', '',''
		exec spqGetMarkerListTran2 '1000010180', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '12/01/2012', '12/31/2012', '', '',''
		exec spqGetMarkerListTran2 '1000010016', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '01/01/2014', '6/30/2014', '', '',''
		exec spqGetMarkerListTran2 '', 'N', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90,85,26', '02/01/2015', '6/30/2015', '', '',''

		Remark : sunCity doesnt' show the record with wTotSetAMt is zero
				 outbound line show the record with  wTotSetAMt is zero because staff need the record to calculate the marker penalty interest
	*/
	@pAgentCodeIn	    as			varchar(14) = null,
	@pShowSubLevel      AS			varchar(1) = null,  -- Y = 下線 / N = 單一
    @pCompNo			AS			NVARCHAR(200) = NULL,
	@pFDate				as			datetime = null,
	@pTDate				as			datetime = null,
	@pRefNo				AS			NVARCHAR(15) = NULL,
	@pLineGrp NVARCHAR(10),
	@pType				AS VARCHAR(5) -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
)
AS
BEGIN
	SET NOCOUNT ON
	--Declare  @MarkerListTran table(
	--	wCName nvarchar(30),
	--	wAgentCode varchar(18),
	--	wAgentCode_Display nvarchar(40),
	--	wAgentCName nvarchar(40),
	--	wBorrower nvarchar(100),
	--	wCurDateTime datetime,
	--	wRefNo nvarchar(15),
	--	wAmount NUMERIC(18,4),
	--	wAmountHKD NUMERIC(18,4),
	--	wTotSetAmt NUMERIC(18,4),		
	--	wTotSetAmtHKD NUMERIC(18,4),		
	--	wOutstanding NUMERIC(18,4),
	--	wOutstandingHKD NUMERIC(18,4),
	--	wParentAgent nvarchar(51),
	--	wTranType nvarchar(5),
	--	wTranTypeDesc nvarchar(50),
	--	wRemark nvarchar(500),
	--	wLastSettleDate datetime,
	--	wGuarantor nvarchar(30),
	--	--wSort1 nvarchar(30),
	--	--wSort2 nvarchar(30),
	--	--wSort3 nvarchar(30),
	--	wCurrCode	VARCHAR(3) NULL DEFAULT ''
	--)
	--SELECT * FROM @MarkerListTran mlt RETURN

	create table #sCompList
    (
        wCompNo int primary key,
        wCName	NVARCHAR(30)
    );
   	create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn	VARCHAR(14)
	) 

	create table #taRtnList(
		wAgentCodeIn	varchar(14),
		wTranType       varchar(5) ,
		wRefNo			varchar(15),
		wCurDateTime	dateTime,
		wLastSettleDate datetime,
		wTotSetAmt		NUMERIC(18,4) ,
		wTotSetAmtHKD		NUMERIC(18,4) ,
		wCurrCode	VARCHAR(3) NULL DEFAULT ''
		)
	
	create table #taSpecialRtnList(
		wAgentCodeIn	varchar(14),
		wTranType       varchar(5) ,
		wRefNo			varchar(15),
		wCurDateTime	dateTime,
		wLastSettleDate datetime,

		wTotSetAmt		NUMERIC(18,4),
		wTotSetAmtHKD		NUMERIC(18,4),
		wCurrCode	VARCHAR(3) NULL DEFAULT ''
		)
		
    Create table #sTmpIOUList (		
		wAgentCodeIn varchar(14),
		wCurDateTime datetime,
		wTranType varchar(5),
		wAmount NUMERIC(18,4),
		wAmountHKD NUMERIC(18,4),
		wPreviousOutAmt NUMERIC(18,4),
		wPreviousOutAmtHKD NUMERIC(18,4),
		wRefNo		varchar(15),
		wCurrCode	VARCHAR(3) NULL DEFAULT ''
	);

	Create table #sTmpSpecialIOUList (		
		wAgentCodeIn varchar(14),
		wCurDateTime datetime,
		wTranType varchar(5),
		wAmount NUMERIC(18,4),
		wAmountHKD NUMERIC(18,4),
		wPreviousOutAmt NUMERIC(18,4),
		wPreviousOutAmtHKD NUMERIC(18,4),
		wRefNo	varchar(15),
		wCurrCode	VARCHAR(3) NULL DEFAULT ''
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
		wPreviousOutAmtHKD NUMERIC(18,4),
		wCurrCode	VARCHAR(3) NULL DEFAULT ''
	);

	Create table #sTmpSpecialIouBfList(
		wAgentCodeIn varchar(14),
		wCurDateTime dateTime,
		wPreviousOutAmt NUMERIC(18,4),
		wPreviousOutAmtHKD NUMERIC(18,4),
		wPreviousOutAmt_S NUMERIC(18,4),
		wPreviousOutAmt_SHKD NUMERIC(18,4),
		wTotal NUMERIC(18,4),
		wCurrCode	VARCHAR(3) NULL DEFAULT ''
	);

	Create table #MarkerListTran(
		wCName nvarchar(30),
		wAgentCode varchar(18),
		wAgentCode_Display nvarchar(40),
		wAgentCName nvarchar(40),
		wBorrower nvarchar(100),
		wCurDateTime datetime,
		wRefNo varchar(15),
		wAmount NUMERIC(18,4),
		wAmountHKD NUMERIC(18,4),
		wTotSetAmt NUMERIC(18,4),		
		wTotSetAmtHKD NUMERIC(18,4),		
		wOutstanding NUMERIC(18,4),
		wOutstandingHKD NUMERIC(18,4),
		wParentAgent nvarchar(51),
		wTranType varchar(5),
		wTranTypeDesc nvarchar(50),
		wRemark nvarchar(500),
		wLastSettleDate datetime,
		wGuarantor nvarchar(30),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wCurrCode	VARCHAR(3) NULL DEFAULT ''
	);
	
    ---------------------------------------------------------------------------------------------------	
	Declare @iouBF NUMERIC(18,4)
	Declare @speicalIouBF NUMERIC(18,4)
    Declare @sAgentCount int, @sEndDateTime as datetime
	declare @sYearMth varchar(6), @sDefaultMainCompNo int
	 -- SHR_MODE ---------------------------------------------------------------- 
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N' 
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END    

    ----------------------------------------------------------------------------
	----
	IF (@pLineGrp = '') BEGIN
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
	END 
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
	Declare @sLocationGrp varchar(15)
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
			INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = vs.wAgentCodeIn
			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))And
					((@pShowSubLevel = 'N' And vs.wAgentCodeIn = wLvlAgentCodeIn) Or 
					@pShowSubLevel In ('Y'))
					AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
	end
	else begin
	-------------SHR--MODE-------------------
		Insert into #sTmpLevelList
		Select vs.wAgentCodeIn, wLvlAgentCodeIn, 0 as wLevel
		From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y') vs
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = vs.wAgentCodeIn
		where
			((@pShowSubLevel = 'N' And vs.wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
			(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
			AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
	------------------------------------------
	end
	---------------------------------------------------------------------------------------------------
	-- found those iou made payment within the selected period
	insert into #taRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt, wTotSetAmtHKD, wCurrCode )
		select iou.wAgentCodeIn, iou.wRefNo,iou.wTranType,iou.wCurDateTime, iou.wCurDateTime as wLastSettleDate, isnull(iou.wAmount,0), isnull(iou.wAmountHKD,0), wCurrCode
			from eIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join #sCompList c on c.wCompNo = iou.wCompNo
			where wTranType in ('SR', 'IR', 'CIR','PR')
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
			where iou.wTranType in ('SO', 'IO', 'CIO','PO')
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
	insert into #taRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt, wTotSetAmtHKD, wCurrCode )	
		select os.wAgentCodeIn, os.wRefNo,os.wTranType, os.wCurDateTime,
				(CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN null ELSE rtn.wCurDateTime END ) as wLastSettleDate, 
				(CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN 0 ELSE isnull(rtn.wAmount,0) END )  as wTotSetAmt, 
				(CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN 0 ELSE isnull(rtn.wAmountHKD,0) END )  as wTotSetAmtHKD, 
				os.wCurrCode
			from OsIOU os
				left join (
					select a.wAgentCodeIn, a.wRefNo, a.wCurDateTime, a.wAmount, a.wAmountHKD, a.wCurrCode
					from eIOUTran a 
					where wCurDateTime = (
						select max(b.wCurDateTime)
						from eIOUTran b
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
		insert into #taSpecialRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt, wTotSetAmtHKD, wCurrCode )
			select iou.wAgentCodeIn, iou.wRefNo,iou.wTranType,iou.wCurDateTime, iou.wCurDateTime as wLastSettleDate, ISNULL(iou.wAmount, 0) AS wAmount, ISNULL(iou.wAmountHKD, 0) AS wAmountHKD, iou.wCurrCode as wCurrCode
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
				--			And l.wEffectYearMth <= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn, 'N', 'N') 
				--			And (l.wExpireYearMth='' or l.wExpireYearMth>= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N')) )))					
			)
		insert into #taSpecialRtnList (wAgentCodeIn, wRefNo,wTranType,wCurDateTime, wLastSettleDate, wTotSetAmt, wTotSetAmtHKD, wCurrCode )	
			select os.wAgentCodeIn, os.wRefNo,os.wTranType,os.wCurDateTime, 
					--os.wCurDateTime,rtn.wCurDateTime as wLastSettleDate, --remark on 20131121
					--isnull(rtn.wAmount,0) as wTotSetAmt --remark on 20131121
					(CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN null ELSE rtn.wCurDateTime END ) as wLastSettleDate, 
				    (CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN 0 ELSE isnull(rtn.wAmount,0) END )  as wTotSetAmt,
					(CASE WHEN RIGHT(os.wTranType,1) = 'O' THEN 0 ELSE isnull(rtn.wAmountHKD,0) END )  as wTotSetAmtHKD,
					os.wCurrCode as wCurrCode					
				from OSSpecialIOU os
					left join (
						select a.wAgentCodeIn, a.wRefNo, a.wCurDateTime, a.wAmount, a.wAmountHKD  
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
	insert into #sTmpIOUList (wAgentCodeIn , wCurDateTime , wTranType, wAmount, wAmountHKD, wPreviousOutAmt, wRefNo, wCurrCode)
		Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmount, e.wAmountHKD,0,r.wRefNo, r.wCurrCode from eIOUTran e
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
			Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmount as wAmount, e.wAmountHKD,0,r.wRefNo, e.wCurrCode as wCurrCode from eSpecialIOUTran e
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
	  select distinct e.wAgentCodeIn, min(e.wCurDateTime), 0, 0, e.wCurrCode from #sTmpIOUList e group by e.wAgentCodeIn, e.wCurrCode order by e.wAgentCodein
--------------------------------------------------------------------------------------------------------------------	
	--select * from #sTmpIouBfList order by wAgentCodeIn -- to get the agentCodeIn with min wCurDAteTime from #sTmpIOUList
--------------------------------------------------------------------------------------------------------------------	
	
	---------------------------------------------------------------------------------------------------------------
	  --to calculate the bf for the each agent in the #sTmpIouBfList(eIOUTran)
    update s set s.wPreviousOutAmt = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * e.wAmount),0) from eIOUTran e
									 where e.wCurDateTime < s.wCurDateTime and e.wAgentCodeIn = s.wAgentCodeIn and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn)
	from #sTmpIouBfList s 

	update s set s.wPreviousOutAmtHKD = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * e.wAmountHKD),0) from eIOUTran e
									 where e.wCurDateTime < s.wCurDateTime and e.wAgentCodeIn = s.wAgentCodeIn and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn)
	from #sTmpIouBfList s 

	update #sTmpIouBfList set wPreviousOutAmt =isnull(wPreviousOutAmt,0), wPreviousOutAmtHKD = ISNULL(wPreviousOutAmtHKD, 0)
    update s set s.wPreviousOutAmt = (select sum((case when wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * wAmount) from eIOUTran e
									 where  e.wCurDateTime >= convert(datetime,mi.wCurDateTime_Min) and e.wCurDateTime <= convert(datetime,mx.wCurDateTime_Max) and e.wAgentCodeIn = s.wAgentCodeIn  and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn) + bf.wPreviousOutAmt
   from #sTmpIOUList s 
   left join  (Select wAgentCodeIn,min(wCurDateTime) as wCurDateTime_Min, wCurrCode from #sTmpIOUList group by wAgentCodeIn, wCurrCode) as  mi on mi.wAgentCodeIn = s.wAgentCodeIn and mi.wCurrCode = s.wCurrCode
   right join  (Select wAgentCodeIn,wCurDateTime as wCurDateTime_Max,wRefNo, wCurrCode from #sTmpIOUList group by wAgentCodeIn,wRefno,wCurDateTime, wCurrCode) as  mx 
          on  mx.wAgentCodeIn = s.wAgentCodeIn and mx.wCurDateTime_Max = s.wCurDateTime and mx.wRefNo =s.wRefNo  and mx.wCurrCode = s.wCurrCode
   inner join  #sTmpIouBfList bf on s.wAgentCodeIn = bf.wAgentCodeIn

   update s set s.wPreviousOutAmtHKD = (select sum((case when wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * wAmountHKD) from eIOUTran e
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
	Insert into #MarkerListTran (wCName, wAgentCode, wAgentCode_Display, wAgentCName, wBorrower, wCurDateTime, wRefNo, 
								 wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wOutstanding, wOutstandingHKD, wParentAgent, wTranType, wTranTypeDesc, wRemark, 
								 wLastSettleDate, wGuarantor,wSort1, wSort2, wSort3, wCurrCode)
		SELECT 
			comp.wCName, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentCName,isnull(mc.wCustCName,'') as wBorrower, 
			iou.wCurDateTime, iou.wRefNo, iou.wAmount, iou.wAmountHKD, s.wTotSetAmt, s.wTotSetAmtHKD,
			wOutstanding = (case
				when s.wLastSettleDate is null then 					
					(select  sum(tot.wPreviousOutAmt) from #sTmpIOUList tot
						where tot.wAgentCodeIn=s.wAgentCodeIn and tot.wCurDateTime = s.wCurDateTime and tot.wRefNo = s.wRefNo and tot.wTranType = s.wTranType)							
				else					
					 (select sum(tot.wPreviousOutAmt) from #sTmpIOUList tot
						where tot.wAgentCodeIn=s.wAgentCodeIn and tot.wCurDateTime = s.wLastSettleDate and tot.wRefNo = s.wRefNo  and tot.wTranType = s.wTranType)
					
				end ),
			wOutstandingHKD = (case
				when s.wLastSettleDate is null then 					
					(select  sum(tot.wPreviousOutAmtHKD) from #sTmpIOUList tot
						where tot.wAgentCodeIn=s.wAgentCodeIn and tot.wCurDateTime = s.wCurDateTime and tot.wRefNo = s.wRefNo and tot.wTranType = s.wTranType)							
				else					
					 (select sum(tot.wPreviousOutAmtHKD) from #sTmpIOUList tot
						where tot.wAgentCodeIn=s.wAgentCodeIn and tot.wCurDateTime = s.wLastSettleDate and tot.wRefNo = s.wRefNo  and tot.wTranType = s.wTranType)
					
				end ),
			
			(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
					else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
			iou.wTranType, 
			(CASE WHEN REPLACE(iou.wTranType, 'R', 'O') = 'CIO' THEN N'公司 U'	 
				  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'IO' THEN N'IOU'
				  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'SO' THEN N'股本'  ELSE iou.wTranType END) as wTranTypeDesc,
			iou.wRemark,	
			(case when s.wLastSettleDate is not null then s.wLastSettleDate else iou.wCurDateTime end) as wLastSettleDate,	
			usr.wCName as wGuarantor,ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurrCode
		FROM
			eIOUTran iou
			inner join #taRtnList s on ((s.wAgentCodeIn = iou.wAgentCodeIn and s.wRefNo = iou.wRefNo) )--or iou.wLastSettleDate is null)
			--inner join #sTmpIOUList sTmp on ((sTmp.wAgentCodeIn = iou.wAgentCodeIn and s.wRefNo = iou.wRefNo and sTmp.wCurDateTime = iou.wCurDateTime))--or iou.wLastSettleDate is null) --remark on 20131122
			inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
			inner join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn  and ag.wType ='AGENT'
			inner join #sCompList comp on iou.wCompNo = comp.wCompNo 
			--inner join mAgentLevel al on al.wAgentCodeIn = ag.wAgentCodeIn and al.wAgentLevel = ag.wAgentLevel - 1
			--	and al.wEffectYearMth <= SUBSTRING(iou.wPeriodCodeIn,4,6)
			--	and (al.wExpireYearMth='' or al.wExpireYearMth>= dbo.fnGetPeriodCodeInYearMth(iou.wPeriodCodeIn,'N','N'))
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
			Left join mAgent agParent on agParent.wAgentCodeIn = ag.wUpLvlAgentCodeIn
			left join mUsr usr on iou.wUpdBy = usr.RowID 
			LEFT JOIN dbo.mCustomer mc on iou.wCustomerRid=mc.RowID
		WHERE
			iou.wTranType in ('SO', 'IO', 'CIO','PO')
		--AND
		--	s.wLastSettleDate is not null and s.wLastSettleDate between @pFDate and @pTDate 
		AND
			((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
				OR (ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp))
		And	(iou.wTranType In ('IO','CIO','PO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		And 
			(@pType ='' Or iou.wIOUType = @pType)
		And	
			((@pLineGrp = '' and isnull(s.wTotSetAmt,0)!=0) or (@pLineGrp != '' ))
		And iou.wAgentCodeIn+iou.wRefNo in (Select wAgentCodeIn+wRefNo from #taRtnList)
		and ag.wType ='AGENT' 
		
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
	
	  update s set s.wPreviousOutAmt = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * e.wAmount),0) from eIOUTran e
									 where e.wCurDateTime < convert(datetime,s.wCurDateTime) and e.wAgentCodeIn = s.wAgentCodeIn  and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn),
				s.wPreviousOutAmtHKD = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * e.wAmountHKD),0) from eIOUTran e
									 where e.wCurDateTime < convert(datetime,s.wCurDateTime) and e.wAgentCodeIn = s.wAgentCodeIn  and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn),
			     s.wPreviousOutAmt_S = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO','TSO','CWO') then 1 else -1 end) * e.wAmount),0) from eSpecialIOUTran e
									 where e.wCurDateTime < convert(datetime,s.wCurDateTime) and e.wAgentCodeIn = s.wAgentCodeIn and e.wType in ('F','Y') and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn, wCurrCode),
			  s.wPreviousOutAmt_SHKD = (select isnull(sum((case when e.wTranType in ('SO', 'IO', 'CIO','TSO','CWO') then 1 else -1 end) * e.wAmountHKD),0) from eSpecialIOUTran e
									 where e.wCurDateTime < convert(datetime,s.wCurDateTime) and e.wAgentCodeIn = s.wAgentCodeIn and e.wType in ('F','Y') and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn, wCurrCode)

	from #sTmpSpecialIouBfList s 

	update  #sTmpSpecialIouBfList set wPreviousOutAmt = isnull(wPreviousOutAmt,0), wPreviousOutAmtHKD = ISNULL(wPreviousOutAmtHKD, 0), wPreviousOutAmt_S = isnull(wPreviousOutAmt_S,0), wPreviousOutAmt_SHKD = ISNULL(wPreviousOutAmt_SHKD, 0)

	------------------------------------------------------------------------------------------------------------------------
	--select * from #sTmpSpecialIouBfList
	--select * from #sTmpSpecialIOUList
	----------------------------------------------------------------------------------------------------------------
	END


 --   --For special maker add on 2013/11/01
	------------------------------------------------------------------------------------------------------------------
	IF (@sSHRInterfaceOn ='Y') BEGIN
		
		 update s set s.wPreviousOutAmt = (isnull((select sum((case when wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * wAmount) from eIOUTran e
									 where  e.wCurDateTime >= convert(datetime,mi.wCurDateTime_Min) and e.wCurDateTime <= convert(datetime,mx.wCurDateTime_Max) and e.wAgentCodeIn = s.wAgentCodeIn and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn),0) + 
									 isnull((select sum((case when wTranType in ('SO', 'IO', 'CIO','TSO','CWO') then 1 else -1 end) * wAmount) from eSpecialIOUTran e
									 where  e.wCurDateTime >= convert(datetime,mi.wCurDateTime_Min) and e.wCurDateTime <= convert(datetime,mx.wCurDateTime_Max) and e.wAgentCodeIn = s.wAgentCodeIn  and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn),0) + bf.wPreviousOutAmt + bf.wPreviousOutAmt_S)
		from #sTmpSpecialIOUList s 
		left join  (Select wAgentCodeIn,min(wCurDateTime) as wCurDateTime_Min, wCurrCode from #sTmpSpecialIOUList group by wAgentCodeIn, wCurrCode) as  mi on mi.wAgentCodeIn = s.wAgentCodeIn 
		right join  (Select wAgentCodeIn,wCurDateTime as wCurDateTime_Max,wRefNo, wCurrCode from #sTmpSpecialIOUList group by wAgentCodeIn,wRefno,wCurDateTime, wCurrCode) as  mx 
          on  mx.wAgentCodeIn = s.wAgentCodeIn and mx.wCurDateTime_Max = s.wCurDateTime and mx.wRefNo =s.wRefNo and mx.wCurrCode = s.wCurrCode
		inner join  #sTmpSpecialIouBfList bf on s.wAgentCodeIn = bf.wAgentCodeIn and bf.wCurrCode = s.wCurrCode

		update s set s.wPreviousOutAmtHKD = (isnull((select sum((case when wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * wAmountHKD) from eIOUTran e
									 where  e.wCurDateTime >= convert(datetime,mi.wCurDateTime_Min) and e.wCurDateTime <= convert(datetime,mx.wCurDateTime_Max) and e.wAgentCodeIn = s.wAgentCodeIn and e.wCurrCode = s.wCurrCode
									 group by e.wAgentCodeIn),0) + 
									 isnull((select sum((case when wTranType in ('SO', 'IO', 'CIO','TSO','CWO') then 1 else -1 end) * wAmountHKD) from eSpecialIOUTran e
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
	
		Insert into #MarkerListTran
		SELECT 
				comp.wCName, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentCName,isnull(mc.wCustCName,'') as wBorrower, 
				iou.wCurDateTime, iou.wRefNo, iou.wAmount, iou.wAmountHKD, s.wTotSetAmt, s.wTotSetAmtHKD,
				wOutstanding = (case 
					when s.wLastSettleDate is null then 						
						(select  tot.wPreviousOutAmt from #sTmpSpecialIOUList tot
						where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime =iou.wCurDateTime and tot.wRefNo = iou.wRefNo and tot.wTranType = iou.wTranType)						
					else						
						(select tot.wPreviousOutAmt from #sTmpSpecialIOUList tot
						where (tot.wAgentCodeIn = s.wAgentCodeIn and tot.wCurDateTime = s.wCurDateTime AND tot.wRefNo = s.wRefNo and tot.wTranType = s.wTranType))
					end ),
				wOutstandingHKD = (case 
					when s.wLastSettleDate is null then 						
						(select  tot.wPreviousOutAmtHKD from #sTmpSpecialIOUList tot
						where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime =iou.wCurDateTime and tot.wRefNo = iou.wRefNo and tot.wTranType = iou.wTranType)						
					else						
						(select tot.wPreviousOutAmtHKD from #sTmpSpecialIOUList tot
						where (tot.wAgentCodeIn = s.wAgentCodeIn and tot.wCurDateTime = s.wCurDateTime AND tot.wRefNo = s.wRefNo and tot.wTranType = s.wTranType))
					end ),
				
				(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
						else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
				iou.wTranType, 
				(CASE WHEN REPLACE(iou.wTranType, 'R', 'O') = 'CIO' THEN N'公司 U'	 
					  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'IO' THEN N'IOU'
					  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'TSO' THEN N'暫存'
					  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'CWO' THEN N' 客人未取'
					  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'SO' THEN N'股本'ELSE iou.wTranType END) as wTranTypeDesc,
				iou.wRemark,	
				(case when s.wLastSettleDate is not null then s.wLastSettleDate else iou.wCurDateTime end) as wLastSettleDate,	
				usr.wCName as wGuarantor,ag.wSort1, ag.wSort2, ag.wSort3, iou.wCurrCode as wCurrCode
			FROM
				eSpecialIOUTran iou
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
			And exists (Select * from #taSpecialRtnList where wAgentCodeIn = iou.wAgentCodeIn and wRefNo = iou.wRefNo and wCurDateTime = iou.wCurDateTime)
			and ag.wType ='AGENT' 
		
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
			wAmountHKD,
			wTotSetAmt ,
			wTotSetAmtHKD,
			wOutstanding ,
			wOutstandingHKD,
			wParentAgent,
			wTranType ,
			wTranTypeDesc,
			wRemark ,
			wLastSettleDate ,
			wGuarantor,
			wCurrCode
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
