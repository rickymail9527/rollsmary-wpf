SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	欠前消費報表(連下線)
*/

CREATE PROCEDURE [dbo].[spqGetExpenseBF_Sum]
(
	/*
		exec [spqGetExpenseBF_Sum] '1000010180', '2014', '10', '', 'mac01'
		exec [spqGetExpenseBF_Sum] '1000010180', '2014', '10', 'ZA', 'mac01'
		exec [spqGetExpenseBF_Sum] '1000010180', '2014', '11', '', 'aust01'
	*/
	@pAgentCodeIn varchar(14),
	@pYear varchar(4), 
	@pMonth varchar(2),	
	@pLineGrp nvarchar(10),
	@pLocationGrp varchar(15)=''
)
AS
BEGIN
	SET NOCOUNT ON
	--DECLARE @sBFList TABLE
 --   (	
 --       wAgentCodeIn varchar(14),
 --       wAgentCode nvarchar(20),        
 --       wAgentName nvarchar(30),
 --       wInAmt NUMERIC(18,4) default 0,
 --       wTotSetAmt NUMERIC(18,4) default 0,
 --       wBalAmt NUMERIC(18,4) default 0,
 --       wYearMth varchar(6),        
 --       wRemark nvarchar(150),
 --       wBFYearMth varchar(6),
 --       wBFRID bigint,
 --       wSettleRID bigint,
	--	wAgentCode_Display nvarchar(30)
 --   );	

 --DECLARE @tmp TABLE
 --(
	--	wAgentCodeIn varchar(14),
	--    wAgentCode nvarchar(20),        
	--	wAgentCode_Display nvarchar(30),
	--    wCName nvarchar(30),
 --     wInAmt NUMERIC(18,4) default 0,
 --     wTotSetAmt NUMERIC(18,4) default 0,
	--	wCurBalAmt NUMERIC(18,4) default 0,
	--    wBalAmt NUMERIC(18,4) default 0,
	--    wYearMth varchar(150),
	--	wCurrCode varchar(3)
 --);
 --SELECT * FROM @tmp return;
	DECLARE @pHidenYearMth  varchar(6)=@pYear+@pMonth
	--DECLARE @pCutYear nvarchar(4) 
	--DECLARE @pCutMonth nvarchar(2)
    DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
	DECLARE @sAgentLevel int

	--IF (@pMonth=1) BEGIN
	--	SET @pCutYear=@pYear-1
	--	SET @pCutMonth='12'
	--END
	--ELSE BEGIN
	--	SET @pCutMonth=@pMonth-1
	--	SET @pCutYear=@pYear
	--END
	--SET @pHidenYearMth  =@pCutYear+@pCutMonth

	--Select @pYear,@pMonth
	Select  @sAgentLevel=wAgentLevel from mAgentLevel where wAgentCodeIn=wLvlAgentCodeIn and wAgentCodeIn=@pAgentCodeIn
	Set @sAgentLevel=@sAgentLevel+1

	Create table #TmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wAgentLevel int
	);
			Insert #TmpLevelList
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, wAgentLevel From mAgentLevel vs
				Where (wEffectYearMth <= @pYear+@pMonth And (wExpireYearMth ='' Or wExpireYearMth >= @pYear+@pMonth)) And wLvlAgentCodeIn = @pAgentCodeIn 

	-----------------------------------------------------------------------------------------
	declare @sEndDate datetime;
	--Select @sEndDate=wEndDate From mSettlePeriod Where wCompNo =10 And wYear + wMonth = @pYear+@pMonth ;
	--------------------------------------------------------------------------------------
	-- Get Line Group Info
	Declare @sInclude smallint
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYear + @pMonth, '') Where wLineGrp != '';		
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END
 --select * from @sLineGrpLst	
/********************/
	--------------------------------------------------------------------------------------

	--Insert into @sBFList					
	Select  ag.wAgentCodeIn,ag.wAgentCode,ag.wAgentCode_Display,ag.wCName,e.wCurrCode,
		Case when (p.wYear = @pYear and p.wMonth =@pMonth) Then 0 else
		isnull(e.wInAmt,0) End as wInAmt,
		Case when (p.wYear = @pYear and p.wMonth =@pMonth) Then 0 else
		isnull(s.wTotSetAmt,0) End as wTotSetAmt,
		Case when (p.wYear = @pYear and p.wMonth =@pMonth) Then (isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)) else 0 end as wCurBalAmt,
		(isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)) as wBalAmt,
		p.wYear+p.wMonth as wYearMth
		Into #BFList
		From eBFTran e 
			inner join mCompany c on c.wCompNo = e.wCompNo
			inner join mSettlePeriod p on e.wPeriodCodeIn = p.wPeriodCodeIn 
			inner join mSettlePeriod p1 on e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
			inner join mSettlePeriod pg on pg.wCompNo=e.wCompNo AND pg.wCageCodeIn = e.wCageCodeIn And pg.wYear=@pYear And pg.wMonth=@pMonth
			--AND  (pg.wYear < @pYear Or (pg.wYear = @pYear And pg.wMonth <=@pMonth))		
			LEFT join mAgentLevel as ml on e.wAgentCodeIn=ml.wAgentCodeIn and ml.wAgentLevel=@sAgentLevel 
			LEFT join mAgent ag on ml.wLvlAgentCodeIn = ag.wAgentCodeIn 
			--inner join #TmpLevelList as v on e.wAgentCodeIn=ag.wAgentCodeIn

			left Join
				(Select bs.wBFRID, SUM(bs.wAmount) as wTotSetAmt 
				from eBFTranSettle bs 
					inner join eBFTran m on bs.wSettleRID = m.RowID 
					inner join mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 					
					LEFT join mAgentLevel as ml on m.wAgentCodeIn=ml.wAgentCodeIn and ml.wAgentLevel=@sAgentLevel 
					LEFT join mAgent ag on ml.wLvlAgentCodeIn = ag.wAgentCodeIn 
				where (wYear < @pYear Or (wYear = @pYear And wMonth <=@pMonth))		
					and m.wAgentCodeIn in (select wAgentCodeIn from #TmpLevelList)		
				Group by bs.wBFRID 
				) as s on s.wBFRID = e.RowID 
			Left Join @sLineGrpLst g on g.wLineGrp In (ag.wLineGrp, ag.wViewGrp)
		Where e.wActionType='' And wItemGrp = 'BFEXP' And c.wLocationGrp = @pLocationGrp
			And (p1.wYear < @pYear Or (p1.wYear = @pYear And p1.wMonth <=@pMonth))
			And (e.wStatus = 'O' or e.wLastSettleDate is null or e.wLastSettleDate > pg.wEndDate )
			And (isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0))<>0
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			And e.wAgentCodeIn in (select wAgentCodeIn from #TmpLevelList)		
			And e.wAgentCodeIn!=@pAgentCodeIn;

	-----------------------------------------------------------------------------------------
	Select wAgentCodeIn,wAgentCode,wAgentCode_Display,wCName,wCurrCode,
		Left((SELECT wYearMth + ' / '
				FROM #BFList Bl2
				WHERE Bl1.wAgentCodeIn = Bl2.wAgentCodeIn AND Bl1.wCurrCode = Bl2.wCurrCode
				Group by wYearMth
				ORDER BY wYearMth 
				FOR XML PATH('') ),	Len((SELECT wYearMth + ' / '
				FROM #BFList Bl2
				WHERE Bl1.wAgentCodeIn = Bl2.wAgentCodeIn AND Bl1.wCurrCode = Bl2.wCurrCode
				Group by wYearMth
				ORDER BY wYearMth 
				FOR XML PATH('') ))-2) AS wYearMth,
				sum(wInAmt) as wInAmt,sum(wTotSetAmt) as wTotSetAmt,sum(wCurBalAmt) as wCurBalAmt, sum(wBalAmt)as wBalAmt 
		Into #BFListResult
		from #BFList Bl1 
		group by wAgentCodeIn,wAgentCode,wAgentCode_Display,wCName,wYearMth,wCurrCode 
		order by wAgentCodeIn,wYearMth,wCurrCode DESC

	Select wAgentCodeIn,wAgentCode,wAgentCode_Display,wCName,wCurrCode,Replace (Replace (wYearMth,' / ' + @pHidenYearMth,'' ),@pHidenYearMth,'') as wYearMth,sum(wInAmt) as wInAmt,
			sum(wTotSetAmt) as wTotSetAmt,sum(wCurBalAmt) as wCurBalAmt, sum(wBalAmt)as wBalAmt 
		from #BFListResult 
		group by wAgentCodeIn,wAgentCode,wAgentCode_Display,wCName,wYearMth,wCurrCode 
		order by wAgentCodeIn,wYearMth,wCurrCode DESC

	IF OBJECT_ID('tempdb..#TmpLevelList') IS NOT NULL
		DROP TABLE #TmpLevelList
	
END

SET ANSI_NULLS ON





GO
