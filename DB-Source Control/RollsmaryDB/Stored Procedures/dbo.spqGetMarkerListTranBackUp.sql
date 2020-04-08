SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸還款列表
*/
CREATE PROCEDURE [dbo].[spqGetMarkerListTranBackUp]
(
	/*
		exec spqGetMarkerListTran '', 'N', '10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90', '08/01/2012', '08/30/2012', '', ''
		exec spqGetMarkerListTran '1000010180', 'N', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '10/01/2013', '10/30/2013', '', ''
	*/
	@pAgentCodeIn	    as			varchar(14) = null,
	@pShowSubLevel      AS			varchar(1) = null,  -- Y = 下線 / N = 單一
    @pCompNo			AS			NVARCHAR(200) = NULL,
	@pFDate				as			datetime = null,
	@pTDate				as			datetime = null,
	@pRefNo				AS			VARCHAR(15) = NULL,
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
		rAgentCodeIn	VARCHAR(14)
	) 

	create table #taRtnList(
		wAgentCodeIn	varchar(14),
		wRefNo			varchar(15),
		wLastSettleDate datetime,
		wTotSetAmt		float )
	
	create table #taSpecialRtnList(
		wAgentCodeIn	varchar(14),
		wRefNo			varchar(15),
		wLastSettleDate datetime,
		wTotSetAmt		float )
		
    Create table #sTmpIOUList (		
		wAgentCodeIn varchar(14),
		wCurDateTime datetime,
		wTranType varchar(5),
		wAmount float
	);

	Create table #sTmpSpecialIOUList (		
		wAgentCodeIn varchar(14),
		wCurDateTime datetime,
		wTranType varchar(5),
		wAmount float
	);
    
    Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	Create table #MarkerListTran(
		wCName nvarchar(30),
		wAgentCode nvarchar(18),
		wAgentCode_Display nvarchar(40),
		wAgentCName nvarchar(40),
		wBorrower nvarchar(100),
		wCurDateTime datetime,
		wRefNo varchar(15),
		wAmount float,
		wTotSetAmt float,		
		wOutstanding float,
		wParentAgent nvarchar(51),
		wTranType varchar(5),
		wTranTypeDesc nvarchar(50),
		wRemark nvarchar(500),
		wLastSettleDate datetime,
		wGuarantor nvarchar(30),
		wSort1 nvarchar(30),
		wSort2 nvarchar(30),
		wSort3 nvarchar(30)
	);
	--Declare  @MarkerListTran table(
	--	wCName nvarchar(30),
	--	wAgentCode varchar(18),
	--	wAgentCode_Display nvarchar(40),
	--	wAgentCName nvarchar(40),
	--	wBorrower nvarchar(100),
	--	wCurDateTime datetime,
	--	wRefNo nvarchar(15),
	--	wAmount float,
	--	wTotSetAmt float,		
	--	wOutstanding float,
	--	wParentAgent nvarchar(51),
	--	wTranType nvarchar(5),
	--	wTranTypeDesc nvarchar(50),
	--	wRemark nvarchar(500),
	--	wLastSettleDate datetime,
	--	wGuarantor nvarchar(30)
	--	--wSort1 nvarchar(30),
	--	--wSort2 nvarchar(30),
	--	--wSort3 nvarchar(30)
	--)
    ---------------------------------------------------------------------------------------------------	
    Declare @sAgentCount int, @sEndDateTime as datetime
	declare @sYearMth varchar(6), @sDefaltMainCompNo int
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
	insert into #taRtnList (wAgentCodeIn, wRefNo, wLastSettleDate, wTotSetAmt )
		select iou.wAgentCodeIn, iou.wRefNo, iou.wCurDateTime as wLastSettleDate, isnull(iou.wAmount,0)
			from eIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join #sCompList c on c.wCompNo = iou.wCompNo
			where wTranType in ('SR', 'IR', 'CIR','PR')
			AND
				convert(date, iou.wCurDateTime) between @pFDate and @pTDate 
			AND
    			(@pRefNo = '' OR iou.wRefNo = @pRefNo) 
			--AND
   -- 			(@pAgentCodeIn = '' or
			--	(@pShowSubLevel = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or
			--	(@pShowSubLevel = 'Y' and iou.wAgentCodeIn IN 
			--		(SELECT l.wAgentCodeIn FROM mAgentLevel l
			--			WHERE l.wLvlAgentCodeIn = @pAgentCodeIn 
			--			And l.wEffectYearMth <= SUBSTRING(iou.wPeriodCodeIn,4,6) 
			--			And (l.wExpireYearMth='' or l.wExpireYearMth>=  SUBSTRING(iou.wPeriodCodeIn,4,6)) )))
   
	-- found those unsettled iou but not paid within the selected period
	;with OsIOU as (
		select iou.* -- iou.wAgentCodeIn, iou.wRefNo
			from eIOUTran iou
				inner join #sTmpLevelList v on v.wAgentCodeIn=iou.wAgentCodeIn
				inner join #sCompList c on c.wCompNo = iou.wCompNo
			where iou.wTranType in ('SO', 'IO', 'CIO','PO')
			and
		 		(iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pFDate)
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
			-- found those unsettled iou but not paid within the selected period
	insert into #taRtnList (wAgentCodeIn, wRefNo, wLastSettleDate, wTotSetAmt )	
		select os.wAgentCodeIn, os.wRefNo, 
				rtn.wCurDateTime as wLastSettleDate, 
				isnull(rtn.wAmount,0) as wTotSetAmt
			from OsIOU os
				left join (
					select a.wAgentCodeIn, a.wRefNo, a.wCurDateTime, a.wAmount  
					from eIOUTran a 
					where wCurDateTime = (
						select max(b.wCurDateTime)
						from eIOUTran b
						where b.wTranType in ('SR', 'IR', 'CIR','PR') and convert(date, b.wCurDateTime) < @pFDate 
						and b.wAgentCodeIn = a.wAgentCodeIn
						and b.wRefNo = a.wRefNo ) 
					) as rtn on os.wAgentCodeIn = rtn.wAgentCodeIn and os.wRefNo=rtn.wRefNo 	

	--- Special Marker
	IF (@sSHRInterfaceOn ='Y') BEGIN
		insert into #taSpecialRtnList (wAgentCodeIn, wRefNo, wLastSettleDate, wTotSetAmt )
			select iou.wAgentCodeIn, iou.wRefNo, iou.wCurDateTime as wLastSettleDate, isnull(iou.wAmount,0)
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
				and
		 			(iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pFDate)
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
		insert into #taSpecialRtnList (wAgentCodeIn, wRefNo, wLastSettleDate, wTotSetAmt )	
			select os.wAgentCodeIn, os.wRefNo, 
					rtn.wCurDateTime as wLastSettleDate, 
					isnull(rtn.wAmount,0) as wTotSetAmt
				from OSSpecialIOU os
					left join (
						select a.wAgentCodeIn, a.wRefNo, a.wCurDateTime, a.wAmount  
						from eIOUTran a 
						where wCurDateTime = (
							select max(b.wCurDateTime)
							from eIOUTran b
							where b.wTranType in ('SR', 'IR', 'CIR','PR') and convert(date, b.wCurDateTime) < @pFDate 
							and b.wAgentCodeIn = a.wAgentCodeIn
							and b.wRefNo = a.wRefNo ) 
						) as rtn on os.wAgentCodeIn = rtn.wAgentCodeIn and os.wRefNo=rtn.wRefNo 	
	END

	-- get iou which relate base on taRtnList
	--- Normal Marker
	insert into #sTmpIOUList
		Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmount from eIOUTran e
			inner join #taRtnList r on r.wAgentCodeIn=e.wAgentCodeIn And r.wRefNo=e.wRefNo
	--- Special Marker
	IF (@sSHRInterfaceOn ='Y') BEGIN
		insert into #sTmpSpecialIOUList
			Select distinct e.wAgentCodeIn, e.wCurDateTime, e.wTranType, e.wAmount from eSpecialIOUTran e
				inner join #taRtnList r on r.wAgentCodeIn=e.wAgentCodeIn And r.wRefNo=e.wRefNo
			Where e.wType In ('F','Y')
	END

	--
	-- Normal Marker
	Insert into #MarkerListTran
	SELECT 
			comp.wCName, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentCName,isnull(mc.wCustCName,'') as wBorrower, 
			iou.wCurDateTime, iou.wRefNo, iou.wAmount, s.wTotSetAmt,
			wOutstanding = (case 
				when s.wLastSettleDate is null then 
					(select sum((case when tot.wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * tot.wAmount) from #sTmpIOUList tot
						where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime<=iou.wCurDateTime)
				else
					(select sum((case when tot.wTranType in ('SO', 'IO', 'CIO','PO') then 1 else -1 end) * tot.wAmount) from #sTmpIOUList tot
						where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime<=s.wLastSettleDate)
				end ),
			--iou.wAmount - s.wTotSetAmt as wOutstanding,
			--(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode 
			--		else agParent.wAgentCode + '/' + agParent.wCName end) as wParentAgent,
			(case when agParent.wAgentCode = agParent.wCName then agParent.wAgentCode_Display 
					else agParent.wAgentCode_Display + '/' + agParent.wCName end) as wParentAgent,
			iou.wTranType, 
			(CASE WHEN REPLACE(iou.wTranType, 'R', 'O') = 'CIO' THEN N'公司 U'	 
				  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'IO' THEN N'IOU'
				  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'SO' THEN N'股本' 
				  WHEN REPLACE(iou.wTranType, 'R', 'O') = 'PO' THEN N'Poker Marker' ELSE iou.wTranType END) as wTranTypeDesc,
			iou.wRemark,	
			(case when s.wLastSettleDate is not null then s.wLastSettleDate else iou.wCurDateTime end) as wLastSettleDate,	
			usr.wCName as wGuarantor,ag.wSort1, ag.wSort2, ag.wSort3
		FROM
			eIOUTran iou
			inner join #taRtnList s on ((s.wAgentCodeIn = iou.wAgentCodeIn and s.wRefNo = iou.wRefNo) )--or iou.wLastSettleDate is null)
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
			iou.wTranType in ('SO', 'IO', 'CIO','PO')
		--AND
		--	s.wLastSettleDate is not null and s.wLastSettleDate between @pFDate and @pTDate 
		AND
			((@pLineGrp = '' AND not exists 
				(select * from #TmpExcludeAgentLst t 
					where t.rAgentCodeIn = iou.wAgentCodeIn and t.rCompNo = iou.wCompNo))
				OR ag.wLineGrp = @pLineGrp)
		And	(iou.wTranType In ('IO','CIO','PO') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
    --ORDER BY
    --	ag.wSort1, ag.wSort2, ag.wSort3, wLastSettleDate, wRefNo

	--- Special Marker
	IF (@sSHRInterfaceOn ='Y') BEGIN
		Insert into #MarkerListTran
		SELECT 
				comp.wCName, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentCName,isnull(mc.wCustCName,'') as wBorrower, 
				iou.wCurDateTime, iou.wRefNo, iou.wAmount, s.wTotSetAmt,
				wOutstanding = (case 
					when s.wLastSettleDate is null then 
						(select sum((case when tot.wTranType in ('SO', 'IO', 'CIO','TSO') then 1 else -1 end) * tot.wAmount) from #sTmpSpecialIOUList tot
							where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime<=iou.wCurDateTime)
					else
						(select sum((case when tot.wTranType in ('SO', 'IO', 'CIO','TSO') then 1 else -1 end) * tot.wAmount) from #sTmpSpecialIOUList tot
							where tot.wAgentCodeIn=iou.wAgentCodeIn and tot.wCurDateTime<=s.wLastSettleDate)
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
				inner join #taSpecialRtnList s on ((s.wAgentCodeIn = iou.wAgentCodeIn and s.wRefNo = iou.wRefNo) )--or iou.wLastSettleDate is null)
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
		ORDER BY
    	wSort1, wSort2,wSort3, wLastSettleDate, wRefNo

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
	IF OBJECT_ID('tempdb..#MarkerListTran') IS NOT NULL
		DROP TABLE #MarkerListTran
END




GO
