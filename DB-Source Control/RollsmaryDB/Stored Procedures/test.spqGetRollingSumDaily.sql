SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------------------------------
/* 
	轉碼日報表

	Note :
	if ShowSubLevel is 'Y' must input the agentcode
	
	if AgentLevel = 0 ,
	-	allow to select AgentCode
	-   AgentCode not allow empty
	-	ShowSubLevel allow N & Y

	if AgentLevel is 1 or 2
	-	allow to select AgentCode
	-	showSubLevel must be 'G'

	if AgentLevel is 3 or 4
	-	allow to select AgentCode
	-	showSubLevel can be 'N' or 'G'
*/

CREATE PROCEDURE [test].[spqGetRollingSumDaily]
(	
-- AgentLevel =0
	-- exec spqGetRollingSumDaily 0, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '09/02/2012', 'Y', '', 'Y'
	-- exec spqGetRollingSumDaily 0, '1000010180', '', 'Y', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '09/02/2012', 'N', '', 'N'	
-- AgentLevel >0 
	-- exec spqGetRollingSumDaily 3, '', '', 'N', '10,15,16,18,19,21,22,23,24,25,26,27,28,40,50,60,70,80,90,95', '09/02/2012', 'Y', '', 'N'
	-- exec spqGetRollingSumDaily 3, '1000047030', '', 'G', '10,15,16,18,19,21,22,23,24,25,26,27,28,40,50,60,70,80,90,95', '04/29/2014', 'Y', '', 'N'
	-- exec spqGetRollingSumDaily 1, '', '', 'G', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '09/02/2012', 'Y', '', 'N'
	-- exec spqGetRollingSumDaily 1, '', '', 'G', '10,15,16,18,19,21,22,23,24,25,26,27,28,40,50,60,70,80,90,95', '09/02/2012', 'Y', '', 'N'
	@pAgentLevel		as	nvarchar(2) ,		-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pAgentCodeIn		AS	varchar(18),       -- (available if @pAgentLevel = 0 else set empty)
	@pShowLineGrp		AS  nvarchar(10),		-- 只顯示 one line Group (A-Z)
	@pShowSubLevel      AS	nvarchar(1),		-- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
    @pCompNo			AS	nvarchar(200) ,    
    @pDate				AS	datetime = NULL,
	@pIncludeOthLineGrp AS nvarchar(1),			-- Include Other Line Group Counter (Y/N)
	@pLineGrp			AS	nvarchar(10),
	@pGroupByCardCode	AS nvarchar(1)			-- Whether group by card code (Y) or not (N)
)
AS
BEGIN
	SET NOCOUNT ON
	create table #sCompList
	(
		wCompNo Int
	);

	--DECLARE @sRollList TABLE
 --   (		
	--	RecType nvarchar(2),		
	--	wCompNo int,
	--	wCompName nvarchar(30),
	--	wAgentCodeIn varchar(18),
	--	wAgentCode nvarchar(20),
	--	wAgentCName nvarchar(30),
	--	wLineGrp nvarchar(10),
	--	wSort1 nvarchar(20),
	--	wSort2 nvarchar(20),
	--	wSort3 nvarchar(20),		
	--	wDayCashRollS NUMERIC(22,4) default 0, 
	--	wDayCashRollC NUMERIC(22,4) default 0, 
	--	wDayIOURoll NUMERIC(22,4) default 0, 
	--	wDayCIOURoll NUMERIC(22,4) default 0, 
	--	wDayTotRollAmt NUMERIC(22,4) default 0,
	--	wMthCashRollS NUMERIC(22,4) default 0, 
	--	wMthCashRollC NUMERIC(22,4) default 0, 
	--	wMthIOURoll NUMERIC(22,4) default 0, 
	--	wMthCIOURoll NUMERIC(22,4) default 0, 
	--	wMthTotRollAmt NUMERIC(22,4) default 0
 --   );
 
	Create table #sRollList (
		wRowID int IDENTITY(1,1) NOT NULL,
		wCompNo int,
		wAgentCodeIn varchar(18),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wLineGrp nvarchar(10),
		wDayCashRollS NUMERIC(22,4) default 0,		-- Daily Rolling Amount
		wDayCashRollC NUMERIC(22,4) default 0,
		wDayIOURoll NUMERIC(22,4) default 0,
		wDayCIOURoll NUMERIC(22,4) default 0,
        wDayTotRollAmt NUMERIC(22,4) default 0,
		wMthCashRollS NUMERIC(22,4) default 0,		-- Month Rolling Amount
		wMthCashRollC NUMERIC(22,4) default 0,
		wMthIOURoll NUMERIC(22,4) default 0,
		wMthCIOURoll NUMERIC(22,4) default 0,
		wMthTotRollAmt NUMERIC(22,4) default 0,
        wRecType nvarchar(2),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20)
	)
	
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(18),
		wLvlAgentCodeIn varchar(18),
		wShareLevel int,
		wLevel int
	)

	Create table #sTmpLevelListOwn (		
		wAgentCodeIn varchar(18),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wShareLevel int,
		wLineGrp nvarchar(10)
	)

   	Declare @taExcludeAgentLst table 
	(
		wRowID int IDENTITY(1,1) NOT NULL primary key,
		rCompNo			INT,
		rAgentCodeIn	NVARCHAR(20),
		unique (rCompNo, rAgentCodeIn)
	) 

	declare @sStartDate datetime, @sYearMth nvarchar(6)
	declare @sDefaltMainCompNo int

	SET @pDate = cast(floor(cast(@pDate as NUMERIC(18,4))) as datetime)
	-------------------------------------------------------------------------------
	SET @sDefaltMainCompNo=(Select wCompNo From mCompany Where wMain=1)	
	----
	IF (@pIncludeOthLineGrp = 'N') begin
		Insert into @taExcludeAgentLst (rAgentCodeIn,rCompNo)
			select rAgentCodeIn, rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
	END
	----
    Insert into #sCompList Select item from dbo.fnSplit(@pCompNo, ',');
    Delete from #sCompList Where wCompNo is null
	-------------------------------------------------------------------------------
	select @sStartDate=wStartDate, @sYearMth = wYear + wMonth from mSettlePeriod 
			where wCompNo = @sDefaltMainCompNo and @pDate between wStartDate and wEndDate 
	
	-- SHR_MODE ----------------------------------------------------------------
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    DECLARE @sSHRMode VARCHAR(1) = 'N'
   	SELECT @sSHRMode = wValue FROM mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL'    	
	--
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' OR (@pAgentLevel=1 AND @sSHRMode = 'Y') BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END    
    ----------------------------------------------------------------------------

    ----------------------------------------------------------------------------    
	if @pAgentLevel = 0 begin
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as mAgentLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn,@pAgentLevel,'Y') vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
				where
				((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
				(@pShowSubLevel In ('Y','G')))

		--if (@pAgentCodeIn = '') begin
		--	Insert #sTmpLevelList 
		--		Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wShareLevel, 0 From mAgentLevel vs
		--		Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth))And
		--				((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
		--				@pShowSubLevel In ('Y','G'))
		--end
		--else begin
		--	IF (@sSHRInterfaceOn = 'Y') BEGIN -- SHR_MODE
		--		Insert into #sTmpLevelList
		--			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as wLevel
		--			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn,'Y') vs 					
		--				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
		--			 where
		--				((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn And vs.wLvlAgentCodeIn = @pAgentCodeIn) Or
		--				(@pShowSubLevel In ('Y','G') And vs.wLvlAgentCodeIn = @pAgentCodeIn))
		--	END
		--	ELSE BEGIN
		--		Insert #sTmpLevelList
		--			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wShareLevel, 0  From mAgentLevel vs
		--			Where (wEffectYearMth <= @sYearMth And (wExpireYearMth ='' Or wExpireYearMth >= @sYearMth)) And
		--					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
		--					(@pShowSubLevel In ('Y','G') And wLvlAgentCodeIn = @pAgentCodeIn))
		--	END
		--end        
		Insert #sTmpLevelListOwn
			Select vs.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, vs.wShareLevel, m.wLineGrp
				From mAgentLevel vs
					Left Join mAgent m on m.wAgentCodeIn = vs.wAgentCodeIn 
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
						vs.wAgentCodeIn = vs.wLvlAgentCodeIn
	end
	else begin
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0, wLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn,@pAgentLevel,'Y') vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
				where wLevel = @pAgentLevel And
				((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
				(@pShowSubLevel In ('Y','G')))
		--if (@pAgentCodeIn = '') begin
		--	IF (@sSHRInterfaceOn = 'Y') BEGIN -- SHR_MODE
		--		Insert into #sTmpLevelList
		--			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0, vs.wLevel as wLevel
		--			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','','','Y') vs
		--			Where wLevel = @pAgentLevel And
		--				((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or 
		--				@pShowSubLevel In ('Y','G'))
		--	END
		--	ELSE BEGIN
		--		Insert #sTmpLevelList 
		--			Select wAgentCodeIn, wLvlAgentCodeIn, 0, wLevel From dbo.fnGetLevelList(null, @sYearMth, 'N', 'Y') 
		--			Where wLevel = @pAgentLevel And
		--					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn) Or 
		--					@pShowSubLevel In ('Y','G'))
		--	END
		--end
		--else begin
		--	IF (@sSHRInterfaceOn = 'Y') BEGIN -- SHR_MODE
		--		Insert into #sTmpLevelList
		--			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0, wLevel as wLevel
		--			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn,'Y') vs
		--			Where vs.wLevel = @pAgentLevel And
		--				((@pShowSubLevel = 'N' And vs.wAgentCodeIn = wLvlAgentCodeIn) Or 
		--				@pShowSubLevel In ('Y','G'))
		--	END
		--	ELSE BEGIN
		--		Insert #sTmpLevelList 
		--			Select wAgentCodeIn, wLvlAgentCodeIn, 0, wLevel From dbo.fnGetLevelList(null, @sYearMth, 'N', 'Y') 
		--			Where wLevel = @pAgentLevel And
		--					((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
		--					(@pShowSubLevel In ('Y','G') And wLvlAgentCodeIn = @pAgentCodeIn))
		--	END
		--end
	end
select * from #sTmpLevelList ;return;
	-------------------------------------------------------------------------------
	-- case : 冇選擇層數
	if @pAgentLevel = 0 begin
		-- 顯示所有
		;with 
			DayRollSum as (
				Select rt.wCompNo, rt.wAgentCodeIn,
					Sum((CASE WHEN rr.wRollTypeCode = 'S' THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
					Sum((CASE WHEN rr.wRollTypeCode = 'C' THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
					Sum((CASE WHEN rr.wRollTypeCode = 'I' THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
					Sum((CASE WHEN rr.wRollTypeCode = 'CI' THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
					Sum(rr.wRollRatio) as wTotRollAmt
				From eRollTranDtl rd 
					inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
					inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
				Where rd.wDate = @pDate
				Group by rt.wCompNo, rt.wAgentCodeIn),
			----
			MthRollSum as (
				Select rt.wCompNo, rt.wAgentCodeIn,
					Sum((CASE WHEN rr.wRollTypeCode = 'S' THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
					Sum((CASE WHEN rr.wRollTypeCode = 'C' THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
					Sum((CASE WHEN rr.wRollTypeCode = 'I' THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
					Sum((CASE WHEN rr.wRollTypeCode = 'CI' THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
					Sum(rr.wRollRatio) as wTotRollAmt
				From eRollTranDtl rd 
					inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
					inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
				Where rd.wDate between @sStartDate and @pDate
				Group by rt.wCompNo, rt.wAgentCodeIn)
		----
		Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, 
				wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll, wDayTotRollAmt,
				wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll, wMthTotRollAmt, wSort1, wSort2, wSort3 )
			Select ms.wCompNo, 
				(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCodeIn ELSE m.wAgentCodeIn END) as wAgentCodeIn, 
				(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode ELSE m.wAgentCode END) as wAgentCode, 
				(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode_Display ELSE m.wAgentCode_Display END) as wAgentCode_Display, 
				(CASE WHEN @pShowSubLevel = 'G' THEN m2.wCName ELSE m.wAgentCName END) as wCName, 
				m.wLineGrp,
				isnull(ds.wCashRollS,0), isnull(ds.wCashRollC,0), isnull(ds.wIOURoll,0), isnull(ds.wCIOURoll,0), isnull(ds.wTotRollAmt,0),
				ms.wCashRollS, ms.wCashRollC, ms.wIOURoll, ms.wCIOURoll, ms.wTotRollAmt,
				(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort1 ELSE m.wSort1 END) as wSort1,
				(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort2 ELSE m.wSort2 END) as wSort2,
				(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort3 ELSE m.wSort3 END) as wSort3 
			From MthRollSum ms 
				inner Join #sTmpLevelList v on v.wAgentCodeIn = ms.wAgentCodeIn
				left join DayRollSum ds on ds.wAgentCodeIn = ms.wAgentCodeIn and ds.wCompNo=ms.wCompNo 
				Left Join #sTmpLevelListOwn m on m.wAgentCodeIn = ms.wAgentCodeIn
				Left Join mAgent m2 on m2.wAgentCodeIn = v.wLvlAgentCodeIn
			Where (@pShowLineGrp='' or m2.wLineGrp=@pShowLineGrp)
				And (v.wShareLevel is null or v.wShareLevel=m.wShareLevel)				
	end
	-- for case of AgentLevel > 0
	else begin
		-- 不包括下線
		if @pShowSubLevel ='N' begin
			;with 
				DayRollSum as (
					Select rt.wCompNo, rt.wAgentCodeIn,
						Sum((CASE WHEN rr.wRollTypeCode = 'S' THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode = 'C' THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode = 'I' THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode = 'CI' THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
						Sum(rr.wRollRatio) as wTotRollAmt
					From eRollTranDtl rd 
						inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
					Where rd.wDate = @pDate
					Group by rt.wCompNo, rt.wAgentCodeIn),
				----
				MthRollSum as (
					Select rt.wCompNo, rt.wAgentCodeIn,
						Sum((CASE WHEN rr.wRollTypeCode = 'S' THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode = 'C' THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode = 'I' THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode = 'CI' THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
						Sum(rr.wRollRatio) as wTotRollAmt
					From eRollTranDtl rd 
						inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
					Where rd.wDate between @sStartDate and @pDate
					Group by rt.wCompNo, rt.wAgentCodeIn)
			----
			Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, 
					wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll, wDayTotRollAmt,
					wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll, wMthTotRollAmt, wSort1, wSort2, wSort3)
				Select ms.wCompNo, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp,
					isnull(ds.wCashRollS,0), isnull(ds.wCashRollC,0), isnull(ds.wIOURoll,0), isnull(ds.wCIOURoll,0), isnull(ds.wTotRollAmt,0),
					ms.wCashRollS, ms.wCashRollC, ms.wIOURoll, ms.wCIOURoll, ms.wTotRollAmt,
					m.wSort1, m.wSort2, m.wSort3
				From MthRollSum ms 
					inner join #sTmpLevelList v	on v.wAgentCodeIn=ms.wAgentCodeIn
					left join DayRollSum ds on ds.wAgentCodeIn = ms.wAgentCodeIn and ds.wCompNo=ms.wCompNo 									
					Left Join mAgent m on m.wAgentCodeIn = v.wAgentCodeIn
				Where (@pShowLineGrp='' or m.wLineGrp=@pShowLineGrp)
		end		
		-- 包括下線, 不需顯示下線 (ie agent rolling amount included all sub-agent)
		else if @pShowSubLevel ='G' begin
			;with 
				DayRollSum as (
					Select rt.wCompNo, l.wLvlAgentCodeIn as wAgentCodeIn,
						Sum((CASE WHEN rr.wRollTypeCode = 'S' THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode = 'C' THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode = 'I' THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode = 'CI' THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
						Sum(rr.wRollRatio) as wTotRollAmt
					From eRollTranDtl rd 
						inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
						--inner join mAgentLevel l on l.wAgentCodeIn = rt.wAgentCodeIn 
							--and l.wEffectYearMth <= @sYearMth And (l.wExpireYearMth='' or l.wExpireYearMth>= @sYearMth)
						inner join #sTmpLevelList l on l.wAgentCodeIn = rt.wAgentCodeIn
					Where rd.wDate = @pDate
					Group by rt.wCompNo, l.wLvlAgentCodeIn ),
				----
				MthRollSum as (
					Select rt.wCompNo, l.wLvlAgentCodeIn as wAgentCodeIn,
						Sum((CASE WHEN rr.wRollTypeCode = 'S' THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode = 'C' THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode = 'I' THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode = 'CI' THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
						Sum(rr.wRollRatio) as wTotRollAmt
					From eRollTranDtl rd 
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
						inner join #sTmpLevelList l on l.wAgentCodeIn = rt.wAgentCodeIn
						inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
					Where rd.wDate between @sStartDate and @pDate
					Group by rt.wCompNo, l.wLvlAgentCodeIn )
			----
			Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, 
					wDayCashRollS, wDayCashRollC, wDayIOURoll, wDayCIOURoll, wDayTotRollAmt,
					wMthCashRollS, wMthCashRollC, wMthIOURoll, wMthCIOURoll, wMthTotRollAmt, wSort1, wSort2, wSort3)
				Select ms.wCompNo, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp,
					isnull(ds.wCashRollS,0), isnull(ds.wCashRollC,0), isnull(ds.wIOURoll,0), isnull(ds.wCIOURoll,0), isnull(ds.wTotRollAmt,0),
					ms.wCashRollS, ms.wCashRollC, ms.wIOURoll, ms.wCIOURoll, ms.wTotRollAmt,
					m.wSort1, m.wSort2, m.wSort3
				From MthRollSum ms
					inner join #sTmpLevelList v	on v.wAgentCodeIn=ms.wAgentCodeIn
					left join DayRollSum ds on ds.wAgentCodeIn = ms.wAgentCodeIn and ds.wCompNo=ms.wCompNo 
					Left Join mAgent m on m.wAgentCodeIn = v.wLvlAgentCodeIn
				Where (@pShowLineGrp='' or m.wLineGrp=@pShowLineGrp)
		end
	end -- end of case of AgentLevel > 0

	delete from #sRollList
		from #sRollList m 
		where m.wCompNo not in (select wCompNo from #sCompList)
		or not ((@pLineGrp = '' and not exists (select * from @taExcludeAgentLst tmp where tmp.rCompNo=m.wCompNo and tmp.rAgentCodeIn=m.wAgentCodeIn))
				or
					(m.wLineGrp =  @pLineGrp)
				)
	
	-- Output the result

		if (select count(*) from #sCompList ) > 1 begin
			Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					sum(wDayCashRollS) as wDayCashRollS, sum(wDayCashRollC) as wDayCashRollC, 
					sum(wDayIOURoll) as wDayIOURoll, sum(wDayCIOURoll) as wDayCIOURoll, sum(wDayTotRollAmt) as wDayTotRollAmt,
					sum(wMthCashRollS) as wMthCashRollS, sum(wMthCashRollC) as wMthCashRollC, 
					sum(wMthIOURoll) as wMthIOURoll, sum(wMthCIOURoll) as wMthCIOURoll, sum(wMthTotRollAmt) as wMthTotRollAmt,
					N'' as wCardCode
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
				Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode_Display, wAgentCode, wAgentCName, wLineGrp, m.wSort1, m.wSort2, m.wSort3
			union all
			Select 'S' as RecType, 0, '集團' as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					sum(wDayCashRollS), sum(wDayCashRollC), sum(wDayIOURoll), sum(wDayCIOURoll), sum(wDayTotRollAmt),
					sum(wMthCashRollS), sum(wMthCashRollC), sum(wMthIOURoll), sum(wMthCIOURoll), sum(wMthTotRollAmt),
					N'' as wCardCode
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
				group by wAgentCodeIn, wAgentCode_Display, wAgentCode, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3
			order by RecType,  m.wCompNo, wAgentCode
		end
		else begin		
			Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					sum(wDayCashRollS) as wDayCashRollS, sum(wDayCashRollC) as wDayCashRollC, 
					sum(wDayIOURoll) as wDayIOURoll, sum(wDayCIOURoll) as wDayCIOURoll, sum(wDayTotRollAmt) as wDayTotRollAmt,
					sum(wMthCashRollS) as wMthCashRollS, sum(wMthCashRollC) as wMthCashRollC, 
					sum(wMthIOURoll) as wMthIOURoll, sum(wMthCIOURoll) as wMthCIOURoll, sum(wMthTotRollAmt) as wMthTotRollAmt,
					N'' as wCardCode
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo
			Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode_Display, wAgentCode, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3
			order by  m.wCompNo, m.wSort1, m.wSort2, m.wSort3
		end
	
	--select * from @sRollList

	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sTmpLevelListown') IS NOT NULL
		DROP TABLE #sTmpLevelListown

END





GO
