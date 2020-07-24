SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	M息現況報表
*/

CREATE PROCEDURE [spq].[GetRptIOUPenaltyStatus]
(
	/*
		exec spq.GetRptIOUPenaltyStatus '', '2017', '01', 'Y', '', '', 'IOU', 'N','N'
	
	*/
	@pAgentCodeIn varchar(14),
	@pYear varchar(4), 
	@pMonth varchar(2),
	@pShowSettle varchar(1),		-- Y/N
	@pLineGrp nvarchar(10),
	@pShowLineGrp nvarchar(10),		-- 只顯示 one line Group (A-Z)	
	@pMType varchar(10),			-- IOU =Month End IOU, F=海外, Y=營運
	@pShowSubLevel 	varchar(1),	-- N = 單一 / Y = 包括下線 (顯示下線名) 
	@pIncludeInactiveAccount AS			VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON
	CREATE TABLE #sPenalty
    (
		-- Header		
		wDisPerm varchar(1) default '',
		wDisCur varchar(1) default '',
		wCompLocation VARCHAR(50),
		wAgentCode nvarchar(20) default '',
		wAgentCode_Display nvarchar(30) default '',
		wAgentName nvarchar(30) default '',
		wBorrower nvarchar(100) default '',
		wSiteCName nvarchar(30),	
		wRefNo varchar(15),
		wYearMth varchar(6) default '',
		wPenaltyRID bigint,
		wCreateDate datetime,
		wIOUAmount NUMERIC(18,4),
		wIOUSettleAmt NUMERIC(18,4),		
		wPenaltyStartDate datetime,
		wCreditDay int,		
		wBFRemain NUMERIC(18,4),
		wRtnAmt NUMERIC(18,4),
		wRemainAmt NUMERIC(18,4),
		wPassDays int,
		wPenaltyDays int,
		wPenaltyRate NUMERIC(18,4),
		wTotPenalty NUMERIC(18,4),
		wRemainPenalty NUMERIC(18,4),
		wLastGenDate datetime,
		-- Detail
		wBFRemain_Dtl NUMERIC(18,4),
		wRtnAmt_Dtl NUMERIC(18,4),
		wRtnDate_Dtl datetime,
		wPenaltyDays_Dtl int,
		wPenaltyRate_Dtl NUMERIC(18,4),
		wCurPenalty_Dtl NUMERIC(18,4),
		wRemainAmt_Dtl NUMERIC(18,4),
		-- Settle
		wSettleRID bigint,
		wSettleAmt NUMERIC(18,4),
		wSettleDate datetime,
		wRemark nvarchar(1000),
		wCurrCode varchar(3) NULL DEFAULT ''
    );
	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
	Create Table #sIOUPenaltyList (
		wPenaltyRID			bigint,
		wAgentCode			nvarchar(40),
		wAgentCode_Display	nvarchar(60),
		wAgentName			nvarchar(60),
		wCurPenalty			numeric(30, 4),
		wSettleAmt			numeric(30, 4)
	)
    -- use for generate class mode at wcf    
 /*  Declare @sPenalty Table
   (
		 
		wYearMth varchar(6) default '',
		wPenaltyRID bigint,
		wDisPerm varchar(1) default '',
		wDisCur varchar(1) default '',
     	wCompLocation NVARCHAR(15),
		wAgentCode nvarchar(20) default '',
		wAgentName nvarchar(30) default '',
		wAgentCode_Display nvarchar(30) default '',
		wBorrower nvarchar(100) default '',
		wSiteCName nvarchar(30),	
		wRefNo varchar(15),
		wCreateDate datetime,
		wIOUAmount NUMERIC(18,4),
		wIOUSettleAmt NUMERIC(18,4),		
		wPenaltyStartDate datetime,
		wCreditDay int,		
		wBFRemain NUMERIC(18,4),
		wRtnAmt NUMERIC(18,4),
		wRemainAmt NUMERIC(18,4),
		wPassDays int,
		wPenaltyDays int,
		wPenaltyRate NUMERIC(18,4),
		wTotPenalty NUMERIC(18,4),
		wRemainPenalty NUMERIC(18,4),
		wLastGenDate datetime,
		 
		wBFRemain_Dtl NUMERIC(18,4),
		wRtnAmt_Dtl NUMERIC(18,4),
		wRtnDate_Dtl datetime,
		wPenaltyDays_Dtl int,
		wPenaltyRate_Dtl NUMERIC(18,4),
		wCurPenalty_Dtl NUMERIC(18,4),
		wRemainAmt_Dtl NUMERIC(18,4),
		 
		wSettleRID bigint,
		wSettleAmt NUMERIC(18,4),
		wSettleDate datetime,
		wRemark nvarchar(150),
		wCurrCode varchar(3) NULL DEFAULT ''			
    );
    Select * from @sPenalty   --*/
    
	--------------------------------------------------------------------------------------
	-- Get Line Group Info
	Declare @sInclude smallint, @sYearMth varchar(6)
	Declare @sCutOffDate Datetime, @sBase int
	---
	SET @sYearMth = @pYear + @pMonth;
	Set @sCutOffDate = CONVERT(date, GETDATE());
	SET @sBase = 10000;
	--------------------------------------------------------------------------------------
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '') Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END
 --select * from @sLineGrpLst	
/********************/
	------- SHR_MODE ---------------------------------------------------------------------
	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)
    
	--參考[spq].[GetRptMarkerTran] 單一/下線
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as wLevel
			From dbo.fnGetLevelListWithFilter(null, @pYear+@pMonth, 'N', 'N', '', @pAgentCodeIn, '0', 'Y') vs 
				Left Join dbo.mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
			where
				((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn And vs.wLvlAgentCodeIn = @pAgentCodeIn) Or
				(@pShowSubLevel In ('Y') And vs.wLvlAgentCodeIn = @pAgentCodeIn))
	END
	ELSE
	BEGIN
		--INSERT INTO #sTmpLevelList Select @pAgentCodeIn as wAgentCodeIn, @pAgentCodeIn as wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
		IF (@pAgentCodeIn = '') 
		BEGIN
			Insert #sTmpLevelList 
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel From dbo.mAgentLevel vs
				Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
						((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or 
						@pShowSubLevel In ('Y'))
		END
		ELSE 
		BEGIN
			Insert into #sTmpLevelList
			Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
			From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y')
			where
				((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
				(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))
		END
	END

	/*
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as wLevel
		From dbo.fnGetLevelListWithFilter(null, '201302', 'N', 'N', '', '1000010016', '0', 'Y') vs 
			Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
	*/
	--------------------------------------------------------------------------------------
	IF (@pShowSettle = 'N')
	BEGIN
		;With cteAllIOUPenalty AS 
	     (
		    SELECT RowID, wMType, wPeriodCodeIn, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wLastSettleDate, wCurPenalty, wStatus FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
		    UNION ALL
		    SELECT RowID, wMType, wPeriodCodeIn, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wLastSettleDate, wCurPenalty, wStatus FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
	     ),
		cteAllIOUPenaltySettle AS (
			SELECT wPenaltyRID, wAmount, wSettleRID, wMType FROM dbo.eIOUPenaltySettle AS eips with (nolock) 
			UNION ALL
			SELECT wPenaltyRID, wAmount, wSettleRID, wMType FROM arch.vwIOUPenaltySettle AS vips with (nolock) 
		  ),
		TmpIOUSettleList as (
			Select bs.wPenaltyRID, SUM(bs.wAmount) as wTotSetAmt 
			From cteAllIOUPenaltySettle bs
				inner join cteAllIOUPenalty m on bs.wSettleRID = m.RowID and m.wMType = @pMType 
				inner join dbo.mSettlePeriod p with (nolock) on p.wPeriodCodeIn = m.wPeriodCodeIn 					
				inner join dbo.mAgent ag with (nolock) on m.wAgentCodeIn = ag.wAgentCodeIn
			Where (p.wYear < @pYear Or (p.wYear = @pYear And p.wMonth <=@pMonth))				
				--And (@pAgentCodeIn = '' or ag.wAgentCodeIn = @pAgentCodeIn)
				And (@pAgentCodeIn = '' or ag.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
				And bs.wMType =@pMType 
			Group by bs.wPenaltyRID
		)
		insert into #sIOUPenaltyList (wPenaltyRID, wAgentCode, wAgentCode_Display, wAgentName, wCurPenalty, wSettleAmt)
			Select ip.RowID as wPenaltyRID, ag.wAgentCode, ag.wAgentCode_Display,  isnull(ag.wCName,'') as wAgentName, ip.wCurPenalty, isnull(SUM(s.wTotSetAmt),0) as wSettleAmt
			From dbo.mSettlePeriod p with (nolock) 
				inner Join cteAllIOUPenalty ip on ip.wPeriodCodeIn = p.wPeriodCodeIn	and ip.wMType =@pMType 			
				inner Join dbo.mAgent ag with (nolock) on ag.wAgentCodeIn = ip.wAgentCodeIn
				inner join dbo.mSettlePeriod pg with (nolock) on pg.wCompNo=p.wCompNo AND pg.wCageCodeIn = p.wCageCodeIn
				And pg.wYear=@pYear And pg.wMonth=@pMonth
				--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
				Left Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp, ag.wViewGrp)
				Left Join TmpIOUSettleList s on s.wPenaltyRID = ip.RowID
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				--And (@pAgentCode = '' or ag.wAgentCode = @pAgentCode or ag.wAgentCode_Old = @pAgentCode)
				And (@pAgentCodeIn = '' or ag.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
				And (p.wYear < @pYear Or (p.wYear = @pYear And p.wMonth <= @pMonth))
				And (ip.wStatus = 'O' or ip.wLastSettleDate is null or ip.wLastSettleDate > pg.wEndDate)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)	-- filter Show LineGrp
				And ip.wMType =@pMType 
				AND (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
			Group by ip.RowID, ag.wAgentCode_Display, ag.wAgentCode, ag.wCName, ip.wCurPenalty
			Having (isnull(ip.wCurPenalty,0)- isnull(SUM(s.wTotSetAmt),0))<>0
		
		;with cteAllIOUPenalty AS 
	     (
		    SELECT wDisable_Permanent, wDisable_Current, wRefNo, wYearMth, RowID, wAmount, wRemainAmt, wCreateDate, wPenaltyStartDate, wCreditDays, wRtnAmt,
		    wBFRemain, wPenaltyDays, wCurPenalty, wPenaltyRate, wLastGenDate, wCurrCode, wIOURid, wMType FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
		    UNION ALL
		    SELECT wDisable_Permanent, wDisable_Current, wRefNo, wYearMth, RowID, wAmount, wRemainAmt, wCreateDate, wPenaltyStartDate, wCreditDays, wRtnAmt,
		    wBFRemain, wPenaltyDays, wCurPenalty, wPenaltyRate, wLastGenDate, wCurrCode, wIOURid, wMType FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
	     ), 
		cteAllIOUPenaltyDtl AS (
			SELECT wPenaltyRID, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wYearMth, wStatus, wType, wMType FROM dbo.eIOUPenaltyDtl AS eipd with (nolock) 
			UNION ALL
			SELECT wPenaltyRID, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wYearMth, wStatus, wType, wMType FROM arch.vwIOUPenaltyDtl AS vipd with (nolock) 
		),
		cteAllIOUTran AS (
		     SELECT RowID, wCustomerRid FROM dbo.eIOUTran AS eit with (nolock)
		     UNION ALL
		     SELECT RowID, wCustomerRid FROM arch.vwIOUTran AS vit with (nolock)
		),
		cteAllSpecialIOUTran AS (
			SELECT RowID, wCustomerRid, wSite FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCustomerRid, wSite FROM arch.vwSpecialIOUTran AS vsit
		),
		TmpIOUPenaltyList_Dtl as (
			Select pd.wPenaltyRID, pd.wBFRemain as wBFRemain_Dtl, Sum(isnull(pd.wRtnAmt,0)) as wRtnAmt_Dtl, 		
				MAX(pd.wRtnDate) as wRtnDate_Dtl, Sum(pd.wPenaltyDays) as wPenaltyDays_Dtl, MAX(pd.wPenaltyRate) as wPenaltyRate_Dtl, 
				SUM(pd.wCurPenalty) as wCurPenalty_Dtl, MIN(pd.wRemainAmt) as wRemainAmt_Dtl
			From cteAllIOUPenaltyDtl pd 
			Where pd.wYearMth = @sYearMth And pd.wStatus = 'A' And pd.wType ='D' And pd.wMType = @pMType 
			Group by pd.wPenaltyRID, pd.wBFRemain
		)
		Insert into #sPenalty
			Select 
				-- Header				
				(CASE WHEN s.wDisable_Permanent = 1 THEN '*' ELSE '' END) as wDisPerm,
				(CASE WHEN s.wDisable_Current = 1 THEN '*' ELSE '' END) as wDisCur,
				'' as wCompLocation,
				isnull(i.wAgentCode,'') as wAgentCode, isnull(i.wAgentCode_Display,'') as wAgentCode_Display, isnull(i.wAgentName,'') as wAgentName,
				isnull((CASE WHEN @pMType='IOU' THEN mc.wCustCName ELSE specmc.wCustCName END) ,'') as wBorrower, 
				lk.wTitle as wSiteCName,
				s.wRefNo, s.wYearMth, s.RowID as wPenaltyRID,
				s.wCreateDate as wCreateDate, (s.wAmount/@sBase) as wIOUAmount, (isnull(s.wAmount-s.wRemainAmt,0)/@sBase) as wIOUSettleAmt, 
				s.wPenaltyStartDate, s.wCreditDays as wCreditDay, 
				(s.wBFRemain/@sBase) as wBFRemain, (s.wRtnAmt/@sBase) as wRtnAmt, (s.wRemainAmt/@sBase) as wRemainAmt, 
				DATEDIFF(day, s.wCreateDate, @sCutOffDate)+1 as wPassDays,
				s.wPenaltyDays as wPenaltyDays, s.wPenaltyRate as wPenaltyRate, s.wCurPenalty as wTotPenalty, 
				(s.wCurPenalty - ISNULL(i.wSettleAmt,0)) as wRemainPenalty, s.wLastGenDate, 
				-- Detail
				(sd.wBFRemain_Dtl/@sBase) as wBFRemain_Dtl, (sd.wRtnAmt_Dtl/@sBase) as wRtnAmt_Dtl, 		
				sd.wRtnDate_Dtl as wRtnDate_Dtl, sd.wPenaltyDays_Dtl as wPenaltyDays_Dtl, sd.wPenaltyRate_Dtl as wPenaltyRate_Dtl, 
				sd.wCurPenalty_Dtl as wCurPenalty_Dtl, (sd.wRemainAmt_Dtl/@sBase) as wRemainAmt_Dtl,
				-- Settle
				null as wSettleRID, null as wSettleAmt, null as wSettleDate, null as wRemark, s.wCurrCode
			From #sIOUPenaltyList i
				inner Join cteAllIOUPenalty s on s.RowID = i.wPenaltyRID and s.wMType = @pMType 
				Left Join TmpIOUPenaltyList_Dtl sd  on sd.wPenaltyRID = s.RowID
				Left Join cteAllIOUTran e on e.RowID = s.wIOURid	
				LEFT JOIN dbo.mCustomer mc with (nolock) on e.wCustomerRid=mc.RowID
				LEFT JOIN cteAllSpecialIOUTran spec with (nolock) on spec.RowID = s.wIOURid	
				LEFT JOIN dbo.mCustomer specmc with (nolock) on spec.wCustomerRid=specmc.RowID
				LEFT JOIN dbo.mLookUp lk with (nolock) on spec.wSite = lk.wCode
				
			Where
				(IsNull(spec.wSite, '') = '' OR lk.wType IN ('IOUSITE','F_GAMESITE'))
	END
	ELSE
	BEGIN
		;With cteAllIOUPenalty AS 
	     (
		    SELECT RowID, wMType, wPeriodCodeIn, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wLastSettleDate, wCurPenalty, wStatus FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
		    UNION ALL
		    SELECT RowID, wMType, wPeriodCodeIn, wAgentCodeIn, wActionType, wDisable_Current, wDisable_Permanent, wLastSettleDate, wCurPenalty, wStatus FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
	     ), 
		cteAllIOUPenaltySettle AS (
			SELECT wPenaltyRID, wAmount, wSettleRID, wMType FROM dbo.eIOUPenaltySettle AS eips
			UNION ALL
			SELECT wPenaltyRID, wAmount, wSettleRID, wMType FROM arch.vwIOUPenaltySettle AS vips
		  ),
		TmpIOUSettleList as (
			Select bs.wPenaltyRID, SUM(bs.wAmount) as wTotSetAmt 
			From cteAllIOUPenaltySettle bs 
				inner join cteAllIOUPenalty m on bs.wSettleRID = m.RowID and m.wMType = @pMType 
				inner join dbo.mSettlePeriod p with (nolock) on p.wPeriodCodeIn = m.wPeriodCodeIn 					
				inner join dbo.mAgent ag with (nolock) on m.wAgentCodeIn = ag.wAgentCodeIn
			Where (p.wYear < @pYear Or (p.wYear = @pYear And p.wMonth <=@pMonth))				
				--And (@pAgentCode = '' or ag.wAgentCode = @pAgentCode or ag.wAgentCode_Old = @pAgentCode)
				And (@pAgentCodeIn = '' or ag.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
				And bs.wMType = @pMType 
			Group by bs.wPenaltyRID
		)
		insert into #sIOUPenaltyList (wPenaltyRID, wAgentCode, wAgentCode_Display, wAgentName, wCurPenalty, wSettleAmt)		
			Select ip.RowID as wPenaltyRID, ag.wAgentCode, ag.wAgentCode_Display, isnull(ag.wCName,'') as wAgentName, ip.wCurPenalty, isnull(SUM(s.wTotSetAmt),0) as wSettleAmt
			From dbo.mSettlePeriod p with (nolock) 
				inner Join cteAllIOUPenalty ip on ip.wPeriodCodeIn = p.wPeriodCodeIn	and ip.wMType = @pMType 			
				inner Join dbo.mAgent ag with (nolock) on ag.wAgentCodeIn = ip.wAgentCodeIn
				inner join dbo.mSettlePeriod pg with (nolock) on pg.wCompNo=p.wCompNo AND pg.wCageCodeIn = p.wCageCodeIn
				And pg.wYear=@pYear And pg.wMonth=@pMonth
				--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
				Left Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp, ag.wViewGrp)
				Left Join TmpIOUSettleList s on s.wPenaltyRID = ip.RowID
			Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 
				--And (@pAgentCode = '' or ag.wAgentCode = @pAgentCode or ag.wAgentCode_Old = @pAgentCode)
				And (@pAgentCodeIn = '' or ag.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
				And (p.wYear < @pYear Or (p.wYear = @pYear And p.wMonth <= @pMonth))
				And (ip.wStatus = 'O' or ip.wLastSettleDate is null or ip.wLastSettleDate > pg.wStartDate)
				And isnull(ip.wCurPenalty,0)<>0
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)	-- filter Show LineGrp
				And ip.wMType =@pMType 
				AND (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
			Group by ip.RowID, ag.wAgentCode_Display, ag.wAgentCode, ag.wCName, ip.wCurPenalty
			Having (isnull(ip.wCurPenalty,0)- isnull(SUM(s.wTotSetAmt),0))<>0
		
		;with cteAllIOUPenalty AS 
	     (
		    SELECT wDisable_Permanent, wDisable_Current, wRefNo, wYearMth, RowID, wCreateDate, wAmount, wPenaltyStartDate, wRemainAmt,
		    wCreditDays, wBFRemain, wRtnAmt, wPenaltyDays, wPenaltyRate, wCurPenalty, wLastGenDate, wCurrCode, wIOURid FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
		    UNION ALL
		    SELECT wDisable_Permanent, wDisable_Current, wRefNo, wYearMth, RowID, wCreateDate, wAmount, wPenaltyStartDate, wRemainAmt,
		    wCreditDays, wBFRemain, wRtnAmt, wPenaltyDays, wPenaltyRate, wCurPenalty, wLastGenDate, wCurrCode, wIOURid FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
	     ), 
		cteAllIOUPenaltyDtl AS (
			SELECT wPenaltyRID, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wYearMth, wStatus, wType, wMType FROM dbo.eIOUPenaltyDtl AS eipd with (nolock) 
			UNION ALL
			SELECT wPenaltyRID, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wYearMth, wStatus, wType, wMType FROM arch.vwIOUPenaltyDtl AS vipd with (nolock) 
		),
		cteAllIOUTran AS (
		     SELECT RowID, wCustomerRid FROM dbo.eIOUTran AS eit with (nolock)
		     UNION ALL
		     SELECT RowID, wCustomerRid FROM arch.vwIOUTran AS vit with (nolock)
		),
		cteAllSpecialIOUTran AS (
			SELECT RowID, wCustomerRid, wSite FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCustomerRid, wSite  FROM arch.vwSpecialIOUTran AS vsit
		),
		TmpIOUPenaltyList_Dtl as (
			Select pd.wPenaltyRID, pd.wBFRemain as wBFRemain_Dtl, Sum(isnull(pd.wRtnAmt,0)) as wRtnAmt_Dtl, 		
				MAX(pd.wRtnDate) as wRtnDate_Dtl, Sum(pd.wPenaltyDays) as wPenaltyDays_Dtl, MAX(pd.wPenaltyRate) as wPenaltyRate_Dtl, 
				SUM(pd.wCurPenalty) as wCurPenalty_Dtl, MIN(pd.wRemainAmt) as wRemainAmt_Dtl
			From cteAllIOUPenaltyDtl pd
			Where pd.wYearMth = @sYearMth And pd.wStatus = 'A' And pd.wType ='D' and pd.wMType = @pMType 
			Group by pd.wPenaltyRID, pd.wBFRemain
		)
		Insert into #sPenalty
			Select 
				-- Header				
				(CASE WHEN s.wDisable_Permanent = 1 THEN '*' ELSE '' END) as wDisPerm,
				(CASE WHEN s.wDisable_Current = 1 THEN '*' ELSE '' END) as wDisCur,
				''  as wCompLocation,
				isnull(i.wAgentCode,'') as wAgentCode, isnull(i.wAgentCode_Display,'') as wAgentCode_Display, isnull(i.wAgentName,'') as wAgentName, 
				isnull((CASE WHEN @pMType='IOU' THEN mc.wCustCName ELSE specmc.wCustCName END) ,'')  as wBorrower, 
				lk.wTitle as wSiteCName,
				s.wRefNo, s.wYearMth, s.RowID as wPenaltyRID,
				s.wCreateDate as wCreateDate, (s.wAmount/@sBase) as wIOUAmount, (isnull(s.wAmount-s.wRemainAmt,0)/@sBase) as wIOUSettleAmt, 
				s.wPenaltyStartDate, s.wCreditDays as wCreditDay, 
				(s.wBFRemain/@sBase) as wBFRemain, (s.wRtnAmt/@sBase) as wRtnAmt, (s.wRemainAmt/@sBase) as wRemainAmt, 
				DATEDIFF(day, s.wCreateDate, @sCutOffDate)+1 as wPassDays,
				s.wPenaltyDays as wPenaltyDays, s.wPenaltyRate as wPenaltyRate, s.wCurPenalty as wTotPenalty, 
				(s.wCurPenalty - ISNULL(i.wSettleAmt,0)) as wRemainPenalty, s.wLastGenDate, 
				-- Detail
				(sd.wBFRemain_Dtl/@sBase) as wBFRemain_Dtl, (sd.wRtnAmt_Dtl/@sBase) as wRtnAmt_Dtl, 		
				sd.wRtnDate_Dtl as wRtnDate_Dtl, sd.wPenaltyDays_Dtl as wPenaltyDays_Dtl, sd.wPenaltyRate_Dtl as wPenaltyRate_Dtl, 
				sd.wCurPenalty_Dtl as wCurPenalty_Dtl, (sd.wRemainAmt_Dtl/@sBase) as wRemainAmt_Dtl,
				-- Settle
				null as wSettleRID, null as wSettleAmt, null as wSettleDate, null as wRemark, s.wCurrCode
			From #sIOUPenaltyList i 
				inner Join cteAllIOUPenalty s on s.RowID = i.wPenaltyRID
				Left Join TmpIOUPenaltyList_Dtl sd on sd.wPenaltyRID = s.RowID
				Left Join cteAllIOUTran e on e.RowID = s.wIOURid
				LEFT JOIN dbo.mCustomer mc with (nolock) on e.wCustomerRid=mc.RowID
				LEFT JOIN cteAllSpecialIOUTran spec with (nolock) on spec.RowID = s.wIOURid	
				LEFT JOIN dbo.mCustomer specmc with (nolock) on spec.wCustomerRid=specmc.RowID
				LEFT JOIN dbo.mLookUp lk with (nolock) on spec.wSite = lk.wCode
				
			Where
				(IsNull(spec.wSite, '') = '' OR lk.wType IN ('IOUSITE','F_GAMESITE'))
		-- Get Settle
		;WITH cteAllIOUPenalty AS 
	     (
		    SELECT wRefNo, wYearMth, wCreateDate, wAmount, wRemainAmt, wPenaltyStartDate, wCreditDays, wBFRemain, wRtnAmt,
		    wPenaltyDays, wPenaltyRate, wCurPenalty, wTotSettleAmt, wCurDateTime, wLastGenDate, RowID,
		    wRemark, wPeriodCodeIn, wAgentCodeIn, wIOURid, wActionType, wMType FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
		    UNION ALL
		    SELECT wRefNo, wYearMth, wCreateDate, wAmount, wRemainAmt, wPenaltyStartDate, wCreditDays, wBFRemain, wRtnAmt,
		    wPenaltyDays, wPenaltyRate, wCurPenalty, wTotSettleAmt, wCurDateTime, wLastGenDate, RowID,
		    wRemark, wPeriodCodeIn, wAgentCodeIn, wIOURid, wActionType, wMType FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
	     ),
		cteAllIOUPenaltySettle AS (
			  SELECT wPenaltyRID, wSettleRID, wAmount, wCurrCode FROM dbo.eIOUPenaltySettle AS eips WITH (NOLOCK)
			  UNION ALL
			  SELECT wPenaltyRID, wSettleRID, wAmount, wCurrCode FROM arch.vwIOUPenaltySettle AS vips WITH (NOLOCK)
		),
		cteAllIOUTran AS (
			 SELECT RowID, wCustomerRid FROM dbo.eIOUTran AS eit with (nolock)
			 UNION ALL
			 SELECT RowID, wCustomerRid FROM arch.vwIOUTran AS vit with (nolock)
		),
		cteAllSpecialIOUTran AS (
			SELECT RowID, wCustomerRid FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCustomerRid FROM arch.vwSpecialIOUTran AS vsit
		)
		Insert into #sPenalty 
				(wAgentCode, wAgentCode_Display, wAgentName, 
				 wBorrower, wSiteCName, wRefNo, wYearMth, wPenaltyRID, wCreateDate, wIOUAmount, wIOUSettleAmt, wPenaltyStartDate, wCreditDay,
				 wBFRemain, wRtnAmt, wRemainAmt, wPassDays, wPenaltyDays, wPenaltyRate, wTotPenalty, wRemainPenalty, wLastGenDate,
				 wSettleRID, wSettleAmt, wSettleDate, wRemark,wCompLocation, wCurrCode)
			Select isnull(ag.wAgentCode,'') as wAgentCode, isnull(ag.wAgentCode_Display,'') as wAgentCode_Display, isnull(ag.wCName,'') as wAgentName, 
			    isnull((CASE WHEN @pMType='IOU' THEN mc.wCustCName ELSE specmc.wCustCName END) ,'')  as wBorrower, '', bf.wRefNo, bf.wYearMth,
				bs.wPenaltyRID, bf.wCreateDate as wCreateDate, (bf.wAmount/@sBase) as wIOUAmount, (isnull(bf.wAmount-bf.wRemainAmt,0)/@sBase) as wIOUSettleAmt, 
				bf.wPenaltyStartDate, bf.wCreditDays as wCreditDay, (bf.wBFRemain/@sBase) as wBFRemain, (bf.wRtnAmt/@sBase) as wRtnAmt, (bf.wRemainAmt/@sBase) as wRemainAmt, 
				DATEDIFF(day, bf.wCreateDate, @sCutOffDate)+1 as wPassDays, bf.wPenaltyDays as wPenaltyDays, bf.wPenaltyRate as wPenaltyRate, bf.wCurPenalty as wTotPenalty, 
				(bf.wCurPenalty - ISNULL(bf.wTotSettleAmt,0)) as wRemainPenalty, s.wLastGenDate, 
				bs.wSettleRID, (bs.wAmount * -1), s.wCurDateTime, s.wRemark,'', bs.wCurrCode
			From cteAllIOUPenalty s
				inner Join cteAllIOUPenaltySettle bs on bs.wSettleRID = s.RowID 
				inner Join cteAllIOUPenalty bf on bf.RowID = bs.wPenaltyRID
				inner join dbo.mSettlePeriod p with (nolock) on p.wPeriodCodeIn = s.wPeriodCodeIn
				inner join dbo.mAgent ag with (nolock) on ag.wAgentCodeIn = s.wAgentCodeIn
				--Left Join @sLineGrpLst g on g.wLineGrp = ag.wLineGrp
				Left Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp, ag.wViewGrp)
				Left Join cteAllIOUTran e on e.RowID = bf.wIOURid
				LEFT JOIN dbo.mCustomer mc with (nolock) on e.wCustomerRid=mc.RowID
				LEFT JOIN cteAllSpecialIOUTran spec with (nolock) on spec.RowID = s.wIOURid	
				LEFT JOIN dbo.mCustomer specmc with (nolock) on spec.wCustomerRid=specmc.RowID
				
			Where s.wActionType!=''
				--And (@pAgentCode = '' or ag.wAgentCode = @pAgentCode or ag.wAgentCode_Old = @pAgentCode)
				And (@pAgentCodeIn = '' or ag.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
				And p.wYear = @pYear And p.wMonth =@pMonth
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				--And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp);	-- filter Show LineGrp
				And s.wMType = @pMType 
	END
	IF (@pMType='IOU') BEGIN
		WITH cteAllIOUTran AS (
		  SELECT wRefNo, wCompNo FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wRefNo, wCompNo FROM arch.vwIOUTran AS vit
		)
		UPDATE tmp SET tmp.wCompLocation  = mc.wLocation
		FROM #sPenalty tmp INNER JOIN cteAllIOUTran iou on tmp.wRefNo =iou.wRefNo
		LEFT JOIN dbo.mCompany mc on mc.wCompNo =iou.wCompNo
		--LEFT JOIN mCage cg on cg.wCageCodeIn = iou.wCageCodeIn
	END 
	ELSE BEGIN
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wRefNo, wCompNo FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wRefNo, wCompNo FROM arch.vwSpecialIOUTran AS vsit
		)
		UPDATE tmp SET tmp.wCompLocation  = mc.wLocation
		FROM #sPenalty tmp INNER JOIN cteAllSpecialIOUTran iou on tmp.wRefNo =iou.wRefNo
		LEFT JOIN dbo.mCompany mc on mc.wCompNo =iou.wCompNo
		--LEFT JOIN mCage cg on cg.wCageCodeIn = iou.wCageCodeIn
	END
	     ;WITH cteAllIOUPenalty AS 
	     (
		    SELECT RowID, wCompNo FROM dbo.eIOUPenalty AS eip
		    UNION ALL
		    SELECT RowID, wCompNo FROM arch.vwIOUPenalty AS vip
	     )
		UPDATE tmp SET tmp.wCompLocation  = mc.wLocation
		FROM #sPenalty tmp INNER JOIN cteAllIOUPenalty ip on tmp.wPenaltyRID =ip.RowID
		LEFT JOIN dbo.mCompany mc on mc.wCompNo =ip.wCompNo
		--LEFT JOIN mCage cg on cg.wCageCodeIn = ip.wCageCodeIn
		WHERE ISNULL(tmp.wRefNo,'' )=''
	--------------------------------------------------------------------------------------
	Select * from #sPenalty
		order by wCompLocation,wAgentCode_Display, wAgentCode, wRefNo, wPenaltyRID, ISNULL(wRtnDate_Dtl, getdate()), wSettleRID

	IF OBJECT_ID('tempdb..#sPenalty') IS NOT NULL
		DROP TABLE #sPenalty
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sIOUPenaltyList') IS NOT NULL
		DROP TABLE #sIOUPenaltyList	
END

GO
