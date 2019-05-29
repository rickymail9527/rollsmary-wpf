SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqCheckMthEndCommBal] (
	/*	
		月結前調整報表
		exec dbo.spqCheckMthEndCommBal 0, '201404', 'N', 'N', '', '', 'mac01','Y','N'
		exec dbo.spqCheckMthEndCommBal 0, '201504', 'Y', 'Y', 
			'星|HKD|HKD||110;葡|HKD|HKD||115;威|HKD|HKD||110;濠30|HKD|HKD||110;M|HKD|HKD||110;M33|HKD|HKD||110;銀|HKD|HKD||110;銀2|HKD|HKD||110;蘭|HKD|HKD||115;季|HKD|HKD||110;凱2|HKD|HKD||125;凱1|HKD|HKD||125;金|HKD|HKD||110;沙|HKD|HKD||124;鉅|HKD|HKD||100;永1|HKD|HKD||100;永2|HKD|HKD||100;永3|HKD|HKD||100'
			,'', 'mac01','Y','Y'
		--- Other Line
		exec dbo.spqCheckMthEndCommBal 0, '201404', 'Y', 'Y', 
			'星|110;葡|115;威|110;濠|110;濠30|110;M|110;M33|110;銀|110;蘭|115;季|110;凱2|120;凱1|120;金|110;鉅|100;永1|100;永2|100;永3|100'
			,'Q', 'mac01','Y','N'
	*/
	@pCompNo INT,
	@pYearMth varchar(6),
	@pShowDiffRateList VARCHAR(1), -- Show Comm Rate different with default setting
	@pShowDiffCommProblemList VARCHAR(1), -- Show 差額有問題之戶口 (sometime may be roundup problem, show all list)
	@pRateCheckList NVARCHAR(max), -- '星|124;葡|115' [ShortName|Comm Rate] 
	@pLineGrp NVARCHAR(10) = '',
	@pLocationGrp varchar(15) = '',
	@pIsTryRun VARCHAR(1) = 'N',
	@pIsShowResultInOneGrid VARCHAR(1) = 'Y'
	)
AS
BEGIN
	SET NOCOUNT ON

	/* For edmx
	declare @sDiffCommList table (
		wRid INT identity(1, 1) PRIMARY KEY,
		wReportType VARCHAR(30),
		---- For RATE & COMM DIFF
		---- Show 差額有問題之戶口 (Having Rolling but Commission Rate is zero) 
		---- Show Different commission Setting Use of Rolling Existed at this Period
		wCompCName nvarchar(30),	
		wCName NVARCHAR(30),
		wAgentCode_Old NVARCHAR(20),
		wAgentCode NVARCHAR(20),
		wCompNo INT,
		wCageCodeIn varchar(14),
		wAgentCodeIn varchar(14),
		wRollTypeCode VARCHAR(10),
		wRollTypeDesc NVARCHAR(10),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurr varchar(3),
		wRolling NUMERIC(22, 4) DEFAULT 0,

		-- Comm
		wCommRate NUMERIC(18, 4) DEFAULT 0,
		wDefCommRate NUMERIC(18, 4) DEFAULT 0,
		wComm NUMERIC(18, 4) DEFAULT 0,
		wDefComm NUMERIC(18, 4) DEFAULT 0,
		wCommDiff NUMERIC(18, 4) DEFAULT 0,

		-- Drink
		wDrinkRate NUMERIC(18, 4) DEFAULT 0,
		wDefDrinkRate NUMERIC(18, 4) DEFAULT 0,
		wDrink NUMERIC(18, 4) DEFAULT 0,
		wDefDrink NUMERIC(18, 4) DEFAULT 0,
		wDrinkDiff NUMERIC(18, 4) DEFAULT 0,

		-- Rewards
		wRewardsRate NUMERIC(18, 4) DEFAULT 0,
		wDefRewardsRate NUMERIC(18, 4) DEFAULT 0,
		wRewards NUMERIC(18, 4) DEFAULT 0,
		wDefRewards NUMERIC(18, 4) DEFAULT 0,
		wRewardsDiff NUMERIC(18, 4) DEFAULT 0,

		---- For COMP SUMMARY
		---- Compare Month End Commission with Default Commission 
		wCS_CompNo INT,
		wCS_CageCodeIn VARCHAR(14),
		wCS_CompCName NVARCHAR(30),
		WCS_CName NVARCHAR(30),
		wCS_TotRoll NUMERIC(22, 4) DEFAULT 0,

		-- Comm
		wCS_TotComm NUMERIC(18, 4) DEFAULT 0,
		wCS_CommExDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_DiffRateComm NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefComm NUMERIC(18, 4) DEFAULT 0,
		wCS_CommDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateC NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateS NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateI NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateCI NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateMI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommC NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommS NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommCI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommMI NUMERIC(18, 4) DEFAULT 0,
		wCS_C_Comm NUMERIC(18, 4) DEFAULT 0,
		wCS_S_Comm NUMERIC(18, 4) DEFAULT 0,
		wCS_I_Comm NUMERIC(18, 4) DEFAULT 0,
		wCS_CI_Comm NUMERIC(18, 4) DEFAULT 0,
		wCS_MI_Comm NUMERIC(18, 4) DEFAULT 0,

		-- drink
		wCS_TotDrink NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkExDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_DiffRateDrink NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefDrink NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkRateC NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkRateS NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkRateI NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkRateCI NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkRateMI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefDrinkC NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefDrinkS NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefDrinkI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefDrinkCI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefDrinkMI NUMERIC(18, 4) DEFAULT 0,
		wCS_C_Drink NUMERIC(18, 4) DEFAULT 0,
		wCS_S_Drink NUMERIC(18, 4) DEFAULT 0,
		wCS_I_Drink NUMERIC(18, 4) DEFAULT 0,
		wCS_CI_Drink NUMERIC(18, 4) DEFAULT 0,
		wCS_MI_Drink NUMERIC(18, 4) DEFAULT 0,

		-- Rewards
		wCS_TotRewards NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsExDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_DiffRateRewards NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefRewards NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsRateC NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsRateS NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsRateI NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsRateCI NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsRateMI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefRewardsC NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefRewardsS NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefRewardsI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefRewardsCI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefRewardsMI NUMERIC(18, 4) DEFAULT 0,
		wCS_C_Rewards NUMERIC(18, 4) DEFAULT 0,
		wCS_S_Rewards NUMERIC(18, 4) DEFAULT 0,
		wCS_I_Rewards NUMERIC(18, 4) DEFAULT 0,
		wCS_CI_Rewards NUMERIC(18, 4) DEFAULT 0,
		wCS_MI_Rewards NUMERIC(18, 4) DEFAULT 0,


		wShowType VARCHAR(3),
		wCustType Char(1),
		wPlayTypeName NVARCHAR(50)
    );
	Select * from @sDiffCommList;return;
	--*/
	CREATE TABLE #sCurrList (
		wCurr varchar(3),
		wCName NVARCHAR(20),
		wEName NVARCHAR(20),
		wFxRate NUMERIC(12, 6) DEFAULT 0,
		wFxRateDivide NUMERIC(12, 6) DEFAULT 0,
		wToCurr VARCHAR(3)
		);

	CREATE TABLE #sDiffCommList (
		wRid INT identity(1, 1) PRIMARY KEY,
		wReportType VARCHAR(30),
		---- For RATE & COMM DIFF
		---- Show 差額有問題之戶口 (Having Rolling but Commission Rate is zero) 
		---- Show Different commission Setting Use of Rolling Existed at this Period
		wCompCName nvarchar(30),	
		wCName NVARCHAR(30),
		wAgentCode_Old NVARCHAR(20),
		wAgentCode NVARCHAR(20),
		wCompNo INT,
		wCageCodeIn varchar(14),
		wAgentCodeIn varchar(14),
		wRollTypeCode VARCHAR(10),
		wRollTypeDesc NVARCHAR(10),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurr varchar(3),
		wRolling NUMERIC(22, 4) DEFAULT 0,
		
		-- Comm
		wCommRate NUMERIC(18, 4) DEFAULT 0,
		wDefCommRate NUMERIC(18, 4) DEFAULT 0,
		wComm NUMERIC(18, 4) DEFAULT 0,
		wDefComm NUMERIC(18, 4) DEFAULT 0,
		wCommDiff NUMERIC(18, 4) DEFAULT 0,

		-- Drink
		wDrinkRate NUMERIC(18, 4) DEFAULT 0,
		wDefDrinkRate NUMERIC(18, 4) DEFAULT 0,
		wDrink NUMERIC(18, 4) DEFAULT 0,
		wDefDrink NUMERIC(18, 4) DEFAULT 0,
		wDrinkDiff NUMERIC(18, 4) DEFAULT 0,

		-- Rewards
		wRewardsRate NUMERIC(18, 4) DEFAULT 0,
		wDefRewardsRate NUMERIC(18, 4) DEFAULT 0,
		wRewards NUMERIC(18, 4) DEFAULT 0,
		wDefRewards NUMERIC(18, 4) DEFAULT 0,
		wRewardsDiff NUMERIC(18, 4) DEFAULT 0,

		---- For COMP SUMMARY
		---- Compare Month End Commission with Default Commission 
		wCS_CompNo INT,
		wCS_CageCodeIn VARCHAR(14),
		wCS_CompCName NVARCHAR(30),
		WCS_CName NVARCHAR(30),
		wCS_TotRoll NUMERIC(22, 4) DEFAULT 0,

		-- Comm
		wCS_TotComm NUMERIC(18, 4) DEFAULT 0,
		wCS_CommExDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_DiffRateComm NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefComm NUMERIC(18, 4) DEFAULT 0,
		wCS_CommDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateC NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateS NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateI NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateCI NUMERIC(18, 4) DEFAULT 0,
		wCS_CommRateMI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommC NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommS NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommCI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefCommMI NUMERIC(18, 4) DEFAULT 0,
		wCS_C_Comm NUMERIC(18, 4) DEFAULT 0,
		wCS_S_Comm NUMERIC(18, 4) DEFAULT 0,
		wCS_I_Comm NUMERIC(18, 4) DEFAULT 0,
		wCS_CI_Comm NUMERIC(18, 4) DEFAULT 0,
		wCS_MI_Comm NUMERIC(18, 4) DEFAULT 0,

		-- drink
		wCS_TotDrink NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkExDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_DiffRateDrink NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefDrink NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkRateC NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkRateS NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkRateI NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkRateCI NUMERIC(18, 4) DEFAULT 0,
		wCS_DrinkRateMI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefDrinkC NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefDrinkS NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefDrinkI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefDrinkCI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefDrinkMI NUMERIC(18, 4) DEFAULT 0,
		wCS_C_Drink NUMERIC(18, 4) DEFAULT 0,
		wCS_S_Drink NUMERIC(18, 4) DEFAULT 0,
		wCS_I_Drink NUMERIC(18, 4) DEFAULT 0,
		wCS_CI_Drink NUMERIC(18, 4) DEFAULT 0,
		wCS_MI_Drink NUMERIC(18, 4) DEFAULT 0,

		-- Rewards
		wCS_TotRewards NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsExDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_DiffRateRewards NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefRewards NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsDiff NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsRateC NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsRateS NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsRateI NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsRateCI NUMERIC(18, 4) DEFAULT 0,
		wCS_RewardsRateMI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefRewardsC NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefRewardsS NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefRewardsI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefRewardsCI NUMERIC(18, 4) DEFAULT 0,
		wCS_TotDefRewardsMI NUMERIC(18, 4) DEFAULT 0,
		wCS_C_Rewards NUMERIC(18, 4) DEFAULT 0,
		wCS_S_Rewards NUMERIC(18, 4) DEFAULT 0,
		wCS_I_Rewards NUMERIC(18, 4) DEFAULT 0,
		wCS_CI_Rewards NUMERIC(18, 4) DEFAULT 0,
		wCS_MI_Rewards NUMERIC(18, 4) DEFAULT 0,

		wShowType VARCHAR(3),
		wCustType Char(1)
	);

	CREATE TABLE #sRateCheckList (
		wItem NVARCHAR(50),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurr varchar(3),
		wCheckCommRate NUMERIC(18, 4) DEFAULT 0,
		wCheckDrinkRate NUMERIC(18, 4) DEFAULT 0,
		wCheckRewardsRate NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #sAgentRoll (
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wAgentCodeIn varchar(14),
		wRollTypeCode VARCHAR(10),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurr varchar(3),
		wRolling NUMERIC(22, 4) DEFAULT 0,
		wCommRate NUMERIC(18, 6) DEFAULT 0, -- for BPlay
		wComm NUMERIC(18, 4) DEFAULT 0, -- for BPlay
		wShowType VARCHAR(3),
		wCustType Char(1) ,
		);

	CREATE TABLE #sAgentRoll_Comp (
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wDrinkGrp INT,
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurr varchar(3),
		wShowType VARCHAR(3),
		wSortSeq INT,
		wRoll_C NUMERIC(22, 4) DEFAULT 0,
		wRoll_S NUMERIC(22, 4) DEFAULT 0,
		wRoll_I NUMERIC(22, 4) DEFAULT 0,
		wRoll_CI NUMERIC(22, 4) DEFAULT 0,
		wRoll_MI NUMERIC(22, 4) DEFAULT 0,
		wCustType Char(1),
		);

	CREATE TABLE #sDefCommRate (
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurr varchar(3),
		wRollTypeCode VARCHAR(10),
		wDefCommRate NUMERIC(18, 4) DEFAULT 0,
		wDefDrinkRate NUMERIC(18, 4) DEFAULT 0,
		wDefRewardsRate NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #sDefCommRate_Comp (
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurr varchar(3),
		wCommRateC NUMERIC(18, 4) DEFAULT 0,
		wCommRateS NUMERIC(18, 4) DEFAULT 0,
		wCommRateI NUMERIC(18, 4) DEFAULT 0,
		wCommRateCI NUMERIC(18, 4) DEFAULT 0,
		wCommRateMI NUMERIC(18, 4) DEFAULT 0,
		wDrinkRateC NUMERIC(18, 4) DEFAULT 0,
		wDrinkRateS NUMERIC(18, 4) DEFAULT 0,
		wDrinkRateI NUMERIC(18, 4) DEFAULT 0,
		wDrinkRateCI NUMERIC(18, 4) DEFAULT 0,
		wDrinkRateMI NUMERIC(18, 4) DEFAULT 0,
		wRewardsRateC NUMERIC(18, 4) DEFAULT 0,
		wRewardsRateS NUMERIC(18, 4) DEFAULT 0,
		wRewardsRateI NUMERIC(18, 4) DEFAULT 0,
		wRewardsRateCI NUMERIC(18, 4) DEFAULT 0,
		wRewardsRateMI NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #sAgentCommRate (
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wAgentCodeIn varchar(14),
		wRollTypeCode VARCHAR(10),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurr varchar(3),
		wShowType VARCHAR(3),
		wRolling NUMERIC(22, 4) DEFAULT 0,
		wCommRate NUMERIC(18, 4) DEFAULT 0,
		wDrinkRate NUMERIC(18, 4) DEFAULT 0,
		wRewardsRate NUMERIC(18, 4) DEFAULT 0,
		wComm NUMERIC(18, 4) DEFAULT 0,
		wDrink NUMERIC(18, 4) DEFAULT 0,
		wRewards NUMERIC(18, 4) DEFAULT 0,
		wCustType Char(1),
		);

	CREATE TABLE #sSettleTranDtl (
		[RowID] [bigint] PRIMARY KEY,
		[wCompNo] [int],
		[wCageCodeIn] [varchar](14),
		[wSettleTranNo] [varchar](14),
		[wYearMth] [varchar](6),
		[wDate] [date],
		[wCurDateTime] DATETIME2(7),
		[wShift] [varchar](1),
		[wSettleType] [varchar](1),
		[wSettleCompNo] [int],
		[wSettleCageCodeIn] VARCHAR(14),
		[wAgentCodeIn] [varchar](14),
		[wDnAgentCodeIn] [varchar](14),
		[wCurrCode] [varchar](3),
		[wCurrCodeLocal] [varchar](3),
		[wFxRateCurrToLocal] [numeric](12, 6),
		[wFxRateDivideCurrToLocal] [numeric](12, 6),
		[wC_Roll] [numeric](18, 4),
		[wC_CommRate] [numeric](18, 6),
		[wC_DrinkRate] [numeric](18, 6),
		[wC_Comm] [numeric](18, 4),
		[wC_Drink] [numeric](18, 4),
		[wS_Roll] [numeric](18, 4),
		[wS_CommRate] [numeric](18, 6),
		[wS_DrinkRate] [numeric](18, 6),
		[wS_Comm] [numeric](18, 4),
		[wS_Drink] [numeric](18, 4),
		[wI_Roll] [numeric](18, 4),
		[wI_CommRate] [numeric](18, 6),
		[wI_DrinkRate] [numeric](18, 6),
		[wI_Comm] [numeric](18, 4),
		[wI_Drink] [numeric](18, 4),
		[wCI_CommRate] [numeric](18, 6),
		[wCI_DrinkRate] [numeric](18, 6),
		[wCI_Roll] [numeric](18, 4),
		[wCI_Comm] [numeric](18, 4),
		[wCI_Drink] [numeric](18, 4),
		[wMI_CommRate] [numeric](18, 6),
		[wMI_DrinkRate] [numeric](18, 6),
		[wMI_Roll] [numeric](18, 4),
		[wMI_Comm] [numeric](18, 4),
		[wMI_Drink] [numeric](18, 4),
		[wBFDrink] [numeric](18, 4),
		[wBFDrinkDeduct] [numeric](18, 4),
		[wBFExp] [numeric](18, 4),
		[wBFExpDeduct] [numeric](18, 4),
		[wPenalty] [numeric](18, 4),
		[wPenaltyDeduct] [numeric](18, 4),
		[wCurTotComm] [numeric](18, 4),
		[wCurTotDrink] [numeric](18, 4),
		[wCurTotExp] [numeric](18, 4),
		[wDrinkToNextMonth] [numeric](18, 4),
		[wDrinkToCash] [numeric](18, 4),
		[wDrinkRemain] [numeric](18, 4),
		[wExpRemain] [numeric](18, 4),
		[wCommission] [numeric](18, 4),
		[wCommissionCutoff] [numeric](18, 4),
		[wTranType] [varchar](3),
		[wStatus] [varchar](2),
		[wUpdBy] [bigint],
		[wUpdDt] datetime2(7),
		[wCurTotExp_Card] [numeric](18, 4),
		[wDrinkGrp] [int],
		[wSettleLevel] [int],
		[wSettleLineGrp] [nvarchar](10),
		[wBonusType] [varchar](10),
		[wCondition] [varchar](5),
		[wCurTotDrinkRemain] [numeric](18, 4),
		[wDrinkToCashRate] [numeric](18, 4),
		[wLocationGrp] [varchar](15),
		[wCurTotExp_Org] [numeric](18, 4),
		[wCurTotExp_CardOrg] [numeric](18, 4),
		[wCurTotExpFxRate] [numeric](18, 4),
		[wGlobalPointUse_InHKD] [numeric](18, 4),
		[wGlobalPointUse_InForeignCurr] [numeric](18, 4),
		[wGlobalPointFxRateToLocal] [numeric](18, 4),
		[wFxRateCurrToHKD] [numeric](18, 4),
		[wFxRateDivideCurrToHKD] [numeric](18, 4),
		[wCommissionCutoffHKD] [numeric](18, 4),
		[wPlayType] [varchar](10),
		[wChipCode] [varchar](10),
		[wShowType] [varchar](3),
		[wCustType] [char](1),
		[wIsRewards] [varchar](1)
	)

	 Create table #sExcludeRollingCurr
    (	
		wCompNo INT,
        wCurrCode VARCHAR(3) 
    );

	CREATE TABLE #sTmpDiffCommList
	(
		wSettleCompNo					INT,
		wSettleCageCodeIn				VARCHAR(14),
		wDnAgentCodeIn					VARCHAR(14),
		wCurrCode						VARCHAR(3),
		wC_Roll							NUMERIC(18, 4),
		wI_Roll							NUMERIC(18, 4),
		wS_Roll							NUMERIC(18, 4),
		wCI_Roll						NUMERIC(18, 4),
		wMI_Roll						NUMERIC(18, 4),
		
		-- Comm
		wC_CommRate						NUMERIC(18, 4),
		wI_CommRate						NUMERIC(18, 4),
		wS_CommRate						NUMERIC(18, 4),
		wCI_CommRate					NUMERIC(18, 4),
		wMI_CommRate					NUMERIC(18, 4),
		wTotComm						NUMERIC(18, 4),
		wC_TotComm						NUMERIC(18, 4),
		wI_TotComm						NUMERIC(18, 4),
		wS_TotComm						NUMERIC(18, 4),
		wCI_TotComm						NUMERIC(18, 4),
		wMI_TotComm						NUMERIC(18, 4),
		wFxRateDivide					NUMERIC(12, 6),
		wC_CommRateDef					NUMERIC(18, 4),
		wS_CommRateDef					NUMERIC(18, 4),
		wI_CommRateDef					NUMERIC(18, 4),
		wCI_CommRateDef					NUMERIC(18, 4),
		wMI_CommRateDef					NUMERIC(18, 4),
		wC_Comm_Def						NUMERIC(18, 4),
		wI_Comm_Def						NUMERIC(18, 4),
		wS_Comm_Def						NUMERIC(18, 4),
		wCI_Comm_Def					NUMERIC(18, 4),
		wMI_Comm_Def					NUMERIC(18, 4),

		-- Drink
		wC_DrinkRate					NUMERIC(18, 4),
		wI_DrinkRate					NUMERIC(18, 4),
		wS_DrinkRate					NUMERIC(18, 4),
		wCI_DrinkRate					NUMERIC(18, 4),
		wMI_DrinkRate					NUMERIC(18, 4),
		wTotDrink						NUMERIC(18, 4),
		wC_TotDrink						NUMERIC(18, 4),
		wI_TotDrink						NUMERIC(18, 4),
		wS_TotDrink						NUMERIC(18, 4),
		wCI_TotDrink					NUMERIC(18, 4),
		wMI_TotDrink					NUMERIC(18, 4),		
		wC_DrinkRateDef					NUMERIC(18, 4),
		wS_DrinkRateDef					NUMERIC(18, 4),
		wI_DrinkRateDef					NUMERIC(18, 4),
		wCI_DrinkRateDef				NUMERIC(18, 4),
		wMI_DrinkRateDef				NUMERIC(18, 4),
		wC_Drink_Def					NUMERIC(18, 4),
		wI_Drink_Def					NUMERIC(18, 4),
		wS_Drink_Def					NUMERIC(18, 4),
		wCI_Drink_Def					NUMERIC(18, 4),
		wMI_Drink_Def					NUMERIC(18, 4),

		-- Rewards
		wC_RewardsRate					NUMERIC(18, 4),
		wI_RewardsRate					NUMERIC(18, 4),
		wS_RewardsRate					NUMERIC(18, 4),
		wCI_RewardsRate					NUMERIC(18, 4),
		wMI_RewardsRate					NUMERIC(18, 4),
		wTotRewards						NUMERIC(18, 4),
		wC_TotRewards					NUMERIC(18, 4),
		wI_TotRewards					NUMERIC(18, 4),
		wS_TotRewards					NUMERIC(18, 4),
		wCI_TotRewards					NUMERIC(18, 4),
		wMI_TotRewards					NUMERIC(18, 4),		
		wC_RewardsRateDef				NUMERIC(18, 4),
		wS_RewardsRateDef				NUMERIC(18, 4),
		wI_RewardsRateDef				NUMERIC(18, 4),
		wCI_RewardsRateDef				NUMERIC(18, 4),
		wMI_RewardsRateDef				NUMERIC(18, 4),
		wC_Rewards_Def					NUMERIC(18, 4),
		wI_Rewards_Def					NUMERIC(18, 4),
		wS_Rewards_Def					NUMERIC(18, 4),
		wCI_Rewards_Def					NUMERIC(18, 4),
		wMI_Rewards_Def					NUMERIC(18, 4),

		wPlayType						VARCHAR(15),
		wChipCode						VARCHAR(10),
		wShowType						VARCHAR(3),
		wCustType						CHAR(1)
	)

	CREATE TABLE #sTmpSettleTranDtlSum (
		wCompNo							INT,
		wCageCodeIn						VARCHAR(14),
		wCompCName						NVARCHAR(30),
		wCageCName						NVARCHAR(30),
		wDrinkGrp						INT,
		wSortSeq						INT,
		wCurrCode						VARCHAR(3),
		wShowType						VARCHAR(3),
		wCustType						CHAR(1),
		wTotComm						NUMERIC(18, 4),
		wTotDrink						NUMERIC(18, 4),
		wTotRewards						NUMERIC(18, 4),
		wC_Roll							NUMERIC(18, 4),
		wC_Comm							NUMERIC(18, 4),
		wS_Roll							NUMERIC(18, 4),
		wS_Comm							NUMERIC(18, 4),
		wI_Roll							NUMERIC(18, 4),
		wI_Comm							NUMERIC(18, 4),
		wCI_Roll						NUMERIC(18, 4),
		wCI_Comm						NUMERIC(18, 4),
		wMI_Roll						NUMERIC(18, 4),
		wMI_Comm						NUMERIC(18, 4),

		-- drink
		wC_Drink						NUMERIC(18, 4),
		wS_Drink						NUMERIC(18, 4),
		wI_Drink						NUMERIC(18, 4),
		wCI_Drink						NUMERIC(18, 4),
		wMI_Drink						NUMERIC(18, 4),

		-- Rewards
		wC_Rewards						NUMERIC(18, 4),
		wS_Rewards						NUMERIC(18, 4),
		wI_Rewards						NUMERIC(18, 4),
		wCI_Rewards						NUMERIC(18, 4),
		wMI_Rewards						NUMERIC(18, 4),

		wPlayType						VARCHAR(10),
		wChipCode						VARCHAR(10)
	)

	-----------------------------------------------------------------------------------	
	DECLARE @sYear VARCHAR(4),
		@sMonth VARCHAR(2),
		@sBase INT,
		@sDefaultMainCompNo INT

	SET @sBase = 10000;
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	SET @sYear = left(@pYearMth, 4);
	SET @sMonth = substring(@pYearMth, 5, 2);

	---- IF 卡卡灣, exclude all PHP Rolling
	IF (@pLocationGrp = 'philip02')
	BEGIN
		Insert into #sExcludeRollingCurr (wCompNo,wCurrCode)
			Select 30,'PHP'
	END

	-----------------------------------------------------------------------------------
	--- Get Check Rate List
	IF @pRateCheckList != ''
	BEGIN
		INSERT INTO #sRateCheckList (wItem)
		SELECT item
		FROM dbo.fnSplit(@pRateCheckList, ';')

		--Update #sRateCheckList Set 
		--		wCompNo = c.wCompNo,
		--		wCheckCommRate = substring(wItem, (select PATINDEX('%|%', wItem)) +1 ,10)
		--	From #sRateCheckList rc left join
		--		mCompany c on c.wShortName = substring(wItem, 1, (select PATINDEX('%|%', wItem)) - 1)
		--	Where witem is not null
		UPDATE #sRateCheckList
		SET wCompNo = c.wCompNo,
			wCageCodeIn = c.wCageCodeIn
		FROM #sRateCheckList rc
		LEFT JOIN dbo.mCage c
			ON c.wShortName = substring(wItem, 1, (
						SELECT PATINDEX('%|%', wItem)
						) - 1)
		WHERE witem IS NOT NULL

		DECLARE @sCompNo INT
		DECLARE @sCageCodeIn VARCHAR(14)
		DECLARE @sItem NVARCHAR(MAX)
		DECLARE @sPlayType varchar(10)
		DECLARE @sChipCode VARCHAR(10)
		DECLARE @sCurr VARCHAR(3)
		DECLARE @sCheckCommRate NUMERIC(18, 4)
		DECLARE @sCheckDrinkRate NUMERIC(18, 4)
		DECLARE @sCheckRewardsRate NUMERIC(18, 4)

		DECLARE LoopComp CURSOR
		FOR
		SELECT wCompNo,
			wCageCodeIn,
			wItem
		FROM #sRateCheckList

		OPEN LoopComp

		FETCH NEXT
		FROM LoopComp
		INTO @sCompNo,
			@sCageCodeIn,
			@sItem

		WHILE @@FETCH_STATUS = 0
		BEGIN
			WITH cteItem
			AS (
				SELECT ROW_NUMBER() OVER (
						ORDER BY GETDATE()
						) AS wRecNum,
					item
				FROM dbo.fnSplit(@sItem, '|')
				)
			SELECT 
				@sChipCode = [2],
				@sCurr = [3],
				@sPlayType = [4],
				@sCheckCommRate = [5],
				@sCheckDrinkRate = [6],
				@sCheckRewardsRate = [7]
			FROM (
				SELECT item,
					wRecNum
				FROM cteItem ci
				) AS SourceTable
			PIVOT(MAX(item) FOR wRecNum IN ([1], [2], [3], [4], [5], [6], [7])) AS PivotTable

			UPDATE rcl
			SET wChipCode = @sChipCode,
				wCurr = @sCurr,
				wPlayType = @sPlayType,
				wCheckCommRate = @sCheckCommRate,
				wCheckDrinkRate = @sCheckDrinkRate,
				rcl.wCheckRewardsRate = @sCheckRewardsRate
			FROM #sRateCheckList rcl
			WHERE wCompNo = @sCompNo
				AND wItem = @sItem

			FETCH NEXT
			FROM LoopComp
			INTO @sCompNo,
				@sCageCodeIn,
				@sItem
		END

		CLOSE LoopComp;

		DEALLOCATE LoopComp;
	END

	UPDATE fn SET 
	wPlayType = '',
	wChipCode = '',
	wCurr = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurr ELSE '' END
	FROM #sRateCheckList fn INNER JOIN dbo.mCompany mc ON fn.wCompNo = mc.wCompNo
	WHERE wLocationGrp NOT IN ('philip01','philip02','viet01','camb01')
 --select * from #sRateCheckList;return;
	-----------------------------------------------------------------------------------	
	--- Get Currency FxRate (default Setting & Period Setting)
	DECLARE @sDefaultCurr VARCHAR(3)

	SET @sDefaultCurr = isnull((
				SELECT TOP 1 wCurrCode
				FROM mCompany
				WHERE wCompNo = @sDefaultMainCompNo
				), '')

	INSERT INTO #sCurrList
	EXEC dbo.spqGetCurrList '',
		@sDefaultCurr,
		@pYearMth,
		''

	-----------------------------------------------------------------------------------
	-- Find Agent Rolling (A數)
	INSERT INTO #sAgentRoll 
	(
		wCompNo, 
		wCageCodeIn,
		wAgentCodeIn, 
		wRollTypeCode,
		wPlayType,
		wChipCode,
		wCurr,
		wRolling,
		wCommRate,
		wComm,
		wShowType,
		wCustType
	)
	SELECT 
		t.wCompNo,
		rd.wCageCodeIn,
		t.wAgentCodeIn,
		rr.wRollTypeCode,
		t.wPlayType,
		t.wChipCode,
		t.wCurrCode,
		SUM(rr.wRollRatio * isnull(rd.wFxRateChip, 1)) AS wRolling,
		NULL AS wCommRate,
		NULL AS wComm,
		isnull(t.wShowType, '') AS wShowType,
		ISNULL(t.wCustType,'N') AS wCustType
	FROM eRollTranDtl rd
	INNER JOIN eRollTran t
		ON t.wTranNo = rd.wTranNo
	INNER JOIN eRollTranDtlRatio rr
		ON rr.wReferRID = rd.RowID
	INNER JOIN mAgent m
		ON m.wAgentCodeIn = t.wAgentCodeIn
	INNER JOIN mCompany c
		ON c.wCompNo = t.wCompNo
			AND ( c.wLocationGrp = @pLocationGrp or (@pLocationGrp = 'philip02'  and (c.wLocationGrp = 'philip02' or c.wLocationGrp = 'philip01')))
	LEFT JOIN #sExcludeRollingCurr er 
		ON t.wCompNo = er.wCompNo AND er.wCurrCode = t.wCurrCode
	WHERE 
		rd.wYear + rd.wMonth = @pYearMth
		AND (
			(
				@pLineGrp = ''
				AND isnull(m.wLineGrp, '') NOT IN (
					SELECT wLineGrp
					FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
					WHERE wLineGrp != ''
					)
				AND isnull(m.wViewGrp, '') NOT IN (
					SELECT wLineGrp
					FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
					WHERE wLineGrp != ''
					)
				)
			OR (
				@pLineGrp != ''
				AND (
					m.wLineGrp = @pLineGrp
					OR m.wViewGrp = @pLineGrp
					)
				)
			)
		AND (
			@pCompNo = 0
			OR t.wCompNo = @pCompNo)		
		AND er.wCompNo IS NULL
		AND ISNULL(t.wShowType, '') IN ('', 'E')
	GROUP BY t.wCompNo,
		rd.wCageCodeIn,
		t.wAgentCodeIn,
		rr.wRollTypeCode,
		t.wPlayType,
		t.wChipCode,
		t.wCurrCode,
		isnull(t.wShowType, ''),
		ISNULL(t.wCustType,'N')
	HAVING SUM(rr.wRollRatio) <> 0;

	
	-- Rolling base on CompNo
	INSERT INTO #sAgentRoll_Comp 
	(
		wCompNo,
		wCageCodeIn,
		wDrinkGrp,
		wPlayType,
		wChipCode,
		wCurr,
		wShowType,
		wSortSeq,
		wRoll_C,
		wRoll_S,
		wRoll_I,
		wRoll_CI,
		wRoll_MI,
		wCustType
	)
	SELECT 
		s1.wCompNo,
		s1.wCageCodeIn,
		c.wDrinkGrp,
		s1.wPlayType,
		s1.wChipCode,
		s1.wCurr,
		s1.wShowType,
		c.wSortSeq,
		max(isnull([C], 0)) AS wRoll_C,
		max(isnull([S], 0)) AS wRoll_S,
		max(isnull([I], 0)) AS wRoll_I,
		max(isnull([CI], 0)) AS wRoll_CI,
		max(isnull([MI], 0)) AS wRoll_MI,
		s1.wCustType
	FROM (
		SELECT rr.wCompNo,
			rr.wCageCodeIn,
			rr.wCurr,
			rr.wShowType,
			rr.wRollTypeCode,
			rr.wPlayType,
			rr.wChipCode,
			rr.wCustType,
			SUM(rr.wRolling) AS wRolling
		FROM #sAgentRoll rr
		GROUP BY rr.wCompNo,
			rr.wCageCodeIn,
			rr.wCurr,
			rr.wShowType,
			rr.wRollTypeCode,
			rr.wPlayType,
			rr.wChipCode,
			rr.wCustType
		) AS p
	pivot(max(wRolling) FOR wRollTypeCode IN ([C], [S], [I], [CI], [MI])) AS s1
	LEFT JOIN mCompany c
		ON c.wCompNo = s1.wCompNo
	GROUP BY s1.wCompNo,
		s1.wCageCodeIn,
		c.wDrinkGrp,
		s1.wCurr,
		s1.wShowType,
		c.wSortSeq,
		s1.wPlayType,
		s1.wChipCode,
		s1.wCustType

	-----------------------------------------------------------------------------------
	-- Find Default Commission Rate
	INSERT INTO #sDefCommRate 
	(
		wCompNo,
		wCageCodeIn,
		wPlayType,
		wChipCode,
		wCurr,
		wRollTypeCode,
		wDefCommRate,
		wDefDrinkRate,
		wDefRewardsRate
	)
	SELECT 
		wCompNo,
		wCageCodeIn,
		wPlayType ,
		wChipCode ,
		wCurrCode ,
		wRollTypeCode,
		(wCompCommRate + wCommRate01 + wCommRate02 + wCommRate03 + wCommRate04 + wCommRate05 + wCommRate06 + wCommRate07 + wCommRate08 + wCommRate09 + wCommRate10 + wIntroCommRate01 + wIntroCommRate02) AS wDefCommRate,
		(wCompDrinkRate + wDrinkRate01 + wDrinkRate02 + wDrinkRate03 + wDrinkRate04 + wDrinkRate05 + wDrinkRate06 + wDrinkRate07 + wDrinkRate08 + wDrinkRate09 + wDrinkRate10 + wIntroDrinkRate01 + wIntroDrinkRate02) AS wDefDrinkRate,
		wRewardsCommRate01 AS wDefRewardsRate
	FROM eSettleItemSet s
	WHERE s.wType = 'D'
		AND s.wLineGrp = @pLineGrp
		AND (
			s.wEffectYearMth <= @pYearMth
			AND (
				s.wExpireYearMth = ''
				OR s.wExpireYearMth >= @pYearMth
				)
			)
		AND (
			@pCompNo = 0
			OR s.wCompNo = @pCompNo
			);

	-- Replace default commission rate with CheckList

	UPDATE fn SET 
	wPlayType = '',
	wChipCode = '',
	wCurr = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurr ELSE '' END
	FROM #sDefCommRate fn INNER JOIN dbo.mCompany mc ON fn.wCompNo = mc.wCompNo
	WHERE wLocationGrp NOT IN ('philip01','philip02','viet01','camb01')

	UPDATE dc
	SET 
		wDefCommRate = rc.wCheckCommRate,
		dc.wDefDrinkRate = rc.wCheckDrinkRate,
		dc.wDefRewardsRate = rc.wCheckRewardsRate
	FROM #sDefCommRate dc
	INNER JOIN #sRateCheckList rc
		ON rc.wCompNo = dc.wCompNo
		AND rc.wCageCodeIn = dc.wCageCodeIn		
		AND ( dc.wPlayType = rc.wPlayType)
		AND (dc.wChipCode = rc.wChipCode ) 
		AND ( dc.wCurr = rc.wCurr)

	-- Default Commission base on Company
	INSERT INTO #sDefCommRate_Comp 
	(
		wCompNo,
		wCageCodeIn,
		wPlayType,
		wChipCode, 
		wCurr, 
		wCommRateC, 
		wCommRateS, 
		wCommRateI, 
		wCommRateCI, 
		wCommRateMI, 
		wDrinkRateC, 
		wDrinkRateS, 
		wDrinkRateI, 
		wDrinkRateCI, 
		wDrinkRateMI,
		wRewardsRateC,
		wRewardsRateS,
		wRewardsRateI,
		wRewardsRateCI,
		wRewardsRateMI
	)
	SELECT 
		wCompNo,
		wCageCodeIn,
		wPlayType,
		wChipCode,
		wCurr,
		max(isnull([C], 0)) AS wCommRateC,
		max(isnull([S], 0)) AS wCommRateS,
		max(isnull([I], 0)) AS wCommRateI,
		max(isnull([CI], 0)) AS wCommRateCI,
		max(isnull([MI], 0)) AS wCommRateMI,
		max(isnull([C_D], 0)) AS wDrinkRateC,
		max(isnull([S_D], 0)) AS wDrinkRateS,
		max(isnull([I_D], 0)) AS wDrinkRateI,
		max(isnull([CI_D], 0)) AS wDrinkRateCI,
		max(isnull([MI_D], 0)) AS wDrinkRateMI,
		max(isnull([C_R], 0)) AS wRewardsRateC,
		max(isnull([S_R], 0)) AS wRewardsRateS,
		max(isnull([I_R], 0)) AS wRewardsRateI,
		max(isnull([CI_R], 0)) AS wRewardsRateCI,
		max(isnull([MI_R], 0)) AS wRewardsRateMI
	FROM (
		SELECT wCompNo,
			wCageCodeIn,
			wPlayType,
			wChipCode,
			wCurr,
			wRollTypeCode,
			(wRollTypeCode + '_D') AS wRollTypeCode_D,
			(wRollTypeCode + '_R') AS wRollTypeCode_R,
			wDefCommRate AS wCommRate,
			wDefDrinkRate AS wDrinkRate,
			wDefRewardsRate AS wRewardsRate
		FROM #sDefCommRate
		) AS p
	pivot(max(wCommRate) FOR wRollTypeCode IN ([C], [S], [I], [CI], [MI])) AS s1
	pivot(max(wDrinkRate) FOR wRollTypeCode_D IN ([C_D], [S_D], [I_D], [CI_D], [MI_D])) AS s2
	pivot(max(wRewardsRate) FOR wRollTypeCode_R IN ([C_R], [S_R], [I_R], [CI_R], [MI_R])) AS s3
	GROUP BY wCompNo,wCageCodeIn,wPlayType,wChipCode,wCurr

	UPDATE fn SET 
	wPlayType = '',
	wChipCode = '',
	wCurr = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurr ELSE '' END
	FROM #sDefCommRate_Comp fn INNER JOIN dbo.mCompany mc ON fn.wCompNo = mc.wCompNo
	WHERE wLocationGrp NOT IN ('philip01','philip02','viet01','camb01')
	-----------------------------------------------------------------------------------
	-- Agent Commission Rate List
	INSERT INTO #sAgentCommRate
	(
		wCompNo,
		wCageCodeIn,
		wAgentCodeIn,
		wRollTypeCode,
		wPlayType,
		wChipCode,
		wCurr,
		wShowType,
		wRolling,
		wCommRate,
		wDrinkRate,
		wRewardsRate,
		wComm,
		wDrink,
		wRewards,
		wCustType
	)
	SELECT r.wCompNo,
		r.wCageCodeIn,
		r.wAgentCodeIn,
		r.wRollTypeCode,
		r.wPlayType,
		r.wChipCode,		
		r.wCurr,
		r.wShowType,
		r.wRolling,
		(CASE WHEN r.wShowType in ('', 'E') THEN isnull((wCompCommRate + wCommRate01 + wCommRate02 + wCommRate03 + wCommRate04 + wCommRate05 + wCommRate06 + wCommRate07 + wCommRate08 + wCommRate09 + wCommRate10 + wIntroCommRate01 + wIntroCommRate02), 0) ELSE r.wCommRate END) AS wCommRate,
		(CASE WHEN r.wShowType in ('', 'E') THEN isnull((wCompDrinkRate + wDrinkRate01 + wDrinkRate02 + wDrinkRate03 + wDrinkRate04 + wDrinkRate05 + wDrinkRate06 + wDrinkRate07 + wDrinkRate08 + wDrinkRate09 + wDrinkRate10 + wIntroDrinkRate01 + wIntroDrinkRate02), 0) ELSE 0 END) AS wDrinkRate,
		(CASE WHEN r.wShowType in ('', 'E') THEN isnull(wRewardsCommRate01, 0) ELSE 0 END) AS wRewardsRate,
		(CASE WHEN r.wShowType in ('', 'E') THEN r.wRolling * (isnull((wCompCommRate + wCommRate01 + wCommRate02 + wCommRate03 + wCommRate04 + wCommRate05 + wCommRate06 + wCommRate07 + wCommRate08 + wCommRate09 + wCommRate10 + wIntroCommRate01 + wIntroCommRate02), 0) / @sBase) ELSE r.wComm END) AS wComm,
		(CASE WHEN r.wShowType in ('', 'E') THEN r.wRolling * (isnull((wCompDrinkRate + wDrinkRate01 + wDrinkRate02 + wDrinkRate03 + wDrinkRate04 + wDrinkRate05 + wDrinkRate06 + wDrinkRate07 + wDrinkRate08 + wDrinkRate09 + wDrinkRate10 + wIntroDrinkRate01 + wIntroDrinkRate02), 0) / @sBase) ELSE r.wComm END) AS wDrink,
		(CASE WHEN r.wShowType in ('', 'E') THEN r.wRolling * (isnull(wRewardsCommRate01, 0) / @sBase) ELSE 0 END) AS wDrink,
		r.wCustType
	FROM #sAgentRoll r
	LEFT JOIN eSettleItemSet s
		ON r.wCompNo = s.wCompNo
			AND r.wCageCodeIn = s.wCageCodeIn
			AND r.wAgentCodeIn = s.wAgentCodeIn
			AND r.wRollTypeCode = s.wRollTypeCode
			AND s.wType != 'D'
			AND (
				s.wEffectYearMth <= @pYearMth
				AND (
					s.wExpireYearMth = ''
					OR s.wExpireYearMth >= @pYearMth
					)
				)
			AND
			((SELECT Count(*) FROM dbo.fnGetManilaLocationGrp() fgmlg WHERE fgmlg.wLocationGrp = @pLocationGrp ) = 0
		
			OR 
				(ISNULL(r.wChipCode,'') = ISNULL(s.wChipCode,'') AND ISNULL(r.wCurr,'') = ISNULL(s.wCurrCode,'') And ISNULL(r.wPlayType,'') = ISNULL(s.wPlayType,''))
			)
			AND (@pLocationGrp != 'mac01' OR ISNULL(r.wCurr,'') = ISNULL(s.wCurrCode,''))
			AND (@pLocationGrp != 'viet01' OR ISNULL(r.wChipCode,'') = ISNULL(s.wChipCode,''))			
			AND s.wStatus = 'C'

	UPDATE fn SET 
	wPlayType = '',
	wChipCode = '',
	wCurr = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurr ELSE '' END
	FROM #sAgentCommRate fn INNER JOIN dbo.mCompany mc ON fn.wCompNo = mc.wCompNo
	WHERE wLocationGrp NOT IN ('philip01','philip02','viet01','camb01')
	--select * from #sAgentRoll ac where ac.wCompNo=@pCompNo And ac.wAgentCodeIn='5000015988';
	--select * from eSettleItemSet s where s.wCompNo=@pCompNo And s.wAgentCodeIn='5000015988' 
	--	And s.wType!='D' And s.wLineGrp='' And (s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)) And s.wStatus='C'
	--select * from #sAgentCommRate ac where ac.wCompNo=@pCompNo And ac.wAgentCodeIn='5000015988';
	-----------------------------------------------------------------------------------
	IF (@pIsTryRun = 'Y')
	BEGIN
		INSERT INTO #sSettleTranDtl
		SELECT RowID,
			wCompNo,
			wCageCodeIn,
			wSettleTranNo,
			wYearMth,
			wDate,
			wCurDateTime,
			wShift,
			wSettleType,
			wSettleCompNo,
			wSettleCageCodeIn,
			wAgentCodeIn,
			wDnAgentCodeIn,
			wCurrCode,
			wCurrCodeLocal,
			wFxRateCurrToLocal,
			wFxRateDivideCurrToLocal,
			wC_RollOrg,
			wC_CommRate,
			wC_DrinkRate,
			wC_Comm,
			wC_Drink,
			wS_RollOrg,
			wS_CommRate,
			wS_DrinkRate,
			wS_Comm,
			wS_Drink,
			wI_RollOrg,
			wI_CommRate,
			wI_DrinkRate,
			wI_Comm,
			wI_Drink,
			wCI_CommRate,
			wCI_DrinkRate,
			wCI_RollOrg,
			wCI_Comm,
			wCI_Drink,
			ISNULL(wMI_CommRate, 0),
			ISNULL(wMI_DrinkRate, 0),
			ISNULL(wMI_RollOrg, 0),
			ISNULL(wMI_Comm, 0),
			ISNULL(wMI_Drink, 0),
			wBFDrink,
			wBFDrinkDeduct,
			wBFExp,
			wBFExpDeduct,
			wPenalty,
			wPenaltyDeduct,
			wCurTotComm,
			wCurTotDrink,
			wCurTotExp,
			wDrinkToNextMonth,
			wDrinkToCash,
			wDrinkRemain,
			wExpRemain,
			wCommission,
			wCommissionCutoff,
			wTranType,
			wStatus,
			wUpdBy,
			wUpdDt,
			wCurTotExp_Card,
			wDrinkGrp,
			wSettleLevel,
			wSettleLineGrp,
			wBonusType,
			wCondition,
			wCurTotDrinkRemain,
			wDrinkToCashRate,
			wLocationGrp,
			wCurTotExp_Org,
			wCurTotExp_CardOrg,
			wCurTotExpFxRate,
			wGlobalPointUse_InHKD,
			wGlobalPointUse_InForeignCurr,
			wGlobalPointFxRateToLocal,
			ISNULL(wFxRateCurrToHKD, 0),
			ISNULL(wFxRateDivideCurrToHKD, 0),
			ISNULL(wCommissionCutoffHKD, 0),
			wPlayType,
			wChipCode,
			wShowType,
			wCustType,
			wIsRewards
		FROM eSettleTranDtl_TryRun
		WHERE wYearMth = @pYearMth
			AND wLocationGrp = @pLocationGrp
			AND 
				(
					(wShowType = 'BX'
					AND (wC_CommRate > 0
					OR wI_CommRate > 0
					OR wS_CommRate > 0
					OR wCI_CommRate > 0
					OR wMI_CommRate > 0))
				OR wShowType != 'BX')
	END
	ELSE
	BEGIN
		INSERT INTO #sSettleTranDtl
		SELECT RowID,
			wCompNo,
			wCageCodeIn,
			wSettleTranNo,
			wYearMth,
			wDate,
			wCurDateTime,
			wShift,
			wSettleType,
			wSettleCompNo,
			wSettleCageCodeIn,
			wAgentCodeIn,
			wDnAgentCodeIn,
			wCurrCode,
			wCurrCodeLocal,
			wFxRateCurrToLocal,
			wFxRateDivideCurrToLocal,
			wC_RollOrg,
			wC_CommRate,
			wC_DrinkRate,
			wC_Comm,
			wC_Drink,
			wS_RollOrg,
			wS_CommRate,
			wS_DrinkRate,
			wS_Comm,
			wS_Drink,
			wI_RollOrg,
			wI_CommRate,
			wI_DrinkRate,
			wI_Comm,
			wI_Drink,
			wCI_CommRate,
			wCI_DrinkRate,
			wCI_RollOrg,
			wCI_Comm,
			wCI_Drink,
			ISNULL(wMI_CommRate, 0),
			ISNULL(wMI_DrinkRate, 0),
			ISNULL(wMI_RollOrg, 0),
			ISNULL(wMI_Comm, 0),
			ISNULL(wMI_Drink, 0),
			wBFDrink,
			wBFDrinkDeduct,
			wBFExp,
			wBFExpDeduct,
			wPenalty,
			wPenaltyDeduct,
			wCurTotComm,
			wCurTotDrink,
			wCurTotExp,
			wDrinkToNextMonth,
			wDrinkToCash,
			wDrinkRemain,
			wExpRemain,
			wCommission,
			wCommissionCutoff,
			wTranType,
			wStatus,
			wUpdBy,
			wUpdDt,
			wCurTotExp_Card,
			wDrinkGrp,
			wSettleLevel,
			wSettleLineGrp,
			wBonusType,
			wCondition,
			wCurTotDrinkRemain,
			wDrinkToCashRate,
			wLocationGrp,
			wCurTotExp_Org,
			wCurTotExp_CardOrg,
			wCurTotExpFxRate,
			wGlobalPointUse_InHKD,
			wGlobalPointUse_InForeignCurr,
			wGlobalPointFxRateToLocal,
			ISNULL(wFxRateCurrToHKD, 0),
			ISNULL(wFxRateDivideCurrToHKD, 0),
			ISNULL(wCommissionCutoffHKD, 0),
			wPlayType,
			wChipCode,
			wShowType,
			wCustType,
			wIsRewards
		FROM eSettleTranDtl
		WHERE wYearMth = @pYearMth
			AND wLocationGrp = @pLocationGrp
			AND 
				(
					(wShowType = 'BX'
					AND (wC_CommRate > 0
					OR wI_CommRate > 0
					OR wS_CommRate > 0
					OR wCI_CommRate > 0
					OR wMI_CommRate > 0))
				OR wShowType != 'BX')
	END

	-----------------------------------------------------------------------------------
	/**********************************************************************************/
	-- Show Different commission Setting Use of Rolling Existed at this Period	
	-- if Commission Different, may be the eIOUBonus - Status = 'P'
	INSERT INTO #sDiffCommList (
		wReportType,
		wCompCName,
		wCName,
		wAgentCode_Old,
		wAgentCode,
		wCompNo,
		wCageCodeIn,
		wAgentCodeIn,
		wRollTypeCode,
		wRollTypeDesc,
		wPlayType,
		wChipCode,
		wCurr,
		wRolling,

		-- Comm
		wCommRate,
		wDefCommRate,
		wComm,
		wDefComm,
		wCommDiff,

		-- Drink
		wDrinkRate,
		wDefDrinkRate,
		wDrink,
		wDefDrink,
		wDrinkDiff,

		-- Rewards
		wRewardsRate,
		wDefRewardsRate,
		wRewards,
		wDefRewards,
		wRewardsDiff,

		wShowType,
		wCustType
		)
	SELECT 'rRate_DiffList' AS wReportType,
		c.wCName AS wCompCName,
		mc.wCName,
		(CASE WHEN isnull(wAgentCode_Old, '') = '' THEN wAgentCode ELSE wAgentCode_Old END),
		m.wAgentCode,
		ac.wCompNo,
		ac.wCageCodeIn,
		ac.wAgentCodeIn,
		ac.wRollTypeCode,
		(CASE WHEN ac.wRollTypeCode = 'C' THEN N'現金' 
			  WHEN ac.wRollTypeCode = 'I' THEN 'IOU' 
			  WHEN ac.wRollTypeCode = 'S' THEN N'股本' 
			  WHEN ac.wRollTypeCode = 'CI' THEN N'公U' 
			  WHEN ac.wRollTypeCode = 'MI' THEN N'月息' 
			  END) AS wRollTypeDesc,
		ac.wPlayType,
		ac.wChipCode,
		ac.wCurr,
		ac.wRolling,
		ac.wCommRate,
		(CASE WHEN @pRateCheckList != '' THEN cr.wCheckCommRate ELSE dc.wDefCommRate END) AS wDefCommRate,
		ac.wComm,
		(ac.wRolling * ((CASE WHEN @pRateCheckList != '' THEN cr.wCheckCommRate ELSE dc.wDefCommRate END) / @sBase)) AS wDefComm,
		round(isnull(ac.wComm, 0) - isnull(ac.wRolling * ((CASE WHEN @pRateCheckList != '' THEN cr.wCheckCommRate ELSE dc.wDefCommRate END) / @sBase), 0), 0) AS wCommDiff,

		ac.wDrinkRate,
		(CASE WHEN @pRateCheckList != '' THEN cr.wCheckDrinkRate ELSE dc.wDefDrinkRate END) AS wDefDrinkRate,
		ac.wDrink,
		(ac.wRolling * ((CASE WHEN @pRateCheckList != '' THEN cr.wCheckDrinkRate ELSE dc.wDefDrinkRate END) / @sBase)) AS wDefDrink,
		round(isnull(ac.wDrink, 0) - isnull(ac.wRolling * ((CASE WHEN @pRateCheckList != '' THEN cr.wCheckDrinkRate ELSE dc.wDefDrinkRate END) / @sBase), 0), 0) AS wDrinkDiff,

		ac.wRewardsRate,
		(CASE WHEN @pRateCheckList != '' THEN cr.wCheckRewardsRate ELSE dc.wDefRewardsRate END) AS wDefRewardsRate,
		ac.wRewards,
		(ac.wRolling * ((CASE WHEN @pRateCheckList != '' THEN cr.wCheckRewardsRate ELSE dc.wDefRewardsRate END) / @sBase)) AS wDefRewards,
		round(isnull(ac.wRewards, 0) - isnull(ac.wRolling * ((CASE WHEN @pRateCheckList != '' THEN cr.wCheckRewardsRate ELSE dc.wDefRewardsRate END) / @sBase), 0), 0) AS wRewardsDiff,

		ac.wShowType,
		ac.wCustType
	FROM #sAgentCommRate ac
	LEFT JOIN #sDefCommRate dc
		ON dc.wCompNo = ac.wCompNo
			AND dc.wCageCodeIn = ac.wCageCodeIn
			AND dc.wRollTypeCode = ac.wRollTypeCode			
			AND ( dc.wPlayType = ac.wPlayType)
			AND (dc.wChipCode = ac.wChipCode ) 
			AND ( dc.wCurr = ac.wCurr)
			
	LEFT JOIN mCompany c
		ON c.wCompNo = ac.wCompNo
	LEFT JOIN dbo.mCage mc
		ON mc.wCompNo = ac.wCompNo
		AND mc.wCageCodeIn = ac.wCageCodeIn
	LEFT JOIN mAgent m
		ON m.wAgentCodeIn = ac.wAgentCodeIn
	LEFT JOIN #sRateCheckList cr
		ON cr.wCompNo = ac.wCompNo
		AND cr.wCageCodeIn = ac.wCageCodeIn		
		AND ( cr.wPlayType = ac.wPlayType)
		AND (cr.wChipCode = ac.wChipCode ) 
		AND ( cr.wCurr = ac.wCurr)
	WHERE (
			@pRateCheckList != ''
			AND cr.wCompNo IS NOT NULL
			AND 
				((isnull(ac.wCommRate, 0) - ISNULL(cr.wCheckCommRate, 0)) <> 0 
				OR (isnull(ac.wDrinkRate, 0) - ISNULL(cr.wCheckDrinkRate, 0)) <> 0)
			)
		OR (
			@pRateCheckList = ''
			AND 
				((isnull(ac.wCommRate, 0) - ISNULL(dc.wDefCommRate, 0)) <> 0
				OR (isnull(ac.wDrinkRate, 0) - ISNULL(dc.wDefDrinkRate, 0)) <> 0)
			)
	ORDER BY c.wDrinkGrp,
		c.wSortSeq,
		m.wShareGrp,
		m.wSort2,
		ac.wRolling

	-----------------------------------------------------------------------------------
	/**********************************************************************************/
	--- Show 差額有問題之戶口 (Having Rolling but Commission Rate is zero)
	IF (@pShowDiffCommProblemList = 'Y')
	BEGIN
		--- Get Currency FxRate (default Setting & Period Setting)
		;WITH TmpSettle	AS (
		SELECT 		
			d.wSettleCompNo,
			d.wSettleCageCodeIn,
			d.wDnAgentCodeIn,
			d.wCurrCode,
			sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wC_Roll ELSE 0 END)) AS wC_Roll,
			sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wI_Roll ELSE 0 END)) AS wI_Roll,
			sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wS_Roll ELSE 0 END)) AS wS_Roll,
			sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wCI_Roll ELSE 0 END)) AS wCI_Roll,
			sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wMI_Roll ELSE 0 END)) AS wMI_Roll,
			
			-- comm
			max(d.wC_CommRate) * @sBase AS wC_CommRate,
			max(d.wI_CommRate) * @sBase AS wI_CommRate,
			max(d.wS_CommRate) * @sBase AS wS_CommRate,
			max(d.wCI_CommRate) * @sBase AS wCI_CommRate,
			max(d.wMI_CommRate) * @sBase AS wMI_CommRate,
			round(sum((d.wC_Comm + d.wI_Comm + d.wS_Comm + d.wCI_Comm + d.wMI_Comm)*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wTotComm,
			round(sum(d.wC_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wC_TotComm,
			round(sum(d.wI_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wI_TotComm,
			round(sum(d.wS_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wS_TotComm,
			round(sum(d.wCI_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wCI_TotComm,
			round(sum(d.wMI_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wMI_TotComm,
			max(u.wFxRateDivide) AS wFxRateDivide,
			ISNULL(max(r.wCommRateC), 0) AS wC_CommRateDef,
			ISNULL(max(r.wCommRateS), 0) AS wS_CommRateDef,
			ISNULL(max(r.wCommRateI), 0) AS wI_CommRateDef,
			ISNULL(max(r.wCommRateCI), 0) AS wCI_CommRateDef,
			ISNULL(max(r.wCommRateMI), 0) AS wMI_CommRateDef,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wC_Roll ELSE 0 END)) * ISNULL(max(r.wCommRateC)/ @sBase, 0), 0) AS wC_Comm_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wI_Roll ELSE 0 END)) * ISNULL(max(r.wCommRateI)/ @sBase, 0), 0) AS wI_Comm_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wS_Roll ELSE 0 END)) * ISNULL(max(r.wCommRateS)/ @sBase, 0), 0) AS wS_Comm_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wCI_Roll ELSE 0 END)) * ISNULL(max(r.wCommRateCI)/ @sBase, 0), 0) AS wCI_Comm_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wMI_Roll ELSE 0 END)) * ISNULL(max(r.wCommRateMI)/ @sBase, 0), 0) AS wMI_Comm_Def,
				
			-- drink
			max(d.wC_DrinkRate) * @sBase AS wC_DrinkRate,
			max(d.wI_DrinkRate) * @sBase AS wI_DrinkRate,
			max(d.wS_DrinkRate) * @sBase AS wS_DrinkRate,
			max(d.wCI_DrinkRate) * @sBase AS wCI_DrinkRate,
			max(d.wMI_DrinkRate) * @sBase AS wMI_DrinkRate,
			round(sum((d.wC_Drink + d.wI_Drink + d.wS_Drink + d.wCI_Drink + d.wMI_Drink)*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wTotDrink,
			round(sum(d.wC_Drink*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wC_TotDrink,
			round(sum(d.wI_Drink*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wI_TotDrink,
			round(sum(d.wS_Drink*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wS_TotDrink,
			round(sum(d.wCI_Drink*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wCI_TotDrink,
			round(sum(d.wMI_Drink*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wMI_TotDrink,
			ISNULL(max(r.wDrinkRateC), 0) AS wC_DrinkRateDef,
			ISNULL(max(r.wDrinkRateS), 0) AS wS_DrinkRateDef,
			ISNULL(max(r.wDrinkRateI), 0) AS wI_DrinkRateDef,
			ISNULL(max(r.wDrinkRateCI), 0) AS wCI_DrinkRateDef,
			ISNULL(max(r.wDrinkRateMI), 0) AS wMI_DrinkRateDef,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wC_Roll ELSE 0 END)) * ISNULL(max(r.wDrinkRateC)/ @sBase, 0), 0) AS wC_Drink_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wI_Roll ELSE 0 END)) * ISNULL(max(r.wDrinkRateI)/ @sBase, 0), 0) AS wI_Drink_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wS_Roll ELSE 0 END)) * ISNULL(max(r.wDrinkRateS)/ @sBase, 0), 0) AS wS_Drink_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wCI_Roll ELSE 0 END)) * ISNULL(max(r.wDrinkRateCI)/ @sBase, 0), 0) AS wCI_Drink_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wMI_Roll ELSE 0 END)) * ISNULL(max(r.wDrinkRateMI)/ @sBase, 0), 0) AS wMI_Drink_Def,

			d.wPlayType,
			d.wChipCode,
			ISNULL(d.wShowType,'') as wShowType,
			ISNULL(d.wCustType,'N') AS wCustType

		FROM #sSettleTranDtl d
		LEFT JOIN #sCurrList u
			ON u.wCurr = d.wCurrCode
		LEFT JOIN #sDefCommRate_Comp r
			ON r.wCompNo = d.wSettleCompNo
			AND r.wCageCodeIn = d.wSettleCageCodeIn
			AND (r.wPlayType = '' OR r.wPlayType = d.wPlayType)
			AND (r.wChipCode = '' OR r.wChipCode = d.wChipCode ) 
			AND (r.wCurr = '' OR r.wCurr = d.wCurrCode)
		WHERE d.wYearMth = @pYearMth
			AND d.wTranType = 'D'
			AND d.wSettleLineGrp = ''				
			AND (
				@pCompNo = 0
				OR d.wSettleCompNo = @pCompNo
				)
			AND (d.wSettleLineGrp = @pLineGrp)
			AND d.wIsRewards = 'N'
		GROUP BY wSettleCompNo,
			d.wSettleCageCodeIn,
			d.wDnAgentCodeIn,
			d.wCurrCode,
			d.wPlayType,
			d.wChipCode,
			d.wShowType,
			d.wCustType
		),
		TmpRewards AS (
			SELECT 		
				d.wSettleCompNo,
				d.wSettleCageCodeIn,
				d.wDnAgentCodeIn,
				d.wCurrCode,
				sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wC_Roll ELSE 0 END)) AS wC_Roll,
				sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wI_Roll ELSE 0 END)) AS wI_Roll,
				sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wS_Roll ELSE 0 END)) AS wS_Roll,
				sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wCI_Roll ELSE 0 END)) AS wCI_Roll,
				sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wMI_Roll ELSE 0 END)) AS wMI_Roll,
			
				-- Rewards
				max(d.wC_CommRate) * @sBase AS wC_RewardsRate,
				max(d.wI_CommRate) * @sBase AS wI_RewardsRate,
				max(d.wS_CommRate) * @sBase AS wS_RewardsRate,
				max(d.wCI_CommRate) * @sBase AS wCI_RewardsRate,
				max(d.wMI_CommRate) * @sBase AS wMI_RewardsRate,
				round(sum((d.wC_Comm + d.wI_Comm + d.wS_Comm + d.wCI_Comm + d.wMI_Comm)*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wTotRewards,
				round(sum(d.wC_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wC_TotRewards,
				round(sum(d.wI_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wI_TotRewards,
				round(sum(d.wS_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wS_TotRewards,
				round(sum(d.wCI_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wCI_TotRewards,
				round(sum(d.wMI_Comm*d.wFxRateDivideCurrToLocal / d.wFxRateCurrToLocal), 0) AS wMI_TotRewards,
				max(u.wFxRateDivide) AS wFxRateDivide,
			ISNULL(max(r.wRewardsRateC), 0) AS wC_RewardsRateDef,
			ISNULL(max(r.wRewardsRateS), 0) AS wS_RewardsRateDef,
			ISNULL(max(r.wRewardsRateI), 0) AS wI_RewardsRateDef,
			ISNULL(max(r.wRewardsRateCI), 0) AS wCI_RewardsRateDef,
			ISNULL(max(r.wRewardsRateMI), 0) AS wMI_RewardsRateDef,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wC_Roll ELSE 0 END)) * ISNULL(max(r.wRewardsRateC)/ @sBase, 0), 0) AS wC_Rewards_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wI_Roll ELSE 0 END)) * ISNULL(max(r.wRewardsRateI)/ @sBase, 0), 0) AS wI_Rewards_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wS_Roll ELSE 0 END)) * ISNULL(max(r.wRewardsRateS)/ @sBase, 0), 0) AS wS_Rewards_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wCI_Roll ELSE 0 END)) * ISNULL(max(r.wRewardsRateCI)/ @sBase, 0), 0) AS wCI_Rewards_Def,
			round(sum((CASE WHEN d.wAgentCodeIn = d.wDnAgentCodeIn THEN d.wMI_Roll ELSE 0 END)) * ISNULL(max(r.wRewardsRateMI)/ @sBase, 0), 0) AS wMI_Rewards_Def,
			
				d.wPlayType,
				d.wChipCode,
				ISNULL(d.wShowType,'') as wShowType,
				ISNULL(d.wCustType,'N') AS wCustType

			FROM #sSettleTranDtl d
			LEFT JOIN #sCurrList u
				ON u.wCurr = d.wCurrCode
			LEFT JOIN #sDefCommRate_Comp r
				ON r.wCompNo = d.wSettleCompNo
				AND r.wCageCodeIn = d.wSettleCageCodeIn
				AND (r.wPlayType = '' OR r.wPlayType = d.wPlayType)
				AND (r.wChipCode = '' OR r.wChipCode = d.wChipCode ) 
				AND (r.wCurr = '' OR r.wCurr = d.wCurrCode)
			WHERE d.wYearMth = @pYearMth
				AND d.wTranType = 'D'
				AND d.wSettleLineGrp = ''				
				AND (
					@pCompNo = 0
					OR d.wSettleCompNo = @pCompNo
					)
				AND (d.wSettleLineGrp = @pLineGrp)
				AND d.wIsRewards = 'Y'
			GROUP BY wSettleCompNo,
				d.wSettleCageCodeIn,
				d.wDnAgentCodeIn,
				d.wCurrCode,
				d.wPlayType,
				d.wChipCode,
				d.wShowType,
				d.wCustType
		)
		INSERT INTO #sTmpDiffCommList
				( wSettleCompNo, wSettleCageCodeIn, wDnAgentCodeIn, wCurrCode, wC_Roll, wI_Roll, wS_Roll, wCI_Roll, wMI_Roll,
					wC_CommRate, wI_CommRate, wS_CommRate, wCI_CommRate, wMI_CommRate, wTotComm, wC_TotComm, wI_TotComm,
					wS_TotComm, wCI_TotComm, wMI_TotComm, wFxRateDivide, wC_CommRateDef, wS_CommRateDef, wI_CommRateDef,
					wCI_CommRateDef, wMI_CommRateDef, wC_Comm_Def, wI_Comm_Def, wS_Comm_Def, wCI_Comm_Def, wMI_Comm_Def,
					wC_DrinkRate, wI_DrinkRate, wS_DrinkRate, wCI_DrinkRate, wMI_DrinkRate, wTotDrink, wC_TotDrink, wI_TotDrink,
					wS_TotDrink, wCI_TotDrink, wMI_TotDrink, wC_DrinkRateDef, wS_DrinkRateDef, wI_DrinkRateDef, wCI_DrinkRateDef,
					wMI_DrinkRateDef, wC_Drink_Def, wI_Drink_Def, wS_Drink_Def, wCI_Drink_Def, wMI_Drink_Def, wC_RewardsRate,
					wI_RewardsRate, wS_RewardsRate, wCI_RewardsRate, wMI_RewardsRate, wTotRewards, wC_TotRewards, wI_TotRewards,
					wS_TotRewards, wCI_TotRewards, wMI_TotRewards, wC_RewardsRateDef, wS_RewardsRateDef, wI_RewardsRateDef,
					wCI_RewardsRateDef, wMI_RewardsRateDef, wC_Rewards_Def, wI_Rewards_Def, wS_Rewards_Def, wCI_Rewards_Def,
					wMI_Rewards_Def, wPlayType, wChipCode, wShowType, wCustType )
		SELECT 
			ts.wSettleCompNo, 
			ts.wSettleCageCodeIn, 
			ts.wDnAgentCodeIn, 
			ts.wCurrCode, 
			ts.wC_Roll, 
			ts.wI_Roll, 
			ts.wS_Roll,
			ts.wCI_Roll, 
			ts.wMI_Roll, 

			-- Comm
			ts.wC_CommRate, 
			ts.wI_CommRate, 
			ts.wS_CommRate, 
			ts.wCI_CommRate, 
			ts.wMI_CommRate,
			ts.wTotComm, 
			ts.wC_TotComm, 
			ts.wI_TotComm, 
			ts.wS_TotComm, 
			ts.wCI_TotComm, 
			ts.wMI_TotComm, 
			ts.wFxRateDivide,
			ts.wC_CommRateDef, 
			ts.wS_CommRateDef, 
			ts.wI_CommRateDef, 
			ts.wCI_CommRateDef, 
			ts.wMI_CommRateDef, 
			ts.wC_Comm_Def,
			ts.wI_Comm_Def, 
			ts.wS_Comm_Def, 
			ts.wCI_Comm_Def, 
			ts.wMI_Comm_Def, 
		
			-- drink
			ts.wC_DrinkRate, 
			ts.wI_DrinkRate,
			ts.wS_DrinkRate, 
			ts.wCI_DrinkRate, 
			ts.wMI_DrinkRate, 
			ts.wTotDrink, 
			ts.wC_TotDrink, 
			ts.wI_TotDrink,
			ts.wS_TotDrink, 
			ts.wCI_TotDrink, 
			ts.wMI_TotDrink, 
			ts.wC_DrinkRateDef, 
			ts.wS_DrinkRateDef, 
			ts.wI_DrinkRateDef,
			ts.wCI_DrinkRateDef, 
			ts.wMI_DrinkRateDef, 
			ts.wC_Drink_Def, 
			ts.wI_Drink_Def, 
			ts.wS_Drink_Def, 
			ts.wCI_Drink_Def,
			ts.wMI_Drink_Def, 
		
			-- Rewards
			ISNULL(tr.wC_RewardsRate, 0) AS wC_RewardsRate, 
			ISNULL(tr.wI_RewardsRate, 0) AS wI_RewardsRate, 
			ISNULL(tr.wS_RewardsRate, 0) AS wS_RewardsRate, 
			ISNULL(tr.wCI_RewardsRate, 0) AS wCI_RewardsRate,
			ISNULL(tr.wMI_RewardsRate, 0) AS wMI_RewardsRate, 
			ISNULL(tr.wTotRewards, 0) AS wTotRewards, 
			ISNULL(tr.wC_TotRewards, 0) AS wC_TotRewards, 
			ISNULL(tr.wI_TotRewards, 0) AS wI_TotRewards, 
			ISNULL(tr.wS_TotRewards, 0) AS wS_TotRewards, 
			ISNULL(tr.wCI_TotRewards, 0) AS wCI_TotRewards,
			ISNULL(tr.wMI_TotRewards, 0) AS wMI_TotRewards, 		
			ISNULL(tr.wC_RewardsRateDef, 0) AS wC_RewardsRateDef, 
			ISNULL(tr.wS_RewardsRateDef, 0) AS wS_RewardsRateDef, 
			ISNULL(tr.wI_RewardsRateDef, 0) AS wI_RewardsRateDef,
			ISNULL(tr.wCI_RewardsRateDef, 0) AS wCI_RewardsRateDef, 
			ISNULL(tr.wMI_RewardsRateDef, 0) AS wMI_RewardsRateDef, 
			ISNULL(tr.wC_Rewards_Def, 0) AS wC_Rewards_Def, 
			ISNULL(tr.wI_Rewards_Def, 0) AS wI_Rewards_Def, 
			ISNULL(tr.wS_Rewards_Def, 0) AS wS_Rewards_Def,
			ISNULL(tr.wCI_Rewards_Def, 0) AS wCI_Rewards_Def, 
			ISNULL(tr.wMI_Rewards_Def, 0) AS wMI_Rewards_Def, 

			ts.wPlayType, 
			ts.wChipCode, 
			ts.wShowType, 
			ts.wCustType
		FROM TmpSettle ts
		LEFT JOIN TmpRewards tr
			ON tr.wSettleCompNo = ts.wSettleCompNo
			AND tr.wSettleCageCodeIn = ts.wSettleCageCodeIn
			AND tr.wDnAgentCodeIn = ts.wDnAgentCodeIn
			AND tr.wCurrCode = ts.wCurrCode
			AND tr.wChipCode = ts.wChipCode
			AND tr.wPlayType = ts.wPlayType
			AND tr.wShowType = ts.wShowType
			AND tr.wCustType = ts.wCustType



		INSERT INTO #sDiffCommList (
			wReportType,
			wCompCName,
			wCName,
			wAgentCode_Old,
			wAgentCode,
			wCompNo,
			wCageCodeIn,
			wAgentCodeIn,
			wRollTypeCode,
			wRollTypeDesc,
			wPlayType,
			wChipCode,
			wCurr,
			wRolling,

			-- comm
			wCommRate,
			wDefCommRate,
			wComm,
			wDefComm,
			wCommDiff,

			-- drink
			wDrinkRate,
			wDefDrinkRate,
			wDrink,
			wDefDrink,
			wDrinkDiff,

			-- Rewards
			wRewardsRate,
			wDefRewardsRate,
			wRewards,
			wDefRewards,
			wRewardsDiff,

			wShowType,
			wCustType
			)
		SELECT 'rComm_DiffList' AS wReportType,
			c.wCName AS wCompCName,
			mc.wCName,
			(CASE WHEN isnull(m.wAgentCode_Old, '') = '' THEN m.wAgentCode ELSE m.wAgentCode_Old END) AS wAgentCode_Old,
			m.wAgentCode,
			ts.wCompNo,
			ts.wCageCodeIn,
			ts.wAgentCodeIn,
			ts.wRollTypeCode,
			(CASE WHEN ts.wRollTypeCode = 'C' THEN N'現金' 
					WHEN ts.wRollTypeCode = 'I' THEN 'IOU' 
					WHEN ts.wRollTypeCode = 'S' THEN N'股本' 
					WHEN ts.wRollTypeCode = 'CI' THEN N'公U' 
					WHEN ts.wRollTypeCode = 'MI' THEN N'月息' 
					END) AS wRollTypeDesc,
			ts.wPlayType,
			ts.wChipCode,
			ts.wCurrCode,
			ts.wRolling,

			-- Comm
			ts.wCommRate,
			ts.wDefCommRate,
			ts.wComm,
			ts.wDefComm,
			ts.wCommDiff,

			-- Drink
			ts.wDrinkRate,
			ts.wDefDrinkRate,
			ts.wDrink,
			ts.wDefDrink,
			ts.wDrinkDiff,

			-- Rewards
			ts.wRewardsRate,
			ts.wDefRewardsRate,
			ts.wRewards,
			ts.wDefRewards,
			ts.wRewardsDiff,

			ts.wShowType,
			ts.wCustType
		FROM (
			SELECT s.wSettleCompNo AS wCompNo,
				s.wSettleCageCodeIn AS wCageCodeIn,
				s.wDnAgentCodeIn AS wAgentCodeIn,
				'C' AS wRollTypeCode,
				s.wPlayType,
				s.wChipCode,
				s.wCurrCode,
				s.wC_Roll AS wRolling,
				
				-- comm
				s.wC_CommRate AS wCommRate,
				s.wC_CommRateDef AS wDefCommRate,
				s.wC_TotComm AS wComm,
				s.wC_Comm_Def AS wDefComm,
				(s.wC_TotComm - s.wC_Comm_Def) AS wCommDiff,

				-- drink
				s.wC_DrinkRate AS wDrinkRate,
				s.wC_DrinkRateDef AS wDefDrinkRate,
				s.wC_TotDrink AS wDrink,
				s.wC_Drink_Def AS wDefDrink,
				(s.wC_TotDrink - s.wC_Drink_Def) AS wDrinkDiff,

				-- Rewards
				s.wC_RewardsRate AS wRewardsRate,
				s.wC_RewardsRateDef AS wDefRewardsRate,
				s.wC_TotRewards AS wRewards,
				s.wC_Rewards_Def AS wDefRewards,
				(s.wC_TotRewards - s.wC_Rewards_Def) AS wRewardsDiff,

				s.wShowType,
				s.wCustType
			FROM #sTmpDiffCommList s
			WHERE 
					(
						(
							(s.wC_Roll <> 0
							AND s.wC_CommRate <= 0)
							OR (s.wC_TotComm <> s.wC_Comm_Def))
						OR 
						(
							(s.wC_Roll <> 0
							AND s.wC_DrinkRate <= 0)
							OR (s.wC_TotDrink <> s.wC_Drink_Def))
						OR 
						(
							(s.wC_Roll <> 0
							AND s.wC_RewardsRate <= 0)
							OR (s.wC_TotRewards <> s.wC_Rewards_Def))
					)
				AND (
					@pCompNo = 0
					OR s.wSettleCompNo = @pCompNo
					)
			
			UNION ALL
			
			SELECT s.wSettleCompNo AS wCompNo,
				s.wSettleCageCodeIn AS wSettleCageCodeIn,
				s.wDnAgentCodeIn AS wAgentCodeIn,
				'I' AS wRollTypeCode,
				s.wPlayType,
				s.wChipCode,
				s.wCurrCode,
				s.wI_Roll AS wRolling,

				-- Comm
				s.wI_CommRate AS wCommRate,
				s.wI_CommRateDef AS wDefCommRate,
				s.wI_TotComm AS wComm,
				s.wI_Comm_Def AS wDefComm,
				(s.wI_TotComm - s.wI_Comm_Def) AS wCommDiff,

				-- drink
				s.wI_DrinkRate AS wDrinkRate,
				s.wI_DrinkRateDef AS wDefDrinkRate,
				s.wI_TotDrink AS wDrink,
				s.wI_Drink_Def AS wDefDrink,
				(s.wI_TotDrink - s.wI_Drink_Def) AS wDrinkDiff,

			-- Rewards
			s.wI_RewardsRate AS wRewardsRate,
			s.wI_RewardsRateDef AS wDefRewardsRate,
			s.wI_TotRewards AS wRewards,
			s.wI_Rewards_Def AS wDefRewards,
			(s.wI_TotRewards - s.wI_Rewards_Def) AS wRewardsDiff,

				s.wShowType,
				s.wCustType
			FROM #sTmpDiffCommList s
			WHERE 
					(
						(
							(s.wI_Roll <> 0
							AND s.wI_CommRate <= 0)
							OR (s.wI_TotComm <> s.wI_Comm_Def))
						OR 
						(
							(s.wI_Roll <> 0
							AND s.wI_DrinkRate <= 0)
							OR (s.wI_TotDrink <> s.wI_Drink_Def))
						OR 
						(
							(s.wI_Roll <> 0
							AND s.wC_RewardsRate <= 0)
							OR (s.wC_TotRewards <> s.wC_Rewards_Def))
					)
				AND (
					@pCompNo = 0
					OR s.wSettleCompNo = @pCompNo
					)
			
			UNION ALL
			
			SELECT s.wSettleCompNo AS wCompNo,
				s.wSettleCageCodeIn AS wSettleCageCodeIn,
				s.wDnAgentCodeIn AS wAgentCodeIn,
				'S' AS wRollTypeCode,
				s.wPlayType,
				s.wChipCode,
				s.wCurrCode,
				s.wS_Roll AS wRolling,

				-- Comm
				s.wS_CommRate AS wCommRate,
				s.wS_CommRateDef AS wDefCommRate,
				s.wS_TotComm AS wComm,
				s.wS_Comm_Def AS wDefComm,
				(s.wS_TotComm - s.wS_Comm_Def) AS wCommDiff,

				-- drink
				s.wS_DrinkRate AS wDrinkRate,
				s.wS_DrinkRateDef AS wDefDrinkRate,
				s.wS_TotDrink AS wDrink,
				s.wS_Drink_Def AS wDefDrink,
				(s.wS_TotDrink - s.wS_Drink_Def) AS wDrinkDiff,

			-- Rewards
			s.wS_RewardsRate AS wRewardsRate,
			s.wS_RewardsRateDef AS wDefRewardsRate,
			s.wS_TotRewards AS wRewards,
			s.wS_Rewards_Def AS wDefRewards,
			(s.wS_TotRewards - s.wS_Rewards_Def) AS wRewardsDiff,

				s.wShowType,
				s.wCustType
			FROM #sTmpDiffCommList s
			WHERE 
					(
						(
							(s.wS_Roll <> 0
							AND s.wS_CommRate <= 0)
							OR (s.wS_TotComm <> s.wS_Comm_Def))
						OR 
						(
							(s.wS_Roll <> 0
							AND s.wS_DrinkRate <= 0)
							OR (s.wS_TotDrink <> s.wS_Drink_Def))
						OR 
						(
							(s.wS_Roll <> 0
							AND s.wC_RewardsRate <= 0)
							OR (s.wC_TotRewards <> s.wC_Rewards_Def))
					)
				AND (
					@pCompNo = 0
					OR s.wSettleCompNo = @pCompNo
					)
			
			UNION ALL
			
			SELECT s.wSettleCompNo AS wCompNo,
				s.wSettleCageCodeIn AS wSettleCageCodeIn,
				s.wDnAgentCodeIn AS wAgentCodeIn,
				'CI' AS wRollTypeCode,
				s.wPlayType,
				s.wChipCode,
				s.wCurrCode,
				s.wCI_Roll AS wRolling,

				-- Comm
				s.wCI_CommRate AS wCommRate,
				s.wCI_CommRateDef AS wDefCommRate,
				s.wCI_TotComm AS wComm,
				s.wCI_Comm_Def AS wDefComm,
				(s.wCI_TotComm - s.wCI_Comm_Def) AS wCommDiff,

				-- drink
				s.wCI_DrinkRate AS wDrinkRate,
				s.wCI_DrinkRateDef AS wDefDrinkRate,
				s.wCI_TotDrink AS wDrink,
				s.wCI_Drink_Def AS wDefDrink,
				(s.wCI_TotDrink - s.wCI_Drink_Def) AS wDrinkDiff,

			-- Rewards
			s.wCI_RewardsRate AS wRewardsRate,
			s.wCI_RewardsRateDef AS wDefRewardsRate,
			s.wCI_TotRewards AS wRewards,
			s.wCI_Rewards_Def AS wDefRewards,
			(s.wCI_TotRewards - s.wCI_Rewards_Def) AS wRewardsDiff,

				s.wShowType,
				s.wCustType
			FROM #sTmpDiffCommList s
			WHERE 
					(
						(
							(s.wCI_Roll <> 0
							AND s.wCI_CommRate <= 0)
							OR (s.wCI_TotComm <> s.wCI_Comm_Def))
						OR 
						(
							(s.wCI_Roll <> 0
							AND s.wCI_DrinkRate <= 0)
							OR (s.wCI_TotDrink <> s.wCI_Drink_Def))
						OR 
						(
							(s.wCI_Roll <> 0
							AND s.wC_RewardsRate <= 0)
							OR (s.wC_TotRewards <> s.wC_Rewards_Def))
					)
				AND (
					@pCompNo = 0
					OR s.wSettleCompNo = @pCompNo
					)
			
			UNION ALL
			
			SELECT s.wSettleCompNo AS wCompNo,
				s.wSettleCageCodeIn AS wSettleCageCodeIn,
				s.wDnAgentCodeIn AS wAgentCodeIn,
				'MI' AS wRollTypeCode,
				s.wPlayType,
				s.wChipCode,
				s.wCurrCode,
				s.wMI_Roll AS wRolling,

				-- Comm
				s.wMI_CommRate AS wCommRate,
				s.wMI_CommRateDef AS wDefCommRate,
				s.wMI_TotComm AS wComm,
				s.wMI_Comm_Def AS wDefComm,
				(s.wMI_TotComm - s.wMI_Comm_Def) AS wCommDiff,

				-- Drink
				s.wMI_DrinkRate AS wDrinkRate,
				s.wMI_DrinkRateDef AS wDefDrinkRate,
				s.wMI_TotDrink AS wDrink,
				s.wMI_Drink_Def AS wDefDrink,
				(s.wMI_TotDrink - s.wMI_Drink_Def) AS wDrinkDiff,

			-- Rewards
			s.wMI_RewardsRate AS wRewardsRate,
			s.wMI_RewardsRateDef AS wDefRewardsRate,
			s.wMI_TotRewards AS wRewards,
			s.wMI_Rewards_Def AS wDefRewards,
			(s.wMI_TotRewards - s.wMI_Rewards_Def) AS wRewardsDiff,

				s.wShowType,
				s.wCustType
			FROM #sTmpDiffCommList s
			WHERE 
					(
						(
							(s.wMI_Roll <> 0
							AND s.wMI_CommRate <= 0)
							OR (s.wMI_TotComm <> s.wMI_Comm_Def))
						OR 
						(
							(s.wMI_Roll <> 0
							AND s.wMI_DrinkRate <= 0)
							OR (s.wMI_TotDrink <> s.wMI_Drink_Def))
						OR 
						(
							(s.wMI_Roll <> 0
							AND s.wC_RewardsRate <= 0)
							OR (s.wC_TotRewards <> s.wC_Rewards_Def))
					)
				AND (
					@pCompNo = 0
					OR s.wSettleCompNo = @pCompNo
					)
			) AS ts
		LEFT JOIN mCompany c
			ON c.wCompNo = ts.wCompNo
		LEFT JOIN dbo.mCage mc
			ON mc.wCompNo = ts.wCompNo
			AND mc.wCageCodeIn = ts.wCageCodeIn
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = ts.wAgentCodeIn
		LEFT JOIN #sDiffCommList cts
			ON cts.wCompNo = ts.wCompNo
				AND cts.wAgentCodeIn = ts.wAgentCodeIn
				AND cts.wRollTypeCode = ts.wRollTypeCode
				AND cts.wCurr = ts.wCurrCode
				AND cts.wReportType = 'rRate_DiffList'
		WHERE isnull(cts.wRolling, 0) <> isnull(ts.wRolling, 0)
			OR isnull(cts.wCommDiff, 0) <> isnull(ts.wCommDiff, 0)
		ORDER BY c.wDrinkGrp,
			c.wSortSeq,
			m.wShareGrp,
			m.wSort2,
			ts.wRolling

		----
		DELETE
		FROM #sDiffCommList
		FROM #sDiffCommList rd
		INNER JOIN (
			SELECT 
				wAgentCodeIn, 
				wRollTypeCode,
				wCurr,
				wCompNo,
				wCageCodeIn,
				wPlayType,
				wChipCode
			FROM #sDiffCommList c
			WHERE wReportType = 'rComm_DiffList'
			) cd
			ON cd.wAgentCodeIn = rd.wAgentCodeIn
				AND cd.wCurr = rd.wCurr 
				AND cd.wCompNo =rd.wCompNo 
				AND cd.wCageCodeIn = rd.wCageCodeIn
				AND cd.wPlayType =rd.wPlayType 
				AND cd.wChipCode= rd.wChipCode
				AND cd.wRollTypeCode = rd.wRollTypeCode
		WHERE rd.wReportType = 'rRate_DiffList';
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
	;WITH cteSettle AS (
		SELECT 
			wSettleCompNo AS wCompNo,
			s.wSettleCageCodeIn AS wCageCodeIn,
			c.wCName AS wCompCName,
			mc.wCName,
			c.wDrinkGrp,
			c.wSortSeq,
			s.wCurrCode,
			ISNULL(s.wShowType,'') as wShowType,
			ISNULL(s.wCustType,'N') AS wCustType,
			SUM((wC_Comm + wS_Comm + wI_Comm + wCI_Comm + wMI_Comm) * wFxRateDivideCurrToLocal / wFxRateCurrToLocal)  AS wTotComm,
			SUM((wC_Drink + wS_Drink + wI_Drink + wCI_Drink + wMI_Drink) * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wTotDrink,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wC_Roll END)) AS wC_Roll,
			sum(s.wC_Comm * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wC_Comm,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wS_Roll END)) AS wS_Roll,
			sum(s.wS_Comm * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wS_Comm,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wI_Roll END)) AS wI_Roll,
			sum(s.wI_Comm * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wI_Comm,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wCI_Roll END)) AS wCI_Roll,
			sum(s.wCI_Comm * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wCI_Comm,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wMI_Roll END)) AS wMI_Roll,
			sum(s.wMI_Comm * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wMI_Comm,			

			sum(s.wC_Drink * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wC_Drink,
			sum(s.wS_Drink * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wS_Drink,
			sum(s.wI_Drink * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wI_Drink,
			sum(s.wCI_Drink * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wCI_Drink,
			sum(s.wMI_Drink * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wMI_Drink,

			s.wPlayType,
			s.wChipCode			
		FROM #sSettleTranDtl s
		LEFT JOIN mCompany c
			ON c.wCompNo = s.wSettleCompNo
		LEFT JOIN dbo.mCage mc
			ON mc.wCompNo = s.wSettleCompNo
			AND mc.wCageCodeIn = s.wSettleCageCodeIn
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = s.wDnAgentCodeIn
		LEFT JOIN #sCurrList u
			ON u.wCurr = s.wCurrCode
		WHERE s.wYearMth = @pYearMth
			AND s.wTranType = 'D'
			AND (s.wSettleLineGrp = @pLineGrp)
			AND (
				(
					@pLineGrp = ''
					AND isnull(m.wLineGrp, '') NOT IN (
						SELECT wLineGrp
						FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
						WHERE wLineGrp != ''
						)
					AND isnull(m.wViewGrp, '') NOT IN (
						SELECT wLineGrp
						FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
						WHERE wLineGrp != ''
						)
					)
				OR (
					@pLineGrp != ''
					AND (
						m.wLineGrp = @pLineGrp
						OR m.wViewGrp = @pLineGrp
						)
					)
				)
			AND (
				@pCompNo = 0
				OR c.wCompNo = @pCompNo
				)
			AND ( c.wLocationGrp = @pLocationGrp or (@pLocationGrp = 'philip02'  and (c.wLocationGrp = 'philip02' or c.wLocationGrp = 'philip01')))
			AND s.wIsRewards = 'N'
		GROUP BY wSettleCompNo,
			s.wSettleCageCodeIn,
			c.wCName,
			mc.wCName,
			c.wDrinkGrp,
			c.wSortSeq,
			s.wCurrCode,
			s.wPlayType,
			s.wChipCode,
			ISNULL(s.wShowType,'') ,
			ISNULL(s.wCustType,'N') 
	),
	cteRewards AS (
		SELECT 
			wSettleCompNo AS wCompNo,
			s.wSettleCageCodeIn AS wCageCodeIn,
			c.wCName AS wCompCName,
			mc.wCName,
			c.wDrinkGrp,
			c.wSortSeq,
			s.wCurrCode,
			ISNULL(s.wShowType,'') as wShowType,
			ISNULL(s.wCustType,'N') AS wCustType,
			SUM((wC_Comm + wS_Comm + wI_Comm + wCI_Comm + wMI_Comm) * wFxRateDivideCurrToLocal / wFxRateCurrToLocal)  AS wTotRewards,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wC_Roll END)) AS wC_Roll,
			sum(s.wC_Comm * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wC_Rewards,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wS_Roll END)) AS wS_Roll,
			sum(s.wS_Comm * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wS_Rewards,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wI_Roll END)) AS wI_Roll,
			sum(s.wI_Comm * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wI_Rewards,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wCI_Roll END)) AS wCI_Roll,
			sum(s.wCI_Comm * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wCI_Rewards,
			SUM((CASE WHEN s.wBonusType = 'BONUS' THEN 0 ELSE s.wMI_Roll END)) AS wMI_Roll,
			sum(s.wMI_Comm * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) AS wMI_Rewards,

			s.wPlayType,
			s.wChipCode			
		FROM #sSettleTranDtl s
		LEFT JOIN mCompany c
			ON c.wCompNo = s.wSettleCompNo
		LEFT JOIN dbo.mCage mc
			ON mc.wCompNo = s.wSettleCompNo
			AND mc.wCageCodeIn = s.wSettleCageCodeIn
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = s.wDnAgentCodeIn
		LEFT JOIN #sCurrList u
			ON u.wCurr = s.wCurrCode
		WHERE s.wYearMth = @pYearMth
			AND s.wTranType = 'D'
			AND (s.wSettleLineGrp = @pLineGrp)
			AND (
				(
					@pLineGrp = ''
					AND isnull(m.wLineGrp, '') NOT IN (
						SELECT wLineGrp
						FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
						WHERE wLineGrp != ''
						)
					AND isnull(m.wViewGrp, '') NOT IN (
						SELECT wLineGrp
						FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
						WHERE wLineGrp != ''
						)
					)
				OR (
					@pLineGrp != ''
					AND (
						m.wLineGrp = @pLineGrp
						OR m.wViewGrp = @pLineGrp
						)
					)
				)
			AND (
				@pCompNo = 0
				OR c.wCompNo = @pCompNo
				)
			AND ( c.wLocationGrp = @pLocationGrp or (@pLocationGrp = 'philip02'  and (c.wLocationGrp = 'philip02' or c.wLocationGrp = 'philip01')))
			AND s.wIsRewards = 'Y'
		GROUP BY wSettleCompNo,
			s.wSettleCageCodeIn,
			c.wCName,
			mc.wCName,
			c.wDrinkGrp,
			c.wSortSeq,
			s.wCurrCode,
			s.wPlayType,
			s.wChipCode,
			ISNULL(s.wShowType,'') ,
			ISNULL(s.wCustType,'N') 
	)
	INSERT INTO #sTmpSettleTranDtlSum
			( wCompNo, wCageCodeIn, wCompCName, wCageCName, wDrinkGrp, wSortSeq, wCurrCode, wShowType, wCustType, wTotComm,
				wTotDrink, wTotRewards, wC_Roll, wC_Comm, wS_Roll, wS_Comm, wI_Roll, wI_Comm, wCI_Roll, wCI_Comm, wMI_Roll,
				wMI_Comm, wC_Drink, wS_Drink, wI_Drink, wCI_Drink, wMI_Drink, wC_Rewards, wS_Rewards, wI_Rewards,
				wCI_Rewards, wMI_Rewards, wPlayType, wChipCode )	
	SELECT 
		cs.wCompNo, 
		cs.wCageCodeIn, 
		cs.wCompCName, 
		cs.wCName, 
		cs.wDrinkGrp, 
		cs.wSortSeq, 
		cs.wCurrCode, 
		cs.wShowType,
		cs.wCustType, 
		cs.wTotComm, 
		cs.wTotDrink, 
		ISNULL(cr.wTotRewards, 0) AS wTotRewards,
		cs.wC_Roll, 
		cs.wC_Comm, 
		cs.wS_Roll, 
		cs.wS_Comm, 
		cs.wI_Roll, 
		cs.wI_Comm,
		cs.wCI_Roll, 
		cs.wCI_Comm, 
		cs.wMI_Roll, 
		cs.wMI_Comm,
		 
		cs.wC_Drink, 
		cs.wS_Drink, 
		cs.wI_Drink, 
		cs.wCI_Drink,
		cs.wMI_Drink, 
		
		cr.wC_Rewards,
		cr.wS_Rewards, 
		cr.wI_Rewards, 
		cr.wCI_Rewards,
		cr.wMI_Rewards, 

		cs.wPlayType, 
		cs.wChipCode
	FROM cteSettle cs
	LEFT JOIN cteRewards cr
		ON cr.wCompNo = cs.wCompNo
		AND cr.wCageCodeIn = cs.wCageCodeIn
		AND cr.wCompCName = cs.wCompCName
		AND cr.wCName = cs.wCName
		AND cr.wDrinkGrp = cs.wDrinkGrp
		AND cr.wSortSeq = cs.wSortSeq
		AND cr.wCurrCode = cs.wCurrCode
		AND cr.wPlayType = cs.wPlayType
		AND cr.wChipCode = cs.wChipCode
		AND cr.wShowType = cs.wShowType
		AND cr.wCustType = cs.wCustType
			
	;WITH TmpMthEndDefComm
	AS (
		SELECT s.wCompNo,
			s.wCageCodeIn,
			s.wPlayType ,
			s.wChipCode,
			s.wCurr ,
			isnull(s.wShowType, '') AS wShowType,
			ISNULL(s.wCustType,'N') AS wCustType,
			((s.wRoll_C * r.wCommRateC) + (s.wRoll_S * r.wCommRateS) + (s.wRoll_I * r.wCommRateI) + (s.wRoll_CI * r.wCommRateCI) + (s.wRoll_MI * r.wCommRateMI)) / @sBase AS wTotDefComm,
			((s.wRoll_C * r.wDrinkRateC) + (s.wRoll_S * r.wDrinkRateS) + (s.wRoll_I * r.wDrinkRateI) + (s.wRoll_CI * r.wDrinkRateCI) + (s.wRoll_MI * r.wDrinkRateMI)) / @sBase AS wTotDefDrink,
			((s.wRoll_C * r.wRewardsRateC) + (s.wRoll_S * r.wRewardsRateS) + (s.wRoll_I * r.wRewardsRateI) + (s.wRoll_CI * r.wRewardsRateCI) + (s.wRoll_MI * r.wRewardsRateMI)) / @sBase AS wTotDefRewards,

			round(((s.wRoll_C * r.wCommRateC) + (s.wRoll_S * r.wCommRateS) + (s.wRoll_I * r.wCommRateI) + (s.wRoll_CI * r.wCommRateCI) + (s.wRoll_MI * r.wCommRateMI))  / @sBase, 0) AS wTotExDefComm,
			round(((s.wRoll_C * r.wDrinkRateC) + (s.wRoll_S * r.wDrinkRateS) + (s.wRoll_I * r.wDrinkRateI) + (s.wRoll_CI * r.wDrinkRateCI) + (s.wRoll_MI * r.wDrinkRateMI))  / @sBase, 0) AS wTotExDefDrink,
			round(((s.wRoll_C * r.wRewardsRateC) + (s.wRoll_S * r.wRewardsRateS) + (s.wRoll_I * r.wRewardsRateI) + (s.wRoll_CI * r.wRewardsRateCI) + (s.wRoll_MI * r.wRewardsRateMI)) / @sBase, 0) AS wTotExDefRewards,

			-- comm
			(s.wRoll_C * r.wCommRateC) / @sBase AS wTotDefCommC,
			(s.wRoll_S * r.wCommRateS) / @sBase AS wTotDefCommS,
			(s.wRoll_I * r.wCommRateI) / @sBase AS wTotDefCommI,
			(s.wRoll_CI * r.wCommRateCI) / @sBase AS wTotDefCommCI,
			(s.wRoll_MI * r.wCommRateMI) / @sBase AS wTotDefCommMI,
			r.wCommRateC,
			r.wCommRateS,
			r.wCommRateI,
			r.wCommRateCI,
			r.wCommRateMI,

			-- drink
			(s.wRoll_C * r.wDrinkRateC) / @sBase AS wTotDefDrinkC,
			(s.wRoll_S * r.wDrinkRateS) / @sBase AS wTotDefDrinkS,
			(s.wRoll_I * r.wDrinkRateI) / @sBase AS wTotDefDrinkI,
			(s.wRoll_CI * r.wDrinkRateCI) / @sBase AS wTotDefDrinkCI,
			(s.wRoll_MI * r.wDrinkRateMI) / @sBase AS wTotDefDrinkMI,
			r.wDrinkRateC,
			r.wDrinkRateS,
			r.wDrinkRateI,
			r.wDrinkRateCI,
			r.wDrinkRateMI,

			-- Rewards
			(s.wRoll_C * r.wRewardsRateC) / @sBase AS wTotDefRewardsC,
			(s.wRoll_S * r.wRewardsRateS) / @sBase AS wTotDefRewardsS,
			(s.wRoll_I * r.wRewardsRateI) / @sBase AS wTotDefRewardsI,
			(s.wRoll_CI * r.wRewardsRateCI) / @sBase AS wTotDefRewardsCI,
			(s.wRoll_MI * r.wRewardsRateMI) / @sBase AS wTotDefRewardsMI,
			r.wRewardsRateC,
			r.wRewardsRateS,
			r.wRewardsRateI,
			r.wRewardsRateCI,
			r.wRewardsRateMI
		FROM #sAgentRoll_Comp s  
		LEFT JOIN #sCurrList u
			ON u.wCurr =  s.wCurr 
		INNER JOIN #sDefCommRate_Comp r
			ON r.wCompNo = s.wCompNo  
			AND r.wCageCodeIn = s.wCageCodeIn
			AND (r.wPlayType = '' OR s.wPlayType = r.wPlayType)
			AND (r.wChipCode = '' OR  r.wChipCode = s.wChipCode ) AND (r.wCurr = '' OR r.wCurr = s.wCurr)
		),
	TmpMthEndDefCommTotal
	AS (
		SELECT s.wCompNo,
			s.wCageCodeIn,
			s.wPlayType,
			s.wChipCode,
			s.wCurr,
			isnull(s.wShowType, '') AS wShowType,
			ISNULL(s.wCustType,'N') AS wCustType,

			sum(s.wTotDefComm) AS wTotDefComm,
			sum(s.wTotDefDrink) AS wTotDefDrink,
			sum(s.wTotDefRewards) AS wTotDefRewards,
			sum(s.wTotExDefComm) AS wTotExDefComm,
			sum(s.wTotExDefDrink) AS wTotExDefDrink,
			sum(s.wTotExDefRewards) AS wTotExDefRewards,

			-- comm
			sum(s.wTotDefCommC) AS wTotDefCommC,
			sum(s.wTotDefCommS) AS wTotDefCommS,
			sum(s.wTotDefCommI) AS wTotDefCommI,
			sum(s.wTotDefCommCI) AS wTotDefCommCI,
			sum(s.wTotDefCommMI) AS wTotDefCommMI,
			max(s.wCommRateC) AS wCommRateC,
			max(s.wCommRateS) AS wCommRateS,
			max(s.wCommRateI) AS wCommRateI,
			max(s.wCommRateCI) AS wCommRateCI,
			max(s.wCommRateMI) AS wCommRateMI,
			(sum(s.wTotExDefComm) - sum(s.wTotDefComm)) AS wCommExDiff,

			-- drink
			sum(s.wTotDefDrinkC) AS wTotDefDrinkC,
			sum(s.wTotDefDrinkS) AS wTotDefDrinkS,
			sum(s.wTotDefDrinkI) AS wTotDefDrinkI,
			sum(s.wTotDefDrinkCI) AS wTotDefDrinkCI,
			sum(s.wTotDefDrinkMI) AS wTotDefDrinkMI,
			max(s.wDrinkRateC) AS wDrinkRateC,
			max(s.wDrinkRateS) AS wDrinkRateS,
			max(s.wDrinkRateI) AS wDrinkRateI,
			max(s.wDrinkRateCI) AS wDrinkRateCI,
			max(s.wDrinkRateMI) AS wDrinkRateMI,
			(sum(s.wTotExDefDrink) - sum(s.wTotDefDrink)) AS wDrinkExDiff,

			-- Rewards
			sum(s.wTotDefRewardsC) AS wTotDefRewardsC,
			sum(s.wTotDefRewardsS) AS wTotDefRewardsS,
			sum(s.wTotDefRewardsI) AS wTotDefRewardsI,
			sum(s.wTotDefRewardsCI) AS wTotDefRewardsCI,
			sum(s.wTotDefRewardsMI) AS wTotDefRewardsMI,
			max(s.wRewardsRateC) AS wRewardsRateC,
			max(s.wRewardsRateS) AS wRewardsRateS,
			max(s.wRewardsRateI) AS wRewardsRateI,
			max(s.wRewardsRateCI) AS wRewardsRateCI,
			max(s.wRewardsRateMI) AS wRewardsRateMI,
			(sum(s.wTotExDefRewards) - sum(s.wTotDefRewards)) AS wRewardsExDiff
		FROM TmpMthEndDefComm s
		GROUP BY s.wCompNo,s.wCageCodeIn,s.wPlayType,s.wChipCode,s.wCurr,s.wShowType,s.wCustType)
		-- Get Month End Commission
		
	,TmpMthEndRolling
	AS (
		SELECT d.wSettleCompNo AS wCompNo,	
			d.wSettleCageCodeIn AS wCageCodeIn,
			d.wPlayType,
			d.wChipCode,
			d.wCurrCode,
			isnull(d.wShowType, '') AS wShowType,
			ISNULL(d.wCustType,'N') AS wCustType,
			sum(wC_Roll + wS_Roll + wI_Roll + wCI_Roll + wMI_Roll) / @sBase AS wTotRoll
		FROM #sSettleTranDtl d
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = d.wAgentCodeIn
		WHERE wYearMth = @pYearMth
			AND wTranType = 'D'
			AND d.wAgentCodeIn = d.wDnAgentCodeIn
			AND d.wBonusType != 'BONUS'
			AND (d.wSettleLineGrp = @pLineGrp)
			AND (
				(
					@pLineGrp = ''
					AND isnull(m.wLineGrp, '') NOT IN (
						SELECT wLineGrp
						FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
						WHERE wLineGrp != ''
						)
					AND isnull(m.wViewGrp, '') NOT IN (
						SELECT wLineGrp
						FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp)
						WHERE wLineGrp != ''
						)
					)
				OR (
					@pLineGrp != ''
					AND (
						m.wLineGrp = @pLineGrp
						OR m.wViewGrp = @pLineGrp
						)
					)
				)
			AND (
				@pCompNo = 0
				OR d.wSettleCompNo = @pCompNo
				)
			AND d.wIsRewards = 'N'
		GROUP BY d.wSettleCompNo,d.wSettleCageCodeIn,d.wPlayType,d.wChipCode,d.wCurrCode,isnull(d.wShowType, ''),ISNULL(d.wCustType,'N') 
		)
		-- Sum all Different Rate 's Commission Different
		,
	TmpDiffRateCommList
	AS (
		SELECT wCompNo,wCageCodeIn,wCurr,wPlayType,wChipCode,isnull(wShowType, '') AS wShowType,
			ISNULL(wCustType,'N') AS wCustType,
			isnull(SUM(wCommDiff), 0) AS wDiffRateComm,
			ISNULL(SUM(wDrinkDiff), 0) AS wDiffRateDrink,
			ISNULL(SUM(wRewardsDiff), 0) AS wDiffRateRewards
		FROM #sDiffCommList
		WHERE wReportType = 'rRate_DiffList'
		GROUP BY wCompNo,wCageCodeIn,wCurr,wPlayType,wChipCode,wShowType,wCustType
		)

	-- Compare Month End Commission with Default Commission 
	-- wCommExDiff (其他貨幣差額)
	INSERT INTO #sDiffCommList (
		wReportType,
		wCS_CompNo,
		wCS_CageCodeIn,
		wCS_CompCName,
		WCS_CName,
		wCurr,
		wCS_TotRoll,

		-- comm
		wCS_TotComm,
		wCS_CommExDiff,
		wCS_DiffRateComm,
		wCS_TotDefComm,
		wCS_CommDiff,
		wCS_CommRateC,
		wCS_CommRateS,
		wCS_CommRateI,
		wCS_CommRateCI,
		wCS_CommRateMI,
		wCS_TotDefCommC,
		wCS_TotDefCommS,
		wCS_TotDefCommI,
		wCS_TotDefCommCI,
		wCS_TotDefCommMI,
		wCS_C_Comm,
		wCS_S_Comm,
		wCS_I_Comm,
		wCS_CI_Comm,
		wCS_MI_Comm,

		-- drink
		wCS_TotDrink,
		wCS_DrinkExDiff,
		wCS_DiffRateDrink,
		wCS_TotDefDrink,
		wCS_DrinkDiff,
		wCS_DrinkRateC,
		wCS_DrinkRateS,
		wCS_DrinkRateI,
		wCS_DrinkRateCI,
		wCS_DrinkRateMI,
		wCS_TotDefDrinkC,
		wCS_TotDefDrinkS,
		wCS_TotDefDrinkI,
		wCS_TotDefDrinkCI,
		wCS_TotDefDrinkMI,
		wCS_C_Drink,
		wCS_S_Drink,
		wCS_I_Drink,
		wCS_CI_Drink,
		wCS_MI_Drink,

		-- Rewards
		wCS_TotRewards,
		wCS_RewardsExDiff,
		wCS_DiffRateRewards,
		wCS_TotDefRewards,
		wCS_RewardsDiff,
		wCS_RewardsRateC,
		wCS_RewardsRateS,
		wCS_RewardsRateI,
		wCS_RewardsRateCI,
		wCS_RewardsRateMI,
		wCS_TotDefRewardsC,
		wCS_TotDefRewardsS,
		wCS_TotDefRewardsI,
		wCS_TotDefRewardsCI,
		wCS_TotDefRewardsMI,
		wCS_C_Rewards,
		wCS_S_Rewards,
		wCS_I_Rewards,
		wCS_CI_Rewards,
		wCS_MI_Rewards,

		wPlayType,
		wChipCode,
		wShowType,
		wCustType
		)
	SELECT 
		'rCompCommDiffSummary' AS wReportType,
		a.wCompNo,
		a.wCageCodeIn,
		a.wCompCName,
		a.wCageCName,
		a.wCurrCode,
		ISNULL(ad.wTotRoll, 0) AS wTotRoll,
		ISNULL(a.wTotComm, 0) AS wTotComm,
		dc.wCommExDiff,
		isnull(rd.wDiffRateComm, 0) AS wDiffRateComm,
		ISNULL(dc.wTotDefComm, 0) AS wTotDefComm,
		(isnull(a.wTotComm, 0) - (isnull(dc.wTotDefComm, 0) + isnull(dc.wCommExDiff, 0) + isnull(rd.wDiffRateComm, 0))) AS wCommDiff,
		dc.wCommRateC,
		dc.wCommRateS,
		dc.wCommRateI,
		dc.wCommRateCI,
		dc.wCommRateMI,
		dc.wTotDefCommC,
		dc.wTotDefCommS,
		dc.wTotDefCommI,
		dc.wTotDefCommCI,
		dc.wTotDefCommMI,
		a.wC_Comm,
		a.wS_Comm,
		a.wI_Comm,
		a.wCI_Comm,
		a.wMI_Comm,

		ISNULL(a.wTotDrink, 0) AS wTotDrink,
		dc.wDrinkExDiff,
		isnull(rd.wDiffRateDrink, 0) AS wDiffRateDrink,
		ISNULL(dc.wTotDefDrink, 0) AS wTotDefDrink,
		(isnull(a.wTotDrink, 0) - (isnull(dc.wTotDefDrink, 0) + isnull(dc.wDrinkExDiff, 0) + isnull(rd.wDiffRateDrink, 0))) AS wDrinkDiff,
		dc.wDrinkRateC,
		dc.wDrinkRateS,
		dc.wDrinkRateI,
		dc.wDrinkRateCI,
		dc.wDrinkRateMI,
		dc.wTotDefDrinkC,
		dc.wTotDefDrinkS,
		dc.wTotDefDrinkI,
		dc.wTotDefDrinkCI,
		dc.wTotDefDrinkMI,
		a.wC_Drink,
		a.wS_Drink,
		a.wI_Drink,
		a.wCI_Drink,
		a.wMI_Drink,

		ISNULL(a.wTotRewards, 0) AS wTotRewards,
		dc.wRewardsExDiff,
		isnull(rd.wDiffRateRewards, 0) AS wDiffRateRewards,
		ISNULL(dc.wTotDefRewards, 0) AS wTotDefRewards,
		(isnull(a.wTotRewards, 0) - (isnull(dc.wTotDefRewards, 0) + isnull(dc.wRewardsExDiff, 0) + isnull(rd.wDiffRateRewards, 0))) AS wRewardsDiff,
		dc.wRewardsRateC,
		dc.wRewardsRateS,
		dc.wRewardsRateI,
		dc.wRewardsRateCI,
		dc.wRewardsRateMI,
		dc.wTotDefRewardsC,
		dc.wTotDefRewardsS,
		dc.wTotDefRewardsI,
		dc.wTotDefRewardsCI,
		dc.wTotDefRewardsMI,
		a.wC_Rewards,
		a.wS_Rewards,
		a.wI_Rewards,
		a.wCI_Rewards,
		a.wMI_Rewards,

		a.wPlayType,
		a.wChipCode,
		a.wShowType,
		a.wCustType
	FROM #sTmpSettleTranDtlSum a
	LEFT JOIN TmpMthEndRolling ad
		ON ad.wCompNo = a.wCompNo 
		 AND ad.wCageCodeIn = a.wCageCodeIn
		 AND a.wShowType = ad.wShowType AND a.wCustType = ad.wCustType 
		 AND
			(
		 (a.wPlayType = ad.wPlayType AND a.wChipCode = ad.wChipCode AND a.wCurrCode = ad.wCurrCode))
	LEFT JOIN TmpMthEndDefCommTotal dc
		ON dc.wCompNo = a.wCompNo 
		AND dc.wCageCodeIn = a.wCageCodeIn
		AND a.wShowType = dc.wShowType AND a.wCustType = dc.wCustType
		AND
			(
				(dc.wCurr =a.wCurrCode AND a.wPlayType = dc.wPlayType AND a.wChipCode = dc.wChipCode )
				)
	LEFT JOIN TmpDiffRateCommList rd
		ON rd.wCompNo = a.wCompNo 
		AND rd.wCageCodeIn = a.wCageCodeIn
		AND a.wShowType = rd.wShowType AND a.wCustType = rd.wCustType
		AND
			(
				rd.wCurr =a.wCurrCode AND a.wPlayType = rd.wPlayType --AND a.wChipCode = rd.wChipCode )
				)
	ORDER BY a.wDrinkGrp,
		a.wSortSeq

		
	/*
			Select wSettleCompNo as wCompNo, c.wCName, c.wDrinkGrp, c.wSortSeq,
				SUM((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)) as wTotComm, 
				SUM(round(((wC_Comm+wS_Comm+wI_Comm+wCI_Comm) / u.wFxRateDivide),0)),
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
						And m.wLineGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
						And m.wViewGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
					  ) 
					 Or
					 (@pLineGrp != '' And (m.wLineGrp=@pLineGrp Or m.wViewGrp=@pLineGrp))
					)
				And (@pCompNo = 0 or c.wCompNo=@pCompNo)
				And c.wLocationGrp = @pLocationGrp				
			Group by s.wSettleCompNo, c.wCName, s.wDnAgentCodeIn, s.wCurrCode, s.wFxRateCurrToLocal , s.wFxRateDivideCurrToLocal, c.wDrinkGrp, c.wSortSeq
		*/
	-----------------------------------------------------------------------------------
	IF (@pIsShowResultInOneGrid = 'Y')
	BEGIN
		SELECT *,ml.wTitle as wPlayTypeName
		FROM #sDiffCommList sd
		LEFT JOIN mLookup ml on sd.wPlayType = ml.wCode  and ml.wType = 'PLAYTYPE'
	END
	ELSE
	BEGIN
		SELECT wReportType,
			wCName,
			wAgentCode_Old,
			wAgentCode,
			(CASE WHEN wRollTypeCode = 'C' THEN N'現金' 
				  WHEN wRollTypeCode = 'I' THEN 'IOU' 
				  WHEN wRollTypeCode = 'S' THEN N'股本' 
				  WHEN wRollTypeCode = 'CI' THEN N'公U' 
				  WHEN wRollTypeCode = 'MI' THEN N'月息' 
				  END) AS wRollTypeDesc,
			wPlayType,
			wChipCode,
			wCurr,
			wRolling,
			wDefCommRate,
			wCommRate,
			wDefComm,
			wComm,
			wCommDiff,

			wDefDrinkRate,
			wDrinkRate,
			wDefDrink,
			wDrink,
			wDrinkDiff,

			sd.wDefRewardsRate,
			sd.wRewardsRate,
			sd.wDefRewards,
			sd.wRewards,
			sd.wRewardsDiff,

			wCompNo,
			wCageCodeIn,
			wAgentCodeIn,
			ml.wTitle as wPlayTypeName
		FROM #sDiffCommList	sd
		LEFT JOIN mLookup ml on sd.wPlayType = ml.wCode  and ml.wType = 'PLAYTYPE'
		WHERE (
				@pShowDiffRateList = 'Y'
				AND wReportType = 'rRate_DiffList'
				)
			OR (
				@pShowDiffCommProblemList = 'Y'
				AND wReportType = 'rComm_DiffList'
				)
		ORDER BY wRid

		------------------------------------------------
		SELECT wCS_CompNo,
			wCS_CageCodeIn,
			wCS_CompCName,
			WCS_CName,
			wCurr,
			wCS_TotRoll,
			wCS_TotComm,
			wCS_CommExDiff,
			wCS_DiffRateComm,
			wCS_TotDefComm,
			wCS_CommDiff,
			wCS_CommRateC,
			wCS_CommRateS,
			wCS_CommRateI,
			wCS_CommRateCI,
			wCS_CommRateMI,
			wCS_TotDefCommC,
			wCS_TotDefCommS,
			wCS_TotDefCommI,
			wCS_TotDefCommCI,
			wCS_TotDefCommMI,
			wCS_C_Comm,
			wCS_S_Comm,
			wCS_I_Comm,
			wCS_CI_Comm,
			wCS_MI_Comm,

			wCS_TotDrink,
			wCS_DrinkExDiff,
			wCS_DiffRateDrink,
			wCS_TotDefDrink,
			wCS_DrinkDiff,
			wCS_DrinkRateC,
			wCS_DrinkRateS,
			wCS_DrinkRateI,
			wCS_DrinkRateCI,
			wCS_DrinkRateMI,
			wCS_TotDefDrinkC,
			wCS_TotDefDrinkS,
			wCS_TotDefDrinkI,
			wCS_TotDefDrinkCI,
			wCS_TotDefDrinkMI,
			wCS_C_Drink,
			wCS_S_Drink,
			wCS_I_Drink,
			wCS_CI_Drink,
			wCS_MI_Drink,

			wCS_TotRewards,
			wCS_RewardsExDiff,
			wCS_DiffRateRewards,
			wCS_TotDefRewards,
			wCS_RewardsDiff,
			wCS_RewardsRateC,
			wCS_RewardsRateS,
			wCS_RewardsRateI,
			wCS_RewardsRateCI,
			wCS_RewardsRateMI,
			wCS_TotDefRewardsC,
			wCS_TotDefRewardsS,
			wCS_TotDefRewardsI,
			wCS_TotDefRewardsCI,
			wCS_TotDefRewardsMI,
			wCS_C_Rewards,
			wCS_S_Rewards,
			wCS_I_Rewards,
			wCS_CI_Rewards,
			wCS_MI_Rewards
		FROM #sDiffCommList
		WHERE wReportType = 'rCompCommDiffSummary'
			------------------------------------------------
			--if (@pRateCheckList != '') begin
			--	 return;
			--end
	END

	/*
	-----------------------------------------------------------------------------------------------------
	/****** Use to check if commission 差額 have problem after deduct 與預設不同差額 ***/
		declare @pYearMth varchar(6)='201405'
	declare @pLineGrp nvarchar(10)=''
	declare @pLocationGrp varchar(15)='mac01'
	declare @pCompNo int=23
	Select s.wSettleCompNo as wCompNo, s.wDnAgentCodeIn, s.wCurrCode, s.wFxRateCurrToLocal, s.wFxRateDivideCurrToLocal, 
				max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) as wOrgRoll,
				max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) * s.wFxRateCurrToLocal/ s.wFxRateDivideCurrToLocal as wExRoll , 
				(max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) * 110/10000) as wDefOrgTotComm, 
				sum((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)) as wTotComm, 
				round(((max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) * s.wFxRateCurrToLocal/ s.wFxRateDivideCurrToLocal) * 110/10000),0) as wDefExTotComm, 
				sum((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)) - (max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) * 110/10000) as wExCommDiff, 
				sum((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)) -
					round(((max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) * s.wFxRateCurrToLocal/ s.wFxRateDivideCurrToLocal) * 110/10000),0)-
					(sum((wC_Comm+wS_Comm+wI_Comm+wCI_Comm)) - (max((wC_Roll+wS_Roll+wI_Roll+wCI_Roll)) * 110/10000)) as wCommDiff
			From eSettleTranDtl_TryRun s	
				Left Join mCompany c on c.wCompNo=s.wSettleCompNo
				Left Join mAgent m on m.wAgentCodeIn =s.wAgentCodeIn  
			Where s.wYearMth = @pYearMth and s.wTranType ='D'
				And ((@pLineGrp = '' 
						And m.wLineGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
						And m.wViewGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '')
					  ) 
					 Or
					 (@pLineGrp != '' And (m.wLineGrp=@pLineGrp Or m.wViewGrp=@pLineGrp))
					)
				And (@pCompNo = 0 or c.wCompNo=@pCompNo)
				And c.wLocationGrp = @pLocationGrp		
			Group by s.wSettleCompNo, s.wDnAgentCodeIn, s.wCurrCode, s.wFxRateCurrToLocal , s.wFxRateDivideCurrToLocal
			Order by s.wCurrCode	
	-----------------------------------------------------------------------------------------------------
	/****** Use to check commission setting at empty agent field if not balacne *******/
		;With TmpRollAgent as (
			Select t.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, SUM(rr.wRollRatio) as wRolling 
				From eRollTranDtl rd 
					inner join eRollTran t on t.wTranNo = rd.wTranNo
					inner join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID
					inner Join mAgent m on m.wAgentCodeIn = t.wAgentCodeIn 
				Where rd.wYear + rd.wMonth = '201302' 
					And m.wLineGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', '201302', @pLocationGrp) Where wLineGrp != '')
					And m.wViewGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', '201302', @pLocationGrp) Where wLineGrp != '')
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

	-----------------------------------------------------------------------------------------------------
	/****** Use to Check the rolling amount if not balance ***************/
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
						And m.wViewGrp Not In (Select wLineGrp from dbo.fnSettleExcludeLineGrp('', '201302', @pLocationGrp) Where wLineGrp != '')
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
	*/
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

	IF OBJECT_ID('tempdb..#sTmpSettleTranDtlSum') IS NOT NULL
		DROP TABLE #sExcludeRollingCurr
END
GO
