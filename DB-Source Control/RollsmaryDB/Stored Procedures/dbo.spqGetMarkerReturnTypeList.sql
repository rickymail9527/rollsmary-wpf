SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸歸還類別表
*/
CREATE PROCEDURE [dbo].[spqGetMarkerReturnTypeList]
(
	/*
		exec spqGetMarkerReturnTypeList '', 'N', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '08/01/2012', '09/28/2012', '', '', 'Y', '', ''
		exec spqGetMarkerReturnTypeList '1000010180', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '08/01/2012', '09/28/2012', '', '', 'Y', '', ''
		exec spqGetMarkerReturnTypeList '1000048649', 'Y', '10,15,16,17,18,19,21,22,23,25,40,50,60,70,90', '01/01/2015', '02/28/2015', '', '', 'Y', '', ''
	*/
	@pAgentCodeIn       AS			varchar(14) = null,
	@pShowSubLevel      AS			varchar(1) = null,		-- Y = 下線 / N = 單一
    @pCompNo			AS			VARCHAR(200) = NULL,
	@pFDate				as			datetime = null,		-- 還款日期 (from)
	@pTDate				as			datetime = null,		-- 還款日期 (to)
	@pRefNo       		AS			varchar(15) = NULL,
	@pReturnType	    as			varchar(10),			-- 歸還類 ('' = 全部, R= 存M還M, M= M還M, C= 現碼還M, W= 贏錢回舊M, S= 佣金回M )
	@pUseCurDateTimeFilter	AS VARCHAR(1) = 'Y',	-- use account date (Y - wDate, N - wCurDateTime)
	@pLineGrp       AS			nvarchar(10),
	@pType			AS VARCHAR(5) -- CH 現金借貸, IOU 借貸 CC 現金碼 '' 全部
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );
   	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	) 
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int
	);

	Create table #MarkerReturnTypeList (		
		wCompNo int,
		wCompanyName nvarchar(30),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(40),
		wAgentCodeIn varchar(14),
		wAgentName nvarchar(40),
		wBorrower nvarchar(100),
		wRefNo varchar(15),
		wIOUDate datetime,
		wTranType varchar(5),
		wTranTypeName nvarchar(5),
		wIOUAmount NUMERIC(18,4),
		wRtnAmt NUMERIC(18,4),
		wDeposit_toM NUMERIC(18,4),
		wReturnM_toM NUMERIC(18,4),
		wCashChip_toM NUMERIC(18,4),
		wWinCash_toM NUMERIC(18,4),
		wComm_toM NUMERIC(18,4),
		wRtnDate datetime,
		wUpdBy bigint,
		wUpdByName nvarchar(30),
		wCurrCode varchar(3) NULL DEFAULT ''		
	);
	/* -- for VS edmx
	Declare  @MarkerReturnTypeList table (		
		wCompNo int,
		wCompanyName nvarchar(30),
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(40),
		wAgentCodeIn varchar(14),
		wAgentName nvarchar(40),
		wBorrower nvarchar(100),
		wRefNo varchar(15),
		wIOUDate datetime,
		wTranType varchar(5),
		wTranTypeName nvarchar(5),
		wIOUAmount NUMERIC(18,4),
		wRtnAmt NUMERIC(18,4),
		wDeposit_toM NUMERIC(18,4),
		wReturnM_toM NUMERIC(18,4),
		wCashChip_toM NUMERIC(18,4),
		wWinCash_toM NUMERIC(18,4),
		wComm_toM NUMERIC(18,4),
		wRtnDate datetime,
		wUpdBy bigint,
		wUpdByName nvarchar(30),
		wCurrCode varchar(3) NULL DEFAULT ''	
	)
	SELECT * FROM @MarkerReturnTypeList; return;
	*/
	---SHR Mode-------------------------------------------------------------------------------------------------	
    Declare @sAgentCount int, @sEndDateTime as datetime
	declare @sYearMth varchar(6), @sDefaultMainCompNo int	
	Declare @sSHRInterfaceOn VARCHAR(1)='N'
			
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN 
		SET @sSHRInterfaceOn='Y'
	END
	IF (@pUseCurDateTimeFilter = 'Y') BEGIN
		SET @pFDate = CONVERT(DATE,@pFDate)
		SET @pTDate = CONVERT(DATE,@pTDate)
	END 
	---------------
	--
	IF (@pLineGrp = '') BEGIN
		INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
	END
    --
    Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null  	
	---------------------------------------------------------------------------------------------------	
    -- Get AgentLevel List
    declare @sCompShiftDate datetime
	Declare @sLocationGrp varchar(15)
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @sLocationGrp)	
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And Convert(date, GETDATE()) between wStartDate And wEndDate 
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
				Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0 as wLevel
				From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N','',@pAgentCodeIn,'0','Y') vs
				INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = vs.wAgentCodeIn
				where
					((@pShowSubLevel = 'N' And vs.wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
					(@pShowSubLevel In ('Y') And vs.wLvlAgentCodeIn = @pAgentCodeIn))
					AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ISNULL(ma.wViewGrp, '') = @pLineGrp)
		---------------------------------------------
	end    
	---------------------------------------------------------------------------------------------------	
	--- Normal Marker
	Insert into #MarkerReturnTypeList
	select rtn.wCompNo, comp.wCName as wCompanyName, ag.wAgentCode, ag.wAgentCode_Display, rtn.wAgentCodeIn, ag.wCName as wAgentName, isnull(mc.wCustCName,'') as wBorrower, 
			rtn.wRefNo, iou.wCurDateTime as wIOUDate, iou.wTranType, 
			(case iou.wTranType 
				when 'IO' then N'IOU'
				when 'SO' then N'股本'
				when 'CIO' then N'公司IOU'
				else iou.wTranType 
				end) as wTranTypeName,
			iou.wAmount as wIOUAmount, 
			rtn.wAmount as wRtnAmt,
			(case when rtn.wReturnType='R' then 1 else 0 end) * rtn.wAmount as wDeposit_toM,
			(case when rtn.wReturnType='M' then 1 else 0 end) * rtn.wAmount as wReturnM_toM,
			(case when rtn.wReturnType='C' then 1 else 0 end) * rtn.wAmount as wCashChip_toM,
			(case when rtn.wReturnType='W' then 1 else 0 end) * rtn.wAmount as wWinCash_toM,
			(case when rtn.wReturnType='S' then 1 else 0 end) * rtn.wAmount as wComm_toM,
			rtn.wCurDateTime as wRtnDate, rtn.wUpdBy, usr.wCName as wUpdByName,
			rtn.wCurrCode
		from eIOUTran rtn 
			inner join eIOUTran iou on rtn.wRefNo = iou.wRefNo and iou.wTranType in ('SO','IO','CIO','PO')
			inner join #sTmpLevelList v on v.wAgentCodeIn=rtn.wAgentCodeIn
			inner join mAgent ag on rtn.wAgentCodeIn = ag.wAgentCodeIn 			
			inner join mCompany comp on comp.wCompNo=rtn.wCompNo 
			left join mUsr usr on usr.RowID = rtn.wUpdBy 
			Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
			LEFT JOIN mCustomer mc on rtn.wCustomerRid=mc.RowID
			Left Join #TmpExcludeAgentLst at on at.rAgentCodeIn = rtn.wAgentCodeIn and at.rCompNo = rtn.wCompNo
		where 
			rtn.wTranType in ('SR', 'IR', 'CIR','PR')
		AND
			(CASE WHEN @pUseCurDateTimeFilter='Y' THEN iou.wCurDateTime ELSE rtn.wDate END) between  @pFDate and @pTDate  
		AND
			(@pCompNo = '' OR rtn.wCompNo In (Select wCompNo From @sCompList))
		AND
    		(@pRefNo = '' OR rtn.wRefNo = @pRefNo)
		AND 
			(@pReturnType='' OR @pReturnType = rtn.wReturnType )
		AND
			((@pLineGrp = '' AND at.rAgentCodeIn is null) OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
		And	(iou.wTranType In ('IO','CIO','PR') or  
				(iou.wTranType IN ('SO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)
		And 
			(@pType = '' Or iou.wIOUType = @pType)
	--- Special Marker
	IF (@sSHRInterfaceOn = 'Y') BEGIN
		Insert into #MarkerReturnTypeList
		select rtn.wCompNo, comp.wCName as wCompanyName, ag.wAgentCode, ag.wAgentCode_Display, rtn.wAgentCodeIn, ag.wCName as wAgentName, isnull(mc.wCustCName,'') as wBorrower, 
				rtn.wRefNo, iou.wCurDateTime as wIOUDate, iou.wTranType, 
				(case iou.wTranType 
					when 'IO' then N'IOU'
					when 'SO' then N'股本'
					when 'CIO' then N'公司IOU'
					when 'TSO' then N'暫存'
					when 'CWO' then N'客人未取'
					else iou.wTranType 
					end) as wTranTypeName,
				iou.wAmountHKD as wIOUAmount, 
				rtn.wAmountHKD as wRtnAmt,
				(case when rtn.wReturnType='R' then 1 else 0 end) * rtn.wAmountHKD as wDeposit_toM,
				(case when rtn.wReturnType='M' then 1 else 0 end) * rtn.wAmountHKD as wReturnM_toM,
				(case when rtn.wReturnType='C' then 1 else 0 end) * rtn.wAmountHKD as wCashChip_toM,
				(case when rtn.wReturnType='W' then 1 else 0 end) * rtn.wAmountHKD as wWinCash_toM,
				(case when rtn.wReturnType='S' then 1 else 0 end) * rtn.wAmountHKD as wComm_toM,
				rtn.wCurDateTime as wRtnDate, rtn.wUpdBy, usr.wCName as wUpdByName,
				rtn.wCurrCode			
			from eSpecialIOUTran rtn 
				inner join eSpecialIOUTran iou on rtn.wType = iou.wType And rtn.wRefNo = iou.wRefNo and iou.wTranType in ('SO','IO','CIO','TSO','CWO')
				inner join #sTmpLevelList v on v.wAgentCodeIn=rtn.wAgentCodeIn
				inner join mAgent ag on rtn.wAgentCodeIn = ag.wAgentCodeIn 			
				inner join mCompany comp on comp.wCompNo=rtn.wCompNo 
				left join mUsr usr on usr.RowID = rtn.wUpdBy 
				Left join mAgent ag2 on ag2.wAgentCodeIn = v.wLvlAgentCodeIn
				LEFT JOIN mCustomer mc on rtn.wCustomerRid=mc.RowID
				Left Join #TmpExcludeAgentLst at on at.rAgentCodeIn = rtn.wAgentCodeIn and at.rCompNo = rtn.wCompNo
			where 
				rtn.wType In ('F','Y')
			And
				rtn.wTranType in ('SR', 'IR', 'CIR','TSR','CWR')
			AND
				--CONVERT(date, (CASE WHEN @pUseCurDateTimeFilter='Y' THEN iou.wCurDateTime ELSE rtn.wDate END)) between @pFDate and @pTDate  
				(CASE WHEN @pUseCurDateTimeFilter='Y' THEN iou.wCurDateTime ELSE rtn.wDate END) between  @pFDate and @pTDate  
			AND
				(@pCompNo = '' OR rtn.wCompNo In (Select wCompNo From @sCompList))
			AND
    			(@pRefNo = '' OR rtn.wRefNo = @pRefNo)
			AND 
				(@pReturnType='' OR @pReturnType = rtn.wReturnType )
			AND
				((@pLineGrp = '' AND at.rAgentCodeIn is null) OR ag.wLineGrp = @pLineGrp)
			And	(iou.wTranType In ('IO','CIO') or  
					(iou.wTranType IN ('SO','TSO','CWO') and ag2.wShareLevel = ag.wShareLevel) or ag2.wShareLevel is null)				
	END
	--- return Result
	Select * from #MarkerReturnTypeList

	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#MarkerReturnTypeList') IS NOT NULL
		DROP TABLE #MarkerReturnTypeList
END







GO
