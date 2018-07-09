SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spqGetAgentSummary_AllIOUTrace]
(	
	-- Remark: this sp include IOU, 營運, 海外 Transcation flow (借 and 還)
	/*		
		exec spqGetAgentSummary_AllIOUTrace '1000010180', '', 'N', null, '|IOU||CIOU|'	-- AA1
		exec spqGetAgentSummary_AllIOUTrace '1000010180', '', 'Y', null, '|Y|'		-- AA1
		exec spqGetAgentSummary_AllIOUTrace '1000010180', '', 'N', null, '|IOU||CIOU||F||Y|'	-- AA1
		exec spqGetAgentSummary_AllIOUTrace '1000010180', '', 'N', '10/22/2013', '|F|'	-- AA1
		exec spqGetAgentSummary_AllIOUTrace '1000010600', '', 'Y', '01/01/2013', '|Y|'	-- ZX1	
	*/
	@pAgentCodeIn AS VARCHAR(20),
	@pDnAgentCodeIn AS VARCHAR(20),
	@pShow2ndShareIOU as varchar(1),
	@pStartDateTime datetime = null,		--- if StartDateTime is null, then get approximately 50
	@pIncludeTraceType as varchar(30)
)
AS
BEGIN
	SET NOCOUNT ON    
	CREATE TABLE #sTmpLevelList (
		wAgentCodeIn varchar(18),
		wLvlAgentCodeIn varchar(18),
		wShareLevel int
		UNIQUE Clustered (wAgentCodeIn)
    )
	CREATE TABLE #sTmpIOUList (
		RowID int identity(1,1),
		wCompNo int,
		wCurDateTime datetime,
		wTranType NVARCHAR(5),
		wIOUTypeDesc NVARCHAR(10),
		wTypeDesc NVARCHAR(5),
		wAgentCodeIn varchar(18),
		wCustomerRid bigint,
		wRefNo NVARCHAR(15), 
		wAmount numeric(18, 4) default 0,
		wSiteDesc NVARCHAR(20),
		wRemark NVARCHAR(500),
		wUpdBy bigint,
		wCageTotal numeric(18, 4) default 0,
		wGroupTotal numeric(18, 4) default 0,
		wGroupAllTotal numeric(18, 4) default 0,		
		wIsVoid varchar(1),
		wVoidRid bigint, 
		wSettleCompNo int,		
		wCompCName NVARCHAR(30),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wCustCName NVARCHAR(30),
		wUserCName NVARCHAR(30),
		wGroupAllTotal_Real numeric(18, 4) default 0
    )
	/* for edmx 
	declare @vTmpIOUList Table (
		RowID int identity(1,1),
		wCompNo int,
		wCurDateTime datetime,
		wTranType NVARCHAR(5),
		wIOUTypeDesc NVARCHAR(10),
		wTypeDesc NVARCHAR(5),
		wAgentCodeIn varchar(18),
		wCustomerRid bigint,
		wRefNo NVARCHAR(15), 
		wAmount numeric(18, 4) default 0,
		wSiteDesc NVARCHAR(20),
		wRemark NVARCHAR(500),
		wUpdBy bigint,
		wCageTotal numeric(18, 4) default 0,
		wGroupTotal numeric(18, 4) default 0,
		wGroupAllTotal numeric(18, 4) default 0,		
		wIsVoid varchar(1),
		wVoidRid bigint, 
		wSettleCompNo int,		
		wCompCName NVARCHAR(30),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wCustCName NVARCHAR(30),
		wUserCName NVARCHAR(30),
		wGroupAllTotal_Real numeric(18, 4) default 0
    )
	select * from @vTmpIOUList;return;
	*/
select GETDATE(), 'start'
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sDefaltMainCompNo int
	Declare @sYearMth nvarchar(6), @sStartDateTime datetime
	Declare @sRequestAgentShareLevel int
	Declare @sBFIOUBalace numeric(18,6)
	Declare @sIncludeSpecialTran varchar(1)	
	Declare @sAgentLevel int

	--Add for Coding #814 SHR mode not correct
	 -- SHR_MODE ---------------------------------------------------------------- 
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N' 
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END
	ELSE BEGIN
		SET @sSHRInterfaceOn = 'N';
	END        
    ----------------------------------------------------------------------------
	---
	SET @sIncludeSpecialTran = 'Y';
	SET @sDefaltMainCompNo=(Select wCompNo From mCompany Where wMain=1)		
	Select @sYearMth=wYear+wMonth from mSettlePeriod s
		inner Join (Select wDate from eCompShift Where wCompNo=@sDefaltMainCompNo And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaltMainCompNo
	Select @sRequestAgentShareLevel = wShareLevel From mAgent Where wAgentCodeIn = @pAgentCodeIn
	-- if ShareLevel is null, means the agentlevel is 1, then include ALL IOU (include 2nd ShareIOU)
	If (@sRequestAgentShareLevel is null) BEGIN
		SET	@pShow2ndShareIOU = 'Y'
	END
	-- AgentLevel of @pAgentCodeIn
	select @sAgentLevel = wAgentLevel From mAgent Where wAgentCodeIn = @pAgentCodeIn

	---- Get all Agent
	--Insert into #sTmpLevelList
	--	SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', @pDnAgentCodeIn, @pAgentCodeIn, 0, 'N')
	------------------------------------------------------------------------------------------------------------------------------------
	--Add for Coding #814 SHR mode not correct
	--ADD SHR　mode
	if @sSHRInterfaceOn = 'N' BEGIN
			Insert into #sTmpLevelList
				SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', @pDnAgentCodeIn, @pAgentCodeIn, 0, 'N')
	Print @sSHRInterfaceOn
	END
	ELSE BEGIN
		-------------SHR--MODE-------------------
		Insert into #sTmpLevelList
		Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wShareLevel
		From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y')
		Print @sSHRInterfaceOn
	END
select GETDATE(), 'tmplevel'
--Select * from #sTmpLevelList;return;
	--------------------------------------------------------------------------------------------------------------------------------
	-- if @pStartDateTime is null, then get approximately 50 record (if filter 2nd-ShareIOU)
	IF (@pStartDateTime is null) BEGIN
		;With TmpAllIOUDateTime as (
			-- IOU
			Select top 50 e.wCurDateTime From eIOUTran e WITH (NOLOCK)
				inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = e.wAgentCodeIn 
				--inner join #sTmpLevelList v on v.wAgentCodeIn = e.wAgentCodeIn
			Where  e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
						And (e.wTranType In ('IO','CIO','IR','CIR') or (e.wTranType IN ('SO','SR') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
						And ((PATINDEX('%|IOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'IOU') or
								(PATINDEX('%|CIOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'CH'  and  ((@sSHRInterfaceOn = 'N' and e.wAgentCodeIn = @pAgentCodeIn) or @sSHRInterfaceOn = 'Y')))
			Order by wCurDateTime desc
			Union All
			-- 營運, 海外
			Select top 50 e.wCurDateTime From eSpecialIOUTran e WITH (NOLOCK)
				inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = e.wAgentCodeIn 
				--inner join #sTmpLevelList v on v.wAgentCodeIn = e.wAgentCodeIn
				Where  	e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
						-- And e.wType In ('F','Y')
						And (e.wTranType In ('IO','CIO','IR','CIR') or (e.wTranType IN ('SO','SR','TSO','TSR','CWO','CWR') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
						And @sIncludeSpecialTran = 'Y'
						And ((PATINDEX('%|F|%', @pIncludeTraceType) > 0 And e.wType='F') Or 
							  (PATINDEX('%|Y|%', @pIncludeTraceType) > 0 And e.wType='Y'))
				Order by wCurDateTime desc
		)
		--Select wCurDateTime From TmpAllIOUDateTime Order by wCurDatetime desc
		Select top 50 @pStartDateTime = convert(date, min(wCurDateTime)) From TmpAllIOUDateTime Group by wCurDatetime Order by wCurDateTime desc
	END
select GETDATE(), 'get startdate'
--Select @pStartDateTime;return;
	--------------------------------------------------------------------------------------------------------------------------------		
	--- Get B/F Balance of IOU
	;With TmpIOUAfterRtnList as (
		Select 'IOU' as wIOUType, replace(e.wTranType, 'R', 'O') as wTranType, '' as wType, e.wRefNo, e.wAgentCodeIn, sum(e.wAmount) as wAfterSettleAmt
			From eIOUTran e WITH (NOLOCK)
			--inner join #sTmpLevelList v on v.wAgentCodeIn = e.wAgentCodeIn
	Where 	Convert(date, e.wCurDateTime) >= @pStartDateTime
			And e.wTranType like '%R%'
			And e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
			And ((PATINDEX('%|IOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'IOU') or
				 (PATINDEX('%|CIOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'CH'  and  ((@sSHRInterfaceOn = 'N' and e.wAgentCodeIn = @pAgentCodeIn) or @sSHRInterfaceOn = 'Y')))
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
		UNION ALL
		Select 'SP' as wIOUType, replace(e.wTranType, 'R', 'O') as wTranType, wType, e.wRefNo, e.wAgentCodeIn, sum(e.wAmount) as wAfterSettleAmt 
			From eSpecialIOUTran e WITH (NOLOCK)
			--inner join #sTmpLevelList v on v.wAgentCodeIn = e.wAgentCodeIn
		Where  Convert(date, e.wCurDateTime) >= @pStartDateTime			
			And e.wTranType like '%R%'
			And e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
			And @sIncludeSpecialTran = 'Y'
			And ((PATINDEX('%|F|%', @pIncludeTraceType) > 0 And e.wType='F') Or 
							  (PATINDEX('%|Y|%', @pIncludeTraceType) > 0 And e.wType='Y'))
		Group by e.wTranType, e.wType, e.wRefNo, e.wAgentCodeIn
	)
	,TmpBFBal_IOU as (
		-- IOU
		SELECT sum((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0))) AS wOutstanding
			FROM
				eIOUTran iou WITH (NOLOCK)
				--inner join #sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
				inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = iou.wAgentCodeIn
				LEFT JOIN TmpIOUAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn And ir.wIOUType = 'IOU'
			WHERE iou.wTranType in ('SO', 'IO', 'CIO')
				And iou.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
				And (iou.wTranType In ('IO','CIO') or (iou.wTranType IN ('SO') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
				And (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) >= @pStartDateTime)
				AND	Convert(date, iou.wCurDateTime) < @pStartDateTime	
				--And PATINDEX('%|IOU|%', @pIncludeTraceType) > 0
				And ((PATINDEX('%|IOU|%', @pIncludeTraceType) > 0 and iou.wIOUType = 'IOU') or
					(PATINDEX('%|CIOU|%', @pIncludeTraceType) > 0 and iou.wIOUType = 'CH'  and  ((@sSHRInterfaceOn = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or @sSHRInterfaceOn = 'Y')))
	)
	,TmpBFBal_SIOU as (
		-- Special IOU
		SELECT sum((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0))) AS wOutstanding
			FROM
				eSpecialIOUTran iou WITH (NOLOCK)
				--inner join #sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
				inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = iou.wAgentCodeIn
				LEFT JOIN TmpIOUAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn And ir.wIOUType = 'SP'
			WHERE iou.wTranType in ('SO', 'IO', 'CIO','TSO','CWO')
				And iou.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
				-- And iou.wType In ('F','Y')
				And (iou.wTranType In ('IO','CIO') or (iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
				And (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) >= @pStartDateTime)
				And	Convert(date, iou.wCurDateTime) < @pStartDateTime	
				And @sIncludeSpecialTran = 'Y'
				And ((PATINDEX('%|F|%', @pIncludeTraceType) > 0 And iou.wType='F') Or 
						(PATINDEX('%|Y|%', @pIncludeTraceType) > 0 And iou.wType='Y'))
	)
	Select @sBFIOUBalace = sum(isnull(s.wOutstanding,0) + isnull(s1.wOutstanding,0)) 
		from TmpBFBal_IOU s cross join TmpBFBal_SIOU s1;
	SET @sBFIOUBalace = (CASE WHEN @sBFIOUBalace is null THEN 0 ELSE @sBFIOUBalace END);
select GETDATE(), 'get bfioubalance'
--Select @sBFIOUBalace;return;
	--------------------------------------------------------------------------------------------------------------------------------	
	;With TmpAllIOU as (
		-- IOU
		Select e.wCompNo, e.wCurDateTime, e.wTranType, 
				(CASE WHEN e.wTranType In ('IO','IR') THEN 'IOU' 
					  WHEN e.wTranType In ('SO','SR') THEN N'股本' 
					  WHEN e.wTranType In ('CIO','CIR') THEN N'公U' 
				 ELSE '' END) as wIOUTypeDesc, (CASE WHEN e.wTranType like '%R%' THEN N'還' ELSE N'借' END) as wTypeDesc,
				e.wAgentCodeIn, e.wCustomerRid, e.wRefNo, e.wAmount, '' as wSiteDesc, e.wRemark, e.wUpdBy, e.wCageTotal, e.wGroupTotal, e.wGroupAllTotal,
				e.wIsVoid, e.wVoidRid, e.wSettleCompNo 
			From eIOUTran e WITH (NOLOCK)
			inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = e.wAgentCodeIn 
			--inner join #sTmpLevelList v on v.wAgentCodeIn = e.wAgentCodeIn 
			Where  	Convert(date, e.wCurDateTime) >= @pStartDateTime
					And e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
					And (e.wTranType In ('IO','CIO','IR','CIR') or (e.wTranType IN ('SO','SR') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
					--And PATINDEX('%|IOU|%', @pIncludeTraceType) > 0 
					And ((PATINDEX('%|IOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'IOU') or
						(PATINDEX('%|CIOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'CH' and  ((@sSHRInterfaceOn = 'N' and e.wAgentCodeIn = @pAgentCodeIn) or @sSHRInterfaceOn = 'Y')))
		Union All
		-- 營運, 海外
		Select s.wCompNo, s.wCurDateTime, s.wTranType, 
				(CASE WHEN s.wType ='Y' THEN N'營運' 
					  WHEN s.wType ='F' THEN N'海外' 
					  WHEN s.wType ='C' THEN N'現金' 
				 ELSE '' END) as wIOUTypeDesc, (CASE WHEN wTranType like '%R%' THEN N'還' ELSE N'借' END) as wTypeDesc,
				s.wAgentCodeIn, s.wCustomerRid, s.wRefNo, s.wAmount, isnull((CASE WHEN s.wType = 'F' THEN u.wTitle ELSE s.wBetLocation END),'') as wSiteDesc,
				s.wRemark, s.wUpdBy, 0 as wCageTotal, s.wGroupTotal, s.wGroupAllTotal, wIsVoid, wVoidRid, wSettleCompNo 
			From eSpecialIOUTran s WITH (NOLOCK)
			inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = s.wAgentCodeIn
			--inner join #sTmpLevelList v on v.wAgentCodeIn = s.wAgentCodeIn 
			Left Join (Select wType, wCode, wTitle from mLookup Where wType = 'IOUSITE') u on u.wCode = s.wSite
			Where 	Convert(date, s.wCurDateTime) >= @pStartDateTime
					-- And s.wType In ('F','Y')
					And s.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
					And (s.wTranType In ('IO','CIO','IR','CIR') or (s.wTranType IN ('SO','TSO','SR','TSR','CWR') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
					And @sIncludeSpecialTran = 'Y'
					And ((PATINDEX('%|F|%', @pIncludeTraceType) > 0 And s.wType='F') Or 
						(PATINDEX('%|Y|%', @pIncludeTraceType) > 0 And s.wType='Y'))
	)
	Insert into #sTmpIOUList
		Select f.wCompNo, f.wCurDateTime, f.wTranType, f.wIOUTypeDesc, f.wTypeDesc, f.wAgentCodeIn, f.wCustomerRid, f.wRefNo, convert(numeric, f.wAmount), f.wSiteDesc,
   			   f.wRemark, f.wUpdBy, f.wCageTotal, f.wGroupTotal, f.wGroupAllTotal, f.wIsVoid, f.wVoidRid, f.wSettleCompNo,
			   c.wCName as wCompCName, a.wAgentCode_Display, a.wCName as wAgentCName, cust.wCustCName, u.wCName as wUserCName, 0 as wGroupAllTotal_Real 
		From TmpAllIOU f
		Left Join mCompany c WITH (NOLOCK) on c.wCompNo = f.wCompNo
		Left Join mAgent a WITH (NOLOCK) on a.wAgentCodeIn = f.wAgentCodein
		Left Join mUsr u WITH (NOLOCK) on u.RowId = f.wUpdBy
		Left Join mCustomer cust WITH (NOLOCK) on cust.RowID = f.wCustomerRid
		Order by wCurDateTime desc
select GETDATE(), 'get tmpioulist'
---Select * from #sTmpIOUList;return;
	------------------------------------------------------------------------------------------
	-- Calculate wGroupAllTotal_Real From @sBFIOUBalace
	Declare @sUpdRowID bigint, @sGroupAllTotal_Real numeric(18,6), @sAmount numeric(18,6)
	Set @sGroupAllTotal_Real = @sBFIOUBalace;
	---
	DECLARE curTran CURSOR FOR 
		SELECT RowID, (wAmount * (CASE WHEN wTranType like '%R%' THEN -1 ELSE 1 END)) as wAmount 
			FROM #sTmpIOUList ORDER BY RowID desc
	OPEN curTran 
	FETCH NEXT FROM curTran INTO @sUpdRowID, @sAmount
	WHILE @@FETCH_STATUS = 0 BEGIN
		---
		SET @sGroupAllTotal_Real = @sGroupAllTotal_Real + @sAmount;
		Update #sTmpIOUList Set wGroupAllTotal_Real = @sGroupAllTotal_Real Where RowID = @sUpdRowID;
		---
    	FETCH NEXT FROM curTran INTO @sUpdRowID, @sAmount
	END 
	CLOSE curTran
	DEALLOCATE curTran
select GETDATE(), 'update balance'
	------------------------------------------------------------------------------------------
--Select @sBFIOUBalace, @pStartDateTime, @pShow2ndShareIOU;
	Select * from #sTmpIOUList
--Select *
--			From eIOUTran e
--			inner join #sTmpLevelList v on v.wAgentCodeIn = e.wAgentCodeIn 
--			inner join mAgent ag2 on ag2.wAgentCodeIn = v.wAgentCodeIn
--			Where 
--				Convert(date, e.wCurDateTime) >= @pStartDateTime
--				And e.wTranType like '%R%'
--				--And e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
--				And (e.wTranType In ('IR','CIR') or (e.wTranType IN ('SR') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
			
--	SELECT *
--			FROM eIOUTran iou
--			inner join #sTmpLevelList v on v.wAgentCodeIn = iou.wAgentCodeIn 
--			inner join mAgent ag2 on ag2.wAgentCodeIn = v.wAgentCodeIn
--			WHERE convert(date, iou.wCurDateTime) >= @pStartDateTime
--				And (iou.wTranType In ('IO','CIO') or (iou.wTranType IN ('SO') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
END



GO
