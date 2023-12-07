SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSettleInstantPrintOutV3] 
(	
	/*
		即出V3 - 即出後Report/即出紀錄Report		
		--- Print out the completed Transaction
		exec spq.GetSettleInstantPrintoutV3 '', '', 'H', '10_20151005_000916','mac01'		-- Header
		exec spq.GetSettleInstantPrintoutV3 '', '', 'D', '10_20151005_000916','mac01'		-- Detail
	*/

	@pYearMth varchar(6),	
	@pLineGrp nvarchar(10),
	@pShowType varchar(1),					-- Show (H)eader/(D)etails
	@pSettleTranNo varchar(20),			-- if it has Settlement transaction
	@pLocationGrp varchar(15) = ''
	/** 		
		-> 
	**/
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	

	declare @sRtnStatus nvarchar(MAX)
	declare @sInclude smallint
	declare @sDeductExpOpt int
	declare @sFirstCompNo_Share int, @sFirstCompNo_NonShare int
	declare @sIsOversea varchar(1), @sLocationCurrCode nvarchar(10)
	declare @sRollByCurrLst nvarchar(1000), @sCommByCurrLst nvarchar(1000), @sCurrRateLst nvarchar(1000)
	declare @sLocationGrpSet varchar(100)
	set @pLocationGrp=''  -- Igore location case
	set @sIsOversea = dbo.fnIsOverseaLocation(null, @pLocationGrp);	-- if oversea, Rolling and expense need not filter the yearMth

	--for edmx
	/*
	Select 		
		cast('201302' as varchar(6)) as wYearMth,		
		cast('HELLO TEST' as nvarchar(30)) as wCompCName, 
		cast('AGENTCODE' as nvarchar(18)) as wAgentCode, 
	    cast('AGENTNAME' as nvarchar(50)) as wAgentCName,		
		cast(10 as int)					 as wCompNo, 
		CAST('1000000001' AS VARCHAR(14)) AS wCageCodeIn,
		CAST(N'星際' AS NVARCHAR(30)) AS wCageCName,
		cast('00010101' as VARCHAR(18))  as	wAgentCodeIn, 		
		cast('HKD' as nvarchar(10))		 as	wCurrCode, 
		cast(10000  as NUMERIC(18,4))	 as w_TotalRoll, 
		cast(1  as NUMERIC(18,4))		 as wC_Roll, 
		cast(0.1 as NUMERIC(18,4))		 as wC_Comm, 
		cast(2  as NUMERIC(18,4))		 as wC_Drink,
		cast(3  as NUMERIC(18,4))		 as wS_Roll, 
		cast(4  as NUMERIC(18,4))		 as wS_Comm, 
		cast(5  as NUMERIC(18,4))		 as wS_Drink, 
		cast(6  as NUMERIC(18,4))		 as wI_Roll, 
		cast(7  as NUMERIC(18,4))		 as wI_Comm, 
		cast(8  as NUMERIC(18,4))		 as wI_Drink, 
		cast(9  as NUMERIC(18,4))		 as wCI_Roll, 
		cast(10  as NUMERIC(18,4))		 as	wCI_Comm,
		cast(11  as NUMERIC(18,4))		 as	wCI_Drink, 
		cast(9  as NUMERIC(18,4))		 as wMI_Roll, 
		cast(10  as NUMERIC(18,4))		 as	wMI_Comm,
		cast(11  as NUMERIC(18,4))		 as	wMI_Drink,
		cast(12  as NUMERIC(18,4))		 as	wBFDrink, 
		cast(13  as NUMERIC(18,4))		 as	wBFExp, 
		cast(14  as NUMERIC(18,4))		 as	wBFExpDeduct, 
		cast(15  as NUMERIC(18,4))		 as	wPenaltyDeduct,	
		cast(16  as NUMERIC(18,4))		 as	wPenalty, 
		cast(17  as NUMERIC(18,4))		 as	wBFPenalty,
		cast(18  as NUMERIC(18,4))		 as	wCurTotComm, 
		cast(19  as NUMERIC(18,4))		 as	wCurTotDrink, 
		cast(20  as NUMERIC(18,4))		 as	wCurTotExp, 
		cast(21  as NUMERIC(18,4))		 as	wCurTotExp_Card, 
		cast(22  as NUMERIC(18,4))		 as	wCurTotDrinkRemain_Share,
		cast(23  as NUMERIC(18,4))		 as	wCurTotDrinkRemain_NonShare, 
		cast(24  as NUMERIC(18,4))		 as	wDrinkRemain, 
		cast(25  as NUMERIC(18,4))		 as	wDrinkToNextMonth, 
		cast(26  as NUMERIC(18,4))		 as	wDrinkToCash, 
		cast(27  as NUMERIC(18,4))		 as	wDrinkPeriod, 
		cast(28  as NUMERIC(18,4))		 as	wExpRemain, 
		cast(29  as NUMERIC(18,4))		 as	wCommission, 
		cast(30  as NUMERIC(18,4))		 as	wCommissionCutoff, 
		cast('' as nvarchar(3))  as	wTranType,
		cast(90 as NUMERIC(18,6)) as wCommRate,
		cast(0 as NUMERIC(18,6)) as wDrinkRate,		
		cast(''as nvarchar(100)) as wRtnStatus,
		cast(''as nvarchar(100)) as wRtnSettleTran,
		cast(0 as int) as	wDrinkGrp, 
		cast(0 as int) as	wSettleLevel,
		cast(null as datetime) as wCurDateTime,
		cast(null as int) as wDeductExpOpt,		
		cast('' as nvarchar(6)) as wLastCompShiftYearMth,
		cast('' as NVARCHAR(10)) as wTableType,		
		cast('' as NVARCHAR(5))  as wCurrCodeLocal,	
		cast(29  as NUMERIC(18,4)) as wCommissionHKD, 
		cast(30  as NUMERIC(18,4)) as wCommissionCutoffHKD,
		cast(0   as NUMERIC(12,6)) as wFxRateCurrToHKD,
		cast(0   as NUMERIC(12,6)) as wFxRateDivideCurrToHKD, 		
		cast(0 as NUMERIC(18,4)) as wGlobalPoint_InHKD,
		cast(0 as NUMERIC(18,4)) as wGlobalPoint_InForeignCurr,
		cast('' as nvarchar(15)) as wLocationGrp,
		cast('' as nvarchar(30)) as wCustomerCName,		
		cast('' as NVARCHAR(1000)) as wRollDtl_Display,
		cast('' as NVARCHAR(1000)) as wCommDtl_Display,
		cast('' as varchar(20)) as wRpt_ItemCode,		
		cast(0  as NUMERIC(18,4)) as wRpt_Macau_Share_HKD,	
		cast(0  as NUMERIC(18,4)) as wRpt_Macau_Share_CNY, 
		cast(0  as NUMERIC(18,4)) as wRpt_Macau_WynnShare_HKD,	
		cast(0  as NUMERIC(18,4)) as wRpt_Macau_WynnShare_CNY, 
		cast(0  as NUMERIC(18,4)) as wRpt_Macau_NonShare_HKD,
		cast(0  as NUMERIC(18,4)) as wRpt_Macau_NonShare_CNY,
		cast(0  as NUMERIC(18,4)) as wRpt_Philip_HKD,
		cast(0  as NUMERIC(18,4)) as wRpt_Philip_CNY,
		cast(0  as NUMERIC(18,4)) as wRpt_Philip_PHP,
		cast(0  as NUMERIC(18,4)) as wRpt_Philip_TWD,
		cast(0  as NUMERIC(18,4)) as wRpt_Aust_AUD,
		cast(0  as NUMERIC(18,4)) as wRpt_Aust_HKD,
		cast(0  as NUMERIC(18,4)) as wRpt_Aust_CNY,
		cast(0  as NUMERIC(18,4)) as wRpt_Korea_KRW,
		cast(0  as NUMERIC(18,4)) as wRpt_Korea_CNY,
		cast('' as NVARCHAR(1000)) as wCurrRateLst_Display,
		cast(0  as NUMERIC(18,4)) as wRpt_Viet_HKD,
		cast(0  as NUMERIC(18,4)) as wRpt_Viet_CNY,
		--2023-06-26 Osborn add VND , USD
		cast(0  as NUMERIC(18,4)) as wRpt_Viet_VND,
		cast(0  as NUMERIC(18,4)) as wRpt_Viet_USD,
		cast(0  as NUMERIC(18,4)) as wRpt_Camb_HKD,
		cast(0  as NUMERIC(18,4)) as wRpt_Camb_CNY,
		cast(0  as NUMERIC(18,4)) as wRpt_Camb_USD,
		cast('' as VARCHAR(15))		AS wPt_LocationGrp, 
		cast('HKD' as varchar(3))	AS wPt_CurrCode, 
		cast(0  as NUMERIC(18,4)) AS wPt_ShareAmount, 		
		cast(0  as NUMERIC(18,4)) AS wPt_NonShareAmount, 
		cast('' as VARCHAR(15))		AS wPt_SettleLocationGrp,
		cast(0  as NUMERIC(12, 6)) AS wPt_FxRateDaily, 
		cast(0  as NUMERIC(12, 6)) AS wPt_DeductRatio, 
		cast('HKD' as varchar(3))	AS wPt_SettleCurrCode, 
		cast(0  as NUMERIC(18, 4)) AS wPt_ShareSettleAmount, 
		cast(0  as NUMERIC(18, 4)) AS wPt_NonShareSettleAmount,
		cast('N'  as CHAR(1)) AS wPt_IsWynnShare
	RETURN 
	*/


	Create table #sCurrList
    (	
		wTableType nvarchar(10),
		wCurr nvarchar(10),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wToCurr nvarchar(10)		
    );

		
    CREATE TABLE #sLocCompList 
		(
			wCompNo int,
			wCageCodeIn nvarchar(10),
			wCName nvarchar(30),
			wCurr nvarchar(10),
			wDrinkGrp int,
			wSortSeq int,
			wStatus nvarchar(2),
			wMain smallint,
			wNotForRolling smallint,
			wLocationGrp varchar(15)			
		);



	DECLARE @sLineGrpLst TABLE
		(
			wLineGrp nvarchar(10)
		);


	------------------------------------------------------------------------------------------------
	CREATE TABLE #sResult
	(
		wRowId						INT identity(1,1) primary key,	
		wYearMth					NVARCHAR(6),
		wCompCName					NVARCHAR(30), 
		wAgentCode					NVARCHAR(18), 
	    wAgentCName					NVARCHAR(50),	
		wCompNo						INT, 
		wCageCodeIn					VARCHAR(14),
		wCageCName					NVARCHAR(30),
		wAgentCodeIn				VARCHAR(18), 	
		wCurrCode					NVARCHAR(10), 
		w_TotalRoll					NUMERIC(18,4), 
		wC_Roll						NUMERIC(18,4), 
		wC_Comm						NUMERIC(18,4), 
		wC_Drink					NUMERIC(18,4),
		wS_Roll						NUMERIC(18,4), 
		wS_Comm						NUMERIC(18,4), 
		wS_Drink					NUMERIC(18,4), 
		wI_Roll						NUMERIC(18,4), 
		wI_Comm						NUMERIC(18,4), 
		wI_Drink					NUMERIC(18,4), 
		wCI_Roll					NUMERIC(18,4), 
		wCI_Comm					NUMERIC(18,4),
		wCI_Drink					NUMERIC(18,4), 
		wMI_Roll					NUMERIC(18,4), 
		wMI_Comm					NUMERIC(18,4),
		wMI_Drink					NUMERIC(18,4), 
		wBFDrink					NUMERIC(18,4), 
		wBFExp						NUMERIC(18,4), 
		wBFExpDeduct				NUMERIC(18,4), 
		wPenaltyDeduct				NUMERIC(18,4),	
		wPenalty					NUMERIC(18,4), 
		wBFPenalty					NUMERIC(18,4),
		wCurTotComm					NUMERIC(18,4), 
		wCurTotDrink				NUMERIC(18,4), 
		wCurTotExp					NUMERIC(18,4), 
		wCurTotExp_Card				NUMERIC(18,4), 
		wCurTotDrinkRemain_Share	NUMERIC(18,4),
		wCurTotDrinkRemain_NonShare NUMERIC(18,4), 
		wDrinkRemain				NUMERIC(18,4),  
		wDrinkToNextMonth			NUMERIC(18,4), 
		wDrinkToCash				NUMERIC(18,4), 
		wDrinkPeriod				NUMERIC(18,4), 
		wExpRemain					NUMERIC(18,4), 
		wCommission					NUMERIC(18,4), 
		wCommissionCutoff			NUMERIC(18,4), 
		wTranType					NVARCHAR(3),
		wCommRate					NUMERIC(18,6),
		wDrinkRate					NUMERIC(18,6),	
		wRtnStatus					NVARCHAR(100),
		wRtnSettleTran				NVARCHAR(100),
		wDrinkGrp					INT, 
		wSettleLevel				INT,
		wCurDateTime				DATETIME,
		wDeductExpOpt				INT,	
		wLastCompShiftYearMth		NVARCHAR(6),	
		wGlobalPoint_InHKD			NUMERIC(18,4),
		wGlobalPoint_InForeignCurr	NUMERIC(18,4),
		wLocationGrp				NVARCHAR(15),
		wCommissionHKD				NUMERIC(18,4), 
		wCommissionCutoffHKD		NUMERIC(18,4), 
		wTableType					NVARCHAR(10),		
		wCurrCodeLocal				NVARCHAR(5),		
		wFxRateCurrToLocal			NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal	NUMERIC(12,6) default 0,	
		wFxRateCurrToHKD			NUMERIC(12,6) default 0,
		wFxRateDivideCurrToHKD		NUMERIC(12,6) default 0,
		wSortSeq					INT,	
		wRollDtl_Display			NVARCHAR(1000),
		wCommDtl_Display			NVARCHAR(1000),
		wRpt_ItemCode				varchar(20),		
		wRpt_Macau_Share_HKD		NUMERIC(18,4) default 0,	
		wRpt_Macau_Share_CNY		NUMERIC(18,4) default 0,
		wRpt_Macau_WynnShare_HKD	NUMERIC(18,4) default 0,	
		wRpt_Macau_WynnShare_CNY	NUMERIC(18,4) default 0,
		wRpt_Macau_NonShare_HKD		NUMERIC(18,4) default 0,
		wRpt_Macau_NonShare_CNY		NUMERIC(18,4) default 0,
		wRpt_Philip_HKD				NUMERIC(18,4) default 0,
		wRpt_Philip_CNY				NUMERIC(18,4) default 0,
		wRpt_Philip_PHP				NUMERIC(18,4) default 0,
		wRpt_Philip_TWD				NUMERIC(18,4) default 0,
		wRpt_Aust_AUD				NUMERIC(18,4) default 0,
		wRpt_Aust_HKD				NUMERIC(18,4) default 0,
		wRpt_Aust_CNY				NUMERIC(18,4) default 0,
		wRpt_Korea_KRW				NUMERIC(18,4) default 0,
		wRpt_Korea_CNY				NUMERIC(18,4) default 0,
		wCurrRateLst_Display		NVARCHAR(1000),
		wRpt_Viet_HKD				NUMERIC(18,4) default 0,
		wRpt_Viet_CNY				NUMERIC(18,4) default 0,
		--2023-06-26 Osborn add VND,USD
		wRpt_Viet_VND				NUMERIC(18,4) default 0,
		wRpt_Viet_USD				NUMERIC(18,4) default 0,
		wRpt_Camb_HKD				NUMERIC(18,4) default 0,
		wRpt_Camb_CNY				NUMERIC(18,4) default 0,
		wRpt_Camb_USD				NUMERIC(18,4) default 0,
		wPt_LocationGrp				VARCHAR(15) DEFAULT '', 
		wPt_CurrCode				VARCHAR(3) DEFAULT '', 
		wPt_ShareAmount				NUMERIC(18, 4) DEFAULT 0, 
		wPt_NonShareAmount			NUMERIC(18, 4) DEFAULT 0, 
		wPt_SettleLocationGrp		VARCHAR(15) DEFAULT '', 
		wPt_FxRateDaily				NUMERIC(12, 6) DEFAULT 0, 
		wPt_DeductRatio				NUMERIC(12, 6) DEFAULT 0, 
		wPt_SettleCurrCode			VARCHAR(3) DEFAULT '', 
		wPt_ShareSettleAmount		NUMERIC(18, 4) DEFAULT 0, 
		wPt_NonShareSettleAmount	NUMERIC(18, 4) DEFAULT 0,
		wPt_IsWynnShare				CHAR(1) DEFAULT 'N'
	)

	------------------------------------------------------------------------------------------------
	-- Get Comp List
	Insert into #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling, wLocationGrp)
		Select m.wCompNo, cg.wCageCodeIn, m.wCName, m.wCurrCode, m.wDrinkGrp, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling, m.wLocationGrp
			from dbo.mCompany m with (nolock)
			Left Join (Select wCompNo, MAX(wCageCodeIn) as wCageCodeIn from dbo.mCage with (nolock) Group by wCompNo) as cg on m.wCompNo = cg.wCompNo			
		Where (@pLocationGrp = '' Or wLocationGrp=@pLocationGrp or 
						(@sLocationGrpSet like '%'+wLocationGrp+'%' and @sLocationGrpSet like '%'+@pLocationGrp+'%'))
			AND m.wCompNo NOT IN (62, 38) --撲克王, 晨麗撲克王
	------------------------------------------------------------------------------------------------
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END
	
	------------------------------------------------------------------------------------------------------------------------------------------
	/***************************************************
	Mode P - Print
	****************************************************/
	;WITH cteAllSettleTranInstantDtl AS (
		SELECT RowID, wYearMth, wSettleCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wC_Roll, wFxRateChip, wC_Comm, wC_Drink, 
		wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_Comm, wMI_Drink,
		wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
		wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, wCommission, wCommissionCutoff, wCurDateTime, wGlobalPoint_InHKD, 
		wGlobalPoint_InForeignCurr, wTableType, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD, 
		wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD, wCompNo, wSettleTranNo, wSettleLineGrp, wTranType
		FROM dbo.eSettleTranInstantDtl AS estid WITH (nolock)
		UNION ALL
		SELECT RowID, wYearMth, wSettleCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wC_Roll, wFxRateChip, wC_Comm, wC_Drink, 
		wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_Comm, wMI_Drink,
		wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
		wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, wCommission, wCommissionCutoff, wCurDateTime, wGlobalPoint_InHKD, 
		wGlobalPoint_InForeignCurr, wTableType, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD, 
		wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD, wCompNo, wSettleTranNo, wSettleLineGrp, wTranType 
		FROM arch.vwSettleTranInstantDtl AS vstid WITH (nolock)
	), cteAllSettleTranInstant AS (
		SELECT RowID, wYearMth, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, wMI_Roll,
		wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Comm, wMI_Drink,
		wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
		wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, wCommission, wCommissionCutoff, wCurDateTime, 
		wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wCommissionHKD, wCommissionCutoffHKD, wSettleTranNo
		FROM dbo.eSettleTranInstant AS esti WITH (nolock)
		UNION ALL
		SELECT RowID, wYearMth, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, wMI_Roll,
		wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Comm, wMI_Drink,
		wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
		wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, wCommission, wCommissionCutoff, wCurDateTime, 
		wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wCommissionHKD, wCommissionCutoffHKD, wSettleTranNo 
		FROM arch.vwSettleTranInstant AS vsti WITH (nolock)
	)
	insert into #sResult (wYearMth, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCName, 
			wCurrCode, wC_Roll, wC_Comm , wC_Drink,
			wS_Roll , wS_Comm , wS_Drink,
			wI_Roll , wI_Comm , wI_Drink , wCI_Roll , wCI_Comm, wCI_Drink,
			wMI_Roll , wMI_Comm, wMI_Drink, 
			wBFDrink , wBFExp , wBFExpDeduct, wBFPenalty, wPenaltyDeduct, wPenalty,
			wCurTotComm , wCurTotDrink , wCurTotExp , wCurTotExp_Card, wDrinkRemain , wDrinkToNextMonth , wDrinkPeriod , 
			wDrinkToCash, wExpRemain , wCommission , wCommissionCutoff, wTranType, wCurDateTime,
			wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, 
			wTableType, wCurrCodeLocal, wFxRateCurrToLocal,wFxRateDivideCurrToLocal,
			wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD)
		---
		Select  e.wYearMth, e.wSettleCompNo, e.wCageCodeIn, e.wAgentCodeIn, m.wAgentCode, m.wCName, 
				e.wCurrCode, (e.wC_Roll * e.wFxRateChip), e.wC_Comm, e.wC_Drink, 
				e.wS_Roll, e.wS_Comm, e.wS_Drink, 
				e.wI_Roll, e.wI_Comm, e.wI_Drink, e.wCI_Roll, e.wCI_Comm, e.wCI_Drink, 
				isnull(e.wMI_Roll * e.wFxRateChip, 0), isnull(e.wMI_Comm,0), e.wMI_Drink, 
				e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, 
				e.wCurTotComm, e.wCurTotDrink, e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
				e.wDrinkToCash, e.wExpRemain, e.wCommission, e.wCommissionCutoff, 'D' as wTranType, e.wCurDateTime,
				e.wGlobalPoint_InHKD, e.wGlobalPoint_InForeignCurr,
				e.wTableType, e.wCurrCodeLocal, e.wFxRateCurrToLocal, e.wFxRateDivideCurrToLocal,
				e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD, e.wCommissionHKD, e.wCommissionCutoffHKD
			from cteAllSettleTranInstantDtl e with (nolock)
				inner join #sLocCompList lc on lc.wCompNo = e.wCompNo --AND lc.wCageCodeIn = e.wCageCodeIn
				Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn				
				Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
			Where (e.wSettleTranNo =@pSettleTranNo)					
				And e.wSettleLineGrp = @pLineGrp
				And e.wTranType ='H'
				And (@pShowType = 'D')
		Union all
		Select  e.wYearMth, e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, m.wAgentCode, m.wCName, 
				e.wCurrCode, e.wC_Roll, e.wC_Comm, e.wC_Drink, 
				e.wS_Roll, e.wS_Comm, e.wS_Drink, 
				e.wI_Roll, e.wI_Comm, e.wI_Drink, e.wCI_Roll, e.wCI_Comm, e.wCI_Drink, 
				isnull(e.wMI_Roll, 0), isnull(e.wMI_Comm, 0), e.wMI_Drink, 
				e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, 
				e.wCurTotComm, e.wCurTotDrink, e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
				e.wDrinkToCash, e.wExpRemain, e.wCommission, e.wCommissionCutoff, 'H' as wTranType, e.wCurDateTime,
				e.wGlobalPoint_InHKD, e.wGlobalPoint_InForeignCurr,
				'' as wTableType, '' as wCurrCodeLocal, 0 as wFxRateCurrToLocal, 0 as wFxRateDivideCurrToLocal,
				0 as wFxRateCurrToHKD, 0 as wFxRateDivideCurrToHKD, e.wCommissionHKD, e.wCommissionCutoffHKD
			from cteAllSettleTranInstant e with (nolock)
				inner join #sLocCompList lc on lc.wCompNo = e.wCompNo --AND lc.wCageCodeIn = e.wCageCodeIn
				Left Join mAgent m with (nolock) on m.wAgentCodeIn = e.wAgentCodeIn
				Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
			Where (e.wSettleTranNo =@pSettleTranNo)
				And (@pShowType = 'H')
	-----------------------------------------------
	;WITH cteAllSettleTranInstant AS (
		SELECT RowID, wDeductExpOpt, wSettleTranNo FROM dbo.eSettleTranInstant AS esti WITH (nolock)
		UNION ALL
		SELECT RowID, wDeductExpOpt, wSettleTranNo FROM arch.vwSettleTranInstant AS vsti WITH (nolock)
	)
	Select @sDeductExpOpt =wDeductExpOpt from cteAllSettleTranInstant with (nolock) where wSettleTranNo =@pSettleTranNo

	-------------------------------------------------------------------
	-- Show B/F Expense, Expense, Expense Remain to First CompNo 
	----
	Select Top 1 @sFirstCompNo_Share=e.wCompNo 
		from dbo.mCompany c	with (nolock)		
			inner Join #sResult e on c.wCompNo = e.wCompNo
		Where c.wDrinkGrp =0 and e.wTranType ='D'
			And ((@sIsOversea = 'N' And (e.wC_Roll<>0 or e.wMI_Roll<>0)) or (@sIsOversea = 'Y'))
		Order by c.wSortSeq
	----
	If isnull(@sFirstCompNo_Share,0)=0 Begin
		Select Top 1 @sFirstCompNo_Share=e.wCompNo 
			from dbo.mCompany c	with (nolock)
				inner Join #sResult e on c.wCompNo = e.wCompNo
			where c.wDrinkGrp =0 And (e.wCurTotExp <>0 or e.wCurTotExp_Card <>0) And e.wTranType ='D'
					And ((@sIsOversea = 'N' And e.wC_Roll=0 and e.wMI_Roll=0) or (@sIsOversea = 'Y'))
			order by c.wSortSeq 				
	End			
	----
	set @sFirstCompNo_Share=isnull(@sFirstCompNo_Share,0)

	If isnull(@sFirstCompNo_Share,0)>0 Begin
		Update e
			Set e.wBFDrink=d.wBFDrink,
				e.wCurTotExp =d.wCurTotExp,
				e.wCurTotExp_Card=d.wCurTotExp_Card,
				e.wDrinkRemain =d.wDrinkRemain,
				e.wExpRemain =d.wExpRemain
		From #sResult e
		Left join (Select @sFirstCompNo_Share as wCompNo, sum(wBFDrink) as wBFDrink,
					sum(wCurTotExp) as wCurTotExp,
					sum(wCurTotExp_Card) as wCurTotExp_Card,
					sum(wDrinkRemain) as wDrinkRemain,
					sum(wExpRemain) as wExpRemain
					from #sResult s
					left join mCompany c on s.wCompNo=c.wCompNo
					where c.wDrinkGrp =0 and s.wTranType ='D')  d on e.wCompNo =d.wCompNo 
		Where e.wCompNo =@sFirstCompNo_Share and e.wTranType ='D'
	End
	--------------------
	set @sFirstCompNo_NonShare=0 
	Select Top 1 @sFirstCompNo_NonShare =e.wCompNo 
		From #sResult e 			
			left Join mCompany c on c.wCompNo = e.wCompNo
		where c.wDrinkGrp =1 And e.wTranType='D'
				And ((@sIsOversea = 'N' And (e.wC_Roll<>0 or e.wMI_Roll<>0)) or (@sIsOversea = 'Y'))
		order by c.wSortSeq  
	----
	set @sFirstCompNo_NonShare=isnull(@sFirstCompNo_NonShare,0)

	if isnull(@sFirstCompNo_NonShare,0)=0 begin
		Select Top 1 @sFirstCompNo_NonShare =e.wCompNo 
			from dbo.mCompany c	with (nolock)		
				inner Join #sResult e on c.wCompNo = e.wCompNo
			where c.wDrinkGrp =1 And (e.wCurTotExp <>0 or e.wCurTotExp_Card <>0) And e.wTranType ='D'
					And ((@sIsOversea = 'N' And e.wC_Roll=0 And e.wMI_Roll=0) or (@sIsOversea = 'Y'))
			order by c.wSortSeq			
	end
	set @sFirstCompNo_NonShare=isnull(@sFirstCompNo_NonShare,0)
	----			
	if isnull(@sFirstCompNo_NonShare,0)>0 begin
		Update e
			Set	e.wBFDrink=d.wBFDrink,
				e.wCurTotExp =d.wCurTotExp,
				e.wCurTotExp_Card=d.wCurTotExp_Card,
				e.wDrinkRemain =d.wDrinkRemain,
				e.wExpRemain =d.wExpRemain
		From #sResult e
		Left join (Select @sFirstCompNo_NonShare as wCompNo, sum(wBFDrink) as wBFDrink,
						sum(wCurTotExp) as wCurTotExp,
						sum(wCurTotExp_Card) as wCurTotExp_Card,
						sum(wDrinkRemain) as wDrinkRemain,
						sum(wExpRemain) as wExpRemain
						from #sResult s
						left join mCompany c with (nolock) on s.wCompNo=c.wCompNo
						where c.wDrinkGrp =1 and wTranType ='D') d on e.wCompNo =d.wCompNo 
		Where e.wCompNo =@sFirstCompNo_NonShare and e.wTranType ='D'
	end

	Update #sResult
		SET	wBFDrink=0,
			wCurTotExp =0,
			wCurTotExp_Card=0,
			wDrinkRemain =0,
			wExpRemain =0
	where wCompNo Not in (isnull(@sFirstCompNo_Share,0), isnull(@sFirstCompNo_NonShare,0)) and wTranType ='D'

	----------------------------------------------------------------------------------------
	set @sRollByCurrLst=''
		;with cteAllSettleTranInstantDtl AS (
			SELECT RowID, wCurrCode, wMI_Roll, wFxRateChip, wTranType, wC_Roll, wSettleTranNo FROM dbo.eSettleTranInstantDtl AS estid WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wMI_Roll, wFxRateChip, wTranType, wC_Roll, wSettleTranNo FROM arch.vwSettleTranInstantDtl AS vstid WITH (nolock)
		),cteCurrLst as (
			/*Select (wCurrCode+': '+  dbo.FormatNumber(sum(wC_Roll)/10000, 2,1))  +N'萬' as wItems
			from  eSettleTranInstantDtl with (nolock)
			where wTranType='D' and wSettleTranNo =@pSettleTranNo
			group by wCurrCode 
			*/
			Select 
					(wCurrCode+': '+  dbo.FormatNumber(sum(isnull(wC_Roll* wFxRateChip, 0))/10000, 2,1))  +N'萬(現金)' as wItems					
			from  cteAllSettleTranInstantDtl
			where wTranType='D' 
				and wSettleTranNo = @pSettleTranNo
				and isnull(wC_Roll, 0)<>0
			group by 
				wCurrCode 
			union
			Select 
				(wCurrCode+': '+  dbo.FormatNumber(sum(isnull(wMI_Roll * wFxRateChip,0))/10000, 2,1))  +N'萬(月息)' as wItems					
			from  cteAllSettleTranInstantDtl
			where wTranType='D' 
				and wSettleTranNo = @pSettleTranNo
				and isnull(wMI_Roll,0)<>0
			group by 
				wCurrCode 
		)
	Select @sRollByCurrLst =COALESCE(@sRollByCurrLst+ char(13), '')+wItems from cteCurrLst
		
	Update #sResult
			set wRollDtl_Display =@sRollByCurrLst

	-- Commission List by currency
	set @sCommByCurrLst=''
		
		;with cteAllSettleTranInstantDtlSum AS (
			SELECT RowID, wCurrCode, wComm, wTranType, wSettleTranNo, wPt_SettleCurrCode, wPt_FxRateDaily FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wComm, wTranType, wSettleTranNo, wPt_SettleCurrCode, wPt_FxRateDaily FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
		), cteCurrLstByCurrCode as (
			Select 
				wPt_SettleCurrCode AS wCurrCode,
				sum(wComm) as wComm
			from  cteAllSettleTranInstantDtlSum with (nolock)
			where wTranType='HD' 
				  and wSettleTranNo =@pSettleTranNo
			group by 
				wPt_SettleCurrCode
		)
		,cteCurrLst as (
			Select (wCurrCode+': '+  dbo.FormatNumber(wComm,0,0)) as wItems
			from  cteCurrLstByCurrCode
			--where wTranType='H' and wSettleTranNo =@pSettleTranNo				
		)
	Select @sCommByCurrLst =COALESCE(@sCommByCurrLst+ char(13), '')+wItems from cteCurrLst
	set @sCommByCurrLst=(case when left(@sCommByCurrLst,1)=char(13) then right(@sCommByCurrLst, len(@sCommByCurrLst)-1) else @sCommByCurrLst end)
	Update #sResult
			set wCommDtl_Display =@sCommByCurrLst

	-------------------------------------------------------------------------------------------------------------------------------------------------
	
	-- Currency Rate List
	set @sCurrRateLst=''
			;with cteAllSettleTranInstantDtlSum AS (
				SELECT RowID, wPt_SettleCurrCode, wPt_CurrCode, wPt_FxRateDaily, wTranType, wSettleTranNo FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
				UNION ALL
				SELECT RowID, wPt_SettleCurrCode, wPt_CurrCode, wPt_FxRateDaily, wTranType, wSettleTranNo FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
			), cteRateCurrLst as (
				Select 
					wPt_SettleCurrCode, wPt_CurrCode ,  max(wPt_FxRateDaily) as wFxRateDaily
				from  
					cteAllSettleTranInstantDtlSum with (nolock)
				where 
					wTranType='PT' and wSettleTranNo =@pSettleTranNo
					and wPt_FxRateDaily<>1
				group by 
					wPt_SettleCurrCode, wPt_CurrCode
			),
			cteCurrLst as
			(	Select 
					(wPt_SettleCurrCode+'-->'+wPt_CurrCode +': '+ convert(varchar(30), Round(wFxRateDaily, 6, 1))) as wItems
				from 
					cteRateCurrLst
			)

	Select @sCurrRateLst =COALESCE(@sCurrRateLst+ char(13), '')+wItems from cteCurrLst
	
	Update #sResult
			set wCurrRateLst_Display =isnull(@sCurrRateLst,'')

	--------------------------------------------------------------------------------------------------		
	-- Return Result
	IF (@pShowType = 'D')
	BEGIN
		-- Delete Unless Record
		Delete e 
			From #sResult e
				Left Join mCompany c with (nolock) on c.wCompNo = e.wCompNo
			Where isnull(c.wStatus,'') !='A' Or e.wTranType !='D' 
					Or ((@sIsOversea = 'N' And e.wC_Roll = 0 And e.wMI_Roll=0 AND e.wS_Roll = 0 AND e.wCI_Roll = 0 AND e.wI_Roll = 0) And e.wBFDrink=0 And e.wCurTotExp=0 And e.wCurTotExp_Card=0 And e.wExpRemain=0)
		------
		Update e SET
			wCompCName = c.wCName, w_TotalRoll=(e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll),
			wCurTotDrinkRemain_Share = 0, wCurTotDrinkRemain_NonShare = 0, wTranType = 'H', wCommRate = 0, wDrinkRate = 0,				
			wRtnStatus ='', wRtnSettleTran= '',	wDrinkGrp =0, wSettleLevel =0,
			wDeductExpOpt = @sDeductExpOpt,
			wSortSeq = c.wSortSeq
		From #sResult e
		Inner Join 
			dbo.mCompany c with (nolock) on c.wCompNo = e.wCompNo			
	END
	ELSE
	BEGIN
		Update e SET
			wCompCName = c.wCName, wCompNo=c.wCompNo, w_TotalRoll=(e.wC_Roll+e.wS_Roll+e.wI_Roll+e.wCI_Roll+e.wMI_Roll),
			wCurTotDrinkRemain_Share = 0, wCurTotDrinkRemain_NonShare = 0, wTranType = isnull(e.wTranType, @pShowType), wCommRate = 0, wDrinkRate = 0,			
			wRtnStatus ='', wRtnSettleTran= '',	wDrinkGrp =0, wSettleLevel =0,
			wDeductExpOpt = @sDeductExpOpt, 				
			wSortSeq = c.wSortSeq
		From #sResult e
		Left Join 
			dbo.mCompany c with (nolock) on c.wCompNo = e.wCompNo			
	END
	
	-- New Format	
	if @pShowType='D'
	begin
		declare @sIsDeductExpByComm int

		;WITH cteAllSettleTranInstantDtlSum AS (
			SELECT RowID, wSettleTranNo, wTranType, wExpDeduct, wBFExpDeduct FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleTranNo, wTranType, wExpDeduct, wBFExpDeduct FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
		)
		SELECT * INTO #sAllSettleTranInstantDtlSum
		FROM cteAllSettleTranInstantDtlSum
		where wSettleTranNo=@pSettleTranNo and wTranType ='D'
		and (wExpDeduct>0 or wBFExpDeduct>0)

		if exists (Select RowID		
					from 
						#sAllSettleTranInstantDtlSum with (nolock)
					where
						wSettleTranNo=@pSettleTranNo and wTranType ='D'
						and (wExpDeduct>0 or wBFExpDeduct>0) )
		begin
			set @sIsDeductExpByComm=0
		end
		else
			set @sIsDeductExpByComm=1

		;WITH cteAllSettleTranInstantDtlSum AS (
			SELECT RowID, wAgentCodeIn, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wRolling, wFxRateChip, wComm, wCommOrg, wExpDeduct,
			wBFExpDeduct, wCommDiff, wRollType, wSettleTranNo, wTranType , wDrink, wDrinkCutOff, wDrinkDiff
			FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wRolling, wFxRateChip, wComm, wCommOrg, wExpDeduct,
			wBFExpDeduct, wCommDiff, wRollType, wSettleTranNo, wTranType , wDrink, wDrinkCutOff, wDrinkDiff 
			FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
		)
		insert into #sResult (wCurDateTime, wAgentCodeIn, wAgentCode, wAgentCName, wCompNo, wCageCodeIn, wTranType, wRpt_ItemCode,										 
											wCompCName, wCurrCode, w_TotalRoll, wCommission, wCurTotDrink,  wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink,
											wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_Comm, wMI_Drink, wSortSeq)
	
			Select '' , max(c.wAgentCodeIn), '', '', c.wSettleCompNo, c.wSettleCageCodeIn, 'RPD', 'Rolling' as wRpt_ItemCode, 
							max(lc.wCName) as wCompCName, 
							c.wCurrCode, 
							round(sum(wRolling * wFxRateChip),0,1) as w_TotalRoll,
							round(sum(wCommOrg+wExpDeduct+c.wBFExpDeduct+wCommDiff),0, @sIsDeductExpByComm) as wCommission,
							round(sum(c.wDrink),0,1) as wCurTotDrink,
							round(sum(case when c.wRollType='C' then wRolling * wFxRateChip else 0 end ),0, @sIsDeductExpByComm) as wC_Roll,
							round(sum(case when c.wRollType='C' then c.wCommOrg+wExpDeduct +c.wBFExpDeduct +wCommDiff else 0 end ),0, @sIsDeductExpByComm) as wC_Comm,
							round(sum(case when c.wRollType='C' then wDrink else 0 end ),0, 1) as wC_Drink,
							round(sum(case when c.wRollType='S' then wRolling * wFxRateChip else 0 end ),0, @sIsDeductExpByComm) as wS_Roll,
							round(sum(case when c.wRollType='S' then c.wCommOrg+wExpDeduct +c.wBFExpDeduct +wCommDiff else 0 end ),0, @sIsDeductExpByComm) as wS_Comm,
							round(sum(case when c.wRollType='S' then wDrink else 0 end ),0, 1) as wS_Drink,
							round(sum(case when c.wRollType='I' then wRolling * wFxRateChip else 0 end ),0, @sIsDeductExpByComm) as wI_Roll,
							round(sum(case when c.wRollType='I' then c.wCommOrg+wExpDeduct +c.wBFExpDeduct +wCommDiff else 0 end ),0, @sIsDeductExpByComm) as wI_Comm,
							round(sum(case when c.wRollType='I' then wDrink else 0 end ),0, 1) as wI_Drink,
							round(sum(case when c.wRollType='CI' then wRolling * wFxRateChip else 0 end ),0, @sIsDeductExpByComm) as wCI_Roll,
							round(sum(case when c.wRollType='CI' then c.wCommOrg+wExpDeduct +c.wBFExpDeduct +wCommDiff else 0 end ),0, @sIsDeductExpByComm) as wCI_Comm,
							round(sum(case when c.wRollType='CI' then wDrink else 0 end ),0, 1) as wCI_Drink,
							round(sum(case when c.wRollType='MI' then wRolling * wFxRateChip else 0 end ),0, @sIsDeductExpByComm) as wMI_Roll,
							round(sum(case when c.wRollType='MI' then c.wCommOrg+wExpDeduct +c.wBFExpDeduct +wCommDiff else 0 end ),0, @sIsDeductExpByComm) as wMI_Comm,
							round(sum(case when c.wRollType='MI' then wDrink else 0 end ),0, 1) as wCI_Drink,
							max(lc.wSortSeq)
			from 
				cteAllSettleTranInstantDtlSum c with (nolock)
			inner join 
				dbo.mCompany lc on lc.wCompNo=c.wSettleCompNo	
			where
				c.wSettleTranNo=@pSettleTranNo and c.wTranType ='D'
			group by 
				c.wSettleCompNo, c.wSettleCageCodeIn, c.wCurrCode

		;WITH cteAllSettleTranInstantDtlSum AS (
			SELECT 
				RowID, wAgentCodeIn, wTranType, wItemCode, wSettleTranNo, 
				wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
				wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, 
				wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, 
				wRpt_Korea_KRW, wRpt_Korea_CNY, 
				wRpt_Viet_HKD, wRpt_Viet_CNY, 				
				wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD, 
				wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount, wPt_NonShareAmount,
				wPt_SettleLocationGrp, wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount,wPt_NonShareSettleAmount, wPt_IsWynnShare
			FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)

			UNION ALL

			SELECT 
				RowID, wAgentCodeIn, wTranType, wItemCode, wSettleTranNo,
				wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
				wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD,
				wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, 
				wRpt_Korea_KRW, wRpt_Korea_CNY, 
				wRpt_Viet_HKD, wRpt_Viet_CNY, 
				wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD, 
				wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount, wPt_NonShareAmount,
				wPt_SettleLocationGrp, wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount,wPt_NonShareSettleAmount, wPt_IsWynnShare
			FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
		)
		insert into #sResult 
			(wAgentCodeIn, wTranType, wRpt_ItemCode,										 
			wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
			wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD,
			wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY,
			wRpt_Korea_KRW, wRpt_Korea_CNY, 
			wRpt_Viet_HKD, wRpt_Viet_CNY, 
			wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD, 
			wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount, wPt_NonShareAmount,
			wPt_SettleLocationGrp, wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount, wPt_NonShareSettleAmount, wPt_IsWynnShare)	
		Select  
			wAgentCodeIn, wTranType, wItemCode,										 
			wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY,wRpt_Macau_NonShare_HKD,	wRpt_Macau_NonShare_CNY,
			wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD,		
			wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY,
			wRpt_Korea_KRW, wRpt_Korea_CNY, 
			wRpt_Viet_HKD, wRpt_Viet_CNY, 
			wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD, 
			wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount, wPt_NonShareAmount,
			wPt_SettleLocationGrp, wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount, wPt_NonShareSettleAmount, c.wPt_IsWynnShare
		from 
			cteAllSettleTranInstantDtlSum c with (nolock)
		where
			c.wSettleTranNo=@pSettleTranNo 
			AND (c.wTranType ='RPT' 
				OR (c.wTranType = 'PT' 
					AND c.wItemCode 
					IN (
					'ExpRemainDedByComm',
					'BFExpDeductByDrink',
					'BFExpDeductByExp',
					'ExpDeductByDrink',
					'ExpDedByBFShareDrink',
					'ExpDedByCurDrink',
					'CardBFExpByFree',
					'CardBFExpByBFDrink',
					'CardExpDeductByFree',
					'CardExpDedByBFDrink',
					'CardExpDedByCurDrink'
					)))
		
		update s set 
			s.wAgentCode=h.wAgentCode,
			s.wAgentCName=h.wAgentCName,
			s.wCurDateTime=h.wCurDateTime,
			s.wCageCName = mc.wCName
		from 
			#sResult s
		inner join 
			(Select Top 1 * from #sResult where wTranType ='H') h  on h.wAgentCodeIn=s.wAgentCodeIn and h.wTranType ='H'
		LEFT JOIN 
			dbo.mCage mc ON mc.wCompNo = s.wCompNo AND mc.wCageCodeIn = s.wCageCodeIn
		where 
			(s.wTranType in ('RPT', 'RPD','PT'))

		
	END
	
	update s set 
			s.wCageCName = mc.wCName
	from 
		#sResult s	
	LEFT JOIN 
		dbo.mCage mc ON mc.wCompNo = s.wCompNo AND mc.wCageCodeIn = s.wCageCodeIn	
	
	-- Return Final Records
	Select		wYearMth, wCompCName, wAgentCode, wAgentCName,  
				wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn,  wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink, 
				wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_Comm, wMI_Drink, wBFDrink, 
				wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty,wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
				wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod, 
				wExpRemain, wCommission, wCommissionCutoff, wTranType, wCommRate, wDrinkRate, 
				wRtnStatus, wRtnSettleTran, wDrinkGrp,  wSettleLevel,
				wCurDateTime, wDeductExpOpt, wLastCompShiftYearMth, 
				wTableType,	wCurrCodeLocal, wGlobalPoint_InHKD, 
				wGlobalPoint_InForeignCurr, wLocationGrp,
				wCommissionHKD, wCommissionCutoffHKD,
				wFxRateCurrToHKD, wFxRateDivideCurrToHKD,  
				wRollDtl_Display, wCommDtl_Display,
				wRpt_ItemCode,
				wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
				wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD,
				wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY,
				wRpt_Korea_KRW, wRpt_Korea_CNY, wCurrRateLst_Display, 
				wRpt_Viet_HKD, wRpt_Viet_CNY, 
				wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD, 
				wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount, wPt_NonShareAmount,
				wPt_SettleLocationGrp, wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount, wPt_NonShareSettleAmount, wPt_IsWynnShare
	From #sResult 
	Order by wTranType, wAgentCode, wDrinkGrp, wSortSeq
	
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList

		
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	
	if OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult

	IF OBJECT_ID('tempdb..#sAllSettleTranInstantDtlSum') IS NOT NULL
		DROP TABLE #sAllSettleTranInstantDtlSum;
	return 

END
SET ANSI_NULLS ON

GO
