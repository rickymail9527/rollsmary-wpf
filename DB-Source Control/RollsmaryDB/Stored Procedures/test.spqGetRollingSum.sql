SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/* 
	轉碼總報表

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

CREATE PROCEDURE [test].[spqGetRollingSum]
(
-- AgentLevel =0
	-- exec spqGetRollingSum 0, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '08/31/2012', '09/29/2012', '', 0, 'Y', '', 'Y'
	-- exec spqGetRollingSum 0, '1000010180', '', 'Y', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', null, null, '201302', 0, 'Y', '', 'Y'
-- AgentLevel >0 
	-- exec spqGetRollingSum 3, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '08/31/2012', '09/29/2012', '', 0, 'Y', '', 'Y'
	-- exec spqGetRollingSum 3, '1000033701', '', 'G', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', null, null, '201301', 0, 'Y', '', 'N'
	-- exec spqGetRollingSum 7, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '08/31/2012', '09/29/2012', '201301', 0, 'Y', '', 'Y'
	@pAgentLevel		as	nvarchar(2) ,		-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pAgentCodeIn		AS	varchar(18),       -- (available if @pAgentLevel = 0 else set empty)
	@pShowLineGrp		AS  nvarchar(10),		-- 只顯示 one line Group (A-Z)
	@pShowSubLevel      AS	nvarchar(1),		-- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
    @pCompNo			AS	nvarchar(200) ,    
    @pFromDate			AS	datetime = NULL,
	@pToDate			AS	datetime = NULL,
	@pYearMth			AS  nvarchar(10),
	@pRollingAmt		AS	NUMERIC(18,4),
	@pIncludeOthLineGrp AS nvarchar(1),			-- Include Other Line Group Counter (Y/N)
	@pLineGrp			AS	nvarchar(10),
	@pGroupByCardCode	AS nvarchar(1)			-- Whether group by card code (Y) or not (N)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sCompList TABLE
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
	--	wTotRollAmt NUMERIC(18,4) default 0,
	--	wCashRollS NUMERIC(18,4) default 0,
	--	wCashRollC NUMERIC(18,4) default 0,
	--	wIOURoll NUMERIC(18,4) default 0,
	--	wCIOURoll NUMERIC(18,4) default 0	  
 --   );
    
	Create table #sRollList (
		wRowID int IDENTITY(1,1) NOT NULL,
		wCompNo int,
		wAgentCodeIn varchar(18),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wLineGrp nvarchar(10),
		wYearMth nvarchar(6),
		wDate datetime,		
        wTotRollAmt NUMERIC(22,4) default 0,
		wCashRollS NUMERIC(22,4) default 0,
		wCashRollC NUMERIC(22,4) default 0,
		wIOURoll NUMERIC(22,4) default 0,
		wCIOURoll NUMERIC(22,4) default 0,
        wRecType nvarchar(2),
        wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wCardCode nvarchar(5) default N''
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
	
    Declare @sYear nvarchar(4), @sMonth nvarchar(2)
    declare @sDefaltMainCompNo int	

   	Declare @taExcludeAgentLst table 
	(
		wRowID int IDENTITY(1,1) NOT NULL primary key,
		rCompNo			INT,
		rAgentCodeIn	NVARCHAR(20),
		unique (rCompNo, rAgentCodeIn)
	) 

	-------------------------------------------------------------------------------
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);
    SET @sDefaltMainCompNo=(Select wCompNo From mCompany Where wMain=1)	
    
    IF (@pIncludeOthLineGrp = 'N') begin
		Insert into @taExcludeAgentLst (rAgentCodeIn,rCompNo)
			select rAgentCodeIn, rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
	END
	----
    Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
	Delete from @sCompList Where wCompNo is null;
	-------------------------------------------------------------------------------
	Declare @sYearMth nvarchar(6)
	if (@pYearMth <> '') begin
		Set @sYearMth = @pYearMth;
	end
	else begin
		Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo=@sDefaltMainCompNo And @pToDate between wStartDate And wEndDate
	end
	
	-- SHR_MODE ----------------------------------------------------------------	
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    DECLARE @sSHRMode VARCHAR(1) = 'N'
   	SELECT @sSHRMode = wValue FROM mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL'    	
	--
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' Or (@pAgentLevel='1' AND @sSHRMode = 'Y') BEGIN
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

		Insert #sTmpLevelListOwn
			Select vs.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, vs.wShareLevel, m.wLineGrp
				From mAgentLevel vs
					Left Join mAgent m on m.wAgentCodeIn = vs.wAgentCodeIn 
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
						vs.wAgentCodeIn = vs.wLvlAgentCodeIn and vs.wAgentCodeIn = @pAgentCodeIn
	end
	else begin
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0, wLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn,@pAgentLevel,'Y') vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
				where wLevel = @pAgentLevel And
				((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
				(@pShowSubLevel In ('Y','G')))

		Insert #sTmpLevelListOwn
			Select vs.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, vs.wShareLevel, m.wLineGrp
				From mAgentLevel vs
					Left Join mAgent m on m.wAgentCodeIn = vs.wAgentCodeIn 
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
						vs.wAgentCodeIn = vs.wLvlAgentCodeIn

	end
select * from #sTmpLevelList;return;
	-------------------------------------------------------------------------------
    -- case if YearMth is selected
	if @pYearMth <> '' begin
		if @pAgentLevel = 0 begin
			-- 顯示所有
			;with RollSum as (
				Select rt.wCompNo, rt.wAgentCodeIn, rd.wYear, rd.wMonth,
					Sum(rr.wRollRatio) as wTotRollAmt,
					Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
					Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
					Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
					Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
					rt.wCardCode
				From eRollTranDtl rd 
					inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
					inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid					
				Where rd.wYear = @sYear And rd.wMonth = @sMonth
				Group by rt.wCompNo, rt.wAgentCodeIn, rd.wYear, rd.wMonth, rt.wCardCode)
			---
			Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, 
					wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3, wCardCode)
				Select rs.wCompNo, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCodeIn ELSE m.wAgentCodeIn END) as wAgentCodeIn, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode ELSE m.wAgentCode END) as wAgentCode, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode_Display ELSE m.wAgentCode_Display END) as wAgentCode_Display, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wCName ELSE m.wAgentCName END) as wCName, 
					m.wLineGrp, 
					rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort1 ELSE m.wSort1 END) as wSort1,
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort2 ELSE m.wSort2 END) as wSort2,
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort3 ELSE m.wSort3 END) as wSort3,
					rs.wCardCode
				From RollSum rs
					inner Join #sTmpLevelList v on v.wAgentCodeIn = rs.wAgentCodeIn
					Left Join #sTmpLevelListOwn m on m.wAgentCodeIn = rs.wAgentCodeIn
					Left Join mAgent m2 on m2.wAgentCodeIn = v.wLvlAgentCodeIn
				Where (@pShowLineGrp='' or m2.wLineGrp=@pShowLineGrp)
						And (v.wShareLevel is null or v.wShareLevel=m.wShareLevel)
--select 1, * from #sRollList
		end
		-- for case of AgentLevel > 0
		else begin
			-- 不包括下線
			if @pShowSubLevel ='N' begin
				;with RollSum as (
					Select rt.wCompNo, rt.wAgentCodeIn, rd.wYear, rd.wMonth,
						Sum(rr.wRollRatio) as wTotRollAmt,
						Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
						rt.wCardCode
					From eRollTranDtl rd 
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
						inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid						
					Where rd.wYear = @sYear And rd.wMonth = @sMonth
					Group by rt.wCompNo, rt.wAgentCodeIn, rd.wYear, rd.wMonth, rt.wCardCode)
				---
				Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, 
						wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3, wCardCode)
					Select rs.wCompNo, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, 
						rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,
						m.wSort1, m.wSort2, m.wSort3, rs.wCardCode
					From RollSum rs	
						inner join #sTmpLevelList v	on v.wAgentCodeIn=rs.wAgentCodeIn
						Left Join mAgent m on m.wAgentCodeIn = v.wAgentCodeIn
					Where (@pShowLineGrp='' or m.wLineGrp=@pShowLineGrp)
			end
			-- 包括下線, 不需顯示下線 (ie agent rolling amount included all sub-agent)
			else if @pShowSubLevel ='G' begin
				;with RollSum as (
					Select rt.wCompNo, rt.wAgentCodeIn, rd.wYear, rd.wMonth,
						Sum(rr.wRollRatio) as wTotRollAmt,
						Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
						rt.wCardCode
					From eRollTranDtl rd 
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
						inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
					Where rd.wYear = @sYear And rd.wMonth = @sMonth
					Group by rt.wCompNo, rt.wAgentCodeIn, rd.wYear, rd.wMonth, rt.wCardCode)
				---
				Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, 
						wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3, wCardCode)
					Select rs.wCompNo, v.wLvlAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, 
						rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,
						m.wSort1, m.wSort2, m.wSort3, rs.wCardCode
					From RollSum rs
						inner join #sTmpLevelList v	on v.wAgentCodeIn=rs.wAgentCodeIn
						Left Join mAgent m on m.wAgentCodeIn = v.wLvlAgentCodeIn
					Where (@pShowLineGrp='' or m.wLineGrp=@pShowLineGrp)
			end
            
			-- SHR_MODE ----------------------------------------------------------------
			-- Regroup the Amount by mAgentGroup
			--IF @pAgentLevel = 1 AND @sSHRMode = 'Y' BEGIN  
			--	SELECT
			--		r.wCompNo, 
			--		ISNULL(ag.wAgentCodeIn_Grp, r.wAgentCodeIn) AS wAgentCodeIn,
			--		wAgentCode = ISNULL(a.wAgentCode, r.wAgentCode), 
			--		wAgentCode_Display = ISNULL(a.wAgentCode_Display, r.wAgentCode_Display), 
			--		wAgentCName = ISNULL(a.wCName, r.wAgentCName), 
			--		wLineGrp = ISNULL(a.wLineGrp, r.wLineGrp),
   --                 wTotRollAmt = SUM(wTotRollAmt),
			--		wCashRollS = SUM(wCashRollS), wCashRollC = SUM(wCashRollC), 
			--		wIOURoll = SUM(wIOURoll), wCIOURoll = SUM(wCIOURoll), 
			--		wSort1 = ISNULL(a.wSort1, r.wSort1), 
			--		wSort2 = ISNULL(a.wSort2, r.wSort2), 
			--		wSort3 = ISNULL(a.wSort3, r.wSort3)
			--	INTO
			--		#sRollListTmp
			--	FROM
			--		#sRollList r
			--	LEFT JOIN
			--		mAgentGroup ag ON r.wAgentCodeIn = ag.wAgentCodeIn
			--	LEFT JOIN
			--		mAgent a ON ag.wAgentCodeIn_Grp = a.wAgentCodeIn
			--	GROUP BY
			--		ISNULL(ag.wAgentCodeIn_Grp, r.wAgentCodeIn),
			--		r.wCompNo, ISNULL(a.wAgentCode, r.wAgentCode), ISNULL(a.wAgentCode_Display, r.wAgentCode_Display), 
			--		ISNULL(a.wCName, r.wAgentCName), ISNULL(a.wLineGrp, r.wLineGrp),
			--		ISNULL(a.wSort1, r.wSort1), ISNULL(a.wSort2, r.wSort2), ISNULL(a.wSort3, r.wSort3)
				
			--	SELECT  * FROM #sRollListTmp order by wsort1, wsort2, wsort3;
			--	RETURN;
				
			--	TRUNCATE TABLE #sRollList;
			--	INSERT INTO #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, 
			--			wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3) 
			--	SELECT * FROM #sRollListTmp;
			--	DROP #sRollListTmp;            
			--END
			----------------------------------------------------------------------------
		end
	end
	 -- case if Date Range is selected
	else begin
		if @pAgentLevel = 0 begin
			;with RollSum as (
				Select rt.wCompNo, rt.wAgentCodeIn,
					Sum(rr.wRollRatio) as wTotRollAmt,
					Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
					Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
					Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
					Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
					rt.wCardCode
				From eRollTranDtl rd 
					inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
					inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid					
				Where (@pFromDate is null or rd.wDate >= @pFromDate) 
					And	(@pToDate is null or rd.wDate <= @pToDate)
				Group by rt.wCompNo, rt.wAgentCodeIn, rt.wCardCode)
			---
			Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCName, wAgentCode_Display, wLineGrp, 
					wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3, wCardCode)
				Select rs.wCompNo, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCodeIn ELSE m.wAgentCodeIn END) as wAgentCodeIn, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode ELSE m.wAgentCode END) as wAgentCode, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode_Display ELSE m.wAgentCode_Display END) as wAgentCode_Display, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wCName ELSE m.wAgentCName END) as wCName, 
					m.wLineGrp,				
					rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort1 ELSE m.wSort1 END) as wSort1,
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort2 ELSE m.wSort2 END) as wSort2,
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort3 ELSE m.wSort3 END) as wSort3,
					rs.wCardCode
				From RollSum rs	
					inner Join #sTmpLevelList v on v.wAgentCodeIn = rs.wAgentCodeIn
					Left Join #sTmpLevelListOwn m on m.wAgentCodeIn = rs.wAgentCodeIn
					Left Join mAgent m2 on m2.wAgentCodeIn = v.wLvlAgentCodeIn	
				Where (@pShowLineGrp='' or m2.wLineGrp=@pShowLineGrp)
					And (v.wShareLevel is null or v.wShareLevel=m.wShareLevel)
		end
		-- for case of AgentLevel > 0
		else begin
			-- 不包括下線
			if @pShowSubLevel ='N' begin
				with RollSum as (
					Select rt.wCompNo, rt.wAgentCodeIn,
						Sum(rr.wRollRatio) as wTotRollAmt,
						Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
						rt.wCardCode
					From eRollTranDtl rd 
						inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
					Where (@pFromDate is null or rd.wDate >= @pFromDate) 
						And	(@pToDate is null or rd.wDate <= @pToDate) 
					Group by rt.wCompNo, rt.wAgentCodeIn, rt.wCardCode)
				---
				Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, 
						wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3, wCardCode)
					Select rs.wCompNo, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, 
						rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,
						m.wSort1, m.wSort2, m.wSort3, rs.wCardCode
					From RollSum rs
						inner join #sTmpLevelList v	on v.wAgentCodeIn=rs.wAgentCodeIn
						Left Join mAgent m on m.wAgentCodeIn = v.wAgentCodeIn
					Where (@pShowLineGrp='' or m.wLineGrp=@pShowLineGrp)
			end
			-- 包括下線, 不需顯示下線 (ie agent rolling amount included all sub-agent)
			else if @pShowSubLevel ='G' begin
				with RollSum as (
					Select rt.wCompNo, rt.wAgentCodeIn,
						Sum(rr.wRollRatio) as wTotRollAmt,
						Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN rr.wRollRatio ELSE 0 END)) as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN rr.wRollRatio ELSE 0 END)) as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN rr.wRollRatio ELSE 0 END)) as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN rr.wRollRatio ELSE 0 END)) as wCIOURoll,
						rt.wCardCode
					From eRollTranDtl rd 
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
						inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
					Where (@pFromDate is null or rd.wDate >= @pFromDate) 
						And	(@pToDate is null or rd.wDate <= @pToDate) 
					Group by rt.wCompNo, rt.wAgentCodeIn, rt.wCardCode)
				---
				Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, 
						wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3, wCardCode)
					Select rs.wCompNo, v.wLvlAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, 
						wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,
						m.wSort1, m.wSort2, m.wSort3, rs.wCardCode
					From RollSum rs
						inner join #sTmpLevelList v	on v.wAgentCodeIn=rs.wAgentCodeIn
						Left Join mAgent m on m.wAgentCodeIn = v.wLvlAgentCodeIn
					Where (@pShowLineGrp='' or m.wLineGrp=@pShowLineGrp)
			end
		end -- end of case of AgentLevel > 0
	end

	delete from #sRollList
		from #sRollList m 
		where m.wCompNo not in (select wCompNo from @sCompList)
		or (@pRollingAmt <> 0 and abs(wTotRollAmt) < @pRollingAmt )
		or not ((@pLineGrp = '' and not exists (select * from @taExcludeAgentLst tmp where tmp.rCompNo=m.wCompNo and tmp.rAgentCodeIn=m.wAgentCodeIn))
				or
					(m.wLineGrp =  @pLineGrp)
				)

	-- Output the result

	if @pGroupByCardCode = N'N' begin
		if (select count(*) from @sCompList) > 1 begin
			Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
					sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll, N'' as wCardCode
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo
				Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, m.wSort1, m.wSort2, m.wSort3
				Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
			union all
			Select 'S' as RecType, 0, '集團' as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC), sum(wIOURoll), sum(wCIOURoll), N'' as wCardCode
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
				group by wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, m.wSort1, m.wSort2, m.wSort3
				Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
			order by RecType, m.wCompNo, m.wSort1, m.wSort2, m.wSort3
		end
		else begin		
			Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
					sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll, N'' as wCardCode
			From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
			Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3
			Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
			order by m.wCompNo, m.wSort1, m.wSort2, m.wSort3
		end
	end
	else begin
		if (select count(*) from @sCompList) > 1 begin
			Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
					sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll, m.wCardCode
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo
				Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode
				Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
			union all
			Select 'S' as RecType, 0, '集團' as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC), sum(wIOURoll), sum(wCIOURoll), m.wCardCode
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
				group by wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode
				Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
			order by RecType, m.wCompNo, m.wSort1, m.wSort2, m.wSort3
		end
		else begin		
			Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3,
					sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
					sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll, m.wCardCode
			From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
			Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode
			Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
			order by m.wCompNo, m.wSort1, m.wSort2, m.wSort3
		end
	end

	--select * from @sRollList
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sTmpLevelListown') IS NOT NULL
		DROP TABLE #sTmpLevelListown


END



GO
