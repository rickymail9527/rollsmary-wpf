SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetIOUPenalty_Dtl_PO]
(	
	/*
		版面: 罰息計算及生成 (普通) Sql Agent Schedule Generate (00:15)

		-- Get IOU List 
		/*************
		IOU will skip at below condition:
		1. wAgentCodeInRoll not equal to select agent
		2. Penalty Rate of IOU is Zero
		3. IOU add after the CutOffDate
		4. IOU Settle before the CutOffDate
		5. Is Not a Expiry IOU
		6. The IOU is Disable Permanent
		7. Not In valid LineGrp
		**************/ 
		exec spqGetIOUPenalty_Dtl 10, 10, '', '', null, '201210', '09/30/2012', '10/30/2012', '', 'N', 'N', '', 'Y', 0
		exec spqGetIOUPenalty_Dtl 10, 10, '', '', null, '201210', null, null, '', 'N', 'N', '', 'Y', 0
		exec spqGetIOUPenalty_Dtl 10, 10, '', '', '05/25/2014', '', null, null, '', 'N', 'N', '',  'Y', 0
		exec spqGetIOUPenalty_Dtl 10, 10, '', '', '01/07/2015', '', null, null, '', 'N', 'N', '',  'N', 0
	*/
	@pCompMainNo INT,
	@pCompNo INT,
	@pAgentCodeIn VARCHAR(14),
	@pRefNo VARCHAR(15),
	@pGenerateDate DATETIME,
	@pYearMth VARCHAR(6),	
	@pStartDate DATETIME,
    @pCutOffDate DATETIME,    
    @pLineGrp NVARCHAR(10),
    @pShowDisable VARCHAR(1),
    @pShowRemainPenalty VARCHAR(1),
    @pShowLineGrp NVARCHAR(10),		-- 只顯示 one line Group (A-Z)	
	@pPreview VARCHAR(1),  -- Y/N
    @pUpdBy BIGINT
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	Create table #sCompList
    (
		wCompNo Int		
	);
	Create table #sIOUList_Fin
    (
		wRowID bigint IDENTITY(1,1) NOT NULL,
		wDisPerm varchar(1),
		wDisCur varchar(1),    
		wAgentCodeIn varchar(14),
		wAgentCodeInRoll varchar(14),
		wIOURid bigint,
		wRtnRid bigint,
		wSortId int,
        wCompNo int,
        wCageCodeIn varchar(14),
        wDate datetime,
        wTranType varchar(5),
        wRefNo varchar(15),
		wCurrCode varchar(3),
		wFxRate	NUMERIC(12,6),
        wAmount NUMERIC(18,4),        
        wPenaltyRate NUMERIC(18,4),
        wCreditDay int,        
        wPenaltyStartDate datetime,        
        wRtnTranType varchar(5),
        wBFStartDate datetime,
        wBFRemainAmt NUMERIC(18,4),
        wCutOffDate datetime,
        wBFPenalty NUMERIC(18,4),
        wCurPenaltyRtn NUMERIC(18,4),
        wCurPenalty NUMERIC(18,4),
        wRemainPenalty NUMERIC(18,4),  
        wPenaltyDay int,      
        wCurTotRtnAmt NUMERIC(18,4),
        wLastRtnDate datetime,        
        wLastRemain NUMERIC(18,4),
		wMthInterest NUMERIC(18,4),
		wMthInterest_PenaltyDeduct NUMERIC(18,4),
        wRecType varchar(2),
        wPenaltyRID bigint,         		
    );
	CREATE CLUSTERED INDEX IDX_IOUFIN1 ON #sIOUList_Fin (wRowId)
	CREATE NONCLUSTERED INDEX IDX_IOUFIN2 ON #sIOUList_Fin (wRecType, wIOURid)
	Create table #sIOUList
    (
		wRecRid int,
		wDisPerm varchar(1),
		wDisCur varchar(1),    
		wAgentCodeIn varchar(14),
		wAgentCodeInRoll varchar(14),
		wIOURid bigint,
		wRtnRid bigint,
		wSortId int,
        wCompNo int,
        wCageCodeIn varchar(14),
        wDate datetime,
        wTranType varchar(5),
        wRefNo varchar(15),
		wCurrCode varchar(3),
		wFxRate	NUMERIC(12,6),
        wAmount NUMERIC(18,4),        
        wPenaltyRate NUMERIC(18,4),
        wCreditDay int,        
        wPenaltyStartDate datetime,        
        wRtnTranType varchar(5),
        wBFStartDate datetime,
        wBFRemainAmt NUMERIC(18,4),
        wCutOffDate datetime,
        wBFPenalty NUMERIC(18,4),
        wCurPenaltyRtn NUMERIC(18,4),
        wCurPenalty NUMERIC(18,4),                
        wRemainPenalty NUMERIC(18,4),  
        wPenaltyDay int,      
        wCurTotRtnAmt NUMERIC(18,4),
		wCurTotRtnCount smallint,
        wLastRtnDate datetime,        
        wLastRemain NUMERIC(18,4),
		wMthInterest NUMERIC(18,4),
        wRecType varchar(2),
        wPenaltyRID bigint,                
    );
	--CREATE CLUSTERED INDEX IDX_2 ON #sIOUList (wIOURid, wRecRid)
	Create table #sIOURtnCountList
    (
		wAgentCodeIn varchar(14),
		wRefNo varchar(15),
		wRtnCount int
    );  
	CREATE CLUSTERED INDEX IDX_3 ON #sIOURtnCountList (wAgentCodeIn, wRefNo)
 	Create table #sIOUBFRtnList
    (
		wRecRid int,
		wIOURid bigint,
        wBFLastRtnDate datetime,
		wCurrCode varchar(3),
		wFxRate	NUMERIC(12,6),
        wBFRtnAmt NUMERIC(18,4)        
    );  
    Create table #sIOURtnList 
    (
		wRecRid int,
		wAgentCodeIn varchar(14),
		wAgentCodeInRoll varchar(14),
		wIOURid bigint,
		wRtnRid bigint,
		wSortId int,
		wPenaltyStartDate datetime,
    	wRtnDate datetime,
    	wBFRemain NUMERIC(18,4),            
        wPenaltyDay int,
        wPenaltyRate NUMERIC(18,4),
        wPenalty NUMERIC(18,4),
		wCurrCode nvarchar(5),
		wFxRate	NUMERIC(12,6),
        wRtnAmt NUMERIC(18,4),
        wRemainAmt NUMERIC(18,4)
    );  
    Create table #sLineGrpLst
    (
        wLineGrp nvarchar(10),
    );
    Create table #sIOUPenaltyLst
    (
		wRowID bigint IDENTITY(1,1) NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wCageCodeIn] [varchar](14) NOT NULL,
		[wDate] [datetime] NULL,
		[wShift] [char](1) NULL,
		[wCurDateTime] [datetime] NULL,
		[wPeriodCodeIn] [varchar](14) NULL,
		[wTranNo] [varchar](15) NULL,
		[wAgentCodeIn] [varchar](18) NOT NULL,
		[wCurrCode]  [varchar](3) NULL,
		wFxRate	NUMERIC(12,6),
		[wInAmt] NUMERIC(18,4) NULL,
		[wOutAmt] NUMERIC(18,4) NULL,
		[wSettleTranNo] [varchar](14) NULL,
		[wTotSettleAmt] NUMERIC(18,4) NULL,
		[wItemType] [varchar](15) NULL,
		[wRemark] [nvarchar](150) NULL,
		[wUpdBy] [bigint] NULL,
		[wUpdDt] [datetime] NULL,
		[wRefNo] [varchar](15) NULL,
		[wIOURid] [bigint] NULL,
		[wCreateDate] [datetime] NULL,
		[wAmount] NUMERIC(18,4) NULL,
		[wCreditDays] [int] NULL,
		[wPenaltyStartDate] [datetime] NULL,
		[wBFRemain] NUMERIC(18,4) NULL,
		[wRtnAmt] NUMERIC(18,4) NULL,
		[wRtnDate] [datetime] NULL,
		[wPenaltyDays] [int] NULL,
		[wPenaltyRate] NUMERIC(18,4) NULL,
		[wCurPenalty] NUMERIC(18,4) NULL,
		[wRemainAmt] NUMERIC(18,4) NULL,
		[wDisable_Permanent] [smallint] NULL,
		[wDisable_Current] [smallint] NULL,
		[wStatus] [varchar](10) NULL,
		[wYearMth] [varchar](6) NULL,
		[wLastGenDate] [datetime] NULL,
		[wRecAction] [varchar](1) NULL,
		[wPenaltyRid] [bigint] NULL
	);
	CREATE table #sMthInterestList
	(
		--wRowID bigint IDENTITY(1,1) NOT NULL,		
		wAgentCodeIn varchar(14) NOT NULL,
		wMthInterest NUMERIC(18,4)
	)
	CREATE CLUSTERED INDEX IDX_Mi1 ON #sMthInterestList (wAgentCodeIn)
	CREATE TABLE #sIOUPenaltyHdr
	(		
		[wCompNo] [int] NOT NULL,
		[wCageCodeIn] [varchar](14) NOT NULL,
		[wDate] [datetime] NULL,
		[wShift] [char](1) NULL,
		[wCurDateTime] [datetime] NULL,
		[wPeriodCodeIn] [varchar](14) NULL,
		[wTranNo] [varchar](14) NULL,
		[wAgentCodeIn] [varchar](14) NOT NULL,
		[wCurrCode]  [varchar](3) NULL,
		wFxRate	NUMERIC(12,6),
		[wInAmt] NUMERIC(18,4) NULL,
		[wOutAmt] NUMERIC(18,4) NULL,
		[wSettleTranNo] [varchar](14) NULL,
		[wTotSettleAmt] NUMERIC(18,4) NULL,
		[wItemType] [varchar](15) NULL,
		[wRemark] [nvarchar](150) NULL,
		[wUpdBy] [bigint] NULL,
		[wUpdDt] [datetime] NULL,
		[wRefNo] [varchar](15) NULL,
		[wIOURid] [bigint] NULL,
		[wCreateDate] [datetime] NULL,
		[wAmount] NUMERIC(18,4) NULL,
		[wCreditDays] [int] NULL,
		[wPenaltyStartDate] [datetime] NULL,
		[wBFRemain] NUMERIC(18,4) NULL,
		[wRtnAmt] NUMERIC(18,4) NULL,
		[wRtnDate] [datetime] NULL,
		[wPenaltyDays] [int] NULL,
		[wPenaltyRate] NUMERIC(18,4) NULL,
		[wCurPenalty] NUMERIC(18,4) NULL,
		[wRemainAmt] NUMERIC(18,4) NULL,
		[wDisable_Permanent] [smallint] NULL,
		[wDisable_Current] [smallint] NULL,
		[wStatus] [varchar](10) NULL,
		[wActionType] [varchar](10) NULL,
		[wLastSettleDate] [datetime] NULL,
		[wPenaltyRID] [bigint] NULL,
		[wSystem] [varchar](1) NULL,
		[wYearMth] [varchar](6) NULL,
		[wLastGenDate] [datetime] NULL,
	)
	Create table #sIOUListExclude
    (
		wIOURid bigint,
        wRefNo varchar(15)
    );
	-- use for generate class mode at wcf
	--Declare @sIOUList Table
 --   (
	--	wRecRid int,
	--	wDisPerm varchar(1),
	--	wDisCur varchar(1),    
	--	wCompLocation NVARCHAR(15),    
	--	wAgentCodeIn varchar(18),
	--	wAgentCodeInRoll varchar(18),
	--	wIOURid bigint,
	--	wRtnRid bigint,
	--	wSortId int,
 --       wCompNo int,
 --       wCageCodeIn nvarchar(10),
 --       wDate datetime,
 --       wTranType nvarchar(5),
 --       wRefNo nvarchar(15),
 --       wAmount NUMERIC(18,4),        
 --       wPenaltyRate NUMERIC(18,4),
 --       wCreditDay int,        
 --       wPenaltyStartDate datetime,        
 --       wRtnTranType nvarchar(5),
 --       wBFStartDate datetime,
 --       wBFRemainAmt NUMERIC(18,4),
 --       wCutOffDate datetime,
 --       wBFPenalty NUMERIC(18,4),
 --       wCurPenaltyRtn NUMERIC(18,4),
 --       wCurPenalty NUMERIC(18,4),                
 --       wRemainPenalty NUMERIC(18,4),  
 --       wPenaltyDay int,      
 --       wCurTotRtnAmt NUMERIC(18,4),
 --       wLastRtnDate datetime,        
 --       wLastRemain NUMERIC(18,4),
 --       wRecType nvarchar(2),
 --       wPenaltyRID bigint                
 --   );
	--SELECT * FROM @sIOUList
   
	---------------------------------------------------------------------------------------------
	--SET @pPreview = 'Y';
    ---------------------------------------------------------------------------------------------
    Declare @sDefaultMainCompNo int, @sStartDate datetime, @sCutOffDate datetime, @sOtherLineGrp nvarchar(50), @sDefaultMainCageCodeIn VARCHAR(14)
	Declare @sPeriodStartDate datetime, @sPeriodEndDate datetime, @sProcessStartDate datetime, @sProcessCutOffdate datetime
    Declare @sPenaltyCode varchar(15), @sRtnCount int, @sMaxRtnCount int
    Declare @sInclude smallint, @sExcludeLineGrp nvarchar(30), @sBase int, @sPenaltyBase int
    Declare @sCageCodeIn varchar(14), @sPeriodCodeIn varchar(14), @sPenaltyCount int, @sCurDate DATETIME
	Declare @sLastGenDate datetime, @sCompGrpID nvarchar(50), @sMType nvarchar(10)
    SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(@pCompMainNo, '');
	SET @sDefaultMainCageCodeIn = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)
    SET @sPenaltyCode = 'IOU_PENALTY';    
    SET @sBase = 10000;
	SET @sPenaltyBase = 1000;
    SET @sCurDate = CONVERT(date, GETDATE()); 
	SET @sCompGrpID = (Select wValue from mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
	SET @sMType = 'IOU';

	----------------------------------------------------------------------------------------------------------------------
	-- For 信貸要求 (新年 / 十一黃金週)期間 (eg. 2017/01/28 - 02/11, 2017/10/01 - 10/08) 到期Marker唔計罰息
	-- OP#12930
	DECLARE @sSpecial_Free_Of_Penalty_StartDate DATETIME, @sSpecial_Free_Of_Penalty_EndDate DATETIME
	SELECT @sSpecial_Free_Of_Penalty_StartDate = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SPECIAL_FREE_PENALTY_START_DATE'
	SELECT @sSpecial_Free_Of_Penalty_EndDate = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SPECIAL_FREE_PENALTY_END_DATE'

	----------------------------------------------------------------------------------------------------------------------
    IF (@pCompMainNo = -1 Or @pCompNo = -1) return;
	-- if no generate Date, no yearmth, no startdate and no cutoffdate, then no action
    -- IF (@pGenerateDate is null And @pYearMth = '' And @pStartDate is null And @pCutOffDate is null) return;
	if (@pGenerateDate is null) return;
    ----------------------------------------------------------------------------------------------------------------------    
	-- Get Line Group Info
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		-- 20160826 Special for Suncity (Q, R Line) OP#2874, 3119 -- [太陽城gen] => Q線 (all company marker start at 16/07/2016), R線 - (除銀3外, all marker)
		INSERT INTO #sLineGrpLst
			SELECT wLineGrp FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, '') WHERE (wLineGrp != '' AND wLineGrp NOT IN ('Q','R'));
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO #sLineGrpLst SELECT @pLineGrp
	END
    ----------------------------------------------------------------------------------------------------------------------	
    -- Get StartDate, CutOffDate and YearMth base on different condition
    SET @sStartDate = @pStartDate;
    SET @sCutOffDate = @pCutOffDate
    -- if have generate date 
    IF (@pGenerateDate is not null) BEGIN
		SET @sCutOffDate = @pGenerateDate;
		Select @sStartDate = p.wStartDate, @sPeriodStartDate = p.wStartDate, @sPeriodEndDate = p.wEndDate, @pYearMth = p.wYear+p.wMonth
			From mSettlePeriod p 
			Where p.wCompNo = @sDefaultMainCompNo AND p.wCageCodeIn = @sDefaultMainCageCodeIn  And @sCutOffDate between p.wStartDate And p.wEndDate
		-- Get Last Generate Date
		Select @sLastGenDate = MAX(d.wDate) from eIOUPenalty i
			inner Join eIOUPenaltyDtl d on d.wPenaltyRID = i.RowID And d.wStatus = 'A' And d.wType ='D'
			inner Join mAgent m on m.wAgentCodeIn=i.wAgentCodeIn
			Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
		Where i.wCompNo = @sDefaultMainCompNo AND i.wCageCodeIn = @sDefaultMainCageCodeIn And i.wYearMth = @pYearMth And i.wSystem ='Y'
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			And i.wMType=@sMType
		--
		SET @sStartDate = (CASE WHEN @sLastGenDate IS NULL THEN @sStartDate
								WHEN @sLastGenDate IS NOT NULL AND @sLastGenDate = @sPeriodEndDate THEN @sPeriodEndDate
								ELSE DATEADD(DAY, 1, @sLastGenDate) END)
    END
	SET @sStartDate = @pStartDate
	SELECT @sStartDate AS startDate, @sCutOffDate AS CutOffDate
	/*
    -- if have yearmth
    ELSE IF (@pYearMth != '' And @sStartDate is null And @sCutOffDate is null)
    BEGIN
		Select top 1 @sStartDate = wStartDate, @sCutOffDate = wEndDate from mSettlePeriod 
			Where wCompNo = @sDefaultMainCompNo And wYear + wMonth = @pYearMth
	END
	-- if have startdate and enddate 
	ELSE IF (@pStartDate is not null And @pCutOffDate is not null)
	BEGIN
		SET @sStartDate = @pStartDate;
		SET @sCutOffDate = @pCutOffDate;
		Select top 1 @pYearMth = wYear+wMonth from mSettlePeriod 
			Where wCompNo = @sDefaultMainCompNo And @sStartDate between wStartDate And wEndDate
	END
	*/
 --select @sStartDate, @sCutOffDate, @pYearMth, @sPeriodStartDate, @sPeriodEndDate; return;
    ----------------------------------------------------------------------------------------------------------------------
	--Select @sCageCode=wCageCode From mCage Where wCompNo = @pCompMainNo AND wCageCodeIn = @sDefaultMainCageCodeIn
	SET @sPeriodCodeIn = (SELECT msp.wPeriodCodeIn FROM dbo.mSettlePeriod msp WHERE msp.wCompNo = @pCompMainNo AND msp.wYear + msp.wMonth = @pYearMth AND msp.wCageCodeIn = @sDefaultMainCageCodeIn)
	-- Check if Penalty Existed
	Select @sPenaltyCount = COUNT(*) From mSettlePeriod p
			inner join eIOUPenalty s on s.wPeriodCodeIn = p.wPeriodCodeIn
			inner Join eIOUPenaltyDtl d on d.wPenaltyRID = s.RowID And d.wStatus = 'A' And d.wType = 'D' And d.wDate = @sCutOffDate
			inner Join mAgent m on m.wAgentCodeIn=s.wAgentCodeIn
			Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
		Where p.wCompNo = @sDefaultMainCompNo AND p.wCageCodeIn = @sDefaultMainCageCodeIn And p.wYear+p.wMonth =@pYearMth And s.wActionType='' And s.wSystem='Y' --And s.wRemark= @pYearMth + N'利息'
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			And s.wMType=@sMType;
			
--select @sPenaltyCount, @sCompGrpID; return;
	------------------------------------------------------------------------------------------------------------------------
	-- if Penalty not existed, Create the record between LastGenDate And pGenerateDate, then find the db and Get the Result after save
	-- if Penalty existed, find the db and Get the Result

	SELECT @sPenaltyCount

	--IF (@sPenaltyCount = 0)
	BEGIN
		--------------------------------------------------------------------------------------------------------------------
		Insert into #sIOURtnCountList
			Select er.wAgentCodeIn, er.wRefNo, count(*) as wRtnCount
				From eIOUTran er
					Left Join eIOUTran e on e.wTranType In ('PO') And er.wAgentCodeIn=e.wAgentCodeIn And er.wRefNo=e.wRefNo 
				Where er.wTranType In ('PR') And convert(date, ISNULL(er.wCheckOutDateTime, er.wCurDateTime)) <= @sCutOffDate						
						And DateAdd(d, e.wCreditDay, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) > @sStartDate
				Group by er.wAgentCodeIn, er.wRefNo;
			--Select wAgentCodeIn, wRefNo, count(*) as wRtnCount
			--	From eIOUTran Where wTranType In ('IR','SR','CIR') And CONVERT(date, wCurDateTime) <= @sCutOffDate
			--	Group by wAgentCodeIn, wRefNo
		
		--------------------------------------------------------------------------------------------------------------------
		/**** Start Process (loop from Start Date to CutOffDate) ***********************************************************/
		Declare @sRecRid int
		SET @sRecRid = 0;
		SET @sProcessStartDate = @sStartDate;
		SET @sProcessCutOffDate = @sStartDate;
		WHILE @sProcessStartDate <= @sCutOffDate
		BEGIN			
			
			TRUNCATE TABLE #sIOUList
			TRUNCATE TABLE #sIOURtnList	
			TRUNCATE TABLE #sMthInterestList
 --select @sProcessStartDate, @sProcessCutOffdate, @sCutOffDate;
			-----------------------------------------------------------------------------
			/***************************************************************************/
 			-- for suncity only
			/* cancel at 18/02/2014 12:10
			if (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') begin
				-- Get Agent Which have Existing 月息單	
				/* cancel at 31/01/2014 17:00 					
					Insert into #sMthInterestList (wAgentCodeIn, wMthInterest)					
						SELECT ct.wAgentCodeIn,	SUM(isnull(wAmount,0) * (CASE WHEN wTranType='CS' THEN 1 ELSE -1 END)) as wMthInterestAmt
						FROM
    						eCapitalTran ct 
						WHERE (wDate<=@sCutOffDate) And wType ='M'
						Group by wAgentCodeIn		
				*/		
				-- Exclude Penalty of IOU which is A,Z,X,E Line and the expireDate between 01/31/2014 and 02/16/2014
				Insert into #sIOUListExclude
					Select e.RowID as wIOURid, e.wRefNo as wRefNo
						From eIOUTran e
							Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
						Where e.wTranType In ('IO','SO','CIO') 
							And DateAdd(d, wCreditDay, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) between '01/31/2014' and '02/16/2014'							
							And m.wLineGrp In ('A','Z','X','E')
			end
			*/
--Select * from #sMthInterestList;			
			/***************************************************************************/
			-----------------------------------------------------------------------------
			Set @sRecRid = @sRecRid + 1;		
			-- Get IOU List 
			/*************
			IOU will skip at below condition:
			1. wAgentCodeInRoll not equal to select agent
			2. Penalty Rate of IOU is Zero
			3. IOU add after the CutOffDate
			4. IOU Settle before the CutOffDate
			5. Is Not a Expiry IOU
			6. The IOU is Disable Permanent
			7. Not In valid LineGrp
			**************/ 
			Insert into #sIOUList
				Select @sRecRid as wRecRid, '' as wDisPerm, '' as wDisCur, e.wAgentCodeIn, 
					(CASE WHEN e.wAgentCodeInRoll is null Or e.wAgentCodeInRoll ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END) as wAgentCodeInRoll,
					e.RowId as wIOURid, null as wRtnRid, 0 as wSortId, e.wCompNo, e.wCageCodeIn, CONVERT(date, e.wCurDateTime) as wDate,
					e.wTranType, e.wRefNo,e.wCurrCode,e.wFxRate, e.wAmount, 
					-- 信貸要求 (新年 / 十一黃金週)期間, 到期Marker唔計罰息
					(CASE WHEN (@sProcessCutOffDate between @sSpecial_Free_Of_Penalty_StartDate and @sSpecial_Free_Of_Penalty_EndDate
								And DateAdd(d, wCreditDay, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) <= @sProcessCutOffDate
								And DateAdd(d, wCreditDay, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) between @sSpecial_Free_Of_Penalty_StartDate and @sSpecial_Free_Of_Penalty_EndDate) THEN 0 
						  ELSE e.wPenaltyRate END
					) as wPenaltyRate,						
					-- e.wPenaltyRate, 
					e.wCreditDay, 
					DateAdd(d, e.wCreditDay, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) as wPenaltyStartDate, 
					substring(e.wTranType, 1, len(e.wTranType)-1)+'R' as wRtnTranType, null as wBFStartDate, 0 as wBFRemainamt, @sProcessCutOffDate as wCutOffDate, 
					0 as wBFPenalty, 0 as wCurPenaltyRtn, 0 as wCurPenalty, 0 as wRemainPenalty, 0 as wPenaltyDay, 0 as wCurTotRtnAmt, 0 as wCurTotRtnCount,
					null as wLastRtnDate, 0 as wLastRemain, 0 as wMthInterest, 'D' as wRecType, null as wPenaltyRID
				From eIOUTran e
					Left Join (Select distinct wIOURid from eIOUPenalty Where wDisable_Permanent=1 And wIOURid is not null and wMType=@sMType ) as ip
						on ip.wIOURid = e.RowID
					Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
					Left Join #sIOURtnCountList rc on rc.wAgentCodeIn = e.wAgentCodeIn And rc.wRefNo = e.wRefNo
				Where e.wTranType In ('PO') 
					AND (@pAgentCodeIn='' Or 
							(@pAgentCodeIn!='' AND (CASE WHEN e.wAgentCodeInRoll is null Or e.wAgentCodeInRoll ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END)=@pAgentCodeIn)
						)
					And e.wPenaltyRate >0 				
					And CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sProcessCutOffDate
					And (@pRefNo = '' or e.wRefNo = @pRefNo)				
					And (e.wStatus = 'O' or (e.wStatus = 'C' 
							And convert(date, wLastSettleDate) >= DateAdd(d, wCreditDay, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)))
							And convert(date, wLastSettleDate) >= @sProcessStartDate))
					And (DateAdd(d, wCreditDay, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) <= @sProcessCutOffDate or rc.wRefNo is not null)
					And ip.wIOURid is null					
					-- 20160826 Special for Suncity (Q, R Line) OP#2874, 3119 -- [太陽城gen] => Q線 (all company marker start at 16/07/2016), R線 - (除銀3外, all marker)
					And ((@sInclude=0 And g.wLineGrp is null
							AND ((m.wLineGrp = 'Q' AND CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) >='2016/07/16')
									OR (m.wLineGrp = 'R' AND e.wCompNo != 29)
									OR (m.wLineGrp Not In ('Q','R'))
								)
						  ) 
						  OR (@sInclude=1 And g.wLineGrp is not null)
						)
					And e.RowID Not In (Select wIOURid From #sIOUListExclude)
					-- And mi.wRowID is null
			-----------------------------------------------------------------------------
			/***************************************************************************/
			-- for suncity only
			--if (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') begin				
			--	-- SunCity Only if GG236 is rolling agent, then rate set to 1.6 (Special for GG236)
			--	-- remove at 08/08/2013
			--	Update s Set wPenaltyRate = 1.6
			--		From #sIOUList s 
			--			inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeInRoll
			--		Where m.wAgentCode_Old = N'GG236' And s.wRecRid = @sRecRid
			--end
			/***************************************************************************/
			-----------------------------------------------------------------------------
			Update #sIOUList set wBFStartDate=(CASE WHEN wPenaltyStartDate > @sProcessStartDate THEN wPenaltyStartDate ELSE @sProcessStartDate END)
				Where wRecRid = @sRecRid
--Select * from #sIOUList;return;
			-------------------------------------------------------------------------------------------------------------------			
			-- Get IOU B/F Rtn Amt
			Insert into #sIOUBFRtnList
				Select @sRecRid as wRecRid, s.wIOURid, max(convert(date, ISNULL(sr.wCheckOutDateTime, sr.wCurDateTime))),s.wCurrCode,s.wFxRate, sum(sr.wAmount)
				From #sIOUList s 
					Left Join eIOUTran sr on sr.wTranType=s.wRtnTranType And sr.wAgentCodeIn=s.wAgentCodeIn And sr.wRefNo=s.wRefNo 
				Where sr.RowID is not null And convert(date, ISNULL(sr.wCheckOutDateTime, sr.wCurDateTime)) < @sProcessStartDate And s.wRecRid = @sRecRid
				Group by s.wIOURid,s.wCurrCode,s.wFxRate	
			-- Update B/F Settle Date & Amt
			Update s set wBFRemainAmt=wAmount-isnull(wBFRtnAmt, 0), wLastRtnDate = wBFLastRtnDate, wLastRemain=wAmount-isnull(wBFRtnAmt, 0) 
				From #sIOUList s Left Join #sIOUBFRtnList sr on sr.wIOURid=s.wIOURid And sr.wRecRid=s.wRecRid
				Where s.wRecRid = @sRecRid
 --Select * from #sIOUBFRtnList	
			--------------------------------------------------------------------------------------------------------------------		
			-- Get IOU Rtn List (some iou return time more than 15)
			Insert into #sIOURtnList
				Select @sRecRid as wRecRid, s.wAgentCodeIn, s.wAgentCodeInRoll, s.wIOURid, max(sr.RowID) as wRtnRid, 
					   (ROW_NUMBER() OVER (PARTITION BY s.wIOURid ORDER BY convert(date, ISNULL(sr.wCheckOutDateTime, sr.wCurDateTime)))) as wSortId, 
					   s.wBFStartDate, convert(date, ISNULL(sr.wCheckOutDateTime, sr.wCurDateTime)) as wRtnDate, 0, 0 as wPenaltyDay, 0, 0,sr.wCurrCode,sr.wFxRate, 
					   sum(sr.wAmount) as wRtnAmt, 0
				From #sIOUList s 
					Left Join eIOUTran sr on sr.wTranType=s.wRtnTranType And sr.wAgentCodeIn=s.wAgentCodeIn And sr.wRefNo=s.wRefNo 
				Where sr.RowID is not null And convert(date, ISNULL(sr.wCheckOutDateTime, sr.wCurDateTime)) between @sProcessStartDate And @sProcessCutOffDate 							
					And s.wRecRid = @sRecRid And sr.wAmount <> 0
				Group by s.wAgentCodeIn, s.wAgentCodeInRoll, s.wIOURid, s.wBFStartDate, convert(date, ISNULL(sr.wCheckOutDateTime, sr.wCurDateTime)),sr.wCurrCode,sr.wFxRate
			-- Insert IOU List which has remain Amount after return (current month return)
			Insert into #sIOURtnList
				Select @sRecRid as wRecRid, e.wAgentCodeIn, e.wAgentCodeInRoll, e.wIOURid, null as wRtnRid, (sr.wMaxSortID +1) as wSortId, e.wBFStartDate, null, 
					   0, 0 as wPenaltyDay, 0, 0,e.wCurrCode,e.wFxRate, 0 as wRtnAmt, 0
					From #sIOUList e 
					Left Join 
						(Select wRecRid, wIOURid, SUM(wRtnAmt) as wRtnAmt, MAX(wSortId) as wMaxSortID 
						 From #sIOURtnList Group by wRecRid, wIOURid) as sr on sr.wIOURid = e.wIOURid And sr.wRecRid = e.wRecRid
					Where sr.wIOURid is not null And (e.wBFRemainAmt - isnull(sr.wRtnAmt,0)) >0 And e.wRecRid = @sRecRid
			-- Insert Rtn List which have no return at current period
				--Insert into @sIOURtnList
				--	Select s.wRowID, 1, s.wBFStartDate, null, 0, 0 as wPenaltyDay, 0, 0, 0 as wRtnAmt, 0
				--	From @sIOUList s Where wRowId not In (Select wRefRid From @sIOURtnList)
				--	
			SET @sMaxRtnCount = (Select max(wSortId) from #sIOURtnList Where wRecRid = @sRecRid);
 --Select * from #sIOUList
 --Select * from #sIOURtnList; return;
			--------------------------------------------------------------------------------------------------------------------
			-- Calculate Penalty Amt of Each Return
			-- (From Start Date Rtn to Last Rtn of Cut-Off Date)
			SET @sRtnCount = 1;
			WHILE @sRtnCount <= @sMaxRtnCount
			BEGIN
				IF (@sRtnCount = 1)
				BEGIN
					--Select sr.*, isnull(s.wBFRemainAmt,0), (CASE WHEN sr.wPenaltyStartDate > sr.wRtnDate THEN 0
					--			ELSE datediff(d, (CASE WHEN sr.wPenaltyStartDate > @sStartDate THEN sr.wPenaltyStartDate 
					--				ELSE @sStartDate END), sr.wRtnDate) END), 
					--			s.wPenaltyRate, 
					--		isnull(s.wBFRemainAmt,0) - wRtnAmt
					--	From @sIOURtnList sr Left Join @sIOUList s on s.wIOURid=sr.wIOURid
					--	Where sr.wSortId = @sRtnCount order by sr.wIOURid;
		
					Update sr set wBFRemain=isnull(s.wBFRemainAmt,0),
								wPenaltyDay= (CASE WHEN sr.wRtnDate is null And sr.wPenaltyStartDate > @sProcessCutOffDate THEN 0
												   WHEN sr.wRtnDate is null And sr.wPenaltyStartDate <= @sProcessCutOffDate THEN datediff(d, sr.wPenaltyStartDate, @sProcessCutOffDate) +1
												   WHEN sr.wRtnDate < sr.wPenaltyStartDate THEN 0
												   WHEN sr.wRtnDate >= sr.wPenaltyStartDate THEN datediff(d, sr.wPenaltyStartDate, sr.wRtnDate)
											  ELSE 0 END), 						
								/* use return amt to calculate penalty
									wPenaltyDay = (CASE WHEN sr.wRtnDate is null THEN datediff(d, sr.wPenaltyStartDate, @sCutOffDate) +1
														WHEN sr.wRtnDate <  sr.wPenaltyStartDate THEN 0 						
													ELSE datediff(d, sr.wPenaltyStartDate, sr.wRtnDate)+1 END),
								*/
								wPenaltyRate=s.wPenaltyRate, 
								wRemainAmt=isnull(s.wBFRemainAmt,0) - wRtnAmt
						From #sIOURtnList sr Left Join #sIOUList s on s.wIOURid=sr.wIOURid And s.wRecRid = sr.wRecRid
						Where sr.wSortId = @sRtnCount And sr.wRecRid = @sRecRid;
				END
				ELSE
				BEGIN
					-- Select sr.*, isnull(b.wRemainAmt,0), (CASE WHEN sr.wPenaltyStartDate > sr.wRtnDate THEN 0
					-- 	ELSE datediff(d, b.wRtnDate, sr.wRtnDate) END), b.wPenaltyRate, 
					-- 	isnull(b.wRemainAmt,0) - sr.wRtnAmt
					-- From @sIOURtnList sr Left Join @sIOURtnList b on b.wIOURid=sr.wIOURid And b.wSortId = (@sRtnCount - 1)
					-- Where sr.wSortId = @sRtnCount;
		
					UPDATE sr SET wBFRemain=ISNULL(b.wRemainAmt,0), 
								wPenaltyDay=(CASE WHEN sr.wRtnDate IS NULL AND sr.wPenaltyStartDate > @sProcessCutOffDate THEN 0
												  WHEN sr.wRtnDate IS NULL AND sr.wPenaltyStartDate <= @sProcessCutOffDate AND b.wRtnDate < sr.wPenaltyStartDate
														THEN DATEDIFF(d, sr.wPenaltyStartDate, @sProcessCutOffDate) +1
												  WHEN sr.wRtnDate IS NULL AND sr.wPenaltyStartDate <= @sProcessCutOffDate AND b.wRtnDate >= sr.wPenaltyStartDate
														THEN DATEDIFF(d, b.wRtnDate, @sProcessCutOffDate) +1
												  WHEN sr.wRtnDate < sr.wPenaltyStartDate THEN 0
												  WHEN sr.wRtnDate >= sr.wPenaltyStartDate AND sr.wPenaltyStartDate >= b.wRtnDate THEN DATEDIFF(d, sr.wPenaltyStartDate, sr.wRtnDate)
												  WHEN sr.wRtnDate >= sr.wPenaltyStartDate AND b.wRtnDate > @sProcessStartDate THEN DATEDIFF(d, b.wRtnDate, sr.wRtnDate)
												  WHEN sr.wRtnDate >= sr.wPenaltyStartDate AND b.wRtnDate <= @sProcessStartDate THEN DATEDIFF(d, @sProcessStartDate, sr.wRtnDate)
											 ELSE 0 END), 		
								/* use return amt to calculate penalty
									wPenaltyDay = (CASE WHEN sr.wRtnDate is null THEN datediff(d, sr.wPenaltyStartDate, @sCutOffDate) +1
														WHEN sr.wRtnDate <  sr.wPenaltyStartDate THEN 0 
													ELSE datediff(d, sr.wPenaltyStartDate, sr.wRtnDate)+1 END),
								*/
								wPenaltyRate=b.wPenaltyRate, 
								wRemainAmt=ISNULL(b.wRemainAmt,0) - sr.wRtnAmt
						FROM #sIOURtnList sr LEFT JOIN #sIOURtnList b ON b.wIOURid=sr.wIOURid AND b.wSortId = (@sRtnCount - 1) AND b.wRecRid = sr.wRecRid
						WHERE sr.wSortId = @sRtnCount AND sr.wRecRid = @sRecRid;
				END
				-- add count
				SET @sRtnCount = @sRtnCount + 1;		
			END	
			--
			Update #sIOURtnList set wPenalty = wBFRemain * wPenaltyDay * (wPenaltyRate/@sPenaltyBase) Where wRecRid = @sRecRid; -- use BFRemain to calculate penalty
			-- Update #sIOURtnList set wPenalty = wRtnAmt * wPenaltyDay * (wPenaltyRate/@sPenaltyBase) Where wRtnRid is not null; -- use RtnAmt to calculate penalty
			Update #sIOURtnList set wPenalty = wBFRemain * wPenaltyDay * (wPenaltyRate/@sPenaltyBase) Where wRtnRid is null And wRecRid = @sRecRid;
-- Select * from #sIOURtnList	
			--------------------------------------------------------------------------------------------------------------------
			-- Update Current Penalty of each iou 
			Update s set wCurPenalty = sr.wCurPenalty, wLastRtnDate = sr.wLastRtnDate, 
					wCurTotRtnAmt=wTotRtnAmt, wCurTotRtnCount = wTotRtnCount, wLastRemain=s.wBFRemainAmt-sr.wTotRtnAmt
				From #sIOUList s 
				Left Join (Select wRecRid, wIOURid, max(wRtnDate) as wLastRtnDate, sum(wRtnAmt) as wTotRtnAmt, count(wRecRid) as wTotRtnCount,
					  sum(wPenalty) as wCurPenalty From #sIOURtnList Group by wRecRid, wIOURid) sr on sr.wIOURid=s.wIOURid And sr.wRecRid = s.wRecRid
				Where sr.wIOURid is not null And s.wRecRid = @sRecRid
			--
			Update s set wCurPenalty = wBFRemainAmt * (datediff(d, wBFStartDate, wCutOffDate) +1) * (wPenaltyRate/@sPenaltyBase),
						 wPenaltyDay = datediff(d, wBFStartDate, wCutOffDate) + 1, wPenaltyRate=wPenaltyRate
				From #sIOUList s 
				Where wCurTotRtnAmt= 0 And wCurTotRtnCount = 0 And wPenaltyStartDate <= wCutOffDate And wRecRid = @sRecRid
			--------------------------------------------------------------------------------------------------------------------
			-- H (header - each agent), D (detail of each iou), DR (detail return of each iou)
			-- Create Penalty Detail Return (return detail of each iou)
			--- Return and with remain after return + remain but no return
			Insert into #sIOUList_Fin
				Select '' as wDisPerm, '' as wDisCur, 
						wAgentCodeInRoll as wAgentCodeIn, '' as wAgentCodeInRoll, wIOURid, wRtnRid, wSortId, @pCompNo, '', wRtnDate as wDate, '', '',wCurrCode as wCurrCode,wFxRate as wFxRate, 0, wPenaltyRate, 0, wPenaltyStartDate, 
						'' as wRtnTranType, @sProcessStartDate as wBFStartDate, wBFRemain, null, 0 as wBFPenalty, 0 as wCurPenaltyRtn, wPenalty as wCurPenalty, 0 as wRemainPenalty, 
						wPenaltyDay, wRtnAmt as wCurTotRtnAmt, null as wLastRtnDate, wRemainAmt as wLastRemain, 0 as wMthInterest, 0 as wMthInterest_PenaltyDeduct,
						'DR' as wRecType, null as wPenaltyRID
				From #sIOURtnList Where wRecRid = @sRecRid
				Union all
				Select '' as wDisPerm, '' as wDisCur, 
						wAgentCodeInRoll as wAgentCodeIn, '' as wAgentCodeInRoll, wIOURid, wRtnRid, wSortId, @pCompNo, '', null as wDate, '', '',wCurrCode as wCurrCode,wFxRate as wFxRate, 0, wPenaltyRate, 0, wPenaltyStartDate, 
						'' as wRtnTranType, @sProcessStartDate as wBFStartDate, wBFRemainAmt, null, 0 as wBFPenalty, 0 as wCurPenaltyRtn, wCurPenalty , 0 as wRemainPenalty, 
						wPenaltyDay, wCurTotRtnAmt, null as wLastRtnDate, wLastRemain, 0 as wMthInterest, 0 as wMthInterest_PenaltyDeduct, 
						'DR' as wRecType, null as wPenaltyRID
				From #sIOUList Where wRecType='D' And wRecRid = @sRecRid  And wCurTotRtnAmt =0 And wCurTotRtnCount = 0
						-- And wRecRid Not In (Select wRecRid From #sIOURtnList Where wRecRid = @sRecRid) 
			-----------------------------------------------------------------------------
			/***************************************************************************/
			-- for suncity only
			-- Deduct the CurPenalty (>0) which have Monthly Interest
			/* cancel at 31/01/2014 17:00
			IF (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') BEGIN				
				Declare @cMiAgentCodeIn varchar(18), @cMiMthInterest NUMERIC(18,4), @sMiMthInterestRemain NUMERIC(18,4)
				Declare @cIOU_FINRid bigint, @cIOU_BFRemain NUMERIC(18,4)
				-- Deduct Oustanding Amount of IOU using Monthly Interest (用月息對扣過期Marker數)
				DECLARE mi_cursor CURSOR FOR
					with cteIOU as (
						SELECT wAgentCodeIn	From #sIOUList_Fin
							Where wBFStartDate = @sProcessStartDate And wCurPenalty > 0 Group by wAgentCodeIn
					)
					SELECT b.wAgentCodeIn, b.wMthInterest
						From #sMthInterestList b inner join cteIOU u on u.wAgentCodeIn = b.wAgentCodeIn
						Order by wAgentCodeIn
				OPEN mi_cursor;
				FETCH NEXT FROM mi_cursor INTO @cMiAgentCodeIn, @cMiMthInterest
				WHILE @@FETCH_STATUS = 0
				BEGIN
					Set @sMiMthInterestRemain = @cMiMthInterest;
					-----
					DECLARE iou_cursor CURSOR FOR
						SELECT wRowID, wBFRemainAmt From #sIOUList_Fin
							Where wBFStartDate = @sProcessStartDate And wAgentCodeIn = @cMiAgentCodeIn And wCurPenalty > 0 
							Order by wPenaltyStartDate
					OPEN iou_cursor;
					FETCH NEXT FROM iou_cursor INTO @cIOU_FINRid, @cIOU_BFRemain
					WHILE @@FETCH_STATUS = 0
					BEGIN	
						IF (@sMiMthInterestRemain = 0) BREAK;	
						IF (@sMiMthInterestRemain > 0 And @cIOU_BFRemain > 0) 
						BEGIN
							IF (@sMiMthInterestRemain >= @cIOU_BFRemain)
							BEGIN
								Update #sIOUList_Fin Set 
										wMthInterest = @cIOU_BFRemain, wMthInterest_PenaltyDeduct = @cIOU_BFRemain * wPenaltyDay * (wPenaltyRate/@sPenaltyBase)
									Where wRowID = @cIOU_FINRid;
								SET @sMiMthInterestRemain = @sMiMthInterestRemain - @cIOU_BFRemain;					
							END
							ELSE
							BEGIN
								Update #sIOUList_Fin Set 
										wMthInterest = @sMiMthInterestRemain, wMthInterest_PenaltyDeduct = @sMiMthInterestRemain * wPenaltyDay * (wPenaltyRate/@sPenaltyBase)
									Where wRowID = @cIOU_FINRid;
								SET @sMiMthInterestRemain = 0		
							END				
						END						
						FETCH NEXT FROM iou_cursor INTO @cIOU_FINRid, @cIOU_BFRemain
					END;
					CLOSE iou_cursor;
					DEALLOCATE iou_cursor;
					------
					FETCH NEXT FROM mi_cursor INTO @cMiAgentCodeIn, @cMiMthInterest
				END;
				CLOSE mi_cursor;
				DEALLOCATE mi_cursor;				
			END	
			*/
			/***************************************************************************/
			-----------------------------------------------------------------------------
			-- ******* Get Next Date ******
			SET @sProcessStartDate = DATEADD(day, 1, @sProcessStartDate);
			SET @sProcessCutOffdate = DATEADD(DAY, 1, @sProcessCutOffdate);

		END
--Select * from #sIOURtnList;
--Select *, wCurPenalty - wMthInterest_PenaltyDeduct from #sIOUList_Fin Where wRecType ='DR';
		/**** END Process ***********************************************************************************************/

		---------------------------------------------------------------------------------------------------------------------
		-- Create Header
		-- Get Current Month Penalty Header
		Insert into #sIOUList_Fin
			Select '' as wDisPerm, '' as wDisCur, 
					wAgentCodeIn, wAgentCodeInRoll, wIOURid, null, 0, wCompNo, wCageCodeIn, null as wDate, '' as wTranType, '' as wRefNo,i.wCurrCode as wCurrCode,i.wFxRate as wFxRate, 0 as wAmount, 
					MAX(wPenaltyRate), 0 as wCreditDay, MIN(wPenaltyStartDate), '' as wRtnTranType, MIN(wBFStartDate), MAX(wBFRemainAmt), null as wCutOffDate,
					0 as wBFPenalty, 0 as wCurPenaltyRtn, ROUND(SUM(wCurPenalty-wMthInterest_PenaltyDeduct),0), 0 as wRemainPenalty, SUM(wPenaltyDay), SUM(isnull(wCurTotRtnAmt,0)),
					null as wLastRtnDate, MIN(wLastRemain), 0 as wMthInterest, SUM(wMthInterest_PenaltyDeduct), 'H' as wRecType, null as wPenaltyRID	
			From #sIOUList_Fin i
			Where i.wRecType = 'DR'
			Group by wAgentCodeIn, wAgentCodeInRoll, wIOURid, wCompNo, wCageCodeIn,wCurrCode,wFxRate

		-- Update Penalty Settle Amt and Penalty RID if the header already existed at eIOUPenalty
		;With TmpPenList as (
			Select i.wIOURid, Max(RowID) as wPenaltyRID, i.wDisable_Permanent, i.wDisable_Current
					--MAX(i.wBFRemain) as wBFRemain, isnull(Max(i.wCurPenalty),0) as wLastCurPenalty, isnull(Max(i.wPenaltyDays),0) as wLastPenaltyDays,
					--isnull(Sum(wTotSettleAmt),0) as wPenaltyRtnAmt
				From eIOUPenalty i
				Where i.wYearMth = @pYearMth And i.wSystem ='Y' and i.wMType=@sMType
				Group by wIOURid, i.wDisable_Permanent, i.wDisable_Current 	
		)				
		Update ni Set wPenaltyRID = i.wPenaltyRID,
						wDisPerm = (CASE WHEN i.wDisable_Permanent = 1 THEN '*' ELSE '' END), 
						wDisCur = (CASE WHEN i.wDisable_Current = 1 THEN '*' ELSE '' END)
						--wBFRemainAmt = i.wBFRemain,
						--wCurPenalty = i.wLastCurPenalty + ni.wCurPenalty, wCurPenaltyRtn = i.wPenaltyRtnAmt, 
						--wPenaltyDay = i.wLastPenaltyDays + ni.wPenaltyDay ,
						--wRemainPenalty = (i.wLastCurPenalty + ni.wCurPenalty) - i.wPenaltyRtnAmt, 
			From #sIOUList_Fin ni
			inner join TmpPenList i on i.wIOURid = ni.wIOURid
			Where ni.wRecType = 'H'

 --select * from #sIOUList_Fin Where wRecType ='H';
 --select * from #sIOUList_Fin Where wRecType ='DR';
 --Select * from #sIOUList_Fin Where wIOURid In (1500022590) order by wiourid;
 --return;

		---------------------------------------------------------------------------------------------			
		Declare @sUpdDt datetime
		SET @sUpdDt = GETDATE();
		---		
		Insert into #sIOUPenaltyLst
			Select e.wCompNo as wCompNo, e.wCageCodeIn as wCageCodeIn, @sCutOffDate as wDate, '3' as wShift, @sUpdDt as wCurDateTime, 
					@sPeriodCodeIn as wPeriodCodeIn, '' as wTranNo, s.wAgentCodeIn,s.wCurrCode,s.wFxRate, s.wCurPenalty as wInAmt, 0 as wOutAmt, '' as wSettleTranNo, 
					0 as wTotSettleAmt, '' as wItemType, (@pYearMth + N'利息') as wRemark, @pUpdBy as wUpdBy, @sUpdDt as wUpdDt,					
					e.wRefNo as wRefNo, s.wIOURid, convert(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) as wCreateDate,
					e.wAmount, e.wCreditDay, DateAdd(d, e.wCreditDay, convert(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) as wPenaltyStartDate,
					s.wBFRemainAmt as wBFRemain, s.wCurTotRtnAmt as wRtnAmt, s.wDate as wRtnDate, s.wPenaltyDay, s.wPenaltyRate,  s.wCurPenalty,
					s.wLastRemain as wRemainAmt, 0 as wDisable_Permanent, 0 as wDisable_Current, 'O' as wStatus, @pYearMth as wYearMth, 
					(CASE WHEN s.wDate is not null THEN s.wDate ELSE @sCutOffDate END) as wLastGenDate,
					(CASE WHEN s.wPenaltyRID is not null THEN 'U' ELSE 'A' END) as wRecAction, s.wPenaltyRID
				From #sIOUList_Fin s 
				Left Join eIOUTran e on e.RowID = s.wIOURid
				Left Join mAgent m on m.wAgentCodeIn=s.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where (s.wAgentCodeIn != '' or s.wAgentCodeIn is not null) 
					And wRecType ='H'
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And round(s.wCurPenalty - s.wMthInterest_PenaltyDeduct,0) <>0 
--Select * from #sIOUPenaltyLst; return;

		---------------------------------------------------------------------------------------------
		--Get every CurrCode default CompNo (Use Min CompNo ,if wMain = 1 Then use this Company)
		--		SELECT  
		--			MIN(wCompNo) as wCompNo,wCurrCode  
		--		INTO #tmpComp
		--		FROM mCompany WHERE wStatus ='A' GROUP BY wCurrCode
				
		--		UPDATE tcomp SET wCompNo =mc.wCompNo
		--		FROM #tmpComp tcomp inner join mCompany mc on mc.wCurrCode = tcomp.wCurrCode and mc.wMain=1
				
		--		UPDATE ti SET wCompNo = tcomp.wCompNo
		--		FROM #sIOUPenaltyLst ti inner join #tmpComp tcomp on ti.wCurrCode = tcomp.wCurrCode
		--		Update ti SET wCompNo = @sDefaultMainCompNo
		--			From #sIOUPenaltyLst ti
		IF (@pPreview = 'Y') BEGIN

					SELECT
					 wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
					 wInAmt,ISNULL(wInAmt,0) * wFxRate AS wInAmtHKD, wOutAmt,ISNULL(wOutAmt,0)* wFxRate AS wOutAmtHKD, wSettleTranNo, 
					 wTotSettleAmt,ISNULL(wTotSettleAmt,0) * wFxRate AS wTotSettleAmtHKD, wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, 
					 wIOURid, wCreateDate, wAmount,ISNULL(wAmount,0) * wFxRate AS wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain,
					 ISNULL(wBFRemain,0) * wFxRate AS wBFRemainHKD, wRtnAmt, ISNULL(wRtnAmt,0) * wFxRate AS wRtnAmtHKD,
					 wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,ISNULL(wCurPenalty,0) * wFxRate AS wCurPenaltyHKD, wRemainAmt,ISNULL(wRemainAmt,0) * wFxRate AS wRemainAmtHKD,
					 wDisable_Permanent, 
					 wDisable_Current, wStatus, '' AS wActionType, 'Y' AS wSystem, wYearMth, wLastGenDate, @sMType AS wMType
					From #sIOUPenaltyLst Where wRecAction = 'A'

					SELECT d.RowID, d.wPenaltyRID, d.wYearMth, d.wDate, d.wIOURid,
	                    d.wBFRemain, d.wRtnAmt, d.wRtnDate, d.wPenaltyDays, d.wPenaltyRate,
	                    d.wCurPenalty,d.wRemainAmt,wStatus ='OLD', d.wUpdBy, d.wUpdDt,
	                    d.wType,d.wMType,d.wCurrCode,d.wFxRate,d.wBFRemainHKD,
	                    d.wRtnAmtHKD,d.wCurPenaltyHKD,d.wRemainAmtHKD
					From eIOUPenaltyDtl d inner join eIOUPenalty p on p.RowID=d.wPenaltyRID 
					Where d.wYearMth = @pYearMth And d.wStatus='A' And d.wType = 'D' 
						And d.wDate between @sStartDate And @sCutOffDate And p.wSystem ='Y'
						And p.wIOURid In (Select wIOURid From #sIOUList_Fin Where wRecType = 'DR' Group by wIOURid) -- update own linegrp
						And p.wMType=@sMType

					Select wPenaltyRID = i.RowID, wYearMth = @pYearMth, wDate = wBFStartDate, wIOURid=d.wIOURid,wCurrCode=d.wCurrCode,wFxRate=d.wFxRate, wBFRemain=d.wBFRemainAmt,wBFRemainHKD=ISNULL(d.wBFRemainAmt,0) * d.wFxRate, 
						wRtnAmt=d.wCurTotRtnAmt,wRtnAmtHKD=ISNULL(d.wCurTotRtnAmt,0) * d.wFxRate,wRtnDate= d.wDate,wPenaltyDays= d.wPenaltyDay, wPenaltyRate=d.wPenaltyRate,
						wCurPenalty=ROUND(d.wCurPenalty - d.wMthInterest_PenaltyDeduct,0),wCurPenaltyHKD=ROUND((d.wCurPenalty - d.wMthInterest_PenaltyDeduct)* d.wFxRate,4) , 
						wRemainAmt=d.wLastRemain,wRemainAmtHKD=ISNULL(d.wLastRemain,0) * d.wFxRate, wStatus='A', wType='D', wUpdBy=@pUpdBy, wUpdDt=@sUpdDt, wMType=@sMType
					From #sIOUList_Fin d
						--Left join (Select wIOURid From #sIOUPenaltyLst Group by wIOURid) p on p.wIOURid = d.wIOURid
					LEFT join eIOUPenalty i on i.wIOURid = d.wIOURid And i.wYearMth = @pYearMth
					Where i.wSystem='Y'  
					and i.wMType=@sMType
					And wRecType = 'DR' -- And p.wIOURid is not null

					SELECT d.RowID,wPenaltyRID = i.RowID,d.wYearMth,d.wDate,d.wIOURid,
	                   d.wBFRemain,d.wRtnAmt,d.wRtnDate,d.wPenaltyDays,d.wPenaltyRate,
	                   d.wCurPenalty,d.wRemainAmt, wStatus = 'A',d.wUpdBy,d.wUpdDt,
	                   d.wType,d.wMType,d.wCurrCode,d.wFxRate,d.wBFRemainHKD,
	                   d.wRtnAmtHKD,d.wCurPenaltyHKD,d.wRemainAmtHKD
				From eIOUPenaltyDtl d inner join eIOUPenalty i on i.wIOURid = d.wIOURid And i.wYearMth = d.wYearMth
				Where d.wYearMth = @pYearMth And d.wStatus In ('A', 'KEEP') And d.wType = 'D' And i.wSystem='Y'  
					And d.wPenaltyRID is null and i.wMType=@sMType


					SELECT RowID,wPenaltyRID,wYearMth,wDate,wIOURid,
	                   wBFRemain,wRtnAmt,wRtnDate,wPenaltyDays,wPenaltyRate,
	                   wCurPenalty,wRemainAmt,wStatus ='KEEP',wUpdBy,wUpdDt,
	                   wType,wMType,wCurrCode,wFxRate,wBFRemainHKD,
	                   wRtnAmtHKD,wCurPenaltyHKD,wRemainAmtHKD
				From eIOUPenaltyDtl d 
					Where d.wYearMth = @pYearMth And d.wStatus='A' And d.wPenaltyRID is null and d.wMType=@sMType

					Select pd.wPenaltyRID, MAX(pd.wBFRemain) as wBFRemain_Dtl, Sum(isnull(pd.wRtnAmt,0)) as wRtnAmt_Dtl, 		
						Sum(pd.wPenaltyDays) as wPenaltyDays_Dtl, SUM(pd.wCurPenalty) as wCurPenalty_Dtl, 
						MIN(pd.wRemainAmt) as wRemainAmt_Dtl, Max(pd.wDate) as LastGenDate_Dtl
					From eIOUPenalty i
						inner join eIOUPenaltyDtl pd on pd.wPenaltyRID = i.RowID and pd.wMType =@sMType 
						inner join (Select wIOURid From #sIOUPenaltyLst Group by wIOURid) ni on ni.wIOURid = i.wIOURid
					Where i.wYearMth = @pYearMth And i.wActionType = '' And i.wSystem = 'Y'
							And pd.wStatus = 'A' And pd.wType ='D' and i.wMType=@sMType
					Group by pd.wPenaltyRID
		END

		IF (@pPreview != 'Y')	
		BEGIN			
			BEGIN TRY
				BEGIN TRAN	
				---------------------------------------------------------------------------
				-- Add eIOUPenalty Record
				Declare @sRecCount int, @sRID bigint, @sStartRID bigint
				DECLARE @sIOUPenaltXml		XML,
						@sIOUPenaltyDtlXml		XML
				DECLARE	    @sErrCode		INT = 0,
							@sErrMsg		NVARCHAR(200),
							@pRtnXML		XML
				DECLARE @sRtnRowID		BIGINT = 0
				--Select @sRecCount = count(*)+1 from #sIOUPenaltyLst Where wRecAction = 'A';	
				--EXEC spaGetRowID @pCompMainNo, 'eIOUPenalty', @sRecCount, @rtn = @sRID output;
				--SET @sStartRID = @sRID - (@sRecCount-1)

		 		SELECT @sIOUPenaltXml = (
					SELECT
					 wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
					 wInAmt,ISNULL(wInAmt,0) * wFxRate AS wInAmtHKD, wOutAmt,ISNULL(wOutAmt,0)* wFxRate AS wOutAmtHKD, wSettleTranNo, 
					 wTotSettleAmt,ISNULL(wTotSettleAmt,0) * wFxRate AS wTotSettleAmtHKD, wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, 
					 wIOURid, wCreateDate, wAmount,ISNULL(wAmount,0) * wFxRate AS wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain,
					 ISNULL(wBFRemain,0) * wFxRate AS wBFRemainHKD, wRtnAmt, ISNULL(wRtnAmt,0) * wFxRate AS wRtnAmtHKD,
					 wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,ISNULL(wCurPenalty,0) * wFxRate AS wCurPenaltyHKD, wRemainAmt,ISNULL(wRemainAmt,0) * wFxRate AS wRemainAmtHKD,
					 wDisable_Permanent, 
					 wDisable_Current, wStatus, '' AS wActionType, 'Y' AS wSystem, wYearMth, wLastGenDate, @sMType AS wMType
					From #sIOUPenaltyLst Where wRecAction = 'A'
				FOR XML RAW('Record'), ROOT('DataSet')
				)
				EXEC [spa].[SetIOUPenalty] @sIOUPenaltXml,'I',@pCompMainNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;

				--Insert into eIOUPenalty 
				--	(RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
				--	 wInAmt,wInAmtHKD, wOutAmt,wOutAmtHKD, wSettleTranNo, wTotSettleAmt,wTotSettleAmtHKD,
				--	 wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, 
				--	 wIOURid, wCreateDate, wAmount,wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain,wBFRemainHKD, wRtnAmt,wRtnAmtHKD, 
				--	 wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, wDisable_Permanent, 
				--	 wDisable_Current, wStatus, wActionType, wSystem, wYearMth, wLastGenDate, wMType)
				--Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wCompNo)), 
				--	 wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
				--	 wInAmt,ISNULL(wInAmt,0) * wFxRate, wOutAmt,ISNULL(wOutAmt,0)* wFxRate, wSettleTranNo, 
				--	 wTotSettleAmt,ISNULL(wTotSettleAmt,0) * wFxRate, wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, 
				--	 wIOURid, wCreateDate, wAmount,ISNULL(wAmount,0) * wFxRate, wCreditDays, wPenaltyStartDate, wBFRemain,
				--	 ISNULL(wBFRemain,0) * wFxRate, wRtnAmt, ISNULL(wRtnAmt,0) * wFxRate,
				--	 wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,ISNULL(wCurPenalty,0) * wFxRate, wRemainAmt,ISNULL(wRemainAmt,0) * wFxRate,
				--	 wDisable_Permanent, 
				--	 wDisable_Current, wStatus, '', 'Y', wYearMth, wLastGenDate, @sMType
				--	From #sIOUPenaltyLst Where wRecAction = 'A'
				---------------------------------------------------------------------------
				-- Add eIOUPenaltyDtl Record (Update Last Date Record's Status to 'OLD')
				SELECT @sIOUPenaltyDtlXml = ( 
					SELECT d.RowID, d.wPenaltyRID, d.wYearMth, d.wDate, d.wIOURid,
	                    d.wBFRemain, d.wRtnAmt, d.wRtnDate, d.wPenaltyDays, d.wPenaltyRate,
	                    d.wCurPenalty,d.wRemainAmt,wStatus ='OLD', d.wUpdBy, d.wUpdDt,
	                    d.wType,d.wMType,d.wCurrCode,d.wFxRate,d.wBFRemainHKD,
	                    d.wRtnAmtHKD,d.wCurPenaltyHKD,d.wRemainAmtHKD
					From eIOUPenaltyDtl d inner join eIOUPenalty p on p.RowID=d.wPenaltyRID 
					Where d.wYearMth = @pYearMth And d.wStatus='A' And d.wType = 'D' 
						And d.wDate between @sStartDate And @sCutOffDate And p.wSystem ='Y'
						And p.wIOURid In (Select wIOURid From #sIOUList_Fin Where wRecType = 'DR' Group by wIOURid) -- update own linegrp
						And p.wMType=@sMType
						FOR XML RAW('Record'), ROOT('DataSet')
						)
				SELECT 'U1', @sIOUPenaltyDtlXml
				EXEC [spa].[SetIOUPenaltyDtl] @sIOUPenaltyDtlXml,'U',@pCompMainNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;

				/*Update d Set wStatus ='OLD'
					From eIOUPenaltyDtl d inner join eIOUPenalty p on p.RowID=d.wPenaltyRID 
					Where d.wYearMth = @pYearMth And d.wStatus='A' And d.wType = 'D' 
						And d.wDate between @sStartDate And @sCutOffDate And p.wSystem ='Y'
						And p.wIOURid In (Select wIOURid From #sIOUList_Fin Where wRecType = 'DR' Group by wIOURid) -- update own linegrp
						And p.wMType=@sMType*/
				---
				/*Insert into eIOUPenaltyDtl
					(wPenaltyRID, wYearMth, wDate, wIOURid,wCurrCode,wFxRate, wBFRemain,wBFRemainHKD, wRtnAmt,wRtnAmtHKD, wRtnDate, wPenaltyDays, wPenaltyRate, 
					wCurPenalty, wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, wStatus, wType, wUpdBy, wUpdDt, wMType)
				Select null, @pYearMth, wBFStartDate, d.wIOURid,d.wCurrCode,d.wFxRate, d.wBFRemainAmt,ISNULL(d.wBFRemainAmt,0) * wFxRate, 
						d.wCurTotRtnAmt,ISNULL(d.wCurTotRtnAmt,0) * wFxRate, d.wDate as wRtnDate, d.wPenaltyDay, d.wPenaltyRate,
						ROUND(d.wCurPenalty - d.wMthInterest_PenaltyDeduct,0),ROUND((d.wCurPenalty - d.wMthInterest_PenaltyDeduct)* wFxRate,4) , 
						d.wLastRemain,ISNULL(d.wLastRemain,0) * wFxRate, 'A', 'D', @pUpdBy, @sUpdDt, @sMType
					From #sIOUList_Fin d
						--Left join (Select wIOURid From #sIOUPenaltyLst Group by wIOURid) p on p.wIOURid = d.wIOURid
					Where wRecType = 'DR' -- And p.wIOURid is not null*/
				--- Update PenaltyRID from eIOUPenalty
				SELECT @sIOUPenaltyDtlXml = (
					Select wPenaltyRID = i.RowID, wYearMth = @pYearMth, wDate = wBFStartDate, wIOURid=d.wIOURid,wCurrCode=d.wCurrCode,wFxRate=d.wFxRate, wBFRemain=d.wBFRemainAmt,wBFRemainHKD=ISNULL(d.wBFRemainAmt,0) * d.wFxRate, 
						wRtnAmt=d.wCurTotRtnAmt,wRtnAmtHKD=ISNULL(d.wCurTotRtnAmt,0) * d.wFxRate,wRtnDate= d.wDate,wPenaltyDays= d.wPenaltyDay, wPenaltyRate=d.wPenaltyRate,
						wCurPenalty=ROUND(d.wCurPenalty - d.wMthInterest_PenaltyDeduct,0),wCurPenaltyHKD=ROUND((d.wCurPenalty - d.wMthInterest_PenaltyDeduct)* d.wFxRate,4) , 
						wRemainAmt=d.wLastRemain,wRemainAmtHKD=ISNULL(d.wLastRemain,0) * d.wFxRate, wStatus='A', wType='D', wUpdBy=@pUpdBy, wUpdDt=@sUpdDt, wMType=@sMType
					From #sIOUList_Fin d
						--Left join (Select wIOURid From #sIOUPenaltyLst Group by wIOURid) p on p.wIOURid = d.wIOURid
					LEFT join eIOUPenalty i on i.wIOURid = d.wIOURid And i.wYearMth = @pYearMth
					Where i.wSystem='Y'  
					and i.wMType=@sMType
					And wRecType = 'DR' -- And p.wIOURid is not null
				FOR XML RAW('Record'), ROOT('DataSet')
				)
				SELECT 'I1', @sIOUPenaltyDtlXml
				EXEC [spa].[SetIOUPenaltyDtl] @sIOUPenaltyDtlXml,'I',@pCompMainNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;

				SELECT @sIOUPenaltyDtlXml = ( 
					SELECT d.RowID,wPenaltyRID = i.RowID,d.wYearMth,d.wDate,d.wIOURid,
	                   d.wBFRemain,d.wRtnAmt,d.wRtnDate,d.wPenaltyDays,d.wPenaltyRate,
	                   d.wCurPenalty,d.wRemainAmt, wStatus = 'A',d.wUpdBy,d.wUpdDt,
	                   d.wType,d.wMType,d.wCurrCode,d.wFxRate,d.wBFRemainHKD,
	                   d.wRtnAmtHKD,d.wCurPenaltyHKD,d.wRemainAmtHKD
				From eIOUPenaltyDtl d inner join eIOUPenalty i on i.wIOURid = d.wIOURid And i.wYearMth = d.wYearMth
				Where d.wYearMth = @pYearMth And d.wStatus In ('A', 'KEEP') And d.wType = 'D' And i.wSystem='Y'  
					And d.wPenaltyRID is null and i.wMType=@sMType
				FOR XML RAW('Record'), ROOT('DataSet')
				)
				SELECT 'U2', @sIOUPenaltyDtlXml
				EXEC [spa].[SetIOUPenaltyDtl] @sIOUPenaltyDtlXml,'U',@pCompMainNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;

				/*Update d Set wPenaltyRID = i.RowID, wStatus = 'A'
					From eIOUPenaltyDtl d inner join eIOUPenalty i on i.wIOURid = d.wIOURid And i.wYearMth = d.wYearMth
					Where d.wYearMth = @pYearMth And d.wStatus In ('A', 'KEEP') And d.wType = 'D' And i.wSystem='Y'  
						And d.wPenaltyRID is null and i.wMType=@sMType*/

				--- Set All Penalty Dtl which have no Header to 'KEEP' Type (need to keep because use this can get the BFRemainAm)
				--- (no header because CurPenalty is zero but need to keep and update wPenaltyRID at later day when there have Penalty) 
				SELECT @sIOUPenaltyDtlXml = ( 
					SELECT RowID,wPenaltyRID,wYearMth,wDate,wIOURid,
	                   wBFRemain,wRtnAmt,wRtnDate,wPenaltyDays,wPenaltyRate,
	                   wCurPenalty,wRemainAmt,wStatus ='KEEP',wUpdBy,wUpdDt,
	                   wType,wMType,wCurrCode,wFxRate,wBFRemainHKD,
	                   wRtnAmtHKD,wCurPenaltyHKD,wRemainAmtHKD
				From eIOUPenaltyDtl d 
					Where d.wYearMth = @pYearMth And d.wStatus='A' And d.wPenaltyRID is null and d.wMType=@sMType
				FOR XML RAW('Record'), ROOT('DataSet')
				)
				SELECT 'U3', @sIOUPenaltyDtlXml
				EXEC [spa].[SetIOUPenaltyDtl] @sIOUPenaltyDtlXml,'U',@pCompMainNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;

				/*Update d Set wStatus ='KEEP'
					From eIOUPenaltyDtl d 
					Where d.wYearMth = @pYearMth And d.wStatus='A' And d.wPenaltyRID is null and d.wMType=@sMType*/
				---------------------------------------------------------------------------
				--- Update IOUPenalty Header
				Update eIOUPenalty Set wTranNo = CONVERT(varchar(14), RowID) Where wTranNo = '' And wPeriodCodeIn=@sPeriodCodeIn And wYearMth = @pYearMth and wMType=@sMType
				--- Update Record (Update field wInAmt, wRtnAmt, wRtnDate, wPenaltyDays, wCurPenalty, wBFRemain, wRemainAmt, wStatus, wLastGenDate, wUpdBy, wUpdDt)
				;With TmpIOUPenaltyList_Dtl as (
					Select pd.wPenaltyRID, MAX(pd.wBFRemain) as wBFRemain_Dtl, Sum(isnull(pd.wRtnAmt,0)) as wRtnAmt_Dtl, 		
						Sum(pd.wPenaltyDays) as wPenaltyDays_Dtl, SUM(pd.wCurPenalty) as wCurPenalty_Dtl, 
						MIN(pd.wRemainAmt) as wRemainAmt_Dtl, Max(pd.wDate) as LastGenDate_Dtl
					From eIOUPenalty i
						inner join eIOUPenaltyDtl pd on pd.wPenaltyRID = i.RowID and pd.wMType =@sMType 
						inner join (Select wIOURid From #sIOUPenaltyLst Group by wIOURid) ni on ni.wIOURid = i.wIOURid
					Where i.wYearMth = @pYearMth And i.wActionType = '' And i.wSystem = 'Y'
							And pd.wStatus = 'A' And pd.wType ='D' and i.wMType=@sMType
					Group by pd.wPenaltyRID
				)		
				Update i Set wInAmt = pd.wCurPenalty_Dtl, wRtnAmt = pd.wRtnAmt_Dtl, wRtnDate = null, wBFRemain = pd.wBFRemain_Dtl, wRemainAmt = pd.wRemainAmt_Dtl, 
							wInAmtHKD = ISNULL(pd.wCurPenalty_Dtl,0) * wFxRate , wRtnAmtHKD = ISNULL(pd.wRtnAmt_Dtl,0) * wFxRate,
							wBFRemainHKD = ISNULL(pd.wBFRemain_Dtl,0) * wFxRate, wRemainAmtHKD = ISNULL(pd.wRemainAmt_Dtl,0) * wFxRate,
							 wCurPenalty = pd.wCurPenalty_Dtl,wCurPenaltyHKD = ISNULL(pd.wCurPenalty_Dtl,0) * wFxRate, wPenaltyDays = pd.wPenaltyDays_Dtl, wLastGenDate = pd.LastGenDate_Dtl,
							 wStatus = (CASE WHEN pd.wCurPenalty_Dtl != i.wTotSettleAmt THEN 'O' ELSE 'C' END),
							 wUpdBy = @pUpdBy, wUpdDt = @sUpdDt
					From eIOUPenalty i
						inner join TmpIOUPenaltyList_Dtl pd on pd.wPenaltyRID = i.RowID
					Where i.wYearMth = @pYearMth And i.wActionType = '' And i.wSystem = 'Y' and i.wMType=@sMType
				---------------------------------------------------------------------------------------
				-- Add Log when update
				declare @sAgentCodeIn VARCHAR(20),
						@sContentNew NVARCHAR(1000),
						@sLogRtnCode NVARCHAR(1000),
						@sLogErrMsg NVARCHAR(1000),
						@sOldAgentRid bigint
				IF (@pAgentCodeIn != '') BEGIN
					Select @sOldAgentRid = RowId From mAgent Where wAgentCodeIn=@pAgentCodeIn
				END
				SET @sContentNew = 'pCompMainNo:' + fns.ToString(@pCompMainNo) + ','  + 
										'pCompNo:' + fns.ToString(@pCompNo) + ','  + 
										'pAgentCodeIn:' + fns.ToString(@pAgentCodeIn)  + ',' +
										'pRefNo:' + fns.ToString(@pRefNo) + ','  + 
										'pGenerateDate: ' + fns.ToString(@pGenerateDate) + ',' +
										'pYearMth:' + fns.ToString (@pYearMth)  + ',' +								
										'pStartDate:' + fns.ToString(@pStartDate) + ',' +
										'pCutOffDate:' + fns.ToString(@pCutOffDate) + ','  +
										'pLineGrp:' + fns.ToString(@pLineGrp) + ',' + 
										'pShowDisable:' + fns.ToString(@pShowDisable) + ',' +
										'pShowRemainPenalty:' + fns.ToString(@pShowRemainPenalty) + ',' +
										'pPreview:' + fns.ToString(@pPreview) + ',' +
										'pUpdBy:' + fns.ToString(@pUpdBy)
				SET @sUpdDt = GETDATE()
				--
				exec spa.WriteTableLog 10, N'1000000001', @pAgentCodeIn, @sOldAgentRid, N'spqGetIOUPenalty_Dtl', null, @sContentNew, 'u', 1000000000, @sUpdDt, 
											   @sLogRtnCode output, @sLogErrMsg output
				---------------------------------------------------------------------------------------
				COMMIT;			
			END TRY
			BEGIN CATCH
				IF @@TRANCOUNT <> 0 ROLLBACK;
			END CATCH		
		END
		ELSE BEGIN 
			-- Preview
			--- Add Temp eIOUPenalty Record
			Insert into #sIOUPenaltyHdr 
				(wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, 
				 wCurrCode, wFxRate, wInAmt, wOutAmt, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, 
				 wIOURid, wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, 
				 wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, 
				 wDisable_Current, wStatus, wActionType, wSystem, wYearMth, wLastGenDate)
			Select wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, 
				   wCurrCode, wFxRate, wInAmt, wOutAmt, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, 
				   wIOURid, wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, 
				   wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, 
				   wDisable_Current, wStatus, '', 'Y', wYearMth, wLastGenDate
				From #sIOUPenaltyLst Where wRecAction = 'A'
			--- Update PenaltyRID from eIOUPenalty
			UPDATE d SET wPenaltyRID = i.RowID
				FROM #sIOUList_Fin d INNER JOIN eIOUPenalty i ON i.wIOURid = d.wIOURid AND i.wYearMth = @pYearMth
				WHERE i.wSystem='Y' AND d.wPenaltyRID IS NULL AND i.wMType=@sMType
		END
		---------------------------------------------------------------------------------------------
-- Select b.* from @sIOUBFRtnList b
-- Select sr.* from @sIOURtnList sr Order by wRefRid
--select @sPeriodStartDate, @sCutOffDate
--Select * From #sIOUList_Fin d Where wRecType = 'DR';
--Select * from #sIOUPenaltyHdr
	END
	/*******************************************************************************************************/
	-- Return Result 
	;WITH TmpIOUPenaltySetList AS (
		SELECT s.wPenaltyRID, ISNULL(SUM(s.wAmount),0) AS wSettleAmt
			FROM mSettlePeriod p
				INNER JOIN eIOUPenalty i ON i.wPeriodCodeIn = p.wPeriodCodeIn
				INNER JOIN eIOUPenaltySettle s ON s.wSettleRID = i.RowID
			WHERE p.wYear+p.wMonth =@pYearMth
				AND (@pAgentCodeIn = '' OR i.wAgentCodeIn = @pAgentCodeIn)
				AND i.wActionType='ADJ' AND i.wDate <= @sCutOffDate
				AND (@pAgentCodeIn = '' OR i.wAgentCodeIn = @pAgentCodeIn)
				AND i.wMType=@sMType
			GROUP BY s.wPenaltyRID
	)
	,TmpIOUPenaltyList_Dtl AS (
		SELECT pd.wPenaltyRID, pd.wIOURid, pd.wBFRemain AS wBFRemain_Dtl, SUM(ISNULL(pd.wRtnAmt,0)) AS wRtnAmt_Dtl, 		
			MAX(pd.wRtnDate) AS wRtnDate_Dtl, SUM(pd.wPenaltyDays) AS wPenaltyDays_Dtl, MAX(pd.wPenaltyRate) AS wPenaltyRate_Dtl, 
			SUM(pd.wCurPenalty) AS wCurPenalty_Dtl, MIN(pd.wRemainAmt) AS wRemainAmt_Dtl
		FROM 
			(SELECT d.wPenaltyRID, d.wIOURid, d.wBFRemain, d.wRtnAmt, d.wRtnDate, d.wPenaltyDays, d.wPenaltyRate, d.wCurPenalty, d.wRemainAmt
				FROM eIOUPenaltyDtl d INNER JOIN eIOUPenalty i ON i.RowID = d.wPenaltyRID
				WHERE d.wDate BETWEEN @sPeriodStartDate AND @sCutOffDate AND d.wStatus = 'A' AND d.wType ='D'
					  AND (@pAgentCodeIn = '' OR i.wAgentCodeIn = @pAgentCodeIn) AND i.wMType=@sMType	 
			 UNION ALL
			 SELECT ISNULL(wPenaltyRID,0), wIOURid, wBFRemainAmt, wCurTotRtnAmt, wDate, wPenaltyDay, wPenaltyRate, 
					ROUND(wCurPenalty - wMthInterest_PenaltyDeduct,0) AS wCurPenalty, wLastRemain
				FROM #sIOUList_Fin
				WHERE wRecType = 'DR'
			 ) AS pd
		GROUP BY pd.wPenaltyRID, pd.wIOURid, pd.wBFRemain
	)
	,TmpIOUPenaltyList_DtlGrp AS (
		SELECT pd.wPenaltyRID, pd.wIOURid, MAX(pd.wBFRemain_Dtl) AS wBFRemain_DtlGrp, SUM(pd.wRtnAmt_Dtl) AS wRtnAmt_DtlGrp, 		
			SUM(pd.wPenaltyDays_Dtl) AS wPenaltyDays_DtlGrp, SUM(pd.wCurPenalty_Dtl) AS wCurPenalty_DtlGrp, 
			MIN(pd.wRemainAmt_Dtl) AS wRemainAmt_DtlGrp
		FROM TmpIOUPenaltyList_Dtl pd
		GROUP BY pd.wPenaltyRID, pd.wIOURid
	)
	,TmpIOUPenaltyList AS (
		SELECT i.RowID AS wPenaltyRID, i.wIOURid, m.wAgentCode, ISNULL(wCName,'') AS wAgentName, ISNULL(SUM(s.wSettleAmt),0) AS wSettleAmt,
			   MAX(i.wYearMth) AS wYearMth, MAX(i.wDisable_Permanent) AS wDisable_Permanent, MAX(i.wDisable_Current) AS wDisable_Current,
			   MAX(i.wRefNo) AS wRefNo, MAX(i.wCreateDate) AS wCreateDate, MAX(i.wAmount) AS wAmount,
			   MAX(i.wPenaltyStartDate) AS wPenaltyStartDate, MAX(i.wCreditDays) AS wCreditDays,
			   MAX(i.wPenaltyRate) AS wPenaltyRate, MAX(i.wLastGenDate) AS wLastGenDate, m.wAgentCode_Display
		FROM mSettlePeriod p
			INNER JOIN eIOUPenalty i ON i.wPeriodCodeIn = p.wPeriodCodeIn
			INNER JOIN mAgent m ON m.wAgentCodeIn=i.wAgentCodeIn
			LEFT JOIN #sLineGrpLst g ON g.wLineGrp IN (m.wLineGrp, m.wViewGrp)
			LEFT JOIN TmpIOUPenaltySetList s ON s.wPenaltyRID = i.RowID
		WHERE p.wYear+p.wMonth =@pYearMth
			AND i.wActionType='' --And s.wRemark like @pYearMth + '利息' +'%'
			AND (i.wAgentCodeIn != '' OR i.wAgentCodeIn IS NOT NULL)
			AND (@pAgentCodeIn = '' OR i.wAgentCodeIn = @pAgentCodeIn)
			AND ((@sInclude=0 AND g.wLineGrp IS NULL) OR (@sInclude=1 AND g.wLineGrp IS NOT NULL))
			AND (@pShowDisable = 'Y' OR (i.wDisable_Current = 0 AND i.wDisable_Permanent = 0))
			AND (@pShowRemainPenalty = 'N' OR i.wStatus = 'O')
			AND (@pShowLineGrp='' OR m.wLineGrp=@pShowLineGrp)	-- filter Show LineGrp
			AND i.wMType=@sMType
		GROUP BY i.RowID, i.wIOURid, m.wAgentCode_Display, m.wAgentCode, m.wCName
		UNION ALL
		SELECT 0 AS wPenaltyRID, wIOURid, m.wAgentCode, ISNULL(wCName,'') AS wAgentName, 0 AS wSettleAmt, 
			   @pYearMth AS wYearMth, wDisable_Permanent, wDisable_Current, wRefNo, ph.wCreateDate,
			   wAmount, wPenaltyStartDate, wCreditDays, wPenaltyRate, wLastGenDate, m.wAgentCode_Display
		FROM #sIOUPenaltyHdr ph
			INNER JOIN mAgent m ON m.wAgentCodeIn = ph.wAgentCodeIn
		WHERE (@pShowLineGrp='' OR m.wLineGrp=@pShowLineGrp)	-- filter Show LineGrp
	)
	SELECT 
		-- Header
		i.wYearMth, i.wPenaltyRID, i.wIOURid, 
		(CASE WHEN i.wDisable_Permanent = 1 THEN '*' ELSE '' END) AS wDisPerm,
		(CASE WHEN i.wDisable_Current = 1 THEN '*' ELSE '' END) AS wDisCur,
		c.wLocation AS wCompLocation,
		ISNULL(i.wAgentCode,'') AS wAgentCode, ISNULL(i.wAgentCode_Display,'') AS wAgentCode_Display, ISNULL(i.wAgentName,'') AS wAgentName, ISNULL(mc.wCustCName,'') AS wBorrower, 
		i.wRefNo, i.wCreateDate AS wCreateDate, (i.wAmount/@sBase) AS wIOUAmount, (ISNULL(i.wAmount - pdg.wBFRemain_DtlGrp,0)/@sBase) AS wIOUSettleAmt, 
		i.wPenaltyStartDate, i.wCreditDays AS wCreditDay, 
		(pdg.wBFRemain_DtlGrp/@sBase) AS wBFRemain, (pdg.wRtnAmt_DtlGrp/@sBase) AS wRtnAmt, (pdg.wRemainAmt_DtlGrp/@sBase) AS wRemainAmt, 
		DATEDIFF(DAY, i.wCreateDate, @sCurDate)+1 AS wPassDays,
		((DATEDIFF(DAY, CONVERT(DATE, i.wCreateDate), @sCutOffDate)) + 1-i.wCreditDays) AS wOverdueDay,
		pdg.wPenaltyDays_DtlGrp AS wPenaltyDays, i.wPenaltyRate AS wPenaltyRate, pdg.wCurPenalty_DtlGrp AS wTotPenalty, 
		(pdg.wCurPenalty_DtlGrp - ISNULL(i.wSettleAmt,0)) AS wRemainPenalty, i.wLastGenDate, 
		-- Detail
		(pd.wBFRemain_Dtl/@sBase) AS wBFRemain_Dtl, (pd.wRtnAmt_Dtl/@sBase) AS wRtnAmt_Dtl, 
		pd.wRtnDate_Dtl, pd.wPenaltyDays_Dtl, pd.wPenaltyRate_Dtl, pd.wCurPenalty_Dtl, 
		(pd.wRemainAmt_Dtl/@sBase) AS wRemainAmt_Dtl
	FROM TmpIOUPenaltyList i
		INNER JOIN TmpIOUPenaltyList_DtlGrp pdg ON pdg.wPenaltyRID = i.wPenaltyRID AND pdg.wIOURid = i.wIOURid
		INNER JOIN TmpIOUPenaltyList_Dtl pd ON pd.wPenaltyRID = i.wPenaltyRID AND pd.wIOURid = i.wIOURid
		LEFT JOIN eIOUTran e ON e.RowID = i.wIOURid
		LEFT JOIN mCustomer mc ON e.wCustomerRid=mc.RowID
		LEFT JOIN mCompany c ON e.wCompNo = c.wCompNo
	WHERE (@pRefNo = '' OR e.wRefNo = @pRefNo)
	ORDER BY c.wLocation,i.wAgentCode, i.wRefNo, ISNULL(pd.wRtnDate_Dtl, GETDATE())

	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList
	IF OBJECT_ID('tempdb..#sIOUList_Fin') IS NOT NULL
		DROP TABLE #sIOUList_Fin
	IF OBJECT_ID('tempdb..#sIOUList') IS NOT NULL
		DROP TABLE #sIOUList
	IF OBJECT_ID('tempdb..#sIOUListExclude') IS NOT NULL
		DROP TABLE #sIOUListExclude
	IF OBJECT_ID('tempdb..#sIOURtnCountList') IS NOT NULL
		DROP TABLE #sIOURtnCountList
	IF OBJECT_ID('tempdb..#sIOUBFRtnList') IS NOT NULL
		DROP TABLE #sIOUBFRtnList
	IF OBJECT_ID('tempdb..#sIOURtnList') IS NOT NULL
		DROP TABLE #sIOURtnList
	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst
	IF OBJECT_ID('tempdb..#sIOUPenaltyLst') IS NOT NULL 
		DROP TABLE #sIOUPenaltyLst
	IF OBJECT_ID('tempdb..#sMthInterestList') IS NOT NULL
		DROP TABLE #sMthInterestList
	IF OBJECT_ID('tempdb..#sIOUPenaltyHdr') IS NOT NULL
		DROP TABLE #sIOUPenaltyHdr
	IF OBJECT_ID('tempdb..#tmpAgentFreezeRate') IS NOT NULL
		DROP TABLE #tmpAgentFreezeRate
END
GO
