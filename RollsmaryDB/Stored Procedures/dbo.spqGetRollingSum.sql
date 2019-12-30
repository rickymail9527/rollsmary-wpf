SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetRollingSum]
(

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

-- AgentLevel =0
	-- exec spqGetRollingSum 0, '', '', 'N', '21', '', '', '201405', 0, 'N', 'ZU', 'Y','', ''
	-- exec spqGetRollingSum 0, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '08/31/2012', '09/29/2014', '', 0, 'Y', '', 'Y','T'
	-- exec spqGetRollingSum 0, '1000010180', '', 'Y', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', null, null, '201302', 0, 'Y', '', 'Y'
	-- exec spqGetRollingSum 0, '', '', 'N', '10,40,50,90,27,16,86,19,21,24,22,60,70,18,61,15,23,25,26,80,28,85,62,95', null, null, '201410', 0, 'N', '', 'Y', 'Y', '', 'HKD', 'mac01', '', ''

-- AgentLevel >0 
	-- exec spqGetRollingSum 3, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '08/31/2012', '09/29/2012', '', 0, 'Y', '', 'Y'
	-- exec spqGetRollingSum 3, '1000033701', '', 'G', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', null, null, '201301', 0, 'Y', '', 'N'
	-- exec spqGetRollingSum 7, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '08/31/2012', '09/29/2012', '201301', 0, 'Y', '', 'Y'
	-- exec spqGetRollingSum 1, '', 'Z', 'G', '16', '', '', '201501', 0, 'Y', '', 'Y', '', '', 'mac01', 'A'
	
	@pAgentLevel		as	int ,		-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
	@pAgentCodeIn 		as varchar(14),       -- (available if @pAgentLevel = 0 else set empty)
	@pShowLineGrp 		as nvarchar(10),		-- 只顯示 one line Group (A-Z)
	@pShowSubLevel      AS	varchar(1),		-- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
    @pCompNo			AS	varchar(200) ,    
    @pFromDate			AS	datetime = NULL,
	@pToDate			AS	datetime = NULL,
	@pYearMth 			as varchar(6),
	@pRollingAmt		AS	NUMERIC(18,4),
	@pIncludeOthLineGrp as varchar(1),			-- Include Other Line Group Counter (Y/N)
	@pLineGrp 			as nvarchar(10),
	@pGroupByCardCode	AS varchar(1),			-- Whether group by card code (Y) or not (N)
	@pGroupByMType		AS varchar(1),			-- Whether group by M現金,海外本地現金出碼,數類 (Y) or not (N)
	@pShowTour			AS varchar(1)='',		-- ''= 所有 / N = 非海外團 / T = 海外團 
	@pRtnCur			AS VARCHAR(3) = '',
	@pLocationGrp 		as varchar(15) = 'mac01',
	@pChipType			AS  VARCHAR(1) = '',
	@pChipCode 		as varchar(10) = '',
	@pCurrCode 		as varchar(3) = '',
	@pPlayType	  AS	VARCHAR(10) = '',
	@pCustType	  AS	VARCHAR(1) = ''
)
AS
BEGIN
	SET NOCOUNT ON
	--DECLARE @pGroupByMType	AS nvarchar(1) = 'N'
	DECLARE @sCompList TABLE
	(
		wCompNo Int
	);
	--DECLARE @sRollList TABLE
 --   (
		
 --       RecType nvarchar(2),		
	--	wCompNo int,
	--	wCompName nvarchar(30),
	--	wAgentCodeIn varchar(14),
	--	wAgentCode nvarchar(20),
	--	wAgentCode_Display nvarchar(30),
	--	wAgentCName nvarchar(30),
	--	wLineGrp nvarchar(10),
	--	wViewGrp nvarchar(10),
 --       wSort1 nvarchar(20),
	--	wSort2 nvarchar(20),
	--	wSort3 nvarchar(20),	
	--	wIsMthInterestRoll char(1) default N'',
	--	wIsLocalCapital char(1) default N'',
	--	wShowType varchar(3) default N''
	--  wTotRollAmt NUMERIC(22,4) default 0,
	--	wCashRollS NUMERIC(22,4) default 0,
	--	wCashRollC NUMERIC(22,4) default 0,
	--	wIOURoll NUMERIC(22,4) default 0,
	--	wCIOURoll NUMERIC(22,4) default 0,
	--	wCardCode nvarchar(5) default N'',
	--	wCurrCode varchar(3) DEFAULT '',
	--  wCustType VARCHAR(1) NULL DEFAULT '',
	--  wPlayType VARCHAR(10) NULL DEFAULT ''
 --   );
	--SELECT * from @sRollList; return
    
	Create table #sRollList (
		wRowID int IDENTITY(1,1) NOT NULL,
		wCompNo int,
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(50),
		wLineGrp nvarchar(10),
		wViewGrp nvarchar(10),
		wYearMth varchar(6),
		wDate datetime,		
        wTotRollAmt NUMERIC(22,4) default 0,
		wCashRollS NUMERIC(22,4) default 0,
		wCashRollC NUMERIC(22,4) default 0,
		wIOURoll NUMERIC(22,4) default 0,
		wCIOURoll NUMERIC(22,4) default 0,
        wRecType varchar(2),
        wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wCardCode varchar(5) default N'',
		wCurrCode varchar(3) NULL DEFAULT '',
		wIsMthInterestRoll varchar(1) default N'',
		wIsLocalCapital varchar(1) default N'',
		wShowType varchar(3) default N'',
		wCustType varchar(1) DEFAULT N'',
		wPlayType varchar(5),
		wChipCode varchar(10)
	)

	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)
	
	Create table #sTmpLevelListOwn (		
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(50),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wShareLevel int,
		wLineGrp nvarchar(10),
		wViewGrp nvarchar(10),
	)
	--Create table #sCurrListTemp
 --   (	
	--	wCurr nvarchar(10),
	--	wCName nvarchar(20),
	--	wEName nvarchar(20),
	--	wFxRate NUMERIC(18,4) default 0,
	--	wFxRateDivide numeric(18,4) default 0,
	--	wToCurr nvarchar(10)		
 --   );
	--Create table #sCurrList
 --   (	
	--	wYearMth varchar(6),
	--	wCurr nvarchar(10),
	--	wCName nvarchar(20),
	--	wEName nvarchar(20),
	--	wFxRate NUMERIC(18,4) default 0,
	--	wFxRateDivide numeric(18,4) default 0,
	--	wToCurr nvarchar(10)		
 --   );

  
    Declare @sYear varchar(4), @sMonth varchar(2)
    declare @sDefaultMainCompNo int	

   	Declare @taExcludeAgentLst table 
	(
		wRowID int IDENTITY(1,1) NOT NULL primary key,
		rCompNo			INT,
		rAgentCodeIn varchar(14),
		unique (rCompNo, rAgentCodeIn)
	) 
	
	/*
	--For EDMX
		Select 
			cast('' as nvarchar(2))		as RecType,
			cast(0  as int)				as wCompNo,
			cast('' as nvarchar(30))	as wCompName,
			cast('' as varchar(18))	as wAgentCodeIn,
			cast('' as nvarchar(20))	as wAgentCode,
			cast('' as nvarchar(30))	as wAgentCode_Display,
			cast('' as nvarchar(30))	as wAgentCName,
			cast('' as nvarchar(10))	as wLineGrp,
			cast('' as nvarchar(20))	as wSort1,
			cast('' as nvarchar(20))	as wSort2,
			cast('' as nvarchar(20))	as wSort3,			
			cast(0 as NUMERIC(22,4))	as wTotRollAmt ,
			cast(0 as  NUMERIC(22,4))	as wCashRollS,
			cast(0 as  NUMERIC(22,4))	as wCashRollC,
			cast(0 as NUMERIC(22,4))	as wIOURoll,
			cast(0 as NUMERIC(22,4))	as wCIOURoll,
			cast('' as nvarchar(5))		as wCardCode,
			cast('' as nvarchar(1))		as wCustType,
		    cast('' as nvarchar(50))	as wPlayType,
			cast('' as nvarchar(10))	as wViewGrp,
			cast('' as nvarchar(5))		as wCurrCode,
			cast('' as nvarchar(1))		as wIsMthInterestRoll,
			cast('' as nvarchar(1))		as wIsLocalCapital,
			cast('' as nvarchar(3))		as wShowType

	return;
	*/
	-------------------------------------------------------------------------------
    Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
	Delete from @sCompList Where wCompNo is null;
	-------------------------------------------------------------------------------
	Declare @sLocationGrp varchar(15)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))
    SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)	
    
    IF (@pIncludeOthLineGrp = 'N' AND @pLineGrp = '') begin
		Insert into @taExcludeAgentLst (rAgentCodeIn,rCompNo)
			select rAgentCodeIn, rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
	END
	
	-------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	if (@pYearMth <> '') begin
		Set @sYearMth = @pYearMth;
	end
	else begin
		Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo=@sDefaultMainCompNo And @pToDate between wStartDate And wEndDate
	end
	
	-- SHR_MODE ----------------------------------------------------------------	
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    DECLARE @sSHRMode VARCHAR(1) = 'N'
   	SELECT @sSHRMode = wValue FROM mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL'    	
	--
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' Or (@pAgentLevel=1 AND @sSHRMode = 'Y') BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END
    ----------------------------------------------------------------------------

    ----------------------------------------------------------------------------
	if @pAgentLevel = 0 begin
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as mAgentLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn,@pAgentLevel,'Y') vs 
				INNER Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
				where
				((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
				(@pShowSubLevel In ('Y','G')))

		Insert #sTmpLevelListOwn
			Select vs.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, vs.wShareLevel, m.wLineGrp, m.wViewGrp
				From mAgentLevel vs
					INNER Join mAgent m on m.wAgentCodeIn = vs.wAgentCodeIn 
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
						vs.wAgentCodeIn = vs.wLvlAgentCodeIn
	end
	else begin
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0, wLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn,@pAgentLevel,'Y') vs 
				INNER Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
				where wLevel = @pAgentLevel And
				((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
				(@pShowSubLevel In ('Y','G')))

		Insert #sTmpLevelListOwn
			Select vs.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, vs.wShareLevel, m.wLineGrp, m.wViewGrp
				From mAgentLevel vs
					INNER Join mAgent m on m.wAgentCodeIn = vs.wAgentCodeIn 
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
						vs.wAgentCodeIn = vs.wLvlAgentCodeIn

	end
--select * from #sTmpLevelList;return;
--SELECT * FROM #sRollList
--PRINT 'A'

---------------------Get Currency------------------------------
	--IF @pYearMth <> '' BEGIN 
	--	--YearMth
	--	Insert into #sCurrListTemp (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
	--		EXEC dbo.spqGetCurrList '', '', @pYearMth, '';
	--	Insert into #sCurrList
	--		Select @pYearMth, wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr from #sCurrListTemp
	--END
	--ELSE
	--BEGIN
	--	-- Date Range
	--	Declare @sTmpFromDate DATETIME2 = DATEADD(MONTH,-1,@pFromDate),
	--	@sTmpYearMth varchar(6)

	--	WHILE(CONVERT(NVARCHAR(6),@sTmpFromDate,112) <= CONVERT(NVARCHAR(6),@pToDate,112) + 1)
	--	BEGIN
	--		SET @sTmpYearMth = CONVERT(NVARCHAR(6),@sTmpFromDate,112)

	--		Delete from #sCurrListTemp
	--		Insert into #sCurrListTemp (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
	--			EXEC dbo.spqGetCurrList '', '', @sTmpYearMth , '';
	--		Insert into #sCurrList
	--			Select @sTmpYearMth, wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr from #sCurrListTemp

	--		SET @sTmpFromDate = DATEADD(MONTH,1,@sTmpFromDate)
	--	END
	--END

	--****Select * from #sCurrList return
	
	-- Copy from spqGetMthEndInfo
	--- if RMB Use wFxRateDivide, others use wFxRate
	--Update #sCurrList Set wFxRate=isnull(wFxRate, 1), wFxRateDivide=isnull(wFxRateDivide, 1)
	--Update #sCurrList Set wFxRate=1 Where wCurr In ('HKD','RMB')
	--Update #sCurrList Set wFxRateDivide=1 Where wCurr Not In ('HKD','RMB')

	---- SEPCIAL for @pLocationGrp = mac01 then HKD = RMB
	--Update #sCurrList Set wFxRate=1,wFxRateDivide=1  Where wCurr In ('HKD','RMB') and wToCurr in ('HKD','RMB')
	--and @pLocationGrp = 'mac01'

	-------------------------------------------------------------------------------
    -- case if YearMth is selected

	if @pYearMth <> '' begin 		
		if @pAgentLevel = 0 begin
			-- 顯示所有
			;with RollSum as (
				Select rt.wCompNo, rt.wAgentCodeIn, rd.wYear, rd.wMonth,

					Sum(CASE WHEN @pRtnCur = 'HKD' THEN  rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) as wTotRollAmt,
					Sum((CASE WHEN rr.wRollTypeCode In ('S', 'MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN  rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
					Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip  ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
					Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip  ELSE  rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
					Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCIOURoll,
					rt.wCardCode,
					rt.wCurrCode,					
					wIsMthInterestRoll = ISNULL(rd.wIsMthInterestRoll,'N') ,
					wIsLocalCapital =  ISNULL(rd.wIsLocalCapital,'N'),
					wShowType = ISNULL(rt.wShowType,''),
					wCustType = ISNULL(rt.wCustType,''),
					wPlayType = ISNULL(rt.wPlayType,''),
					wChipCode = ISNULL(rt.wChipCode,'')
				From eRollTranDtl rd 
					inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
					inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
					inner join mCompany mc on rd.wCompNo = mc.wCompNo
					INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = rd.wAgentCodeIn				
				Where rd.wYear = @sYear And rd.wMonth = @sMonth					
					 and (@pShowTour ='' or 
						      (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from eRollTranDtlForeign)) or
							  (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from eRollTranDtlForeign)) )
					 AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
							(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))
					 AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
					 AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
					 AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
					 AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
					 AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
				Group by rt.wCompNo, rt.wAgentCodeIn, rd.wYear, rd.wMonth, rt.wCardCode, rt.wCurrCode,rd.wIsMthInterestRoll,rd.wIsLocalCapital,rt.wShowType,rt.wCustType,rt.wPlayType,rt.wChipCode)
			---
			Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp,
					wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3, wCardCode, wCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode)
				Select rs.wCompNo, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCodeIn ELSE m.wAgentCodeIn END) as wAgentCodeIn, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode ELSE m.wAgentCode END) as wAgentCode, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode_Display ELSE m.wAgentCode_Display END) as wAgentCode_Display, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wCName ELSE m.wAgentCName END) as wCName, 
					m.wLineGrp, m.wViewGrp,
					rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort1 ELSE m.wSort1 END) as wSort1,
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort2 ELSE m.wSort2 END) as wSort2,
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort3 ELSE m.wSort3 END) as wSort3,
					rs.wCardCode,
					rs.wCurrCode,
					wIsMthInterestRoll,
					wIsLocalCapital,
					wShowType,
					rs.wCustType,
					rs.wPlayType,
					rs.wChipCode 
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
						Sum(CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip  ELSE  rr.wRollRatio END) as wTotRollAmt,
						Sum((CASE WHEN rr.wRollTypeCode In ('S', 'MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCIOURoll,
						rt.wCardCode,
						rt.wCurrCode,
						wIsMthInterestRoll = ISNULL(rd.wIsMthInterestRoll,'N') ,
						wIsLocalCapital =  ISNULL(rd.wIsLocalCapital,'N'),
						wShowType = ISNULL(rt.wShowType,''),
						wCustType = ISNULL(rt.wCustType,''),
						wPlayType = ISNULL(rt.wPlayType,''),
						wChipCode = ISNULL(rt.wChipCode,'')
					From eRollTranDtl rd 
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
						inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
						inner join mCompany mc on rd.wCompNo = mc.wCompNo
						INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = rd.wAgentCodeIn
					Where rd.wYear = @sYear And rd.wMonth = @sMonth
						 and (@pShowTour ='' or 
						      (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from eRollTranDtlForeign)) or
							  (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from eRollTranDtlForeign)) )
						 AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
							(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))
						 AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
						 AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
						 AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
						 AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
						 AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
					Group by rt.wCompNo, rt.wAgentCodeIn, rd.wYear, rd.wMonth, rt.wCardCode, rt.wCurrCode,rd.wIsMthInterestRoll,rd.wIsLocalCapital,rt.wShowType,rt.wCustType,rt.wPlayType,rt.wChipCode)
				---
				Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp,
						wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3, wCardCode, wCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode)
					Select rs.wCompNo, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, m.wViewGrp,
						rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,
						m.wSort1, m.wSort2, m.wSort3, rs.wCardCode, rs.wCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,
						rs.wCustType, rs.wPlayType, rs.wChipCode 
					From RollSum rs	
						inner join #sTmpLevelList v	on v.wAgentCodeIn=rs.wAgentCodeIn
						Left Join mAgent m on m.wAgentCodeIn = v.wAgentCodeIn
					Where (@pShowLineGrp='' or m.wLineGrp=@pShowLineGrp)

			end
			-- 包括下線, 不需顯示下線 (ie agent rolling amount included all sub-agent)
			else if @pShowSubLevel ='G' begin
				;with RollSum as (
					Select rt.wCompNo, rt.wAgentCodeIn, rd.wYear, rd.wMonth,
						Sum(CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) as wTotRollAmt,
						Sum((CASE WHEN rr.wRollTypeCode In ('S', 'MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCIOURoll,
						rt.wCardCode,
						rt.wCurrCode,
						wIsMthInterestRoll = ISNULL(rd.wIsMthInterestRoll,'N') ,
						wIsLocalCapital =  ISNULL(rd.wIsLocalCapital,'N'),
						wShowType = ISNULL(rt.wShowType,''),
						wCustType = ISNULL(rt.wCustType,''),
						wPlayType = ISNULL(rt.wPlayType,''),
						wChipCode = ISNULL(rt.wChipCode,'')
					From eRollTranDtl rd 
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
						inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
						inner join mCompany mc on rd.wCompNo = mc.wCompNo
						INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = rd.wAgentCodeIn
					Where rd.wYear = @sYear And rd.wMonth = @sMonth
						and (@pShowTour ='' or 
						      (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from eRollTranDtlForeign)) or
							  (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from eRollTranDtlForeign)) )
						AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
							(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))
						AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
						AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
						AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
						AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
						AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
					Group by rt.wCompNo, rt.wAgentCodeIn, rd.wYear, rd.wMonth, rt.wCardCode, rt.wCurrCode, rt.wCurrCode,rd.wIsMthInterestRoll,rd.wIsLocalCapital,rt.wShowType,rt.wCustType,rt.wPlayType,rt.wChipCode)
				---
				Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp,
						wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3, wCardCode, wCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode )
					Select rs.wCompNo, v.wLvlAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, wViewGrp,
						rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,
						m.wSort1, m.wSort2, m.wSort3, rs.wCardCode, rs.wCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,
						rs.wCustType, rs.wPlayType, rs.wChipCode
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
					Sum(CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) as wTotRollAmt,
					Sum((CASE WHEN rr.wRollTypeCode In ('S', 'MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
					Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
					Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
					Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCIOURoll,
					rt.wCardCode,
					rt.wCurrCode,
					wIsMthInterestRoll = ISNULL(rd.wIsMthInterestRoll,'N') ,
					wIsLocalCapital =  ISNULL(rd.wIsLocalCapital,'N'),
					wShowType = ISNULL(rt.wShowType,''),
					wCustType = ISNULL(rt.wCustType,''),
					wPlayType = ISNULL(rt.wPlayType,''),
					wChipCode = ISNULL(rt.wChipCode,'')
				From eRollTranDtl rd 
					inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
					inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
					inner join mCompany mc on rd.wCompNo = mc.wCompNo
					INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = rd.wAgentCodeIn
				Where (@pFromDate is null or rd.wDate >= @pFromDate) 
					And	(@pToDate is null or rd.wDate <= @pToDate)
					And (@pShowTour ='' or 
						      (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from eRollTranDtlForeign)) or
							  (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from eRollTranDtlForeign)) )
					AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
							(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))
					AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
					AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
					AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
					AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
					AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
				Group by rt.wCompNo, rt.wAgentCodeIn, rt.wCardCode, rt.wCurrCode,rd.wIsMthInterestRoll,rd.wIsLocalCapital,rt.wShowType,rt.wCustType,rt.wPlayType,rt.wChipCode)
			---
			Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCName, wAgentCode_Display, wLineGrp, wViewGrp,
					wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3, wCardCode, wCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode)
				Select rs.wCompNo, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCodeIn ELSE m.wAgentCodeIn END) as wAgentCodeIn, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode ELSE m.wAgentCode END) as wAgentCode, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode_Display ELSE m.wAgentCode_Display END) as wAgentCode_Display, 
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wCName ELSE m.wAgentCName END) as wCName, 
					m.wLineGrp,	m.wViewGrp,			
					rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort1 ELSE m.wSort1 END) as wSort1,
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort2 ELSE m.wSort2 END) as wSort2,
					(CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort3 ELSE m.wSort3 END) as wSort3,
					rs.wCardCode,
					rs.wCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,
					rs.wCustType, 
					rs.wPlayType,
					rs.wChipCode 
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
						Sum(CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) as wTotRollAmt,
						Sum((CASE WHEN rr.wRollTypeCode In ('S', 'MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCIOURoll,
						rt.wCardCode,
						rt.wCurrCode,
						wIsMthInterestRoll = ISNULL(rd.wIsMthInterestRoll,'N') ,
						wIsLocalCapital =  ISNULL(rd.wIsLocalCapital,'N'),
						wShowType = ISNULL(rt.wShowType,''),
						wCustType = ISNULL(rt.wCustType,''),
						wPlayType = ISNULL(rt.wPlayType,''),
						wChipCode = ISNULL(rt.wChipCode,'')
					From eRollTranDtl rd 
						inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
						inner join mCompany mc on rd.wCompNo = mc.wCompNo
						INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = rd.wAgentCodeIn
					Where (@pFromDate is null or rd.wDate >= @pFromDate) 
						And	(@pToDate is null or rd.wDate <= @pToDate)
						And (@pShowTour ='' or 
						      (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from eRollTranDtlForeign)) or
							  (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from eRollTranDtlForeign)) )
						AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
							(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))
						AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
						AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
						AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
						AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
						AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
					Group by rt.wCompNo, rt.wAgentCodeIn, rt.wCardCode, rt.wCurrCode,rd.wIsMthInterestRoll,rd.wIsLocalCapital,rt.wShowType,rt.wCustType,rt.wPlayType,rt.wChipCode)
				---
				Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp,
						wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3, wCardCode, wCurrCode, wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode)
					Select rs.wCompNo, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, m.wViewGrp,
						rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,
						m.wSort1, m.wSort2, m.wSort3, rs.wCardCode, rs.wCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,
						rs.wCustType, rs.wPlayType, rs.wChipCode
					From RollSum rs
						inner join #sTmpLevelList v	on v.wAgentCodeIn=rs.wAgentCodeIn
						Left Join mAgent m on m.wAgentCodeIn = v.wAgentCodeIn
					Where (@pShowLineGrp='' or m.wLineGrp=@pShowLineGrp)
			end
			-- 包括下線, 不需顯示下線 (ie agent rolling amount included all sub-agent)
			else if @pShowSubLevel ='G' begin
				with RollSum as (
					Select rt.wCompNo, rt.wAgentCodeIn,
						Sum(CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) as wTotRollAmt,
						Sum((CASE WHEN rr.wRollTypeCode In ('S', 'MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
						Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
						Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
						Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCIOURoll,
						rt.wCardCode,
						rt.wCurrCode,
						wIsMthInterestRoll = ISNULL(rd.wIsMthInterestRoll,'N') ,
						wIsLocalCapital =  ISNULL(rd.wIsLocalCapital,'N'),
						wShowType = ISNULL(rt.wShowType,''),
						wCustType = ISNULL(rt.wCustType,''),
						wPlayType = ISNULL(rt.wPlayType,''),
						wChipCode = ISNULL(rt.wChipCode,'')
					From eRollTranDtl rd 
						inner Join eRollTran rt on rt.wTranNo = rd.wTranNo
						inner Join eRollTranDtlRatio rr	on rd.RowID = rr.wReferRid
						inner join mCompany mc on rd.wCompNo = mc.wCompNo
						INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = rd.wAgentCodeIn
					Where (@pFromDate is null or rd.wDate >= @pFromDate) 
						And	(@pToDate is null or rd.wDate <= @pToDate)
						And (@pShowTour ='' or 
						      (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from eRollTranDtlForeign)) or
							  (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from eRollTranDtlForeign)) ) 
						AND (@pChipType = '' OR 
							 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
							(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))
						AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
						AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
						AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
						AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
						AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
					Group by rt.wCompNo, rt.wAgentCodeIn, rt.wCardCode, rt.wCurrCode,rd.wIsMthInterestRoll,rd.wIsLocalCapital,rt.wShowType,rt.wCustType,rt.wPlayType,rt.wChipCode)
				---
				Insert into #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp,
						wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3, wCardCode, wCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode)
					Select rs.wCompNo, v.wLvlAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wLineGrp, m.wViewGrp,
						wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,
						m.wSort1, m.wSort2, m.wSort3, rs.wCardCode, rs.wCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,
						rs.wCustType, rs.wPlayType, rs.wChipCode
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
					(m.wLineGrp =  @pLineGrp OR m.wViewGrp = @pLineGrp)
				)

	-- Output the result

	if @pGroupByCardCode = N'N' BEGIN
		IF @pGroupByMType = N'N' BEGIN
			if (select count(*) from @sCompList) > 1 begin
				Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
						wIsMthInterestRoll = '',wIsLocalCapital = '',wShowType = '',
						sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
						sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll, N'' as wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
						wCustType = '', m.wPlayType
					From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo
					Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode, m.wPlayType
					Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
				union all
				Select 'S' as RecType, 0, N'集團' as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
						wIsMthInterestRoll = '',wIsLocalCapital = '',wShowType = '',
						sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC), sum(wIOURoll), sum(wCIOURoll), N'' as wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
						wCustType = '', m.wPlayType
					From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
					group by wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode, m.wPlayType
					Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
				order by RecType, m.wCompNo, m.wSort1, m.wSort2, m.wSort3
			end
			else begin		
				Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
						wIsMthInterestRoll = '',wIsLocalCapital = '',wShowType = '',
						sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
						sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll, N'' as wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
						wCustType = '', m.wPlayType
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
				Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode, m.wPlayType
				Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
				order by m.wCompNo, m.wSort1, m.wSort2, m.wSort3
			end	
		END 
		ELSE BEGIN
			if (select count(*) from @sCompList) > 1 begin
				Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
						wIsMthInterestRoll = CASE WHEN ISNULL(wIsMthInterestRoll,'') != 'Y' THEN '' ELSE 'Y' END,
						wIsLocalCapital = CASE WHEN ISNULL(wIsLocalCapital,'') != 'Y' THEN '' ELSE 'Y' END,
						wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END,
						sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
						sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll, N'' as wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
						m.wCustType, m.wPlayType
					From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo
					Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,m.wCurrCode,wIsMthInterestRoll ,wIsLocalCapital,wShowType, m.wCustType, m.wPlayType 
					Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
				union all
				Select 'S' as RecType, 0, N'集團' as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
						wIsMthInterestRoll = CASE WHEN ISNULL(wIsMthInterestRoll,'') != 'Y' THEN '' ELSE 'Y' END,
						wIsLocalCapital = CASE WHEN ISNULL(wIsLocalCapital,'') != 'Y' THEN '' ELSE 'Y' END,
						wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END,
						sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC), sum(wIOURoll), sum(wCIOURoll), N'' as wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
						m.wCustType, m.wPlayType
					From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
					group by wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode,wIsMthInterestRoll ,wIsLocalCapital,wShowType, m.wCustType, m.wPlayType 
					Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
				order by RecType, m.wCompNo, m.wSort1, m.wSort2, m.wSort3
			end
			else begin		
				Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
						wIsMthInterestRoll = CASE WHEN ISNULL(wIsMthInterestRoll,'') != 'Y' THEN '' ELSE 'Y' END,
						wIsLocalCapital = CASE WHEN ISNULL(wIsLocalCapital,'') != 'Y' THEN '' ELSE 'Y' END,
						wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END,
						sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
						sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll, N'' as wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
						m.wCustType, m.wPlayType
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
				Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode, m.wCurrCode,wIsMthInterestRoll ,wIsLocalCapital,wShowType, m.wCustType, m.wPlayType 
				Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
				order by m.wCompNo, m.wSort1, m.wSort2, m.wSort3
			end	
		END 
	end
	else BEGIN
	IF @pGroupByMType = N'N' BEGIN
			if (select count(*) from @sCompList) > 1 begin
				Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
						wIsMthInterestRoll = '',wIsLocalCapital = '',wShowType = '',
						sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
						sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll, m.wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
						wCustType = '', m.wPlayType
					From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo
					Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode, m.wCurrCode, m.wPlayType
					Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
				union all
				Select 'S' as RecType, 0, N'集團' as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
						wIsMthInterestRoll = '',wIsLocalCapital = '',wShowType = '',
						sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC), sum(wIOURoll), sum(wCIOURoll), m.wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
						wCustType = '', m.wPlayType
					From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
					group by wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode, m.wCurrCode, m.wPlayType
					Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
				order by RecType, m.wCompNo, m.wSort1, m.wSort2, m.wSort3
			end
			else begin		
				Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
						wIsMthInterestRoll = '',wIsLocalCapital = '',wShowType = '',
						sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
						sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll, m.wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
						wCustType = '', m.wPlayType
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
				Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode, m.wCurrCode, m.wPlayType
				Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
				order by m.wCompNo, m.wSort1, m.wSort2, m.wSort3
		
			END 
		END 
		ELSE BEGIN
			if (select count(*) from @sCompList) > 1 begin
				Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
						wIsMthInterestRoll = CASE WHEN ISNULL(wIsMthInterestRoll,'') != 'Y' THEN '' ELSE 'Y' END,
						wIsLocalCapital = CASE WHEN ISNULL(wIsLocalCapital,'') != 'Y' THEN '' ELSE 'Y' END,
						wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END,
						--wIsMthInterestRoll ,
						--wIsLocalCapital,
						--wShowType ,
						sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
						sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll, m.wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
						m.wCustType, m.wPlayType
					From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo
					Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode, m.wCurrCode,	wIsMthInterestRoll ,wIsLocalCapital,wShowType, m.wCustType, m.wPlayType 
					Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
				union all
				Select 'S' as RecType, 0, N'集團' as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
						wIsMthInterestRoll = CASE WHEN ISNULL(wIsMthInterestRoll,'') != 'Y' THEN '' ELSE 'Y' END,
						wIsLocalCapital = CASE WHEN ISNULL(wIsLocalCapital,'') != 'Y' THEN '' ELSE 'Y' END,
						wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END,
						--wIsMthInterestRoll ,
						--wIsLocalCapital,
						--wShowType ,
						sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC), sum(wIOURoll), sum(wCIOURoll), m.wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
						m.wCustType, m.wPlayType
					From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
					group by wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode, m.wCurrCode,wIsMthInterestRoll ,wIsLocalCapital,wShowType, m.wCustType, m.wPlayType 
					Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
				order by RecType, m.wCompNo, m.wSort1, m.wSort2, m.wSort3
			end
			else begin		
				Select 'D' as RecType, m.wCompNo, comp.wCName as wCompName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,  wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
						wIsMthInterestRoll = CASE WHEN ISNULL(wIsMthInterestRoll,'') != 'Y' THEN '' ELSE 'Y' END,
						wIsLocalCapital = CASE WHEN ISNULL(wIsLocalCapital,'') != 'Y' THEN '' ELSE 'Y' END,
						wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END,
						sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
						sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll, m.wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
						m.wCustType, m.wPlayType
				From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
				Group by m.wCompNo, comp.wCName, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode, m.wCurrCode,	wIsMthInterestRoll ,wIsLocalCapital,wShowType, m.wCustType, m.wPlayType 
				Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
				order by m.wCompNo, m.wSort1, m.wSort2, m.wSort3
		
			END 
		END 
	end

	--select * from @sRollList
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sTmpLevelListown') IS NOT NULL 
		DROP TABLE #sTmpLevelListown

	IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
		DROP TABLE #sCurrListTemp
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList

END








GO
