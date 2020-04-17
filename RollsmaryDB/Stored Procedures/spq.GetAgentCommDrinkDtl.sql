SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCommDrinkDtl]
(
	/*
		exec dbo.spqGetAgentCommDrinkDtl 0, '201502', '2100031025', '', '', '', 'mac01', ''
		exec dbo.spqGetAgentCommDrinkDtl 0, '201503', '2600021201', '', '', '', 'aust01', ''
		exec dbo.spqGetAgentCommDrinkDtl 0, '201302', '1000010180', '', '','','mac01',''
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
AS
BEGIN
	SET NOCOUNT ON;	
	--for wcf
	--declare  @sCommRtnList  table
 --   (	
	--	wSeqNo int identity(1,1),
	--	wCompNo int,
	--	wCompCName nvarchar(30),
	--	wAgentCode varchar(14),
	--  wAgentCodeIn VARCHAR(14),
	--	wAgentCName nvarchar(50),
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleItemSetLevel VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eSettleItemSetLevel';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleItemSetLevel OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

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
		wAgentCName nvarchar(50),
		wLvlAgentCode varchar(14),
		wLvlAgentCodeIn VARCHAR(14),
		wLvlAgentCName nvarchar(30),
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
	SET @sCompGrpID = (Select wValue from dbo.mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
	IF (@pLocation !='' And @pLocationGrp ='') BEGIN
		SET @pLocationGrp = (SELECT top 1 wLocationGrp From dbo.mCompany Where wLocation=@pLocation)
	END
	----
	select @sYear = left(@pYearMth,4)
	select @sMonth = substring(@pYearMth,5,2)
	--SET @sYear = left(@pYearMth ,4);
	--SET @sMonth = substring(@pYearMth,5,2);
	--SET @sLocationGrp = (Select wLocationGrp From mCompany Where wLocation = @pLocation)
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @pLocationGrp)
	SET @sDefaultCurrCode = isnull((Select wCurrCode From dbo.mCompany Where wCompNo = @sDefaultMainCompNo),'HKD');
	--------------------------------------------------------------------------------------	
	--- Get Currency FxRate (default Setting & Period Setting)		
	Insert into #sCurrList
		Select * from dbo.fnGetCurrList('', @sDefaultCurrCode, @pYearMth, '', @pLocationGrp)

	--select * from #sCurrList return;
	--------------------------------------------------------------------------------------
	--- Get LineGrp base on agentCodeIn if @pAgentCodeIn is not empty
	Set @sShowLineGrp = @pShowLineGrp;
	IF @pAgentCodeIn != '' BEGIN
		Select @sShowLineGrp = g.wLineGrp
			From dbo.mAgent m 
			Left join (select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, '')) g on g.wLineGrp In (m.wLineGrp,m.wViewGrp)
		Where m.wAgentCodeIn = @pAgentCodeIn And g.wLineGrp is not null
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
	;WITH cteAllSettleItemSetLevel AS (
	   SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn FROM dbo.eSettleItemSetLevel AS esisl
	   UNION ALL
	   SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn FROM arch.vwSettleItemSetLevel AS vsisl WHERE @sUseArchSettleItemSetLevel = 'Y'
     )
	Insert into #sSettleItemSetLevel
		Select distinct s.wAgentCodeIn From cteAllSettleItemSetLevel s		
			left join dbo.mAgent a on a.wAgentCodeIn=s.wAgentCodeIn	
			Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
		Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth) 
			And (@pAgentCodeIn ='' Or s.wLvlAgentCodeIn = @pAgentCodeIn)
			And (@pDnAgentCodeIn = '' Or s.wAgentCodeIn = @pDnAgentCodeIn)				   
			And ((@sInclude=0 And g.wLineGrp is null) 
						Or (@sInclude=1 And g.wLineGrp is not null))
--select * from #sSettleItemSetLevel
	--------------------------------------------------------------------------------------
	-- Get Commission Rate 
	/***** Remark
		(Cannot call store procedure 3 time)
		eg. spqGetAgentSummary_AmountbyCage -> spqGetAgentCommDrink -> spqGetCommRate will return fail
	******/
	Insert into #sRateList
		Select * from dbo.fnGetCommRateList(@pCompNo, @pYearMth, @pAgentCodeIn, @pDnAgentCodeIn, @pLocationGrp, 'N') ag
	--------------------------------------------------------------------------------------

	;With cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wCompNo, wFxRateChip, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCompNo, wFxRateChip, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	)
	Select rtd.* Into #sAllRollTranDtl
	From cteAllRollTranDtl rtd
	Where rtd.wYear+rtd.wMonth = @pYearMth
	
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
			Select @sHaveBonusIOU = wValue From dbo.mSysTable Where wItemCode = 'IS_SHOW_IOU_MARKER_M'
			IF @sHaveBonusIOU is null begin
				SET @sHaveBonusIOU = 'N'
			END
		end	
		--
		IF @sHaveBonusIOU = 'Y' begin
			-- Get IOU Bonus Tran
			;WITH cteAllIOUBonus AS (
				SELECT RowID, wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wDiffAmt, wCompleteYear, wCompleteMonth FROM dbo.eIOUBonus AS eib WITH (NOLOCK)
				UNION ALL
				SELECT RowID, wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wDiffAmt, wCompleteYear, wCompleteMonth FROM arch.vwIOUBonus AS vib WITH (NOLOCK)
		     ),
			 cteAllRollTran AS
			(
				Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCardCode, wCurrCode, wChipCode, wShowType, wPlayType, wStatus from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
				UNION ALL
				Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCardCode, wCurrCode, wChipCode, wShowType, wPlayType, wStatus from dbo.eRollTran WITH (nolock)
			)
			Insert into #sIOUBonus
				Select b.RowID, b.wRollTranNo, rt.wCompNo, rt.wAgentCodeIn as wRollAgentCodeIn, rt.wCardCode, rt.wStatus, rt.wCurrCode,
					   b.wHoldAgentCodeIn, b.wStatus, b.wPartialPercentage, b.wDiffAmt 
					From cteAllIOUBonus b
						inner join cteAllRollTran rt WITH (NOLOCK) on rt.wTranNo = b.wRollTranNo
						inner Join dbo.mAgent a on a.wAgentCodeIn = rt.wAgentCodeIn
						inner Join #sSettleItemSetLevel v on v.wAgentCodeIn = rt.wAgentCodeIn
					Where ((b.wStatus In ('C', 'I') and b.wCompleteYear = @sYear and b.wCompleteMonth = @sMonth) or b.wStatus = 'P')
						And (@pCompNo = 0 Or rt.wCompNo = @pCompNo) AND ISNULL(rt.wShowType,'') in ('','BX','E')
						And (rt.wCurrCode = @pCurrCode or @pCurrCode = '')
			--------------------------------------------------------------------------------------------------------------
			-- Get Rolling Tran (not Cash Type) (日結M 及 月結M)
			-- 日結M only have 'Gain 現金佣', 月結 have 'Gain 獎金' and 'Gain 現金佣'
			;WITH cteAllRollTran AS
			(
				Select RowID, wTranNo, wCurrCode, wChipCode, wPlayType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
				UNION ALL
				Select RowID, wTranNo, wCurrCode, wChipCode, wPlayType from dbo.eRollTran WITH (nolock)
			),
			cteAllRollTranDtlRatio AS (
			     SELECT ertdr.wRollTypeCode, ertdr.wRollRatio, ertdr.wReferRID FROM dbo.eRollTranDtlRatio AS ertdr
			     UNION ALL
			     SELECT vrtdr.wRollTypeCode, vrtdr.wRollRatio, vrtdr.wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
		     )
			Insert into #sRollList_Bonus
				Select ib.wRollCompNo, ib.wRollTranNo, rd.wYear+rd.wMonth, ib.wRollAgentCodeIn, ib.wRollCardCode, rr.wRollTypeCode, 
					   isnull(rt.wPlayType,''), rt.wChipCode, rt.wCurrCode as wCurrCode, 
					   SUM(rr.wRollRatio * rd.wFxRateChip) as wRolling, 
					   (CASE WHEN ib.wRollCardCode like N'%Z%' THEN 'MONTHLY' ELSE 'NORMAL' END) as wBonusType, ib.wStatus, ib.wRollStatus,
					   max(ib.wRid), MAX(ib.wHoldAgentCodeIn) as wHoldAgentCodeIn, max(ib.wPartialPercentage), max(ib.wBonusRate)/@sBase, 0, 0
				From #sIOUBonus ib
					inner join cteAllRollTran rt WITH (NOLOCK) on rt.wTranNo = ib.wRollTranNo
					inner join #sAllRollTranDtl rd WITH (NOLOCK) on rd.wTranNo = rt.wTranNo
					inner join cteAllRollTranDtlRatio rr on rr.wReferRID=rd.RowID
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
							'' as wLvlAgentCName, sum(r.wRolling), 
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
						inner Join dbo.mCompany m on m.wCompNo = r.wCompNo
						Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
					Group by r.wCompNo, r.wAgentCodeIn, ra.wLvlAgentCodeIn, m.wDrinkGrp

				------------------				
				-- Commission List Dtl of Bonus Tran's Bonus to Holder (if Bonus Status is 'P', then store Holer's bonus to 月結獎金暫存卡)
				-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn
				Insert into #sCommRtnList
					Select r.wCompNo, '' as wCompCName, '' as wAgentCode, r.wAgentCodeIn, '' as wAgentCName, '' as wLvlAgentCode, 
						(CASE WHEN r.wHoldAgentCodeIn is null THEN ra.wLvlAgentCodeIn ELSE r.wHoldAgentCodeIn END), 
						'' as wLvlAgentCName, sum(r.wRolling),
						round((sum(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0)) * isnull(max(cu.wFxRate),1),0) as wComm,
						0 as wDrinkShare, 0 as wDrinkNonShare, 'B'
					From #sRollList_Bonus r
						inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode 
									--AND r.wPlayType=ra.wPlayType And r.wChipCode=ra.wChipCode And r.wCurrCode=ra.wCurrCode
									AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
									AND (ra.wChipCode = '' OR  r.wChipCode = ra.wChipCode ) AND (ra.wCurrCode = '' OR r.wCurrCode = ra.wCurrCode)
									And r.wAgentCodeIn=ra.wAgentCodeIn
						inner Join dbo.mCompany m on m.wCompNo = r.wCompNo
						Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
					Where r.wBonusRate_ToHolder >0 And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
					Group by r.wCompNo, r.wAgentCodeIn, (CASE WHEN r.wHoldAgentCodeIn is null THEN ra.wLvlAgentCodeIn ELSE r.wHoldAgentCodeIn END)
			--END
			------------------
			-- Commission List Dtl of Bonus Tran's Bonus to Rolling Agent (if Bonus Status is 'P', then store Rolling Agent's bonus to 月結獎金暫存卡)
			-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn And wCondition to 'KEEP'
			Insert into #sCommRtnList
				Select r.wCompNo, '' as wCompCName, '' as wAgentCode, r.wAgentCodeIn, '' as wAgentCName, '' as wLvlAgentCode, r.wAgentCodeIn as wLvlAgentCodeIn, 
					'' as wLvlAgentCName, sum(r.wRolling),
					round((sum(r.wRolling) * isnull(max(r.wBonusRate_ToRollAgent),0)) * isnull(max(cu.wFxRate),1),0) as wComm,
					0 as wDrinkShare, 0 as wDrinkNonShare, 'B'
				From #sRollList_Bonus r
					Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
				Where r.wBonusRate_ToRollAgent >0
				Group by r.wCompNo, r.wAgentCodeIn
			------------------
			--- Get PayBack Bonus which is 扣起at Previous Month
			;With cteAllIOUBonusDtl AS (
				    SELECT RowID, wRollTranNo, wYearMth_Create, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU,
					wStatus, wAgentCodeIn_Gain
					FROM dbo.eIOUBonusDtl AS eibd
				    UNION ALL
				    SELECT RowID, wRollTranNo, wYearMth_Create, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU,
					wStatus, wAgentCodeIn_Gain 
					FROM arch.vwIOUBonusDtl AS vibd WHERE @sUseArchRollTran = 'Y'
			),TmpBonusKeepDtl as (
				select cteAllIOUBonusDtl.wRollTranNo, cteAllIOUBonusDtl.wYearMth_Create as wYearMth, cteAllIOUBonusDtl.wCommGain_Cash, cteAllIOUBonusDtl.wCommGain_IOU, cteAllIOUBonusDtl.wCommGain_Share, cteAllIOUBonusDtl.wCommGain_CIOU, cteAllIOUBonusDtl.wAgentCodeIn_Gain 
					From cteAllIOUBonusDtl Where cteAllIOUBonusDtl.wStatus='KEEP'
			),
			cteAllIOUBonus AS (
				SELECT wPartialPercentage, wRollTranNo, wCompleteYear, wCompleteMonth FROM dbo.eIOUBonus AS eib WITH (NOLOCK)
				UNION ALL
				SELECT wPartialPercentage, wRollTranNo, wCompleteYear, wCompleteMonth FROM arch.vwIOUBonus AS vib WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
		     ),
			 cteAllRollTran AS
			(
				Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode, wChipCode, wShowType, wPlayType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
				UNION ALL
				Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode, wChipCode, wShowType, wPlayType from dbo.eRollTran WITH (nolock)
			),
			cteAllRollTranDtlRatio AS (
			     SELECT ertdr.wRollTypeCode, ertdr.wRollRatio, ertdr.wReferRID FROM dbo.eRollTranDtlRatio AS ertdr
			     UNION ALL
			     SELECT vrtdr.wRollTypeCode, vrtdr.wRollRatio, vrtdr.wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
		     )
			,TmpBonusRtn as (
				Select rt.wCompNo, bd.wRollTranNo, bd.wYearMth, rr.wRollTypeCode,
						sum(rr.wRollRatio * rd.wFxRateChip) as wRolling,
						sum((CASE WHEN rr.wRollTypeCode = 'C' THEN bd.wCommGain_Cash 
								  WHEN rr.wRollTypeCode = 'I' THEN bd.wCommGain_IOU
								  WHEN rr.wRollTypeCode = 'S' THEN bd.wCommGain_Share 
								  WHEN rr.wRollTypeCode = 'CI' THEN bd.wCommGain_CIOU
							ELSE 0 END)) as wTotCommGain, bd.wAgentCodeIn_Gain, rt.wAgentCodeIn as wAgentCodeIn_Roll, b.wPartialPercentage
					From TmpBonusKeepDtl bd 
						inner join cteAllIOUBonus b on b.wRollTranNo = bd.wRollTranNo
						inner join #sAllRollTranDtl rd WITH (NOLOCK) on rd.wTranNo = bd.wRollTranNo And rd.wYear+rd.wMonth = bd.wYearMth
						inner join cteAllRollTranDtlRatio rr on rr.wReferRID = rd.RowID
						inner join cteAllRollTran rt WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
					Where b.wCompleteYear + b.wCompleteMonth = @pYearMth AND ISNULL(rt.wShowType,'') in ('','BX','E')
					Group by rt.wCompNo, bd.wRollTranNo, bd.wYearMth, rr.wRollTypeCode, b.wPartialPercentage, bd.wAgentCodeIn_Gain, rt.wAgentCodeIn, b.wPartialPercentage
			)
			, TmpBonusRtnFinal as (
				Select TmpBonusRtn.wCompNo, TmpBonusRtn.wRollTranNo, TmpBonusRtn.wYearMth, TmpBonusRtn.wRollTypeCode, TmpBonusRtn.wRolling, TmpBonusRtn.wTotCommGain, TmpBonusRtn.wAgentCodeIn_Roll, TmpBonusRtn.wAgentCodeIn_Gain as wAgentCodeIn_Gain, TmpBonusRtn.wPartialPercentage, 
					isnull(round(TmpBonusRtn.wTotCommGain * (TmpBonusRtn.wPartialPercentage/100),0), 0) as wAgent_GainComm 
					From TmpBonusRtn
				union all
				Select TmpBonusRtn.wCompNo, TmpBonusRtn.wRollTranNo, TmpBonusRtn.wYearMth, TmpBonusRtn.wRollTypeCode, TmpBonusRtn.wRolling, TmpBonusRtn.wTotCommGain, TmpBonusRtn.wAgentCodeIn_Roll, TmpBonusRtn.wAgentCodeIn_Roll as wAgentCodeIn_Gain, 100- TmpBonusRtn.wPartialPercentage, 
					isnull(TmpBonusRtn.wTotCommGain - round(TmpBonusRtn.wTotCommGain * (TmpBonusRtn.wPartialPercentage/100),0), 0)  as wAgentRoll_Comm 
					From TmpBonusRtn Where TmpBonusRtn.wPartialPercentage !=100
			)
			Insert into #sCommRtnList
				Select r.wCompNo, '' as wCompCName, '' as wAgentCode, r.wAgentCodeIn_Roll, '' as wAgentCName, '' as wLvlAgentCode, r.wAgentCodeIn_Gain as wLvlAgentCodeIn, 
					'' as wLvlAgentCName, sum(r.wRolling),
					sum(isnull(r.wAgent_GainComm, 0)) as wComm,
					0 as wDrinkShare, 0 as wDrinkNonShare, 'B'
				From TmpBonusRtnFinal r
				Group by r.wCompNo, r.wAgentCodeIn_Roll, r.wAgentCodeIn_Gain
			---			
	--Select * from #sIOUBonus
	--Select * from #sRollList_Bonus
	--Select * from #sCommRtnList c Order by c.wCompNo, c.wLvlAgentCodeIn;return; 
		END
	END
	--------------------------------------------------------------------------------------	
	-- Get Rolling Tran
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wPlayType, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wPlayType, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wYear, wMonth, wCompNo, wFxRateChip from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wYear, wMonth, wCompNo, wFxRateChip from dbo.eRollTranDtl WITH (nolock)
	),
	cteAllRollTranDtlRatio AS (
	    SELECT ertdr.wRollTypeCode, ertdr.wRollRatio, ertdr.wReferRID FROM dbo.eRollTranDtlRatio AS ertdr
	    UNION ALL
	    SELECT vrtdr.wRollTypeCode, vrtdr.wRollRatio, vrtdr.wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
     )
	Insert into #sRolling
		Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wPlayType,''), t.wChipCode, t.wCurrCode,
				--(CASE WHEN t.wCardCode In ('R','RY') THEN 'CNY' ELSE 'HKD' END) as wCurr,				
				sum(
					case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
						isnull(rr.wRollRatio,0) * isnull(rd.wFxRateChip,1)
					else
						isnull(rr.wRollRatio,0)
					end) as wRoll 
			From cteAllRollTranDtl rd WITH (NOLOCK)
				inner Join cteAllRollTran t WITH (NOLOCK) on t.wTranNo =rd.wTranNo
				inner Join cteAllRollTranDtlRatio rr on rr.wReferRID = rd.RowID		
				inner Join #sSettleItemSetLevel v on v.wAgentCodeIn = t.wAgentCodeIn
				inner Join dbo.mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
			Where rd.wYear = @sYear And rd.wMonth = @sMonth	
					And t.wTranNo Not In (Select wRollTranNo From #sRollList_Bonus)	
					And (@pCompNo = 0 Or rd.wCompNo = @pCompNo)
					AND ISNULL(t.wShowType,'') in ('','BX','E')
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
					sum(r.wRolling), 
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
					Left Join dbo.mCompany m on m.wCompNo = r.wCompNo
				Where ra.wAgentCodeIn is not null
				Group by r.wCompNo, r.wAgentCodeIn, ra.wLvlAgentCodeIn
	--END
	----------------------------------------------------------------------------------------------------------------------------
	-- Commission List (Total)
	Insert into #sCommRtnList
		Select r.wCompNo, m.wCName, a.wAgentCode, r.wAgentCodeIn, a.wCName as wAgentCName, a1.wAgentCode as wLvlAgentCode, r.wLvlAgentCodeIn, 
				a1.wCName as wLvlAgentCName, sum(r.wRolling), sum(r.wComm), sum(r.wDrinkShare), sum(r.wDrinkNonShare), ''
			From #sCommRtnList r
				Left Join dbo.mCompany m on m.wCompNo = r.wCompNo
				Left Join dbo.mAgent a on a.wAgentCodeIn = r.wAgentCodeIn
				Left Join dbo.mAgent a1 on a1.wAgentCodeIn = r.wLvlAgentCodeIn
			Where r.wType != ''
			Group by r.wCompNo, m.wCName, a.wAgentCode, r.wAgentCodeIn, a.wCName, a1.wAgentCode, r.wLvlAgentCodeIn, a1.wCName, a.wSort1, a.wSort2, a.wSort3 
			ORDER BY r.wCompNo, r.wLvlAgentCodeIn, a.wSort1, a.wSort2, a.wSort3
	--
	Delete from #sCommRtnList Where wComm =0 And wDrinkShare = 0 And wDrinkNonShare = 0
   
    Select s.* from #sCommRtnList s left join dbo.mCompany m on s.wCompNo = m.wCompNo Where s.wType = '' and (@pLocation ='' or  m.wLocation = @pLocation) and (@pLocationGrp ='' or  m.wLocationGrp = @pLocationGrp)   Order by s.wSeqNo
    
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
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
END
GO
