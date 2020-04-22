SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzCheckMthEndCommBal]
(
	/*	
		exec util.spzCheckMthEndCommBal 0, '201404', 'N', 'N', '', '', 'mac01','Y','N'
		exec util.spzCheckMthEndCommBal 0, '201404', 'Y', 'Y', 
			'星|110;葡|115;威|110;濠|110;濠30|110;M|110;M33|110;銀|110;蘭|115;季|110;凱2|120;凱1|120;金|110;鉅|100;永1|100;永2|100;永3|100'
			,'', 'mac01','N','N'
		--- Other Line
		exec util.spzCheckMthEndCommBal 0, '201404', 'Y', 'Y', 
			'星|110;葡|115;威|110;濠|110;濠30|110;M|110;M33|110;銀|110;蘭|115;季|110;凱2|120;凱1|120;金|110;鉅|100;永1|100;永2|100;永3|100'
			,'Q', 'mac01','Y','N'
	*/
	@pCompNo int,
	@pYearMth varchar(6),
	@pShowDiffRateList varchar(1),			-- Show Comm Rate different with default setting
	@pShowDiffCommProblemList varchar(1),	-- Show 差額有問題之戶口 (sometime may be roundup problem, show all list)
	@pRateCheckList nvarchar(max),			-- '星|124;葡|115' [ShortName|Comm Rate] 
	@pLineGrp nvarchar(10) = '',
	@pLocationGrp varchar(15) = '',
	@pIsTryRun varchar(1)='N',
	@pIsShowResultInOneGrid varchar(1)='Y'
)
AS
BEGIN
	SET NOCOUNT ON 
	Create table #sCurrList 
    (	
		wCurr varchar(3),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(18,4) default 0,
		wFxRateDivide numeric(18,4) default 0,
		wToCurr varchar(3)
    );
    Create table #sDiffCommList
    (
		wRid int identity(1,1) primary key,
		wReportType varchar(30),
		---- For RATE & COMM DIFF
		wCName nvarchar(30),
		wAgentCode_Old nvarchar(20),
		wAgentCode nvarchar(20),
		wCompNo int,
		wAgentCodeIn varchar(14),
		wRollTypeCode varchar(5),
		wRollTypeDesc nvarchar(10),
		wCurr varchar(3),
		wRolling NUMERIC(22,4) default 0,
		wCommRate NUMERIC(18,4) default 0,
		wDefCommRate NUMERIC(18,4) default 0,
		wComm NUMERIC(18,4) default 0,
		wDefComm NUMERIC(18,4) default 0,
		wCommDiff NUMERIC(18,4) default 0,
		---- For COMP SUMMARY
		wCS_CompNo int,
		WCS_CName nvarchar(30),
		wCS_TotRoll NUMERIC(22,4) default 0,
		wCS_TotComm NUMERIC(18,4) default 0,
		wCS_CommExDiff NUMERIC(18,4) default 0,
		wCS_DiffRateComm NUMERIC(18,4) default 0,
		wCS_TotDefComm NUMERIC(18,4) default 0,
		wCS_CommDiff NUMERIC(18,4) default 0,
		wCS_CommRateC NUMERIC(18,4) default 0, 
		wCS_CommRateS NUMERIC(18,4) default 0, 
		wCS_CommRateI NUMERIC(18,4) default 0,
		wCS_CommRateCI NUMERIC(18,4) default 0,
		wCS_TotDefCommC NUMERIC(18,4) default 0, 
		wCS_TotDefCommS NUMERIC(18,4) default 0, 
		wCS_TotDefCommI NUMERIC(18,4) default 0, 
		wCS_TotDefCommCI NUMERIC(18,4) default 0,
		wCS_C_Comm NUMERIC(18,4) default 0, 
		wCS_S_Comm NUMERIC(18,4) default 0, 
		wCS_I_Comm NUMERIC(18,4) default 0, 
		wCS_CI_Comm NUMERIC(18,4) default 0,
    );	
	Create table #sRateCheckList
    (			
		wItem varchar(50),
		wCompNo int,		
		wCheckCommRate NUMERIC(18,4) default 0
    );
	Create table #sAgentRoll
    (	
		wCompNo int,		
		wAgentCodeIn varchar(14),
		wRollTypeCode varchar(5),
		wCurr varchar(3),
		wRolling NUMERIC(22,4) default 0
    );
	Create table #sAgentRoll_Comp
    (	
		wCompNo int,
		wDrinkGrp int,
		wSortSeq int,
		wRoll_C NUMERIC(22,4) default 0,	
		wRoll_S NUMERIC(22,4) default 0,
		wRoll_I NUMERIC(22,4) default 0,
		wRoll_CI NUMERIC(22,4) default 0
    );
	Create table #sDefCommRate
    (	
		wCompNo int,		
		wRollTypeCode varchar(5),
		wDefCommRate NUMERIC(18,4) default 0,
		wDefDrinkRate NUMERIC(18,4) default 0
    );
	Create table #sDefCommRate_Comp
    (	
		wCompNo int,	
		wCommRateC NUMERIC(18,4) default 0,	
		wCommRateS NUMERIC(18,4) default 0,
		wCommRateI NUMERIC(18,4) default 0,
		wCommRateCI NUMERIC(18,4) default 0,
		wDrinkRateC NUMERIC(18,4) default 0,
		wDrinkRateS NUMERIC(18,4) default 0,
		wDrinkRateI NUMERIC(18,4) default 0,
		wDrinkRateCI NUMERIC(18,4) default 0
    );
	Create table #sAgentCommRate
    (	
		wCompNo int,	
		wAgentCodeIn varchar(14),
		wRollTypeCode varchar(5),
		wCurr varchar(3),
		wRolling NUMERIC(22,4) default 0,	
		wCommRate NUMERIC(18,4) default 0,	
		wDrinkRate NUMERIC(18,4) default 0,
		wComm NUMERIC(18,4) default 0,
		wDrink NUMERIC(18,4) default 0
    );
	CREATE TABLE #sSettleTranDtl
	(
		[RowID] [bigint] primary key,
		[wCompNo] [int],
		[wCageCodeIn] [varchar](14),
		[wSettleTranNo] [varchar](15) ,
		[wYearMth] [varchar](6),
		[wDate] [datetime],
		[wCurDateTime] [datetime],
		[wShift] [varchar](1),
		[wSettleType] [varchar](1),
		[wSettleCompNo] [int],
		[wAgentCodeIn] [varchar](14),
		[wDnAgentCodeIn] [varchar](14),
		[wCurrCode] [varchar](3),
		[wCurrCodeLocal] [varchar](3),
		[wFxRateCurrToLocal] [numeric](18, 4),
		[wFxRateDivideCurrToLocal] [numeric](18, 4),
		[wC_Roll] [numeric](18, 4),
		[wC_CommRate] [numeric](18, 6) ,
		[wC_DrinkRate] [numeric](18, 6) ,
		[wC_Comm] [numeric](18, 4) ,
		[wC_Drink] [numeric](18, 4) ,
		[wS_Roll] [numeric](18, 4) ,
		[wS_CommRate] [numeric](18, 6) ,
		[wS_DrinkRate] [numeric](18, 6) ,
		[wS_Comm] [numeric](18, 4) ,
		[wS_Drink] [numeric](18, 4) ,
		[wI_Roll] [numeric](18, 4) ,
		[wI_CommRate] [numeric](18, 6) ,
		[wI_DrinkRate] [numeric](18, 6) ,
		[wI_Comm] [numeric](18, 4) ,
		[wI_Drink] [numeric](18, 4) ,
		[wCI_CommRate] [numeric](18, 6) ,
		[wCI_DrinkRate] [numeric](18, 6) ,
		[wCI_Roll] [numeric](18, 4) ,
		[wCI_Comm] [numeric](18, 4) ,
		[wCI_Drink] [numeric](18, 4) ,
		[wBFDrink] [numeric](18, 4) ,
		[wBFDrinkDeduct] [numeric](18, 4) ,
		[wBFExp] [numeric](18, 4) ,
		[wBFExpDeduct] [numeric](18, 4) ,
		[wPenalty] [numeric](18, 4) ,
		[wPenaltyDeduct] [numeric](18, 4) ,
		[wCurTotComm] [numeric](18, 4) ,
		[wCurTotDrink] [numeric](18, 4) ,
		[wCurTotExp] [numeric](18, 4) ,
		[wDrinkToNextMonth] [numeric](18, 4) ,
		[wDrinkToCash] [numeric](18, 4) ,
		[wDrinkRemain] [numeric](18, 4) ,
		[wExpRemain] [numeric](18, 4) ,
		[wCommission] [numeric](18, 4) ,
		[wCommissionCutoff] [numeric](18, 4) ,
		[wTranType] [varchar](3),
		[wStatus] [varchar](2) ,
		[wUpdBy] [bigint] ,
		[wUpdDt] [datetime] ,
		[wCurTotExp_Card] [numeric](18, 4) ,
		[wDrinkGrp] [int] ,
		[wSettleLevel] [int] ,
		[wSettleLineGrp] [nvarchar](10),
		[wBonusType] [varchar](10),
		[wCondition] [varchar](5),
		[wCurTotDrinkRemain] [numeric](18, 4) ,
		[wDrinkToCashRate] [numeric](18, 4) ,
		[wLocationGrp] [varchar](15),		
		[wCurTotExp_Org] [numeric](18, 4) ,
		[wCurTotExp_CardOrg] [numeric](18, 4) ,
		[wCurTotExpFxRate] [numeric](12,6) ,
		[wGlobalPointUse_InHKD] [numeric](18, 4) ,
		[wGlobalPointUse_InForeignCurr] [numeric](18, 4) ,
		[wGlobalPointFxRateToLocal] [numeric](12,6) ,
		[wFxRateCurrToHKD] [numeric](12,6),
		[wFxRateDivideCurrToHKD] [numeric](12,6),
		[wCommissionCutoffHKD] [numeric](18, 4)  
	)
	-----------------------------------------------------------------------------------	
	Declare @sYear varchar(4), @sMonth varchar(2), @sBase int, @sDefaultMainCompNo int
	SET @sBase = 10000;
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @pLocationGrp)
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);	
	-----------------------------------------------------------------------------------
	--- Get Check Rate List
	if @pRateCheckList != '' begin
		Insert into #sRateCheckList (wItem)
				SELECT item FROM dbo.fnSplit(@pRateCheckList,';')
		Update #sRateCheckList Set 
				wCompNo = c.wCompNo,
				wCheckCommRate = substring(wItem, (select PATINDEX('%|%', wItem)) +1 ,10)
			From #sRateCheckList rc left join
				mCompany c on c.wShortName = substring(wItem, 1, (select PATINDEX('%|%', wItem)) - 1)
			Where witem is not null
	end
-- select * from #sRateCheckList;return;
    -----------------------------------------------------------------------------------	
	--- Get Currency FxRate (default Setting & Period Setting)
	declare @sDefaultCurr varchar(3)
	Set @sDefaultCurr = isnull((Select top 1 wCurrCode from mCompany Where wCompNo=@sDefaultMainCompNo), '')	
	Insert into #sCurrList
		EXEC dbo.spqGetCurrList '', @sDefaultCurr, @pYearMth, ''
	-----------------------------------------------------------------------------------
	-- Find Agent Rolling
	Insert into #sAgentRoll
		Select t.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, t.wCurrCode, SUM(rr.wRollRatio) as wRolling 
			From eRollTranDtl rd 
				inner join eRollTran t on t.wTranNo = rd.wTranNo
				inner join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID
				inner Join mAgent m on m.wAgentCodeIn = t.wAgentCodeIn 
				inner join mCompany c on c.wCompNo = t.wCompNo And c.wLocationGrp= @pLocationGrp
			Where rd.wYear + rd.wMonth =@pYearMth 
				And ((@pLineGrp = '' 
						And isnull(m.wLineGrp,'') Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
						And isnull(m.wViewGrp,'') Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
					 ) Or
					 (@pLineGrp != '' And (m.wLineGrp=@pLineGrp Or m.wViewGrp=@pLineGrp)))
				And (@pCompNo = 0 or t.wCompNo=@pCompNo)
				AND ISNULL(t.wShowType,'') in ('','BX')
			Group by t.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, t.wCurrCode
			Having SUM(rr.wRollRatio) <>0;
	-- Rolling base on CompNo
	Insert into #sAgentRoll_Comp	
		Select s1.wCompNo, c.wDrinkGrp, c.wSortSeq,
				max(isnull([C],0)) as wRoll_C, max(isnull([S],0)) as wRoll_S, max(isnull([I],0)) as wRoll_I, max(isnull([CI],0)) as wRoll_CI
			From (
				Select rr.wCompNo, rr.wRollTypeCode, SUM(rr.wRolling) as wRolling from #sAgentRoll rr
				Group by rr.wCompNo, rr.wRollTypeCode
			) as p
			pivot (max(wRolling) for wRollTypeCode In ([C], [S], [I], [CI])) as s1
			Left Join mCompany c on c.wCompNo=s1.wCompNo
		Group by s1.wCompNo, c.wDrinkGrp, c.wSortSeq
	-----------------------------------------------------------------------------------
	-- Find Default Commission Rate
	Insert into #sDefCommRate
		Select wCompNo, wRollTypeCode,
			(wCompCommRate+wCommRate01+wCommRate02+wCommRate03+wCommRate04+wCommRate05+wCommRate06+wCommRate07+wCommRate08+wCommRate09+wCommRate10+
					wIntroCommRate01+wIntroCommRate02) as wDefCommRate,
			(wCompDrinkRate+wDrinkRate01+wDrinkRate02+wDrinkRate03+wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09+wDrinkRate10+
					wIntroDrinkRate01+wIntroDrinkRate02) as wDefDrinkRate
		From eSettleItemSet s 
		Where s.wType='D' 
				And s.wLineGrp=@pLineGrp 				
				And (s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth))
				And (@pCompNo = 0 or s.wCompNo=@pCompNo);
	-- Replace default commission rate with CheckList
	Update dc Set wDefCommRate = rc.wCheckCommRate
		From #sDefCommRate dc inner Join #sRateCheckList rc on rc.wCompNo=dc.wCompNo
	-- Default Commission base on Company
	Insert into #sDefCommRate_Comp
		Select wCompNo,
			 max(isnull([C],0)) as wCommRateC, max(isnull([S],0)) as wCommRateS, max(isnull([I],0)) as wCommRateI, max(isnull([CI],0)) as wCommRateCI,
			 max(isnull([C_D],0)) as wDrinkRateC, max(isnull([S_D],0)) as wDrinkRateS, max(isnull([I_D],0)) as wDrinkRateI, max(isnull([CI_D],0)) as wDrinkRateCI
			from (
				Select wCompNo, wRollTypeCode, (wRollTypeCode + '_D') as wRollTypeCode_D, wDefCommRate as wCommRate, wDefDrinkRate as wDrinkRate
				From #sDefCommRate	 
			) as p
			pivot (max(wCommRate) for wRollTypeCode In ([C], [S], [I], [CI])) as s1
			pivot (max(wDrinkRate) for wRollTypeCode_D In ([C_D], [S_D], [I_D], [CI_D])) as s2
			Group by wCompNo
	-----------------------------------------------------------------------------------
	-- Agent Commission Rate List
	Insert into #sAgentCommRate
		Select r.wCompNo, r.wAgentCodeIn, r.wRollTypeCode, r.wCurr, r.wRolling,
				isnull((wCompCommRate+wCommRate01+wCommRate02+wCommRate03+wCommRate04+wCommRate05+wCommRate06+wCommRate07+wCommRate08+wCommRate09+wCommRate10+
						wIntroCommRate01+wIntroCommRate02),0) as wCommRate,
				isnull((wCompDrinkRate+wDrinkRate01+wDrinkRate02+wDrinkRate03+wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09+wDrinkRate10+
						wIntroDrinkRate01+wIntroDrinkRate02),0) as wDrinkRate,
				r.wRolling * (isnull((wCompCommRate+wCommRate01+wCommRate02+wCommRate03+wCommRate04+wCommRate05+wCommRate06+wCommRate07+wCommRate08+wCommRate09+wCommRate10+
									wIntroCommRate01+wIntroCommRate02),0)/@sBase) as wComm,
				r.wRolling * (isnull((wCompDrinkRate+wDrinkRate01+wDrinkRate02+wDrinkRate03+wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09+wDrinkRate10+
									wIntroDrinkRate01+wIntroDrinkRate02),0)/@sBase) as wDrink
			From #sAgentRoll r
				Left Join eSettleItemSet s on r.wCompNo=s.wCompNo and r.wAgentCodeIn=s.wAgentCodeIn And r.wRollTypeCode=s.wRollTypeCode
					And s.wType!='D' 
					And (s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)) And s.wStatus='C'
				
--select * from #sAgentRoll ac where ac.wCompNo=@pCompNo And ac.wAgentCodeIn='5000015988';
--select * from eSettleItemSet s where s.wCompNo=@pCompNo And s.wAgentCodeIn='5000015988' 
--	And s.wType!='D' And s.wLineGrp='' And (s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)) And s.wStatus='C'
--select * from #sAgentCommRate ac where ac.wCompNo=@pCompNo And ac.wAgentCodeIn='5000015988';
	-----------------------------------------------------------------------------------
	IF (@pIsTryRun = 'Y') BEGIN
		Insert into #sSettleTranDtl
			Select RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, 
                      wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wC_RollOrg, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
					  wS_RollOrg, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_RollOrg, wI_CommRate, 
                      wI_DrinkRate, wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_RollOrg, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, 
                      wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, 
                      wTranType, wStatus, wUpdBy, wUpdDt, wCurTotExp_Card, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, 
                      wDrinkToCashRate, wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, 
					  wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD
			FROM eSettleTranDtl_TryRun 
			Where wYearMth = @pYearMth And wLocationGrp = @pLocationGrp
	END
	ELSE BEGIN
		Insert into #sSettleTranDtl
			Select RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, 
                      wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wC_RollOrg, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
					  wS_RollOrg, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_RollOrg, wI_CommRate, 
                      wI_DrinkRate, wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_RollOrg, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, 
                      wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, 
                      wTranType, wStatus, wUpdBy, wUpdDt, wCurTotExp_Card, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, 
                      wDrinkToCashRate, wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, 
					  wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD
			FROM eSettleTranDtl 
			Where wYearMth = @pYearMth And wLocationGrp = @pLocationGrp
	END

	-----------------------------------------------------------------------------------
	/**********************************************************************************/
	-- Show Different commission Setting Use of Rolling Existed at this Period	
	-- if Commission Different, may be the eIOUBonus - Status = 'P'
	Insert into #sDiffCommList
			(wReportType, wCName, wAgentCode_Old, wAgentCode, wCompNo, wAgentCodeIn, wRollTypeCode, wRollTypeDesc, wCurr, wRolling, wCommRate, wDefCommRate,
			 wComm, wDefComm, wCommDiff)
		Select 'rRate_DiffList' as wReportType, c.wCName, (CASE WHEN isnull(wAgentCode_Old,'') = '' THEN wAgentCode ELSE wAgentCode_Old END), m.wAgentCode, 
				ac.wCompNo, ac.wAgentCodeIn, ac.wRollTypeCode, 
				(CASE WHEN ac.wRollTypeCode = 'C' THEN N'現金' WHEN ac.wRollTypeCode = 'I' THEN 'IOU' 
				      WHEN ac.wRollTypeCode = 'S' THEN N'股本' WHEN ac.wRollTypeCode = 'CI' THEN N'公U' END) as wRollTypeDesc,
				ac.wCurr, ac.wRolling, ac.wCommRate, 
				(CASE WHEN @pRateCheckList != '' THEN cr.wCheckCommRate ELSE dc.wDefCommRate END) as wDefCommRate, 
				ac.wComm, (ac.wRolling * ((CASE WHEN @pRateCheckList != '' THEN cr.wCheckCommRate ELSE dc.wDefCommRate END)/@sBase)) as wDefComm, 
				round(isnull(ac.wComm,0) - isnull(ac.wRolling * ((CASE WHEN @pRateCheckList != '' THEN cr.wCheckCommRate ELSE dc.wDefCommRate END)/@sBase),0),0) as wCommDiff
			From #sAgentCommRate ac
			Left Join #sDefCommRate dc on dc.wCompNo=ac.wCompNo And dc.wRollTypeCode=ac.wRollTypeCode
			Left Join mCompany c on c.wCompNo=ac.wCompNo
			Left Join mAgent m on m.wAgentCodeIn = ac.wAgentCodeIn 
			Left Join #sRateCheckList cr on cr.wCompNo = ac.wCompNo
			Where (@pRateCheckList != '' And cr.wCompNo is not null And (isnull(ac.wCommRate,0) - ISNULL(cr.wCheckCommRate,0)) <> 0) Or
				  (@pRateCheckList = '' And (isnull(ac.wCommRate,0) - ISNULL(dc.wDefCommRate,0)) <>0)
			Order by c.wDrinkGrp, c.wSortSeq, m.wShareGrp, m.wSort2, ac.wRolling

	-----------------------------------------------------------------------------------
	/**********************************************************************************/
	--- Show 差額有問題之戶口 (Having Rolling but Commission Rate is zero)
	IF (@pShowDiffCommProblemList = 'Y') begin
		--- Get Currency FxRate (default Setting & Period Setting)
		;With TmpSettle as (
			Select d.wSettleCompNo, d.wDnAgentCodeIn, d.wCurrCode,
				sum((CASE WHEN d.wAgentCodeIn=d.wDnAgentCodeIn THEN d.wC_Roll ELSE 0 END)) as wC_Roll, 
				sum((CASE WHEN d.wAgentCodeIn=d.wDnAgentCodeIn THEN d.wI_Roll ELSE 0 END)) as wI_Roll, 
				sum((CASE WHEN d.wAgentCodeIn=d.wDnAgentCodeIn THEN d.wS_Roll ELSE 0 END)) as wS_Roll, 
				sum((CASE WHEN d.wAgentCodeIn=d.wDnAgentCodeIn THEN d.wCI_Roll ELSE 0 END)) as wCI_Roll, 
				max(d.wC_CommRate) * @sBase as wC_CommRate, 
				max(d.wI_CommRate) * @sBase as wI_CommRate, 
				max(d.wS_CommRate) * @sBase as wS_CommRate, 
				max(d.wCI_CommRate) * @sBase as wCI_CommRate, 
				sum(d.wC_Comm+d.wI_Comm+d.wS_Comm+d.wCI_Comm) as wTotComm, 
				sum(d.wC_Comm) as wC_TotComm, sum(d.wI_Comm) as wI_TotComm, sum(d.wS_Comm) as wS_TotComm, sum(d.wCI_Comm) as wCI_TotComm, 
				max(u.wFxRateDivide) as wFxRateDivide, max(r.wCommRateC) as wC_CommRateDef, max(r.wCommRateS) as wS_CommRateDef,
				max(r.wCommRateI) as wI_CommRateDef, max(r.wCommRateCI) as wCI_CommRateDef,
				round(sum((CASE WHEN d.wAgentCodeIn=d.wDnAgentCodeIn THEN d.wC_Roll ELSE 0 END)) * max(r.wCommRateC) / max(u.wFxRateDivide) /@sBase,0) as wC_Comm_Def, 
				round(sum((CASE WHEN d.wAgentCodeIn=d.wDnAgentCodeIn THEN d.wI_Roll ELSE 0 END)) * max(r.wCommRateI) / max(u.wFxRateDivide) /@sBase,0) as wI_Comm_Def, 
				round(sum((CASE WHEN d.wAgentCodeIn=d.wDnAgentCodeIn THEN d.wS_Roll ELSE 0 END)) * max(r.wCommRateS) / max(u.wFxRateDivide) /@sBase,0) as wS_Comm_Def,  
				round(sum((CASE WHEN d.wAgentCodeIn=d.wDnAgentCodeIn THEN d.wCI_Roll ELSE 0 END)) * max(r.wCommRateCI) / max(u.wFxRateDivide) /@sBase,0)  as wCI_Comm_Def
			From #sSettleTranDtl d
				Left Join #sCurrList u on u.wCurr = d.wCurrCode
				Left Join #sDefCommRate_Comp r on r.wCompNo = d.wSettleCompNo
			Where d.wYearMth=@pYearMth And d.wTranType='D' And d.wSettleLineGrp = ''
					And (@pCompNo = 0 or d.wSettleCompNo=@pCompNo)
					And (d.wSettleLineGrp = @pLineGrp)
			Group by wSettleCompNo, d.wDnAgentCodeIn, d.wCurrCode
		)
		--/*
		Insert into #sDiffCommList
				(wReportType, wCName, wAgentCode_Old, wAgentCode, wCompNo, wAgentCodeIn, wRollTypeCode, wRollTypeDesc, wCurr, wRolling, wCommRate, wDefCommRate,
				 wComm, wDefComm, wCommDiff)
			Select 'rComm_DiffList' as wReportType, c.wCName, (CASE WHEN isnull(m.wAgentCode_Old,'') = '' THEN m.wAgentCode ELSE m.wAgentCode_Old END) as wAgentCode_Old, m.wAgentCode,
				   ts.wCompNo, ts.wAgentCodeIn, ts.wRollTypeCode, 
				   (CASE WHEN ts.wRollTypeCode = 'C' THEN N'現金' WHEN ts.wRollTypeCode = 'I' THEN 'IOU' 
					  	 WHEN ts.wRollTypeCode = 'S' THEN N'股本' WHEN ts.wRollTypeCode = 'CI' THEN N'公U' END) as wRollTypeDesc,
				   ts.wCurrCode, ts.wRolling, ts.wCommRate, ts.wDefCommRate, ts.wComm, ts.wDefComm, ts.wCommDiff 
				From 		
				(Select s.wSettleCompNo as wCompNo, s.wDnAgentCodeIn as wAgentCodeIn, 'C' as wRollTypeCode, s.wCurrCode, s.wC_Roll as wRolling, s.wC_CommRate as wCommRate,
					   s.wC_CommRateDef as wDefCommRate, s.wC_TotComm as wComm, s.wC_Comm_Def as wDefComm, (s.wC_TotComm-s.wC_Comm_Def) as wCommDiff
					From TmpSettle s
						Left Join mCompany c on c.wCompNo = s.wSettleCompNo
						Left Join mAgent m on m.wAgentCodeIn = s.wDnAgentCodeIn
					Where ((s.wC_Roll <>0 And s.wC_CommRate <=0) or (s.wC_TotComm <> s.wC_Comm_Def)) And (@pCompNo =0 Or s.wSettleCompNo=@pCompNo)
				Union All
				Select s.wSettleCompNo as wCompNo, s.wDnAgentCodeIn as wAgentCodeIn, 'I' as wRollTypeCode, s.wCurrCode, s.wI_Roll as wRolling, s.wI_CommRate as wCommRate,
					   s.wI_CommRateDef as wDefCommRate, s.wI_TotComm as wComm, s.wI_Comm_Def as wDefComm, (s.wI_TotComm-s.wI_Comm_Def) as wCommDiff
					From TmpSettle s
						Left Join mCompany c on c.wCompNo = s.wSettleCompNo
						Left Join mAgent m on m.wAgentCodeIn = s.wDnAgentCodeIn
					Where ((s.wI_Roll <>0 And s.wI_CommRate <=0) or (s.wI_TotComm <> s.wI_Comm_Def)) And (@pCompNo =0 Or s.wSettleCompNo=@pCompNo)
				Union All
				Select s.wSettleCompNo as wCompNo, s.wDnAgentCodeIn as wAgentCodeIn, 'S' as wRollTypeCode, s.wCurrCode, s.wS_Roll as wRolling, s.wS_CommRate as wCommRate,
					   s.wS_CommRateDef as wDefCommRate, s.wS_TotComm as wComm, s.wS_Comm_Def as wDefComm, (s.wS_TotComm-s.wS_Comm_Def) as wCommDiff
					From TmpSettle s
						Left Join mCompany c on c.wCompNo = s.wSettleCompNo
						Left Join mAgent m on m.wAgentCodeIn = s.wDnAgentCodeIn
					Where ((s.wS_Roll <>0 And s.wS_CommRate <=0) or (s.wS_TotComm <> s.wS_Comm_Def)) And (@pCompNo =0 Or s.wSettleCompNo=@pCompNo)
				Union All
				Select s.wSettleCompNo as wCompNo, s.wDnAgentCodeIn as wAgentCodeIn, 'CI' as wRollTypeCode, s.wCurrCode, s.wCI_Roll as wRolling, s.wCI_CommRate as wCommRate,
					   s.wCI_CommRateDef as wDefCommRate, s.wCI_TotComm as wComm, s.wCI_Comm_Def as wDefComm, (s.wCI_TotComm-s.wCI_Comm_Def) as wCommDiff
					From TmpSettle s
						Left Join mCompany c on c.wCompNo = s.wSettleCompNo
						Left Join mAgent m on m.wAgentCodeIn = s.wDnAgentCodeIn
					Where ((s.wCI_Roll <>0 And s.wCI_CommRate <=0) or (s.wCI_TotComm <> s.wCI_Comm_Def)) And (@pCompNo =0 Or s.wSettleCompNo=@pCompNo)
				) as ts
				Left Join mCompany c on c.wCompNo = ts.wCompNo
				Left Join mAgent m on m.wAgentCodeIn = ts.wAgentCodeIn
				Left Join #sDiffCommList cts on cts.wCompNo = ts.wCompNo And cts.wAgentCodeIn = ts.wAgentCodeIn And cts.wRollTypeCode = ts.wRollTypeCode And cts.wReportType = 'rRate_DiffList'
			Where isnull(cts.wRolling,0) <> isnull(ts.wRolling,0) Or isnull(cts.wCommDiff,0) <> isnull(ts.wCommDiff,0)
			Order by c.wDrinkGrp, c.wSortSeq, m.wShareGrp, m.wSort2, ts.wRolling
		--*/
		/*	
			Select s.wSettleCompNo, c.wCName, s.wDnAgentCodeIn, m.wAgentCode, s.wCurrCode, (s.wC_Roll+s.wI_Roll+s.wS_Roll+s.wCI_Roll) as wTotRoll,
				   s.wTotComm, (s.wC_Comm_Def+s.wI_Comm_Def+s.wS_Comm_Def+s.wCI_Comm_Def) as wTotComm_Def, wFxRateDivide,
				   s.wC_CommRate, s.wI_CommRate, s.wS_CommRate, s.wCI_CommRate,
				   s.wC_CommRateDef, s.wI_CommRateDef, s.wS_CommRateDef, s.wCI_CommRateDef
			From TmpSettle s
				 Left Join mCompany c on c.wCompNo = s.wSettleCompNo
				 Left Join mAgent m on m.wAgentCodeIn = s.wDnAgentCodeIn
			Where ((s.wC_Roll <>0 And s.wC_CommRate <=0) or (s.wI_Roll <>0 And s.wI_CommRate <=0) or 
				  (s.wS_Roll <>0 And s.wS_CommRate <=0) or (s.wCI_Roll <>0 And s.wCI_CommRate <=0) or
				  (s.wC_TotComm <> s.wC_Comm_Def or s.wI_TotComm <> s.wI_Comm_Def or s.wS_TotComm <> s.wS_Comm_Def or s.wCI_TotComm <> s.wCI_Comm_Def))
				  And (@pCompNo =0 Or s.wSettleCompNo=@pCompNo)
			Order by c.wDrinkGrp, c.wSortSeq, m.wShareGrp, m.wSort2
		*/
	END
--select * from #sDiffCommList s where s.wCompNo=@pCompNo And wAgentCodeIn='1600032478';return;
--select * from #sRateCheckList

	-----------------------------------------------------------------------------------		
	/**********************************************************************************/
	-- Calculate Default Commission
	;With TmpMthEndDefComm as (
		Select s.wCompNo, 
		((s.wRoll_C * r.wCommRateC) + (s.wRoll_S * r.wCommRateS) + (s.wRoll_I * r.wCommRateI) + (s.wRoll_CI * r.wCommRateCI))/@sBase as wTotDefComm,
		((s.wRoll_C * r.wDrinkRateC) + (s.wRoll_S * r.wDrinkRateS) + (s.wRoll_I * r.wDrinkRateI) + (s.wRoll_CI * r.wDrinkRateCI))/@sBase as wTotDefDrink,
		(s.wRoll_C * r.wCommRateC)/@sBase as wTotDefCommC, (s.wRoll_S * r.wCommRateS)/@sBase as wTotDefCommS,
		(s.wRoll_I * r.wCommRateI)/@sBase as wTotDefCommI, (s.wRoll_CI * r.wCommRateCI)/@sBase as wTotDefCommCI,
		r.wCommRateC, r.wCommRateS, r.wCommRateI, r.wCommRateCI
		From #sAgentRoll_Comp s	
		inner join #sDefCommRate_Comp r on r.wCompNo=s.wCompNo
	)	
	-- Get Month End Commission
	, TmpMthEndRolling as (
		Select d.wSettleCompNo as wCompNo, sum(wC_Roll+wS_Roll+wI_Roll+wCI_Roll)/@sBase as wTotRoll 
			From #sSettleTranDtl d
			Left Join mAgent m on m.wAgentCodeIn =d.wAgentCodeIn 
			Where wYearMth = @pYearMth and wTranType ='D' And d.wAgentCodeIn=d.wDnAgentCodeIn And d.wBonusType != 'BONUS'
				And ((@pLineGrp = '' 
						And isnull(m.wLineGrp,'') Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
						And isnull(m.wViewGrp,'') Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
					 ) Or
					 (@pLineGrp != '' And (m.wLineGrp=@pLineGrp Or m.wViewGrp=@pLineGrp)))
				And (@pCompNo = 0 or d.wSettleCompNo=@pCompNo)
			Group by d.wSettleCompNo
	)
	-- Sum all Different Rate 's Commission Different
	, TmpDiffRateCommList as (
		Select wCompNo, isnull(SUM(wCommDiff),0) as wDiffRateComm from #sDiffCommList Where wReportType='rRate_DiffList' Group by wCompNo
	)
	-- Compare Month End Commission with Default Commission 
	-- wCommExDiff (其他貨幣差額)
	Insert into #sDiffCommList
			(wReportType, wCS_CompNo, WCS_CName, wCS_TotRoll, wCS_TotComm, wCS_CommExDiff, wCS_DiffRateComm, wCS_TotDefComm,
			 wCS_CommDiff, wCS_CommRateC, wCS_CommRateS, wCS_CommRateI, wCS_CommRateCI, wCS_TotDefCommC, wCS_TotDefCommS, wCS_TotDefCommI, wCS_TotDefCommCI,
			 wCS_C_Comm, wCS_S_Comm, wCS_I_Comm, wCS_CI_Comm)
		Select 'rCompCommDiffSummary' as wReportType, 
			a.wCompNo, a.wCName, ad.wTotRoll, a.wTotComm, a.wCommExDiff, isnull(rd.wDiffRateComm,0) as wDiffRateComm, dc.wTotDefComm,
			(dc.wTotDefComm-(a.wTotComm-a.wCommExDiff-isnull(rd.wDiffRateComm,0))) as wCommDiff, 
			dc.wCommRateC, dc.wCommRateS, dc.wCommRateI, dc.wCommRateCI,
			dc.wTotDefCommC, dc.wTotDefCommS, dc.wTotDefCommI, dc.wTotDefCommCI,
			a.wC_Comm, a.wS_Comm, a.wI_Comm, a.wCI_Comm
		From
			(Select wSettleCompNo as wCompNo, c.wCName, c.wDrinkGrp, c.wSortSeq,
				SUM((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)) as wTotComm, 
				SUM((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)-round(((wC_Comm+wS_Comm+wI_Comm+wCI_Comm) / u.wFxRateDivide),0)) as wCommExDiff,
				SUM(round((wC_Drink+wS_Drink+wI_Drink+wCI_Drink) / u.wFxRateDivide,0)) as wTotDrink,
				SUM((CASE WHEN s.wBonusType='BONUS' THEN 0 ELSE s.wC_Roll END)) as wC_Roll, sum(s.wC_Comm) as wC_Comm,
				SUM((CASE WHEN s.wBonusType='BONUS' THEN 0 ELSE s.wS_Roll END)) as wS_Roll, sum(s.wS_Comm) as wS_Comm,
				SUM((CASE WHEN s.wBonusType='BONUS' THEN 0 ELSE s.wI_Roll END)) as wI_Roll, sum(s.wI_Comm) as wI_Comm,
				SUM((CASE WHEN s.wBonusType='BONUS' THEN 0 ELSE s.wCI_Roll END)) as wCI_Roll, sum(s.wCI_Comm) as wCI_Comm
			from #sSettleTranDtl s	
				Left Join mCompany c on c.wCompNo=s.wSettleCompNo
				Left Join mAgent m on m.wAgentCodeIn =s.wAgentCodeIn  
				Left Join #sCurrList u on u.wCurr = s.wCurrCode				
			Where s.wYearMth = @pYearMth and s.wTranType ='D'
				And ((@pLineGrp = '' 
						And isnull(m.wLineGrp,'') Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
						And isnull(m.wViewGrp,'') Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
					 ) Or
					 (@pLineGrp != '' And (m.wLineGrp=@pLineGrp Or m.wViewGrp=@pLineGrp)))
				And (@pCompNo = 0 or c.wCompNo=@pCompNo)
				And c.wLocationGrp = @pLocationGrp				
			Group by wSettleCompNo, c.wCName, c.wDrinkGrp, c.wSortSeq) a
			Left Join TmpMthEndRolling ad on ad.wCompNo=a.wCompNo
			Left Join TmpMthEndDefComm dc on dc.wCompNo=a.wCompNo
			Left Join TmpDiffRateCommList rd on rd.wCompNo = a.wCompNo
		Order by a.wDrinkGrp, a.wSortSeq

	-----------------------------------------------------------------------------------
	if (@pIsShowResultInOneGrid = 'Y') begin
		Select * from #sDiffCommList
	end
	else begin
		Select wReportType, wCName, wAgentCode_Old, wAgentCode,
					(CASE WHEN wRollTypeCode = 'C' THEN N'現金' WHEN wRollTypeCode = 'I' THEN 'IOU' 
							WHEN wRollTypeCode = 'S' THEN N'股本' WHEN wRollTypeCode = 'CI' THEN N'公U' END) as wRollTypeDesc,
					wCurr, wRolling, wDefCommRate , wCommRate, wDefComm, wComm, wCommDiff, wCompNo, wAgentCodeIn
			From #sDiffCommList
			Where (@pShowDiffRateList = 'Y' And wReportType = 'rRate_DiffList') Or (@pShowDiffCommProblemList = 'Y' And wReportType = 'rComm_DiffList')
			Order by wRid
		------------------------------------------------
		Select wCS_CompNo, WCS_CName, wCS_TotRoll, wCS_TotComm, wCS_CommExDiff, wCS_DiffRateComm, wCS_TotDefComm,
			   wCS_CommDiff, wCS_CommRateC, wCS_CommRateS, wCS_CommRateI, wCS_CommRateCI, wCS_TotDefCommC, wCS_TotDefCommS, wCS_TotDefCommI, wCS_TotDefCommCI,
			   wCS_C_Comm, wCS_S_Comm, wCS_I_Comm, wCS_CI_Comm
			From #sDiffCommList 
			Where wReportType = 'rCompCommDiffSummary'
		------------------------------------------------
		--if (@pRateCheckList != '') begin
		--	 return;
		--end
	end	
	

	-----------------------------------------------------------------------------------------------------
	/****** Use to check commission setting at empty agent field if not balacne *******
		;With TmpRollAgent as (
			Select t.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, SUM(rr.wRollRatio) as wRolling 
				From eRollTranDtl rd 
					inner join eRollTran t on t.wTranNo = rd.wTranNo
					inner join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID
					inner Join mAgent m on m.wAgentCodeIn = t.wAgentCodeIn 
				Where rd.wYear + rd.wMonth = '201302' 
					And m.wLineGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', '201302', @pLocationGrp) Where wLineGrp != '')
				Group by t.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode
				Having SUM(rr.wRollRatio) <>0
		)
		Select s.wCompNo, r.wAgentCodeIn, r.wRollTypeCode, r.wRolling,
				isnull((wCompCommRate+wCommRate01+wCommRate02+wCommRate03+wCommRate04+wCommRate05+wCommRate06+wCommRate07+wIntroCommRate01+wIntroCommRate02),0) as wCommRate,
				isnull((wCompDrinkRate+wDrinkRate01+wDrinkRate02+wDrinkRate03+wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+wIntroDrinkRate01+wIntroDrinkRate02),0) as wDrinkRate,
				r.wRolling * (isnull((wCompCommRate+wCommRate01+wCommRate02+wCommRate03+wCommRate04+wCommRate05+wCommRate06+wCommRate07+
									wIntroCommRate01+wIntroCommRate02),0)/10000) as wComm,
				r.wRolling * (isnull((wCompDrinkRate+wDrinkRate01+wDrinkRate02+wDrinkRate03+wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+
									wIntroDrinkRate01+wIntroDrinkRate02),0)/10000) as wDrink
			From TmpRollAgent r
				Left Join eSettleItemSet s on r.wCompNo=s.wCompNo and r.wAgentCodeIn=s.wAgentCodeIn And r.wRollTypeCode=s.wRollTypeCode
		Where s.wType!='D' And s.wLineGrp='' And (s.wEffectYearMth <= '201302' And (s.wExpireYearMth='' or s.wExpireYearMth>= '201302'))
			And ((wCompCodeIn = '' And (wCompCommRate + wCompDrinkRate) <>0) or (wAgentCodeIn01 = '' And (wCommRate01 + wDrinkRate01) <>0) or
				 (wAgentCodeIn02 = '' And (wCommRate02 + wDrinkRate02) <>0) or (wAgentCodeIn03 = '' And (wCommRate03 + wDrinkRate03) <>0) or 
				 (wAgentCodeIn04 = '' And (wCommRate04 + wDrinkRate04) <>0) or (wAgentCodeIn05 = '' And (wCommRate05 + wDrinkRate05) <>0) or 
				 (wAgentCodeIn06 = '' And (wCommRate06 + wDrinkRate06) <>0) or (wAgentCodeIn07 = '' And (wCommRate07 + wDrinkRate07) <>0) or 
				 (wIntroducerCodeIn01 = '' And (wIntroCommRate01 + wIntroDrinkRate01) <>0) or (wIntroducerCodeIn02 = '' And (wIntroCommRate02 + wIntroDrinkRate02) <>0))		
	****/

	-----------------------------------------------------------------------------------------------------
	/****** Use to Check the rolling amount if not balance ***************
		;With TmpCompAgentRoll as (
			Select s1.wCompNo, s1.wAgentCodeIn, c.wDrinkGrp, c.wSortSeq,
					max(isnull([C],0))/10000 as wRoll_C, max(isnull([S],0))/10000 as wRoll_S, max(isnull([I],0))/10000 as wRoll_I, max(isnull([CI],0))/10000 as wRoll_CI
				From (
					Select t.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, SUM(rr.wRollRatio) as wRolling from eRollTranDtl rd 
						inner join eRollTran t on t.wTranNo = rd.wTranNo
						inner join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID
						inner Join mAgent m on m.wAgentCodeIn = t.wAgentCodeIn 
					Where rd.wYear + rd.wMonth ='201302' And rd.wCompNo = 25
						And m.wLineGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', '201302', @pLocationGrp) Where wLineGrp != '')
					Group by t.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode
				) as p
				pivot (max(wRolling) for wRollTypeCode In ([C], [S], [I], [CI])) as s1
				Left Join mCompany c on c.wCompNo=s1.wCompNo
				Group by s1.wCompNo, s1.wAgentCodeIn, c.wDrinkGrp, c.wSortSeq
		)
		,TmpRoll as (
			Select wSettleCompNo, wDnAgentCodeIn as wAgentCodeIn, 
				max(s.wC_Roll)/ 10000 as wC_Roll, sum(s.wC_CommRate) as wC_CommRate, 
				max(s.wS_Roll)/ 10000 as wS_Roll, sum(s.wS_CommRate) as wS_CommRate, 
				max(s.wI_Roll)/ 10000 as wI_Roll, sum(s.wI_CommRate) as wI_CommRate, 
				max(s.wCI_Roll)/ 10000 as wCI_Roll, sum(s.wCI_CommRate) as wCI_CommRate, 
				(max(s.wC_Roll) * sum(s.wC_CommRate))+(max(s.wS_Roll) * sum(s.wS_CommRate))+(max(s.wI_Roll) * sum(s.wI_CommRate))+(max(s.wCI_Roll) * sum(s.wCI_CommRate)) as wTotComm1, 
				sum(s.wCurTotComm) wTotComm2, (max(s.wC_Roll) * sum(s.wC_CommRate))+(max(s.wS_Roll) * sum(s.wS_CommRate))+(max(s.wI_Roll) * sum(s.wI_CommRate))+(max(s.wCI_Roll) * 
					sum(s.wCI_CommRate)) - sum(s.wCurTotComm) as wDiff
				from eSettleTranDtl s
				Where s.wSettleCompNo = 25 And s.wYearMth ='201302' And s.wTranType ='D'	
				Group by s.wSettleCompNo, s.wDnAgentCodeIn 
		)
		Select r.wAgentCodeIn, m.wAgentCode, r.wRoll_C, r.wRoll_S, r.wRoll_I, r.wRoll_CI, s.wC_Roll, s.wS_Roll, s.wI_Roll, s.wCI_Roll 
			from TmpCompAgentRoll r
			Left join TmpRoll s on r.wCompNo = s.wSettleCompNo And r.wAgentCodeIn = s.wAgentCodeIn
			Left Join mAgent m on m.wAgentCodeIn = r.wAgentCodeIn
			Where (s.wC_Roll <> r.wRoll_C or s.wS_Roll <> r.wRoll_S or s.wI_Roll <> r.wRoll_I or s.wCI_Roll <> r.wRoll_CI) or s.wAgentCodeIn is null

	****/

	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sDiffCommList') IS NOT NULL
		DROP TABLE #sDiffCommList
	IF OBJECT_ID('tempdb..#sRateCheckList') IS NOT NULL
		DROP TABLE #sRateCheckList
	IF OBJECT_ID('tempdb..#sAgentRoll') IS NOT NULL
		DROP TABLE #sAgentRoll
	IF OBJECT_ID('tempdb..#sAgentRoll_Comp') IS NOT NULL 
		DROP TABLE #sAgentRoll_Comp
	IF OBJECT_ID('tempdb..#sDefCommRate') IS NOT NULL 
		DROP TABLE #sDefCommRate
	IF OBJECT_ID('tempdb..#sDefCommRate_Comp') IS NOT NULL
		DROP TABLE #sDefCommRate_Comp
	IF OBJECT_ID('tempdb..#sAgentCommRate') IS NOT NULL
		DROP TABLE #sAgentCommRate
	IF OBJECT_ID('tempdb..#sSettleTranDtl') IS NOT NULL
		DROP TABLE #sSettleTranDtl


END






GO
