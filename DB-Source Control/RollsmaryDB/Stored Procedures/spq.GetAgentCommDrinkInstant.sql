SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCommDrinkInstant]
(
	/*
		---
		*** @pIncludeExp, @pIncludeBFDrink - For RollsMary 即出 ONLY
		------------------------------------------------------------------------------------------------
		exec spq.GetAgentCommDrink 0, '201302', '7000013892', '', 'Y', 'Y', 'Y', '', 'mac01'
		exec spq.GetAgentCommDrink 0, '201302', '7000013892', '', 'N', 'Y', 'Y', '', 'mac01'
		---		
		exec spq.GetAgentCommDrink 0, '201302', '7000013892', '7000013892', 'Y', 'Y', 'Y', '', 'mac01'
		exec spq.GetAgentCommDrink 0, '201302', '1000010180', '', 'Y', 'Y', 'Y', '', 'mac01'
		exec spq.GetAgentCommDrinkInstant 0,'', '201610', '1000010180', '1000010180', 'Y', 'Y', 'Y', '', 'mac01'
		exec spq.GetAgentCommDrink 0, '201302', '1000010180', '1000010180', 'N', 'Y', 'Y', '', 'mac01'
		exec spq.GetAgentCommDrink 0, '201410', '1000036007', '1000036007', 'N', 'Y', 'Y', '', 'mac01'	-- ZA
		exec spq.GetAgentCommDrink 0, '201410', '1000019207', '1000019207', 'N', 'Y', 'Y', '', 'mac01'	-- V	
		---		
		exec spqGetAgentCommDrink 0, '201302', '1000010180', '', 'Y', 'Y', 'Y', '', 'aust01'
		exec spqGetAgentCommDrink 0, '201302', '1000010180', '', 'N', 'Y', 'Y', '', 'aust01'
		exec spqGetAgentCommDrink 0, '201302', '1000010180', '1000010180', 'Y', 'Y', 'Y', '', 'aust01'		
	*/
	@pCompNo int
	,@pCageCodeIn varchar(14)
	,@pYearMth varchar(6)
	,@pAgentCodeIn varchar(14)
	,@pDnAgentCodeIn varchar(14) = ''	
	,@pIncludeCommDrink varchar(1)='Y'
	,@pIncludeExp varchar(1)
	,@pIncludeBFDrink varchar(1) = 'Y'
	,@pShowLineGrp varchar(10) =''		-- this field use for show all (when @pAgentCodeIn is empty), Get LineGrp base on agentCodeIn if @pAgentCodeIn is not empty
	,@pLocationGrp varchar(15) =''
	,@pCurrCode varchar(3) = ''
)
AS
BEGIN
	SET NOCOUNT ON;	
	/*
 DECLARE @sRtnLst TABLE
    (
    	wCompNo				int,
		wCageCodeIn			VARCHAR(14), 
		wAgentCode			VARCHAR(20),	
		wAgentCode_Display	NVARCHAR(20),	
		wAgentCodeIn		VARCHAR(14),	
		wComm				NUMERIC(18,4) default 0,
		wBFDrinkNonShare	NUMERIC(18,4) default 0,
		wDrinkShare			NUMERIC(18,4) default 0,
		wDrinkNonShare		NUMERIC(18,4) default 0,
		wExpense			NUMERIC(18,4) default 0,
		wExpenseC			NUMERIC(18,4) default 0
	);
	SELECT * FROM @sRtnLst;return;
--*/

	--SET TRANSACTION ISOLATION LEVEL Read uncommitted
	Create table #sSettleItemSetLevel
    (
    	wAgentCodeIn varchar(14)
		UNIQUE Clustered (wAgentCodeIn)
    );
	Create table #sLineGrpLst
	(
		wLineGrp nvarchar(10)
	);
	Create table #sRolling
    (
    	wCompNo int,
		wCageCodeIn varchar(14),
    	wAgentCodeIn varchar(14),
		wRollTypeCode varchar(10),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurrCode varchar(3),
		wRolling NUMERIC(22,4) default 0
    );	  
    Create table #sRateList
    (
		wCompNo int,
		wCageCodeIn varchar(14),
    	wRollTypeCode varchar(10),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurrCode varchar(3),
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wCommRate NUMERIC(18,4) default 0,
		wDrinkRate NUMERIC(18,4) default 0
    );	    
    Create table #sBFDrinkList
    (
		wCompNo int,
		wCageCodeIn varchar(14),
		wAgentCodeIn varchar(14),
		wBFRid bigint,
		wBFDrinkShare NUMERIC(18,4) default 0,
		wBFDrinkNonShare NUMERIC(18,4) default 0,
		wDrinkGrp int
    );
    Create table #sCommRtnList 
    (	
		wCompNo int,
		wCageCodeIn varchar(14),
		wAgentCode nvarchar(20),		
    	wLvlAgentCodeIn varchar(14),
    	wComm NUMERIC(18,4) default 0,
    	wBFDrinkShare NUMERIC(18,4) default 0,
    	wBFDrinkNonShare NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,
    	wExpense NUMERIC(18,4) default 0,
    	wExpenseC NUMERIC(18,4) default 0,
		wType varchar(1)
    );
    Create table #sCurrList 
    (	
		wCurr varchar(3),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wToCurr varchar(3),
    );
	Create table #sRollList_Bonus
	(	
		wCompNo int,   
		wCageCodeIn varchar(14),
		wRollTranNo varchar(14),
		wYearMth varchar(6),
		wAgentCodeIn varchar(14),
		wCardCode varchar(5),
		wRollTypeCode varchar(10),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurrCode varchar(3),		
		wRolling NUMERIC(18,4) default 0,        
		wBonusType varchar(10), -- NORMAL, MONTHLY (月結M)
		wBonusStatus varchar(1), -- Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]
		wRollStatus varchar(1), -- O - 未離場, C - 離場		
		wBonusRid bigint null,
		wHoldAgentCodeIn varchar(14), 
		wPartialPercentage numeric(16,6) null default 0,        
		wBonusRate numeric(18,6) null default 0,
		wBonusRate_ToHolder numeric(18,6) null default 0,
		wBonusRate_ToRollAgent numeric(18,6) null default 0,
	);
    CREATE TABLE #sLocCompList 
    (
    	wCompNo int
		,wCageCodeIn varchar(14)
    );
    --------------------------------------------------------------------------------------		
    Declare @sYear varchar(4), @sMonth varchar(2), @sDefaltMainCompNo int, @sDefaultCurrCode varchar(3)
    Declare @sPrvYearMth varchar(6), @sPrvMthEndExist varchar(1), @sShowLineGrp nvarchar(10), @sCompGrpID nvarchar(50)
	Declare @sInclude smallint, @sBase int, @sIsOversea varchar(1)
	Declare @sLocationGrpSet varchar(100)
	SET @sBase = 10000;
	SET @sCompGrpID = (Select wValue from dbo.mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);	
	SET @sDefaltMainCompNo = dbo.fnGetMainCompNo(null, @pLocationGrp)
	SET @sDefaultCurrCode = isnull((Select wCurrCode From dbo.mCompany Where wCompNo = @sDefaltMainCompNo),'HKD');
	SET @sIsOversea = dbo.fnIsOverseaLocation(null, @pLocationGrp);	-- if oversea, Rolling and expense need not filter the yearMth	
	
	Select @sLocationGrpSet=wOptType from dbo.mSettleInstantSet where wType='LocationGrpSet'
	--------------------------------------------------------------------------------------
	-- Get Comp List
	IF (@pCompNo = 0)
	BEGIN
		SET @sDefaultCurrCode = (CASE WHEN @pLocationGrp ='' THEN '' ELSE @sDefaultCurrCode END);
		--Insert into #sLocCompList 
		--	Select wCompNo From mCompany Where (@pLocationGrp = '' Or wLocationGrp=@pLocationGrp)
		Insert into #sLocCompList (wCompNo, wCageCodeIn)
			Select 
				c.wCompNo, cg.wCageCodeIn
			from 
				dbo.mCompany c
			inner join dbo.mCage cg
			ON c.wCompNo = cg.wCompNo
				
			where 
				(@pLocationGrp = '' Or c.wLocationGrp=@pLocationGrp or 
							(@sLocationGrpSet like '%'+c.wLocationGrp+'%' and @sLocationGrpSet like '%'+@pLocationGrp+'%'))
	END
	ELSE
	BEGIN
		Insert into #sLocCompList (wCompNo, wCageCodeIn) Select @pCompNo, @pCageCodeIn
	END
	--------------------------------------------------------------------------------------	
	--- Get Currency FxRate (default Setting & Period Setting)		
	Insert into #sCurrList		
		Select * from dbo.fnGetCurrList('', @sDefaultCurrCode, @pYearMth, '', @pLocationGrp)
	--------------------------------------------------------------------------------------
	--- Get LineGrp base on agentCodeIn if @pAgentCodeIn is not empty
	Set @sShowLineGrp = @pShowLineGrp;
	IF @pAgentCodeIn != '' BEGIN
		Select @sShowLineGrp = g.wLineGrp
			From dbo.mAgent m 
			Left join (select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)) g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
		Where m.wAgentCodeIn = @pAgentCodeIn And g.wLineGrp is not null
		IF (@sShowLineGrp is null) begin
			Set @sShowLineGrp = '';
		end
	END
	--------------------------------------------------------------------------------------
	-- All Roll Tran Data

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleItemSetLevel VARCHAR(1),
				@sUseArchExpTran VARCHAR(1),
				@sUseArchSettleTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eSettleItemSetLevel';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleItemSetLevel OUTPUT;	--varchar(1)

		SET @sTable = 'eExpTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wShowType, wPlayType, wStatus from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wCardCode, wCurrCode, wChipCode, wShowType, wPlayType, wStatus from dbo.eRollTran WITH (nolock)
	),
	cteAllIOUBonus AS (
	   SELECT wRollTranNo, wStatus, wCompleteYear, wCompleteMonth FROM dbo.eIOUBonus AS eib WITH (NOLOCK)
	   UNION ALL
	   SELECT wRollTranNo, wStatus, wCompleteYear, wCompleteMonth FROM arch.vwIOUBonus AS vib WITH (NOLOCK)
			     )
	Select rt.* Into #sAllRollTran
	From cteAllIOUBonus b
	Inner Join cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo = b.wRollTranNo
	Where ((b.wStatus In ('C', 'I') and b.wCompleteYear = @sYear and b.wCompleteMonth = @sMonth) 					
							OR b.wStatus = 'P')
						AND ISNULL(rt.wShowType,'') in ('','BX','BG','E','BE')

	;With cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wCompNo, wFxRateChip, wCurrCode, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCompNo, wFxRateChip, wCurrCode, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	)
	Select rtd.* Into #sAllRollTranDtl
	From cteAllRollTranDtl rtd
	Where rtd.wYear+rtd.wMonth = @pYearMth
	
	--------------------------------------------------------------------------------------
--Select @sShowLineGrp;return;
	----------------------------------------------------------------------------------------------------------------------------------------
	--- Include Commission And Drink @pIncludeCommDrink
	----------------------------------------------------------------------------------------------------------------------------------------
	IF (@pIncludeCommDrink = 'Y') BEGIN
		--- Get LineGrp List
		IF (@sShowLineGrp = '')
		BEGIN
			SET @sInclude = 0;
			INSERT INTO #sLineGrpLst
				Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '';	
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
				Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp,a.wViewGrp)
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
		Insert into #sRateList
			Select * from dbo.fnGetCommRateList(@pCompNo, @pYearMth, @pAgentCodeIn, @pDnAgentCodeIn, @pLocationGrp, 'N') ag
		--------------------------------------------------------------------------------------
		IF (@sCompGrpID = 'SUNCITY' And @sShowLineGrp = '') begin		
			-- Create Temp Table
			Create table #sIOUBonus
			(	            
				wRid bigint not null,
				wRollTranNo varchar(14), 
				wRollCompNo int,
				wRollCageCodeIn varchar(14),
				wRollAgentCodeIn varchar(14), 
				wRollCardCode varchar(5), 
				wRollStatus varchar(2), 
				wRollCurrCode varchar(3), 
				wHoldAgentCodeIn varchar(14), 
				wStatus varchar(2),
				wPartialPercentage numeric(16,6) null default 0,
				wBonusRate numeric(18,6) null default 0
				UNIQUE Clustered (wRollTranNo)
			);		
			----------------------------------------------------------------------------------------
			-- Bonus Rolling And 未離場 Rolling
			Declare @sHaveBonusIOU varchar(1)
			SET @sHaveBonusIOU = 'N'
			IF (@sShowLineGrp = '') begin -- for SunCity only
				Select @sHaveBonusIOU = wValue From dbo.mSysTable Where wItemCode = 'IS_SHOW_IOU_MARKER_M'
				IF @sHaveBonusIOU is null begin
					SET @sHaveBonusIOU = 'N'
				END
			END
			--			
			IF @sHaveBonusIOU = 'Y' begin
				-- Get IOU Bonus Tran
				WITH cteAllIOUBonus AS (
				    SELECT RowID, wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wDiffAmt, wCompleteYear, wCompleteMonth FROM dbo.eIOUBonus AS eib WITH (NOLOCK)
				    UNION ALL
				    SELECT RowID, wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wDiffAmt, wCompleteYear, wCompleteMonth FROM arch.vwIOUBonus AS vib WITH (NOLOCK)
			     )
				Insert into #sIOUBonus
					Select b.RowID, b.wRollTranNo, rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn as wRollAgentCodeIn, rt.wCardCode, rt.wStatus, rt.wCurrCode,
						   b.wHoldAgentCodeIn, b.wStatus, b.wPartialPercentage, b.wDiffAmt 
						From cteAllIOUBonus b
							inner join #sAllRollTran rt WITH (NOLOCK) on rt.wTranNo = b.wRollTranNo
							inner Join dbo.mAgent a WITH (NOLOCK) on a.wAgentCodeIn = rt.wAgentCodeIn
							inner Join #sSettleItemSetLevel v on v.wAgentCodeIn = rt.wAgentCodeIn	
							inner join #sLocCompList c on c.wCompNo = rt.wCompNo And c.wCageCodeIn = rt.wCageCodeIn					
							--Left Join #sLineGrpLst g on g.wLineGrp = a.wLineGrp
						Where ((b.wStatus In ('C', 'I') and b.wCompleteYear = @sYear and b.wCompleteMonth = @sMonth) 					
								OR b.wStatus = 'P')
							AND ISNULL(rt.wShowType,'') in ('','BX','E')
							AND (rt.wCurrCode = @pCurrCode or @pCurrCode = '')
							--And (@pAgentCodeIn = '' Or v.wAgentCodeIn = rt.wAgentCodeIn)
							--And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))			
				--------------------------------------------------------------------------------------------------------------
				-- Get Rolling Tran (not Cash Type) (日結M 及 月結M)
				-- 日結M only have 'Gain 現金佣', 月結 have 'Gain 獎金' and 'Gain 現金佣'
				;WITH cteAllRollTranDtlRatio AS (
				    SELECT ertdr.wRollTypeCode, ertdr.wRollRatio, ertdr.wReferRID FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
				    UNION ALL
				    SELECT vrtdr.wRollTypeCode, vrtdr.wRollRatio, vrtdr.wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			     )
				Insert into #sRollList_Bonus
					Select ib.wRollCompNo, ib.wRollCageCodeIn, ib.wRollTranNo, rd.wYear+rd.wMonth, ib.wRollAgentCodeIn, ib.wRollCardCode, rr.wRollTypeCode, 
							isnull(rt.wPlayType,''), rt.wChipCode, rt.wCurrCode as wCurrCode, 
							SUM(
								case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
									rr.wRollRatio * rd.wFxRateChip
								else
									rr.wRollRatio
								end
							) as wRolling,
						   (CASE WHEN ib.wRollCardCode like N'%Z%' THEN 'MONTHLY' ELSE 'NORMAL' END) as wBonusType, ib.wStatus, ib.wRollStatus,
						   max(ib.wRid), MAX(ib.wHoldAgentCodeIn) as wHoldAgentCodeIn, max(ib.wPartialPercentage), max(ib.wBonusRate)/@sBase, 0, 0
					From #sIOUBonus ib
						inner join #sAllRollTran rt on rt.wTranNo = ib.wRollTranNo
						inner join #sAllRollTranDtl rd WITH (NOLOCK) on rd.wTranNo = ib.wRollTranNo
						inner join cteAllRollTranDtlRatio rr on rr.wReferRID=rd.RowID
						inner join dbo.mCompany mc on mc.wCompNo = rt.wCompNo
						inner join dbo.mCage cg on cg.wCageCodeIn = rt.wCageCodeIn
					Where 
						rd.wYear+rd.wMonth = @pYearMth
						and (rd.wCurrCode = @pCurrCode or @pCurrCode = '')
						and (mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
					Group by ib.wRollCompNo, ib.wRollCageCodeIn, ib.wRollTranNo, rd.wYear, rd.wMonth, ib.wRollAgentCodeIn, ib.wRollCardCode, rr.wRollTypeCode, isnull(rt.wPlayType,''),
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
				--		Select r.wCompNo, '', ra.wLvlAgentCodeIn, 
				--			round((sum(r.wRolling) * (isnull(max(ra.wCommRate),0)-(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN max(isnull(r.wBonusRate,0)) ELSE 0 END))) * 
				--				case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(max(cu.wFxRate),1) else 1 end ,0) as wComm, 
				--			0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
				--			round((sum((CASE WHEN m.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)) * 
				--				case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(max(cu.wFxRate),1) else 1 end ,0) as wDrinkShare,
				--			round((sum((CASE WHEN m.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)) * 
				--				case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(max(cu.wFxRate),1) else 1 end ,0) as wDrinkNonShare,	
				--			0 as wExpense, 0 as wExpenseC, 'B'
				--		From #sRollList_Bonus r
				--			inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn And r.wCurrCode=ra.wCurrCode
				--			inner Join mCompany m on m.wCompNo = r.wCompNo
				--			Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
				--		where (r.wCurrCode = @pCurrCode or @pCurrCode = '')
				--		Group by r.wCompNo, r.wAgentCodeIn, ra.wLvlAgentCodeIn, m.wDrinkGrp
				--	------------------
				--	-- Commission List Dtl of Bonus Tran's Bonus to Holder (if Bonus Status is 'P', then store Holer's bonus to 月結獎金暫存卡)
				--	-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn
				--	Insert into #sCommRtnList
				--		Select r.wCompNo, '', (CASE WHEN r.wHoldAgentCodeIn is null THEN ra.wLvlAgentCodeIn ELSE r.wHoldAgentCodeIn END),
				--			round((sum(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0)) * 
				--				case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(max(cu.wFxRate),1) else 1 end ,0) as wComm,
				--			0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
				--			0 as wDrinkShare, 0 as wDrinkNonShare,
				--			0 as wExpense, 0 as wExpenseC, 'B'
				--		From #sRollList_Bonus r
				--			inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn And r.wCurrCode=ra.wCurrCode
				--			inner Join mCompany m on m.wCompNo = r.wCompNo
				--			Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
				--		Where r.wBonusRate_ToHolder >0 And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
				--			and (r.wCurrCode = @pCurrCode or @pCurrCode = '')
				--		Group by r.wCompNo, (CASE WHEN r.wHoldAgentCodeIn is null THEN ra.wLvlAgentCodeIn ELSE r.wHoldAgentCodeIn END)
				--END
				--ELSE BEGIN
					Insert into #sCommRtnList
						Select r.wCompNo, r.wCageCodeIn, '', ra.wLvlAgentCodeIn, 
							round((sum(r.wRolling) * (isnull(max(ra.wCommRate),0)-(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN max(isnull(r.wBonusRate,0)) ELSE 0 END))) * 
								case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(max(cu.wFxRate),1) else 1 end ,0) as wComm, 
							0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
							round((sum((CASE WHEN m.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)) * 
								case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(max(cu.wFxRate),1) else 1 end ,0) as wDrinkShare,
							round((sum((CASE WHEN m.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)) * 
								case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(max(cu.wFxRate),1) else 1 end ,0) as wDrinkNonShare,	
							0 as wExpense, 0 as wExpenseC, 'B'
						From #sRollList_Bonus r
							inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wCageCodeIn = ra.wCageCodeIn
										And r.wRollTypeCode=ra.wRollTypeCode 
										--AND r.wPlayType=ra.wPlayType And r.wChipCode=ra.wChipCode And r.wCurrCode=ra.wCurrCode
										AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
									AND (ra.wChipCode = '' OR  r.wChipCode = ra.wChipCode ) AND (ra.wCurrCode = '' OR r.wCurrCode = ra.wCurrCode)
										And r.wAgentCodeIn=ra.wAgentCodeIn
							inner Join dbo.mCompany m on m.wCompNo = r.wCompNo
							inner Join dbo.mCage cg on cg.wCageCode = r.wCageCodeIn
							Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
						where (r.wCurrCode = @pCurrCode or @pCurrCode = '')
						Group by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, ra.wLvlAgentCodeIn, m.wDrinkGrp
					------------------
					-- Commission List Dtl of Bonus Tran's Bonus to Holder (if Bonus Status is 'P', then store Holer's bonus to 月結獎金暫存卡)
					-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn
					Insert into #sCommRtnList
						Select r.wCompNo, r.wCageCodeIn, '', (CASE WHEN r.wHoldAgentCodeIn is null THEN ra.wLvlAgentCodeIn ELSE r.wHoldAgentCodeIn END),
							round((sum(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0)) * 
								case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(max(cu.wFxRate),1) else 1 end ,0) as wComm,
							0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
							0 as wDrinkShare, 0 as wDrinkNonShare,
							0 as wExpense, 0 as wExpenseC, 'B'
						From #sRollList_Bonus r
							inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wCageCodeIn = ra.wCageCodeIn
									And r.wRollTypeCode=ra.wRollTypeCode 
										--AND r.wPlayType=ra.wPlayType And r.wChipCode=ra.wChipCode And r.wCurrCode=ra.wCurrCode
									AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
									AND (ra.wChipCode = '' OR  r.wChipCode = ra.wChipCode ) AND (ra.wCurrCode = '' OR r.wCurrCode = ra.wCurrCode)
									And r.wAgentCodeIn=ra.wAgentCodeIn
							inner Join dbo.mCompany m on m.wCompNo = r.wCompNo
							Inner Join dbo.mCage cg on cg.wCageCodeIn = r.wCageCodeIn
							Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
						Where r.wBonusRate_ToHolder >0 And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
							and (r.wCurrCode = @pCurrCode or @pCurrCode = '')
						Group by r.wCompNo, r.wCageCodeIn, (CASE WHEN r.wHoldAgentCodeIn is null THEN ra.wLvlAgentCodeIn ELSE r.wHoldAgentCodeIn END)
				--END
				------------------
				-- Commission List Dtl of Bonus Tran's Bonus to Rolling Agent (if Bonus Status is 'P', then store Rolling Agent's bonus to 月結獎金暫存卡)
				-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn And wCondition to 'KEEP'
				Insert into #sCommRtnList
					Select r.wCompNo, r.wCageCodeIn, '', r.wAgentCodeIn,
						round((sum(r.wRolling) * isnull(max(r.wBonusRate_ToRollAgent),0)) * 
							case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(max(cu.wFxRate),1) else 1 end ,0) as wComm,
						0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
						0 as wDrinkShare, 0 as wDrinkNonShare,
						0 as wExpense, 0 as wExpenseC, 'B'
					From #sRollList_Bonus r
						Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
					Where r.wBonusRate_ToRollAgent >0
						and (r.wCurrCode = @pCurrCode or @pCurrCode = '')
					Group by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn
				------------------
				--- Get PayBack Bonus which is 扣起at Previous Month
				;With cteAllIOUBonusDtl AS (
				    SELECT RowID, wRollTranNo, wYearMth_Create, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU,
					wAgentCodeIn_Gain, wCompNo, wStatus
					FROM dbo.eIOUBonusDtl AS eibd
				    UNION ALL
				    SELECT RowID, wRollTranNo, wYearMth_Create, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU,
					wAgentCodeIn_Gain, wCompNo, wStatus 
					FROM arch.vwIOUBonusDtl AS vibd WHERE @sUseArchRollTran = 'Y'
				), TmpBonusKeepDtl as (
					select b.wRollTranNo, b.wYearMth_Create as wYearMth, b.wCommGain_Cash, b.wCommGain_IOU, b.wCommGain_Share, b.wCommGain_CIOU, b.wAgentCodeIn_Gain 
						From cteAllIOUBonusDtl b inner join #sLocCompList c on c.wCompNo = b.wCompNo -- And c.wCageCodeIn = b.wCageCodeIn
						Where b.wStatus='KEEP'
				)
				,cteAllIOUBonus AS (
				    SELECT wPartialPercentage, wRollTranNo, wCompleteYear, wCompleteMonth FROM dbo.eIOUBonus AS eib WITH (NOLOCK)
				    UNION ALL
				    SELECT wPartialPercentage, wRollTranNo, wCompleteYear, wCompleteMonth FROM arch.vwIOUBonus AS vib WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			     ),
				cteAllRollTranDtlRatio AS (
				    SELECT ertdr.wRollTypeCode, ertdr.wRollRatio, ertdr.wReferRID FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
				    UNION ALL
				    SELECT vrtdr.wRollTypeCode, vrtdr.wRollRatio, vrtdr.wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			     )
				,TmpBonusRtn as (
					Select rt.wCompNo, rt.wCageCodeIn, bd.wRollTranNo, bd.wYearMth, rr.wRollTypeCode, 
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
							inner join #sAllRollTran rt WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
						Where b.wCompleteYear + b.wCompleteMonth = @pYearMth AND ISNULL(rt.wShowType,'') in ('','BX','E')
						Group by rt.wCompNo, rt.wCageCodeIn, bd.wRollTranNo, bd.wYearMth, rr.wRollTypeCode, b.wPartialPercentage, bd.wAgentCodeIn_Gain, rt.wAgentCodeIn, b.wPartialPercentage
				)
				, TmpBonusRtnFinal as (
					Select TmpBonusRtn.wCompNo, TmpBonusRtn.wCageCodeIn, TmpBonusRtn.wRollTranNo, TmpBonusRtn.wYearMth, TmpBonusRtn.wRollTypeCode, TmpBonusRtn.wRolling, TmpBonusRtn.wTotCommGain, TmpBonusRtn.wAgentCodeIn_Gain as wAgentcodeIn, TmpBonusRtn.wPartialPercentage, 
						isnull(round(TmpBonusRtn.wTotCommGain * (TmpBonusRtn.wPartialPercentage/100),0), 0) as wAgent_GainComm 
						From TmpBonusRtn
					union all
					Select TmpBonusRtn.wCompNo, TmpBonusRtn.wCageCodeIn, TmpBonusRtn.wRollTranNo, TmpBonusRtn.wYearMth, TmpBonusRtn.wRollTypeCode, TmpBonusRtn.wRolling, TmpBonusRtn.wTotCommGain, TmpBonusRtn.wAgentCodeIn_Roll, 100- TmpBonusRtn.wPartialPercentage, 
						isnull(TmpBonusRtn.wTotCommGain - round(TmpBonusRtn.wTotCommGain * (TmpBonusRtn.wPartialPercentage/100),0), 0)  as wAgentRoll_Comm 
						From TmpBonusRtn Where TmpBonusRtn.wPartialPercentage !=100
				)
				Insert into #sCommRtnList
					Select r.wCompNo, r.wCageCodeIn, '', r.wAgentcodeIn,
						sum(isnull(r.wAgent_GainComm, 0)) as wComm,
						0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
						0 as wDrinkShare, 0 as wDrinkNonShare,
						0 as wExpense, 0 as wExpenseC, 'B'
					From TmpBonusRtnFinal r
					Group by r.wCompNo, r.wCageCodeIn, r.wAgentcodeIn
				---
				Delete from #sCommRtnList Where wComm =0 And wDrinkShare = 0 And wDrinkNonShare = 0
		--Select * from #sIOUBonus
		--Select * from #sRollList_Bonus
		--Select * from #sCommRtnList c Order by c.wCompNo, c.wLvlAgentCodeIn;return; 
			END		
		END

		--------------------------------------------------------------------------------------
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wChipCode, wCurrCode, wPlayType, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wChipCode, wCurrCode, wPlayType, wShowType from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wYear, wMonth, wCompNo, wCageCodeIn, wFxRateChip, wCurrCode from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wYear, wMonth, wCompNo, wCageCodeIn, wFxRateChip, wCurrCode from dbo.eRollTranDtl WITH (nolock)
		),
		cteAllRollTranDtlRatio AS (
			SELECT ertdr.wRollTypeCode, ertdr.wRollRatio, ertdr.wReferRID FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
			UNION ALL
			SELECT vrtdr.wRollTypeCode, vrtdr.wRollRatio, vrtdr.wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
		)
		Insert into #sRolling
			Select rd.wCompNo, rd.wCageCodeIn, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wPlayType,''), t.wChipCode, t.wCurrCode,
					--(CASE WHEN t.wCardCode In ('R','RY') THEN 'CNY' ELSE 'HKD' END) as wCurr,
					sum(
					case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
						isnull(rr.wRollRatio,0) * isnull(rd.wFxRateChip,1)
					else
						isnull(rr.wRollRatio,0)
					end) as wRoll 
				From  cteAllRollTranDtl rd WITH (NOLOCK)
					inner Join cteAllRollTran t WITH (NOLOCK) on t.wTranNo =rd.wTranNo
					inner Join cteAllRollTranDtlRatio rr on rr.wReferRID = rd.RowID		
					inner Join #sSettleItemSetLevel v on v.wAgentCodeIn = t.wAgentCodeIn
					inner Join dbo.mAgent a WITH (NOLOCK) on a.wAgentCodeIn = t.wAgentCodeIn
					inner join #sLocCompList c on c.wCompNo = t.wCompNo And c.wCageCodeIn = t.wCageCodeIn
					--Left Join #sLineGrpLst g on g.wLineGrp = a.wLineGrp
				Where rd.wYear = @sYear And rd.wMonth = @sMonth
					  And t.wTranNo Not In (Select wRollTranNo From #sRollList_Bonus)
					  AND ISNULL(t.wShowType,'') in ('','BX','E')
					  AND (rd.wCurrCode = @pCurrCode or @pCurrCode = '')
					  --And (@pAgentCodeIn = '' Or v.wAgentCodeIn is not null)	
					  --And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))	
				Group by rd.wCompNo, rd.wCageCodeIn, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wPlayType,''), t.wChipCode, t.wCurrCode
					--(CASE WHEN t.wCardCode In ('R','RY') THEN 'CNY' ELSE 'HKD' END)
		----
		Delete #sRolling Where wRolling =0
	--select * from  #sRolling order by wCompNo, wRollTypeCode, wAgentCodeIn
	--select wCompNo, wCurr, SUM(wRolling) from #sRolling Group by wCompNo, wCurr;return;

		-- Commission List
		--IF ((SELECT Count(*) FROM dbo.fnGetManilaLocationGrp() fgmlg WHERE fgmlg.wLocationGrp = @pLocationGrp ) = 0) BEGIN --- 不是馬尼拉			
		--	;With TmpCommList as (
		--		Select r.wCompNo, r.wCurrCode, ra.wLvlAgentCodeIn as wLvlAgentCodeIn,
		--				round(sum((isnull(ra.wCommRate,0) * r.wRolling) * isnull(cu.wFxRate,1)),0) as wComm,
		--				round(sum((CASE WHEN c.wDrinkGrp = 0 
		--						THEN (isnull(ra.wDrinkRate,0) * r.wRolling) * 
		--						case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(cu.wFxRate,1) else 1 end
		--						ELSE null END)),0) as wDrinkShare,
		--				round(sum((CASE WHEN c.wDrinkGrp = 1 
		--						THEN (isnull(ra.wDrinkRate,0) * r.wRolling) * 
		--						case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(cu.wFxRate,1) else 1 end
		--						ELSE null END)),0) as wDrinkNonShare
		--			From #sRolling r
		--				inner Join mCompany c on c.wCompNo = r.wCompNo
		--				Left Join #sRateList ra on ra.wCompNo=r.wCompNo And ra.wRollTypeCode=r.wRollTypeCode And ra.wAgentCodeIn=r.wAgentCodeIn And r.wCurrCode=ra.wCurrCode
		--				Left Join #sCurrList cu on cu.wCurr = r.wCurrCode And cu.wToCurr = c.wCurrCode					
		--			Group by r.wCompNo, c.wDrinkGrp, ra.wLvlAgentCodeIn, r.wCurrCode
		--	)
		--	Insert into #sCommRtnList
		--		Select c.wCompNo, '', wLvlAgentCodeIn, 
		--				SUM(c.wComm) as wComm,
		--				0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
		--				SUM(c.wDrinkShare) as wDrinkShare, SUM(c.wDrinkNonShare) as wDrinkNonShare,
		--				0 as wExpense, 0 as wExpenseC, 'N'
		--			From TmpCommList c
		--			Group by c.wCompNo, wLvlAgentCodeIn
		--END
		--ELSE BEGIN
			;With TmpCommList as (
				Select r.wCompNo,r.wCageCodeIn, r.wCurrCode, ra.wLvlAgentCodeIn as wLvlAgentCodeIn,
						round(sum((isnull(ra.wCommRate,0) * r.wRolling) * isnull(cu.wFxRate,1)),0) as wComm,
						round(sum((CASE WHEN c.wDrinkGrp = 0 
								THEN (isnull(ra.wDrinkRate,0) * r.wRolling) * 
								case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(cu.wFxRate,1) else 1 end
								ELSE null END)),0) as wDrinkShare,
						round(sum((CASE WHEN c.wDrinkGrp = 1 
								THEN (isnull(ra.wDrinkRate,0) * r.wRolling) * 
								case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then isnull(cu.wFxRate,1) else 1 end
								ELSE null END)),0) as wDrinkNonShare
					From #sRolling r
						inner Join dbo.mCompany c on c.wCompNo = r.wCompNo
						inner join dbo.mCage cg on cg.wCageCodeIn = r.wCageCodeIn
						Left Join #sRateList ra on ra.wCompNo=r.wCompNo And ra.wCageCodeIn =r.wCageCodeIn And ra.wRollTypeCode=r.wRollTypeCode 
									--AND r.wPlayType=ra.wPlayType And r.wChipCode=ra.wChipCode And r.wCurrCode=ra.wCurrCode
									AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
									AND (ra.wChipCode = '' OR  r.wChipCode = ra.wChipCode ) AND (ra.wCurrCode = '' OR r.wCurrCode = ra.wCurrCode)
									And ra.wAgentCodeIn=r.wAgentCodeIn
						Left Join #sCurrList cu on cu.wCurr = r.wCurrCode And cu.wToCurr = c.wCurrCode					
					Group by r.wCompNo, r.wCageCodeIn, c.wDrinkGrp, ra.wLvlAgentCodeIn, r.wCurrCode
			)
			Insert into #sCommRtnList
				Select c.wCompNo, c.wCageCodeIn, '', c.wLvlAgentCodeIn, 
						SUM(c.wComm) as wComm,
						0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
						SUM(c.wDrinkShare) as wDrinkShare, SUM(c.wDrinkNonShare) as wDrinkNonShare,
						0 as wExpense, 0 as wExpenseC, 'N'
					From TmpCommList c
					Group by c.wCompNo, c.wCageCodeIn, c.wLvlAgentCodeIn
		--END
	
	--- Include Commission And Drink @pIncludeCommDrink END
	END
	ELSE BEGIN
	--- Not Include Commission And Drink	
		;With cteAllExpTran AS (
		  SELECT eet.wCompNo, eet.wCageCodeIn, eet.wCurCode, eet.wAgentCodeIn, eet.wPeriodCodeIn, eet.wExpGroup, eet.wDeductType FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wCompNo, vet.wCageCodeIn, vet.wCurCode, vet.wAgentCodeIn, vet.wPeriodCodeIn, vet.wExpGroup, vet.wDeductType FROM arch.vwExpTran AS vet WHERE @sUseArchExpTran = 'Y'
		),
		cteDrinkRec as (
			Select e.wCompNo, e.wCageCodeIn, e.wCurrCode, e.wAgentCodeIn
				From dbo.mSettlePeriod s 
					inner join dbo.eBFTran e on s.wPeriodCodeIn = e.wPeriodCodeIn_Process 
					inner Join dbo.mCompany c on c.wCompNo = e.wCompNo
					inner Join dbo.mCage cg on cg.wCageCodeIn = e.wCageCodeIn
					inner join #sLocCompList tc on tc.wCompNo = c.wCompNo And tc.wCageCodeIn = cg.wCageCodeIn
				Where e.wItemGrp = 'DRINK' And e.wActionType='' And e.wAgentCodeIn=@pAgentCodeIn
					  And s.wYear + s.wMonth <= @pYearMth
					  And e.wExpirePeriod >= @pYearMth
				Group by e.wCompNo, e.wCageCodeIn, e.wCurrCode, e.wAgentCodeIn
			UNION ALL
			SELECT e.wCompNo, e.wCageCodeIn, e.wCurCode, e.wAgentCodeIn
		    	FROM dbo.mSettlePeriod s 
					inner Join cteAllExpTran e on e.wPeriodCodeIn=s.wPeriodCodeIn
					inner join #sLocCompList c on c.wCompNo = e.wCompNo	and c.wCageCodeIn = e.wCageCodeIn			
				Where s.wYear + s.wMonth = @pYearMth
					  And e.wAgentCodeIn=@pAgentCodeIn
					  And (e.wExpGroup != 'UO' or (e.wExpGroup ='UO' and isnull(e.wDeductType,'') !='X'))
				Group by e.wCompNo, e.wCageCodeIn, e.wCurCode, e.wAgentCodeIn
		)
		Insert into #sCommRtnList
			Select cteDrinkRec.wCompNo, cteDrinkRec.wCageCodeIn, '', cteDrinkRec.wAgentCodeIn, 0 as wComm, 0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
				   0 as wDrinkShare, 0 as wDrinkNonShare, 0 as wExpense, 0 as wExpenseC, 'N'
				From cteDrinkRec
				Group by cteDrinkRec.wCompNo, cteDrinkRec.wCageCodeIn, cteDrinkRec.wAgentCodeIn
	END

--select * from #sCommRtnList;return;
	--------------------------------------------------------------------------------------
	--- Insert Header Record (wType = '')
	IF (@pAgentCodeIn = '') BEGIN
		Insert into #sCommRtnList
			Select cr.wCompNo, cr.wCageCodeIn, '', cr.wLvlAgentCodeIn, 
					SUM(cr.wComm) as wComm,
					0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
					SUM(cr.wDrinkShare) as wDrinkShare, SUM(cr.wDrinkNonShare) as wDrinkNonShare,
					0 as wExpense, 0 as wExpenseC, ''
				From #sCommRtnList cr Where cr.wType != ''
				Group by cr.wCompNo, cr.wCageCodeIn, cr.wLvlAgentCodeIn
	END
	ELSE BEGIN
		Insert into #sCommRtnList
			Select c.wCompNo, ct.wCageCodeIn, '', @pAgentCodeIn, 
					SUM(cr.wComm) as wComm,
					0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
					SUM(cr.wDrinkShare) as wDrinkShare, SUM(cr.wDrinkNonShare) as wDrinkNonShare,
					0 as wExpense, 0 as wExpenseC, ''
				From dbo.mCompany c 
					inner join #sLocCompList ct on ct.wCompNo = c.wCompNo
					Left join #sCommRtnList cr on cr.wCompNo = c.wCompNo And cr.wCageCodeIn = ct.wCageCodeIn And cr.wType != '' 
				Group by c.wCompNo, ct.wCageCodeIn
	END
--Select * from #sCommRtnList c Order by c.wCompNo, c.wLvlAgentCodeIn;return; 	

	----------------------------------------------------------------------------------------------------------------------------------------	
	-- *** @pIncludeExp, @pIncludeBFDrink - Share 即出 同 月結 Share Lee Part
	-- Remark: @pIncludeBFDrink And @pIncludeExp use for @pAGentCodeIn is not empty 
	----------------------------------------------------------------------------------------------------------------------------------------
	IF (@pAgentCodeIn != '') BEGIN
		
		-- BF Drink
		IF (@pIncludeBFDrink = 'Y') BEGIN
			---
			Set @sPrvYearMth = Convert(varchar(6),DATEADD(month, -1, CONVERT(dateTime, Left(@pYearMth,4)+'/'+Right(@pYearMth,2)+'/01')), 112)
			IF (@pYearMth <='201206')
				SET @sPrvMthEndExist = 'Y'
			ELSE
				SET @sPrvMthEndExist = 'Y';
				IF (@sIsOversea = 'N') BEGIN
					--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sPrvYearMth, '01'))
					SET @sTable = 'eSettleTran';
					SET @sDateTime = CONCAT(@sPrvYearMth, '01');
					EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

					SET @sTable = 'eExpTran';
					SET @sDateTime = CONCAT(@sPrvYearMth, '01');
					EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)


				     ;WITH cteAllSettleTran AS (
						 SELECT wCompNo, wYearMth, wSettleLineGrp, wCageCodeIn FROM dbo.eSettleTran AS est
						 UNION ALL
						 SELECT wCompNo, wYearMth, wSettleLineGrp, wCageCodeIn FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
			          )
					Select @sPrvMthEndExist=(CASE WHEN COUNT(*)>1 THEN 'Y' ELSE 'N' END) 
						From cteAllSettleTran s inner join #sLocCompList c on c.wCompNo = s.wCompNo And c.wCageCodeIn = s.wCageCodeIn
						Where s.wYearMth=@sPrvYearMth And s.wSettleLineGrp = @sShowLineGrp
				END
			---
			IF (@sPrvMthEndExist = 'Y')
			BEGIN
				--- Get Transaction
				Insert into #sBFDrinkList
					Select e.wCompNo, tc.wCageCodeIn, e.wCageCodeIn, e.wAgentCodeIn, e.RowID, 
						sum((CASE WHEN c.wDrinkGrp = 0 THEN 
							case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
								isnull(e.wInAmtHKD,0)
							else
								isnull(e.wInAmt,0) 
							end
						ELSE 0 END)) as wBFDrinkShare,
						sum((CASE WHEN c.wDrinkGrp = 1 THEN 
							case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
								isnull(e.wInAmtHKD,0)
							else
								isnull(e.wInAmt,0)
							end
						ELSE 0 END)) as wBFDrinkNonShare,
						c.wDrinkGrp
					From dbo.mSettlePeriod s 
						inner join dbo.eBFTran e on s.wPeriodCodeIn = e.wPeriodCodeIn_Process 
						inner Join dbo.mCompany c on c.wCompNo = e.wCompNo
						inner join #sLocCompList tc on tc.wCompNo = c.wCompNo And tc.wCageCodeIn  = e.wCageCodeIn
						inner join 
							(Select wLvlAgentCodeIn From #sCommRtnList Group by wLvlAgentCodeIn) v on v.wLvlAgentCodeIn=e.wAgentCodeIn
					Where e.wItemGrp = 'DRINK' And e.wActionType='' And e.wAgentCodeIn=@pAgentCodeIn
						And s.wYear + s.wMonth <= @pYearMth
						And e.wExpirePeriod >= @pYearMth
						And (e.wCurrCode = @pCurrCode or @pCurrCode = '')
						And (c.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
					Group by e.wCompNo, tc.wCageCodeIn, e.wAgentCodeIn, e.RowID, c.wDrinkGrp
				----
				--- Get Settlement
				Update bf Set bf.wBFDrinkShare = wBFDrinkShare - wSettleShareAmt,
							  bf.wBFDrinkNonShare = wBFDrinkNonShare - wSettleNonShareAmt	
					From #sBFDrinkList bf inner join 	
						(Select e.wBFRid, 
							SUM((CASE WHEN e.wDrinkGrp = 0 THEN 
								case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
									isnull(b.wAmountHKD,0)
								else
									isnull(b.wAmount,0)
								end
							ELSE 0 END)) as wSettleShareAmt,
							SUM((CASE WHEN e.wDrinkGrp = 1 THEN 
								case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
									isnull(b.wAmountHKD,0) 
								else
									isnull(b.wAmount,0)
								end
							ELSE 0 END)) as wSettleNonShareAmt  
							From #sBFDrinkList e
							inner join dbo.eBFTranSettle b on b.wBFRID=e.wBFRid
							inner join dbo.eBFTran s on s.RowID = b.wSettleRID 
							inner join dbo.mSettlePeriod sp on sp.wPeriodCodeIn = s.wPeriodCodeIn_Process
							inner join dbo.mCompany mc on mc.wCompNo = b.wCompNo
							inner join dbo.mCage cg on cg.wCageCodeIn = b.wCageCodeIn
						 Where s.wItemGrp = 'DRINK' And s.wActionType!='' And sp.wYear + sp.wMonth <= @pYearMth
							And (b.wCurrCode = @pCurrCode or @pCurrCode = '')
							And (mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
						 Group by e.wBFRid) 
						 as bfs on bfs.wBFRid=bf.wBFRid	
				----
				--- update commission temp table
				Update c Set c.wBFDrinkShare = b.wBFDrinkShare, c.wBFDrinkNonShare = b.wBFDrinkNonShare
					From #sCommRtnList c
					inner join 
						(Select wCompNo, wCageCodeIn, wAgentCodeIn, SUM(wBFDrinkShare)as wBFDrinkShare , 
							SUM(wBFDrinkNonShare) as wBFDrinkNonShare
						 From #sBFDrinkList Group by wCompNo, wCageCodeIn, wAgentCodeIn) 
						 as b on b.wCompNo=c.wCompNo And b.wCageCodeIn = c.wCageCodeIn And b.wAgentCodeIn=c.wLvlAgentCodeIn
					Where c.wType = ''
			END
		END

		--------------------------------------------------------------------------------------	
		-- Expense	
		-- 2/19/2014 update: 需扣除預付卡的消費
		IF (@pIncludeExp = 'Y') BEGIN		
			WITH cteAllExpTran AS (
				SELECT eet.wCompNo, eet.wCageCodeIn, eet.wAmount, eet.wAgentCodeIn, eet.wPeriodCodeIn, eet.wExpGroup, eet.wDeductType, eet.wExpType FROM dbo.eExpTran AS eet
				UNION ALL
				SELECT vet.wCompNo, vet.wCageCodeIn, vet.wAmount, vet.wAgentCodeIn, vet.wPeriodCodeIn, vet.wExpGroup, vet.wDeductType, vet.wExpType FROM arch.vwExpTran AS vet WHERE @sUseArchExpTran = 'Y'
			)
			Update c set wAgentCode = m.wAgentCode, wExpense = isnull(t.wExpense,0), wExpenseC = isnull(t.wExpenseC,0)				
				From #sCommRtnList c 
				Left Join	
		    		(SELECT e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, 
		    			SUM((CASE WHEN e.wExpGroup != 'UO' Or (e.wExpGroup = 'UO' AND e.wExpType ='I') THEN e.wAmount ELSE 0 END)) AS wExpense, 
						SUM((CASE WHEN e.wExpGroup = 'UO' AND e.wExpType ='E' THEN e.wAmount ELSE 0 END)) AS wExpenseC
		    			FROM dbo.mSettlePeriod s 
						inner Join cteAllExpTran e on e.wPeriodCodeIn=s.wPeriodCodeIn
						inner join #sLocCompList c on c.wCompNo = e.wCompNo And c.wCageCodeIn = e.wCageCodeIn
						--inner Join mAgentCard ac on e.wCardCodeIn = ac.wCardCodeIn
						Where 
							--((@sIsOversea = 'N' And s.wYear + s.wMonth = @pYearMth) 
							--	Or (@sIsOversea='Y' And isnull(e.wSettleInstantTranNo,'')=''))
							  (s.wYear + s.wMonth = @pYearMth)						
							  And e.wAgentCodeIn=@pAgentCodeIn
							  And (e.wExpGroup != 'UO' or (e.wExpGroup ='UO' and isnull(e.wDeductType,'') !='X'))
							  --And (isnull(e.wCardCodeIn,'') = '' OR (ac.wType != '9'))
						Group by e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn
					 ) t
					on t.wCompNo = c.wCompNo And t.wCageCodeIn = c.wCageCodeIn And t.wAgentCodeIn = c.wLvlAgentCodeIn
				Left Join dbo.mAgent m on m.wAgentCodeIn = c.wLvlAgentCodeIn
				Where c.wType = ''
		END
	END
	--
	Select wCompNo, wCageCodeIn, wAgentCode, wLvlAgentCodeIn as wAgentCodeIn, wComm, wBFDrinkShare, wBFDrinkNonShare, wDrinkShare, wDrinkNonShare, 
			wExpense, wExpenseC
	from #sCommRtnList Where wType = '' Order by wCompNo, wCageCodeIn

	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL 
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sIOUBonus') IS NOT NULL 
		DROP TABLE #sIOUBonus
	IF OBJECT_ID('tempdb..#sSettleItemSetLevel') IS NOT NULL
		DROP TABLE #sSettleItemSetLevel
	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst
	IF OBJECT_ID('tempdb..#sRolling') IS NOT NULL 
		DROP TABLE #sRolling
	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL 
		DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sBFDrinkList') IS NOT NULL 
		DROP TABLE #sBFDrinkList
	IF OBJECT_ID('tempdb..#sCommRtnList') IS NOT NULL
		DROP TABLE #sCommRtnList
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sRollList_Bonus') IS NOT NULL
		DROP TABLE #sRollList_Bonus
END





GO
