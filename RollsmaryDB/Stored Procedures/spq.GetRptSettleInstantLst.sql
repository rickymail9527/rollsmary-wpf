SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	即出報表
*/

CREATE PROCEDURE [spq].[GetRptSettleInstantLst]
(	
	/*
	-- Get Settled Instant Payment List 

		declare @sCompanies nvarchar(200)
		set @sCompanies ='10,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,40,50,60,61,62,70,80,85,86,90,95,96'
		exec spq.GetRptSettleInstantLst 0, @sCompanies, '', '','201510', null, '', null, null,'','',''

		exec spq.spqGetRptSettleInstantLst 0, '', '', '','', null, '', null, null,'','','ROYALTY'
	*/
	@pCompNo int,
	@pCompanies nvarchar(200),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pYrMth varchar(6),	
	@pShiftDate datetime,
	@pShift varchar(1),
	@pFDate datetime,
     @pTDate datetime,
	@pInstantCardCodeIn varchar(14),
	@pSettleType varchar(2),
	@pEliteMember varchar(15),
	@pIncludeInactiveAccount AS			VARCHAR(1)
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

	
	-- Fox edmx
/*	DECLARE @rtn TABLE (
		rSettleRID					BIGINT DEFAULT 0,		
		rSettleTranNo				varchar(20),
		rAgentCodeIn				varchar(14),	
		rAgentCode					NVARCHAR(20),
		rAgentCode_Display			NVARCHAR(30),
		rAgentCName					NVARCHAR(30),
		rUpLvlAgentCode_Display		NVARCHAR(30),
		rUpLvlAgentCName			NVARCHAR(30),
		rCompNo						INT null,		
		rCompCName					NVARCHAR(30),
		rDate						DATETIME,
		rShift						VARCHAR(1),
		rCurDateTime				DATETIME,
		rRollAmt					NUMERIC(22,4) DEFAULT 0,
		rCommission					NUMERIC(18,4) DEFAULT 0,
		rPointExpCurrCode			VARCHAR(3),
		rBFDrinkShare				NUMERIC(18,4) DEFAULT 0,
		rBFDrinkNonShare			NUMERIC(18,4) DEFAULT 0,
		rBFExpShare					NUMERIC(18,4) DEFAULT 0,
		rBFExpNonShare				NUMERIC(18,4) DEFAULT 0,
		rCurTotDrinkShare			NUMERIC(18,4) DEFAULT 0,
		rCurTotDrinkNonShare		NUMERIC(18,4) DEFAULT 0,
		rCurTotExpShare				NUMERIC(18,4) DEFAULT 0,
		rCurTotExpNonShare			NUMERIC(18,4) DEFAULT 0,
		rCurTotExpCardShare			NUMERIC(18,4) DEFAULT 0,
		rCurTotExpCardNonShare		NUMERIC(18,4) DEFAULT 0,
		rExpRemain					NUMERIC(18,4) DEFAULT 0,
		rDiffCardAmt				NUMERIC(18,4) DEFAULT 0,
		rCommissionCutoff			NUMERIC(18,4) DEFAULT 0,
		rCurrCode_SubHdr			VARCHAR(3),
		rRolling_SubHdr				NUMERIC(22,4) DEFAULT 0,
		rCommission_SubHdr			NUMERIC(18,4) DEFAULT 0,
		rDiffCardAmt_SubHdr			NUMERIC(18,4) DEFAULT 0,
		rCommissionCutoff_SubHdr	NUMERIC(18,4) DEFAULT 0,
		rSettleTranNo_Dtl			NVARCHAR(20) ,
		rSettleRID_Dtl				BIGINT DEFAULT 0,
		rRollCompNo_Dtl				INT null,
		rRollCompCName_Dtl			NVARCHAR(30),
		rRollCageCodeIn_Dtl			VARCHAR(14),
		rRollCageCName_Dtl			NVARCHAR(30),
		rCurrCode_Dtl				VARCHAR(3),
		rRollTypeCode_Dtl			VARCHAR(30),
		rRollTypeName_Dtl			NVARCHAR(30),
		rRollAmt_Dtl				NUMERIC(22,4) DEFAULT 0,
		rCommission_Dtl				NUMERIC(18,4) DEFAULT 0,
		rBFDrink_Dtl				NUMERIC(18,4) DEFAULT 0,
		rBFExp_Dtl					NUMERIC(18,4) DEFAULT 0,
		rDrink_Dtl					NUMERIC(18,4) DEFAULT 0,
		rExp_Dtl					NUMERIC(18,4) DEFAULT 0,
		rExpCard_Dtl				NUMERIC(18,4) DEFAULT 0,
		rExpRemain_Dtl				NUMERIC(18,4) DEFAULT 0,
		rCompCName_ExpDtl			NVARCHAR(30),
		rCurrCode_ExpDtl			VARCHAR(3),
		rTypeDesc_ExpDtl			NVARCHAR(20),
		rAmount_ExpDtl				NUMERIC(18,4) DEFAULT 0,
		rSettleTranNoCard_Dtl		NVARCHAR(20),
		rCardType_Dtl				NVARCHAR(40),
		rCardCodeIn_Dtl				VARCHAR(14),
		rCardCode_Dtl				NVARCHAR(20) ,
		rCardCode_Display_Dtl		NVARCHAR(30) ,
        rCurrCode					VARCHAR(5),
		rCardAmt_Dtl				NUMERIC(22,4) DEFAULT 0,
		rSettleTranNoTxFr_Dtl		NVARCHAR(20) ,
		rTxFrCompNo_Dtl				INT NULL,
		rTxFrCompCName_Dtl			NVARCHAR(30) ,
		rTxAmt_Dtl					NUMERIC(18,4) DEFAULT 0,
		rKey						BIGINT NULL,
		rMaxKey						BIGINT NULL,
		rSettleType					CHAR(2),
		rEliteMemberName			NVARCHAR(20),
		rSortDateTime				DATETIME
	)

	SELECT * FROM @rtn
	--*/

	Create table #TmpExcludeAgentLst
	(
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	) 


	CREATE TABLE #TmpRptResult
	(
		rSettleRID					BIGINT DEFAULT 0,		
		rSettleTranNo				varchar(20),
		rAgentCodeIn				varchar(14),	
		rAgentCode					NVARCHAR(20),
		rAgentCode_Display			NVARCHAR(30),
		rAgentCName					NVARCHAR(30),
		rUpLvlAgentCode_Display		NVARCHAR(30),
		rUpLvlAgentCName			NVARCHAR(30),
		rCompNo						INT null,		
		rCompCName					NVARCHAR(30),
		rDate						DATETIME,
		rShift						VARCHAR(1),
		rCurDateTime				DATETIME,
		rRollAmt					NUMERIC(22,4) DEFAULT 0,
		rCommission					NUMERIC(18,4) DEFAULT 0,
		rPointExpCurrCode			VARCHAR(3),
		rBFDrinkShare				NUMERIC(18,4) DEFAULT 0,
		rBFDrinkNonShare			NUMERIC(18,4) DEFAULT 0,
		rBFExpShare					NUMERIC(18,4) DEFAULT 0,
		rBFExpNonShare				NUMERIC(18,4) DEFAULT 0,
		rCurTotDrinkShare			NUMERIC(18,4) DEFAULT 0,
		rCurTotDrinkNonShare		NUMERIC(18,4) DEFAULT 0,
		rCurTotExpShare				NUMERIC(18,4) DEFAULT 0,
		rCurTotExpNonShare			NUMERIC(18,4) DEFAULT 0,
		rCurTotExpCardShare			NUMERIC(18,4) DEFAULT 0,
		rCurTotExpCardNonShare		NUMERIC(18,4) DEFAULT 0,
		rExpRemain					NUMERIC(18,4) DEFAULT 0,
		rDiffCardAmt				NUMERIC(18,4) DEFAULT 0,
		rCommissionCutoff			NUMERIC(18,4) DEFAULT 0,
		rCurrCode_SubHdr			VARCHAR(3),
		rRolling_SubHdr				NUMERIC(22,4) DEFAULT 0,
		rCommission_SubHdr			NUMERIC(18,4) DEFAULT 0,
		rDiffCardAmt_SubHdr			NUMERIC(18,4) DEFAULT 0,
		rCommissionCutoff_SubHdr	NUMERIC(18,4) DEFAULT 0,
		rSettleTranNo_Dtl			NVARCHAR(20) ,
		rSettleRID_Dtl				BIGINT DEFAULT 0,
		rRollCompNo_Dtl				INT null,
		rRollCompCName_Dtl			NVARCHAR(30),
		rRollCageCodeIn_Dtl			VARCHAR(14),
		rRollCageCName_Dtl			NVARCHAR(30),
		rCurrCode_Dtl				VARCHAR(3),
		rRollTypeCode_Dtl			VARCHAR(30),
		rRollTypeName_Dtl			NVARCHAR(30),
		rRollAmt_Dtl				NUMERIC(22,4) DEFAULT 0,
		rCommission_Dtl				NUMERIC(18,4) DEFAULT 0,
		rBFDrink_Dtl				NUMERIC(18,4) DEFAULT 0,
		rBFExp_Dtl					NUMERIC(18,4) DEFAULT 0,
		rDrink_Dtl					NUMERIC(18,4) DEFAULT 0,
		rExp_Dtl					NUMERIC(18,4) DEFAULT 0,
		rExpCard_Dtl				NUMERIC(18,4) DEFAULT 0,
		rExpRemain_Dtl				NUMERIC(18,4) DEFAULT 0,
		rCompCName_ExpDtl			NVARCHAR(30),
		rCurrCode_ExpDtl			VARCHAR(3),
		rTypeDesc_ExpDtl			NVARCHAR(20),
		rAmount_ExpDtl				NUMERIC(18,4) DEFAULT 0,
		rSettleTranNoCard_Dtl		NVARCHAR(20),
		rCardType_Dtl				NVARCHAR(40),
		rCardCodeIn_Dtl				VARCHAR(14),
		rCardCode_Dtl				NVARCHAR(20) ,
		rCardCode_Display_Dtl		NVARCHAR(30) ,
        rCurrCode					VARCHAR(5),
		rCardAmt_Dtl				NUMERIC(22,4) DEFAULT 0,
		rSettleTranNoTxFr_Dtl		NVARCHAR(20) ,
		rTxFrCompNo_Dtl				INT NULL,
		rTxFrCompCName_Dtl			NVARCHAR(30) ,
		rTxAmt_Dtl					NUMERIC(18,4) DEFAULT 0,
		rKey						BIGINT NULL,
		rMaxKey						BIGINT NULL,
		rSettleType					CHAR(2),
		rEliteMemberName			NVARCHAR(20),
		rSortDateTime				DATETIME
	)
	CREATE NONCLUSTERED INDEX IDX_Result ON #TmpRptResult (rSettleTranNo, rKey)

	CREATE TABLE  #TmpCompList
	(
		rCompNo			INT
	)

	Create TABLE #TmpHeaderList
	(
		rKey						BIGINT NOT NULL,				
		rSettleRID					BIGINT NOT NULL DEFAULT 0,	
		rSettleTranNo				varchar(20),
		rCompNo						INT NULL,
		rAgentCodeIn				varchar(14),
		rAgentCode					NVARCHAR(20),
		rAgentCode_Display			NVARCHAR(30),
		rAgentCName					NVARCHAR(30),
		rUpLvlAgentCode_Display		NVARCHAR(30),
		rUpLvlAgentCName			NVARCHAR(30),
		rCompCName					NVARCHAR(30),
		rDate						DATETIME,
		rShift						VARCHAR(1),
		rCurDateTime				DATETIME,
		rRolling					NUMERIC(22,4) DEFAULT 0,
		rCommission					NUMERIC(18,4) DEFAULT 0,
		--rBFDrinkShare				NUMERIC(18,4) DEFAULT 0,
		--rBFDrinkNonShare			NUMERIC(18,4) DEFAULT 0,
		--rBFExpShare				NUMERIC(18,4) DEFAULT 0,
		--rBFExpNonShare			NUMERIC(18,4) DEFAULT 0,
		--rCurTotDrinkShare			NUMERIC(18,4) DEFAULT 0,
		--rCurTotDrinkNonShare		NUMERIC(18,4) DEFAULT 0,
		--rCurTotExpShare			NUMERIC(18,4) DEFAULT 0,
		--rCurTotExpNonShare		NUMERIC(18,4) DEFAULT 0,
		--rCurTotExpCardShare		NUMERIC(18,4) DEFAULT 0,
		--rCurTotExpCardNonShare	NUMERIC(18,4) DEFAULT 0,
		rExpRemain					NUMERIC(18,4) DEFAULT 0,
		rDiffCardAmt				NUMERIC(18,4) DEFAULT 0,
		rCommissionCutoff			NUMERIC(18,4) DEFAULT 0,
		rToAgentCodeIn				VARCHAR(14),
		rToExpCard2CodeIn			VARCHAR(14),
		rToDiffCardCodeIn			VARCHAR(14),
		rRefChipMoveTranNo			varchar(20),
		rSettleType					CHAR(2),
		rEliteMemberName			NVARCHAR(20),
		rInstantVersion				varchar(10) default('') 
	)
	CREATE NONCLUSTERED INDEX IDX_HeaderList ON #TmpHeaderList (rSettleTranNo, rKey)

	Create TABLE #TmpSubHeaderList
	(
		rKey					BIGINT NOT NULL,
		rSettleRID				BIGINT NOT NULL DEFAULT 0,	
		rSettleTranNo			varchar(20),
		rCurrCode				varchar(3),
		rRolling				NUMERIC(22,4) DEFAULT 0,
		rCommission				NUMERIC(18,4) DEFAULT 0,
		rDiffCardAmt			NUMERIC(18,4) DEFAULT 0,
		rCommissionCutoff		NUMERIC(18,4) DEFAULT 0		
	)
	CREATE NONCLUSTERED INDEX IDX_SubHeaderList ON #TmpSubHeaderList (rSettleTranNo, rKey)
	
	Create TABLE #TmpSubPointExpList
	(
		rKey					BIGINT NOT NULL,
		rSettleTranNo			varchar(20),
		rCurrCode				varchar(3),
		rBFDrinkShare			NUMERIC(22,4) DEFAULT 0,
		rBFDrinkNonShare		NUMERIC(18,4) DEFAULT 0,
		rBFExpShare				NUMERIC(22,4) DEFAULT 0,
		rBFExpNonShare			NUMERIC(18,4) DEFAULT 0,
		rCurTotDrinkShare		NUMERIC(18,4) DEFAULT 0,
		rCurTotDrinkNonShare	NUMERIC(18,4) DEFAULT 0,
		rCurTotExpShare			NUMERIC(18,4) DEFAULT 0,
		rCurTotExpNonShare		NUMERIC(18,4) DEFAULT 0,
		rCurTotExpCardShare		NUMERIC(18,4) DEFAULT 0,
		rCurTotExpCardNonShare	NUMERIC(18,4) DEFAULT 0

	)
	CREATE NONCLUSTERED INDEX IDX_SubPointExp ON #TmpSubPointExpList (rSettleTranNo, rKey)



	Create TABLE #TmpDtlList
	(
		rKey					BIGINT NOT NULL,
		rSettleRID_Dtl			BIGINT NOT NULL DEFAULT 0,
		rSettleTranNo			varchar(20),
		rSettleCompNo			INT NULL,
		rCompCName				NVARCHAR(30),
		rSettleCageCodeIn		VARCHAR(14),
		rCageCName				NVARCHAR(30),
		rCurrCode				varchar(3),
		rRollTypeCode			varchar(10),
		rRollTypeName			NVARCHAR(30),
		rRolling				NUMERIC(22,4) DEFAULT 0,
		rCommission				NUMERIC(18,4) DEFAULT 0,
		rBFDrink				NUMERIC(18,4) DEFAULT 0,
		rBFExp					NUMERIC(18,4) DEFAULT 0,
		rCurTotDrink			NUMERIC(18,4) DEFAULT 0,
		rCurTotExp				NUMERIC(18,4) DEFAULT 0,
		rCurTotExpCard			NUMERIC(18,4) DEFAULT 0,
		rExpRemain				NUMERIC(18,4) DEFAULT 0		
	)
	CREATE NONCLUSTERED INDEX IDX_DtlList ON #TmpDtlList (rSettleTranNo, rKey)

	Create TABLE #TmpExpDtlList
	(
		rKey					BIGINT NOT NULL,
		rSettleTranNo			varchar(20),
		rSettleCompNo			INT NULL,
		rCompCName				NVARCHAR(30),
		rCurrCode				varchar(3),
		rType					varchar(10),
		rTypeDesc				nvarchar(20),
		rAmount					NUMERIC(18,4) DEFAULT 0			
	)
	CREATE NONCLUSTERED INDEX IDX_ExpDtlList ON #TmpExpDtlList (rSettleTranNo, rKey)

	Create TABLE #TmpCardDtlList
	(
		rKey					BIGINT NOT NULL,			
		rSettleTranNo			varchar(20),
		rSettleCompNo			INT NULL,
		rCompCName				NVARCHAR(30),
		rCardType				NVARCHAR(40),
		rCardCodeIn				VARCHAR(14),
		rCardCode				NVARCHAR(20),					
		rCardCode_Display		NVARCHAR(30),
        rCurrCode				VARCHAR(5),			
		rCardAmt				NUMERIC(18,4) DEFAULT 0		
	)
	CREATE NONCLUSTERED INDEX IDX_CardDtlList ON #TmpCardDtlList (rSettleTranNo, rKey)

	Create TABLE #TmpTransferDtlList
	(
		rKey					BIGINT NOT NULL,	
		rSettleTranNo			varchar(20),
		rSettleCompNo			INT NULL,
		rCompCName				NVARCHAR(30),
		rTxFxAmt				NUMERIC(18,4) DEFAULT 0		
	)
	CREATE NONCLUSTERED INDEX IDX_TransferDtlList ON #TmpTransferDtlList (rSettleTranNo, rKey)

	Create Table #TmpMergeList
	(	
		rSettleTranNo			varchar(20),
		rKey					BIGINT NULL											-- Row No.
	)
	CREATE NONCLUSTERED INDEX IDX_MergeList ON #TmpMergeList (rSettleTranNo, rKey)


    Declare @sBase NUMERIC(18,4)	
    SET @sBase = 10000;
	
	
	INSERT INTO #TmpExcludeAgentLst(rAgentCodeIn,rCompNo)
			SELECT rAgentCodeIn,rCompNo FROM dbo.fnCounterExcludeLineGrpByStr(@pCompNo)
						
	INSERT INTO #TmpCompList(rCompNo)
		SELECT distinct item FROM dbo.fnSplit(@pCompanies,',')

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYrMth, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamMembers VARCHAR(1),
				@sUseArchSettleTranInstant VARCHAR(1);

		SET @sTable = 'eSettleTranInstant';
		SET @sDateTime = CONCAT(@pYrMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTranInstant OUTPUT;	--varchar(1)
		
	;WITH cteAllSettleTranInstant AS (
		SELECT RowID, wSettleTranNo, wCompNo, wAgentCodeIn, wDate, wC_Roll, wCommission, wExpRemain, wCommissionCutoff, wToAgentCodeIn, 
		wShift, wCurDateTime, wToExpCard2CodeIn, wToDiffCardCodeIn, wRefChipMoveTranNo, wSettleType, wType, wYearMth, wUpLvlAgentCodeIn, wEliteMember
		FROM dbo.eSettleTranInstant AS esti WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleTranNo, wCompNo, wAgentCodeIn, wDate, wC_Roll, wCommission, wExpRemain, wCommissionCutoff, wToAgentCodeIn, 
		wShift, wCurDateTime, wToExpCard2CodeIn, wToDiffCardCodeIn, wRefChipMoveTranNo, wSettleType, wType, wYearMth, wUpLvlAgentCodeIn, wEliteMember 
		FROM arch.vwSettleTranInstant AS vsti WITH (nolock) WHERE @sUseArchSettleTranInstant = 'Y'
	)
	INSERT INTO #TmpHeaderList (rKey, rSettleRID, rSettleTranNo, rCompNo, rAgentCodeIn, rAgentCode, rAgentCode_Display, rAgentCName, rCompCName, rDate, rShift, rCurDateTime,
								rRolling, rCommission, rExpRemain, rDiffCardAmt, rCommissionCutoff, rToAgentCodeIn, 
								rToExpCard2CodeIn, rToDiffCardCodeIn, rRefChipMoveTranNo,rSettleType, rEliteMemberName,
								rUpLvlAgentCode_Display, rUpLvlAgentCName)
	SELECT	(ROW_NUMBER() over (PARTITION BY e.wSettleTranNo Order by e.RowID )) as rKey,
			e.RowID, e.wSettleTranNo , e.wCompNo, e.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, c.wCName, e.wDate, e.wShift, e.wCurDateTime, 
			(e.wC_Roll/@sBase)  as wRolling, e.wCommission, e.wExpRemain , 0 as wCashChip, e.wCommissionCutoff, e.wToAgentCodeIn, 
			e.wToExpCard2CodeIn, e.wToDiffCardCodeIn, e.wRefChipMoveTranNo ,e.wSettleType, v.wEliteMemberName, ma.wAgentCode_Display, ma.wCName
	FROM cteAllSettleTranInstant e
	inner join dbo.mAgent m on m.wAgentCodeIn=e.wAgentCodeIn
	INNER JOIN dbo.mAgent ma ON e.wUpLvlAgentCodeIn = ma.wAgentCodeIn
	inner join dbo.mCompany c on c.wCompNo =e.wCompNo
	inner join dbo.vwSettleTranInstant v on v.wSettleTranNo =e.wSettleTranNo 
	--left join eChipTran ct on e.wSettleTranNo =ct.wSettleInstantTranNo and ct.wAgentCodeIn=e.wToDiffCardCodeIn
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
										OR m.wLineGrp = @pLineGrp
										OR m.wViewGrp = @pLineGrp --20170504  R#30577 加上wLineGrp處理
				)
		  and (@pInstantCardCodeIn ='' or e.wToAgentCodeIn=@pInstantCardCodeIn)
		  and (@pSettleType = '' OR e.wSettleType = @pSettleType)
		  and (@pEliteMember ='ALL' OR isnull(e.wEliteMember,'')=@pEliteMember) 
	

	-- Verify Instant Version 
	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wSettleTranNo, wTranType FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleTranNo, wTranType FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	)
	update h set 
		h.rInstantVersion='V2'
	from 
		#TmpHeaderList h
	where
		exists (Select * from cteAllSettleTranInstantDtlSum s where s.wSettleTranNo=h.rSettleTranNo and s.wTranType='CC')


	/*
	;with cteDiffCardAmt as (
		Select rSettleTranNo, rToDiffCardCodeIn, sum(isnull(ct.wCashChip,0)) as rDiffCardAmt
		from #TmpHeaderList e
		inner join
			eChipTran ct on e.rSettleTranNo =ct.wSettleInstantTranNo and ct.wAgentCodeIn=e.rToDiffCardCodeIn
		group by rSettleTranNo, rToDiffCardCodeIn
	) 
	update e set 
		e.rDiffCardAmt= d.rDiffCardAmt 
	from 
		#TmpHeaderList e
	inner join 
		cteDiffCardAmt d on d.rSettleTranNo =e.rSettleTranNo and  d.rToDiffCardCodeIn =e.rToDiffCardCodeIn 
	*/
		
    /*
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
	*/

	------------------------------------------
	-- Point and Expense List
	-----------------------------------------------
		

	;with cteCurrList as (
		Select 'HKD' as wCurrCode
		union all Select 'CNY' as wCurrCode
		union all Select 'PHP' as wCurrCode
		union all Select 'AUD' as wCurrCode
		union all Select 'KRW' as wCurrCode
	)
	,cteSettleInstant as (
		Select 
			h.rSettleTranNo as wSettleTranNo, curr.wCurrCode
		from 
			#TmpHeaderList h with (nolock)
		cross join 
			cteCurrList curr		
		group by 
			h.rSettleTranNo, curr.wCurrCode
	)
	, cteCompLst as (
		Select
			* 
		from 
			dbo.mCompany with (nolock)
	),
	cteAllBFTran AS
     (
	   SELECT ebt.wSettleInstantTranNo, ebt.wCurrCode, ebt.wOutAmt, ebt.wCompNo, ebt.wItemGrp FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT vbt.wSettleInstantTranNo, vbt.wCurrCode, vbt.wOutAmt, vbt.wCompNo, vbt.wItemGrp FROM arch.vwBFTran AS vbt
     ),
	cteAllExpTran AS (
		  SELECT eet.wSettleInstantTranNo, eet.wCurCode, eet.wAmount, eet.wCompNo, eet.wExpGroup FROM dbo.eExpTran AS eet with (nolock)
		  UNION ALL
		  SELECT vet.wSettleInstantTranNo, vet.wCurCode, vet.wAmount, vet.wCompNo, vet.wExpGroup FROM arch.vwExpTran AS vet with (nolock)
	),
	cteBFTran as (
		Select  
			bf.wSettleInstantTranNo,
			bf.wCurrCode,
			sum((case when c.wDrinkGrp =0 then bf.wOutAmt else 0 end)) as wBFDrinkShare,
			sum((case when c.wDrinkGrp =1 then bf.wOutAmt else 0 end)) as wBFDrinkNonShare
		from 
			cteAllBFTran bf with (nolock)
		inner join 
			cteCompLst c on c.wCompNo =bf.wCompNo
		inner join 
			cteSettleInstant h on h.wSettleTranNo =bf.wSettleInstantTranNo and bf.wCurrCode=h.wCurrCode  and bf.wItemGrp ='DRINK'
		group by
			bf.wSettleInstantTranNo, bf.wCurrCode
	),
	cteBFExp as (
		Select  
			bfexp.wSettleInstantTranNo,
			bfexp.wCurrCode,
			sum((case when c.wDrinkGrp =0 then bfexp.wOutAmt else 0 end)) as wBFExpShare,
			sum((case when c.wDrinkGrp =1 then bfexp.wOutAmt else 0 end)) as wBFExpNonShare
		from 
			cteAllBFTran bfexp with (nolock)
		inner join 
			cteCompLst c on c.wCompNo =bfexp.wCompNo
		inner join 
			cteSettleInstant h on h.wSettleTranNo =bfexp.wSettleInstantTranNo and bfexp.wCurrCode=h.wCurrCode and  bfexp.wItemGrp ='BFEXP'
		group by
			bfexp.wSettleInstantTranNo, bfexp.wCurrCode
	)
	,
	cteExp as (
		Select  
			ex.wSettleInstantTranNo,
			ex.wCurCode as wCurrCode,
			sum((case when c.wDrinkGrp =0 then ex.wAmount *-1 else 0 end)) as wExpShare,
			sum((case when c.wDrinkGrp =1 then ex.wAmount *-1 else 0 end)) as wExpNonShare
		from 
			cteAllExpTran ex
		inner join 
			cteCompLst c on c.wCompNo =ex.wCompNo
		inner join 
			cteSettleInstant h on h.wSettleTranNo =ex.wSettleInstantTranNo and ex.wCurCode=h.wCurrCode and  ex.wExpGroup !='UO'
		group by
			ex.wSettleInstantTranNo, ex.wCurCode
	),
	cteExpCard as (
		Select  
			ex.wSettleInstantTranNo,
			ex.wCurCode as wCurrCode,
			sum((case when c.wDrinkGrp =0 then ex.wAmount *-1 else 0 end)) as wExpShare,
			sum((case when c.wDrinkGrp =1 then ex.wAmount *-1 else 0 end)) as wExpNonShare
		from 
			dbo.eExpTran ex with (nolock)
		inner join 
			cteCompLst c on c.wCompNo =ex.wCompNo
		inner join 
			cteSettleInstant h on h.wSettleTranNo =ex.wSettleInstantTranNo and ex.wCurCode=h.wCurrCode and  ex.wExpGroup ='UO' and ex.wExpType ='E'
		group by
			ex.wSettleInstantTranNo, ex.wCurCode
	)
	insert into #TmpSubPointExpList (rKey, rSettleTranNo, rCurrCode, 
									 rBFDrinkShare, rBFDrinkNonShare,
									 rBFExpShare, rBFExpNonShare,
									 rCurTotDrinkShare, rCurTotDrinkNonShare,
									 rCurTotExpShare,  rCurTotExpNonShare,
									 rCurTotExpCardShare, rCurTotExpCardNonShare)
	select  (ROW_NUMBER() over (PARTITION BY h.wSettleTranNo Order by h.wCurrCode )) as rKey,
		h.wSettleTranNo, 
		h.wCurrCode, 
		isnull(bf.wBFDrinkShare, 0) as wBFDrinkShare, 
		isnull(bf.wBFDrinkNonShare, 0) as wBFDrinkNonShare,
		isnull(bfExp.wBFExpShare, 0) as wBFExpShare,
		isnull(bfExp.wBFExpNonShare,0) as wBFExpNonShare,
		0 as wCurTotDrinkShare,
		0 as wCurTotDrinkNonShare,
		isnull(ex.wExpShare,0) as  wCurTotExpShare,
		isnull(ex.wExpNonShare,0) as  wCurTotExpNonShare,
		isnull(exCard.wExpShare,0) as wCurTotExpCardShare,
		isnull(exCard.wExpNonShare,0) as wCurTotExpCardNonShare
	from 
		cteSettleInstant h
	left join
		cteBFTran bf on bf.wSettleInstantTranNo= h.wSettleTranNo and bf.wCurrCode=h.wCurrCode
	left join
		cteBFExp bfExp on bfExp.wSettleInstantTranNo= h.wSettleTranNo and bfExp.wCurrCode=h.wCurrCode
	left join
		cteExp ex on ex.wSettleInstantTranNo= h.wSettleTranNo and ex.wCurrCode=h.wCurrCode
	left join
		cteExpCard exCard on exCard.wSettleInstantTranNo= h.wSettleTranNo and exCard.wCurrCode=h.wCurrCode
	where ( isnull(bf.wBFDrinkShare, 0) <>0 
			or isnull(bf.wBFDrinkNonShare, 0) <>0 
			or isnull(bfExp.wBFExpShare, 0)<>0
			or isnull(bfExp.wBFExpNonShare,0)<>0
			or isnull(ex.wExpShare,0)<>0
			or isnull(ex.wExpNonShare,0)<>0
			or isnull(exCard.wExpShare,0) <>0
			or isnull(exCard.wExpNonShare,0) <>0
		  )

	--select 'Header List', * from #TmpHeaderList 		
	--	order by rSettleTranNo , rKey


	-- Sub Header List
	
	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wSettleTranNo, wCurrCode, wRolling, wComm, wCommDiff, wCommCutOff, wAgentCodeIn, wTranType
		FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleTranNo, wCurrCode, wRolling, wComm, wCommDiff, wCommCutOff, wAgentCodeIn, wTranType 
		FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	)
	insert into  
			#TmpSubHeaderList (rKey, rSettleRID, rSettleTranNo, rCurrCode,	rRolling, rCommission, rDiffCardAmt, rCommissionCutoff)
	
	Select 
		(ROW_NUMBER() over (PARTITION BY e.wSettleTranNo Order by e.RowID )) as rKey,
		h.rSettleRID,
		e.wSettleTranNo, e.wCurrCode, (e.wRolling/@sBase), e.wComm, e.wCommDiff, e.wCommCutOff
	from 
		cteAllSettleTranInstantDtlSum e
	inner join 
		#TmpHeaderList h on h.rSettleTranNo =e.wSettleTranNo and h.rAgentCodeIn=e.wAgentCodeIn
	where e.wTranType='H'

	--Select 'SubHeader', * from #TmpSubHeaderList order by rSettleTranNo , rKey

	-- Details List  轉碼明細(廳)	
	;with cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wSettleTranNo, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wRolling, wComm, wRollType, wTranType 
		FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleTranNo, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wRolling, wComm, wRollType, wTranType  
		FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	), cteTranDtl as (
		--SELECT (ROW_NUMBER() over (PARTITION BY d.wSettleTranNo Order by d.RowID )) as rKey,
		SELECT max(d.RowID) as RowID, max(h.rSettleRID) as rSettleRID,
			 d.wSettleTranNo, d.wSettleCompNo, d.wSettleCageCodeIn, d.wCurrCode, 
			 sum(d.wRolling/@sBase) as wRolling, 
			 sum(d.wComm) as wCommission,
			 d.wRollType as wRollTypeCode
		FROM 
			cteAllSettleTranInstantDtlSum d
		inner join 
			#TmpHeaderList h on h.rSettleTranNo=d.wSettleTranNo
		WHERE 
			d.wTranType ='D'		
		group by 
			d.wSettleTranNo, d.wSettleCompNo, d.wSettleCageCodeIn, d.wCurrCode, d.wRollType

	)
	INSERT INTO #TmpDtlList	(rKey, rSettleRID_Dtl, rSettleTranNo, rSettleCompNo, rCompCName, rSettleCageCodeIn, rCageCName, rCurrCode, rRolling, rCommission, rRollTypeCode, rRollTypeName)
	Select (ROW_NUMBER() over (PARTITION BY d.wSettleTranNo Order by d.RowID )) as rKey,
			d.rSettleRID,
			d.wSettleTranNo, d.wSettleCompNo, m.wCName, d.wSettleCageCodeIn, mc.wCName, d.wCurrCode, d.wRolling, d.wCommission, d.wRollTypeCode, r.wCName as wRollTypeName
	from 
		cteTranDtl d
	inner join dbo.mCompany m 
		ON m.wCompNo =d.wSettleCompNo
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = d.wSettleCompNo
		AND mc.wCageCodeIn = d.wSettleCageCodeIn
	inner join 
		dbo.mRollType r on r.wRollTypeCode =d.wRollTypeCode
	where 
		r.wCompNo=10;

	--select 'Detail List' , * from #TmpDtlList order by rSettleTranNo , rKey
	
	-- Expense List
	WITH cteAllBFTran AS
     (
	   SELECT ebt.wCompNo, ebt.wCurrCode, ebt.wSettleInstantTranNo, ebt.wItemGrp, ebt.wOutAmt, ebt.RowID FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT vbt.wCompNo, vbt.wCurrCode, vbt.wSettleInstantTranNo, vbt.wItemGrp, vbt.wOutAmt, vbt.RowID FROM arch.vwBFTran AS vbt
     )
	INSERT INTO #TmpExpDtlList (rKey, rSettleTranNo, rSettleCompNo, rCurrCode,	rType, rTypeDesc, rAmount)
		Select (ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by max(e.RowID) )) as rKey,
			t.rSettleTranNo, e.wCompNo, e.wCurrCode , 'BFDRINK', N'使用前津貼', sum(e.wOutAmt)
		from 
			cteAllBFTran e
		inner join 
			#TmpHeaderList t on t.rSettleTranNo =e.wSettleInstantTranNo
		where
			isnull(e.wSettleInstantTranNo,'')<>''
			and e.wItemGrp='DRINK'
		group by 
			t.rSettleTranNo, e.wCompNo, e.wCurrCode;

     WITH cteAllBFTran AS
     (
	   SELECT ebt.wCompNo, ebt.wCurrCode, ebt.wOutAmt, ebt.wSettleInstantTranNo, ebt.wItemGrp, ebt.RowID FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT vbt.wCompNo, vbt.wCurrCode, vbt.wOutAmt, vbt.wSettleInstantTranNo, vbt.wItemGrp, vbt.RowID FROM arch.vwBFTran AS vbt
     )
	INSERT INTO #TmpExpDtlList (rKey, rSettleTranNo, rSettleCompNo, rCurrCode,	rType, rTypeDesc, rAmount)
		Select (Select count(*) from #TmpExpDtlList where rSettleTranNo =t.rSettleTranNo )+
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by max(e.RowID) )) as rKey,
			t.rSettleTranNo, e.wCompNo, e.wCurrCode , 'BFEXP', N'支付前消費', sum(e.wOutAmt)
		from 
			cteAllBFTran e
		inner join 
			#TmpHeaderList t on t.rSettleTranNo =e.wSettleInstantTranNo
		where
			isnull(e.wSettleInstantTranNo,'')<>''
			and e.wItemGrp='BFEXP'
		group by 
			t.rSettleTranNo, e.wCompNo, e.wCurrCode

	INSERT INTO #TmpExpDtlList (rKey, rSettleTranNo, rSettleCompNo, rCurrCode,	rType, rTypeDesc, rAmount)
		Select (Select count(*) from #TmpExpDtlList where rSettleTranNo =t.rSettleTranNo )+
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by max(e.RowID) )) as rKey,
			t.rSettleTranNo, e.wCompNo, e.wCurCode , 'EXP_UOI', N'(內)消費卡', sum((e.wAmount*-1)) as wAmountt
		from 
			dbo.eExpTran e
		inner join 
			#TmpHeaderList t on t.rSettleTranNo =e.wSettleInstantTranNo
		where
			isnull(e.wSettleInstantTranNo,'')<>''
			and e.wExpType='I' 
			and e.wExpGroup='UO'
		group by 
			t.rSettleTranNo, e.wCompNo, e.wCurCode

	INSERT INTO #TmpExpDtlList (rKey, rSettleTranNo, rSettleCompNo, rCurrCode,	rType, rTypeDesc, rAmount)
		Select (Select count(*) from #TmpExpDtlList where rSettleTranNo =t.rSettleTranNo )+
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by max(e.RowID) )) as rKey,
			t.rSettleTranNo, e.wCompNo, e.wCurCode , 'EXP_UOE', N'(外)消費卡', sum((e.wAmount*-1)) as wAmountt
		from 
			dbo.eExpTran e
		inner join 
			#TmpHeaderList t on t.rSettleTranNo =e.wSettleInstantTranNo
		where
			isnull(e.wSettleInstantTranNo,'')<>''
			and e.wExpType='E' 
			and e.wExpGroup='UO'
		group by 
			t.rSettleTranNo, e.wCompNo, e.wCurCode

	INSERT INTO #TmpExpDtlList (rKey, rSettleTranNo, rSettleCompNo, rCurrCode,	rType, rTypeDesc, rAmount)
		Select (Select count(*) from #TmpExpDtlList where rSettleTranNo =t.rSettleTranNo )+
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by max(e.RowID) )) as rKey,
			t.rSettleTranNo, e.wCompNo, e.wCurCode , 'EXP_CRM', N'消費', sum((e.wAmount*-1)) as wAmountt
		from 
			dbo.eExpTran e
		inner join 
			#TmpHeaderList t on t.rSettleTranNo =e.wSettleInstantTranNo
		where
			isnull(e.wSettleInstantTranNo,'')<>''
			and e.wExpType='I' 
			and e.wExpGroup='CRM'
		group by 
			t.rSettleTranNo, e.wCompNo, e.wCurCode
	
	update t set
		t.rCompCName=m.wCName 
	from 
		#TmpExpDtlList t 
	inner join 
		dbo.mCompany m on m.wCompNo =t.rSettleCompNo

	--Select 'ExpenseList', * from #TmpExpDtlList where rAmount=1080.2 order by rSettleTranNo , rKey
	
	-- Card List	

	;WITH cteAllChipTran AS (
		SELECT ect.RowID, ect.wCompNo, ect.wSettleInstantTranNo, ect.wAgentCodeIn, ect.wCurrCode, ect.wCashChip FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wCompNo, vct.wSettleInstantTranNo, vct.wAgentCodeIn, vct.wCurrCode, vct.wCashChip FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCurrCode, rCardAmt)
		Select 
				--1 as rKey,
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by e.RowID )) as rKey,
				t.rSettleTranNo, e.wCompNo, m.wCName , N'即出咭', t.rToAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCurrCode, e.wCashChip *-1
		from #TmpHeaderList t
		left join cteAllChipTran e on e.wSettleInstantTranNo =t.rSettleTranNo and e.wAgentCodeIn =t.rToAgentCodeIn  
		left join dbo.mCompany m on m.wCompNo =e.wCompNo 
		inner join dbo.mAgent a on a.wAgentCodeIn =t.rToAgentCodeIn 
		where 
			isnull(t.rToAgentCodeIn,'') <>'' and isnull(e.wCashChip,0)<>0 and a.wType='AGENT'
			and t.rInstantVersion=''
	
	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wSettleCompNo, wAgentCodeIn, wSettleTranNo, wItemCode, wCurrCode, wComm FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleCompNo, wAgentCodeIn, wSettleTranNo, wItemCode, wCurrCode, wComm FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	)
	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCurrCode, rCardAmt)
		Select 
				--1 as rKey,
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by e.RowID )) as rKey,
				t.rSettleTranNo, e.wSettleCompNo, m.wCName , N'即出咭>>客人佣金(出)', e.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCurrCode, e.wComm *-1
		from #TmpHeaderList t
		inner join cteAllSettleTranInstantDtlSum e on e.wSettleTranNo =t.rSettleTranNo 
		inner join dbo.mCompany m on m.wCompNo =e.wSettleCompNo 
		inner join dbo.mAgent a on a.wAgentCodeIn =e.wAgentCodeIn 
		where			 			
			t.rInstantVersion='V2'
			and e.wItemCode='AP'
	
	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wCC_ToSettleCompNo, wCC_ToAgentCodeIn, wSettleTranNo, wItemCode, wCC_ToCurrCode, wCC_ToAmount FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wCC_ToSettleCompNo, wCC_ToAgentCodeIn, wSettleTranNo, wItemCode, wCC_ToCurrCode, wCC_ToAmount FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	)
	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCurrCode, rCardAmt)
		Select 	
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by e.RowID )) as rKey,
				t.rSettleTranNo, e.wCC_ToSettleCompNo, m.wCName , N'即出咭>>客人佣金(入)', e.wCC_ToAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCC_ToCurrCode, e.wCC_ToAmount
		from #TmpHeaderList t
		inner join cteAllSettleTranInstantDtlSum e on e.wSettleTranNo =t.rSettleTranNo 
		inner join dbo.mCompany m on m.wCompNo =e.wCC_ToSettleCompNo 
		inner join dbo.mAgent a on a.wAgentCodeIn =e.wCC_ToAgentCodeIn
		where			 			
			t.rInstantVersion='V2'
			and e.wItemCode='AP'

	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wSettleCompNo, wAgentCodeIn, wSettleTranNo, wItemCode, wCurrCode, wComm FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleCompNo, wAgentCodeIn, wSettleTranNo, wItemCode, wCurrCode, wComm FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	)
	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCurrCode, rCardAmt)
		Select 			
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by e.RowID )) as rKey,
				t.rSettleTranNo, e.wSettleCompNo, m.wCName , N'B佣咭>>客人佣金(出)', e.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCurrCode, e.wComm *-1
		from #TmpHeaderList t
		inner join cteAllSettleTranInstantDtlSum e on e.wSettleTranNo =t.rSettleTranNo 
		inner join dbo.mCompany m on m.wCompNo =e.wSettleCompNo 
		inner join dbo.mAgent a on a.wAgentCodeIn =e.wAgentCodeIn 
		where			 			
			t.rInstantVersion='V2'
			and e.wItemCode='BP'
	
	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wCC_ToSettleCompNo, wCC_ToAgentCodeIn, wSettleTranNo, wItemCode, wCC_ToCurrCode, wCC_ToAmount FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wCC_ToSettleCompNo, wCC_ToAgentCodeIn, wSettleTranNo, wItemCode, wCC_ToCurrCode, wCC_ToAmount FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	)
	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCurrCode, rCardAmt)
		Select 
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by e.RowID )) as rKey,
				t.rSettleTranNo, e.wCC_ToSettleCompNo, m.wCName , N'B佣咭>>客人佣金(入)', e.wCC_ToAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCC_ToCurrCode, e.wCC_ToAmount
		from #TmpHeaderList t
		inner join cteAllSettleTranInstantDtlSum e on e.wSettleTranNo =t.rSettleTranNo 
		inner join dbo.mCompany m on m.wCompNo =e.wCC_ToSettleCompNo 
		inner join dbo.mAgent a on a.wAgentCodeIn =e.wCC_ToAgentCodeIn
		where			 			
			t.rInstantVersion='V2'
			and e.wItemCode='BP'

	;WITH cteAllChipTran AS (
		SELECT ect.RowID, ect.wCompNo, ect.wSettleInstantTranNo, ect.wAgentCodeIn, ect.wCurrCode, ect.wCashChip FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wCompNo, vct.wSettleInstantTranNo, vct.wAgentCodeIn, vct.wCurrCode, vct.wCashChip FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCurrCode, rCardAmt)	
		Select 
			(Select count(*) from #TmpCardDtlList where rSettleTranNo =t.rSettleTranNo )+
			(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by e.RowID )) as rKey, 
			t.rSettleTranNo, e.wCompNo, m.wCName , N'消費咭', t.rToExpCard2CodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCurrCode, e.wCashChip
		from #TmpHeaderList t
		left join cteAllChipTran e on e.wSettleInstantTranNo =t.rSettleTranNo and e.wAgentCodeIn =t.rToExpCard2CodeIn  
		left join dbo.mCompany m on m.wCompNo =e.wCompNo 
		inner join dbo.mAgent a on a.wAgentCodeIn =t.rToExpCard2CodeIn 
		where isnull(t.rToExpCard2CodeIn,'')<>'' and isnull(e.wCashChip,0)<>0 
			and t.rInstantVersion=''
	
	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wSettleCompNo, wAgentCodeIn, wSettleTranNo, wCC_ToSettleCompNo, wItemCode, wCurrCode, wComm FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleCompNo, wAgentCodeIn, wSettleTranNo, wCC_ToSettleCompNo, wItemCode, wCurrCode, wComm FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	)
	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCurrCode, rCardAmt)
		Select 
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by e.RowID )) as rKey,
				t.rSettleTranNo, e.wSettleCompNo, m.wCName , N'即出咭>>消費咭(出)', e.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCurrCode, e.wComm * -1
		from #TmpHeaderList t
		inner join cteAllSettleTranInstantDtlSum e on e.wSettleTranNo =t.rSettleTranNo 
		inner join dbo.mCompany m on m.wCompNo =e.wCC_ToSettleCompNo 
		inner join dbo.mAgent a on a.wAgentCodeIn =e.wAgentCodeIn
		where			 			
			t.rInstantVersion='V2'
			and e.wItemCode='EX'
	
	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wSettleCompNo, wCC_ToAgentCodeIn, wSettleTranNo, wCC_ToSettleCompNo, wItemCode, wCC_ToCurrCode, wCC_ToAmount FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleCompNo, wCC_ToAgentCodeIn, wSettleTranNo, wCC_ToSettleCompNo, wItemCode, wCC_ToCurrCode, wCC_ToAmount FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	)
	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCurrCode, rCardAmt)
		Select 
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by e.RowID )) as rKey,
				t.rSettleTranNo, e.wCC_ToSettleCompNo, m.wCName , N'即出咭>>消費咭(入)', e.wCC_ToAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCC_ToCurrCode, e.wCC_ToAmount
		from #TmpHeaderList t
		inner join cteAllSettleTranInstantDtlSum e on e.wSettleTranNo =t.rSettleTranNo 
		inner join dbo.mCompany m on m.wCompNo =e.wCC_ToSettleCompNo 
		inner join dbo.mAgent a on a.wAgentCodeIn =e.wCC_ToAgentCodeIn
		where			 			
			t.rInstantVersion='V2'
			and e.wItemCode='EX'

	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wSettleCompNo, wAgentCodeIn, wSettleTranNo, wCC_ToSettleCompNo, wItemCode, wCurrCode, wComm FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleCompNo, wAgentCodeIn, wSettleTranNo, wCC_ToSettleCompNo, wItemCode, wCurrCode, wComm FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	)
	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCurrCode, rCardAmt)
		Select 				
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by e.RowID )) as rKey,
				t.rSettleTranNo, e.wSettleCompNo, m.wCName , N'即出咭>>前消費咭(出)', e.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCurrCode, e.wComm *-1
		from #TmpHeaderList t
		inner join cteAllSettleTranInstantDtlSum e on e.wSettleTranNo =t.rSettleTranNo 
		inner join dbo.mCompany m on m.wCompNo =e.wSettleCompNo
		inner join dbo.mAgent a on a.wAgentCodeIn =e.wAgentCodeIn
		where			 			
			t.rInstantVersion='V2'
			and e.wItemCode='BE'
	
	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wSettleCompNo, wCC_ToAgentCodeIn, wSettleTranNo, wCC_ToSettleCompNo, wItemCode, wCC_ToCurrCode, wCC_ToAmount FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleCompNo, wCC_ToAgentCodeIn, wSettleTranNo, wCC_ToSettleCompNo, wItemCode, wCC_ToCurrCode, wCC_ToAmount FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	)
	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCurrCode, rCardAmt)
		Select 				
				(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by e.RowID )) as rKey,
				t.rSettleTranNo, e.wCC_ToSettleCompNo, m.wCName , N'前消費咭', e.wCC_ToAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCC_ToCurrCode, e.wCC_ToAmount
		from #TmpHeaderList t
		inner join cteAllSettleTranInstantDtlSum e on e.wSettleTranNo =t.rSettleTranNo 
		inner join dbo.mCompany m on m.wCompNo =e.wCC_ToSettleCompNo
		inner join dbo.mAgent a on a.wAgentCodeIn =e.wCC_ToAgentCodeIn
		where			 			
			t.rInstantVersion='V2'
			and e.wItemCode='BE'

	

	;WITH cteAllChipTran AS (
		SELECT ect.RowID, ect.wCompNo, ect.wSettleInstantTranNo, ect.wAgentCodeIn, ect.wCurrCode, ect.wCashChip FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wCompNo, vct.wSettleInstantTranNo, vct.wAgentCodeIn, vct.wCurrCode, vct.wCashChip FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	INSERT INTO #TmpCardDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName,
								rCardType, rCardCodeIn, rCardCode, rCardCode_Display, rCurrCode, rCardAmt)		
		Select 
			--(Select count(*) from #TmpCardDtlList where rSettleTranNo =t.rSettleTranNo )+1 as rKey, 
			(Select count(*) from #TmpCardDtlList where rSettleTranNo =t.rSettleTranNo )+
			(ROW_NUMBER() over (PARTITION BY t.rSettleTranNo Order by e.RowID )) as rKey,
			t.rSettleTranNo, e.wCompNo, m.wCName , N'即差', t.rToDiffCardCodeIn, a.wAgentCode, a.wAgentCode_Display, e.wCurrCode, e.wCashChip
		from #TmpHeaderList t
		left join cteAllChipTran e on e.wSettleInstantTranNo =t.rSettleTranNo and e.wAgentCodeIn =t.rToDiffCardCodeIn
		inner join dbo.mCompany m on m.wCompNo =e.wCompNo 
		inner join dbo.mAgent a on a.wAgentCodeIn =t.rToDiffCardCodeIn
		where isnull(t.rToDiffCardCodeIn,'')<>'' and isnull(e.wCashChip,0)<>0
			and t.rInstantVersion=''
		--and a.wType='AGENT'
		order by t.rSettleTranNo

	--select 'CardList', * from #TmpCardDtlList order by rSettleTranNo , rKey

	-- 即出咭轉帳
	;WITH cteAllChipTran AS (
		SELECT ect.RowID, ect.wCompNo, ect.wSettleInstantTranNo, ect.wAgentCodeIn, ect.wCurrCode, ect.wCashChip, ect.wTranType FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wCompNo, vct.wSettleInstantTranNo, vct.wAgentCodeIn, vct.wCurrCode, vct.wCashChip, vct.wTranType FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	INSERT INTO #TmpTransferDtlList (rKey, rSettleTranNo, rSettleCompNo, rCompCName, rTxFxAmt)		
		SELECT (ROW_NUMBER() over (PARTITION BY e.wSettleInstantTranNo Order by e.RowID )) as rKey,
				h.rSettleTranNo, e.wCompNo, m.wCName, e.wCashChip  
		FROM #TmpHeaderList h		
		LEFT JOIN cteAllChipTran e on e.wSettleInstantTranNo =h.rRefChipMoveTranNo 
				and e.wTranType ='CR' and e.wSettleInstantTranNo is not null 
				and h.rToAgentCodeIn =e.wAgentCodeIn 
		LEFT JOIN dbo.mCompany m on m.wCompNo =e.wCompNo 
		where		e.wTranType ='CR' and e.wSettleInstantTranNo is not null 
		order by e.wSettleInstantTranNo, e.RowID 
	
	--select 'TransferList', * from #TmpTransferDtlList
		
		
		Insert into #TmpMergeList (rSettleTranNo , rKey)		
			Select rSettleTranNo, rKey from #TmpHeaderList 
			union 
			Select rSettleTranNo, rKey from #TmpSubHeaderList 
			union
			Select rSettleTranNo, rKey from #TmpDtlList 
			union
			Select rSettleTranNo, rKey from #TmpExpDtlList 
			union 
			Select rSettleTranNo, rKey from #TmpCardDtlList 
			union 
			Select rSettleTranNo, rKey from #TmpTransferDtlList 
			union
			Select rSettleTranNo, rKey from #TmpSubPointExpList

		--select 'MergeList', * from #TmpMergeList order by rSettleTranNo , rKey

		--Select * from #TmpMergeList order by rSettleTranNo , rKey 

		insert into #TmpRptResult (rSettleRID, rSettleTranNo, rAgentCodeIn, rAgentCode, rAgentCode_Display, rUpLvlAgentCode_Display, rUpLvlAgentCName,
				  				rAgentCName, rCompNo, rCompCName,
								rDate, rShift, rCurDateTime, rRollAmt,
								rCommission, 
								rPointExpCurrCode,
								rBFDrinkShare,	rBFDrinkNonShare,
								rBFExpShare, rBFExpNonShare, 
								rCurTotDrinkShare, rCurTotDrinkNonShare,
								rCurTotExpShare, rCurTotExpNonShare,	
								rCurTotExpCardShare, rCurTotExpCardNonShare,
								rExpRemain,	rDiffCardAmt, rCommissionCutoff,
								rCurrCode_SubHdr,							
								rRolling_SubHdr,
								rCommission_SubHdr,
								rDiffCardAmt_SubHdr,
								rCommissionCutoff_SubHdr,
								rSettleTranNo_Dtl,
								rSettleRID_Dtl,
								rRollCompNo_Dtl, rRollCompCName_Dtl, 
								rRollCageCodeIn_Dtl, rRollCageCName_Dtl,
								rCurrCode_Dtl,
								rRollAmt_Dtl,
								rCommission_Dtl, rBFDrink_Dtl,
								rBFExp_Dtl,	rDrink_Dtl, rExp_Dtl, 
								rExpCard_Dtl,	rExpRemain_Dtl,
								rRollTypeCode_Dtl, rRollTypeName_Dtl,
								rCompCName_ExpDtl,
								rCurrCode_ExpDtl,
								rTypeDesc_ExpDtl,
								rAmount_ExpDtl,
								rSettleTranNoCard_Dtl,
								rCardType_Dtl, rCardCodeIn_Dtl, 
								rCardCode_Dtl, rCardCode_Display_Dtl,
								rCurrCode, rCardAmt_Dtl, 
								rSettleTranNoTxFr_Dtl,
								rTxFrCompNo_Dtl, rTxFrCompCName_Dtl,
								rTxAmt_Dtl, rKey,rSettleType, rEliteMemberName)
		Select	h.rSettleRID, m.rSettleTranNo, h.rAgentCodeIn, h.rAgentCode, h.rAgentCode_Display, h.rUpLvlAgentCode_Display, h.rUpLvlAgentCName,
			 	h.rAgentCName, h.rCompNo, h.rCompCName, 
				h.rDate, h.rShift, 	h.rCurDateTime,	h.rRolling, 
				h.rCommission, 
				p.rCurrCode as rPointExpCurrCode,
				p.rBFDrinkShare, p.rBFDrinkNonShare,
				p.rBFExpShare, p.rBFExpNonShare,
				p.rCurTotDrinkShare, p.rCurTotDrinkNonShare,
				p.rCurTotExpShare, p.rCurTotExpNonShare,
				p.rCurTotExpCardShare, p.rCurTotExpCardNonShare,
				h.rExpRemain, h.rDiffCardAmt, 
				h.rCommissionCutoff,
				s.rCurrCode,
				s.rRolling,
				s.rCommission,
				s.rDiffCardAmt,
				s.rCommissionCutoff,
				d.rSettleTranNo, 
				d.rSettleRID_Dtl,
				d.rSettleCompNo, d.rCompCName,
				d.rSettleCageCodeIn, d.rCageCName,
				d.rCurrCode,
				d.rRolling,
				d.rCommission, d.rBFDrink, 
				d.rBFExp, d.rCurTotDrink, d.rCurTotExp,
				d.rCurTotExpCard, d.rExpRemain,
				d.rRollTypeCode, d.rRollTypeName,				 
				e.rCompCName,
				e.rCurrCode,
				e.rTypeDesc,
				e.rAmount,
				c.rSettleTranNo, 
				c.rCardType as rCardType_Dtl, c.rCardCodeIn as rCardCodeIn_Dtl, 
				c.rCardCode as rCardCode_Dtl, c.rCardCode_Display as rCardCode_Display_Dtl,
				c.rCurrCode, c.rCardAmt as rCardAmt_Dtl, 
				t.rSettleTranNo,
				t.rSettleCompNo as rTxFrCompNo_Dtl, t.rCompCName as rTxFrCompCName_Dtl,
				t.rTxFxAmt as rTxAmt_Dtl, m.rKey, h.rSettleType, h.rEliteMemberName
		from #TmpMergeList m
		left join #TmpHeaderList h on h.rSettleTranNo =m.rSettleTranNo and h.rKey =m.rKey 
		left join #TmpSubHeaderList s on s.rSettleTranNo =m.rSettleTranNo and s.rKey =m.rKey 
		left join #TmpDtlList d on d.rSettleTranNo=m.rSettleTranNo and d.rKey =m.rKey 
		left join #TmpExpDtlList e on e.rSettleTranNo=m.rSettleTranNo and e.rKey =m.rKey 
		left join #TmpCardDtlList c on c.rSettleTranNo =m.rSettleTranNo and c.rKey =m.rKey
		left join #TmpTransferDtlList t on t.rSettleTranNo =m.rSettleTranNo and t.rKey =m.rKey
		left join #TmpSubPointExpList p on p.rSettleTranNo=m.rSettleTranNo and p.rKey=m.rKey
		order by m.rSettleTranNo , m.rKey 
	
	/*
	update #TmpRptResult set rSettleTranNo  = (case when rSettleTranNo_Dtl is not null then
													rSettleTranNo_Dtl else
													(case when rSettleTranNoCard_Dtl is not null then
													rSettleTranNoCard_Dtl else
																rSettleTranNoTxFr_Dtl 
													end) 
											   end)
	where rSettleTranNo is null
	*/
	update t set 
		t.rSortDateTime = t.rCurDateTime
	from 
		#TmpRptResult t

	update t set t.rSortDateTime =(Select Top 1 rSortDateTime from #TmpRptResult 
								where rSettleTranNo =t.rSettleTranNo 
										and rSortDateTime is not null)
	from #TmpRptResult t

	-- Update Max rec for each transaction
	;with cteResult as (
		Select 
			rSettleTranNo, max(rKey) as rMaxKey
		from 
			#TmpRptResult
		group by 
			rSettleTranNo
	)
	update t set
		t.rMaxKey=c.rMaxKey 
	from 
		#TmpRptResult	t  
	inner join 
		cteResult c on c.rSettleTranNo=t.rSettleTranNo

	-- Return Result
	Select rSettleRID,	rSettleTranNo,	rKey, rMaxKey, rAgentCodeIn,	
		rAgentCode,	rAgentCode_Display, rAgentCName, rUpLvlAgentCode_Display, rUpLvlAgentCName, rCompNo,
		rCompCName,	rDate, rShift, rCurDateTime,
		rRollAmt, rCommission, 
		rPointExpCurrCode,
		rBFDrinkShare,
		rBFDrinkNonShare, rBFExpShare,
		rBFExpNonShare, 
		rCurTotDrinkShare, rCurTotDrinkNonShare, 
		rCurTotExpShare, rCurTotExpNonShare, 
		rCurTotExpCardShare, rCurTotExpCardNonShare,	
		rExpRemain,
		rDiffCardAmt, rCommissionCutoff,
		
		--轉碼By CurrCode
		rCurrCode_SubHdr,									
		rRolling_SubHdr,
		rCommission_SubHdr,
		rDiffCardAmt_SubHdr,
		rCommissionCutoff_SubHdr,
		
		--轉碼明細(廳)
		rSettleRID_Dtl,
		rRollCompNo_Dtl, rRollCompCName_Dtl,
		rRollCageCodeIn_Dtl, rRollCageCName_Dtl,
		rCurrCode_Dtl, 
		rRollTypeCode_Dtl, rRollTypeName_Dtl,
		rRollAmt_Dtl, rCommission_Dtl, rBFDrink_Dtl,
		rBFExp_Dtl,	
		rDrink_Dtl,
		rExp_Dtl, rExpCard_Dtl,	rExpRemain_Dtl,
		-- 津貼/消費明細(廳)
		rCompCName_ExpDtl,
		rCurrCode_ExpDtl,
		rTypeDesc_ExpDtl,
		rAmount_ExpDtl,
		-- 相關戶口類別
		rCardType_Dtl, rCardCodeIn_Dtl,	rCardCode_Dtl, rCardCode_Display_Dtl,
		rCurrCode,
		rCardAmt_Dtl, rTxFrCompNo_Dtl, rTxFrCompCName_Dtl,
		rTxAmt_Dtl ,RTRIM(rSettleType) AS rSettleType, rEliteMemberName,
		rSortDateTime
	from 
		#TmpRptResult
    INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = #TmpRptResult.rAgentCodeIn
	WHERE (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
	--where rSettleTranNo ='40_20140220_000040'
	order by 
		rSortDateTime, rSettleTranNo , rKey, rMaxKey 

	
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
	IF OBJECT_ID('tempdb..#TmpSubHeaderList') IS NOT NULL
		DROP TABLE #TmpSubHeaderList
	IF OBJECT_ID('tempdb..#TmpExpDtlList') IS NOT NULL
		DROP TABLE #TmpExpDtlList				
	IF OBJECT_ID('tempdb..#TmpSubPointExpList') IS NOT NULL
		DROP TABLE #TmpSubPointExpList				
		
END
GO
