SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetAgentCommDrinkDtl]
(
	/*
		exec dbo.spqGetAgentCommDrinkDtl 0, '201502', '2100031025', '', '', '', 'mac01', ''
		exec dbo.spqGetAgentCommDrinkDtl 0, '201503', '2600021201', '', '', '', 'aust01', ''
		exec dbo.spqGetAgentCommDrinkDtl 0, '201302', '1000010180', '1000010180', ''
		exec dbo.spqGetAgentCommDrinkDtl 0, '201302', '1000010180', '', '', '', 'mac01', ''
		exec dbo.spqGetAgentCommDrinkDtl 0, '201502', '2100031025', '', 'ZA', '', 'mac01'
	*/
	@pCompNo int
    ,@pYearMth varchar(6)
	,@pAgentCodeIn VARCHAR(14)
	,@pDnAgentCodeIn VARCHAR(14)
	,@pShowLineGrp nvarchar(10) =''		-- this field use for show all (when @pAgentCodeIn is empty), Get LineGrp base on agentCodeIn if @pAgentCodeIn is not empty
	,@pLocation nvarchar(15)
	,@pLocationGrp nvarchar(15)=''
	,@pCurrCode varchar(6)
)
WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;	
Print '1'
Print convert(varchar(30), getdate(),121);	
	--for wcf
	--declare  @sCommRtnList  table
 --   (	
	--	wSeqNo int identity(1,1),
	--	wCompNo int,
	--	wCompCName nvarchar(30),
	--	wAgentCode varchar(14),
	--  wAgentCodeIn VARCHAR(14),
	--	wAgentCName nvarchar(30),
	--	wLvlAgentCode varchar(14),
	--	wLvlAgentCodeIn VARCHAR(14),
	--	wLvlAgentCName nvarchar(30),
	--	wRolling NUMERIC(22,4) default 0,
	--	wComm NUMERIC(18,4) default 0,
	--	wDrinkShare NUMERIC(18,4) default 0,
	--	wDrinkNonShare NUMERIC(18,4) default 0,
	--	wType nvarchar(1)
 --   );
	--Select s.* from @sCommRtnList s left join 
	--mCompany m on s.wCompNo = m.wCompNo 
	--Where s.wType = '' and 
	--(@pLocation ='' or  m.wLocation = @pLocation) and 
	--(@pLocationGrp ='' or  m.wLocationGrp = @pLocationGrp)   
	--Order by wSeqNo	
	Create table #sSettleItemSetLevel
    (
    	wAgentCodeIn VARCHAR(14)
		UNIQUE Clustered (wAgentCodeIn)
    );
	Create table #sLineGrpLst
	(
		wLineGrp nvarchar(10)
	);
	Create table #sRolling
    (
    	wCompNo int,
    	wAgentCodeIn VARCHAR(14),
		wRollTypeCode varchar(10),
		wPlayType varchar(30),
		wChipCode nvarchar(10),
		wCurrCode varchar(5),
		wRolling NUMERIC(22,4) default 0
    );
	Create table #sRollList_Bonus
	(	
		wCompNo int,    
		wRollTranNo nvarchar(14),
		wYearMth varchar(6),
		wAgentCodeIn VARCHAR(14),
		wCardCode nvarchar(5),
		wRollTypeCode varchar(10),
		wPlayType varchar(30),
		wChipCode nvarchar(10),
		wCurrCode varchar(5),
		wRolling NUMERIC(22,4) default 0,        
		wBonusType varchar(10), -- NORMAL, MONTHLY (月結M)
		wBonusStatus varchar(1), -- Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]
		wRollStatus varchar(1), -- O - 未離場, C - 離場		
		wBonusRid bigint null,
		wHoldAgentCodeIn VARCHAR(18), 
		wPartialPercentage numeric(16,6) null default 0,        
		wBonusRate numeric(18,6) null default 0,
		wBonusRate_ToHolder numeric(18,6) null default 0,
		wBonusRate_ToRollAgent numeric(18,6) null default 0
		--NONClustered (wRollTranNo)
	);
    Create table #sRateList
    (
		wCompNo int,
    	wRollTypeCode varchar(10),
		wPlayType varchar(30),
		wChipCode nvarchar(10),
		wCurrCode varchar(6),
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wCommRate NUMERIC(18,4) default 0,
		wDrinkRate NUMERIC(18,4) default 0
    );
    Create table #sCommRtnList 
    (	
		wSeqNo int identity(1,1),
		wCompNo int,
		wCompCName nvarchar(30),
		wAgentCode nvarchar(20),
    	wAgentCodeIn VARCHAR(14),
		wAgentCName nvarchar(30),
		wLvlAgentCode varchar(14),
		wLvlAgentCodeIn VARCHAR(14),
		wLvlAgentCName nvarchar(30),
		wOrgCurrCode VARCHAR(6),
		wRolling NUMERIC(22,4) default 0,
		wComm NUMERIC(18,4) default 0,
		wDrinkShare NUMERIC(18,4) default 0,
		wDrinkNonShare NUMERIC(18,4) default 0,
		wType nvarchar(1)
    );
    Create table #sCurrList 
    (	
		wCurr nvarchar(10),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide NUMERIC(12,6) default 0,
		wToCurr nvarchar(10),
    );    
	--------------------------------------------------------------------------------------		
    Declare @sYear nvarchar(4), @sMonth nvarchar(2), @sDefaultMainCompNo int, @sLocationGrp nvarchar(15), @sDefaultCurrCode nvarchar(5)
    Declare @sShowLineGrp nvarchar(10), @sCompGrpID nvarchar(50)
	Declare @sInclude smallint, @sBase int
	SET @sBase = 10000;
	SET @sCompGrpID = (Select wValue from mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
	IF (@pLocation !='' And @pLocationGrp ='') BEGIN
		SET @pLocationGrp = (SELECT top 1 wLocationGrp From mCompany Where wLocation=@pLocation)
	END
	----
	select @sYear = left(@pYearMth,4)
	select @sMonth = substring(@pYearMth,5,2)
	--SET @sYear = left(@pYearMth ,4);
	--SET @sMonth = substring(@pYearMth,5,2);
	--SET @sLocationGrp = (Select wLocationGrp From mCompany Where wLocation = @pLocation)
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @pLocationGrp)
	SET @sDefaultCurrCode = isnull((Select wCurrCode From mCompany Where wCompNo = @sDefaultMainCompNo),'HKD');
	--------------------------------------------------------------------------------------	
	--- Get Currency FxRate (default Setting & Period Setting)		
	Insert into #sCurrList
		Select * from fnGetCurrList('', @sDefaultCurrCode, @pYearMth, '', @pLocationGrp)

	--select * from #sCurrList return;
	--------------------------------------------------------------------------------------
	--- Get LineGrp base on agentCodeIn if @pAgentCodeIn is not empty
	Set @sShowLineGrp = @pShowLineGrp;
	IF @pAgentCodeIn != '' BEGIN
		Select @sShowLineGrp = g.wLineGrp
			From mAgent m 
			Left join (select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, '')) g on g.wLineGrp In (m.wLineGrp,m.wViewGrp)
		Where wAgentCodeIn = @pAgentCodeIn And g.wLineGrp is not null
		IF (@sShowLineGrp is null) begin
			Set @sShowLineGrp = '';
		end
	END
	--------------------------------------------------------------------------------------
	--- Get LineGrp List
	IF (@sShowLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO #sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth,'') Where wLineGrp != '';	
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO #sLineGrpLst SELECT @sShowLineGrp
	END
	--------------------------------------------------------------------------------------	
	--- Get SettleItemSetLevel
	Insert into #sSettleItemSetLevel
		Select distinct s.wAgentCodeIn From eSettleItemSetLevel s		
			left join mAgent a on a.wAgentCodeIn=s.wAgentCodeIn	
			Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
		Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth) 
			And (@pAgentCodeIn ='' Or s.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pDnAgentCodeIn = '' Or s.wAgentCodeIn = @pDnAgentCodeIn)				   
			And ((@sInclude=0 And g.wLineGrp is null) 
						Or (@sInclude=1 And g.wLineGrp is not null))

	--------------------------------------------------------------------------------------
	-- Get Commission Rate 
	/***** Remark
		(Cannot call store procedure 3 time)
		eg. spqGetAgentSummary_AmountbyCage -> spqGetAgentCommDrink -> spqGetCommRate will return fail
	******/
Print '2'
Print convert(varchar(30), getdate(),121);	
	Insert into #sRateList
		Select * from dbo.fnGetCommRateList(@pCompNo, @pYearMth, @pAgentCodeIn, @pDnAgentCodeIn, @pLocationGrp, 'NT') ag
--select @pCompNo, @pYearMth, @pAgentCodeIn, @pDnAgentCodeIn, @pLocationGrp
--select * from  #sRateList	
Print '3'
Print convert(varchar(30), getdate(),121);	
--goto spExit
	--------------------------------------------------------------------------------------
	IF (@sCompGrpID = 'SUNCITY' And @sShowLineGrp = '') begin		
		-- Create Temp Table
		Create table #sIOUBonus
		(	            
			wRid bigint not null,
			wRollTranNo nvarchar(14), 
			wRollCompNo int,
			wRollAgentCodeIn VARCHAR(18), 
			wRollCardCode nvarchar(5), 
			wRollStatus nvarchar(2), 
			wRollCurrCode nvarchar(5), 
			wHoldAgentCodeIn VARCHAR(18), 
			wStatus varchar(2),
			wPartialPercentage numeric(16,6) null default 0,
			wBonusRate numeric(18,6) null default 0
		);
		
		----------------------------------------------------------------------------------------
		-- Bonus Rolling And 未離場 Rolling
		Declare @sHaveBonusIOU varchar(1)
		SET @sHaveBonusIOU = 'N'
		if (@sShowLineGrp = '') begin -- for SunCity only
			Select @sHaveBonusIOU = wValue From mSysTable Where wItemCode = 'IS_SHOW_IOU_MARKER_M'
			IF @sHaveBonusIOU is null begin
				SET @sHaveBonusIOU = 'N'
			END
		end	
		--
		IF @sHaveBonusIOU = 'Y' begin
			-- Get IOU Bonus Tran
			Insert into #sIOUBonus
				Select b.RowID, b.wRollTranNo, rt.wCompNo, rt.wAgentCodeIn as wRollAgentCodeIn, rt.wCardCode, rt.wStatus, rt.wCurrCode,
					   b.wHoldAgentCodeIn, b.wStatus, b.wPartialPercentage, b.wDiffAmt 
					From eIOUBonus b
						inner join eRollTran rt on rt.wTranNo = b.wRollTranNo
						inner Join mAgent a on a.wAgentCodeIn = rt.wAgentCodeIn
						inner Join #sSettleItemSetLevel v on v.wAgentCodeIn = rt.wAgentCodeIn
					Where ((b.wStatus In ('C', 'I') and b.wCompleteYear = @sYear and b.wCompleteMonth = @sMonth) or b.wStatus = 'P')
						And (@pCompNo = 0 Or rt.wCompNo = @pCompNo) AND ISNULL(rt.wShowType,'') in ('','BX')
						And (rt.wCurrCode = @pCurrCode or @pCurrCode = '')
			--------------------------------------------------------------------------------------------------------------
			-- Get Rolling Tran (not Cash Type) (日結M 及 月結M)
			-- 日結M only have 'Gain 現金佣', 月結 have 'Gain 獎金' and 'Gain 現金佣'
			Insert into #sRollList_Bonus
				Select ib.wRollCompNo, ib.wRollTranNo, rd.wYear+rd.wMonth, ib.wRollAgentCodeIn, ib.wRollCardCode, rr.wRollTypeCode, 
					   isnull(rt.wPlayType,''), rt.wChipCode, rt.wCurrCode as wCurrCode, 
					   SUM(rr.wRollRatio * rd.wFxRateChip) as wRolling, 
					   (CASE WHEN ib.wRollCardCode like N'%Z%' THEN 'MONTHLY' ELSE 'NORMAL' END) as wBonusType, ib.wStatus, ib.wRollStatus,
					   max(ib.wRid), MAX(ib.wHoldAgentCodeIn) as wHoldAgentCodeIn, max(ib.wPartialPercentage), max(ib.wBonusRate)/@sBase, 0, 0
				From #sIOUBonus ib
					inner join eRollTran rt on rt.wTranNo = ib.wRollTranNo
					inner join eRollTranDtl rd on rd.wTranNo = rt.wTranNo
					inner join eRollTranDtlRatio rr on rr.wReferRID=rd.RowID
				Where rd.wYear+rd.wMonth = @pYearMth					
				Group by ib.wRollCompNo, ib.wRollTranNo, rd.wYear, rd.wMonth, ib.wRollAgentCodeIn, ib.wRollCardCode, rr.wRollTypeCode, isnull(rt.wPlayType,''), 
							rt.wChipCode, rt.wCurrCode, ib.wStatus, ib.wRollStatus
				Having SUM(rr.wRollRatio) > 0

			-- if 日結M, set Percentage to 100 because the rollType already change to Cash base on percentage when input 月M管理, and no need to change again		
			-- BonusRate set to zero becuase no bonus for 日結
			Update #sRollList_Bonus Set wPartialPercentage = 100, wBonusRate = 0 Where wBonusType ='NORMAL' And wRollTypeCode ='C'
			-- if 月結M, set Percentage to 100 and Bonus Rate to 0.02% (default setting) if IOU Bonus is 'P' 
			Update #sRollList_Bonus Set wHoldAgentCodeIn = null, wPartialPercentage = 100, 
										wBonusRate = (CASE WHEN wBonusRid is null THEN 200/@sBase ELSE wBonusRate END)  
				Where wBonusType ='MONTHLY' And wBonusStatus='P' -- And wRollStatus='O'
			-- Split the Bonus Rate base on Percentage (eg. if wPartialPercentage is 70%, means 70% to holder And 30% to Rolling Agent)
			Update #sRollList_Bonus Set wBonusRate_ToHolder = ROUND(wBonusRate * (wPartialPercentage/100),5),
					wBonusRate_ToRollAgent = wBonusRate - ROUND(wBonusRate * (wPartialPercentage/100),5)
				Where wBonusRate > 0

			--------------------------------------------------------------------------------------------------------------
			-- Commission List Dtl of Bonus Tran's Commission (if Rolling status is 'O', then store upper line Commission to 月結獎金暫存卡)
			-- Cut the wBonusRate at wCommRate From Rolling Agent (eg. wBonusRate is 20 And CommRate is 90, means the CommRate is (90-20)=70)
			-- the BonusRate is zero if status is 'I'[完成轉C] (包括日結,月結), if 月結, Bonus Rate also belong to Rolling Agent, so set to zero
			--
			--IF ((SELECT Count(*) FROM dbo.fnGetManilaLocationGrp() fgmlg WHERE fgmlg.wLocationGrp = @pLocationGrp ) = 0) BEGIN --- 不是馬尼拉
			--	Insert into #sCommRtnList
			--		Select r.wCompNo, '' as wCompCName, '' as wAgentCode, r.wAgentCodeIn, '' as wAgentCName, '' as wLvlAgentCode, ra.wLvlAgentCodeIn,
			--				'' as wLvlAgentCName, sum(r.wRolling), 
			--			round((sum(r.wRolling) * 
			--					(isnull(max(ra.wCommRate),0)-(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN max(isnull(r.wBonusRate,0)) ELSE 0 END))
			--					) * isnull(max(cu.wFxRate),1),0) as wComm,
			--			round((sum((CASE WHEN m.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)
			--					) * isnull(max(cu.wFxRate),1),0) as wDrinkShare,
			--			round((sum((CASE WHEN m.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)
			--					) * isnull(max(cu.wFxRate),1),0) as wDrinkNonShare, 'B'
			--		From #sRollList_Bonus r
			--			inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn And r.wCurrCode=ra.wCurrCode
			--			inner Join mCompany m on m.wCompNo = r.wCompNo
			--			Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
			--		Group by r.wCompNo, r.wAgentCodeIn, ra.wLvlAgentCodeIn, m.wDrinkGrp

			--	------------------				
			--	-- Commission List Dtl of Bonus Tran's Bonus to Holder (if Bonus Status is 'P', then store Holer's bonus to 月結獎金暫存卡)
			--	-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn
			--	Insert into #sCommRtnList
			--		Select r.wCompNo, '' as wCompCName, '' as wAgentCode, r.wAgentCodeIn, '' as wAgentCName, '' as wLvlAgentCode, 
			--			(CASE WHEN r.wHoldAgentCodeIn is null THEN ra.wLvlAgentCodeIn ELSE r.wHoldAgentCodeIn END), 
			--			'' as wLvlAgentCName, sum(r.wRolling),
			--			round((sum(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0)) * isnull(max(cu.wFxRate),1),0) as wComm,
			--			0 as wDrinkShare, 0 as wDrinkNonShare, 'B'
			--		From #sRollList_Bonus r
			--			inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn And r.wCurrCode=ra.wCurrCode
			--			inner Join mCompany m on m.wCompNo = r.wCompNo
			--			Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
			--		Where r.wBonusRate_ToHolder >0 And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
			--		Group by r.wCompNo, r.wAgentCodeIn, (CASE WHEN r.wHoldAgentCodeIn is null THEN ra.wLvlAgentCodeIn ELSE r.wHoldAgentCodeIn END)
			--END
			--ELSE BEGIN
				Insert into #sCommRtnList
					Select r.wCompNo, '' as wCompCName, '' as wAgentCode, r.wAgentCodeIn, '' as wAgentCName, '' as wLvlAgentCode, ra.wLvlAgentCodeIn,
							'' as wLvlAgentCName, r.wCurrCode, sum(r.wRolling), 
						round((sum(r.wRolling) * 
								(isnull(max(ra.wCommRate),0)-(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN max(isnull(r.wBonusRate,0)) ELSE 0 END))
								) * isnull(max(cu.wFxRate),1),0) as wComm,
						round((sum((CASE WHEN m.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)
								) * isnull(max(cu.wFxRate),1),0) as wDrinkShare,
						round((sum((CASE WHEN m.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)
								) * isnull(max(cu.wFxRate),1),0) as wDrinkNonShare, 'B'
					From #sRollList_Bonus r
						inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode 
									--AND r.wPlayType=ra.wPlayType And r.wChipCode=ra.wChipCode And r.wCurrCode=ra.wCurrCode
									AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
									AND (ra.wChipCode = '' OR  r.wChipCode = ra.wChipCode ) AND (ra.wCurrCode = '' OR r.wCurrCode = ra.wCurrCode)
									And r.wAgentCodeIn=ra.wAgentCodeIn
						inner Join mCompany m on m.wCompNo = r.wCompNo
						Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
					Group by r.wCompNo, r.wAgentCodeIn, ra.wLvlAgentCodeIn, m.wDrinkGrp, r.wCurrCode

				------------------				
				-- Commission List Dtl of Bonus Tran's Bonus to Holder (if Bonus Status is 'P', then store Holer's bonus to 月結獎金暫存卡)
				-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn
				Insert into #sCommRtnList
					Select r.wCompNo, '' as wCompCName, '' as wAgentCode, r.wAgentCodeIn, '' as wAgentCName, '' as wLvlAgentCode, 
						(CASE WHEN r.wHoldAgentCodeIn is null THEN ra.wLvlAgentCodeIn ELSE r.wHoldAgentCodeIn END), 
						'' as wLvlAgentCName, r.wCurrCode, sum(r.wRolling),
						round((sum(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0)) * isnull(max(cu.wFxRate),1),0) as wComm,
						0 as wDrinkShare, 0 as wDrinkNonShare, 'B'
					From #sRollList_Bonus r
						inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode 
									--AND r.wPlayType=ra.wPlayType And r.wChipCode=ra.wChipCode And r.wCurrCode=ra.wCurrCode
									AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
									AND (ra.wChipCode = '' OR  r.wChipCode = ra.wChipCode ) AND (ra.wCurrCode = '' OR r.wCurrCode = ra.wCurrCode)
									And r.wAgentCodeIn=ra.wAgentCodeIn
						inner Join mCompany m on m.wCompNo = r.wCompNo
						Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
					Where r.wBonusRate_ToHolder >0 And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
					Group by r.wCompNo, r.wAgentCodeIn, (CASE WHEN r.wHoldAgentCodeIn is null THEN ra.wLvlAgentCodeIn ELSE r.wHoldAgentCodeIn END), r.wCurrCode
			--END
			------------------
			-- Commission List Dtl of Bonus Tran's Bonus to Rolling Agent (if Bonus Status is 'P', then store Rolling Agent's bonus to 月結獎金暫存卡)
			-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn And wCondition to 'KEEP'
			Insert into #sCommRtnList
				Select r.wCompNo, '' as wCompCName, '' as wAgentCode, r.wAgentCodeIn, '' as wAgentCName, '' as wLvlAgentCode, r.wAgentCodeIn as wLvlAgentCodeIn, 
					'' as wLvlAgentCName, r.wCurrCode, sum(r.wRolling),
					round((sum(r.wRolling) * isnull(max(r.wBonusRate_ToRollAgent),0)) * isnull(max(cu.wFxRate),1),0) as wComm,
					0 as wDrinkShare, 0 as wDrinkNonShare, 'B'
				From #sRollList_Bonus r
					Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
				Where r.wBonusRate_ToRollAgent >0
				Group by r.wCompNo, r.wAgentCodeIn, r.wCurrCode
			------------------
			--- Get PayBack Bonus which is 扣起at Previous Month
			;With TmpBonusKeepDtl as (
				select wRollTranNo, wYearMth_Create as wYearMth, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU, wAgentCodeIn_Gain 
					From eioubonusDtl Where wStatus='KEEP'
			)
			,TmpBonusRtn as (
				Select rt.wCompNo, bd.wRollTranNo, bd.wYearMth, rr.wRollTypeCode,
						rd.wCurrCode,
						sum(rr.wRollRatio * rd.wFxRateChip) as wRolling,
						sum((CASE WHEN wRollTypeCode = 'C' THEN wCommGain_Cash 
								  WHEN wRollTypeCode = 'I' THEN wCommGain_IOU
								  WHEN wRollTypeCode = 'S' THEN wCommGain_Share 
								  WHEN wRollTypeCode = 'CI' THEN wCommGain_CIOU
							ELSE 0 END)) as wTotCommGain, bd.wAgentCodeIn_Gain, rt.wAgentCodeIn as wAgentCodeIn_Roll, b.wPartialPercentage
					From TmpBonusKeepDtl bd 
						inner join eIOUBonus b on b.wRollTranNo = bd.wRollTranNo
						inner join eRollTranDtl rd on rd.wTranNo = bd.wRollTranNo And rd.wYear+rd.wMonth = bd.wYearMth
						inner join eRolltranDtlRatio rr on rr.wReferRID = rd.RowID
						inner join eRollTran rt on rt.wTranNo = rd.wTranNo
					Where b.wCompleteYear + b.wCompleteMonth = @pYearMth AND ISNULL(rt.wShowType,'') in ('','BX')
					Group by rt.wCompNo, bd.wRollTranNo, bd.wYearMth, rr.wRollTypeCode, b.wPartialPercentage, bd.wAgentCodeIn_Gain, rt.wAgentCodeIn, wPartialPercentage, rd.wCurrCode
			)
			, TmpBonusRtnFinal as (
				Select wCompNo, wRollTranNo, wYearMth, wRollTypeCode, wCurrCode, wRolling, wTotCommGain, wAgentCodeIn_Roll, wAgentCodeIn_Gain as wAgentCodeIn_Gain, wPartialPercentage, 
					isnull(round(wTotCommGain * (wPartialPercentage/100),0), 0) as wAgent_GainComm 
					From TmpBonusRtn
				union all
				Select wCompNo, wRollTranNo, wYearMth, wRollTypeCode, wCurrCode, wRolling, wTotCommGain, wAgentCodeIn_Roll, wAgentCodeIn_Roll as wAgentCodeIn_Gain, 100- wPartialPercentage, 
					isnull(wTotCommGain - round(wTotCommGain * (wPartialPercentage/100),0), 0)  as wAgentRoll_Comm 
					From TmpBonusRtn Where wPartialPercentage !=100
			)
			Insert into #sCommRtnList
				Select r.wCompNo, '' as wCompCName, '' as wAgentCode, r.wAgentCodeIn_Roll, '' as wAgentCName, '' as wLvlAgentCode, r.wAgentCodeIn_Gain as wLvlAgentCodeIn, 
					'' as wLvlAgentCName, r.wCurrCode, sum(r.wRolling),
					sum(isnull(r.wAgent_GainComm, 0)) as wComm,
					0 as wDrinkShare, 0 as wDrinkNonShare, 'B'
				From TmpBonusRtnFinal r
				Group by r.wCompNo, r.wAgentCodeIn_Roll, r.wAgentCodeIn_Gain, r.wCurrCode
			---			
	--Select * from #sIOUBonus
	--Select * from #sRollList_Bonus
	--Select * from #sCommRtnList c Order by c.wCompNo, c.wLvlAgentCodeIn;return; 
		END
	END
	--------------------------------------------------------------------------------------	
	-- Get Rolling Tran
	Insert into #sRolling
		Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wPlayType,''), t.wChipCode, t.wCurrCode,
				--(CASE WHEN t.wCardCode In ('R','RY') THEN 'CNY' ELSE 'HKD' END) as wCurr,				
				sum(
					case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
						isnull(rr.wRollRatio,0) * isnull(rd.wFxRateChip,1)
					else
						isnull(rr.wRollRatio,0)
					end) as wRoll 
			From eRollTranDtl rd
				inner Join eRollTran t on t.wTranNo =rd.wTranNo
				inner Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID		
				inner Join #sSettleItemSetLevel v on v.wAgentCodeIn = t.wAgentCodeIn
				inner Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
			Where rd.wYear = @sYear And rd.wMonth = @sMonth	
					And t.wTranNo Not In (Select wRollTranNo From #sRollList_Bonus)	
					And (@pCompNo = 0 Or rd.wCompNo = @pCompNo)
					AND ISNULL(t.wShowType,'') in ('','BX')
					AND (t.wCurrCode = @pCurrCode or @pCurrCode = '')
			Group by rd.wCompNo, rd.wYear, rd.wMonth, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wPlayType,''), t.wChipCode, t.wCurrCode
				--(CASE WHEN t.wCardCode In ('R','RY') THEN 'CNY' ELSE 'HKD' END) Having sum(isnull(rr.wRollRatio,0)) <>0
--select * from #sRollList_Bonus							
--select * from #sRolling order by wAgentCodeIn, wRollTypeCode
	----------------------------------------------------------------------------------------------------------------------------
	-- Commission List (Normal)
	--IF ((SELECT Count(*) FROM dbo.fnGetManilaLocationGrp() fgmlg WHERE fgmlg.wLocationGrp = @pLocationGrp ) = 0) BEGIN --- 不是馬尼拉
	--	Insert into #sCommRtnList
	--		Select r.wCompNo, '' as wCompCName, '' as wAgentCode, r.wAgentCodeIn, '' as wAgentCName, '' as wLvlAgentCode, ra.wLvlAgentCodeIn, '' as wLvlAgentCName, 
	--				sum(r.wRolling), 
	--				round(sum((isnull(ra.wCommRate,0) * r.wRolling) * 
	--						case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(cu.wFxRate,1) else 1 end),0) as wComm,
	--				round(sum((CASE WHEN m.wDrinkGrp = 0 
	--						THEN (isnull(ra.wDrinkRate,0) * r.wRolling) * 
	--						case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(cu.wFxRate,1) else 1 end ELSE null END)),0) as wDrinkShare,
	--				round(sum((CASE WHEN m.wDrinkGrp = 1 
	--						THEN (isnull(ra.wDrinkRate,0) * r.wRolling) * 
	--						case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(cu.wFxRate,1) else 1 end ELSE null END)),0) as wDrinkNonShare, 'N'
	--			From #sRolling r 
	--				Left Join #sRateList ra on ra.wCompNo=r.wCompNo And ra.wRollTypeCode=r.wRollTypeCode And ra.wAgentCodeIn=r.wAgentCodeIn And r.wCurrCode=ra.wCurrCode			
	--				Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
	--				Left Join mCompany m on m.wCompNo = r.wCompNo
	--			Where ra.wAgentCodeIn is not null
	--			Group by r.wCompNo, r.wAgentCodeIn, ra.wLvlAgentCodeIn
	--END
	--ELSE BEGIN
		Insert into #sCommRtnList
			Select r.wCompNo, '' as wCompCName, '' as wAgentCode, r.wAgentCodeIn, '' as wAgentCName, '' as wLvlAgentCode, ra.wLvlAgentCodeIn, '' as wLvlAgentCName, 
					r.wCurrCode, sum(r.wRolling), 
					round(sum((isnull(ra.wCommRate,0) * r.wRolling) * 
							case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(cu.wFxRate,1) else 1 end),0) as wComm,
					round(sum((CASE WHEN m.wDrinkGrp = 0 
							THEN (isnull(ra.wDrinkRate,0) * r.wRolling) * 
							case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(cu.wFxRate,1) else 1 end ELSE null END)),0) as wDrinkShare,
					round(sum((CASE WHEN m.wDrinkGrp = 1 
							THEN (isnull(ra.wDrinkRate,0) * r.wRolling) * 
							case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(cu.wFxRate,1) else 1 end ELSE null END)),0) as wDrinkNonShare, 'N'
				From #sRolling r 
					Left Join #sRateList ra on ra.wCompNo=r.wCompNo And ra.wRollTypeCode=r.wRollTypeCode
								--AND r.wPlayType=ra.wPlayType And r.wChipCode=ra.wChipCode And r.wCurrCode=ra.wCurrCode
								AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
									AND (ra.wChipCode = '' OR  r.wChipCode = ra.wChipCode ) AND (ra.wCurrCode = '' OR r.wCurrCode = ra.wCurrCode)
								And r.wAgentCodeIn=ra.wAgentCodeIn
					Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
					Left Join mCompany m on m.wCompNo = r.wCompNo
				Where ra.wAgentCodeIn is not null
				Group by r.wCompNo, r.wAgentCodeIn, ra.wLvlAgentCodeIn, r.wCurrCode
	--END
	----------------------------------------------------------------------------------------------------------------------------
	-- Commission List (Total)
	Insert into #sCommRtnList
		Select r.wCompNo, m.wCName, a.wAgentCode, r.wAgentCodeIn, a.wCName as wAgentCName, a1.wAgentCode as wLvlAgentCode, r.wLvlAgentCodeIn, 
				a1.wCName as wLvlAgentCName, r.wOrgCurrCode, sum(r.wRolling), sum(r.wComm), sum(r.wDrinkShare), sum(r.wDrinkNonShare), ''
			From #sCommRtnList r
				Left Join mCompany m on m.wCompNo = r.wCompNo
				Left Join mAgent a on a.wAgentCodeIn = r.wAgentCodeIn
				Left Join mAgent a1 on a1.wAgentCodeIn = r.wLvlAgentCodeIn
			Where r.wType != ''
			Group by r.wCompNo, m.wCName, a.wAgentCode, r.wAgentCodeIn, a.wCName, a1.wAgentCode, r.wLvlAgentCodeIn, a1.wCName, a.wSort1, a.wSort2, a.wSort3, r.wOrgCurrCode
			ORDER BY r.wCompNo, r.wLvlAgentCodeIn, a.wSort1, a.wSort2, a.wSort3, r.wOrgCurrCode
	--
	Delete from #sCommRtnList Where wComm =0 And wDrinkShare = 0 And wDrinkNonShare = 0
   
    Select s.* from #sCommRtnList s left join mCompany m on s.wCompNo = m.wCompNo Where s.wType = '' and (@pLocation ='' or  m.wLocation = @pLocation) and (@pLocationGrp ='' or  m.wLocationGrp = @pLocationGrp)   Order by wSeqNo
spExit:    
	IF OBJECT_ID('tempdb..#sIOUBonus') IS NOT NULL
		DROP TABLE #sIOUBonus
	IF OBJECT_ID('tempdb..#sRollList_Bonus') IS NOT NULL
		DROP TABLE #sRollList_Bonus
	IF OBJECT_ID('tempdb..#sSettleItemSetLevel') IS NOT NULL
		DROP TABLE #sSettleItemSetLevel
	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst
	IF OBJECT_ID('tempdb..#sRolling') IS NOT NULL 
		DROP TABLE #sRolling
	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL 
		DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sCommRtnList') IS NOT NULL 
		DROP TABLE #sCommRtnList
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
    
END
GO
