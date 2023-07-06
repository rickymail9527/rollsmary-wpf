SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentSummary_AllIOUTrace]
(	
	-- Remark: this sp include IOU, 營運, 海外 Transcation flow (借 and 還)
	/*		
		exec spqGetAgentSummary_AllIOUTrace '2100030038', '', 'N', null, '|IOU||CIOU|'	-- AA1
		exec spqGetAgentSummary_AllIOUTrace '1000010180', '', 'Y', null, '|Y|'		-- AA1
		exec spqGetAgentSummary_AllIOUTrace '1000010180', '', 'N', null, '|IOU||CIOU||F||Y|'	-- AA1
		exec spqGetAgentSummary_AllIOUTrace '1000010180', '', 'N', '10/22/2013', '|F|'	-- AA1
		exec spqGetAgentSummary_AllIOUTrace '1000010600', '', 'Y', '01/01/2013', '|Y|'	-- ZX1	
		exec [dbo].[spqGetAgentSummary_AllIOUTrace] @pAgentCodeIn='1000010180',@pDnAgentCodeIn='',@pShow2ndShareIOU='Y',@pStartDateTime=NULL,@pIncludeTraceType='|IOU||CIOU|'
		exec [dbo].[spqGetAgentSummary_AllIOUTrace] @pAgentCodeIn='1600032087',@pDnAgentCodeIn='',@pShow2ndShareIOU='Y',@pStartDateTime=NULL,@pIncludeTraceType='|IOU||CIOU|'
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pDnAgentCodeIn AS VARCHAR(14),
	@pShow2ndShareIOU as varchar(1),
	@pStartDateTime datetime = null,		--- if StartDateTime is null, then get approximately 50
	@pIncludeTraceType as varchar(30)
)
AS
BEGIN
	SET NOCOUNT ON    
	CREATE TABLE #sTmpLevelList (
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int
		UNIQUE Clustered (wAgentCodeIn)
    )
	CREATE TABLE #sTmpIOUList (
		RowID int identity(1,1),
		wCompNo int,
		wCurDateTime datetime,
		wTranType VARCHAR(5),
		wIOUTypeDesc NVARCHAR(10),
		wTypeDesc NVARCHAR(5),
		wAgentCodeIn varchar(14),
		wCustomerRid bigint,
		wRefNo VARCHAR(15), 
		wCurrCode varchar(3), 
		wAmount numeric(18, 4) default 0,
		wAmountHKD numeric(18, 4) default 0,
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
		wGroupAllTotal_Real numeric(18, 4) default 0,
		wCageCName NVARCHAR(30)
    )
	/* for edmx 
	declare @vTmpIOUList Table (
		RowID int identity(1,1),
		wCompNo int,
		wCurDateTime datetime,
		wTranType NVARCHAR(5),
		wIOUTypeDesc NVARCHAR(10),
		wTypeDesc NVARCHAR(5),
		wAgentCodeIn varchar(14),
		wCustomerRid bigint,
		wRefNo NVARCHAR(15), 
		wCurrCode varchar(3),
		wAmount numeric(18, 4) default 0,
		wAmountHKD numeric(18, 4) default 0,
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
		wGroupAllTotal_Real numeric(18, 4) default 0,
		wCageCName NVARCHAR(30)
    )
	select * from @vTmpIOUList;return;
	*/
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sDefaultMainCompNo int
	Declare @sYearMth varchar(6), @sStartDateTime datetime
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
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')	
	Select @sYearMth=wYear+wMonth from mSettlePeriod s
		inner Join (Select wDate from eCompShift Where wCompNo=@sDefaultMainCompNo And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaultMainCompNo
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
				group by wAgentCodeIn,wLvlAgentCodeIn,wShareLevel
	Print @sSHRInterfaceOn
	END
	ELSE BEGIN
		-------------SHR--MODE-------------------
		Insert into #sTmpLevelList
		Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wShareLevel
		From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y')
		group by wAgentCodeIn,wLvlAgentCodeIn,wShareLevel
		Print @sSHRInterfaceOn
	END
--Select * from #sTmpLevelList;return;
	--------------------------------------------------------------------------------------------------------------------------------
	-- if @pStartDateTime is null, then get approximately 50 record (if filter 2nd-ShareIOU)
	IF (@pStartDateTime is null) BEGIN
		;With TmpAllIOUDateTime as (
			-- IOU
			Select top 50 wCurDateTime = ISNULL(e.wCheckOutDateTime,e.wCurDateTime) From eIOUTran e WITH (NOLOCK)
				inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = e.wAgentCodeIn 
			Where e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
						And (e.wTranType In ('IO','CIO','IR','CIR') or (e.wTranType IN ('SO','SR') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
						And ((PATINDEX('%|IOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'IOU') or
								(PATINDEX('%|CIOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'CH'  and  ((@sSHRInterfaceOn = 'N' and e.wAgentCodeIn = @pAgentCodeIn) or @sSHRInterfaceOn = 'Y')))
			Order by wCurDateTime desc
			Union All
			-- 營運, 海外
			Select top 50 e.wCurDateTime From eSpecialIOUTran e WITH (NOLOCK)
				inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = e.wAgentCodeIn 
				Where e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
						And (e.wTranType In ('IO','CIO','IR','CIR') or (e.wTranType IN ('SO','SR','TSO','TSR','CWO','CWR') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
						And @sIncludeSpecialTran = 'Y'
						And ((PATINDEX('%|F|%', @pIncludeTraceType) > 0 And e.wType='F') Or 
							  (PATINDEX('%|Y|%', @pIncludeTraceType) > 0 And e.wType='Y'))
				Order by wCurDateTime desc
		)
		--Select wCurDateTime From TmpAllIOUDateTime Order by wCurDatetime desc
		Select top 50 @pStartDateTime = convert(date, min(wCurDateTime)) From TmpAllIOUDateTime Group by wCurDatetime Order by wCurDateTime desc
	END
--Select @pStartDateTime;return;
	--------------------------------------------------------------------------------------------------------------------------------		
	--- Get B/F Balance of IOU
	;With TmpIOUAfterRtnList as (
		Select 'IOU' as wIOUType, replace(e.wTranType, 'R', 'O') as wTranType, '' as wType, e.wRefNo, e.wAgentCodeIn, sum(e.wAmount) as wAfterSettleAmt,sum(e.wAmountHKD) as wAfterSettleAmtHKD
			From eIOUTran e WITH (NOLOCK)
	Where 	Convert(date, e.wCurDateTime) >= @pStartDateTime
			And e.wTranType like '%R%'
			And e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
			And ((PATINDEX('%|IOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'IOU') or
				 (PATINDEX('%|CIOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'CH'  and  ((@sSHRInterfaceOn = 'N' and e.wAgentCodeIn = @pAgentCodeIn) or @sSHRInterfaceOn = 'Y')))
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn
		UNION ALL
		Select 'SP' as wIOUType, replace(e.wTranType, 'R', 'O') as wTranType, wType, e.wRefNo, e.wAgentCodeIn, sum(e.wAmount) as wAfterSettleAmt ,sum(e.wAmountHKD) as wAfterSettleAmtHKD 
			From eSpecialIOUTran e WITH (NOLOCK)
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
		SELECT sum((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmtHKD,0))) AS wOutstandingHKD,
			   sum((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0))) AS wOutstanding
			FROM
				eIOUTran iou WITH (NOLOCK)
				inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = iou.wAgentCodeIn
				LEFT JOIN TmpIOUAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn And ir.wIOUType = 'IOU'
			WHERE iou.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
				And iou.wTranType in ('SO', 'IO', 'CIO','PO')
				And (iou.wTranType In ('IO','CIO') or (iou.wTranType IN ('SO') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
				And (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) >= @pStartDateTime)
				AND	Convert(date, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) < @pStartDateTime	
				And ((PATINDEX('%|IOU|%', @pIncludeTraceType) > 0 and iou.wIOUType = 'IOU') or
					(PATINDEX('%|CIOU|%', @pIncludeTraceType) > 0 and iou.wIOUType = 'CH'  and  ((@sSHRInterfaceOn = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or @sSHRInterfaceOn = 'Y')))
	)
	,TmpBFBal_SIOU as (
		-- Special IOU
		SELECT sum((iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0) + isnull(ir.wAfterSettleAmt,0))) AS wOutstandingHKD,
			   sum((iou.wAmount - ISNULL(iou.wTotSetAmt, 0) + isnull(ir.wAfterSettleAmt,0))) AS wOutstanding
			FROM
				eSpecialIOUTran iou WITH (NOLOCK)
				inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = iou.wAgentCodeIn
				LEFT JOIN TmpIOUAfterRtnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn And ir.wIOUType = 'SP'
			WHERE  iou.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
				And iou.wTranType in ('SO', 'IO', 'CIO','TSO','CWO')
				And (iou.wTranType In ('IO','CIO') or (iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
				And (iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) >= @pStartDateTime)
				And	Convert(date, iou.wCurDateTime) < @pStartDateTime	
				And @sIncludeSpecialTran = 'Y'
				And ((PATINDEX('%|F|%', @pIncludeTraceType) > 0 And iou.wType='F') Or 
						(PATINDEX('%|Y|%', @pIncludeTraceType) > 0 And iou.wType='Y'))
	)
	Select @sBFIOUBalace = sum(isnull(s.wOutstandingHKD,0) + isnull(s1.wOutstandingHKD,0)) 
		from TmpBFBal_IOU s cross join TmpBFBal_SIOU s1;
	SET @sBFIOUBalace = (CASE WHEN @sBFIOUBalace is null THEN 0 ELSE @sBFIOUBalace END);
	------------Get 如果Check Out 前 已還錢的 而中途時間 已Cut Off 會把已還款的數 加在 已簽貸款 然後只顯示借錢 Record
	;With TmpIOUAfterOwnList as (
		Select 'IOU' as wIOUType, replace(e.wTranType, 'O', 'R') as wTranType, '' as wType, e.wRefNo, e.wAgentCodeIn,e.wCurrCode, sum(e.wAmountHKD) as wAfterOwnAmtHKD,sum(e.wAmount) as wAfterOwnAmt
			From eIOUTran e WITH (NOLOCK)
	Where 	Convert(date, ISNULL(e.wCheckOutDateTime,e.wCurDateTime)) >= @pStartDateTime
			And e.wTranType like '%O%'
			And e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
			And ((PATINDEX('%|IOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'IOU') or
				 (PATINDEX('%|CIOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'CH'  and  ((@sSHRInterfaceOn = 'N' and e.wAgentCodeIn = @pAgentCodeIn) or @sSHRInterfaceOn = 'Y')))
			And Convert(date, ISNULL(e.wCheckOutDateTime,e.wCurDateTime)) > e.wLastSettleDate
		Group by e.wTranType, e.wRefNo, e.wAgentCodeIn,e.wCurrCode
		UNION ALL
		Select 'SP' as wIOUType, replace(e.wTranType, 'O', 'R') as wTranType, wType, e.wRefNo, e.wAgentCodeIn,e.wSettleCurrCode AS wCurrCode, sum(e.wAmountHKD) as wAfterOwnAmtHKD ,sum(e.wAmount) as wAfterOwnAmt 
			From eSpecialIOUTran e WITH (NOLOCK)
		Where  Convert(date, ISNULL(e.wCheckOutDateTime,e.wCurDateTime)) >= @pStartDateTime			
			And e.wTranType like '%O%'
			And e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
			And @sIncludeSpecialTran = 'Y'
			And ((PATINDEX('%|F|%', @pIncludeTraceType) > 0 And e.wType='F') Or 
							  (PATINDEX('%|Y|%', @pIncludeTraceType) > 0 And e.wType='Y'))
			And Convert(date, ISNULL(e.wCheckOutDateTime,e.wCurDateTime)) > e.wLastSettleDate
		Group by e.wTranType, e.wType, e.wRefNo, e.wAgentCodeIn,e.wSettleCurrCode
	)
	,TmpBFBal_IOU as (
		-- IOU
		SELECT iou.wRefNo
			FROM
				eIOUTran iou WITH (NOLOCK)
				inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = iou.wAgentCodeIn
				INNER JOIN TmpIOUAfterOwnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn And ir.wIOUType = 'IOU'
			WHERE iou.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
				And iou.wTranType in ('SR', 'IR', 'CIR','PR')
				And (iou.wTranType In ('IR','CIR') or (iou.wTranType IN ('SR') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
				--And (iou.wStatus = 'O' or convert(date, CASE WHEN iou.wCheckOutDateTime > iou.wLastSettleDate THEN iou.wCheckOutDateTime ELSE iou.wLastSettleDate END) >= @pStartDateTime)
				AND	Convert(date, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) < @pStartDateTime	
				And ((PATINDEX('%|IOU|%', @pIncludeTraceType) > 0 and iou.wIOUType = 'IOU') or
					(PATINDEX('%|CIOU|%', @pIncludeTraceType) > 0 and iou.wIOUType = 'CH'  and  ((@sSHRInterfaceOn = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or @sSHRInterfaceOn = 'Y')))
				
		UNION
		SELECT iou.wRefNo
			FROM
				
				eSpecialIOUTran iou WITH (NOLOCK)
				inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = iou.wAgentCodeIn
				INNER JOIN TmpIOUAfterOwnList ir on ir.wTranType=iou.wTranType And ir.wRefNo=iou.wRefNo And ir.wAgentCodeIn=iou.wAgentCodeIn And ir.wIOUType = 'IOU'
			WHERE iou.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
				And iou.wTranType in ('SR', 'IR', 'CIR')
				And (iou.wTranType In ('IR','CIR') or (iou.wTranType IN ('SR') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
				--And (iou.wStatus = 'O' or convert(date, CASE WHEN iou.wCheckOutDateTime > iou.wLastSettleDate THEN iou.wCheckOutDateTime ELSE iou.wLastSettleDate END) >= @pStartDateTime)
				AND	Convert(date, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) < @pStartDateTime	
				And ((PATINDEX('%|IOU|%', @pIncludeTraceType) > 0 and iou.wIOUType = 'IOU') or
					(PATINDEX('%|CIOU|%', @pIncludeTraceType) > 0 and iou.wIOUType = 'CH'  and  ((@sSHRInterfaceOn = 'N' and iou.wAgentCodeIn = @pAgentCodeIn) or @sSHRInterfaceOn = 'Y')))
		
	)
	
	

	SELECT @sBFIOUBalace = @sBFIOUBalace + (ISNULL(SUM(wAfterOwnAmtHKD),0) * -1) FROM TmpIOUAfterOwnList
	WHERE wRefNo IN (SELECT tirl.wRefNo FROM TmpBFBal_IOU  tirl)
	-----------------------------------------------------------------------------------------------------
	--Select @sBFIOUBalace;return;
	--------------------------------------------------------------------------------------------------------------------------------	
	;With TmpAllIOU as (
		-- IOU
		Select e.wCompNo, ISNULL(e.wCheckOutDateTime,e.wCurDateTime) AS wCurDateTime, e.wTranType, 
				(CASE WHEN e.wTranType In ('IO','IR') THEN 'IOU' 
					  WHEN e.wTranType In ('SO','SR') THEN N'股本' 
					  WHEN e.wTranType In ('CIO','CIR') THEN N'公U' 
					  WHEN e.wTranType IN ('PO','PR') THEN 'Poker Marker'
				 ELSE '' END) as wIOUTypeDesc, (CASE WHEN e.wTranType like '%R%' THEN N'還' ELSE N'借' END) as wTypeDesc,
				e.wAgentCodeIn, e.wCustomerRid, e.wRefNo,e.wCurrCode,e.wAmount, e.wAmountHKD AS wAmountHKD, '' as wSiteDesc, e.wRemark, e.wUpdBy, e.wCageTotal, e.wGroupTotal, e.wGroupAllTotal,
				e.wIsVoid, e.wVoidRid, e.wSettleCompNo, e.wCageCodeIn 
			From eIOUTran e WITH (NOLOCK)
			inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = e.wAgentCodeIn 
			Where  	Convert(date, ISNULL(e.wCheckOutDateTime,e.wCurDateTime)) >= @pStartDateTime
					And e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
					And (e.wTranType In ('IO','CIO','IR','CIR') or (e.wTranType IN ('SO','SR') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
					And ((PATINDEX('%|IOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'IOU') or
						(PATINDEX('%|CIOU|%', @pIncludeTraceType) > 0 and e.wIOUType = 'CH' and  ((@sSHRInterfaceOn = 'N' and e.wAgentCodeIn = @pAgentCodeIn) or @sSHRInterfaceOn = 'Y')))
		Union All
		-- 營運, 海外
		Select s.wCompNo, ISNULL(s.wCheckOutDateTime,s.wCurDateTime) AS wCurDateTime, s.wTranType, 
				(CASE WHEN s.wType ='Y' THEN N'營運' 
					  WHEN s.wType ='F' THEN N'海外' 
					  WHEN s.wType ='C' THEN N'現金' 
				 ELSE '' END) as wIOUTypeDesc, (CASE WHEN wTranType like '%R%' THEN N'還' ELSE N'借' END) as wTypeDesc,
				s.wAgentCodeIn, s.wCustomerRid, s.wRefNo,s.wSettleCurrCode AS wCurrCode ,s.wAmount as wAmount,s.wAmountHKD as wAmountHKD, isnull((CASE WHEN s.wType = 'F' THEN u.wTitle ELSE s.wBetLocation END),'') as wSiteDesc,
				s.wRemark, s.wUpdBy, 0 as wCageTotal, s.wGroupTotal, s.wGroupAllTotal, wIsVoid, wVoidRid, wSettleCompNo, s.wCageCodeIn 
			From eSpecialIOUTran s WITH (NOLOCK)
			inner join mAgent ag2 WITH (NOLOCK) on ag2.wAgentCodeIn = s.wAgentCodeIn
			Left Join (Select wType, wCode, wTitle from mLookup WITH (NOLOCK) Where wType = 'IOUSITE') u on u.wCode = s.wSite
			Where 	Convert(date, s.wCurDateTime) >= @pStartDateTime
					And s.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
					And (s.wTranType In ('IO','CIO','IR','CIR') or (s.wTranType IN ('SO','TSO','SR','TSR','CWO','CWR') and ag2.wShareLevel = @sRequestAgentShareLevel) or @pShow2ndShareIOU = 'Y')
					And @sIncludeSpecialTran = 'Y'
					And ((PATINDEX('%|F|%', @pIncludeTraceType) > 0 And s.wType='F') Or 
						(PATINDEX('%|Y|%', @pIncludeTraceType) > 0 And s.wType='Y'))
	)
	Insert into #sTmpIOUList
		Select f.wCompNo, f.wCurDateTime, f.wTranType, f.wIOUTypeDesc, f.wTypeDesc, f.wAgentCodeIn, f.wCustomerRid, f.wRefNo,f.wCurrCode,wAmount =  convert(numeric(18, 4), f.wAmount),wAmountHKD =  convert(numeric(18, 4), f.wAmountHKD), f.wSiteDesc,
   			   f.wRemark, f.wUpdBy, f.wCageTotal, f.wGroupTotal, f.wGroupAllTotal, f.wIsVoid, f.wVoidRid, f.wSettleCompNo,
			   c.wCName as wCompCName, a.wAgentCode_Display, a.wCName as wAgentCName, cust.wCustCName, u.wCName as wUserCName, 0 as wGroupAllTotal_Real, mcg.wCName AS wCageCName
		From TmpAllIOU f
		Left Join mCompany c WITH (NOLOCK) on c.wCompNo = f.wCompNo
		Left Join mAgent a WITH (NOLOCK) on a.wAgentCodeIn = f.wAgentCodein
		Left Join mUsr u WITH (NOLOCK) on u.RowId = f.wUpdBy
		Left Join mCustomer cust WITH (NOLOCK) on cust.RowID = f.wCustomerRid
		LEFT JOIN dbo.mCage mcg WITH(NOLOCK) ON mcg.wCageCodeIn = f.wCageCodeIn
		Order by wCurDateTime desc
	------------------------------------------------------------------------------------------
	-- Calculate wGroupAllTotal_Real From @sBFIOUBalace
	Declare @sUpdRowID bigint, @sGroupAllTotal_Real numeric(18,6), @sAmount numeric(18,6)
	Set @sGroupAllTotal_Real = @sBFIOUBalace;
	---
	DECLARE curTran CURSOR FOR 
		SELECT RowID, (wAmountHKD * (CASE WHEN wTranType like '%R%' THEN -1 ELSE 1 END)) as wAmount 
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

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sTmpIOUList') IS NOT NULL
		DROP TABLE #sTmpIOUList
END




GO
