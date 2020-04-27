SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [test].[spqGetSpecialIOUPenalty_Dtl]
(	
	/*
		版面: 罰息計算及生成 Sql Agent Schedule Generate (03:00)
		
		-- Get Special IOU List 
		/*************
		Special IOU will skip at below condition:
		1. wAgentCodeInRoll not equal to select agent
		2. Penalty Rate of Special IOU is Zero
		3. SpecialIOU add after the CutOffDate
		4. Special IOU Settle before the CutOffDate
		5. Is Not a Expiry IOU
		6. The IOU is Disable Permanent
		7. Not In valid LineGrp
		**************/ 
		exec spqGetSpecialIOUPenalty_Dtl 10, 10, '', '', '05/25/2014', '201405', null, null, '', 'N', 'N', '',  'Y', 0, 'Y'
		exec spqGetSpecialIOUPenalty_Dtl 21, 21, '', '', '05/25/2014', '201405', null, null, 'ZU', 'N', 'N', '',  'Y', 0, 'Y'
	*/
	@pCompMainNo int,
	@pCompNo int,
	@pAgentCodeIn varchar(14),
	@pRefNo varchar(15),
	@pGenerateDate datetime,
	@pYearMth varchar(6),	
	@pStartDate datetime,
    @pCutOffDate datetime,    
    @pLineGrp nvarchar(10),
    @pShowDisable varchar(1),
    @pShowRemainPenalty varchar(1),
    @pShowLineGrp nvarchar(10),		-- 只顯示 one line Group (A-Z)	
	@pPreview varchar(1),  -- Y/N
    @pUpdBy bigint,
	@pMType varchar(10)			-- F=海外, Y=營運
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
		wFxRate NUMERIC(12,6),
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
		wFxRate NUMERIC(12,6),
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
		wFxRate NUMERIC(12,6),
        wBFRtnAmt NUMERIC(18,4)        
    );  
    Create table #sIOURtnList 
    (
		wRecRid int,
		wAgentCodeIn varchar(14),
		wAgentCodeInRoll VARCHAR(18),
		wIOURid bigint,
		wRtnRid bigint,
		wSortId int,
		wPenaltyStartDate datetime,
    	wRtnDate datetime,
		wCurrCode varchar(3),
		wFxRate NUMERIC(12,6),
    	wBFRemain NUMERIC(18,4),            
        wPenaltyDay int,
        wPenaltyRate NUMERIC(18,4),
        wPenalty NUMERIC(18,4),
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
		[wAgentCodeIn] [varchar](14) NOT NULL,
		[wCurrCode] [varchar](3) NOT NULL,
		[wFxRate] NUMERIC(12,6)NULL,
		[wInAmt] NUMERIC(18,4) NULL,
		[wOutAmt] NUMERIC(18,4) NULL,
		[wSettleTranNo] [varchar](15) NULL,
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
		[wTranNo] [varchar](15) NULL,
		[wAgentCodeIn] [varchar](14) NOT NULL,
		[wCurrCode] [varchar](3) NOT NULL,
		[wFxRate] NUMERIC(12,6)NULL,
		[wInAmt] NUMERIC(18,4) NULL,
		[wOutAmt] NUMERIC(18,4) NULL,
		[wSettleTranNo] [varchar](15) NULL,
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
	/* use for generate class mode at wcf
	Declare @sIOUList Table
    (
		wRecRid int
		wDisPerm varchar(1),
		wDisCur varchar(1),    
		wAgentCodeIn varchar(14),
		wAgentCodeInRoll VARCHAR(18),
		wIOURid bigint,
		wRtnRid bigint,
		wSortId int,
        wCompNo int,
        wCageCodeIn varchar(14),
        wDate datetime,
        wTranType varchar(5),
        wRefNo varchar(15),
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
        wRecType nvarchar(2),
        wPenaltyRID bigint                
    );
    */
	---------------------------------------------------------------------------------------------
	--SET @pPreview = 'Y';
    ---------------------------------------------------------------------------------------------
    Declare @sDefaultMainCompNo int, @sStartDate datetime, @sCutOffDate datetime, @sOtherLineGrp nvarchar(10)
	Declare @sPeriodStartDate datetime, @sPeriodEndDate datetime, @sProcessStartDate datetime, @sProcessCutOffdate datetime
    Declare @sRtnCount int, @sMaxRtnCount int
    Declare @sInclude smallint, @sExcludeLineGrp nvarchar(10), @sBase int, @sPenaltyBase int
    Declare @sCageCodeIn varchar(14), @sPeriodCodeIn varchar(14), @sPenaltyCount int, @sCurDate datetime
	Declare @sLastGenDate datetime, @sCompGrpID nvarchar(50)
    SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(@pCompMainNo, '');
    SET @sBase = 10000;
	SET @sPenaltyBase = 1000;
    SET @sCurDate = CONVERT(date, GETDATE()); 
	SET @sCompGrpID = (Select wValue from mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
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
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, '') Where (wLineGrp != '' AND wLineGrp NOT IN ('Q','R'));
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
			Where p.wCompNo = @sDefaultMainCompNo  And @sCutOffDate between p.wStartDate And p.wEndDate
		-- Get Last Generate Date
		Select @sLastGenDate = MAX(d.wDate) 
			From eIOUPenalty i
			inner Join eIOUPenaltyDtl d on d.wPenaltyRID = i.RowID And d.wStatus = 'A' And d.wType ='D'
			inner Join mAgent m on m.wAgentCodeIn=i.wAgentCodeIn
			Left Join #sLineGrpLst g on g.wLineGrp in (m.wLineGrp, m.wViewGrp)
		Where i.wCompNo = @sDefaultMainCompNo And i.wYearMth = @pYearMth And i.wSystem ='Y'
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			And i.wMType=@pMType
		--
		SET @sStartDate = (CASE WHEN @sLastGenDate is null THEN @sStartDate
								WHEN @sLastGenDate is not null And @sLastGenDate = @sPeriodEndDate THEN @sPeriodEndDate
								ELSE DATEADD(day, 1, @sLastGenDate) END)
    END
	/*
    -- if have yearmth
    ELSE IF (@pYearMth != '' And @sStartDate is null And @sCutOffDate is null)
    BEGIN
		Select top 1 @sStartDate = wStartDate, @sCutOffDate = wEndDate from mSettlePeriod 
			Where wCompNo = @sDefaltMainCompNo And wYear + wMonth = @pYearMth
	END
	-- if have startdate and enddate 
	ELSE IF (@pStartDate is not null And @pCutOffDate is not null)
	BEGIN
		SET @sStartDate = @pStartDate;
		SET @sCutOffDate = @pCutOffDate;
		Select top 1 @pYearMth = wYear+wMonth from mSettlePeriod 
			Where wCompNo = @sDefaltMainCompNo And @sStartDate between wStartDate And wEndDate
	END
	*/
 --select @sStartDate, @sCutOffDate, @pYearMth, @sPeriodStartDate, @sPeriodEndDate; return;
    ----------------------------------------------------------------------------------------------------------------------
	Select @sCageCodeIn=wCageCodeIn From mCage Where wCompNo = @pCompMainNo 
	SET @sPeriodCodeIn = CAST(@pCompMainNo as varchar(2)) + '_' + @pYearMth + '_00';
	-- Check if Penalty Existed
	Select @sPenaltyCount = COUNT(*) From mSettlePeriod p
			inner join eIOUPenalty s on s.wPeriodCodeIn = p.wPeriodCodeIn
			inner Join eIOUPenaltyDtl d on d.wPenaltyRID = s.RowID And d.wStatus = 'A' And d.wType = 'D' And d.wDate = @sCutOffDate
			inner Join mAgent m on m.wAgentCodeIn=s.wAgentCodeIn
			Left Join #sLineGrpLst g on g.wLineGrp in (m.wLineGrp, m.wViewGrp)
		Where p.wCompNo = @sDefaultMainCompNo And p.wYear+p.wMonth =@pYearMth And s.wActionType='' And s.wSystem='Y' --And s.wRemark= @pYearMth + N'利息'
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			And s.wMType=@pMType
			
--select @sPenaltyCount, @sCompGrpID; return;
	------------------------------------------------------------------------------------------------------------------------
	-- if Penalty not existed, Create the record between LastGenDate And pGenerateDate, then find the db and Get the Result after save
	-- if Penalty existed, find the db and Get the Result
	IF (@sPenaltyCount = 0)
	BEGIN
		--------------------------------------------------------------------------------------------------------------------cast(convert(nvarchar(10), getdate(),102) as datetime)
		Insert into #sIOURtnCountList
			Select er.wAgentCodeIn, er.wRefNo, count(*) as wRtnCount
				From eSpecialIOUTran er
					Left Join eSpecialIOUTran e on e.wTranType In ('IO','SO','CIO') And er.wAgentCodeIn=e.wAgentCodeIn And er.wRefNo=e.wRefNo And er.wType=e.wType
				Where er.wTranType In ('IR','SR','CIR') And convert(date, ISNULL(er.wCheckOutDateTime, er.wCurDateTime))<= @sCutOffDate 
					  And er.wType=@pMType
					  And DateAdd(d, e.wCreditDay, CONVERT(date, e.wCheckOutDateTime)) > @sStartDate
				Group by er.wAgentCodeIn, er.wRefNo

		--------------------------------------------------------------------------------------------------------------------
		/**** Start Process (loop from Start Date to CutOffDate) ***********************************************************/
		Declare @sRecRid int
		SET @sRecRid = 0;
		SET @sProcessStartDate = @sStartDate;
		SET @sProcessCutOffDate = @sStartDate;
		WHILE @sProcessStartDate <= @sCutOffDate
		BEGIN			
			Delete from #sIOUList
			Delete from #sIOURtnList	
			Delete from #sMthInterestList
 --select @sProcessStartDate, @sProcessCutOffdate, @sCutOffDate;
			-----------------------------------------------------------------------------
			/***************************************************************************/
 			-- for suncity only
			/*
			if (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') begin
				-- Get Agent Which have Existing 月息 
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
						From eSpecialIOUTran e
							Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
						Where e.wTranType In ('IO','SO','CIO') 
							And DateAdd(d, wCreditDay, CONVERT(date, e.wCurDateTime)) between '01/31/2014' and '02/16/2014'							
							And m.wLineGrp In ('A','Z','X','E')

			end
			*/
--Select * from #sMthInterestList;			
			/***************************************************************************/
			-----------------------------------------------------------------------------
			Set @sRecRid = @sRecRid + 1;		
			-- Get Special IOU List 
			/*************
			Special IOU will skip at below condition:
			1. wAgentCodeInRoll not equal to select agent
			2. Penalty Rate of IOU is Zero
			3. IOU add after the CutOffDate
			4. IOU Settle before the CutOffDate
			5. Is Not a Expiry IOU
			6. The IOU is Disable Permanent
			7. Not In valid LineGrp
			**************/ 
Select m.wLineGrp, @sRecRid as wRecRid, '' as wDisPerm, '' as wDisCur, e.wAgentCodeIn, 
					(CASE WHEN e.wAgentCodeInRoll is null Or e.wAgentCodeInRoll ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END) as wAgentCodeInRoll,
					e.RowId as wIOURid, null as wRtnRid, 0 as wSortId, e.wCompNo, e.wCageCodeIn, CONVERT(date, e.wCurDateTime) as wDate,
					e.wTranType, e.wRefNo, e.wSettleCurrCode as wCurrCode,e.wFxRateHKD as wFxRate,e.wAmount as wAmount,  -- ** wAmount is HKD Amount					
					-- 信貸要求 2016/05/01 - 05/03到期Marker唔計罰息 (五一黃金週)
					(CASE WHEN (@sProcessCutOffDate between '2016/05/01' and '2016/05/03'
								And DateAdd(d, wCreditDay, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) <= @sProcessCutOffDate
								And DateAdd(d, wCreditDay, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) between '2016/05/01' and '2016/05/03') THEN 0 
						  ELSE e.wPenaltyRate END
					) as wPenaltyRate,		
					-- e.wPenaltyRate, 
					e.wCreditDay, 
					DateAdd(d, e.wCreditDay, CONVERT(date, e.wCheckOutDateTime)) as wPenaltyStartDate, 
					substring(e.wTranType, 1, len(e.wTranType)-1)+'R' as wRtnTranType, null as wBFStartDate, 0 as wBFRemainamt, @sProcessCutOffDate as wCutOffDate, 
					0 as wBFPenalty, 0 as wCurPenaltyRtn, 0 as wCurPenalty, 0 as wRemainPenalty, 0 as wPenaltyDay, 0 as wCurTotRtnAmt, 0 as wCurTotRtnCount,
					null as wLastRtnDate, 0 as wLastRemain, 0 as wMthInterest, 'D' as wRecType, null as wPenaltyRID
				From eSpecialIOUTran e
					Left Join (Select distinct wIOURid from eIOUPenalty Where wDisable_Permanent=1 And wIOURid is not null and wMType=@pMType ) as ip
						on ip.wIOURid = e.RowID
					Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp in (m.wLineGrp, m.wViewGrp)
					-- Left Join #sMthInterestList mi on mi.wAgentCodeIn = e.wAgentCodeIn	
					Left Join #sIOURtnCountList rc on rc.wAgentCodeIn = e.wAgentCodeIn And rc.wRefNo = e.wRefNo
				Where e.wTranType In ('IO','SO','CIO') 
						AND (@pAgentCodeIn='' Or 
								(@pAgentCodeIn!='' And (CASE WHEN e.wAgentCodeInRoll is null Or e.wAgentCodeInRoll ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END)=@pAgentCodeIn)
							)
					And e.wPenaltyRate >0 				
					And e.wCheckOutDateTime is not null		--- 己結算
					And DateAdd(d, wCreditDay, CONVERT(date, e.wCheckOutDateTime)) <= @sProcessCutOffDate					
					And (@pRefNo = '' or e.wRefNo = @pRefNo)
					And (e.wStatus = 'O' or (e.wStatus = 'C' 
							And convert(date, wLastSettleDate) >= DateAdd(d, wCreditDay, CONVERT(date, e.wCheckOutDateTime))
							And convert(date, wLastSettleDate) >= @sProcessStartDate))
					And (DateAdd(d, wCreditDay, CONVERT(date, e.wCheckOutDateTime)) <= @sProcessCutOffDate or rc.wRefNo is not null)
					And ip.wIOURid is null		
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))

					-- 20160826 Special for Suncity (Q, R Line) OP#2874, 3119 -- [太陽城gen] => Q線 (all company marker start at 16/07/2016), R線 - (除銀3外, all marker)
					And ((@sInclude=0 And g.wLineGrp is null
							AND ((m.wLineGrp = 'Q' AND CONVERT(date, e.wCheckOutDateTime) >='2016/07/16')
									OR (m.wLineGrp = 'R' AND e.wCompNo != 29)
									OR (m.wLineGrp Not In ('Q','R'))
								)
						  ) 
						  OR (@sInclude=1 And g.wLineGrp is not null)
						)
					-- And mi.wRowID is null
					And e.wType = @pMType 					
					And e.RowID Not In (Select wIOURid From #sIOUListExclude)			

			Insert into #sIOUList
				Select @sRecRid as wRecRid, '' as wDisPerm, '' as wDisCur, e.wAgentCodeIn, 
					(CASE WHEN e.wAgentCodeInRoll is null Or e.wAgentCodeInRoll ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END) as wAgentCodeInRoll,
					e.RowId as wIOURid, null as wRtnRid, 0 as wSortId, e.wCompNo, e.wCageCodeIn, CONVERT(date, e.wCurDateTime) as wDate,
					e.wTranType, e.wRefNo, e.wSettleCurrCode as wCurrCode,e.wFxRateHKD as wFxRate,e.wAmount as wAmount,  -- ** wAmount is HKD Amount					
					-- 信貸要求 2016/05/01 - 05/03到期Marker唔計罰息 (五一黃金週)
					(CASE WHEN (@sProcessCutOffDate between '2016/05/01' and '2016/05/03'
								And DateAdd(d, wCreditDay, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) <= @sProcessCutOffDate
								And DateAdd(d, wCreditDay, CONVERT(date, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) between '2016/05/01' and '2016/05/03') THEN 0 
						  ELSE e.wPenaltyRate END
					) as wPenaltyRate,		
					-- e.wPenaltyRate, 
					e.wCreditDay, 
					DateAdd(d, e.wCreditDay, CONVERT(date, e.wCheckOutDateTime)) as wPenaltyStartDate, 
					substring(e.wTranType, 1, len(e.wTranType)-1)+'R' as wRtnTranType, null as wBFStartDate, 0 as wBFRemainamt, @sProcessCutOffDate as wCutOffDate, 
					0 as wBFPenalty, 0 as wCurPenaltyRtn, 0 as wCurPenalty, 0 as wRemainPenalty, 0 as wPenaltyDay, 0 as wCurTotRtnAmt, 0 as wCurTotRtnCount,
					null as wLastRtnDate, 0 as wLastRemain, 0 as wMthInterest, 'D' as wRecType, null as wPenaltyRID
				From eSpecialIOUTran e
					Left Join (Select distinct wIOURid from eIOUPenalty Where wDisable_Permanent=1 And wIOURid is not null and wMType=@pMType ) as ip
						on ip.wIOURid = e.RowID
					Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp in (m.wLineGrp, m.wViewGrp)
					-- Left Join #sMthInterestList mi on mi.wAgentCodeIn = e.wAgentCodeIn	
					Left Join #sIOURtnCountList rc on rc.wAgentCodeIn = e.wAgentCodeIn And rc.wRefNo = e.wRefNo
				Where e.wTranType In ('IO','SO','CIO') 
						AND (@pAgentCodeIn='' Or 
								(@pAgentCodeIn!='' And (CASE WHEN e.wAgentCodeInRoll is null Or e.wAgentCodeInRoll ='' THEN e.wAgentCodeIn ELSE e.wAgentCodeInRoll END)=@pAgentCodeIn)
							)
					And e.wPenaltyRate >0 				
					And e.wCheckOutDateTime is not null		--- 己結算
					And DateAdd(d, wCreditDay, CONVERT(date, e.wCheckOutDateTime)) <= @sProcessCutOffDate					
					And (@pRefNo = '' or e.wRefNo = @pRefNo)
					And (e.wStatus = 'O' or (e.wStatus = 'C' 
							And convert(date, wLastSettleDate) >= DateAdd(d, wCreditDay, CONVERT(date, e.wCheckOutDateTime))
							And convert(date, wLastSettleDate) >= @sProcessStartDate))
					And (DateAdd(d, wCreditDay, CONVERT(date, e.wCheckOutDateTime)) <= @sProcessCutOffDate or rc.wRefNo is not null)
					And ip.wIOURid is null		
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))

					-- 20160826 Special for Suncity (Q, R Line) OP#2874, 3119 -- [太陽城gen] => Q線 (all company marker start at 16/07/2016), R線 - (除銀3外, all marker)
					And ((@sInclude=0 And g.wLineGrp is null
							AND ((m.wLineGrp = 'Q' AND CONVERT(date, e.wCheckOutDateTime) >='2016/07/16')
									OR (m.wLineGrp = 'R' AND e.wCompNo != 29)
									OR (m.wLineGrp Not In ('Q','R'))
								)
						  ) 
						  OR (@sInclude=1 And g.wLineGrp is not null)
						)
					-- And mi.wRowID is null
					And e.wType = @pMType 					
					And e.RowID Not In (Select wIOURid From #sIOUListExclude)			
			-----------------------------------------------------------------------------
			Update #sIOUList set wBFStartDate=(CASE WHEN wPenaltyStartDate > @sProcessStartDate THEN wPenaltyStartDate ELSE @sProcessStartDate END)
				Where wRecRid = @sRecRid
--Select * from #sIOUList;return;
			-------------------------------------------------------------------------------------------------------------------			
			-- Get IOU B/F Rtn Amt
			Insert into #sIOUBFRtnList
				Select @sRecRid as wRecRid, s.wIOURid, max(convert(date, ISNULL(sr.wCheckOutDateTime, sr.wCurDateTime))),s.wCurrCode,s.wFxRate, sum(sr.wAmount)
				From #sIOUList s 
					Left Join eSpecialIOUTran sr on sr.wTranType=s.wRtnTranType And sr.wAgentCodeIn=s.wAgentCodeIn And sr.wRefNo=s.wRefNo And sr.wType = @pMType
				Where sr.RowID is not null And convert(date, ISNULL(sr.wCheckOutDateTime, sr.wCurDateTime)) < @sProcessStartDate And s.wRecRid = @sRecRid 
					And sr.wType = @pMType --and sr.wCheckOutDateTime is not null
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
					   s.wBFStartDate, convert(date, ISNULL(sr.wCheckOutDateTime, sr.wCurDateTime)) as wRtnDate,s.wCurrCode,s.wFxRate,  0, 0 as wPenaltyDay, 0, 0, 
					   sum(sr.wAmount) as wRtnAmt, 0
				From #sIOUList s 
					Left Join eSpecialIOUTran sr on sr.wTranType=s.wRtnTranType And sr.wAgentCodeIn=s.wAgentCodeIn And sr.wRefNo=s.wRefNo  And sr.wType = @pMType 
				Where sr.RowID is not null And convert(date, ISNULL(sr.wCheckOutDateTime, sr.wCurDateTime)) between @sProcessStartDate And @sProcessCutOffDate 				
					And s.wRecRid = @sRecRid And sr.wAmountHKD <> 0  And sr.wType = @pMType --And sr.wCheckOutDateTime is not null 
				Group by s.wAgentCodeIn, s.wAgentCodeInRoll, s.wIOURid, s.wBFStartDate, convert(date, ISNULL(sr.wCheckOutDateTime, sr.wCurDateTime)),s.wCurrCode,s.wFxRate
			-- Insert IOU List which has remain Amount after return (current month return)
			Insert into #sIOURtnList
				Select @sRecRid as wRecRid, e.wAgentCodeIn, e.wAgentCodeInRoll, e.wIOURid, null as wRtnRid, (sr.wMaxSortID +1) as wSortId, e.wBFStartDate, null, e.wCurrCode,e.wFxRate,
					   0, 0 as wPenaltyDay, 0, 0, 0 as wRtnAmt, 0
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
		
					Update sr Set wBFRemain=isnull(b.wRemainAmt,0), 
								wPenaltyDay=(CASE WHEN sr.wRtnDate is null And sr.wPenaltyStartDate > @sProcessCutOffDate THEN 0
												  WHEN sr.wRtnDate is null And sr.wPenaltyStartDate <= @sProcessCutOffDate And b.wRtnDate < sr.wPenaltyStartDate
														THEN datediff(d, sr.wPenaltyStartDate, @sProcessCutOffDate) +1
												  WHEN sr.wRtnDate is null And sr.wPenaltyStartDate <= @sProcessCutOffDate And b.wRtnDate >= sr.wPenaltyStartDate
														THEN datediff(d, b.wRtnDate, @sProcessCutOffDate) +1
												  WHEN sr.wRtnDate < sr.wPenaltyStartDate THEN 0
												  WHEN sr.wRtnDate >= sr.wPenaltyStartDate And sr.wPenaltyStartDate >= b.wRtnDate THEN datediff(d, sr.wPenaltyStartDate, sr.wRtnDate)
												  WHEN sr.wRtnDate >= sr.wPenaltyStartDate And b.wRtnDate > @sProcessStartDate THEN datediff(d, b.wRtnDate, sr.wRtnDate)
												  WHEN sr.wRtnDate >= sr.wPenaltyStartDate And b.wRtnDate <= @sProcessStartDate THEN datediff(d, @sProcessStartDate, sr.wRtnDate)
											 ELSE 0 END), 		
								/* use return amt to calculate penalty
									wPenaltyDay = (CASE WHEN sr.wRtnDate is null THEN datediff(d, sr.wPenaltyStartDate, @sCutOffDate) +1
														WHEN sr.wRtnDate <  sr.wPenaltyStartDate THEN 0 
													ELSE datediff(d, sr.wPenaltyStartDate, sr.wRtnDate)+1 END),
								*/
								wPenaltyRate=b.wPenaltyRate, 
								wRemainAmt=isnull(b.wRemainAmt,0) - sr.wRtnAmt
						From #sIOURtnList sr Left Join #sIOURtnList b on b.wIOURid=sr.wIOURid And b.wSortId = (@sRtnCount - 1) And b.wRecRid = sr.wRecRid
						Where sr.wSortId = @sRtnCount And sr.wRecRid = @sRecRid;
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
--Test
--select * from #sIOUList_Fin	
			
			
			/***************************************************************************/
			-- for suncity only
			-- Deduct the CurPenalty (>0) which have Monthly Interest
			/* cancel at 31/01/2014 17:00
			IF (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') BEGIN
				Declare @cMiAgentCodeIn varchar(14), @cMiMthInterest NUMERIC(18,4), @sMiMthInterestRemain NUMERIC(18,4)
				Declare @cIOU_FINRid bigint, @cIOU_BFRemain NUMERIC(18,4)
				-- Deduct Oustanding Amount of IOU using Monthly Interest 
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
			SET @sProcessCutOffdate = DATEADD(day, 1, @sProcessCutOffdate);
		END

--Select * from #sIOURtnList;
--Select *, wCurPenalty - wMthInterest_PenaltyDeduct from #sIOUList_Fin Where wRecType ='DR';
		/**** END Process ***********************************************************************************************/

		---------------------------------------------------------------------------------------------------------------------
		-- Create Header
		-- Get Current Month Penalty Header
		Insert into #sIOUList_Fin
			Select '' as wDisPerm, '' as wDisCur, 
					wAgentCodeIn, wAgentCodeInRoll, wIOURid, null, 0, wCompNo, wCageCodeIn, null as wDate, '' as wTranType, '' as wRefNo,wCurrCode as wCurrCode,wFxRate as wFxRate, 0 as wAmount, 
					MAX(wPenaltyRate), 0 as wCreditDay, MIN(wPenaltyStartDate), '' as wRtnTranType, MIN(wBFStartDate), MAX(wBFRemainAmt), null as wCutOffDate,
					0 as wBFPenalty, 0 as wCurPenaltyRtn, ROUND(SUM(wCurPenalty-wMthInterest_PenaltyDeduct),0), 0 as wRemainPenalty, SUM(wPenaltyDay), SUM(isnull(wCurTotRtnAmt,0)),
					null as wLastRtnDate, MIN(wLastRemain), 0 as wMthInterest, SUM(wMthInterest_PenaltyDeduct), 'H' as wRecType, null as wPenaltyRID	
			From #sIOUList_Fin i
			Where i.wRecType = 'DR'
			Group by wAgentCodeIn, wAgentCodeInRoll, wIOURid, wCompNo, wCageCodeIn,wCurrCode ,wFxRate

		-- Update Penalty Settle Amt and Penalty RID if the header already existed at eIOUPenalty
		;With TmpPenList as (
			Select i.wIOURid, Max(RowID) as wPenaltyRID, i.wDisable_Permanent, i.wDisable_Current
					--MAX(i.wBFRemain) as wBFRemain, isnull(Max(i.wCurPenalty),0) as wLastCurPenalty, isnull(Max(i.wPenaltyDays),0) as wLastPenaltyDays,
					--isnull(Sum(wTotSettleAmt),0) as wPenaltyRtnAmt
				From eIOUPenalty i
				Where i.wYearMth = @pYearMth And i.wSystem ='Y' and i.wMType=@pMType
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
--Test
 --select * from #sIOUList_Fin Where wRecType ='H';
-- select * from #sIOUList_Fin Where wRecType ='DR';
 --Select * from #sIOUList_Fin Where wIOURid In (1500022590) order by wiourid;
 --return;

		---------------------------------------------------------------------------------------------			
		Declare @sUpdDt datetime
		SET @sUpdDt = GETDATE();
		---		
		Insert into #sIOUPenaltyLst
			Select e.wCompNo as wCompNo, e.wCageCodeIn as wCageCodeIn, @sCutOffDate as wDate, '3' as wShift, @sUpdDt as wCurDateTime, 
					@sPeriodCodeIn as wPeriodCodeIn, '' as wTranNo, s.wAgentCodeIn,s.wCurrCode as wCurrCode,s.wFxRate as wFxRate, s.wCurPenalty as wInAmt, 0 as wOutAmt, '' as wSettleTranNo, 
					0 as wTotSettleAmt, '' as wItemType, (@pYearMth + N'利息') as wRemark, @pUpdBy as wUpdBy, @sUpdDt as wUpdDt,					
					e.wRefNo as wRefNo, s.wIOURid, convert(date, e.wCheckOutDateTime) as wCreateDate,
					e.wAmount as wAmount, e.wCreditDay, DateAdd(d, e.wCreditDay, convert(date, e.wCheckOutDateTime)) as wPenaltyStartDate,
					s.wBFRemainAmt as wBFRemain, s.wCurTotRtnAmt as wRtnAmt, s.wDate as wRtnDate, s.wPenaltyDay, s.wPenaltyRate,  s.wCurPenalty,
					s.wLastRemain as wRemainAmt, 0 as wDisable_Permanent, 0 as wDisable_Current, 'O' as wStatus, @pYearMth as wYearMth, 
					(CASE WHEN s.wDate is not null THEN s.wDate ELSE @sCutOffDate END) as wLastGenDate,
					(CASE WHEN s.wPenaltyRID is not null THEN 'U' ELSE 'A' END) as wRecAction, s.wPenaltyRID
				From #sIOUList_Fin s 
				Left Join eSpecialIOUTran e on e.RowID = s.wIOURid And e.wType = @pMType
				Left Join mAgent m on m.wAgentCodeIn=s.wAgentCodeIn
				--Left Join #sLineGrpLst g on g.wLineGrp = m.wLineGrp
				Left Join #sLineGrpLst g on g.wLineGrp in (m.wLineGrp, m.wViewGrp)
				Where (s.wAgentCodeIn != '' or s.wAgentCodeIn is not null) 
					And wRecType ='H'
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And round(s.wCurPenalty - s.wMthInterest_PenaltyDeduct,0) <>0 
					And e.wCheckOutDateTime is not null

Select * from #sIOUPenaltyLst; return;
		---------------------------------------------------------------------------------------------
		---------------------------------------------------------------------------------------------
		--Get every CurrCode default CompNo (Use Min CompNo ,if wMain = 1 Then use this Company)
				SELECT  
					MIN(wCompNo) as wCompNo,wCurrCode  
				INTO #tmpComp
				FROM mCompany WHERE wStatus ='A' GROUP BY wCurrCode
				--
				UPDATE tcomp SET wCompNo =mc.wCompNo
				FROM #tmpComp tcomp inner join mCompany mc on mc.wCurrCode = tcomp.wCurrCode and mc.wMain=1
				--
				UPDATE ti SET wCompNo = tcomp.wCompNo
				FROM #sIOUPenaltyLst ti inner join #tmpComp tcomp on ti.wCurrCode = tcomp.wCurrCode
				--Update ti SET wCompNo = @sDefaltMainCompNo
				--	From #sIOUPenaltyLst ti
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
				---
				SELECT @sIOUPenaltXml = (
					Select
					 wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
					 wInAmt,ISNULL(wInAmt,0) * wFxRate AS wInAmtHKD, wOutAmt,ISNULL(wOutAmt,0)* wFxRate AS wOutAmtHKD, wSettleTranNo, 
					 wTotSettleAmt,ISNULL(wTotSettleAmt,0) * wFxRate AS wTotSettleAmtHKD, wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, 
					 wIOURid, wCreateDate, wAmount,ISNULL(wAmount,0) * wFxRate AS wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain,
					 ISNULL(wBFRemain,0) * wFxRate AS wBFRemainHKD, wRtnAmt, ISNULL(wRtnAmt,0) * wFxRate AS wRtnAmtHKD,
					 wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,ISNULL(wCurPenalty,0) * wFxRate AS wCurPenaltyHKD, wRemainAmt,ISNULL(wRemainAmt,0) * wFxRate AS wRemainAmtHKD,
					 wDisable_Permanent, 
					 wDisable_Current, wStatus, '' AS wActionType, 'Y' AS wSystem, wYearMth, wLastGenDate, @pMType AS wMType
					From #sIOUPenaltyLst Where wRecAction = 'A'
				FOR XML RAW('Record'), ROOT('DataSet')
				)
				EXEC [spa].[SetIOUPenalty] @sIOUPenaltXml,'I',@pCompMainNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;

				--Insert into eIOUPenalty 
				--	(RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, 
				--	 wCurrCode,wFxRate, wInAmt,wInAmtHKD, wOutAmt,wOutAmtHKD, wSettleTranNo, 
				--	 wTotSettleAmt,wTotSettleAmtHKD, wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, 
				--	 wIOURid, wCreateDate, wAmount,wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain,
				--	 wBFRemainHKD, wRtnAmt,wRtnAmtHKD, 
				--	 wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, wDisable_Permanent, 
				--	 wDisable_Current, wStatus, wActionType, wSystem, wYearMth, wLastGenDate, wMType)
				--Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wCompNo)), 
				--	 wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
				--	 wInAmt,ISNULL(wInAmt,0) * wFxRate, wOutAmt ,ISNULL(wOutAmt,0) * wFxRate, wSettleTranNo, wTotSettleAmt,
				--	 ISNULL(wTotSettleAmt,0) * wFxRate, wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, 
				--	 wIOURid, wCreateDate, wAmount,ISNULL(wAmount,0) * wFxRate, wCreditDays, wPenaltyStartDate, 
				--	 wBFRemain,ISNULL(wBFRemain,0) * wFxRate, wRtnAmt,ISNULL(wRtnAmt,0)  * wFxRate,
				--	 wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,ISNULL(wCurPenalty,0) * wFxRate, 
				--	 wRemainAmt,ISNULL(wRemainAmt,0) * wFxRate, wDisable_Permanent, 
				--	 wDisable_Current, wStatus, '', 'Y', wYearMth, wLastGenDate, @pMType
				--	From #sIOUPenaltyLst Where wRecAction = 'A'
				---------------------------------------------------------------------------
				-- Add eIOUPenaltyDtl Record (Update Last Date Record's Status to 'OLD')
				SELECT @sIOUPenaltyDtlXml = ( SELECT d.RowID, d.wPenaltyRID, d.wYearMth, d.wDate, d.wIOURid,
	                    d.wBFRemain, d.wRtnAmt, d.wRtnDate, d.wPenaltyDays, d.wPenaltyRate,
	                    d.wCurPenalty,d.wRemainAmt,wStatus ='OLD', d.wUpdBy, d.wUpdDt,
	                    d.wType,d.wMType,d.wCurrCode,d.wFxRate,d.wBFRemainHKD,
	                    d.wRtnAmtHKD,d.wCurPenaltyHKD,d.wRemainAmtHKD
					From eIOUPenaltyDtl d inner join eIOUPenalty p on p.RowID=d.wPenaltyRID 
					Where d.wYearMth = @pYearMth And d.wStatus='A' And d.wType = 'D' 
						And d.wDate between @sStartDate And @sCutOffDate And p.wSystem ='Y'
						And p.wIOURid In (Select wIOURid From #sIOUList_Fin Where wRecType = 'DR' Group by wIOURid) -- update own linegrp
						And p.wMType=@pMType
						FOR XML RAW('Record'), ROOT('DataSet')
						)
				EXEC [spa].[SetIOUPenaltyDtl] @sIOUPenaltyDtlXml,'U',@pCompMainNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;

				/*Update d Set wStatus ='OLD'
					From eIOUPenaltyDtl d inner join eIOUPenalty p on p.RowID=d.wPenaltyRID 
					Where d.wYearMth = @pYearMth And d.wStatus='A' And d.wType = 'D' 
						And d.wDate between @sStartDate And @sCutOffDate And p.wSystem ='Y'
						And p.wIOURid In (Select wIOURid From #sIOUList_Fin Where wRecType = 'DR' Group by wIOURid) -- update own linegrp
						And p.wMType=@pMType*/
				---

				SELECT @sIOUPenaltyDtlXml = (
				Select wPenaltyRID = i.RowID, wYearMth = @pYearMth, wDate = wBFStartDate, wIOURid=d.wIOURid,wCurrCode=d.wCurrCode,wFxRate=d.wFxRate, wBFRemain=d.wBFRemainAmt,wBFRemainHKD=ISNULL(d.wBFRemainAmt,0) * d.wFxRate, 
						wRtnAmt=d.wCurTotRtnAmt,wRtnAmtHKD=ISNULL(d.wCurTotRtnAmt,0) * d.wFxRate,wRtnDate= d.wDate,wPenaltyDays= d.wPenaltyDay, wPenaltyRate=d.wPenaltyRate,
						wCurPenalty=ROUND(d.wCurPenalty - d.wMthInterest_PenaltyDeduct,0),wCurPenaltyHKD=ROUND((d.wCurPenalty - d.wMthInterest_PenaltyDeduct)* d.wFxRate,4) , 
						wRemainAmt=d.wLastRemain,wRemainAmtHKD=ISNULL(d.wLastRemain,0) * d.wFxRate, wStatus='A', wType='D', wUpdBy=@pUpdBy, wUpdDt=@sUpdDt, wMType=@pMType
					From #sIOUList_Fin d
						--Left join (Select wIOURid From #sIOUPenaltyLst Group by wIOURid) p on p.wIOURid = d.wIOURid
					LEFT join eIOUPenalty i on i.wIOURid = d.wIOURid And i.wYearMth = @pYearMth
					Where i.wSystem='Y'  
					and i.wMType=@pMType
					And wRecType = 'DR' -- And p.wIOURid is not null
				FOR XML RAW('Record'), ROOT('DataSet')
				)
				EXEC [spa].[SetIOUPenaltyDtl] @sIOUPenaltyDtlXml,'I',@pCompMainNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;

				/*Insert into eIOUPenaltyDtl
					(wPenaltyRID, wYearMth, wDate, wIOURid,wCurrCode,wFxRate, wBFRemain,wBFRemainHKD, wRtnAmt,wRtnAmtHKD, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,wCurPenaltyHKD, 
					 wRemainAmt,wRemainAmtHKD, wStatus, wType, wUpdBy, wUpdDt, wMType)
				Select null, @pYearMth, wBFStartDate, d.wIOURid,d.wCurrCode,d.wFxRate, d.wBFRemainAmt,ISNULL(d.wBFRemainAmt,0) * wFxRate, d.wCurTotRtnAmt,ISNULL( d.wCurTotRtnAmt,0) * wFxRate, d.wDate as wRtnDate, d.wPenaltyDay, d.wPenaltyRate,
						ROUND(d.wCurPenalty - d.wMthInterest_PenaltyDeduct,0), ROUND(d.wCurPenalty - d.wMthInterest_PenaltyDeduct,0) * wFxRate, d.wLastRemain,ISNULL(d.wLastRemain,0) * wFxRate , 'A', 'D', @pUpdBy, @sUpdDt, @pMType
					From #sIOUList_Fin d
						--Left join (Select wIOURid From #sIOUPenaltyLst Group by wIOURid) p on p.wIOURid = d.wIOURid
					Where wRecType = 'DR' -- And p.wIOURid is not null
				*/
				--- Update PenaltyRID from eIOUPenalty
				SELECT @sIOUPenaltyDtlXml = ( SELECT d.RowID,wPenaltyRID = i.RowID,d.wYearMth,d.wDate,d.wIOURid,
	                   d.wBFRemain,d.wRtnAmt,d.wRtnDate,d.wPenaltyDays,d.wPenaltyRate,
	                   d.wCurPenalty,d.wRemainAmt, wStatus = 'A',d.wUpdBy,d.wUpdDt,
	                   d.wType,d.wMType,d.wCurrCode,d.wFxRate,d.wBFRemainHKD,
	                   d.wRtnAmtHKD,d.wCurPenaltyHKD,d.wRemainAmtHKD
				From eIOUPenaltyDtl d inner join eIOUPenalty i on i.wIOURid = d.wIOURid And i.wYearMth = d.wYearMth
				Where d.wYearMth = @pYearMth And d.wStatus In ('A', 'KEEP') And d.wType = 'D' And i.wSystem='Y'  
					And d.wPenaltyRID is null and i.wMType=@pMType
				FOR XML RAW('Record'), ROOT('DataSet')
				)
				EXEC [spa].[SetIOUPenaltyDtl] @sIOUPenaltyDtlXml,'U',@pCompMainNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;

				/*Update d Set wPenaltyRID = i.RowID, wStatus = 'A'
					From eIOUPenaltyDtl d inner join eIOUPenalty i on i.wIOURid = d.wIOURid And i.wYearMth = d.wYearMth
					Where d.wYearMth = @pYearMth And d.wStatus In ('A', 'KEEP') And d.wType = 'D' And i.wSystem='Y' 
						And d.wPenaltyRID is null and i.wMType=@pMType*/
				--- Set All Penalty Dtl which have no Header to 'KEEP' Type (need to keep because use this can get the BFRemainAm)
				--- (no header because CurPenalty is zero but need to keep and update wPenaltyRID at later day when there have Penalty) 

				SELECT @sIOUPenaltyDtlXml = ( SELECT RowID,wPenaltyRID,wYearMth,wDate,wIOURid,
	                   wBFRemain,wRtnAmt,wRtnDate,wPenaltyDays,wPenaltyRate,
	                   wCurPenalty,wRemainAmt,wStatus ='KEEP',wUpdBy,wUpdDt,
	                   wType,wMType,wCurrCode,wFxRate,wBFRemainHKD,
	                   wRtnAmtHKD,wCurPenaltyHKD,wRemainAmtHKD
				From eIOUPenaltyDtl d 
					Where d.wYearMth = @pYearMth And d.wStatus='A' And d.wPenaltyRID is null and d.wMType=@pMType
				FOR XML RAW('Record'), ROOT('DataSet')
				)
				EXEC [spa].[SetIOUPenaltyDtl] @sIOUPenaltyDtlXml,'U',@pCompMainNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;
				/*Update d Set wStatus ='KEEP'
					From eIOUPenaltyDtl d 
					Where d.wYearMth = @pYearMth And d.wStatus='A' And d.wPenaltyRID is null and d.wMType=@pMType*/
				---------------------------------------------------------------------------
				--- Update IOUPenalty Header
				Update eIOUPenalty Set wTranNo = CONVERT(varchar(10), RowID) Where wTranNo = '' And wPeriodCodeIn=@sPeriodCodeIn And wYearMth = @pYearMth and wMType=@pMType
				--- Update Record (Update field wInAmt, wRtnAmt, wRtnDate, wPenaltyDays, wCurPenalty, wBFRemain, wRemainAmt, wStatus, wLastGenDate, wUpdBy, wUpdDt)
				;With TmpIOUPenaltyList_Dtl as (
					Select pd.wPenaltyRID, MAX(pd.wBFRemain) as wBFRemain_Dtl, Sum(isnull(pd.wRtnAmt,0)) as wRtnAmt_Dtl, 		
						Sum(pd.wPenaltyDays) as wPenaltyDays_Dtl, SUM(pd.wCurPenalty) as wCurPenalty_Dtl, 
						MIN(pd.wRemainAmt) as wRemainAmt_Dtl, Max(pd.wDate) as LastGenDate_Dtl
					From eIOUPenalty i
						inner join eIOUPenaltyDtl pd on pd.wPenaltyRID = i.RowID
						inner join (Select wIOURid From #sIOUPenaltyLst Group by wIOURid) ni on ni.wIOURid = i.wIOURid
					Where i.wYearMth = @pYearMth And i.wActionType = '' And i.wSystem = 'Y'
							And pd.wStatus = 'A' And pd.wType ='D' and i.wMType=@pMType
					Group by pd.wPenaltyRID
				)		
				Update i Set wInAmt = pd.wCurPenalty_Dtl, wRtnAmt = pd.wRtnAmt_Dtl, wRtnDate = null, wBFRemain = pd.wBFRemain_Dtl, wRemainAmt = pd.wRemainAmt_Dtl, 
							wInAmtHKD = pd.wCurPenalty_Dtl * wFxRate, wRtnAmtHKD = pd.wRtnAmt_Dtl * wFxRate,  
							wBFRemainHKD = pd.wBFRemain_Dtl * wFxRate, wRemainAmtHKD = pd.wRemainAmt_Dtl * wFxRate, 
							  wCurPenalty = pd.wCurPenalty_Dtl,wCurPenaltyHKD = pd.wCurPenalty_Dtl * wFxRate, 
							 wStatus = (CASE WHEN pd.wCurPenalty_Dtl != i.wTotSettleAmt THEN 'O' ELSE 'C' END),
							 wUpdBy = @pUpdBy, wUpdDt = @sUpdDt
					From eIOUPenalty i
						inner join TmpIOUPenaltyList_Dtl pd on pd.wPenaltyRID = i.RowID
					Where i.wYearMth = @pYearMth And i.wActionType = '' And i.wSystem = 'Y' and i.wMType=@pMType
				---------------------------------------------------------------------------------------
				-- Create Log
				Declare @sOldAgentRid bigint, @sLogContent NVARCHAR(MAX), @sNow DATETIME2
                
				IF (@pAgentCodeIn != '') BEGIN
					Select @sOldAgentRid = RowId From mAgent Where wAgentCodeIn=@pAgentCodeIn
				END
                SET @sNow = dbo.fnUTC8Now();
                SET @sLogContent = 
                	(SELECT pCompMainNo = @pCompMainNo, pCompNo = @pCompNo, pAgentCodeIn = @pAgentCodeIn,
                    		pRefNo = @pRefNo, pGenerateDate = @pGenerateDate, pYearMth = @pYearMth,
                            pStartDate = @pStartDate, pCutOffDate = @pCutOffDate, pLineGrp = @pLineGrp,
                            pShowDisable = @pShowDisable, pShowRemainPenalty = @pShowRemainPenalty, 
                            pPreview = @pPreview, pUpdBy = @pUpdBy, pMType = @pMType FOR XML RAW);
                
                EXEC spa.WriteTableLog 10, N'1000000001', @pAgentCodeIn, @sOldAgentRid, N'spqGetSpecialIOUPenalty_Dtl', NULL, @sLogContent, 'u', 1000000000, @sNow, NULL, NULL;
				---------------------------------------------------------------------------------------
				rollback;			
			END TRY
			BEGIN CATCH
				if @@TRANCOUNT <> 0 ROLLBACK;
			END CATCH		
		END
		ELSE BEGIN 
			-- Preview
			--- Add Temp eIOUPenalty Record
			Insert into #sIOUPenaltyHdr 
				(wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, 
				 wCurrCode,wFxRate, wInAmt, wOutAmt, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, 
				 wIOURid, wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, 
				 wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, 
				 wDisable_Current, wStatus, wActionType, wSystem, wYearMth, wLastGenDate)
			Select wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, 
				   wCurrCode,wFxRate, wInAmt, wOutAmt, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, 
				   wIOURid, wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, 
				   wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, 
				   wDisable_Current, wStatus, '', 'Y', wYearMth, wLastGenDate
				From #sIOUPenaltyLst Where wRecAction = 'A'
			--- Update PenaltyRID from eIOUPenalty
			Update d Set wPenaltyRID = i.RowID
				From #sIOUList_Fin d inner join eIOUPenalty i on i.wIOURid = d.wIOURid And i.wYearMth = @pYearMth
				Where i.wSystem='Y' And d.wPenaltyRID is null and i.wMType=@pMType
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
	;With TmpIOUPenaltySetList as (
		Select s.wPenaltyRID, isnull(SUM(s.wAmount),0) as wSettleAmt
			From mSettlePeriod p
				inner Join eIOUPenalty i on i.wPeriodCodeIn = p.wPeriodCodeIn
				inner Join eIOUPenaltySettle s on s.wSettleRID = i.RowID
			Where p.wYear+p.wMonth =@pYearMth
				And (@pAgentCodeIn = '' or i.wAgentCodeIn = @pAgentCodeIn)
				And i.wActionType='ADJ' And i.wDate <= @sCutOffDate
				And (@pAgentCodeIn = '' or i.wAgentCodeIn = @pAgentCodeIn)
				And i.wMType=@pMType
			Group by s.wPenaltyRID
	)
	,TmpIOUPenaltyList_Dtl as (
		Select pd.wPenaltyRID, pd.wIOURid, pd.wBFRemain as wBFRemain_Dtl, Sum(isnull(pd.wRtnAmt,0)) as wRtnAmt_Dtl, 		
			MAX(pd.wRtnDate) as wRtnDate_Dtl, Sum(pd.wPenaltyDays) as wPenaltyDays_Dtl, MAX(pd.wPenaltyRate) as wPenaltyRate_Dtl, 
			SUM(pd.wCurPenalty) as wCurPenalty_Dtl, MIN(pd.wRemainAmt) as wRemainAmt_Dtl
		From 
			(Select d.wPenaltyRID, d.wIOURid, d.wBFRemain, d.wRtnAmt, d.wRtnDate, d.wPenaltyDays, d.wPenaltyRate, d.wCurPenalty, d.wRemainAmt
				From eIOUPenaltyDtl d inner join eIOUPenalty i on i.RowID = d.wPenaltyRID
				Where d.wDate between @sPeriodStartDate And @sCutOffDate And d.wStatus = 'A' And d.wType ='D'
					  And (@pAgentCodeIn = '' or i.wAgentCodeIn = @pAgentCodeIn) and i.wMType=@pMType		 
			 Union All
			 Select isnull(wPenaltyRID,0), wIOURid, wBFRemainAmt, wCurTotRtnAmt, wDate, wPenaltyDay, wPenaltyRate, 
					ROUND(wCurPenalty - wMthInterest_PenaltyDeduct,0) as wCurPenalty, wLastRemain
				From #sIOUList_Fin
				Where wRecType = 'DR'
			 ) as pd
		Group by pd.wPenaltyRID, pd.wIOURid, pd.wBFRemain
	)
	,TmpIOUPenaltyList_DtlGrp as (
		Select pd.wPenaltyRID, pd.wIOURid, MAX(pd.wBFRemain_Dtl) as wBFRemain_DtlGrp, Sum(pd.wRtnAmt_Dtl) as wRtnAmt_DtlGrp, 		
			Sum(pd.wPenaltyDays_Dtl) as wPenaltyDays_DtlGrp, SUM(pd.wCurPenalty_Dtl) as wCurPenalty_DtlGrp, 
			MIN(pd.wRemainAmt_Dtl) as wRemainAmt_DtlGrp
		From TmpIOUPenaltyList_Dtl pd
		Group by pd.wPenaltyRID, pd.wIOURid
	)
	,TmpIOUPenaltyList as (
		Select i.RowID as wPenaltyRID, i.wIOURid, m.wAgentCode, isnull(wCName,'') as wAgentName, isnull(SUM(s.wSettleAmt),0) as wSettleAmt,
			   max(i.wYearMth) as wYearMth, max(i.wDisable_Permanent) as wDisable_Permanent, max(i.wDisable_Current) as wDisable_Current,
			   max(i.wRefNo) as wRefNo, max(i.wCreateDate) as wCreateDate, max(i.wAmount) as wAmount,
			   max(i.wPenaltyStartDate) as wPenaltyStartDate, max(i.wCreditDays) as wCreditDays,
			   max(i.wPenaltyRate) as wPenaltyRate, max(i.wLastGenDate) as wLastGenDate, m.wAgentCode_Display
		From mSettlePeriod p
			inner Join eIOUPenalty i on i.wPeriodCodeIn = p.wPeriodCodeIn
			inner Join mAgent m on m.wAgentCodeIn=i.wAgentCodeIn
			--Left Join #sLineGrpLst g on g.wLineGrp = m.wLineGrp
			Left Join #sLineGrpLst g on g.wLineGrp in (m.wLineGrp, m.wViewGrp)
			Left Join TmpIOUPenaltySetList s on s.wPenaltyRID = i.RowID
		Where p.wYear+p.wMonth =@pYearMth
			And i.wActionType='' --And s.wRemark like @pYearMth + '利息' +'%'
			And (i.wAgentCodeIn != '' or i.wAgentCodeIn is not null)
			And (@pAgentCodeIn = '' or i.wAgentCodeIn = @pAgentCodeIn)
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			And (@pShowDisable = 'Y' Or (i.wDisable_Current = 0 And i.wDisable_Permanent = 0))
			And (@pShowRemainPenalty = 'N' Or i.wStatus = 'O')
			And (@pShowLineGrp='' or m.wLineGrp=@pShowLineGrp)	-- filter Show LineGrp
			And i.wMType=@pMType
		Group by i.RowID, i.wIOURid, m.wAgentCode_Display, m.wAgentCode, m.wCName
		UNION All
		Select 0 as wPenaltyRID, wIOURid, m.wAgentCode, isnull(wCName,'') as wAgentName, 0 as wSettleAmt, 
			   @pYearMth as wYearMth, wDisable_Permanent, wDisable_Current, wRefNo, ph.wCreateDate,
			   wAmount, wPenaltyStartDate, wCreditDays, wPenaltyRate, wLastGenDate, m.wAgentCode_Display
		From #sIOUPenaltyHdr ph
			inner Join mAgent m on m.wAgentCodeIn = ph.wAgentCodeIn
		Where (@pShowLineGrp='' or m.wLineGrp=@pShowLineGrp)	-- filter Show LineGrp
	)
	Select 
		-- Header
		i.wYearMth, i.wPenaltyRID, i.wIOURid, 
		(CASE WHEN i.wDisable_Permanent = 1 THEN '*' ELSE '' END) as wDisPerm,
		(CASE WHEN i.wDisable_Current = 1 THEN '*' ELSE '' END) as wDisCur,
		c.wLocation  as wCompLocation,
		isnull(i.wAgentCode,'') as wAgentCode, isnull(i.wAgentCode_Display,'') as wAgentCode_Display, isnull(i.wAgentName,'') as wAgentName, isnull(mc.wCustCName,'') as wBorrower, 
		i.wRefNo, i.wCreateDate as wCreateDate, (i.wAmount/@sBase) as wIOUAmount, (isnull(i.wAmount - pdg.wBFRemain_DtlGrp,0)/@sBase) as wIOUSettleAmt, 
		i.wPenaltyStartDate, i.wCreditDays as wCreditDay, 
		(pdg.wBFRemain_DtlGrp/@sBase) as wBFRemain, (pdg.wRtnAmt_DtlGrp/@sBase) as wRtnAmt, (pdg.wRemainAmt_DtlGrp/@sBase) as wRemainAmt, 
		DATEDIFF(day, i.wCreateDate, @sCurDate)+1 as wPassDays,
		((datediff(day, CONVERT(date, i.wCreateDate), @sCutOffDate)) + 1-i.wCreditDays) as wOverdueDay,
		pdg.wPenaltyDays_DtlGrp as wPenaltyDays, i.wPenaltyRate as wPenaltyRate, pdg.wCurPenalty_DtlGrp as wTotPenalty, 
		(pdg.wCurPenalty_DtlGrp - ISNULL(i.wSettleAmt,0)) as wRemainPenalty, i.wLastGenDate, 
		-- Detail
		(pd.wBFRemain_Dtl/@sBase) as wBFRemain_Dtl, (pd.wRtnAmt_Dtl/@sBase) as wRtnAmt_Dtl, 
		pd.wRtnDate_Dtl, pd.wPenaltyDays_Dtl, pd.wPenaltyRate_Dtl, pd.wCurPenalty_Dtl, 
		(pd.wRemainAmt_Dtl/@sBase) as wRemainAmt_Dtl
	From TmpIOUPenaltyList i
		inner Join TmpIOUPenaltyList_DtlGrp pdg on pdg.wPenaltyRID = i.wPenaltyRID And pdg.wIOURid = i.wIOURid
		inner Join TmpIOUPenaltyList_Dtl pd on pd.wPenaltyRID = i.wPenaltyRID And pd.wIOURid = i.wIOURid
		Left Join eSpecialIOUTran e on e.RowID = i.wIOURid and e.wType =@pMType 
		LEFT JOIN mCustomer mc on e.wCustomerRid=mc.RowID
		LEFT JOIN mCompany c on e.wCompNo = c.wCompNo
	Where (@pRefNo = '' or e.wRefNo = @pRefNo) And e.wType =@pMType 
	Order by c.wLocation,i.wAgentCode, i.wRefNo, isnull(pd.wRtnDate_Dtl, GETDATE())

	--Declare @sIOUList Table
 --   (
	--	wYearMth varchar(6),
	--	wPenaltyRID bigint,
	--	wIOURid bigint,
	--	wDisPerm varchar(1),
	--	wDisCur varchar(1),  
	--	wAgentCode nvarchar(20),
	--	wAgentCode_Display nvarchar(50),
	--	wAgentName nvarchar(30),
	--	wBorrower  nvarchar(100),
	--	wRefNo varchar(15),
	--	wCreateDate dateTime,
	--	wIOUAmount  NUMERIC(18,4),
	--	wIOUSettleAmt  NUMERIC(18,4),
	--	wPenaltyStartDate datetime,
	--	wCreditDay int,
	--	wBFRemain  NUMERIC(18,4),
	--	wRtnAmt NUMERIC(18,4),
	--	wRemainAmt NUMERIC(18,4),
	--	wPassDays	int,
	--	wOverDueDay   int,
	--	wPenaltyDays int,
	--	wPenaltyRate NUMERIC(18,4),
	--	wTotPenalty NUMERIC(18,4),
	--	wRemainPenalty NUMERIC(18,4),
	--	wLastGenDate datetime,
	--	wBFRemain_Dtl  NUMERIC(18,4),
	--	wRtnAmt_Dtl NUMERIC(18,4),
	--	wRtnDate_Dtl datetime,
	--	wPenaltyDays_Dtl int,
	--	wPenaltyRate_Dtl NUMERIC(18,4),
	--	wCurPenalty_Dtl  NUMERIC(18,4),
	--	wRemainAmt_Dtl NUMERIC(18,4)
 --   )

	--select * from @sIOUList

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


END
GO
