SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRptSettleInstantLst]
(	
	/*
	-- Get Settled Instant Payment List 
		exec dbo.spqGetRptSettleInstantLst 0, '10', '', '','201410', null, '', null, null,'','',''
		exec dbo.spqGetRptSettleInstantLst 0, '', '', '','', null, '', null, null,'','','ROYALTY'

	*/
	@pCompNo int,
	@pCompanies nvarchar(200),
	@pAgentCodeIn varchar(18),
	@pLineGrp nvarchar(10),
	@pYrMth nvarchar(6),	
	@pShiftDate datetime,
	@pShift nvarchar(1),
	@pFDate datetime,
    @pTDate datetime,
	@pInstantCardCodeIn nvarchar(18),
	@pSettleType char(2),
	@pEliteMember varchar(15)
)
AS
BEGIN
	
	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	
	/*
	
	--Header
	戶口	中文名稱 結帳廳名	入數日期	更	即出日期	轉碼(萬)	佣金	
	  
	    前津貼		        欠前消費		     支出		        卡支出	
	(共用)	(不共用)	(共用)	(不共用)	(共用)	(不共用)	(共用)	(不共用)	超額消費	即差咭	實出佣金	
	
	--Details
	廳名	轉碼(萬)	佣金	前津貼	欠前消費	支出	卡支出	超額消費	
	
	-- Related Instant Card
	相關戶口類別	相關戶口	金額

	-- Auto Transfer Card Details
	轉帳來自	轉帳金額
	*/

	/*
	-- Fox edmx
	Select
		cast(0 as BIGINT)			as rSettleRID,
		cast('' as  NVARCHAR(30))	as rSettleTranNo,
		cast('' as  VARCHAR(18))	as rAgentCodeIn,
		cast('' as  NVARCHAR(20))	as rAgentCode,		
		cast('' as  NVARCHAR(30))	as rAgentCode_Display,	
		cast('' as  NVARCHAR(30))	as rAgentCName,	
		cast(0 as int)				as rCompNo,
		cast('' as  NVARCHAR(30))	as rCompCName,	
		cast(null as datetime )		as rDate,
		cast('' as  NVARCHAR(1))	as rShift,
		cast(null as DATETIME)		as rCurDateTime,
		cast(0 as NUMERIC(22,4))	as rRollAmt,
		cast(0 as NUMERIC(18,4))	as rCommission,
		cast(0 as NUMERIC(18,4))	as rBFDrinkShare,
		cast(0 as NUMERIC(18,4))	as rBFDrinkNonShare,
		cast(0 as NUMERIC(18,4))	as rBFExpShare,
		cast(0 as NUMERIC(18,4))	as rBFExpNonShare,
		cast(0 as NUMERIC(18,4))	as rCurTotDrinkShare,
		cast(0 as NUMERIC(18,4))	as rCurTotDrinkNonShare,
		cast(0 as NUMERIC(18,4))	as rCurTotExpShare,
		cast(0 as NUMERIC(18,4))	as rCurTotExpNonShare,
		cast(0 as NUMERIC(18,4))	as rCurTotExpCardShare,
		cast(0 as NUMERIC(18,4))	as rCurTotExpCardNonShare,
		cast(0 as NUMERIC(18,4))	as rExpRemain,
		cast(0 as NUMERIC(18,4))	as rDiffCardAmt,
		cast(0 as NUMERIC(18,4))	as rCommissionCutoff,
		cast(0 as BIGINT)			as rSettleRID_Dtl,
		cast(0 as int)				as rRollCompNo_Dtl,		
		cast('' as NVARCHAR(30))	as rRollCompCName_Dtl,	
		cast(0 as NUMERIC(22,4))	as rRollAmt_Dtl,
		cast(0 as NUMERIC(18,4))	as rCommission_Dtl,
		cast(0 as NUMERIC(18,4))	as rBFDrink_Dtl,		
		cast(0 as NUMERIC(18,4))	as rBFExp_Dtl,
		cast(0 as NUMERIC(18,4))	as rDrink_Dtl,
		cast(0 as NUMERIC(18,4))	as rExp_Dtl,
		cast(0 as NUMERIC(18,4))	as rExpCard_Dtl,
		cast(0 as NUMERIC(18,4))	as rExpRemain_Dtl,
		cast('' as  NVARCHAR(10))	as rCardType_Dtl,
		cast('' as  NVARCHAR(20))	as rCardCodeIn_Dtl,	
		cast('' as  NVARCHAR(20))	as rCardCode_Dtl,
		cast('' as  NVARCHAR(30))	as rCardCode_Display_Dtl,
		cast('' as VARCHAR(5))		as rCardCurrCode_Dtl,
		cast(0 as NUMERIC(22,4))	as rCardAmt_Dtl,
		cast(0 as int)				as rTxFrCompNo_Dtl,
		cast('' as  NVARCHAR(30))	as rTxFrCompCName_Dtl,
		cast(0 as NUMERIC(18,4))	as rTxAmt_Dtl,
		cast('' as CHAR(2))			as rSettleType,
		cast('' as nvarchar(20))	as rEliteMemberName		
	return	
	*/

	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn	NVARCHAR(20)
	) 
	 CREATE CLUSTERED INDEX idx_tmp_taExcludeAgentLst ON #TmpExcludeAgentLst(rAgentCodeIn)

	CREATE TABLE #TmpRptResult
	(
		rGrpSeq					INT NOT NULL DEFAULT 0,
		rSettleRID				BIGINT DEFAULT 0,		
		rSettleTranNo			NVARCHAR(20) ,
		rAgentCodeIn			VARCHAR(18) ,		
		rAgentCode				NVARCHAR(20) ,		
		rAgentCode_Display		NVARCHAR(30) ,		
		rAgentCName				NVARCHAR(30) ,
		rCompNo					INT null,		
		rCompCName				NVARCHAR(30) ,
		rDate					DATETIME,
		rShift					NVARCHAR(1)  ,
		rCurDateTime			DATETIME,
		rRollAmt				NUMERIC(22,4) DEFAULT 0,
		rCommission				NUMERIC(18,4) DEFAULT 0,
		rBFDrinkShare			NUMERIC(18,4) DEFAULT 0,
		rBFDrinkNonShare		NUMERIC(18,4) DEFAULT 0,
		rBFExpShare				NUMERIC(18,4) DEFAULT 0,
		rBFExpNonShare			NUMERIC(18,4) DEFAULT 0,
		rCurTotDrinkShare		NUMERIC(18,4) DEFAULT 0,
		rCurTotDrinkNonShare	NUMERIC(18,4) DEFAULT 0,
		rCurTotExpShare			NUMERIC(18,4) DEFAULT 0,
		rCurTotExpNonShare		NUMERIC(18,4) DEFAULT 0,
		rCurTotExpCardShare		NUMERIC(18,4) DEFAULT 0,
		rCurTotExpCardNonShare	NUMERIC(18,4) DEFAULT 0,
		rExpRemain				NUMERIC(18,4) DEFAULT 0,
		rDiffCardAmt			NUMERIC(18,4) DEFAULT 0,
		rCommissionCutoff		NUMERIC(18,4) DEFAULT 0,
		rSettleTranNo_Dtl		NVARCHAR(20) ,
		rSettleRID_Dtl			BIGINT DEFAULT 0,
		rRollCompNo_Dtl			INT null,
		rRollCompCName_Dtl		NVARCHAR(30) ,
		rRollAmt_Dtl			NUMERIC(22,4) DEFAULT 0,
		rCommission_Dtl			NUMERIC(18,4) DEFAULT 0,
		rBFDrink_Dtl			NUMERIC(18,4) DEFAULT 0,
		rBFExp_Dtl				NUMERIC(18,4) DEFAULT 0,
		rDrink_Dtl				NUMERIC(18,4) DEFAULT 0,
		rExp_Dtl				NUMERIC(18,4) DEFAULT 0,
		rExpCard_Dtl			NUMERIC(18,4) DEFAULT 0,
		rExpRemain_Dtl			NUMERIC(18,4) DEFAULT 0,
		rSettleTranNoCard_Dtl	NVARCHAR(20) ,
		rCardType_Dtl			NVARCHAR(10) ,
		rCardCodeIn_Dtl			NVARCHAR(20) ,		
		rCardCode_Dtl			NVARCHAR(20) ,
		rCardCode_Display_Dtl	NVARCHAR(30) ,
		rCardCurrCode_Dtl		VARCHAR(5) ,
		rCardAmt_Dtl			NUMERIC(22,4) DEFAULT 0,
		rSettleTranNoTxFr_Dtl	NVARCHAR(20) ,
		rTxFrCompNo_Dtl			INT NULL,
		rTxFrCompCName_Dtl		NVARCHAR(30) ,
		rTxAmt_Dtl				NUMERIC(18,4) DEFAULT 0,
		rKey					BIGINT NULL,
		rSettleType				CHAR(2),
		rEliteMemberName		NVARCHAR(20) 
	)
	 CREATE CLUSTERED INDEX idx_tmp_taRptResult ON #TmpRptResult(rAgentCodeIn)
	
	CREATE TABLE  #TmpCompList
	(
		rCompNo			INT
	)
	 CREATE CLUSTERED INDEX idx_tmp_taCompList ON #TmpCompList(rCompNo)
	
	Create TABLE #TmpHeaderList
	(
		rKey					BIGINT NOT NULL,				
		rSettleRID				BIGINT NOT NULL DEFAULT 0,	
		rSettleTranNo			NVARCHAR(20),
		rCompNo					INT NULL,
		rAgentCodeIn			VARCHAR(18),
		rAgentCode				NVARCHAR(20),
		rAgentCode_Display		NVARCHAR(30),
		rAgentCName				NVARCHAR(30),
		rCompCName				NVARCHAR(30),
		rDate					DATETIME,
		rShift					NVARCHAR(1),
		rCurDateTime			DATETIME,
		rRolling				NUMERIC(22,4) DEFAULT 0,
		rCommission				NUMERIC(18,4) DEFAULT 0,
		rBFDrinkShare			NUMERIC(18,4) DEFAULT 0,
		rBFDrinkNonShare		NUMERIC(18,4) DEFAULT 0,
		rBFExpShare				NUMERIC(18,4) DEFAULT 0,
		rBFExpNonShare			NUMERIC(18,4) DEFAULT 0,
		rCurTotDrinkShare		NUMERIC(18,4) DEFAULT 0,
		rCurTotDrinkNonShare	NUMERIC(18,4) DEFAULT 0,
		rCurTotExpShare			NUMERIC(18,4) DEFAULT 0,
		rCurTotExpNonShare		NUMERIC(18,4) DEFAULT 0,
		rCurTotExpCardShare		NUMERIC(18,4) DEFAULT 0,
		rCurTotExpCardNonShare	NUMERIC(18,4) DEFAULT 0,
		rExpRemain				NUMERIC(18,4) DEFAULT 0,
		rDiffCardAmt			NUMERIC(18,4) DEFAULT 0,
		rCommissionCutoff		NUMERIC(18,4) DEFAULT 0,
		rToAgentCodeIn			VARCHAR(18),
		rToExpCard2CodeIn		NVARCHAR(18),
		rToDiffCardCodeIn		NVARCHAR(18),
		rRefChipMoveTranNo		NVARCHAR(20),
		rSettleType				CHAR(2),
		rEliteMemberName		NVARCHAR(20) 
	)
	 CREATE CLUSTERED INDEX idx_tmp_taHeaderList ON #TmpHeaderList(rAgentCodeIn)
	
	Create TABLE #TmpDtlList
	(
		rKey					BIGINT NOT NULL,
		rSettleRID_Dtl			BIGINT NOT NULL DEFAULT 0,
		rSettleTranNo			NVARCHAR(20),
		rSettleCompNo			INT NULL,
		rCompCName				NVARCHAR(30),
		rRolling				NUMERIC(22,4) DEFAULT 0,
		rCommission				NUMERIC(18,4) DEFAULT 0,
		rBFDrink				NUMERIC(18,4) DEFAULT 0,
		rBFExp					NUMERIC(18,4) DEFAULT 0,
		rCurTotDrink			NUMERIC(18,4) DEFAULT 0,
		rCurTotExp				NUMERIC(18,4) DEFAULT 0,
		rCurTotExpCard			NUMERIC(18,4) DEFAULT 0,
		rExpRemain				NUMERIC(18,4) DEFAULT 0		
	)
	Create TABLE #TmpCardDtlList
	(
		rKey					BIGINT NOT NULL,	
		rSettleTranNo			NVARCHAR(20),
		rSettleCompNo			INT NULL,
		rCompCName				NVARCHAR(30),
		rCardType				NVARCHAR(20),
		rCardCodeIn				NVARCHAR(18),
		rCardCode				NVARCHAR(20),					
		rCardCode_Display		NVARCHAR(30),					
		rCardAmt				NUMERIC(18,4) DEFAULT 0,
		rCardCurrCode			VARCHAR(5) 		
	)
	 CREATE CLUSTERED INDEX idx_tmp_taCardDtlList ON #TmpCardDtlList(rSettleTranNo)
	
	Create TABLE #TmpTransferDtlList
	(
		rKey					BIGINT NOT NULL,	
		rSettleTranNo			NVARCHAR(20),
		rSettleCompNo			INT NULL,
		rCompCName				NVARCHAR(30),
		rTxFxAmt				NUMERIC(18,4) DEFAULT 0		
	)
	 CREATE CLUSTERED INDEX idx_tmp_taTransferDtlList ON #TmpTransferDtlList(rSettleTranNo)
	
	Create Table #TmpMergeList
	(	
		rSettleTranNo			NVARCHAR(20),
		rKey					BIGINT NULL											-- Row No.
	)
	 CREATE CLUSTERED INDEX idx_tmp_taMergeList ON #TmpMergeList(rSettleTranNo)
	

    Declare @sBase NUMERIC(18,4)
    SET @sBase = 10000;
	
	
	INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
						
	INSERT INTO #TmpCompList(rCompNo)
		SELECT item FROM dbo.fnSplit(@pCompanies,',')
		
	INSERT INTO #TmpHeaderList (rKey, rSettleRID, rSettleTranNo, rCompNo,	rAgentCodeIn, rAgentCode, rAgentCode_Display, rAgentCName, rCompCName, rDate, rShift, rCurDateTime,
								rRolling, rCommission, rExpRemain, rDiffCardAmt, rCommissionCutoff, rToAgentCodeIn, 
								rToExpCard2CodeIn, rToDiffCardCodeIn, rRefChipMoveTranNo,rSettleType, rEliteMemberName)
	SELECT	(ROW_NUMBER() over (PARTITION BY e.wSettleTranNo Order by e.RowID )) as rKey,
			e.RowID, e.wSettleTranNo , e.wCompNo, e.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, c.wCName, e.wDate, e.wShift, e.wCurDateTime, 
			(e.wC_Roll/@sBase)  as wRolling, e.wCommission, e.wExpRemain , isnull(ct.wCashChip,0), e.wCommissionCutoff, e.wToAgentCodeIn, 
			e.wToExpCard2CodeIn, e.wToDiffCardCodeIn, e.wRefChipMoveTranNo ,e.wSettleType, v.wEliteMemberName
	FROM eSettleTranInstant e
	inner join mAgent m on m.wAgentCodeIn=e.wAgentCodeIn
	inner join mCompany c on c.wCompNo =e.wCompNo
	inner join vwSettleTranInstant v on v.wSettleTranNo =e.wSettleTranNo 
	left join eChipTran ct on e.wSettleTranNo =ct.wSettleInstantTranNo and ct.wAgentCodeIn=e.wToDiffCardCodeIn
	where e.wType='NORMAL' and m.wType='AGENT'
		  and (@pYrMth ='' or e.wYearMth =@pYrMth )
		  and (@pShiftDate is null or e.wDate = @pShiftDate)
		  and (@pShift ='' or e.wShift =@pShift)
		  and (@pAgentCodeIn ='' or e.wAgentCodeIn =@pAgentCodeIn)
		  and (@pFDate is null or e.wCurDateTime between @pFDate and @pTDate)
		  and e.wCompNo in (Select rCompNo from #TmpCompList)
		  and ((@pLineGrp = '' AND not exists 
										(select * from #TmpExcludeAgentLst t 
											where t.rAgentCodeIn = e.wAgentCodeIn and t.rCompNo = e.wCompNo))
										OR m.wLineGrp = @pLineGrp)
		  and (@pInstantCardCodeIn ='' or e.wToAgentCodeIn=@pInstantCardCodeIn)
		  and (@pSettleType = '' OR e.wSettleType = @pSettleType)
		  and (@pEliteMember ='ALL' OR isnull(e.wEliteMember,'')=@pEliteMember) 
	
	update h set h.rBFDrinkShare=d.wBFDrinkShare,
				 h.rBFDrinkNonShare=d.wBFDrinkNonShare,
				 h.rBFExpShare =d.wBFExpShare,
				 h.rBFExpNonShare =d.wBFExpNonShare, 		
				 h.rCurTotDrinkShare=d.wCurTotDrinkShare, 			
				 h.rCurTotDrinkNonShare=d.wCurTotDrinkNonShare,		
				 h.rCurTotExpShare=d.wCurTotExpShare, 			
				 h.rCurTotExpNonShare=d.wCurTotExpNonShare,		
				 h.rCurTotExpCardShare=d.wCurTotExpCardShare, 		
				 h.rCurTotExpCardNonShare=d.wCurTotExpCardNonShare 	
	from #TmpHeaderList h
	left join 
		(Select wSettleTranNo,
			sum((case when wDrinkGrp =0 then wBFDrink else 0 end)) as wBFDrinkShare,
			sum((case when wDrinkGrp =1 then wBFDrink else 0 end)) as wBFDrinkNonShare,
			sum((case when wDrinkGrp =0 then wBFExp else 0 end)) as wBFExpShare,
			sum((case when wDrinkGrp =1 then wBFExp else 0 end)) as wBFExpNonShare,
			sum((case when wDrinkGrp =0 then wCurTotDrink else 0 end)) as wCurTotDrinkShare,
			sum((case when wDrinkGrp =1 then wCurTotDrink else 0 end)) as wCurTotDrinkNonShare,
			sum((case when wDrinkGrp =0 then wCurTotExp else 0 end)) as wCurTotExpShare,
			sum((case when wDrinkGrp =1 then wCurTotExp else 0 end)) as wCurTotExpNonShare,
			sum((case when wDrinkGrp =0 then wCurTotExp_Card else 0 end)) as wCurTotExpCardShare,
			sum((case when wDrinkGrp =1 then wCurTotExp_Card else 0 end)) as wCurTotExpCardNonShare
		from eSettleTranInstantDtl 
		where wTranType='H'
		group by wSettleTranNo) as d on d.wSettleTranNo=h.rSettleTranNo
	
	-- Details List

	INSERT INTO #TmpDtlList (rKey, rSettleRID_Dtl, rSettleTranNo,	rSettleCompNo, rCompCName,	rRolling,
							rCommission, rBFDrink, rBFExp, rCurTotDrink, rCurTotExp,
							rCurTotExpCard,	rExpRemain)
	SELECT (ROW_NUMBER() over (PARTITION BY d.wSettleTranNo Order by d.RowID )) as rKey,
		d.RowID, d.wSettleTranNo, d.wSettleCompNo, m.wCName , d.wC_Roll/@sBase, d.wCommission, d.wBFDrink, d.wBFExp, d.wCurTotDrink, d.wCurTotExp,
		d.wCurTotExp_Card , d.wExpRemain 				   
	FROM eSettleTranInstantDtl d
	LEFT JOIN mCompany m on m.wCompNo =d.wSettleCompNo 
	WHERE wSettleTranNo in (Select rSettleTranNo from #TmpHeaderList)
			and d.wTranType ='H'
	order by d.wSettleTranNo, d.RowID 

	-- Card List

	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCardCurrCode, rCardAmt)
		Select 1 as rKey,
				rSettleTranNo, e.wCompNo, m.wCName , N'即出咭', t.rToAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCurrCode, e.wCashChip *-1
		from #TmpHeaderList t
		left join eChipTran e on e.wSettleInstantTranNo =t.rSettleTranNo and e.wAgentCodeIn =t.rToAgentCodeIn  
		left join mCompany m on m.wCompNo =e.wCompNo 
		inner join mAgent a on a.wAgentCodeIn =t.rToAgentCodeIn 
		where isnull(rToAgentCodeIn,'') <>'' and isnull(e.wCashChip,0)<>0 and a.wType='AGENT'

	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCardCurrCode, rCardAmt)	
		Select (Select count(*) from #TmpCardDtlList where rSettleTranNo =t.rSettleTranNo )+1 as rKey, 
			rSettleTranNo, e.wCompNo, m.wCName , N'消費咭', t.rToExpCard2CodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCurrCode, e.wCashChip
		from #TmpHeaderList t
		left join eChipTran e on e.wSettleInstantTranNo =t.rSettleTranNo and e.wAgentCodeIn =t.rToExpCard2CodeIn  
		left join mCompany m on m.wCompNo =e.wCompNo 
		inner join mAgent a on a.wAgentCodeIn =t.rToExpCard2CodeIn 
		where isnull(rToExpCard2CodeIn,'')<>'' and isnull(e.wCashChip,0)<>0 
		--and a.wType='AGENT'

	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCardCurrCode, rCardAmt)		
		Select (Select count(*) from #TmpCardDtlList where rSettleTranNo =t.rSettleTranNo )+1 as rKey, 
			t.rSettleTranNo, e.wCompNo, m.wCName , N'即差', t.rToDiffCardCodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCurrCode, e.wCashChip
		from #TmpHeaderList t
		left join eChipTran e on e.wSettleInstantTranNo =t.rSettleTranNo and e.wAgentCodeIn =t.rToDiffCardCodeIn
		left join mCompany m on m.wCompNo =e.wCompNo 
		inner join mAgent a on a.wAgentCodeIn =t.rToDiffCardCodeIn
		where isnull(t.rToDiffCardCodeIn,'')<>'' and isnull(e.wCashChip,0)<>0
		--and a.wType='AGENT'
		order by rSettleTranNo

	-- 即出咭轉帳
	INSERT INTO #TmpTransferDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName, rTxFxAmt)		
		SELECT (ROW_NUMBER() over (PARTITION BY e.wSettleInstantTranNo Order by e.RowID )) as rKey,
				h.rSettleTranNo, e.wCompNo, m.wCName, e.wCashChip  
		FROM #TmpHeaderList h		
		LEFT JOIN eChipTran e on e.wSettleInstantTranNo =h.rRefChipMoveTranNo 
				and e.wTranType ='CR' and e.wSettleInstantTranNo is not null 
				and h.rToAgentCodeIn =e.wAgentCodeIn 
		LEFT JOIN mCompany m on m.wCompNo =e.wCompNo 
		where		e.wTranType ='CR' and e.wSettleInstantTranNo is not null 
		order by e.wSettleInstantTranNo, e.RowID 
		
		
		
		Insert into #TmpMergeList (rSettleTranNo , rKey)		
			Select rSettleTranNo, rKey from #TmpHeaderList 
			union
			Select rSettleTranNo, rKey from #TmpDtlList 
			union
			Select rSettleTranNo, rKey from #TmpCardDtlList 
			union
			Select rSettleTranNo, rKey from #TmpTransferDtlList 
	

		--Select * from #TmpMergeList order by rSettleTranNo , rKey 

		insert into #TmpRptResult (rGrpSeq, rSettleRID, rSettleTranNo, rAgentCodeIn, rAgentCode, rAgentCode_Display, 
				  				rAgentCName, rCompNo, rCompCName,
								rDate, rShift, rCurDateTime, rRollAmt,
								rCommission, 
								rBFDrinkShare,	rBFDrinkNonShare,
								rBFExpShare, rBFExpNonShare, 
								rCurTotDrinkShare, rCurTotDrinkNonShare,
								rCurTotExpShare, rCurTotExpNonShare,	
								rCurTotExpCardShare, rCurTotExpCardNonShare,
								rExpRemain,	rDiffCardAmt, rCommissionCutoff,
								rSettleTranNo_Dtl,
								rSettleRID_Dtl,
								rRollCompNo_Dtl, rRollCompCName_Dtl, rRollAmt_Dtl,
								rCommission_Dtl, rBFDrink_Dtl,
								rBFExp_Dtl,	rDrink_Dtl, rExp_Dtl, 
								rExpCard_Dtl,	rExpRemain_Dtl,
								rSettleTranNoCard_Dtl,
								rCardType_Dtl, rCardCodeIn_Dtl, 
								rCardCode_Dtl, rCardCode_Display_Dtl,
								rCardAmt_Dtl, 
								rSettleTranNoTxFr_Dtl,
								rTxFrCompNo_Dtl, rTxFrCompCName_Dtl,
								rTxAmt_Dtl, rKey,rSettleType, rEliteMemberName, rCardCurrCode_Dtl)
		Select	(ROW_NUMBER() OVER (PARTITION BY m.rSettleTranNo order by m.rSettleTranNo, m.rKey)), h.rSettleRID, h.rSettleTranNo, h.rAgentCodeIn, h.rAgentCode, h.rAgentCode_Display, 
			 	h.rAgentCName, h.rCompNo, h.rCompCName, 
				h.rDate, h.rShift, 	h.rCurDateTime,	h.rRolling, 
				h.rCommission, 
				h.rBFDrinkShare, h.rBFDrinkNonShare,
				h.rBFExpShare, h.rBFExpNonShare,
				h.rCurTotDrinkShare, h.rCurTotDrinkNonShare,
				h.rCurTotExpShare, h.rCurTotExpNonShare,
				h.rCurTotExpCardShare, h.rCurTotExpCardNonShare,
				h.rExpRemain, h.rDiffCardAmt, 
				h.rCommissionCutoff,	
				d.rSettleTranNo, 
				d.rSettleRID_Dtl,
				d.rSettleCompNo, d.rCompCName,	d.rRolling,
				d.rCommission, d.rBFDrink, 
				d.rBFExp, d.rCurTotDrink, d.rCurTotExp,
				d.rCurTotExpCard, d.rExpRemain, 
				c.rSettleTranNo, 
				c.rCardType as rCardType_Dtl, c.rCardCodeIn as rCardCodeIn_Dtl, 
				c.rCardCode as rCardCode_Dtl, c.rCardCode_Display as rCardCode_Display_Dtl,
				c.rCardAmt as rCardAmt_Dtl, 
				t.rSettleTranNo,
				t.rSettleCompNo as rTxFrCompNo_Dtl, t.rCompCName as rTxFrCompCName_Dtl,
				t.rTxFxAmt as rTxAmt_Dtl, m.rKey, h.rSettleType, h.rEliteMemberName,
				c.rCardCurrCode 
		from #TmpMergeList m
		left join #TmpHeaderList h on h.rSettleTranNo =m.rSettleTranNo and h.rKey =m.rKey 
		left join #TmpDtlList d on d.rSettleTranNo=m.rSettleTranNo and d.rKey =m.rKey 
		left join #TmpCardDtlList c on c.rSettleTranNo =m.rSettleTranNo and c.rKey =m.rKey
		left join #TmpTransferDtlList t on t.rSettleTranNo =m.rSettleTranNo and t.rKey =m.rKey
		order by m.rSettleTranNo , m.rKey 
	
	update #TmpRptResult set rSettleTranNo  = (case when rSettleTranNo_Dtl is not null then
													rSettleTranNo_Dtl else
													(case when rSettleTranNoCard_Dtl is not null then
													rSettleTranNoCard_Dtl else
																rSettleTranNoTxFr_Dtl 
													end) 
											   end)
	where rSettleTranNo is null

	update t set rCurDateTime =(Select Top 1 rCurDateTime from #TmpRptResult 
								where rSettleTranNo =t.rSettleTranNo 
										and rCurDateTime is not null)
	from #TmpRptResult t


	update t set	rAgentCode=null,	
					rAgentCode_Display=null, 
					rAgentCName=null, 
					rCompCName=null,	
					rDate=null, 
					rShift=null, 
					rCurDateTime=null,
					rRollAmt=null, 
					rCommission=null, 
					rBFDrinkShare=null,
					rBFDrinkNonShare=null, 
					rBFExpShare=null,
					rBFExpNonShare=null, 
					rCurTotDrinkShare=null, 
					rCurTotDrinkNonShare=null, 
					rCurTotExpShare=null, 
					rCurTotExpNonShare=null, 
					rCurTotExpCardShare=null, 
					rCurTotExpCardNonShare=null,
					rExpRemain=null,
					rDiffCardAmt=null,
					rCommissionCutoff=null,
					rSettleRID_Dtl=null,
					rRollCompNo_Dtl=null, rRollCompCName_Dtl=null,
					rRollAmt_Dtl=null, rCommission_Dtl=null, rBFDrink_Dtl=null,
					rBFExp_Dtl=null, rDrink_Dtl=null, rExp_Dtl=null, 
					rExpCard_Dtl=null,	rExpRemain_Dtl=null
	from #TmpRptResult t where rGrpSeq >1

	
	-- Return Result
	Select rSettleRID,	rSettleTranNo,	rAgentCodeIn,	
		rAgentCode,	rAgentCode_Display, rAgentCName, rCompNo,
		rCompCName,	rDate, rShift, rCurDateTime,
		rRollAmt, rCommission, rBFDrinkShare,
		rBFDrinkNonShare, rBFExpShare,
		rBFExpNonShare, 
		rCurTotDrinkShare, rCurTotDrinkNonShare, 
		rCurTotExpShare, rCurTotExpNonShare, 
		rCurTotExpCardShare, rCurTotExpCardNonShare,	
		rExpRemain,
		rDiffCardAmt, rCommissionCutoff,
		rSettleRID_Dtl,
		rRollCompNo_Dtl, rRollCompCName_Dtl,
		rRollAmt_Dtl, rCommission_Dtl, rBFDrink_Dtl,
		rBFExp_Dtl,	
		rDrink_Dtl,
		rExp_Dtl, rExpCard_Dtl,	rExpRemain_Dtl,
		rCardType_Dtl, rCardCodeIn_Dtl,	rCardCode_Dtl, rCardCode_Display_Dtl, rCardCurrCode_Dtl,
		rCardAmt_Dtl, rTxFrCompNo_Dtl, rTxFrCompCName_Dtl,
		rTxAmt_Dtl ,RTRIM(rSettleType) AS rSettleType, rEliteMemberName
	from #TmpRptResult 
	--order by rCurDateTime, rSettleTranNo , rKey 
	order by  rSettleTranNo, rGrpSeq ,rCurDateTime, rKey 

	
	IF OBJECT_ID('tempdb..#TmpTransferDtlList') IS NOT NULL
		DROP TABLE #TmpTransferDtlList
	IF OBJECT_ID('tempdb..#TmpMergeList') IS NOT NULL
		DROP TABLE #TmpMergeList
	IF OBJECT_ID('tempdb..#TmpExcludeAgentLst') IS NOT NULL
		DROP TABLE #TmpExcludeAgentLst
	IF OBJECT_ID('tempdb..#TmpRptResult') IS NOT NULL
		DROP TABLE #TmpRptResult
	IF OBJECT_ID('tempdb..#TmpCompList') IS NOT NULL
		DROP TABLE #TmpCompList
	IF OBJECT_ID('tempdb..#TmpHeaderList') IS NOT NULL
		DROP TABLE #TmpHeaderList
	IF OBJECT_ID('tempdb..#TmpDtlList') IS NOT NULL
		DROP TABLE #TmpDtlList
	IF OBJECT_ID('tempdb..#TmpCardDtlList') IS NOT NULL
		DROP TABLE #TmpCardDtlList
END





GO
