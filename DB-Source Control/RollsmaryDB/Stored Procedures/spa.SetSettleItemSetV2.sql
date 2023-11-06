SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSettleItemSetV2]
(
/*
	版面: 月結->佣金設定表V2--> Save, 參考spa.SetSettleItemSet， 參數改爲Json
	2019-07-31 17:34 OP#31524  Two way update commission setting(同步Sync到AgentProfileCommSet) ***s***
	2019-08-04 16:57:06 OP#31524 狀態改變時也要Sync Two way update commission setting(同步Sync到AgentProfileCommSet) ***s***
	2019-08-09 18:05:45 OP#31524 同步時Check Company Status='A', 否則Sync到佣金設定時會有Error ***s***
	2020-04-15 OP#29498 佣金設定表V2,  eSettleItemSetV2 不再分wChipCode，wPlayType
*/
	@pJson	    NVARCHAR(MAX),
	@pRowCompNo INT = 0,
	@pLineGrp NVARCHAR(20) = '',
	@pUpdBy BIGINT = 0,
	@pRtnRecRID BIGINT OUTPUT,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eSettleItemSet', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0
	    --@sDocHandle				INT
	        
	DECLARE @sRtnSettleItemList TABLE (
	    RowID					BIGINT
		,wItemSetCodeIn			VARCHAR(14)
		,wCompNo				INT
		,wPeriodCodeIn			VARCHAR(14)
		--OP#29498 ,wChipCode				VARCHAR(10)
		,wSettleType			VARCHAR(10)
		,wType					VARCHAR(5)
		,wAgentCodeIn			VARCHAR(14)
		,wCompCodeIn			VARCHAR(10)
		,wAgentCodeIn01			VARCHAR(14)
		,wAgentCodeIn02			VARCHAR(14)
		,wAgentCodeIn03			VARCHAR(14)
		,wAgentCodeIn04			VARCHAR(14)
		,wAgentCodeIn05			VARCHAR(14)
		,wAgentCodeIn06			VARCHAR(14)
		,wAgentCodeIn07			VARCHAR(14)
		,wAgentCodeIn08			VARCHAR(14)
		,wAgentCodeIn09			VARCHAR(14)
		,wAgentCodeIn10			VARCHAR(14)
		,wIntroducerCodeIn01	VARCHAR(14)
		,wIntroducerCodeIn02	VARCHAR(14)
		,wRollTypeCode			VARCHAR(5)
		,wCompCommRate			NUMERIC(18, 4)
		,wCommRate01			NUMERIC(18, 4)
		,wCommRate02			NUMERIC(18, 4)
		,wCommRate03			NUMERIC(18, 4)
		,wCommRate04			NUMERIC(18, 4)
		,wCommRate05			NUMERIC(18, 4)
		,wCommRate06			NUMERIC(18, 4)
		,wCommRate07			NUMERIC(18, 4)
		,wCommRate08			NUMERIC(18, 4)
		,wCommRate09			NUMERIC(18, 4)
		,wCommRate10			NUMERIC(18, 4)
		,wIntroCommRate01		NUMERIC(18, 4)
		,wIntroCommRate02		NUMERIC(18, 4)
		,wCompDrinkRate			NUMERIC(18, 4)
		,wDrinkRate01			NUMERIC(18, 4)
		,wDrinkRate02			NUMERIC(18, 4)
		,wDrinkRate03			NUMERIC(18, 4)
		,wDrinkRate04			NUMERIC(18, 4)
		,wDrinkRate05			NUMERIC(18, 4)
		,wDrinkRate06			NUMERIC(18, 4)
		,wDrinkRate07			NUMERIC(18, 4)
		,wDrinkRate08			NUMERIC(18, 4)
		,wDrinkRate09			NUMERIC(18, 4)
		,wDrinkRate10			NUMERIC(18, 4)
		,wIntroDrinkRate01		NUMERIC(18, 4)
		,wIntroDrinkRate02		NUMERIC(18, 4)
		,wStatus				CHAR(1)
		,wUpdBy					BIGINT
		,wUpdDt					DATETIME
		,wDrinkToCashRate		NUMERIC(18, 4)
		,wDrinkPeriod			INT
		,wDrinkStatus			CHAR(1)
		,wUpdBy_Drink			BIGINT
		,wUpdDt_Drink			DATETIME
		,wEffectYearMth			VARCHAR(6)
		,wExpireYearMth			VARCHAR(6)
		,wDrinkToCashRate_Share NUMERIC(18, 4)
		,wLineGrp				NVARCHAR(10)
		,wAgentLevel01			INT
		,wAgentLevel02			INT
		,wAgentLevel03			INT
		,wAgentLevel04			INT
		,wAgentLevel05			INT
		,wAgentLevel06			INT
		,wAgentLevel07			INT
		,wAgentLevel08			INT
		,wAgentLevel09			INT
		,wAgentLevel10			INT
		,wCurrCode				VARCHAR(3)
		,wFxRate				NUMERIC(12,6)
		,wSettleCurrCode		VARCHAR(3)
		,wRemark				NVARCHAR(100)
		--OP#29498 ,wPlayType				VARCHAR(10)
		,wCageCodeIn			VARCHAR(14)
		,wOrgRowID				BIGINT
		,wRewardsCodeIn01		VARCHAR(14)
		,wRewardsCommRate01		NUMERIC(18, 4)
		,wRewardsDrinkRate01	NUMERIC(18, 4)
	)
	--select * from @sRtnSettleItemList return;
	
	CREATE TABLE #settleItemTemp (
		RowID					BIGINT
		,wItemSetCodeIn			VARCHAR(14)
		,wCompNo				INT
		,wPeriodCodeIn			VARCHAR(14)
		--OP#29498 ,wChipCode				VARCHAR(10)
		,wSettleType			VARCHAR(10)
		,wType					VARCHAR(5)
		,wAgentCodeIn			VARCHAR(14)
		,wCompCodeIn			VARCHAR(10)
		,wAgentCodeIn01			VARCHAR(14)
		,wAgentCodeIn02			VARCHAR(14)
		,wAgentCodeIn03			VARCHAR(14)
		,wAgentCodeIn04			VARCHAR(14)
		,wAgentCodeIn05			VARCHAR(14)
		,wAgentCodeIn06			VARCHAR(14)
		,wAgentCodeIn07			VARCHAR(14)
		,wAgentCodeIn08			VARCHAR(14)
		,wAgentCodeIn09			VARCHAR(14)
		,wAgentCodeIn10			VARCHAR(14)
		,wIntroducerCodeIn01	VARCHAR(14)
		,wIntroducerCodeIn02	VARCHAR(14)
		,wRollTypeCode			VARCHAR(5)
		,wCompCommRate			NUMERIC(18, 4)
		,wCommRate01			NUMERIC(18, 4)
		,wCommRate02			NUMERIC(18, 4)
		,wCommRate03			NUMERIC(18, 4)
		,wCommRate04			NUMERIC(18, 4)
		,wCommRate05			NUMERIC(18, 4)
		,wCommRate06			NUMERIC(18, 4)
		,wCommRate07			NUMERIC(18, 4)
		,wCommRate08			NUMERIC(18, 4)
		,wCommRate09			NUMERIC(18, 4)
		,wCommRate10			NUMERIC(18, 4)
		,wIntroCommRate01		NUMERIC(18, 4)
		,wIntroCommRate02		NUMERIC(18, 4)
		,wCompDrinkRate			NUMERIC(18, 4)
		,wDrinkRate01			NUMERIC(18, 4)
		,wDrinkRate02			NUMERIC(18, 4)
		,wDrinkRate03			NUMERIC(18, 4)
		,wDrinkRate04			NUMERIC(18, 4)
		,wDrinkRate05			NUMERIC(18, 4)
		,wDrinkRate06			NUMERIC(18, 4)
		,wDrinkRate07			NUMERIC(18, 4)
		,wDrinkRate08			NUMERIC(18, 4)
		,wDrinkRate09			NUMERIC(18, 4)
		,wDrinkRate10			NUMERIC(18, 4)
		,wIntroDrinkRate01		NUMERIC(18, 4)
		,wIntroDrinkRate02		NUMERIC(18, 4)
		,wStatus				CHAR(1)
		,wUpdBy					BIGINT
		,wUpdDt					DATETIME
		,wDrinkToCashRate		NUMERIC(18, 4)
		,wDrinkPeriod			INT
		,wDrinkStatus			CHAR(1)
		,wUpdBy_Drink			BIGINT
		,wUpdDt_Drink			DATETIME
		,wEffectYearMth			VARCHAR(6)
		,wExpireYearMth			VARCHAR(6)
		,wDrinkToCashRate_Share NUMERIC(18, 4)
		,wLineGrp				NVARCHAR(10)
		,wAgentLevel01			INT
		,wAgentLevel02			INT
		,wAgentLevel03			INT
		,wAgentLevel04			INT
		,wAgentLevel05			INT
		,wAgentLevel06			INT
		,wAgentLevel07			INT
		,wAgentLevel08			INT
		,wAgentLevel09			INT
		,wAgentLevel10			INT
		,wCurrCode				VARCHAR(3)
		,wFxRate				NUMERIC(12,6)
		,wSettleCurrCode		VARCHAR(3)
		,wRemark				NVARCHAR(100)
		--OP#29498 ,wPlayType				VARCHAR(10)
		,wCageCodeIn			VARCHAR(14)
		,wRewardsCodeIn01		VARCHAR(14)
		,wRewardsCommRate01		NUMERIC(18, 4)
		,wRewardsDrinkRate01	NUMERIC(18, 4)
	);

	CREATE TABLE #prvSettleItemTemp (
		RowID					BIGINT
		,wItemSetCodeIn			VARCHAR(14)
		,wCompNo				INT
		,wPeriodCodeIn			VARCHAR(14)
		--OP#29498 ,wChipCode				VARCHAR(10)
		,wSettleType			VARCHAR(10)
		,wType					VARCHAR(5)
		,wAgentCodeIn			VARCHAR(14)
		,wCompCodeIn			VARCHAR(10)
		,wAgentCodeIn01			VARCHAR(14)
		,wAgentCodeIn02			VARCHAR(14)
		,wAgentCodeIn03			VARCHAR(14)
		,wAgentCodeIn04			VARCHAR(14)
		,wAgentCodeIn05			VARCHAR(14)
		,wAgentCodeIn06			VARCHAR(14)
		,wAgentCodeIn07			VARCHAR(14)
		,wAgentCodeIn08			VARCHAR(14)
		,wAgentCodeIn09			VARCHAR(14)
		,wAgentCodeIn10			VARCHAR(14)
		,wIntroducerCodeIn01	VARCHAR(14)
		,wIntroducerCodeIn02	VARCHAR(14)
		,wRollTypeCode			VARCHAR(5)
		,wCompCommRate			NUMERIC(18, 4)
		,wCommRate01			NUMERIC(18, 4)
		,wCommRate02			NUMERIC(18, 4)
		,wCommRate03			NUMERIC(18, 4)
		,wCommRate04			NUMERIC(18, 4)
		,wCommRate05			NUMERIC(18, 4)
		,wCommRate06			NUMERIC(18, 4)
		,wCommRate07			NUMERIC(18, 4)
		,wCommRate08			NUMERIC(18, 4)
		,wCommRate09			NUMERIC(18, 4)
		,wCommRate10			NUMERIC(18, 4)
		,wIntroCommRate01		NUMERIC(18, 4)
		,wIntroCommRate02		NUMERIC(18, 4)
		,wCompDrinkRate			NUMERIC(18, 4)
		,wDrinkRate01			NUMERIC(18, 4)
		,wDrinkRate02			NUMERIC(18, 4)
		,wDrinkRate03			NUMERIC(18, 4)
		,wDrinkRate04			NUMERIC(18, 4)
		,wDrinkRate05			NUMERIC(18, 4)
		,wDrinkRate06			NUMERIC(18, 4)
		,wDrinkRate07			NUMERIC(18, 4)
		,wDrinkRate08			NUMERIC(18, 4)
		,wDrinkRate09			NUMERIC(18, 4)
		,wDrinkRate10			NUMERIC(18, 4)
		,wIntroDrinkRate01		NUMERIC(18, 4)
		,wIntroDrinkRate02		NUMERIC(18, 4)
		,wStatus				CHAR(1)
		,wUpdBy					BIGINT
		,wUpdDt					DATETIME
		,wDrinkToCashRate		NUMERIC(18, 4)
		,wDrinkPeriod			INT
		,wDrinkStatus			CHAR(1)
		,wUpdBy_Drink			BIGINT
		,wUpdDt_Drink			DATETIME
		,wEffectYearMth			VARCHAR(6)
		,wExpireYearMth			VARCHAR(6)
		,wDrinkToCashRate_Share NUMERIC(18, 4)
		,wLineGrp				NVARCHAR(10)
		,wAgentLevel01			INT
		,wAgentLevel02			INT
		,wAgentLevel03			INT
		,wAgentLevel04			INT
		,wAgentLevel05			INT
		,wAgentLevel06			INT
		,wAgentLevel07			INT
		,wAgentLevel08			INT
		,wAgentLevel09			INT
		,wAgentLevel10			INT
		,wCurrCode				VARCHAR(3)
		,wFxRate				NUMERIC(12,6)
		,wSettleCurrCode		VARCHAR(3)
		,wRemark				NVARCHAR(100)
		--OP#29498 ,wPlayType				VARCHAR(10)
		,wCageCodeIn			VARCHAR(14)
		,wRewardsCodeIn01		VARCHAR(14)
		,wRewardsCommRate01		NUMERIC(18, 4)
		,wRewardsDrinkRate01	NUMERIC(18, 4)
	);

	CREATE TABLE #changeLstTemp (
		RowID					BIGINT
		,wItemSetCodeIn			VARCHAR(14)
		,wCompNo				INT
		,wPeriodCodeIn			VARCHAR(14)
		--OP#29498,wChipCode				VARCHAR(10)
		,wSettleType			VARCHAR(10)
		,wType					VARCHAR(5)
		,wAgentCodeIn			VARCHAR(14)
		,wCompCodeIn			VARCHAR(10)
		,wAgentCodeIn01			VARCHAR(14)
		,wAgentCodeIn02			VARCHAR(14)
		,wAgentCodeIn03			VARCHAR(14)
		,wAgentCodeIn04			VARCHAR(14)
		,wAgentCodeIn05			VARCHAR(14)
		,wAgentCodeIn06			VARCHAR(14)
		,wAgentCodeIn07			VARCHAR(14)
		,wAgentCodeIn08			VARCHAR(14)
		,wAgentCodeIn09			VARCHAR(14)
		,wAgentCodeIn10			VARCHAR(14)
		,wIntroducerCodeIn01	VARCHAR(14)
		,wIntroducerCodeIn02	VARCHAR(14)
		,wRollTypeCode			VARCHAR(5)
		,wCompCommRate			NUMERIC(18, 4)
		,wCommRate01			NUMERIC(18, 4)
		,wCommRate02			NUMERIC(18, 4)
		,wCommRate03			NUMERIC(18, 4)
		,wCommRate04			NUMERIC(18, 4)
		,wCommRate05			NUMERIC(18, 4)
		,wCommRate06			NUMERIC(18, 4)
		,wCommRate07			NUMERIC(18, 4)
		,wCommRate08			NUMERIC(18, 4)
		,wCommRate09			NUMERIC(18, 4)
		,wCommRate10			NUMERIC(18, 4)
		,wIntroCommRate01		NUMERIC(18, 4)
		,wIntroCommRate02		NUMERIC(18, 4)
		,wCompDrinkRate			NUMERIC(18, 4)
		,wDrinkRate01			NUMERIC(18, 4)
		,wDrinkRate02			NUMERIC(18, 4)
		,wDrinkRate03			NUMERIC(18, 4)
		,wDrinkRate04			NUMERIC(18, 4)
		,wDrinkRate05			NUMERIC(18, 4)
		,wDrinkRate06			NUMERIC(18, 4)
		,wDrinkRate07			NUMERIC(18, 4)
		,wDrinkRate08			NUMERIC(18, 4)
		,wDrinkRate09			NUMERIC(18, 4)
		,wDrinkRate10			NUMERIC(18, 4)
		,wIntroDrinkRate01		NUMERIC(18, 4)
		,wIntroDrinkRate02		NUMERIC(18, 4)
		,wStatus				CHAR(1)
		,wUpdBy					BIGINT
		,wUpdDt					DATETIME
		,wDrinkToCashRate		NUMERIC(18, 4)
		,wDrinkPeriod			INT
		,wDrinkStatus			CHAR(1)
		,wUpdBy_Drink			BIGINT
		,wUpdDt_Drink			DATETIME
		,wEffectYearMth			VARCHAR(6)
		,wExpireYearMth			VARCHAR(6)
		,wDrinkToCashRate_Share NUMERIC(18, 4)
		,wLineGrp				NVARCHAR(10)
		,wAgentLevel01			INT
		,wAgentLevel02			INT
		,wAgentLevel03			INT
		,wAgentLevel04			INT
		,wAgentLevel05			INT
		,wAgentLevel06			INT
		,wAgentLevel07			INT
		,wAgentLevel08			INT
		,wAgentLevel09			INT
		,wAgentLevel10			INT
		,wCurrCode				VARCHAR(3)
		,wFxRate				NUMERIC(12,6)
		,wSettleCurrCode		VARCHAR(3)
		,wRemark				NVARCHAR(100)
		--OP#29498 ,wPlayType				VARCHAR(10)
		,wCageCodeIn			VARCHAR(14)
		,wRewardsCodeIn01		VARCHAR(14)
		,wRewardsCommRate01		NUMERIC(18, 4)
		,wRewardsDrinkRate01	NUMERIC(18, 4)
	);

	CREATE TABLE #compLineGrpRecTemp (
		RowID INT
		,wCompNo INT
		,wLineGrp NVARCHAR(10)
		,wEffectYearMth VARCHAR(6)
		,wExpireYearMth VARCHAR(6)
		,wSettleExcludeLineGrp NVARCHAR(40)
		,wSettleSetCopyTo NVARCHAR(100)
		,wInstantComm NUMERIC(18, 4)
		,wHaveCounter SMALLINT
		,wCounterExcludeLineGrp NVARCHAR(20)
		,wSwitchSiteTo VARCHAR(40)
		,wLineGrpCompCName NVARCHAR(40)
		,wPlaceExcludeLineGrp NVARCHAR(20)
		,wLineGrpCompEName NVARCHAR(50)
	);

	CREATE TABLE #oldLevelRecTemp (
		RowID BIGINT
		,wAgentCodeIn varchar(14)
		,wLvlAgentCodeIn varchar(14)
		,wAgentLevel INT
		,wType VARCHAR(6)
		,wEffectYearMth VARCHAR(6)
		,wExpireYearMth VARCHAR(6)
		,wIsShareGrp CHAR(1)
		,wShareLevel INT
	);

	CREATE TABLE #copyCompNoLstTemp (
		wType NVARCHAR(20)
		,wCompNo INT
	);

	--2019-07-31 17:34 OP#31524  Two way update commission setting(同步Sync到AgentProfileCommSet)
	CREATE TABLE #sAgentProfileCommSet_SetSettleItemSet (
		AgentCodeIn VARCHAR(14),
		RollTypeGroup VARCHAR(10),
		LocationGrp VARCHAR(15),
		CompNo INT,
		CageCodeIn VARCHAR(14),
		CurrCode VARCHAR(3),
		CommRate NUMERIC(18,4),
		HavePoint VARCHAR(1)
	);
	--用於Check股東佣金Value有沒改,跟@sRtnSettleItemList對比, 因爲@sRtnSettleItemList就是取得最新的
	CREATE TABLE #settleItemOrg_SetSettleItemSet (
		RowID					BIGINT
		,wItemSetCodeIn			VARCHAR(14)
		,wCompNo				INT
		,wPeriodCodeIn			VARCHAR(14)
		--OP#29498,wChipCode				VARCHAR(10)
		,wSettleType			VARCHAR(10)
		,wType					VARCHAR(5)
		,wAgentCodeIn			VARCHAR(14)
		,wCompCodeIn			VARCHAR(10)
		,wAgentCodeIn01			VARCHAR(14)
		,wAgentCodeIn02			VARCHAR(14)
		,wAgentCodeIn03			VARCHAR(14)
		,wAgentCodeIn04			VARCHAR(14)
		,wAgentCodeIn05			VARCHAR(14)
		,wAgentCodeIn06			VARCHAR(14)
		,wAgentCodeIn07			VARCHAR(14)
		,wAgentCodeIn08			VARCHAR(14)
		,wAgentCodeIn09			VARCHAR(14)
		,wAgentCodeIn10			VARCHAR(14)
		,wIntroducerCodeIn01	VARCHAR(14)
		,wIntroducerCodeIn02	VARCHAR(14)
		,wRollTypeCode			VARCHAR(5)
		,wCompCommRate			NUMERIC(18, 4)
		,wCommRate01			NUMERIC(18, 4)
		,wCommRate02			NUMERIC(18, 4)
		,wCommRate03			NUMERIC(18, 4)
		,wCommRate04			NUMERIC(18, 4)
		,wCommRate05			NUMERIC(18, 4)
		,wCommRate06			NUMERIC(18, 4)
		,wCommRate07			NUMERIC(18, 4)
		,wCommRate08			NUMERIC(18, 4)
		,wCommRate09			NUMERIC(18, 4)
		,wCommRate10			NUMERIC(18, 4)
		,wIntroCommRate01		NUMERIC(18, 4)
		,wIntroCommRate02		NUMERIC(18, 4)
		,wCompDrinkRate			NUMERIC(18, 4)
		,wDrinkRate01			NUMERIC(18, 4)
		,wDrinkRate02			NUMERIC(18, 4)
		,wDrinkRate03			NUMERIC(18, 4)
		,wDrinkRate04			NUMERIC(18, 4)
		,wDrinkRate05			NUMERIC(18, 4)
		,wDrinkRate06			NUMERIC(18, 4)
		,wDrinkRate07			NUMERIC(18, 4)
		,wDrinkRate08			NUMERIC(18, 4)
		,wDrinkRate09			NUMERIC(18, 4)
		,wDrinkRate10			NUMERIC(18, 4)
		,wIntroDrinkRate01		NUMERIC(18, 4)
		,wIntroDrinkRate02		NUMERIC(18, 4)
		,wStatus				CHAR(1)
		,wUpdBy					BIGINT
		,wUpdDt					DATETIME
		,wDrinkToCashRate		NUMERIC(18, 4)
		,wDrinkPeriod			INT
		,wDrinkStatus			CHAR(1)
		,wUpdBy_Drink			BIGINT
		,wUpdDt_Drink			DATETIME
		,wEffectYearMth			VARCHAR(6)
		,wExpireYearMth			VARCHAR(6)
		,wDrinkToCashRate_Share NUMERIC(18, 4)
		,wLineGrp				NVARCHAR(10)
		,wAgentLevel01			INT
		,wAgentLevel02			INT
		,wAgentLevel03			INT
		,wAgentLevel04			INT
		,wAgentLevel05			INT
		,wAgentLevel06			INT
		,wAgentLevel07			INT
		,wAgentLevel08			INT
		,wAgentLevel09			INT
		,wAgentLevel10			INT
		,wCurrCode				VARCHAR(3)
		,wFxRate				NUMERIC(12,6)
		,wSettleCurrCode		VARCHAR(3)
		,wRemark				NVARCHAR(100)
		--OP#29498 ,wPlayType				VARCHAR(10)
		,wCageCodeIn			VARCHAR(14)
		,wRewardsCodeIn01		VARCHAR(14)
		,wRewardsCommRate01		NUMERIC(18, 4)
		,wRewardsDrinkRate01	NUMERIC(18, 4)
	);

	CREATE TABLE #sSettleItemList_Ag_SetSettleItemSet(
		RowID					BIGINT
		,wItemSetCodeIn			VARCHAR(14)
		,wCompNo				INT
		,wPeriodCodeIn			VARCHAR(14)
		--OP#29498,wChipCode				VARCHAR(10)
		,wSettleType			VARCHAR(10)
		,wType					VARCHAR(5)
		,wAgentCodeIn			VARCHAR(14)
		,wCompCodeIn			VARCHAR(10)
		,wAgentCodeIn01			VARCHAR(14)
		,wAgentCodeIn02			VARCHAR(14)
		,wAgentCodeIn03			VARCHAR(14)
		,wAgentCodeIn04			VARCHAR(14)
		,wAgentCodeIn05			VARCHAR(14)
		,wAgentCodeIn06			VARCHAR(14)
		,wAgentCodeIn07			VARCHAR(14)
		,wAgentCodeIn08			VARCHAR(14)
		,wAgentCodeIn09			VARCHAR(14)
		,wAgentCodeIn10			VARCHAR(14)
		,wIntroducerCodeIn01	VARCHAR(14)
		,wIntroducerCodeIn02	VARCHAR(14)
		,wRollTypeCode			VARCHAR(5)
		,wCompCommRate			NUMERIC(18, 4)
		,wCommRate01			NUMERIC(18, 4)
		,wCommRate02			NUMERIC(18, 4)
		,wCommRate03			NUMERIC(18, 4)
		,wCommRate04			NUMERIC(18, 4)
		,wCommRate05			NUMERIC(18, 4)
		,wCommRate06			NUMERIC(18, 4)
		,wCommRate07			NUMERIC(18, 4)
		,wCommRate08			NUMERIC(18, 4)
		,wCommRate09			NUMERIC(18, 4)
		,wCommRate10			NUMERIC(18, 4)
		,wIntroCommRate01		NUMERIC(18, 4)
		,wIntroCommRate02		NUMERIC(18, 4)
		,wCompDrinkRate			NUMERIC(18, 4)
		,wDrinkRate01			NUMERIC(18, 4)
		,wDrinkRate02			NUMERIC(18, 4)
		,wDrinkRate03			NUMERIC(18, 4)
		,wDrinkRate04			NUMERIC(18, 4)
		,wDrinkRate05			NUMERIC(18, 4)
		,wDrinkRate06			NUMERIC(18, 4)
		,wDrinkRate07			NUMERIC(18, 4)
		,wDrinkRate08			NUMERIC(18, 4)
		,wDrinkRate09			NUMERIC(18, 4)
		,wDrinkRate10			NUMERIC(18, 4)
		,wIntroDrinkRate01		NUMERIC(18, 4)
		,wIntroDrinkRate02		NUMERIC(18, 4)
		,wStatus				CHAR(1)
		,wUpdBy					BIGINT
		,wUpdDt					DATETIME
		,wDrinkToCashRate		NUMERIC(18, 4)
		,wDrinkPeriod			INT
		,wDrinkStatus			CHAR(1)
		,wUpdBy_Drink			BIGINT
		,wUpdDt_Drink			DATETIME
		,wEffectYearMth			VARCHAR(6)
		,wExpireYearMth			VARCHAR(6)
		,wDrinkToCashRate_Share NUMERIC(18, 4)
		,wLineGrp				NVARCHAR(10)
		,wAgentLevel01			INT
		,wAgentLevel02			INT
		,wAgentLevel03			INT
		,wAgentLevel04			INT
		,wAgentLevel05			INT
		,wAgentLevel06			INT
		,wAgentLevel07			INT
		,wAgentLevel08			INT
		,wAgentLevel09			INT
		,wAgentLevel10			INT
		,wCurrCode				VARCHAR(3)
		,wFxRate				NUMERIC(12,6)
		,wSettleCurrCode		VARCHAR(3)
		,wRemark				NVARCHAR(100)
		--OP#29498 ,wPlayType				VARCHAR(10)
		,wCageCodeIn			VARCHAR(14)
		,wRewardsCodeIn01		VARCHAR(14)
		,wRewardsCommRate01		NUMERIC(18, 4)
		,wRewardsDrinkRate01	NUMERIC(18, 4)
	);


	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	DECLARE @vPrintText NVARCHAR(50)
		DECLARE @sNow datetime2 = DATEADD(HOUR, 8, GETUTCDATE())
		DECLARE 
			@setRecCount INT
			,@setRecRowID BIGINT
			,@setRecwItemSetCodeIn VARCHAR(14)
			,@setRecwCompNo INT
			,@setRecwPeriodCodeIn VARCHAR(14)
			--OP#29498,@setRecwChipCode VARCHAR(10)
			,@setRecwSettleType VARCHAR(10)
			,@setRecwType VARCHAR(5)
			,@setRecwAgentCodeIn varchar(14)
			,@setRecwCompCodeIn VARCHAR(10)
			,@setRecwCurrCode VARCHAR(3)
			,@setRecwFxRate NUMERIC(18,4)
			,@setRecwAgentCodeIn01 varchar(14)
			,@setRecwAgentCodeIn02 varchar(14)
			,@setRecwAgentCodeIn03 varchar(14)
			,@setRecwAgentCodeIn04 varchar(14)
			,@setRecwAgentCodeIn05 varchar(14)
			,@setRecwAgentCodeIn06 varchar(14)
			,@setRecwAgentCodeIn07 varchar(14)
			,@setRecwAgentCodeIn08 varchar(14)
			,@setRecwAgentCodeIn09 varchar(14)
			,@setRecwAgentCodeIn10 varchar(14)
			,@setRecwIntroducerCodeIn01 varchar(14)
			,@setRecwIntroducerCodeIn02 varchar(14)
			,@setRecwRollTypeCode VARCHAR(5)
			,@setRecwCompCommRate NUMERIC(18, 4)
			,@setRecwCommRate01 NUMERIC(18, 4)
			,@setRecwCommRate02 NUMERIC(18, 4)
			,@setRecwCommRate03 NUMERIC(18, 4)
			,@setRecwCommRate04 NUMERIC(18, 4)
			,@setRecwCommRate05 NUMERIC(18, 4)
			,@setRecwCommRate06 NUMERIC(18, 4)
			,@setRecwCommRate07 NUMERIC(18, 4)
			,@setRecwCommRate08 NUMERIC(18, 4)
			,@setRecwCommRate09 NUMERIC(18, 4)
			,@setRecwCommRate10 NUMERIC(18, 4)
			,@setRecwIntroCommRate01 NUMERIC(18, 4)
			,@setRecwIntroCommRate02 NUMERIC(18, 4)
			,@setRecwCompDrinkRate NUMERIC(18, 4)
			,@setRecwDrinkRate01 NUMERIC(18, 4)
			,@setRecwDrinkRate02 NUMERIC(18, 4)
			,@setRecwDrinkRate03 NUMERIC(18, 4)
			,@setRecwDrinkRate04 NUMERIC(18, 4)
			,@setRecwDrinkRate05 NUMERIC(18, 4)
			,@setRecwDrinkRate06 NUMERIC(18, 4)
			,@setRecwDrinkRate07 NUMERIC(18, 4)
			,@setRecwDrinkRate08 NUMERIC(18, 4)
			,@setRecwDrinkRate09 NUMERIC(18, 4)
			,@setRecwDrinkRate10 NUMERIC(18, 4)
			,@setRecwIntroDrinkRate01 NUMERIC(18, 4)
			,@setRecwIntroDrinkRate02 NUMERIC(18, 4)
			,@setRecwStatus CHAR(1)
			,@setRecwUpdBy BIGINT
			,@setRecwUpdDt DATETIME
			,@setRecwDrinkToCashRate NUMERIC(18, 4)
			,@setRecwDrinkPeriod INT
			,@setRecwDrinkStatus CHAR(1)
			,@setRecwUpdBy_Drink BIGINT
			,@setRecwUpdDt_Drink DATETIME
			,@setRecwEffectYearMth VARCHAR(6)
			,@setRecwExpireYearMth VARCHAR(6)
			,@setRecwDrinkToCashRate_Share NUMERIC(18, 4)
			,@setRecwLineGrp NVARCHAR(10)
			,@setRecwAgentLevel01 INT
			,@setRecwAgentLevel02 INT
			,@setRecwAgentLevel03 INT
			,@setRecwAgentLevel04 INT
			,@setRecwAgentLevel05 INT
			,@setRecwAgentLevel06 INT
			,@setRecwAgentLevel07 INT
			,@setRecwAgentLevel08 INT
			,@setRecwAgentLevel09 INT
			,@setRecwAgentLevel10 INT			
			,@setRecwSettleCurrCode VARCHAR(3)
			,@setRecwRemark NVARCHAR(100)
			--OP#29498 ,@setRecwPlayType VARCHAR(10)
			,@setRecwCageCodeIn VARCHAR(14)
			,@setRecwRewardsCodeIn01 VARCHAR(14)
			,@setRecwRewardsCommRate01	NUMERIC(18, 4)
			,@setRecwRewardsDrinkRate01	NUMERIC(18, 4)

		DECLARE @cRowID BIGINT
			,@cwItemSetCodeIn VARCHAR(14)
			,@cwCompNo INT
			,@cwPeriodCodeIn VARCHAR(14)
			--OP#29498,@cwChipCode VARCHAR(10)
			,@cwSettleType VARCHAR(10)
			,@cwType VARCHAR(5)
			,@cwAgentCodeIn varchar(14)
			,@cwCompCodeIn VARCHAR(10)
			,@cwCurrCode VARCHAR(3)
			,@cwFxRate NUMERIC(12,6)
			,@cwAgentCodeIn01 varchar(14)
			,@cwAgentCodeIn02 varchar(14)
			,@cwAgentCodeIn03 varchar(14)
			,@cwAgentCodeIn04 varchar(14)
			,@cwAgentCodeIn05 varchar(14)
			,@cwAgentCodeIn06 varchar(14)
			,@cwAgentCodeIn07 varchar(14)
			,@cwAgentCodeIn08 varchar(14)
			,@cwAgentCodeIn09 varchar(14)
			,@cwAgentCodeIn10 varchar(14)
			,@cwIntroducerCodeIn01 varchar(14)
			,@cwIntroducerCodeIn02 varchar(14)
			,@cwRollTypeCode VARCHAR(5)
			,@cwCompCommRate NUMERIC(18, 4)
			,@cwCommRate01 NUMERIC(18, 4)
			,@cwCommRate02 NUMERIC(18, 4)
			,@cwCommRate03 NUMERIC(18, 4)
			,@cwCommRate04 NUMERIC(18, 4)
			,@cwCommRate05 NUMERIC(18, 4)
			,@cwCommRate06 NUMERIC(18, 4)
			,@cwCommRate07 NUMERIC(18, 4)
			,@cwCommRate08 NUMERIC(18, 4)
			,@cwCommRate09 NUMERIC(18, 4)
			,@cwCommRate10 NUMERIC(18, 4)
			,@cwIntroCommRate01 NUMERIC(18, 4)
			,@cwIntroCommRate02 NUMERIC(18, 4)
			,@cwCompDrinkRate NUMERIC(18, 4)
			,@cwDrinkRate01 NUMERIC(18, 4)
			,@cwDrinkRate02 NUMERIC(18, 4)
			,@cwDrinkRate03 NUMERIC(18, 4)
			,@cwDrinkRate04 NUMERIC(18, 4)
			,@cwDrinkRate05 NUMERIC(18, 4)
			,@cwDrinkRate06 NUMERIC(18, 4)
			,@cwDrinkRate07 NUMERIC(18, 4)
			,@cwDrinkRate08 NUMERIC(18, 4)
			,@cwDrinkRate09 NUMERIC(18, 4)
			,@cwDrinkRate10 NUMERIC(18, 4)
			,@cwIntroDrinkRate01 NUMERIC(18, 4)
			,@cwIntroDrinkRate02 NUMERIC(18, 4)
			,@cwStatus CHAR(1)
			,@cwUpdBy BIGINT
			,@cwUpdDt DATETIME
			,@cwDrinkToCashRate NUMERIC(18, 4)
			,@cwDrinkPeriod INT
			,@cwDrinkStatus CHAR(1)
			,@cwUpdBy_Drink BIGINT
			,@cwUpdDt_Drink DATETIME
			,@cwEffectYearMth VARCHAR(6)
			,@cwExpireYearMth VARCHAR(6)
			,@cwDrinkToCashRate_Share NUMERIC(18, 4)
			,@cwLineGrp NVARCHAR(10)
			,@cwAgentLevel01 INT
			,@cwAgentLevel02 INT
			,@cwAgentLevel03 INT
			,@cwAgentLevel04 INT
			,@cwAgentLevel05 INT
			,@cwAgentLevel06 INT
			,@cwAgentLevel07 INT
			,@cwAgentLevel08 INT
			,@cwAgentLevel09 INT
			,@cwAgentLevel10 INT
			,@cwSettleCurrCode VARCHAR(3)
			,@cwRemark NVARCHAR(100)
			--OP#29498 ,@cwPlayType VARCHAR(10)
			,@cwCageCodeIn VARCHAR(14)
			,@cwRewardsCodeIn01 VARCHAR(14)
			,@cwRewardsCommRate01	NUMERIC(18, 4)
			,@cwRewardsDrinkRate01	NUMERIC(18, 4)

		DECLARE @recRowID BIGINT
			,@recwAgentCodeIn varchar(14)
			,@recwLvlAgentCodeIn varchar(14)
			,@recwAgentLevel INT
			,@recwType VARCHAR(6)
			,@recwEffectYearMth VARCHAR(6)
			,@recwExpireYearMth VARCHAR(6)
			,@recwIsShareGrp NVARCHAR(1)
			,@recwShareLevel INT

		DECLARE @RowID BIGINT
			,@wCompNo INT
			,@wPeriodCodeIn VARCHAR(14)
			--OP#29498,@wChipCode VARCHAR(10)
			,@wRollTypeCode VARCHAR(5)
			,@wType VARCHAR(5)
			,@wAgentCodeIn varchar(14)
			,@wCompCodeIn VARCHAR(10)
			,@wCurrCode VARCHAR(3)
			,@wFxRate NUMERIC(12,6)
			,@wAgentCodeIn01 varchar(14)
			,@wAgentCodeIn02 varchar(14)
			,@wAgentCodeIn03 varchar(14)
			,@wAgentCodeIn04 varchar(14)
			,@wAgentCodeIn05 varchar(14)
			,@wAgentCodeIn06 varchar(14)
			,@wAgentCodeIn07 varchar(14)
			,@wAgentCodeIn08 varchar(14)
			,@wAgentCodeIn09 varchar(14)
			,@wAgentCodeIn10 varchar(14)
			,@wIntroducerCodeIn01 varchar(14)
			,@wIntroducerCodeIn02 varchar(14)
			,@wCompCommRate NUMERIC(18, 4)
			,@wCommRate NUMERIC(18, 4)
			,@wCommRate01 NUMERIC(18, 4)
			,@wCommRate02 NUMERIC(18, 4)
			,@wCommRate03 NUMERIC(18, 4)
			,@wCommRate04 NUMERIC(18, 4)
			,@wCommRate05 NUMERIC(18, 4)
			,@wCommRate06 NUMERIC(18, 4)
			,@wCommRate07 NUMERIC(18, 4)
			,@wCommRate08 NUMERIC(18, 4)
			,@wCommRate09 NUMERIC(18, 4)
			,@wCommRate10 NUMERIC(18, 4)
			,@wIntroCommRate01 NUMERIC(18, 4)
			,@wIntroCommRate02 NUMERIC(18, 4)
			,@wCompDrinkRate NUMERIC(18, 4)
			,@wDrinkRate NUMERIC(18, 4)
			,@wDrinkRate01 NUMERIC(18, 4)
			,@wDrinkRate02 NUMERIC(18, 4)
			,@wDrinkRate03 NUMERIC(18, 4)
			,@wDrinkRate04 NUMERIC(18, 4)
			,@wDrinkRate05 NUMERIC(18, 4)
			,@wDrinkRate06 NUMERIC(18, 4)
			,@wDrinkRate07 NUMERIC(18, 4)
			,@wDrinkRate08 NUMERIC(18, 4)
			,@wDrinkRate09 NUMERIC(18, 4)
			,@wDrinkRate10 NUMERIC(18, 4)
			,@wIntroDrinkRate01 NUMERIC(18, 4)
			,@wIntroDrinkRate02 NUMERIC(18, 4)
			,@wDrinkToCashRate NUMERIC(18, 4)
			,@wDrinkToCashRate_Share NUMERIC(18, 4)
			,@wStatus VARCHAR(3)
			,@wConfirm INT
			,@wCommRateTot NUMERIC(18, 4)
			,@wDrinkRateTot NUMERIC(18, 4)
			,@wAgentCode NVARCHAR(20)
			,@wAgentCName NVARCHAR(30)
			,@wAgentCode00 NVARCHAR(20)
			,@wAgentCode01 NVARCHAR(20)
			,@wAgentCode02 NVARCHAR(20)
			,@wAgentCode03 NVARCHAR(20)
			,@wAgentCode04 NVARCHAR(20)
			,@wAgentCode05 NVARCHAR(20)
			,@wAgentCode06 NVARCHAR(20)
			,@wAgentCode07 NVARCHAR(20)
			,@wAgentCode08 NVARCHAR(20)
			,@wAgentCode09 NVARCHAR(20)
			,@wAgentCode10 NVARCHAR(20)
			,@wIntroAgentCode01 NVARCHAR(20)
			,@wIntroAgentCode02 NVARCHAR(20)
			,@wAgentLevel01 INT
			,@wAgentLevel02 INT
			,@wAgentLevel03 INT
			,@wAgentLevel04 INT
			,@wAgentLevel05 INT
			,@wAgentLevel06 INT
			,@wAgentLevel07 INT
			,@wAgentLevel08 INT
			,@wAgentLevel09 INT
			,@wAgentLevel10 INT
			,@wSettleCurrCode VARCHAR(3)
			,@wLineGrp NVARCHAR(10)
			,@wAgentCode_Display NVARCHAR(40)
			,@wRemark NVARCHAR(100)
			--OP#29498 ,@wPlayType VARCHAR(10)
			,@wCageCodeIn VARCHAR(14)
			,@wRewardsCodeIn01 VARCHAR(14)
			,@wRewardsCommRate01	NUMERIC(18, 4)
			,@wRewardsDrinkRate01	NUMERIC(18, 4)
		--- Declare
		DECLARE @vProc NVARCHAR(50) = 'spa.SettleItemSetLstUpdate'
		DECLARE @vDocHandle INT
		DECLARE @wSettleSetCopyTo NVARCHAR(max)
		DECLARE @NewYearMth VARCHAR(6)
			,@prevYearMth VARCHAR(6)
			,@lvlprvExpirePeriod NVARCHAR(max) = ''
			,@lvlprevYearMth VARCHAR(6)
			,@addnew BIT = 0
			,@changeAgent BIT = 0
			,@changeCommonSetting BIT = 0
			,@copyAgentSetting BIT = 1
			,@ridPrvRecSkip BIGINT
			,@ridSkip BIGINT
			,@newPeriodCodeIn NVARCHAR(max) = ''
			,@prvExpirePeriod NVARCHAR(max) = ''
			,@curLevel INT = 0
			,@lvlAgentCodeIn NVARCHAR(100) = ''
			,@level INT = 0
			,@agentLevel INT
			,@type NVARCHAR(100) = ''
		DECLARE @rowwAgentCodeIn varchar(14)
				,@rowwIsShareGrp CHAR(1)
				,@rowwShareLevel INT
				,@rowwUpLvlAgentCodeIn varchar(14)
		DECLARE @upLvRecwAgentCodeIn varchar(14)
			,@upLvRecwIsShareGrp CHAR(1)
			,@upLvRecwAgentLevel int
			,@upLvRecwShareLevel INT
		DECLARE @sRID BIGINT
			,@sLvlRID BIGINT
		DECLARE @lastAgentLevel INT
		DECLARE @sLocationGrp varchar(15)
		DECLARE @sIsAllSelectModeCompNo varchar(1)
	    
	--EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eSettleItemSet
	SELECT
	    *
	INTO
	    #sDataSet
	FROM OPENJSON(@pJson)
	WITH (
		[RowID] [bigint]
		,[wCompNo] [int]
		,[wPeriodCodeIn] [varchar](14)
		--OP#36926,[wChipCode] [varchar](10) 
		,[wRollTypeCode] [varchar](10)
		,[wType] [varchar](5)
		,[wAgentCodeIn] [varchar](14)
		,[wCompCodeIn] [varchar](10)
		,[wCurrCode] [varchar](3)
		,[wFxRate] NUMERIC(12,6)
		,[wAgentCodeIn01] [nvarchar](14)
		,[wAgentCodeIn02] [nvarchar](14)
		,[wAgentCodeIn03] [nvarchar](14)
		,[wAgentCodeIn04] [nvarchar](14)
		,[wAgentCodeIn05] [nvarchar](14)
		,[wAgentCodeIn06] [nvarchar](14)
		,[wAgentCodeIn07] [nvarchar](14)
		,[wAgentCodeIn08] [nvarchar](14)
		,[wAgentCodeIn09] [nvarchar](14)
		,[wAgentCodeIn10] [nvarchar](14)
		,[wIntroducerCodeIn01] [nvarchar](14)
		,[wIntroducerCodeIn02] [nvarchar](14)
		,[wCompCommRate] NUMERIC(18, 4)
		,[wCommRate] NUMERIC(18, 4)
		,[wCommRate01] NUMERIC(18, 4)
		,[wCommRate02] NUMERIC(18, 4)
		,[wCommRate03] NUMERIC(18, 4)
		,[wCommRate04] NUMERIC(18, 4)
		,[wCommRate05] NUMERIC(18, 4)
		,[wCommRate06] NUMERIC(18, 4)
		,[wCommRate07] NUMERIC(18, 4)
		,[wCommRate08] NUMERIC(18, 4)
		,[wCommRate09] NUMERIC(18, 4)
		,[wCommRate10] NUMERIC(18, 4)
		,[wIntroCommRate01] NUMERIC(18, 4)
		,[wIntroCommRate02] NUMERIC(18, 4)
		,[wCompDrinkRate] NUMERIC(18, 4)
		,[wDrinkRate] NUMERIC(18, 4)
		,[wDrinkRate01] NUMERIC(18, 4)
		,[wDrinkRate02] NUMERIC(18, 4)
		,[wDrinkRate03] NUMERIC(18, 4)
		,[wDrinkRate04] NUMERIC(18, 4)
		,[wDrinkRate05] NUMERIC(18, 4)
		,[wDrinkRate06] NUMERIC(18, 4)
		,[wDrinkRate07] NUMERIC(18, 4)
		,[wDrinkRate08] NUMERIC(18, 4)
		,[wDrinkRate09] NUMERIC(18, 4)
		,[wDrinkRate10] NUMERIC(18, 4)
		,[wIntroDrinkRate01] NUMERIC(18, 4)
		,[wIntroDrinkRate02] NUMERIC(18, 4)
		,[wDrinkToCashRate] NUMERIC(18, 4)
		,[wDrinkToCashRate_Share] NUMERIC(18, 4)
		,[wStatus] [varchar](3)
		,[wConfirm] [int]
		,[wCommRateTot] NUMERIC(18, 4)
		,[wDrinkRateTot] NUMERIC(18, 4)
		,[wAgentCode] [nvarchar](20)
		,[wAgentCName] [nvarchar](30)
		,[wAgentCode00] [nvarchar](20)
		,[wAgentCode01] [nvarchar](20)
		,[wAgentCode02] [nvarchar](20)
		,[wAgentCode03] [nvarchar](20)
		,[wAgentCode04] [nvarchar](20)
		,[wAgentCode05] [nvarchar](20)
		,[wAgentCode06] [nvarchar](20)
		,[wAgentCode07] [nvarchar](20)
		,[wAgentCode08] [nvarchar](20)
		,[wAgentCode09] [nvarchar](20)
		,[wAgentCode10] [nvarchar](20)
		,[wIntroAgentCode01] [nvarchar](20)
		,[wIntroAgentCode02] [nvarchar](20)
		,[wAgentLevel01] [int]
		,[wAgentLevel02] [int]
		,[wAgentLevel03] [int]
		,[wAgentLevel04] [int]
		,[wAgentLevel05] [int]
		,[wAgentLevel06] [int]
		,[wAgentLevel07] [int]
		,[wAgentLevel08] [int]
		,[wAgentLevel09] [int]
		,[wAgentLevel10] [int]
		,[wSettleCurrCode] [varchar](3)
		,[wLineGrp] [nvarchar](10)
		,[wAgentCode_Display] [nvarchar](40)
		,[wRemark] [nvarchar] (100)
		--OP#36926,[wPlayType] [VARCHAR] (10)
		,[wCageCodeIn] [VARCHAR] (14)
		,[wRewardsCodeIn01] [VARCHAR](14)
		,[wRewardsCommRate01]	NUMERIC(18, 4)
		,[wRewardsDrinkRate01]	NUMERIC(18, 4)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    --IF @sBeginTranCount = 0 BEGIN
	    --    BEGIN TRAN
	    --END

		--2019-07-31 17:34 OP#31524  Two way update commission setting 
		--因爲股東數據不多,爲了避免Join時的速度慢, 先Get出來
		 SELECT ma.wAgentCodeIn 
		 INTO #sCapitalAgentList_SetSettleItemSet 
		 FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
			   INNER JOIN RollsMary.dbo.mAgentBal mab WITH(NOLOCK) ON ma.wAgentCodeIn = mab.wAgentCodeIn
			   WHERE (mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0)
			   GROUP BY ma.wAgentCodeIn

	        
	    DECLARE @sLoopCount INT = (	SELECT COUNT(*) FROM #sDataSet)
				,@sLoopStart INT = 0;

		--select * from #sDataSet
		while (@sLoopStart < @sLoopCount)
		BEGIN

			-- Clear Temp Table Data
			delete #settleItemTemp
			delete #prvSettleItemTemp			
			delete #compLineGrpRecTemp
			delete #copyCompNoLstTemp
			delete #changeLstTemp
			DELETE  #settleItemOrg_SetSettleItemSet
			DELETE #sAgentProfileCommSet_SetSettleItemSet
			set @addnew = 0
			
			SELECT top 1 
				@RowID = isnull(RowID, 0)
				,@wCompNo = isnull(wCompNo, 0)
				,@wPeriodCodeIn = isnull(wPeriodCodeIn, '')
				--OP#29498,@wChipCode = isnull(wChipCode, '')
				,@wRollTypeCode = isnull(wRollTypeCode, '')
				,@wType = wType
				,@wAgentCodeIn = wAgentCodeIn
				,@wCompCodeIn = wCompCodeIn
				,@wCurrCode =wCurrCode
				,@wFxRate =wFxRate
				,@wAgentCodeIn01 = wAgentCodeIn01
				,@wAgentCodeIn02 = wAgentCodeIn02
				,@wAgentCodeIn03 = wAgentCodeIn03
				,@wAgentCodeIn04 = wAgentCodeIn04
				,@wAgentCodeIn05 = wAgentCodeIn05
				,@wAgentCodeIn06 = wAgentCodeIn06
				,@wAgentCodeIn07 = wAgentCodeIn07
				,@wAgentCodeIn08 = wAgentCodeIn08
				,@wAgentCodeIn09 = wAgentCodeIn09
				,@wAgentCodeIn10 = wAgentCodeIn10
				,@wIntroducerCodeIn01 = wIntroducerCodeIn01
				,@wIntroducerCodeIn02 = wIntroducerCodeIn02
				,@wCompCommRate = wCompCommRate
				,@wCommRate = wCommRate
				,@wCommRate01 = wCommRate01
				,@wCommRate02 = wCommRate02
				,@wCommRate03 = wCommRate03
				,@wCommRate04 = wCommRate04
				,@wCommRate05 = wCommRate05
				,@wCommRate06 = wCommRate06
				,@wCommRate07 = wCommRate07
				,@wCommRate08 = wCommRate08
				,@wCommRate09 = wCommRate09
				,@wCommRate10 = wCommRate10
				,@wIntroCommRate01 = wIntroCommRate01
				,@wIntroCommRate02 = wIntroCommRate02
				,@wCompDrinkRate = wCompDrinkRate
				,@wDrinkRate = wDrinkRate
				,@wDrinkRate01 = wDrinkRate01
				,@wDrinkRate02 = wDrinkRate02
				,@wDrinkRate03 = wDrinkRate03
				,@wDrinkRate04 = wDrinkRate04
				,@wDrinkRate05 = wDrinkRate05
				,@wDrinkRate06 = wDrinkRate06
				,@wDrinkRate07 = wDrinkRate07
				,@wDrinkRate08 = wDrinkRate08
				,@wDrinkRate09 = wDrinkRate09
				,@wDrinkRate10 = wDrinkRate10
				,@wIntroDrinkRate01 = wIntroDrinkRate01
				,@wIntroDrinkRate02 = wIntroDrinkRate02
				,@wDrinkToCashRate = wDrinkToCashRate
				,@wDrinkToCashRate_Share = wDrinkToCashRate_Share
				,@wStatus = wStatus
				,@wConfirm = wConfirm
				,@wCommRateTot = wCommRateTot
				,@wDrinkRateTot = wDrinkRateTot
				,@wAgentCode = wAgentCode
				,@wAgentCName = wAgentCName
				,@wAgentCode00 = wAgentCode00
				,@wAgentCode01 = wAgentCode01
				,@wAgentCode02 = wAgentCode02
				,@wAgentCode03 = wAgentCode03
				,@wAgentCode04 = wAgentCode04
				,@wAgentCode05 = wAgentCode05
				,@wAgentCode06 = wAgentCode06
				,@wAgentCode07 = wAgentCode07
				,@wAgentCode08 = wAgentCode08
				,@wAgentCode09 = wAgentCode09
				,@wAgentCode10 = wAgentCode10
				,@wIntroAgentCode01 = wIntroAgentCode01
				,@wIntroAgentCode02 = wIntroAgentCode02
				,@wAgentLevel01 = wAgentLevel01
				,@wAgentLevel02 = wAgentLevel02
				,@wAgentLevel03 = wAgentLevel03
				,@wAgentLevel04 = wAgentLevel04
				,@wAgentLevel05 = wAgentLevel05
				,@wAgentLevel06 = wAgentLevel06
				,@wAgentLevel07 = wAgentLevel07
				,@wAgentLevel08 = wAgentLevel08
				,@wAgentLevel09 = wAgentLevel09
				,@wAgentLevel10 = wAgentLevel10
				,@wSettleCurrCode = wSettleCurrCode
				,@wLineGrp = wLineGrp

				,@wAgentCode_Display = wAgentCode_Display
				,@wRemark = wRemark
				,@wCageCodeIn = wCageCodeIn
				,@wRewardsCodeIn01 = wRewardsCodeIn01
				,@wRewardsCommRate01 = wRewardsCommRate01
				,@wRewardsDrinkRate01 = wRewardsDrinkRate01
			FROM #sDataSet

		-- Find PlayType at here temporily
		--OP#29498 SET @wPlayType = isnull((Select wPlayType FROM eSettleItemSet WHERE RowID = @RowID AND wType = @wType AND wAgentCodeIn = @wAgentCodeIn),'')
		SET @sLocationGrp = (Select wLocationGrp From mCompany Where wCompNo = @wCompNo)
		SET @sIsAllSelectModeCompNo = (CASE WHEN (Select count(*) from dbo.fnGetCompRollMode() Where wCompNo=@wCompNo AND wAllSelectMode='1') >0 THEN 'Y' ELSE 'N' END)
		----------------------------------------------------------------------------------------------------------
		-- **********************************************************************************************
		-- Shift Field 
		IF (@wType IN ('D','OD'))
		BEGIN
			SET @wCommRate10 = @wCommRate
			SET @wDrinkRate10 = @wDrinkRate
			SET @wSettleCurrCode = (CASE WHEN @wSettleCurrCode = '' THEN null ELSE @wSettleCurrCode END)
		END
		ELSE IF (@wType = 'I')
		BEGIN
			-- Find Last Level
			SET @lastAgentLevel = @wAgentLevel01
			-----
			DECLARE @i INT = 1
			WHILE @i <= 8
			BEGIN
				SET @i = @i + 1
				-----
				IF (@i = 2) BEGIN
					IF (@wAgentCodeIn02 != '') BEGIN
						SET @lastAgentLevel = (CASE WHEN @wAgentLevel02 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel02 END)
					END
				END
				-----
				IF (@i = 3) BEGIN
					IF (@wAgentCodeIn03 != '') BEGIN
						SET @lastAgentLevel = (CASE WHEN @wAgentLevel03 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel03 END)
					END
				END
				-----
				IF (@i = 4) BEGIN
					IF (@wAgentCodeIn04 != '') BEGIN
						SET @lastAgentLevel = (CASE WHEN @wAgentLevel04 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel04 END)
					END
				END
				-----
				IF (@i = 5) BEGIN
					IF (@wAgentCodeIn05 != '') BEGIN
						SET @lastAgentLevel = (CASE WHEN @wAgentLevel05 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel05 END)
					END
				END
				-----
				IF (@i = 6) BEGIN
					IF (@wAgentCodeIn06 != '') BEGIN
						SET @lastAgentLevel = (CASE WHEN @wAgentLevel06 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel06 END)
					END
				END
				-----
				IF (@i = 7) BEGIN
					IF (@wAgentCodeIn07 != '') BEGIN
						SET @lastAgentLevel = (CASE WHEN @wAgentLevel07 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel07 END)
					END
				END
				-----
				IF (@i = 8) BEGIN
					IF (@wAgentCodeIn08 != '') BEGIN
						SET @lastAgentLevel = (CASE WHEN @wAgentLevel08 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel08 END)
					END
				END
				-----
				IF (@i = 9) BEGIN
					IF (@wAgentCodeIn09 != '') BEGIN
						SET @lastAgentLevel = (CASE WHEN @wAgentLevel09 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel09 END)
					END
				END
			END
			-----
			SET @wCommRate10 = @wCommRate
			SET @wDrinkRate10 = @wDrinkRate
			-----
			IF (@wAgentCodeIn10 != '')
			BEGIN
				SET @wAgentLevel10 = @lastAgentLevel + 1;
			END
			SET @wSettleCurrCode = (CASE WHEN @wSettleCurrCode = '' THEN null ELSE @wSettleCurrCode END);
		END

		-- **********************************************************************************************
		-- Process Save
		SET @NewYearMth = dbo.fnGetPeriodCodeInYearMth(@wPeriodCodeIn, 'N', 'N');
		SET @prevYearMth = substring(convert(NVARCHAR, (dateadd(month, - 1, convert(DATETIME, dbo.fnGetPeriodCodeInYearMth(@wPeriodCodeIn, 'N', 'N') + '01'))), 112), 1, 6);

		-- Find the Period Setting Exist or Not
		INSERT INTO #settleItemTemp
				(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn,--OP#29498 wChipCode, 
					wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
				 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
				 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
				 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
				 wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
				 wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
				 wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
				 wCurrCode, wFxRate, wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
				 wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01)
			SELECT TOP 1 
				RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn,--OP#29498 wChipCode, 
				wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
				wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
				wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
				wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
				wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
				wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
				wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
				wCurrCode, wFxRate, wSettleCurrCode, wRemark,--OP#29498 wPlayType, 
				wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
			FROM dbo.eSettleItemSetV2 es
			WHERE es.RowID = @RowID
				AND es.wPeriodCodeIn = @wPeriodCodeIn
				AND es.wType = @wType
				AND es.wAgentCodeIn = @wAgentCodeIn
		-----
		IF (NOT EXISTS (SELECT * FROM #settleItemTemp))
		BEGIN
			SET @addnew = 1
		END
--select @addnew, @RowID, @wPeriodCodeIn, @wType, @wAgentCodeIn
--select * from #settleItemTemp; --return;

		-----
		-- Find Old Record if addnew is true
		IF (@addnew = 1)			
		BEGIN
			INSERT INTO #prvSettleItemTemp
					(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn,--OP#29498 wChipCode, 
					wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
					 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
					 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
					 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					 wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
					 wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
					 wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
					 wCurrCode, wFxRate, wSettleCurrCode, wRemark,--OP#29498 wPlayType, 
					 wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01)
				SELECT TOP 1 
					RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
					wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
					wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
					wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
					wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
					wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
					wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
					wCurrCode, wFxRate, wSettleCurrCode, wRemark,--OP#29498 wPlayType, 
					wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
				FROM dbo.eSettleItemSetV2
				WHERE RowID = @RowID
					AND wType = @wType
					AND wAgentCodeIn = @wAgentCodeIn
			-----
			IF (EXISTS (SELECT * FROM #prvSettleItemTemp))
			BEGIN
				INSERT INTO #settleItemTemp
						(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498wChipCode, 
						wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
						 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
						 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
						 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
						 wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
						 wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
						 wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
						 wCurrCode, wFxRate, wSettleCurrCode, wRemark,--OP#29498 wPlayType, 
						 wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01)
					SELECT 
						RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
						wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
						 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
						 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
						 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
						 wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
						 wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
						 wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
						 wCurrCode, wFxRate, wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
						 wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
					FROM #prvSettleItemTemp
			END
			ELSE BEGIN
				SET @pErrCode = 1
				SET @pErrMsg = 'Current And Previous SettleItemSet Record not found'
				return;
			END
		END

--select * from #prvSettleItemTemp 
		-- **********************************************************************************************
		IF (@wType = 'I')
		BEGIN
			-- Copy Setting			
			INSERT INTO #compLineGrpRecTemp
					(RowID, wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, 
					 wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName)
				SELECT TOP 1 
					RowID, wCompNo, wLineGrp, wEffectYearMth, wExpireYearMth, wSettleExcludeLineGrp, wSettleSetCopyTo, wInstantComm, 
					wHaveCounter, wCounterExcludeLineGrp, wSwitchSiteTo, wLineGrpCompCName, wPlaceExcludeLineGrp, wLineGrpCompEName
				FROM mCompanyLineGrp mclg
				WHERE mclg.wLineGrp = @pLineGrp
					AND mclg.wCompNo = @wCompNo
					AND (mclg.wEffectYearMth <= @NewYearMth	AND (mclg.wExpireYearMth = '' OR mclg.wExpireYearMth >= @NewYearMth))
			-----
			IF (EXISTS (SELECT * FROM #compLineGrpRecTemp))
			BEGIN
				SET @copyAgentSetting = 0
				SELECT @wSettleSetCopyTo = wSettleSetCopyTo FROM #compLineGrpRecTemp
				IF (@wSettleSetCopyTo != '')
				BEGIN
					SET @copyAgentSetting = 1
					--- Add CompNo which need to Copy Agent Setting
					Insert into #copyCompNoLstTemp (wType, wCompNo)
						SELECT 'AGENT', item FROM dbo.fnSplit(
									(SELECT wSettleSetCopyTo FROM #compLineGrpRecTemp), ',')
					--- Add Current CompNo (manila need to update same config at same compno eg. CHIP:PHPA, CURR:CNY, BOTH:電投,現場
					IF (select count(*) from #copyCompNoLstTemp Where wCompNo=@wCompNo) =0 AND @sIsAllSelectModeCompNo='Y' BEGIN
						Insert into #copyCompNoLstTemp (wType, wCompNo)
							Select 'AGENT', @wCompNo
					END
				END
			END
			ELSE
				SET @copyAgentSetting = 0

			-----------------------------------------------------------------
			-- Agent 1, 2,3 & Introducer Change need to update all type
			IF (Select Count(*) From #settleItemTemp
					Where wAgentCodeIn01 != @wAgentCodeIn01 Or wAgentCodeIn02 != @wAgentCodeIn02 Or wAgentCodeIn03 != @wAgentCodeIn03 Or
						  wAgentCodeIn04 != @wAgentCodeIn04 Or wAgentCodeIn05 != @wAgentCodeIn05 Or wAgentCodeIn06 != @wAgentCodeIn06 Or
						  wAgentCodeIn07 != @wAgentCodeIn07 Or wAgentCodeIn08 != @wAgentCodeIn08 Or wAgentCodeIn09 != @wAgentCodeIn09 Or
						  wIntroducerCodeIn01 != @wIntroducerCodeIn01 Or wIntroducerCodeIn02 != @wIntroducerCodeIn02 Or wRewardsCodeIn01 != @wRewardsCodeIn01
				) > 0 
			BEGIN
				SET @changeAgent = 1;
			END

			-----------------------------------------------------------------
			-- Check Common Data Change (wSettleCurrCode)
            -- wSettleCurrCode for same LocationGrp
			if (Select Count(*) From #settleItemTemp
					Where isnull(wSettleCurrCode,'') != isnull(@wSettleCurrCode,'')) > 0 
			BEGIN 
				SET @changeCommonSetting = 1;
			END
		END
		ELSE
		BEGIN
			SET @copyAgentSetting = 0;
			SET @changeAgent = 0;
			-----------------------------------------------------------------
            -- Check Common Data Change (wDrinkToCashRate, wDrinkToCashRate_Share, wSettleCurrCode)
            -- wDrinkToCashRate & wDrinkToCashRate_Share base on DrinkGrp, wSettleCurrCode for same LocationGrp
			if (Select Count(*) From #settleItemTemp
					Where isnull(wSettleCurrCode,'') != isnull(@wSettleCurrCode,'') Or wDrinkToCashRate != @wDrinkToCashRate Or wDrinkToCashRate_Share != @wDrinkToCashRate_Share) > 0 
			BEGIN 
				SET @changeCommonSetting = 1;
			END
		END
		
		-- **********************************************************************************************
		-- Get Copy CompNo if Change Common Setting is true
		IF (@changeCommonSetting = 1) BEGIN
			--- Add CompNo which need to Copy Setting of same Location Grp
			Insert into #copyCompNoLstTemp (wType, wCompNo)
				SELECT 'LOCGRP', c.wCompNo FROM mCompany c
					inner join (Select wLocationGrp From mCompany Where wCompNo = @wCompNo) as cs on cs.wLocationGrp = c.wLocationGrp
			--- Add CompNo which need to Copy Setting of same Location Grp and Drink Grp
			Insert into #copyCompNoLstTemp (wType, wCompNo)
				SELECT 'DRINKGRP', c.wCompNo FROM mCompany c
					inner join (Select wLocationGrp, wDrinkGrp From mCompany Where wCompNo = @wCompNo) as cs 
								on cs.wLocationGrp = c.wLocationGrp And cs.wDrinkGrp = c.wDrinkGrp
		END
		
--select @RowID,* from #prvSettleItemTemp
--select @changeAgent as changeAgent, @changeCommonSetting as changeCommonSetting, @copyAgentSetting as copyAgentSetting;return;
		-- **********************************************************************************************
		--Process Add
		BEGIN TRANSACTION
		IF (@addnew = 1)
		BEGIN
			/*
				need _prvExpirePeriod (eg. 201203 and 201205 have record, and add 201204 record, then need to exchange expireperiod)
                201203 record (eff 201203 - expire [201204]), 201205 record (eff 201205 - expire EMPTY), when user change 201204 record,then
                201203 record (201203-[201203]), 201204 record (201204-[201204]), 201205 (201205 - EMPTY)
			*/
			SET @prvExpirePeriod = (SELECT wExpireYearMth FROM #prvSettleItemTemp)
			-----
			UPDATE dbo.eSettleItemSetV2
				SET wExpireYearMth = @prevYearMth
				WHERE RowID = (SELECT TOP 1 RowID FROM #prvSettleItemTemp)
			-----
			-- CREATE New Record
			--EXEC dbo.spaGetRowID @pRowCompNo, 'eSettleItemSetV2', 1, @sRID OUTPUT
			EXEC spa.GetRowId @pRowCompNo, 'eSettleItemSetV2', @sRID OUTPUT
			SET @ridSkip = @sRID
			
			SELECT 
				@setRecCount = 1
				,@setRecwItemSetCodeIn = isnull(wItemSetCodeIn, '')
				,@setRecwPeriodCodeIn = isnull(wPeriodCodeIn, '')
				,@setRecwCompNo = isnull(wCompNo, 0)
				--OP#29498,@setRecwChipCode = isnull(wChipCode, '')
				,@setRecwSettleType = isnull(wSettleType, '')
				,@setRecwType = wType
				,@setRecwAgentCodeIn = wAgentCodeIn
				,@setRecwCompCodeIn = wCompCodeIn
				,@setRecwCurrCode = wCurrCode
				,@setRecwFxRate = wFxRate
				,@setRecwAgentCodeIn01 = wAgentCodeIn01
				,@setRecwAgentCodeIn02 = wAgentCodeIn02
				,@setRecwAgentCodeIn03 = wAgentCodeIn03
				,@setRecwAgentCodeIn04 = wAgentCodeIn04
				,@setRecwAgentCodeIn05 = wAgentCodeIn05
				,@setRecwAgentCodeIn06 = wAgentCodeIn06
				,@setRecwAgentCodeIn07 = wAgentCodeIn07
				,@setRecwAgentCodeIn08 = wAgentCodeIn08
				,@setRecwAgentCodeIn09 = wAgentCodeIn09
				,@setRecwAgentCodeIn10 = wAgentCodeIn10
				,@setRecwIntroducerCodeIn01 = wIntroducerCodeIn01
				,@setRecwIntroducerCodeIn02 = wIntroducerCodeIn02
				,@setRecwRollTypeCode = wRollTypeCode
				,@setRecwCompCommRate = wCompCommRate
				,@setRecwCommRate01 = wCommRate01
				,@setRecwCommRate02 = wCommRate02
				,@setRecwCommRate03 = wCommRate03
				,@setRecwCommRate04 = wCommRate04
				,@setRecwCommRate05 = wCommRate05
				,@setRecwCommRate06 = wCommRate06
				,@setRecwCommRate07 = wCommRate07
				,@setRecwCommRate08 = wCommRate08
				,@setRecwCommRate09 = wCommRate09
				,@setRecwCommRate10 = wCommRate10
				,@setRecwIntroCommRate01 = wIntroCommRate01
				,@setRecwIntroCommRate02 = wIntroCommRate02
				,@setRecwCompDrinkRate = wCompDrinkRate
				,@setRecwDrinkRate01 = wDrinkRate01
				,@setRecwDrinkRate02 = wDrinkRate02
				,@setRecwDrinkRate03 = wDrinkRate03
				,@setRecwDrinkRate04 = wDrinkRate04
				,@setRecwDrinkRate05 = wDrinkRate05
				,@setRecwDrinkRate06 = wDrinkRate06
				,@setRecwDrinkRate07 = wDrinkRate07
				,@setRecwDrinkRate08 = wDrinkRate08
				,@setRecwDrinkRate09 = wDrinkRate09
				,@setRecwDrinkRate10 = wDrinkRate10
				,@setRecwIntroDrinkRate01 = wIntroDrinkRate01
				,@setRecwIntroDrinkRate02 = wIntroDrinkRate02
				,@setRecwStatus = wStatus
				,@setRecwUpdBy = wUpdBy
				,@setRecwUpdDt = wUpdDt
				,@setRecwDrinkToCashRate = wDrinkToCashRate
				,@setRecwDrinkToCashRate_Share = wDrinkToCashRate_Share
				,@setRecwDrinkPeriod = wDrinkPeriod
				,@setRecwDrinkStatus = wDrinkStatus
				,@setRecwUpdBy_Drink = wUpdBy_Drink
				,@setRecwUpdDt_Drink = wUpdDt_Drink
				,@setRecwEffectYearMth = wEffectYearMth
				,@setRecwExpireYearMth = wExpireYearMth				
				,@setRecwLineGrp = wLineGrp
				,@setRecwAgentLevel01 = wAgentLevel01
				,@setRecwAgentLevel02 = wAgentLevel02
				,@setRecwAgentLevel03 = wAgentLevel03
				,@setRecwAgentLevel04 = wAgentLevel04
				,@setRecwAgentLevel05 = wAgentLevel05
				,@setRecwAgentLevel06 = wAgentLevel06
				,@setRecwAgentLevel07 = wAgentLevel07
				,@setRecwAgentLevel08 = wAgentLevel08
				,@setRecwAgentLevel09 = wAgentLevel09
				,@setRecwAgentLevel10 = wAgentLevel10
				,@setRecwSettleCurrCode = wSettleCurrCode
				,@setRecwRemark = wRemark
				--OP#29498 ,@setRecwPlayType = wPlayType
				,@setRecwCageCodeIn = wCageCodeIn
				,@setRecwRewardsCodeIn01 = wRewardsCodeIn01
				,@setRecwRewardsCommRate01 = wRewardsCommRate01
				,@setRecwRewardsDrinkRate01 = wRewardsDrinkRate01
			FROM #prvSettleItemTemp
			-----
			SET @setRecRowID = isNull(@sRID, 0)
			SET @setRecwItemSetCodeIn = CAST(@sRID AS VARCHAR(max))
			SET @setRecwPeriodCodeIn = isnull(@wPeriodCodeIn, '')
			SET @setRecwEffectYearMth = @NewYearMth
			SET @setRecwExpireYearMth = @prvExpirePeriod
		END
		ELSE
		BEGIN
			SET @ridSkip = @RowID
			
			SELECT TOP 1 
				@setRecCount = 1
				,@setRecRowID = isnull(RowID, 0)
				,@setRecwItemSetCodeIn = isnull(wItemSetCodeIn, '')
				,@setRecwPeriodCodeIn = isnull(wPeriodCodeIn, '')
				,@setRecwCompNo = isnull(wCompNo, 0)
				--OP#29498 ,@setRecwChipCode = isnull(wChipCode, '')
				,@setRecwSettleType = isnull(wSettleType, '')
				,@setRecwType = wType
				,@setRecwAgentCodeIn = wAgentCodeIn
				,@setRecwCompCodeIn = wCompCodeIn
				,@setRecwCurrCode = wCurrCode
				,@setRecwFxRate = wFxRate
				,@setRecwAgentCodeIn01 = wAgentCodeIn01
				,@setRecwAgentCodeIn02 = wAgentCodeIn02
				,@setRecwAgentCodeIn03 = wAgentCodeIn03
				,@setRecwAgentCodeIn04 = wAgentCodeIn04
				,@setRecwAgentCodeIn05 = wAgentCodeIn05
				,@setRecwAgentCodeIn06 = wAgentCodeIn06
				,@setRecwAgentCodeIn07 = wAgentCodeIn07
				,@setRecwAgentCodeIn08 = wAgentCodeIn08
				,@setRecwAgentCodeIn09 = wAgentCodeIn09
				,@setRecwAgentCodeIn10 = wAgentCodeIn10
				,@setRecwIntroducerCodeIn01 = wIntroducerCodeIn01
				,@setRecwIntroducerCodeIn02 = wIntroducerCodeIn02
				,@setRecwRollTypeCode = wRollTypeCode
				,@setRecwCompCommRate = wCompCommRate
				,@setRecwCommRate01 = wCommRate01
				,@setRecwCommRate02 = wCommRate02
				,@setRecwCommRate03 = wCommRate03
				,@setRecwCommRate04 = wCommRate04
				,@setRecwCommRate05 = wCommRate05
				,@setRecwCommRate06 = wCommRate06
				,@setRecwCommRate07 = wCommRate07
				,@setRecwCommRate08 = wCommRate08
				,@setRecwCommRate09 = wCommRate09
				,@setRecwCommRate10 = wCommRate10
				,@setRecwIntroCommRate01 = wIntroCommRate01
				,@setRecwIntroCommRate02 = wIntroCommRate02
				,@setRecwCompDrinkRate = wCompDrinkRate
				,@setRecwDrinkRate01 = wDrinkRate01
				,@setRecwDrinkRate02 = wDrinkRate02
				,@setRecwDrinkRate03 = wDrinkRate03
				,@setRecwDrinkRate04 = wDrinkRate04
				,@setRecwDrinkRate05 = wDrinkRate05
				,@setRecwDrinkRate06 = wDrinkRate06
				,@setRecwDrinkRate07 = wDrinkRate07
				,@setRecwDrinkRate08 = wDrinkRate08
				,@setRecwDrinkRate09 = wDrinkRate09
				,@setRecwDrinkRate10 = wDrinkRate10
				,@setRecwIntroDrinkRate01 = wIntroDrinkRate01
				,@setRecwIntroDrinkRate02 = wIntroDrinkRate02
				,@setRecwStatus = wStatus
				,@setRecwUpdBy = wUpdBy
				,@setRecwUpdDt = wUpdDt
				,@setRecwDrinkToCashRate = wDrinkToCashRate
				,@setRecwDrinkToCashRate_Share = wDrinkToCashRate_Share
				,@setRecwDrinkPeriod = wDrinkPeriod
				,@setRecwDrinkStatus = wDrinkStatus
				,@setRecwUpdBy_Drink = wUpdBy_Drink
				,@setRecwUpdDt_Drink = wUpdDt_Drink
				,@setRecwEffectYearMth = wEffectYearMth
				,@setRecwExpireYearMth = wExpireYearMth				
				,@setRecwLineGrp = wLineGrp
				,@setRecwAgentLevel01 = wAgentLevel01
				,@setRecwAgentLevel02 = wAgentLevel02
				,@setRecwAgentLevel03 = wAgentLevel03
				,@setRecwAgentLevel04 = wAgentLevel04
				,@setRecwAgentLevel05 = wAgentLevel05
				,@setRecwAgentLevel06 = wAgentLevel06
				,@setRecwAgentLevel07 = wAgentLevel07
				,@setRecwAgentLevel08 = wAgentLevel08
				,@setRecwAgentLevel09 = wAgentLevel09
				,@setRecwAgentLevel10 = wAgentLevel10
				,@setRecwSettleCurrCode = wSettleCurrCode
				,@setRecwRemark = wRemark
				--OP#29498 ,@setRecwPlayType = wPlayType
				,@setRecwCageCodeIn = wCageCodeIn
				,@setRecwRewardsCodeIn01 = wRewardsCodeIn01
				,@setRecwRewardsCommRate01 = wRewardsCommRate01
				,@setRecwRewardsDrinkRate01 = wRewardsDrinkRate01
			FROM dbo.eSettleItemSetV2
			WHERE RowID = @RowID
		END
	
		IF (@setRecCount = 1) -- have record
		BEGIN
			-- Assign Updated Value to Record
			SET @setRecwIntroducerCodeIn01 = @wIntroducerCodeIn01
			SET @setRecwIntroducerCodeIn02 = @wIntroducerCodeIn02
			SET @setRecwAgentCodeIn01 = @wAgentCodeIn01
			SET @setRecwAgentCodeIn02 = @wAgentCodeIn02
			SET @setRecwAgentCodeIn03 = @wAgentCodeIn03
			SET @setRecwAgentCodeIn04 = @wAgentCodeIn04
			SET @setRecwAgentCodeIn05 = @wAgentCodeIn05
			SET @setRecwAgentCodeIn06 = @wAgentCodeIn06
			SET @setRecwAgentCodeIn07 = @wAgentCodeIn07
			SET @setRecwAgentCodeIn08 = @wAgentCodeIn08
			SET @setRecwAgentCodeIn09 = @wAgentCodeIn09
			--SET @setRecwRollTypeCode = @wRollTypeCode
			SET @setRecwCompCommRate = @wCompCommRate
			SET @setRecwCommRate01 = @wCommRate01
			SET @setRecwCommRate02 = @wCommRate02
			SET @setRecwCommRate03 = @wCommRate03
			SET @setRecwCommRate04 = @wCommRate04
			SET @setRecwCommRate05 = @wCommRate05
			SET @setRecwCommRate06 = @wCommRate06
			SET @setRecwCommRate07 = @wCommRate07
			SET @setRecwCommRate08 = @wCommRate08
			SET @setRecwCommRate09 = @wCommRate09
			SET @setRecwCommRate10 = @wCommRate10
			SET @setRecwIntroCommRate01 = @wIntroCommRate01
			SET @setRecwIntroCommRate02 = @wIntroCommRate02
			SET @setRecwCompDrinkRate = @wCompDrinkRate
			SET @setRecwDrinkRate01 = @wDrinkRate01
			SET @setRecwDrinkRate02 = @wDrinkRate02
			SET @setRecwDrinkRate03 = @wDrinkRate03
			SET @setRecwDrinkRate04 = @wDrinkRate04
			SET @setRecwDrinkRate05 = @wDrinkRate05
			SET @setRecwDrinkRate06 = @wDrinkRate06
			SET @setRecwDrinkRate07 = @wDrinkRate07
			SET @setRecwDrinkRate08 = @wDrinkRate08
			SET @setRecwDrinkRate09 = @wDrinkRate09
			SET @setRecwDrinkRate10 = @wDrinkRate10
			SET @setRecwIntroDrinkRate01 = @wIntroDrinkRate01
			SET @setRecwIntroDrinkRate02 = @wIntroDrinkRate02
			SET @setRecwAgentLevel01 = @wAgentLevel01
			SET @setRecwAgentLevel02 = @wAgentLevel02
			SET @setRecwAgentLevel03 = @wAgentLevel03
			SET @setRecwAgentLevel04 = @wAgentLevel04
			SET @setRecwAgentLevel05 = @wAgentLevel05
			SET @setRecwAgentLevel06 = @wAgentLevel06
			SET @setRecwAgentLevel07 = @wAgentLevel07
			SET @setRecwAgentLevel08 = @wAgentLevel08
			SET @setRecwAgentLevel09 = @wAgentLevel09
			SET @setRecwAgentLevel10 = @wAgentLevel10			
			SET @setRecwStatus = (CASE WHEN @wStatus = 'CC' THEN 'C' ELSE 'O' END)
			SET @setRecwUpdBy = @pUpdBy
			SET @setRecwUpdDt = @sNow
			SET @setRecwDrinkToCashRate = @wDrinkToCashRate
			SET @setRecwDrinkToCashRate_Share = @wDrinkToCashRate_Share
			--SET @setRecwLineGrp = @wLineGrp
			--SET @setRecwCurrCode = @wCurrCode
			--SET @setRecwFxRate = @wFxRate
			SET @setRecwSettleCurrCode = (CASE WHEN @wSettleCurrCode = '' THEN null ELSE @wSettleCurrCode END)
		 	SET @setRecwRemark = @wRemark
			SET @setRecwRewardsCodeIn01 = @wRewardsCodeIn01
			SET @setRecwRewardsCommRate01 = @wRewardsCommRate01
			SET @setRecwRewardsDrinkRate01 = @wRewardsDrinkRate01
			-----
			SET @pRtnRecRID = @setRecRowID
			SET @wStatus = @setRecwStatus
			-----

			IF (@addnew = 1)
			BEGIN
				INSERT INTO dbo.eSettleItemSetV2 
					(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
					wSettleType, wType, wAgentCodeIn, wCompCodeIn, wCurrCode, wFxRate
					, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07
					, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10
					, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate
					, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07
					, wCommRate08, wCommRate09, wCommRate10
					, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate
					, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07
					, wDrinkRate08, wDrinkRate09, wDrinkRate10
					, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus
					, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp
					, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07
					, wAgentLevel08, wAgentLevel09, wAgentLevel10
					, wSettleCurrCode, wRemark--OP#29498, wPlayType
					, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
					)
				SELECT
					isnull(@setRecRowID, 0), isnull(@setRecwItemSetCodeIn, ''), isnull(@setRecwCompNo, 0), isnull(@setRecwPeriodCodeIn, '') --OP#29498, isNull(@setRecwChipCode, '')
					, isnull(@setRecwSettleType, ''), @setRecwType, @setRecwAgentCodeIn, @setRecwCompCodeIn, @setRecwCurrCode, @setRecwFxRate
					, @setRecwAgentCodeIn01, @setRecwAgentCodeIn02, @setRecwAgentCodeIn03, @setRecwAgentCodeIn04, @setRecwAgentCodeIn05, @setRecwAgentCodeIn06, @setRecwAgentCodeIn07
					, @setRecwAgentCodeIn08, @setRecwAgentCodeIn09, @setRecwAgentCodeIn10
					, @setRecwIntroducerCodeIn01, @setRecwIntroducerCodeIn02, @setRecwRollTypeCode, @setRecwCompCommRate
					, @setRecwCommRate01, @setRecwCommRate02, @setRecwCommRate03, @setRecwCommRate04, @setRecwCommRate05, @setRecwCommRate06, @setRecwCommRate07
					, @setRecwCommRate08, @setRecwCommRate09, @setRecwCommRate10
					, @setRecwIntroCommRate01, @setRecwIntroCommRate02, @setRecwCompDrinkRate
					, @setRecwDrinkRate01, @setRecwDrinkRate02, @setRecwDrinkRate03, @setRecwDrinkRate04, @setRecwDrinkRate05, @setRecwDrinkRate06, @setRecwDrinkRate07
					, @setRecwDrinkRate08, @setRecwDrinkRate09, @setRecwDrinkRate10
					, @setRecwIntroDrinkRate01, @setRecwIntroDrinkRate02, @setRecwStatus, @setRecwUpdBy, @setRecwUpdDt, @setRecwDrinkToCashRate, @setRecwDrinkPeriod, @setRecwDrinkStatus
					, @setRecwUpdBy_Drink, @setRecwUpdDt_Drink, @setRecwEffectYearMth, @setRecwExpireYearMth, @setRecwDrinkToCashRate_Share, @setRecwLineGrp
					, @setRecwAgentLevel01, @setRecwAgentLevel02, @setRecwAgentLevel03, @setRecwAgentLevel04, @setRecwAgentLevel05, @setRecwAgentLevel06, @setRecwAgentLevel07
					, @setRecwAgentLevel08, @setRecwAgentLevel09, @setRecwAgentLevel10
					, @setRecwSettleCurrCode, @setRecwRemark--OP#29498, @setRecwPlayType
					, @setRecwCageCodeIn, @setRecwRewardsCodeIn01, @setRecwRewardsCommRate01, @setRecwRewardsDrinkRate01


				INSERT INTO @sRtnSettleItemList
						( RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
							wSettleType, wType, wAgentCodeIn, wCompCodeIn, wCurrCode, wFxRate,
							wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
							wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
							wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06,
							wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate,
							wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07,
							wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt,
							wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth,
							wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05,
							wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
							wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
							wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01, wOrgRowID )
				SELECT
					isnull(@setRecRowID, 0), isnull(@setRecwItemSetCodeIn, ''), isnull(@setRecwCompNo, 0), isnull(@setRecwPeriodCodeIn, '') --OP#29498, isNull(@setRecwChipCode, '')
					, isnull(@setRecwSettleType, ''), @setRecwType, @setRecwAgentCodeIn, @setRecwCompCodeIn, @setRecwCurrCode, @setRecwFxRate
					, @setRecwAgentCodeIn01, @setRecwAgentCodeIn02, @setRecwAgentCodeIn03, @setRecwAgentCodeIn04, @setRecwAgentCodeIn05, @setRecwAgentCodeIn06, @setRecwAgentCodeIn07
					, @setRecwAgentCodeIn08, @setRecwAgentCodeIn09, @setRecwAgentCodeIn10
					, @setRecwIntroducerCodeIn01, @setRecwIntroducerCodeIn02, @setRecwRollTypeCode, @setRecwCompCommRate
					, @setRecwCommRate01, @setRecwCommRate02, @setRecwCommRate03, @setRecwCommRate04, @setRecwCommRate05, @setRecwCommRate06, @setRecwCommRate07
					, @setRecwCommRate08, @setRecwCommRate09, @setRecwCommRate10
					, @setRecwIntroCommRate01, @setRecwIntroCommRate02, @setRecwCompDrinkRate
					, @setRecwDrinkRate01, @setRecwDrinkRate02, @setRecwDrinkRate03, @setRecwDrinkRate04, @setRecwDrinkRate05, @setRecwDrinkRate06, @setRecwDrinkRate07
					, @setRecwDrinkRate08, @setRecwDrinkRate09, @setRecwDrinkRate10
					, @setRecwIntroDrinkRate01, @setRecwIntroDrinkRate02, @setRecwStatus, @setRecwUpdBy, @setRecwUpdDt, @setRecwDrinkToCashRate, @setRecwDrinkPeriod, @setRecwDrinkStatus
					, @setRecwUpdBy_Drink, @setRecwUpdDt_Drink, @setRecwEffectYearMth, @setRecwExpireYearMth, @setRecwDrinkToCashRate_Share, @setRecwLineGrp
					, @setRecwAgentLevel01, @setRecwAgentLevel02, @setRecwAgentLevel03, @setRecwAgentLevel04, @setRecwAgentLevel05, @setRecwAgentLevel06, @setRecwAgentLevel07
					, @setRecwAgentLevel08, @setRecwAgentLevel09, @setRecwAgentLevel10
					, @setRecwSettleCurrCode, @setRecwRemark --OP#29498, @setRecwPlayType
					, @setRecwCageCodeIn, @setRecwRewardsCodeIn01, @setRecwRewardsCommRate01, @setRecwRewardsDrinkRate01, @RowID
			END
			ELSE
			BEGIN
				UPDATE dbo.eSettleItemSetV2 
					SET --RowID = isnull(@setRecRowID, 0)
						--,wItemSetCodeIn = isnull(@setRecwItemSetCodeIn, '')
						--,wCompNo = isnull(@setRecwCompNo, 0)
						--,wPeriodCodeIn = isnull(@setRecwPeriodCodeIn, '')
						--,wChipCode = isNull(@setRecwChipCode, '')
						--,wSettleType = isnull(@setRecwSettleType, '')
						--,wType = @setRecwType
						--,wAgentCodeIn = @setRecwAgentCodeIn
						wCompCodeIn = @setRecwCompCodeIn
						--,wCurrCode = @setRecwCurrCode
						--,wFxRate = @setRecwFxRate
						,wAgentCodeIn01 = @setRecwAgentCodeIn01
						,wAgentCodeIn02 = @setRecwAgentCodeIn02
						,wAgentCodeIn03 = @setRecwAgentCodeIn03
						,wAgentCodeIn04 = @setRecwAgentCodeIn04
						,wAgentCodeIn05 = @setRecwAgentCodeIn05
						,wAgentCodeIn06 = @setRecwAgentCodeIn06
						,wAgentCodeIn07 = @setRecwAgentCodeIn07
						,wAgentCodeIn08 = @setRecwAgentCodeIn08
						,wAgentCodeIn09 = @setRecwAgentCodeIn09
						,wAgentCodeIn10 = @setRecwAgentCodeIn10
						,wIntroducerCodeIn01 = @setRecwIntroducerCodeIn01
						,wIntroducerCodeIn02 = @setRecwIntroducerCodeIn02
						--,wRollTypeCode = @setRecwRollTypeCode
						,wCompCommRate = @setRecwCompCommRate
						,wCommRate01 = @setRecwCommRate01
						,wCommRate02 = @setRecwCommRate02
						,wCommRate03 = @setRecwCommRate03
						,wCommRate04 = @setRecwCommRate04
						,wCommRate05 = @setRecwCommRate05
						,wCommRate06 = @setRecwCommRate06
						,wCommRate07 = @setRecwCommRate07
						,wCommRate08 = @setRecwCommRate08
						,wCommRate09 = @setRecwCommRate09
						,wCommRate10 = @setRecwCommRate10
						,wIntroCommRate01 = @setRecwIntroCommRate01
						,wIntroCommRate02 = @setRecwIntroCommRate02
						,wCompDrinkRate = @setRecwCompDrinkRate
						,wDrinkRate01 = @setRecwDrinkRate01
						,wDrinkRate02 = @setRecwDrinkRate02
						,wDrinkRate03 = @setRecwDrinkRate03
						,wDrinkRate04 = @setRecwDrinkRate04
						,wDrinkRate05 = @setRecwDrinkRate05
						,wDrinkRate06 = @setRecwDrinkRate06
						,wDrinkRate07 = @setRecwDrinkRate07
						,wDrinkRate08 = @setRecwDrinkRate08
						,wDrinkRate09 = @setRecwDrinkRate09
						,wDrinkRate10 = @setRecwDrinkRate10
						,wIntroDrinkRate01 = @setRecwIntroDrinkRate01
						,wIntroDrinkRate02 = @setRecwIntroDrinkRate02
						,wStatus = @setRecwStatus
						,wUpdBy = @setRecwUpdBy
						,wUpdDt = @setRecwUpdDt
						,wDrinkToCashRate = @setRecwDrinkToCashRate					
						,wDrinkToCashRate_Share = @setRecwDrinkToCashRate_Share
						,wDrinkPeriod = @setRecwDrinkPeriod
						,wDrinkStatus = @setRecwDrinkStatus
						,wUpdBy_Drink = @setRecwUpdBy_Drink
						,wUpdDt_Drink = @setRecwUpdDt_Drink
						--,wEffectYearMth = @setRecwEffectYearMth
						--,wExpireYearMth = @setRecwExpireYearMth					
						--,wLineGrp = @setRecwLineGrp
						,wAgentLevel01 = @setRecwAgentLevel01
						,wAgentLevel02 = @setRecwAgentLevel02
						,wAgentLevel03 = @setRecwAgentLevel03
						,wAgentLevel04 = @setRecwAgentLevel04
						,wAgentLevel05 = @setRecwAgentLevel05
						,wAgentLevel06 = @setRecwAgentLevel06
						,wAgentLevel07 = @setRecwAgentLevel07
						,wAgentLevel08 = @setRecwAgentLevel08
						,wAgentLevel09 = @setRecwAgentLevel09
						,wAgentLevel10 = @setRecwAgentLevel10
						,wSettleCurrCode = @setRecwSettleCurrCode
						,wRemark = @setRecwRemark
						,wRewardsCodeIn01 = @setRecwRewardsCodeIn01
						,wRewardsCommRate01 = @setRecwRewardsCommRate01
						,wRewardsDrinkRate01 = @setRecwRewardsDrinkRate01
					WHERE RowID = @setRecRowID

				INSERT INTO @sRtnSettleItemList
						( RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498wChipCode, 
							wSettleType, wType, wAgentCodeIn, wCompCodeIn,
							wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
							wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
							wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06,
							wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate,
							wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07,
							wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt,
							wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth,
							wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05,
							wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate,
							wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
							wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01, wOrgRowID )
				SELECT esis.RowID, esis.wItemSetCodeIn, esis.wCompNo, esis.wPeriodCodeIn,--OP#29498 esis.wChipCode, 
						esis.wSettleType, esis.wType,
						esis.wAgentCodeIn, esis.wCompCodeIn, esis.wAgentCodeIn01, esis.wAgentCodeIn02, esis.wAgentCodeIn03,
						esis.wAgentCodeIn04, esis.wAgentCodeIn05, esis.wAgentCodeIn06, esis.wAgentCodeIn07, esis.wAgentCodeIn08,
						esis.wAgentCodeIn09, esis.wAgentCodeIn10, esis.wIntroducerCodeIn01, esis.wIntroducerCodeIn02, esis.wRollTypeCode,
						esis.wCompCommRate, esis.wCommRate01, esis.wCommRate02, esis.wCommRate03, esis.wCommRate04, esis.wCommRate05,
						esis.wCommRate06, esis.wCommRate07, esis.wCommRate08, esis.wCommRate09, esis.wCommRate10, esis.wIntroCommRate01,
						esis.wIntroCommRate02, esis.wCompDrinkRate, esis.wDrinkRate01, esis.wDrinkRate02, esis.wDrinkRate03,
						esis.wDrinkRate04, esis.wDrinkRate05, esis.wDrinkRate06, esis.wDrinkRate07, esis.wDrinkRate08, esis.wDrinkRate09,
						esis.wDrinkRate10, esis.wIntroDrinkRate01, esis.wIntroDrinkRate02, esis.wStatus, esis.wUpdBy, esis.wUpdDt,
						esis.wDrinkToCashRate, esis.wDrinkPeriod, esis.wDrinkStatus, esis.wUpdBy_Drink, esis.wUpdDt_Drink,
						esis.wEffectYearMth, esis.wExpireYearMth, esis.wDrinkToCashRate_Share, esis.wLineGrp, esis.wAgentLevel01,
						esis.wAgentLevel02, esis.wAgentLevel03, esis.wAgentLevel04, esis.wAgentLevel05, esis.wAgentLevel06,
						esis.wAgentLevel07, esis.wAgentLevel08, esis.wAgentLevel09, esis.wAgentLevel10, esis.wCurrCode, esis.wFxRate,
						esis.wSettleCurrCode, esis.wRemark, --OP#29498 esis.wPlayType, 
						esis.wCageCodeIn, @setRecwRewardsCodeIn01, @setRecwRewardsCommRate01, @setRecwRewardsDrinkRate01, @setRecRowID
				FROM dbo.eSettleItemSetV2 esis
				WHERE esis.RowID = @setRecRowID
			END
		END

		-- ********************************************************************************************************************
        -- if Agent 1,2,3 introducer or some line , need to update all type, otherwise copy setting only
		SET @ridPrvRecSkip = - 1;
		IF (EXISTS (SELECT * FROM #prvSettleItemTemp))
		BEGIN
			SET @ridPrvRecSkip = (SELECT RowID FROM #prvSettleItemTemp)
		END

		-----
		IF (@changeAgent = 1)
		BEGIN
			-- change Agent (need to copy to all Company) (eg. 10,15,16,18,31), 全球 Setting (no need to filter locationGrp)
			INSERT INTO #changeLstTemp
					(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
						wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
					 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
					 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
					 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					 wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
					 wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
					 wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
					 wCurrCode, wFxRate, wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
					 wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01)
				SELECT 
					 RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
					 wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
					 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
					 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
					 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					 wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
					 wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
					 wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
					 wCurrCode, wFxRate, wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
					 wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
				FROM dbo.eSettleItemSetV2
				WHERE RowID != @ridSkip
					AND RowID != @ridPrvRecSkip
					AND (wEffectYearMth <= @NewYearMth AND (wExpireYearMth = '' OR wExpireYearMth >= @NewYearMth))
					AND wAgentCodeIn = @wAgentCodeIn 
					AND wType = @wType
					AND wCurrCode = @wCurrCode
		END
		ELSE IF (@changeCommonSetting = 1)
		BEGIN
			-- change Common setting (need to copy to same location grp and some setting base on drinkGrp) (eg. 10,15,16,18)
			INSERT INTO #changeLstTemp
					(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
						wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
					 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
					 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
					 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					 wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
					 wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
					 wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
					 wCurrCode, wFxRate, wSettleCurrCode, wRemark,--OP#29498 wPlayType, 
					 wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01)
				SELECT 
					 RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
					 wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
					 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
					 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
					 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					 wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
					 wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
					 wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
					 wCurrCode, wFxRate, wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
					 wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
				FROM dbo.eSettleItemSetV2
				WHERE RowID != @ridSkip
					AND RowID != @ridPrvRecSkip
					AND (wEffectYearMth <= @NewYearMth AND (wExpireYearMth = '' OR wExpireYearMth >= @NewYearMth))
					AND wAgentCodeIn = @wAgentCodeIn 
					AND wType = @wType
					AND wLineGrp = @wLineGrp
					AND wCompNo In (Select wCompNo From #copyCompNoLstTemp Where wType = 'LOCGRP')
		END
		ELSE IF (@copyAgentSetting = 1)
		BEGIN
			-- change Setting (need to copy setting to CompNo which include at Copy Comp List)  (eg. 10,15,16)
			INSERT INTO #changeLstTemp
					(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn,--OP#29498  wChipCode, 
						wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
					 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
					 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
					 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					 wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
					 wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
					 wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
					 wCurrCode, wFxRate, wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
					 wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01)
				SELECT 
					 RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
					 wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
					 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
					 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
					 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					 wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
					 wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
					 wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
					 wCurrCode, wFxRate, wSettleCurrCode, wRemark,--OP#29498 wPlayType, 
					 wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
				FROM dbo.eSettleItemSetV2
				WHERE RowID != @ridSkip
					AND RowID != @ridPrvRecSkip
					AND (wEffectYearMth <= @NewYearMth AND (wExpireYearMth = '' OR wExpireYearMth >= @NewYearMth))
					AND wAgentCodeIn = @wAgentCodeIn 
					AND wType = @wType
					AND wRollTypeCode = @wRollTypeCode
					AND (@sIsAllSelectModeCompNo ='N' Or
							(@sIsAllSelectModeCompNo='Y' --OP#29498 And wChipCode = @wChipCode 
								And wCurrCode =@wCurrCode)
						)
					AND wCompNo In (Select wCompNo From #copyCompNoLstTemp Where wType = 'AGENT')
					AND wCurrCode = @wCurrCode

			-- 拎要Copy既Setting時, 如果要Copy既Setting個wEffectYearMth後過Base果條, 會拎唔到, 所以再重新拎多1次, 拎最新果條
			INSERT INTO #changeLstTemp
					(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
						wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04,
					 wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode,
					 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
					 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
					 wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
					 wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, 
					 wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
					 wCurrCode, wFxRate, wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
					 wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01)
				SELECT 
					 s.RowID, s.wItemSetCodeIn, s.wCompNo, s.wPeriodCodeIn, --OP#29498 s.wChipCode, 
					 s.wSettleType, s.wType, s.wAgentCodeIn, s.wCompCodeIn, s.wAgentCodeIn01, s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04,
					 s.wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, s.wAgentCodeIn08, s.wAgentCodeIn09, s.wAgentCodeIn10, s.wIntroducerCodeIn01, s.wIntroducerCodeIn02, s.wRollTypeCode,
					 s.wCompCommRate, s.wCommRate01, s.wCommRate02, s.wCommRate03, s.wCommRate04, s.wCommRate05, s.wCommRate06, s.wCommRate07, s.wCommRate08, s.wCommRate09, s.wCommRate10, 
					 s.wIntroCommRate01, s.wIntroCommRate02, s.wCompDrinkRate, s.wDrinkRate01, s.wDrinkRate02, s.wDrinkRate03, s.wDrinkRate04, s.wDrinkRate05, s.wDrinkRate06, s.wDrinkRate07, 
					 s.wDrinkRate08, s.wDrinkRate09, s.wDrinkRate10, s.wIntroDrinkRate01, s.wIntroDrinkRate02, s.wStatus, s.wUpdBy, s.wUpdDt, s.wDrinkToCashRate, s.wDrinkPeriod, 
					 s.wDrinkStatus, s.wUpdBy_Drink, s.wUpdDt_Drink, s.wEffectYearMth, s.wExpireYearMth, s.wDrinkToCashRate_Share, s.wLineGrp, s.wAgentLevel01, s.wAgentLevel02, 
					 s.wAgentLevel03, s.wAgentLevel04, s.wAgentLevel05, s.wAgentLevel06, s.wAgentLevel07, s.wAgentLevel08, s.wAgentLevel09, s.wAgentLevel10, 
					 s.wCurrCode, s.wFxRate, s.wSettleCurrCode, s.wRemark, --OP#29498 s.wPlayType, 
					 s.wCageCodeIn, s.wRewardsCodeIn01, s.wRewardsCommRate01, s.wRewardsDrinkRate01
				FROM dbo.eSettleItemSetV2 s
				LEFT JOIN #changeLstTemp clt
					ON clt.wAgentCodeIn = s.wAgentCodeIn
					AND clt.wType = s.wType
					AND clt.wRollTypeCode = s.wRollTypeCode
					AND clt.wCurrCode = s.wCurrCode
					--OP#29498	AND clt.wChipCode = s.wChipCode
				WHERE s.RowID != @ridSkip
					AND s.RowID != @ridPrvRecSkip
					AND s.wExpireYearMth = ''
					AND s.wAgentCodeIn = @wAgentCodeIn 
					AND s.wType = @wType
					AND s.wRollTypeCode = @wRollTypeCode
					AND (@sIsAllSelectModeCompNo ='N' Or
							(@sIsAllSelectModeCompNo='Y' --OP#29498 And s.wChipCode = @wChipCode 
								And s.wCurrCode =@wCurrCode)
						)
					AND s.wCompNo In (Select wCompNo From #copyCompNoLstTemp Where wType = 'AGENT')
					AND s.wCurrCode = @wCurrCode
					AND clt.wAgentCodeIn IS NULL
		END

--select @ridSkip, @ridPrvRecSkip
--select * from #copyCompNoLstTemp;
--select * from #changeLstTemp; 

		-- ********************************************************************************************************************
		IF (@changeAgent = 1 OR @changeCommonSetting = 1 OR @copyAgentSetting = 1)
		BEGIN
			DECLARE getemp_curs CURSOR
			FOR
			SELECT 
				RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn,--OP#29498 wChipCode, 
				wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
				wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
				wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
				wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
				wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
				wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
				wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, 
				wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, 
				wAgentLevel08, wAgentLevel09, wAgentLevel10, 
				wCurrCode, wFxRate, wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
				wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
			FROM #changeLstTemp
			OPEN getemp_curs
			FETCH NEXT
			FROM getemp_curs
			INTO @cRowID, @cwItemSetCodeIn, @cwCompNo, @cwPeriodCodeIn, --OP#29498 @cwChipCode, 
				  @cwSettleType, @cwType, @cwAgentCodeIn, @cwCompCodeIn
				, @cwAgentCodeIn01, @cwAgentCodeIn02, @cwAgentCodeIn03, @cwAgentCodeIn04, @cwAgentCodeIn05, @cwAgentCodeIn06, @cwAgentCodeIn07
				, @cwAgentCodeIn08, @cwAgentCodeIn09, @cwAgentCodeIn10
				, @cwIntroducerCodeIn01, @cwIntroducerCodeIn02, @cwRollTypeCode, @cwCompCommRate
				, @cwCommRate01, @cwCommRate02, @cwCommRate03, @cwCommRate04, @cwCommRate05, @cwCommRate06, @cwCommRate07, @cwCommRate08, @cwCommRate09, @cwCommRate10
				, @cwIntroCommRate01, @cwIntroCommRate02, @cwCompDrinkRate
				, @cwDrinkRate01, @cwDrinkRate02, @cwDrinkRate03, @cwDrinkRate04, @cwDrinkRate05, @cwDrinkRate06, @cwDrinkRate07, @cwDrinkRate08, @cwDrinkRate09, @cwDrinkRate10
				, @cwIntroDrinkRate01, @cwIntroDrinkRate02, @cwStatus, @cwUpdBy, @cwUpdDt, @cwDrinkToCashRate, @cwDrinkPeriod
				, @cwDrinkStatus, @cwUpdBy_Drink, @cwUpdDt_Drink, @cwEffectYearMth, @cwExpireYearMth, @cwDrinkToCashRate_Share, @cwLineGrp
				, @cwAgentLevel01, @cwAgentLevel02, @cwAgentLevel03, @cwAgentLevel04, @cwAgentLevel05, @cwAgentLevel06, @cwAgentLevel07
				, @cwAgentLevel08, @cwAgentLevel09, @cwAgentLevel10
				, @cwCurrCode, @cwFxRate, @cwSettleCurrCode, @cwRemark, --OP#29498 @cwPlayType, 
				@cwCageCodeIn, @cwRewardsCodeIn01, @cwRewardsCommRate01, @cwRewardsDrinkRate01
			WHILE @@FETCH_STATUS = 0
			BEGIN
				-- PeriodCodeIn Format ***
				DECLARE @newCageCode VARCHAR(50), @checkYearMth VARCHAR(6), @cwYearMth VARCHAR(6), @OrgYearMth VARCHAR(6);
				SELECT @newCageCode = mc.wCageCode FROM dbo.mCage mc WHERE mc.wCompNo = @cwCompNo AND mc.wCageCodeIn = @cwCageCodeIn

				-- 原方法會update原紀錄令 ExpireYearMth > EffectYearMth, 所以更新Check是否新增record的方法
				SET @cwYearMth = dbo.fnGetPeriodCodeInYearMth(@cwPeriodCodeIn, 'N', 'N');
				SET @OrgYearMth = dbo.fnGetPeriodCodeInYearMth(@wPeriodCodeIn, 'N', 'N');
				SET @checkYearMth = CASE WHEN @cwYearMth > @OrgYearMth THEN @cwYearMth ELSE @OrgYearMth END;

				SET @newPeriodCodeIn = 
						SUBSTRING(@cwPeriodCodeIn, 1, CHARINDEX('_', @cwPeriodCodeIn) - 1) + '_' + 
						@checkYearMth + '_' + @newCageCode
						--SUBSTRING(@cwPeriodCodeIn, LEN(@cwPeriodCodeIn) - CHARINDEX('_', REVERSE(@cwPeriodCodeIn)) + 2, CHARINDEX('_', REVERSE(@cwPeriodCodeIn)) - 1)
				-----
				IF (@cwPeriodCodeIn != @newPeriodCodeIn)
				BEGIN
					SET @prvExpirePeriod = @cwExpireYearMth
					SET @cwExpireYearMth = @prevYearMth
					-----
					UPDATE dbo.eSettleItemSetV2 SET wExpireYearMth = @prevYearMth WHERE RowID = @cRowID
					--- CREATE New record
					SET @addnew = 1
					SET @setRecRowID = isnull(@cRowID, 0)
					SET @setRecwItemSetCodeIn = isnull(@cwItemSetCodeIn, '')
					SET @setRecwCompNo = isnull(@cwCompNo, 0)
					SET @setRecwCageCodeIn = ISNULL(@cwCageCodeIn, '')
					SET @setRecwPeriodCodeIn = isnull(@cwPeriodCodeIn, '')
					--OP#29498	SET @setRecwChipCode = isnull(@cwChipCode, '')
					SET @setRecwSettleType = isnull(@cwSettleType, '')
					SET @setRecwType = @cwType
					SET @setRecwAgentCodeIn = @cwAgentCodeIn
					SET @setRecwCompCodeIn = @cwCompCodeIn
					SET @setRecwCurrCode = @cwCurrCode
					SET @setRecwFxRate = @cwFxRate
					SET @setRecwAgentCodeIn01 = @cwAgentCodeIn01
					SET @setRecwAgentCodeIn02 = @cwAgentCodeIn02
					SET @setRecwAgentCodeIn03 = @cwAgentCodeIn03
					SET @setRecwAgentCodeIn04 = @cwAgentCodeIn04
					SET @setRecwAgentCodeIn05 = @cwAgentCodeIn05
					SET @setRecwAgentCodeIn06 = @cwAgentCodeIn06
					SET @setRecwAgentCodeIn07 = @cwAgentCodeIn07
					SET @setRecwAgentCodeIn08 = @cwAgentCodeIn08
					SET @setRecwAgentCodeIn09 = @cwAgentCodeIn09
					SET @setRecwAgentCodeIn10 = @cwAgentCodeIn10
					SET @setRecwIntroducerCodeIn01 = @cwIntroducerCodeIn01
					SET @setRecwIntroducerCodeIn02 = @cwIntroducerCodeIn02
					SET @setRecwRollTypeCode = @cwRollTypeCode
					SET @setRecwCompCommRate = @cwCompCommRate
					SET @setRecwCommRate01 = @cwCommRate01
					SET @setRecwCommRate02 = @cwCommRate02
					SET @setRecwCommRate03 = @cwCommRate03
					SET @setRecwCommRate04 = @cwCommRate04
					SET @setRecwCommRate05 = @cwCommRate05
					SET @setRecwCommRate06 = @cwCommRate06
					SET @setRecwCommRate07 = @cwCommRate07
					SET @setRecwCommRate08 = @cwCommRate08
					SET @setRecwCommRate09 = @cwCommRate09
					SET @setRecwCommRate10 = @cwCommRate10
					SET @setRecwIntroCommRate01 = @cwIntroCommRate01
					SET @setRecwIntroCommRate02 = @cwIntroCommRate02
					SET @setRecwCompDrinkRate = @cwCompDrinkRate
					SET @setRecwDrinkRate01 = @cwDrinkRate01
					SET @setRecwDrinkRate02 = @cwDrinkRate02
					SET @setRecwDrinkRate03 = @cwDrinkRate03
					SET @setRecwDrinkRate04 = @cwDrinkRate04
					SET @setRecwDrinkRate05 = @cwDrinkRate05
					SET @setRecwDrinkRate06 = @cwDrinkRate06
					SET @setRecwDrinkRate07 = @cwDrinkRate07
					SET @setRecwDrinkRate08 = @cwDrinkRate08
					SET @setRecwDrinkRate09 = @cwDrinkRate09
					SET @setRecwDrinkRate10 = @cwDrinkRate10
					SET @setRecwIntroDrinkRate01 = @cwIntroDrinkRate01
					SET @setRecwIntroDrinkRate02 = @cwIntroDrinkRate02
					SET @setRecwStatus = @cwStatus
					SET @setRecwUpdBy = @cwUpdBy
					SET @setRecwUpdDt = @cwUpdDt
					SET @setRecwDrinkToCashRate = @cwDrinkToCashRate
					SET @setRecwDrinkToCashRate_Share = @cwDrinkToCashRate_Share
					SET @setRecwDrinkPeriod = @cwDrinkPeriod
					SET @setRecwDrinkStatus = @cwDrinkStatus
					SET @setRecwUpdBy_Drink = @cwUpdBy_Drink
					SET @setRecwUpdDt_Drink = @cwUpdDt_Drink
					SET @setRecwEffectYearMth = @cwEffectYearMth
					SET @setRecwExpireYearMth = @cwExpireYearMth					
					SET @setRecwLineGrp = @cwLineGrp
					SET @setRecwAgentLevel01 = @cwAgentLevel01
					SET @setRecwAgentLevel02 = @cwAgentLevel02
					SET @setRecwAgentLevel03 = @cwAgentLevel03
					SET @setRecwAgentLevel04 = @cwAgentLevel04
					SET @setRecwAgentLevel05 = @cwAgentLevel05
					SET @setRecwAgentLevel06 = @cwAgentLevel06
					SET @setRecwAgentLevel07 = @cwAgentLevel07
					SET @setRecwAgentLevel08 = @cwAgentLevel08
					SET @setRecwAgentLevel09 = @cwAgentLevel09
					SET @setRecwAgentLevel10 = @cwAgentLevel10
					SET @setRecwSettleCurrCode = @cwSettleCurrCode
					SET @setRecwRemark = @cwRemark
					--OP#29498 SET @setRecwPlayType = @cwPlayType
					SET @setRecwRewardsCodeIn01 = @cwRewardsCodeIn01
					SET @setRecwRewardsCommRate01 = @cwRewardsCommRate01
					SET @setRecwRewardsDrinkRate01 = @cwRewardsDrinkRate01
					-----
					--EXEC dbo.spaGetRowID @pRowCompNo, 'eSettleItemSetV2', 1, @sRID OUTPUT
					EXEC spa.GetRowId @pRowCompNo, 'eSettleItemSetV2', @sRID OUTPUT					
					SET @setRecRowID = @sRID
					SET @setRecwItemSetCodeIn = CAST(@sRID AS VARCHAR(max))
					SET @setRecwPeriodCodeIn = @newPeriodCodeIn
					SET @setRecwEffectYearMth = @NewYearMth
					SET @setRecwExpireYearMth = @prvExpirePeriod
				END
				ELSE
				BEGIN
					SET @addnew = 0
					SET @setRecRowID = isnull(@cRowID, 0)
					SET @setRecwItemSetCodeIn = isnull(@cwItemSetCodeIn, '')
					SET @setRecwCompNo = isnull(@cwCompNo, 0)
					SET @setRecwCageCodeIn = ISNULL(@cwCageCodeIn, '')
					SET @setRecwPeriodCodeIn = isnull(@cwPeriodCodeIn, '')
					--OP#29498 SET @setRecwChipCode = isnull(@cwChipCode, '')
					SET @setRecwSettleType = isnull(@cwSettleType, '')
					SET @setRecwType = @cwType
					SET @setRecwAgentCodeIn = @cwAgentCodeIn
					SET @setRecwCompCodeIn = @cwCompCodeIn
					SET @setRecwCurrCode = @cwCurrCode
					SET @setRecwFxRate = @cwFxRate
					SET @setRecwAgentCodeIn01 = @cwAgentCodeIn01
					SET @setRecwAgentCodeIn02 = @cwAgentCodeIn02
					SET @setRecwAgentCodeIn03 = @cwAgentCodeIn03
					SET @setRecwAgentCodeIn04 = @cwAgentCodeIn04
					SET @setRecwAgentCodeIn05 = @cwAgentCodeIn05
					SET @setRecwAgentCodeIn06 = @cwAgentCodeIn06
					SET @setRecwAgentCodeIn07 = @cwAgentCodeIn07
					SET @setRecwAgentCodeIn08 = @cwAgentCodeIn08
					SET @setRecwAgentCodeIn09 = @cwAgentCodeIn09
					SET @setRecwAgentCodeIn10 = @cwAgentCodeIn10
					SET @setRecwIntroducerCodeIn01 = @cwIntroducerCodeIn01
					SET @setRecwIntroducerCodeIn02 = @cwIntroducerCodeIn02
					SET @setRecwRollTypeCode = @cwRollTypeCode
					SET @setRecwCompCommRate = @cwCompCommRate
					SET @setRecwCommRate01 = @cwCommRate01
					SET @setRecwCommRate02 = @cwCommRate02
					SET @setRecwCommRate03 = @cwCommRate03
					SET @setRecwCommRate04 = @cwCommRate04
					SET @setRecwCommRate05 = @cwCommRate05
					SET @setRecwCommRate06 = @cwCommRate06
					SET @setRecwCommRate07 = @cwCommRate07
					SET @setRecwCommRate08 = @cwCommRate08
					SET @setRecwCommRate09 = @cwCommRate09
					SET @setRecwCommRate10 = @cwCommRate10
					SET @setRecwIntroCommRate01 = @cwIntroCommRate01
					SET @setRecwIntroCommRate02 = @cwIntroCommRate02
					SET @setRecwCompDrinkRate = @cwCompDrinkRate
					SET @setRecwDrinkRate01 = @cwDrinkRate01
					SET @setRecwDrinkRate02 = @cwDrinkRate02
					SET @setRecwDrinkRate03 = @cwDrinkRate03
					SET @setRecwDrinkRate04 = @cwDrinkRate04
					SET @setRecwDrinkRate05 = @cwDrinkRate05
					SET @setRecwDrinkRate06 = @cwDrinkRate06
					SET @setRecwDrinkRate07 = @cwDrinkRate07
					SET @setRecwDrinkRate08 = @cwDrinkRate08
					SET @setRecwDrinkRate09 = @cwDrinkRate09
					SET @setRecwDrinkRate10 = @cwDrinkRate10
					SET @setRecwIntroDrinkRate01 = @cwIntroDrinkRate01
					SET @setRecwIntroDrinkRate02 = @cwIntroDrinkRate02
					SET @setRecwStatus = @cwStatus
					SET @setRecwUpdBy = @cwUpdBy
					SET @setRecwUpdDt = @cwUpdDt
					SET @setRecwDrinkToCashRate = @cwDrinkToCashRate
					SET @setRecwDrinkToCashRate_Share = @cwDrinkToCashRate_Share
					SET @setRecwDrinkPeriod = @cwDrinkPeriod
					SET @setRecwDrinkStatus = @cwDrinkStatus
					SET @setRecwUpdBy_Drink = @cwUpdBy_Drink
					SET @setRecwUpdDt_Drink = @cwUpdDt_Drink
					SET @setRecwEffectYearMth = @cwEffectYearMth
					SET @setRecwExpireYearMth = @cwExpireYearMth
					SET @setRecwLineGrp = @cwLineGrp
					SET @setRecwAgentLevel01 = @cwAgentLevel01
					SET @setRecwAgentLevel02 = @cwAgentLevel02
					SET @setRecwAgentLevel03 = @cwAgentLevel03
					SET @setRecwAgentLevel04 = @cwAgentLevel04
					SET @setRecwAgentLevel05 = @cwAgentLevel05
					SET @setRecwAgentLevel06 = @cwAgentLevel06
					SET @setRecwAgentLevel07 = @cwAgentLevel07
					SET @setRecwAgentLevel08 = @cwAgentLevel08
					SET @setRecwAgentLevel09 = @cwAgentLevel09
					SET @setRecwAgentLevel10 = @cwAgentLevel10
					SET @setRecwSettleCurrCode = @cwSettleCurrCode
					SET @setRecwRemark = @cwRemark
					--OP#29498 SET @setRecwPlayType = @cwPlayType
					SET @setRecwRewardsCodeIn01 = @cwRewardsCodeIn01
					SET @setRecwRewardsCommRate01 = @cwRewardsCommRate01
					SET @setRecwRewardsDrinkRate01 = @cwRewardsDrinkRate01
				END

			 --OP#31524 用於Sync到AgentProfileCommSet 對比股東佣金,以及Drink有沒改
			  INSERT INTO #settleItemOrg_SetSettleItemSet(
				RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
					wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, 
					wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
					wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,
					wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, 
					wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, 
					wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, 
					wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode,
					wRemark, --OP#29498 wPlayType, 
					wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01)
                 SELECT es.RowID, es.wItemSetCodeIn, es.wCompNo, es.wPeriodCodeIn, --OP#29498 es.wChipCode, 
				 	es.wSettleType, es.wType, es.wAgentCodeIn, es.wCompCodeIn, es.wAgentCodeIn01, es.wAgentCodeIn02, es.wAgentCodeIn03, es.wAgentCodeIn04, es.wAgentCodeIn05, es.wAgentCodeIn06, es.wAgentCodeIn07, es.wAgentCodeIn08, es.wAgentCodeIn09, es.wAgentCodeIn10, es.wIntroducerCodeIn01, es.wIntroducerCodeIn02, es.wRollTypeCode, es.wCompCommRate, es.wCommRate01, es.wCommRate02, es.wCommRate03, es.wCommRate04, es.wCommRate05, es.wCommRate06, es.wCommRate07, es.wCommRate08, es.wCommRate09, es.wCommRate10, es.wIntroCommRate01, es.wIntroCommRate02, es.wCompDrinkRate, es.wDrinkRate01, es.wDrinkRate02, es.wDrinkRate03, es.wDrinkRate04, es.wDrinkRate05, es.wDrinkRate06, es.wDrinkRate07, es.wDrinkRate08, es.wDrinkRate09, es.wDrinkRate10, es.wIntroDrinkRate01, es.wIntroDrinkRate02, es.wStatus, es.wUpdBy, es.wUpdDt, es.wDrinkToCashRate, es.wDrinkPeriod, es.wDrinkStatus, es.wUpdBy_Drink, es.wUpdDt_Drink, es.wEffectYearMth, es.wExpireYearMth, es.wDrinkToCashRate_Share, es.wLineGrp, es.wAgentLevel01, es.wAgentLevel02, es.wAgentLevel03, es.wAgentLevel04, es.wAgentLevel05, es.wAgentLevel06, es.wAgentLevel07, es.wAgentLevel08, es.wAgentLevel09, 
				 es.wAgentLevel10, es.wCurrCode, es.wFxRate, es.wSettleCurrCode, es.wRemark, --OP#29498 es.wPlayType, 
				 es.wCageCodeIn, es.wRewardsCodeIn01, es.wRewardsCommRate01, es.wRewardsDrinkRate01 
					FROM  dbo.eSettleItemSetV2 es
					WHERE es.RowID = @setRecRowID;
				-----
				-- Change Agent
				SET @cwStatus = 'O'
				IF (@changeAgent = 1)	
				BEGIN
					SET @setRecwAgentCodeIn01 = @wAgentCodeIn01
					SET @setRecwAgentCodeIn02 = @wAgentCodeIn02
					SET @setRecwAgentCodeIn03 = @wAgentCodeIn03
					SET @setRecwAgentCodeIn04 = @wAgentCodeIn04
					SET @setRecwAgentCodeIn05 = @wAgentCodeIn05
					SET @setRecwAgentCodeIn06 = @wAgentCodeIn06
					SET @setRecwAgentCodeIn07 = @wAgentCodeIn07
					SET @setRecwAgentCodeIn08 = @wAgentCodeIn08
					SET @setRecwAgentCodeIn09 = @wAgentCodeIn09
					SET @setRecwIntroducerCodeIn01 = @wIntroducerCodeIn01
					SET @setRecwIntroducerCodeIn02 = @wIntroducerCodeIn02
					SET @setRecwAgentLevel01 = @wAgentLevel01
					SET @setRecwAgentLevel02 = @wAgentLevel02
					SET @setRecwAgentLevel03 = @wAgentLevel03
					SET @setRecwAgentLevel04 = @wAgentLevel04
					SET @setRecwAgentLevel05 = @wAgentLevel05
					SET @setRecwAgentLevel06 = @wAgentLevel06
					SET @setRecwAgentLevel07 = @wAgentLevel07
					SET @setRecwAgentLevel08 = @wAgentLevel08
					SET @setRecwAgentLevel09 = @wAgentLevel09
					SET @setRecwAgentLevel10 = @wAgentLevel10
					SET @setRecwRewardsCodeIn01 = @cwRewardsCodeIn01
					-- SET @setRecwRemark = @wRemark
				END
				-----
				-- change common setting of same location Grp
				IF (@changeCommonSetting = 1)	
				BEGIN
					IF (select count(*) from #copyCompNoLstTemp Where wType ='DRINKGRP' And wCompNo = @setRecwCompNo) > 0 BEGIN
						SET @setRecwDrinkToCashRate = @wDrinkToCashRate
						SET @setRecwDrinkToCashRate_Share = @wDrinkToCashRate_Share
					END
					IF (select count(*) from #copyCompNoLstTemp Where wType ='LOCGRP' And wCompNo = @setRecwCompNo) > 0 BEGIN
						SET @setRecwSettleCurrCode = @wSettleCurrCode
					END
				END
				-----
				-- copy agent setting
				IF (@copyAgentSetting = 1
						AND (select count(*) from #copyCompNoLstTemp Where wType ='AGENT' And wCompNo = @setRecwCompNo) > 0 
						AND @setRecwRollTypeCode = isnull(@wRollTypeCode, '')
						AND (@sIsAllSelectModeCompNo ='N' Or
							(@sIsAllSelectModeCompNo='Y' --OP#29498 And @setRecwChipCode = isnull(@wChipCode,'') 
							And @setRecwCurrCode = isnull(@wCurrCode,'')))
						)
				BEGIN
					SET @setRecwCompCommRate = @wCompCommRate
					SET @setRecwCommRate01 = @wCommRate01
					SET @setRecwCommRate02 = @wCommRate02
					SET @setRecwCommRate03 = @wCommRate03
					SET @setRecwCommRate04 = @wCommRate04
					SET @setRecwCommRate05 = @wCommRate05
					SET @setRecwCommRate06 = @wCommRate06
					SET @setRecwCommRate07 = @wCommRate07
					SET @setRecwCommRate08 = @wCommRate08
					SET @setRecwCommRate09 = @wCommRate09
					SET @setRecwCommRate10 = @wCommRate10
					SET @setRecwIntroCommRate01 = @wIntroCommRate01
					SET @setRecwIntroCommRate02 = @wIntroCommRate02
					SET @setRecwCompDrinkRate = @wCompDrinkRate
					SET @setRecwDrinkRate01 = @wDrinkRate01
					SET @setRecwDrinkRate02 = @wDrinkRate02
					SET @setRecwDrinkRate03 = @wDrinkRate03
					SET @setRecwDrinkRate04 = @wDrinkRate04
					SET @setRecwDrinkRate05 = @wDrinkRate05
					SET @setRecwDrinkRate06 = @wDrinkRate06
					SET @setRecwDrinkRate07 = @wDrinkRate07
					SET @setRecwDrinkRate08 = @wDrinkRate08
					SET @setRecwDrinkRate09 = @wDrinkRate09
					SET @setRecwDrinkRate10 = @wDrinkRate10
					SET @setRecwIntroDrinkRate01 = @wIntroDrinkRate01
					SET @setRecwIntroDrinkRate02 = @wIntroDrinkRate02
					SET @setRecwStatus = @wStatus
					SET @setRecwRemark = @wRemark
					SET @setRecwRewardsCommRate01 = @wRewardsCommRate01
					SET @setRecwRewardsDrinkRate01 = @wRewardsDrinkRate01
				END
				-----
				SET @setRecwUpdBy = @pUpdBy
				SET @setRecwUpdDt = @sNow
				-----
				IF (@addnew = 1)
				BEGIN
					INSERT INTO dbo.eSettleItemSetV2 
						(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
						wSettleType, wType, wAgentCodeIn, wCompCodeIn, wCurrCode, wFxRate
						, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07
						, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10
						, wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate
						, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07
						, wCommRate08, wCommRate09, wCommRate10
						, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate
						, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07
						, wDrinkRate08, wDrinkRate09, wDrinkRate10
						, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus
						, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp
						, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07
						, wAgentLevel08, wAgentLevel09, wAgentLevel10
						, wSettleCurrCode, wRemark --OP#29498, wPlayType
						, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
						)
					SELECT
						isnull(@setRecRowID, 0), isnull(@setRecwItemSetCodeIn, ''), isnull(@setRecwCompNo, 0), isnull(@setRecwPeriodCodeIn, '') --OP#29498 , isNull(@setRecwChipCode, '')
						, isnull(@setRecwSettleType, ''), @setRecwType, @setRecwAgentCodeIn, @setRecwCompCodeIn, @setRecwCurrCode, @setRecwFxRate
						, @setRecwAgentCodeIn01, @setRecwAgentCodeIn02, @setRecwAgentCodeIn03, @setRecwAgentCodeIn04, @setRecwAgentCodeIn05, @setRecwAgentCodeIn06, @setRecwAgentCodeIn07
						, @setRecwAgentCodeIn08, @setRecwAgentCodeIn09, @setRecwAgentCodeIn10
						, @setRecwIntroducerCodeIn01, @setRecwIntroducerCodeIn02, @setRecwRollTypeCode, @setRecwCompCommRate
						, @setRecwCommRate01, @setRecwCommRate02, @setRecwCommRate03, @setRecwCommRate04, @setRecwCommRate05, @setRecwCommRate06, @setRecwCommRate07
						, @setRecwCommRate08, @setRecwCommRate09, @setRecwCommRate10
						, @setRecwIntroCommRate01, @setRecwIntroCommRate02, @setRecwCompDrinkRate
						, @setRecwDrinkRate01, @setRecwDrinkRate02, @setRecwDrinkRate03, @setRecwDrinkRate04, @setRecwDrinkRate05, @setRecwDrinkRate06, @setRecwDrinkRate07
						, @setRecwDrinkRate08, @setRecwDrinkRate09, @setRecwDrinkRate10
						, @setRecwIntroDrinkRate01, @setRecwIntroDrinkRate02, @setRecwStatus, @setRecwUpdBy, @setRecwUpdDt, @setRecwDrinkToCashRate, @setRecwDrinkPeriod, @setRecwDrinkStatus
						, @setRecwUpdBy_Drink, @setRecwUpdDt_Drink, @setRecwEffectYearMth, @setRecwExpireYearMth, @setRecwDrinkToCashRate_Share, @setRecwLineGrp
						, @setRecwAgentLevel01, @setRecwAgentLevel02, @setRecwAgentLevel03, @setRecwAgentLevel04, @setRecwAgentLevel05, @setRecwAgentLevel06, @setRecwAgentLevel07
						, @setRecwAgentLevel08, @setRecwAgentLevel09, @setRecwAgentLevel10
						, @setRecwSettleCurrCode, @setRecwRemark --OP#29498, @setRecwPlayType
						, @setRecwCageCodeIn, @setRecwRewardsCodeIn01, @setRecwRewardsCommRate01, @setRecwRewardsDrinkRate01


					-- Update #sDataSet to match the record, when Expire old record and add a new record
					--select @cRowID, @setRecRowID
					--select wCompNo, RowID, @setRecRowID from #sDataSet where RowID = @cRowID
					
					UPDATE #sDataSet
						Set
							RowID = @setRecRowID,
							wPeriodCodeIn = @setRecwPeriodCodeIn
						where RowID = @cRowID

					INSERT INTO @sRtnSettleItemList
						( RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
							wSettleType, wType, wAgentCodeIn, wCompCodeIn, wCurrCode, wFxRate,
							wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
							wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
							wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06,
							wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate,
							wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07,
							wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt,
							wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth,
							wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05,
							wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, 
							wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
							wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01, wOrgRowID )
					SELECT
						isnull(@setRecRowID, 0), isnull(@setRecwItemSetCodeIn, ''), isnull(@setRecwCompNo, 0), isnull(@setRecwPeriodCodeIn, '') --OP#29498, isNull(@setRecwChipCode, '')
						, isnull(@setRecwSettleType, ''), @setRecwType, @setRecwAgentCodeIn, @setRecwCompCodeIn, @setRecwCurrCode, @setRecwFxRate
						, @setRecwAgentCodeIn01, @setRecwAgentCodeIn02, @setRecwAgentCodeIn03, @setRecwAgentCodeIn04, @setRecwAgentCodeIn05, @setRecwAgentCodeIn06, @setRecwAgentCodeIn07
						, @setRecwAgentCodeIn08, @setRecwAgentCodeIn09, @setRecwAgentCodeIn10
						, @setRecwIntroducerCodeIn01, @setRecwIntroducerCodeIn02, @setRecwRollTypeCode, @setRecwCompCommRate
						, @setRecwCommRate01, @setRecwCommRate02, @setRecwCommRate03, @setRecwCommRate04, @setRecwCommRate05, @setRecwCommRate06, @setRecwCommRate07
						, @setRecwCommRate08, @setRecwCommRate09, @setRecwCommRate10
						, @setRecwIntroCommRate01, @setRecwIntroCommRate02, @setRecwCompDrinkRate
						, @setRecwDrinkRate01, @setRecwDrinkRate02, @setRecwDrinkRate03, @setRecwDrinkRate04, @setRecwDrinkRate05, @setRecwDrinkRate06, @setRecwDrinkRate07
						, @setRecwDrinkRate08, @setRecwDrinkRate09, @setRecwDrinkRate10
						, @setRecwIntroDrinkRate01, @setRecwIntroDrinkRate02, @setRecwStatus, @setRecwUpdBy, @setRecwUpdDt, @setRecwDrinkToCashRate, @setRecwDrinkPeriod, @setRecwDrinkStatus
						, @setRecwUpdBy_Drink, @setRecwUpdDt_Drink, @setRecwEffectYearMth, @setRecwExpireYearMth, @setRecwDrinkToCashRate_Share, @setRecwLineGrp
						, @setRecwAgentLevel01, @setRecwAgentLevel02, @setRecwAgentLevel03, @setRecwAgentLevel04, @setRecwAgentLevel05, @setRecwAgentLevel06, @setRecwAgentLevel07
						, @setRecwAgentLevel08, @setRecwAgentLevel09, @setRecwAgentLevel10
						, @setRecwSettleCurrCode, @setRecwRemark, --OP#29498 @setRecwPlayType, 
						@setRecwCageCodeIn, @setRecwRewardsCodeIn01, @setRecwRewardsCommRate01, @setRecwRewardsDrinkRate01, @cRowID
					
				END
				ELSE
				BEGIN
					UPDATE dbo.eSettleItemSetV2
						SET --RowID = isnull(@setRecRowID, 0)
							--,wItemSetCodeIn = isnull(@setRecwItemSetCodeIn, '')
							--,wCompNo = isnull(@setRecwCompNo, 0)
							--,wPeriodCodeIn = isnull(@setRecwPeriodCodeIn, '')
							--,wChipCode = isnull(@setRecwChipCode, '')
							--,wSettleType = isnull(@setRecwSettleType, '')
							--,wType = @setRecwType
							--,wAgentCodeIn = @setRecwAgentCodeIn
							wCompCodeIn = @setRecwCompCodeIn
							--,wCurrCode = @setRecwCurrCode
							--,wFxRate = @setRecwFxRate
							,wAgentCodeIn01 = @setRecwAgentCodeIn01
							,wAgentCodeIn02 = @setRecwAgentCodeIn02
							,wAgentCodeIn03 = @setRecwAgentCodeIn03
							,wAgentCodeIn04 = @setRecwAgentCodeIn04
							,wAgentCodeIn05 = @setRecwAgentCodeIn05
							,wAgentCodeIn06 = @setRecwAgentCodeIn06
							,wAgentCodeIn07 = @setRecwAgentCodeIn07
							,wAgentCodeIn08 = @setRecwAgentCodeIn08
							,wAgentCodeIn09 = @setRecwAgentCodeIn09
							,wAgentCodeIn10 = @setRecwAgentCodeIn10
							,wIntroducerCodeIn01 = @setRecwIntroducerCodeIn01
							,wIntroducerCodeIn02 = @setRecwIntroducerCodeIn02
							--,wRollTypeCode = @setRecwRollTypeCode
							,wCompCommRate = @setRecwCompCommRate
							,wCommRate01 = @setRecwCommRate01
							,wCommRate02 = @setRecwCommRate02
							,wCommRate03 = @setRecwCommRate03
							,wCommRate04 = @setRecwCommRate04
							,wCommRate05 = @setRecwCommRate05
							,wCommRate06 = @setRecwCommRate06
							,wCommRate07 = @setRecwCommRate07
							,wCommRate08 = @setRecwCommRate08
							,wCommRate09 = @setRecwCommRate09
							,wCommRate10 = @setRecwCommRate10
							,wIntroCommRate01 = @setRecwIntroCommRate01
							,wIntroCommRate02 = @setRecwIntroCommRate02
							,wCompDrinkRate = @setRecwCompDrinkRate
							,wDrinkRate01 = @setRecwDrinkRate01
							,wDrinkRate02 = @setRecwDrinkRate02
							,wDrinkRate03 = @setRecwDrinkRate03
							,wDrinkRate04 = @setRecwDrinkRate04
							,wDrinkRate05 = @setRecwDrinkRate05
							,wDrinkRate06 = @setRecwDrinkRate06
							,wDrinkRate07 = @setRecwDrinkRate07
							,wDrinkRate08 = @setRecwDrinkRate08
							,wDrinkRate09 = @setRecwDrinkRate09
							,wDrinkRate10 = @setRecwDrinkRate10
							,wIntroDrinkRate01 = @setRecwIntroDrinkRate01
							,wIntroDrinkRate02 = @setRecwIntroDrinkRate02
							,wStatus = @setRecwStatus
							,wUpdBy = @setRecwUpdBy
							,wUpdDt = @setRecwUpdDt
							,wDrinkToCashRate = @setRecwDrinkToCashRate
							,wDrinkPeriod = @setRecwDrinkPeriod
							,wDrinkStatus = @setRecwDrinkStatus
							,wUpdBy_Drink = @setRecwUpdBy_Drink
							,wUpdDt_Drink = @setRecwUpdDt_Drink
							--,wEffectYearMth = @setRecwEffectYearMth
							--,wExpireYearMth = @setRecwExpireYearMth
							,wDrinkToCashRate_Share = @setRecwDrinkToCashRate_Share
							--,wLineGrp = @setRecwLineGrp
							,wAgentLevel01 = @setRecwAgentLevel01
							,wAgentLevel02 = @setRecwAgentLevel02
							,wAgentLevel03 = @setRecwAgentLevel03
							,wAgentLevel04 = @setRecwAgentLevel04
							,wAgentLevel05 = @setRecwAgentLevel05
							,wAgentLevel06 = @setRecwAgentLevel06
							,wAgentLevel07 = @setRecwAgentLevel07
							,wAgentLevel08 = @setRecwAgentLevel08
							,wAgentLevel09 = @setRecwAgentLevel09
							,wAgentLevel10 = @setRecwAgentLevel10
							,wSettleCurrCode = @setRecwSettleCurrCode
							,wRemark = @setRecwRemark
							,wRewardsCodeIn01 = @setRecwRewardsCodeIn01
							,wRewardsCommRate01 = @setRecwRewardsCommRate01
							,wRewardsDrinkRate01 = @setRecwRewardsDrinkRate01
							--,wPlayType = @setRecwPlayType
						WHERE RowID = @setRecRowID


					INSERT INTO @sRtnSettleItemList
							( RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498 wChipCode, 
								wSettleType, wType, wAgentCodeIn, wCompCodeIn,
								wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
								wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02,
								wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06,
								wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate,
								wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07,
								wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt,
								wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth,
								wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05,
								wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate,
								wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
								wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01, wOrgRowID )
					SELECT esis.RowID, esis.wItemSetCodeIn, esis.wCompNo, esis.wPeriodCodeIn,--OP#29498  esis.wChipCode,
							esis.wSettleType, esis.wType,
							esis.wAgentCodeIn, esis.wCompCodeIn, esis.wAgentCodeIn01, esis.wAgentCodeIn02, esis.wAgentCodeIn03,
							esis.wAgentCodeIn04, esis.wAgentCodeIn05, esis.wAgentCodeIn06, esis.wAgentCodeIn07, esis.wAgentCodeIn08,
							esis.wAgentCodeIn09, esis.wAgentCodeIn10, esis.wIntroducerCodeIn01, esis.wIntroducerCodeIn02, esis.wRollTypeCode,
							esis.wCompCommRate, esis.wCommRate01, esis.wCommRate02, esis.wCommRate03, esis.wCommRate04, esis.wCommRate05,
							esis.wCommRate06, esis.wCommRate07, esis.wCommRate08, esis.wCommRate09, esis.wCommRate10, esis.wIntroCommRate01,
							esis.wIntroCommRate02, esis.wCompDrinkRate, esis.wDrinkRate01, esis.wDrinkRate02, esis.wDrinkRate03,
							esis.wDrinkRate04, esis.wDrinkRate05, esis.wDrinkRate06, esis.wDrinkRate07, esis.wDrinkRate08, esis.wDrinkRate09,
							esis.wDrinkRate10, esis.wIntroDrinkRate01, esis.wIntroDrinkRate02, esis.wStatus, esis.wUpdBy, esis.wUpdDt,
							esis.wDrinkToCashRate, esis.wDrinkPeriod, esis.wDrinkStatus, esis.wUpdBy_Drink, esis.wUpdDt_Drink,
							esis.wEffectYearMth, esis.wExpireYearMth, esis.wDrinkToCashRate_Share, esis.wLineGrp, esis.wAgentLevel01,
							esis.wAgentLevel02, esis.wAgentLevel03, esis.wAgentLevel04, esis.wAgentLevel05, esis.wAgentLevel06,
							esis.wAgentLevel07, esis.wAgentLevel08, esis.wAgentLevel09, esis.wAgentLevel10, esis.wCurrCode, esis.wFxRate,
							esis.wSettleCurrCode, esis.wRemark, --OP#29498 esis.wPlayType, 
							esis.wCageCodeIn, esis.wRewardsCodeIn01, esis.wRewardsCommRate01, esis.wRewardsDrinkRate01, @setRecRowID 
					FROM dbo.eSettleItemSetV2 esis
					WHERE esis.RowID = @setRecRowID
				END

				FETCH NEXT
				FROM getemp_curs
				INTO @cRowID, @cwItemSetCodeIn, @cwCompNo, @cwPeriodCodeIn, --OP#29498 @cwChipCode, 
					@cwSettleType, @cwType, @cwAgentCodeIn, @cwCompCodeIn
				 , @cwAgentCodeIn01, @cwAgentCodeIn02, @cwAgentCodeIn03, @cwAgentCodeIn04, @cwAgentCodeIn05, @cwAgentCodeIn06, @cwAgentCodeIn07
				 , @cwAgentCodeIn08, @cwAgentCodeIn09, @cwAgentCodeIn10
				 , @cwIntroducerCodeIn01, @cwIntroducerCodeIn02, @cwRollTypeCode, @cwCompCommRate
				 , @cwCommRate01, @cwCommRate02, @cwCommRate03, @cwCommRate04, @cwCommRate05, @cwCommRate06, @cwCommRate07, @cwCommRate08, @cwCommRate09, @cwCommRate10
				 , @cwIntroCommRate01, @cwIntroCommRate02, @cwCompDrinkRate
				 , @cwDrinkRate01, @cwDrinkRate02, @cwDrinkRate03, @cwDrinkRate04, @cwDrinkRate05, @cwDrinkRate06, @cwDrinkRate07, @cwDrinkRate08, @cwDrinkRate09, @cwDrinkRate10
				 , @cwIntroDrinkRate01, @cwIntroDrinkRate02, @cwStatus, @cwUpdBy, @cwUpdDt, @cwDrinkToCashRate, @cwDrinkPeriod
				 , @cwDrinkStatus, @cwUpdBy_Drink, @cwUpdDt_Drink, @cwEffectYearMth, @cwExpireYearMth, @cwDrinkToCashRate_Share, @cwLineGrp
				 , @cwAgentLevel01, @cwAgentLevel02, @cwAgentLevel03, @cwAgentLevel04, @cwAgentLevel05, @cwAgentLevel06, @cwAgentLevel07
				 , @cwAgentLevel08, @cwAgentLevel09, @cwAgentLevel10
				 , @cwCurrCode, @cwFxRate, @cwSettleCurrCode, @cwRemark, --OP#29498 @cwPlayType, 
				 @cwCageCodeIn, @cwRewardsCodeIn01, @cwRewardsCommRate01, @cwRewardsDrinkRate01
			END
			-----
			CLOSE getemp_curs
			DEALLOCATE getemp_curs

--select * from #copyCompNoLstTemp;		
			-----------------------------------------------------------------------------------
			IF (@changeAgent = 1)
			BEGIN
				SET @lvlprevYearMth = substring(convert(NVARCHAR, (dateadd(month, - 1, CONVERT(DATETIME, (Substring(@NewYearMth, 1, 6) + '01')))), 112), 1, 6);
				
				-----------------------------------------------------
				-- For Old Record
				INSERT INTO #oldLevelRecTemp
						(RowID, wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel)
					SELECT 
						RowID, wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel
					FROM eSettleItemSetLevel
					WHERE wAgentCodeIn = @wAgentCodeIn
						  AND (wEffectYearMth <= @NewYearMth AND (wExpireYearMth = '' OR wExpireYearMth >= @NewYearMth));
				-----
				DECLARE temp_curs CURSOR
				FOR
					SELECT 
						RowID, wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel
					FROM #oldLevelRecTemp

				OPEN temp_curs
				FETCH NEXT
				FROM temp_curs
				INTO @recRowID, @recwAgentCodeIn, @recwLvlAgentCodeIn, @recwAgentLevel, @recwType, @recwEffectYearMth, @recwExpireYearMth, 
					 @recwIsShareGrp, @recwShareLevel
				WHILE @@FETCH_STATUS = 0
				BEGIN
					IF (@recwEffectYearMth = @NewYearMth)
					BEGIN
						DELETE FROM eSettleItemSetLevel 
						WHERE RowID = @recRowID
					END
					ELSE
					BEGIN
						UPDATE eSettleItemSetLevel
							SET wExpireYearMth = @lvlprevYearMth
						WHERE RowID = @recRowID
					END
					-----
					FETCH NEXT
					FROM temp_curs
					INTO @recRowID, @recwAgentCodeIn, @recwLvlAgentCodeIn, @recwAgentLevel, @recwType, @recwEffectYearMth, @recwExpireYearMth, 
						 @recwIsShareGrp, @recwShareLevel
				END
				CLOSE temp_curs
				DEALLOCATE temp_curs

				-----------------------------------------------------
				-- For New Record
				DECLARE @j INT = 0
				SET @curLevel = 0
				SET @level = 0
				-----
				WHILE @j <= 11
				BEGIN
					SET @j = @j + 1
					SET @curLevel = @curLevel + 1
					SET @type = 'AGENT'

					-----
					IF (@j = 1)
					BEGIN
						SET @lvlAgentCodeIn = @wAgentCodeIn01
						SET @agentLevel = @wAgentLevel01	
						IF (@lvlAgentCodeIn != '')
							SET @level = (CASE WHEN (@wAgentLevel01 IS NULL) THEN @level + 1 ELSE @wAgentLevel01 END)
					END
					-----
					IF (@j = 2)
					BEGIN
						SET @lvlAgentCodeIn = @wAgentCodeIn02
						SET @agentLevel = @wAgentLevel02
						IF (@lvlAgentCodeIn != '')
							SET @level = (CASE WHEN (@wAgentLevel02 IS NULL) THEN @level + 1 ELSE @wAgentLevel02 END)
					END
					-----
					IF (@j = 3)
					BEGIN
						SET @lvlAgentCodeIn = @wAgentCodeIn03
						SET @agentLevel = @wAgentLevel03
						IF (@lvlAgentCodeIn != '')
							SET @level = (CASE WHEN (@wAgentLevel03 IS NULL) THEN @level + 1 ELSE @wAgentLevel03 END)
					END
					-----
					IF (@j = 4)
					BEGIN
						SET @lvlAgentCodeIn = @wAgentCodeIn04
						SET @agentLevel = @wAgentLevel04
						IF (@lvlAgentCodeIn != '')
							SET @level = (CASE WHEN (@wAgentLevel04 IS NULL) THEN @level + 1 ELSE @wAgentLevel04 END)
					END
					-----
					IF (@j = 5)
					BEGIN
						SET @lvlAgentCodeIn = @wAgentCodeIn05
						SET @agentLevel = @wAgentLevel05
						IF (@lvlAgentCodeIn != '')
							SET @level = (CASE WHEN (@wAgentLevel05 IS NULL) THEN @level + 1 ELSE @wAgentLevel05 END)
					END
					-----
					IF (@j = 6)
					BEGIN
						SET @lvlAgentCodeIn = @wAgentCodeIn06
						SET @agentLevel = @wAgentLevel06
						IF (@lvlAgentCodeIn != '')
							SET @level = (CASE WHEN (@wAgentLevel06 IS NULL) THEN @level + 1 ELSE @wAgentLevel06 END)
					END
					-----
					IF (@j = 7)
					BEGIN
						SET @lvlAgentCodeIn = @wAgentCodeIn07
						SET @agentLevel = @wAgentLevel07
						IF (@lvlAgentCodeIn != '')
							SET @level = (CASE WHEN (@wAgentLevel07 IS NULL) THEN @level + 1 ELSE @wAgentLevel07 END)
					END
					-----
					IF (@j = 8)
					BEGIN
						SET @lvlAgentCodeIn = @wAgentCodeIn08
						SET @agentLevel = @wAgentLevel08
						IF (@lvlAgentCodeIn != '')
							SET @level = (CASE WHEN (@wAgentLevel08 IS NULL) THEN @level + 1 ELSE @wAgentLevel08 END)
					END
					-----
					IF (@j = 9)
					BEGIN
						SET @lvlAgentCodeIn = @wAgentCodeIn09
						SET @agentLevel = @wAgentLevel09
						IF (@lvlAgentCodeIn != '')
							SET @level = (CASE WHEN (@wAgentLevel09 IS NULL) THEN @level + 1 ELSE @wAgentLevel09 END)
					END
					-----
					IF (@j = 10)
					BEGIN
						SET @lvlAgentCodeIn = @wAgentCodeIn10
						SET @agentLevel = @wAgentLevel10
						IF (@lvlAgentCodeIn != '')
							SET @level = (CASE WHEN (@wAgentLevel10 IS NULL) THEN @level + 1 ELSE @wAgentLevel10 END)
					END
					-----
					IF (@j = 11)
					BEGIN
						SET @lvlAgentCodeIn = @wIntroducerCodeIn01
						SET @level = 99
						SET @agentLevel = 99
						SET @type = 'INTRO1'
					END
					-----
					IF (@j = 12)
					BEGIN
						SET @lvlAgentCodeIn = @wIntroducerCodeIn02
						SET @level = 99
						SET @agentLevel = 99
						SET @type = 'INTRO2'
					END
					-----
					IF (@j = 13)
					BEGIN
						SET @lvlAgentCodeIn = @wRewardsCodeIn01
						SET @level = 99
						SET @agentLevel = 99
						SET @type = 'REWARD1'
					END
					
--select @j, @curLevel, @level, @type, @lvlAgentCodeIn;
					-----------------------------------
					IF (@lvlAgentCodeIn != '')
					BEGIN
						SELECT TOP 1 @rowwAgentCodeIn = wAgentCodeIn
									,@rowwIsShareGrp = wIsShareGrp
									,@rowwShareLevel = wShareLevel
									,@rowwUpLvlAgentCodeIn = wUpLvlAgentCodeIn
							FROM mAgent
							WHERE wAgentCodeIn = @lvlAgentCodeIn

						-- add upper level if it is share group level
						IF (@curLevel != @level AND @level != 99 AND @agentLevel is not null)
						BEGIN
							SELECT TOP 1 @upLvRecwAgentCodeIn = wAgentCodeIn
										,@upLvRecwIsShareGrp = wIsShareGrp
										,@upLvRecwAgentLevel = wAgentLevel
										,@upLvRecwShareLevel = wShareLevel
									FROM mAgent
									WHERE wAgentCodeIn = @rowwUpLvlAgentCodeIn
							-----
							IF (EXISTS (SELECT TOP 1 * FROM mAgent WHERE wAgentCodeIn = @rowwUpLvlAgentCodeIn)
									AND @upLvRecwIsShareGrp = 'Y')
							BEGIN
								--EXEC dbo.spaGetRowID @pRowCompNo, 'eSettleItemSetLevel', 1, @sLvlRID OUTPUT
								EXEC spa.GetRowId @pRowCompNo, 'eSettleItemSetLevel', @sLvlRID OUTPUT
								INSERT INTO eSettleItemSetLevel 
										(RowID, wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wEffectYearMth, wExpireYearMth,
										 wIsShareGrp, wShareLevel, wType)
									SELECT
										@sLvlRID, @wAgentCodeIn, @upLvRecwAgentCodeIn, CAST(@upLvRecwAgentLevel AS INT), @NewYearMth,
										'', @upLvRecwIsShareGrp, @upLvRecwShareLevel, @type
							END
							SET @curLevel = @level
						END

						-- add Current level
						--EXEC dbo.spaGetRowID @pRowCompNo, 'eSettleItemSetLevel', 1, @sLvlRID OUTPUT
						EXEC spa.GetRowId @pRowCompNo, 'eSettleItemSetLevel', @sLvlRID OUTPUT
						INSERT INTO eSettleItemSetLevel 
								(RowID, wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wEffectYearMth, wExpireYearMth,
								 wIsShareGrp, wShareLevel, wType)
							SELECT
								@sLvlRID, @wAgentCodeIn, @lvlAgentCodeIn, CAST(@level AS INT), @NewYearMth, '',
								@rowwIsShareGrp, @rowwShareLevel, @type
					END
				END
			END
		END
		-----
		DECLARE @vXML XML,
				@dYearMth AS varchar(6);

		IF @pActionType IN('I','U','D') BEGIN					
			SELECT @dYearMth = dbo.fnGetPeriodCodeInYearMth(@wPeriodCodeIn, 'N','N')						

			--EXEC spa.SetSettleTranGenUpdate
			--(
				/*
				@pAgentCodeIn	varchar(14),
				@pYearMth		varchar(6),
				@pCompNo		int,
				@pMainCompNo    int,
				@pErrCode		int = 0 OUTPUT,
				@pErrMsg		nvarchar(200) OUTPUT
				*/
			--)
			SELECT @vXML=
				(SELECT 
						@wAgentCodeIn		as pAgentCodeIn,
						@dYearMth			as pYearMth,
						@wCompNo			as pCompNo,
						@pMainCompNo		AS pMainCompNo									
				FOR XML RAW('Record'), ROOT('DataSet'))

			EXEC [spa].[SetQueProcs] 'SETTLEGENUPDATE', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT

			IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
		END
		------------------------
		--2019-07-31 17:34 OP#31524  Two way update commission setting(同步Sync到AgentProfileCommSet) ***s***
		--Sync的條件: 1.戶口的上線一定是股東,有股本  2.有改佣金/Drink

		INSERT INTO #sSettleItemList_Ag_SetSettleItemSet(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn,--OP#29498  wChipCode, 
				wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
				wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
				wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, 
				wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, 
				wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, 
				wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wSettleCurrCode, wRemark, --OP#29498 wPlayType, 
				wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01)
			SELECT esis.RowID, esis.wItemSetCodeIn, esis.wCompNo, esis.wPeriodCodeIn, --OP#29498 esis.wChipCode, 
			esis.wSettleType, esis.wType, esis.wAgentCodeIn, esis.wCompCodeIn, esis.wAgentCodeIn01, 
			esis.wAgentCodeIn02, esis.wAgentCodeIn03, esis.wAgentCodeIn04, esis.wAgentCodeIn05, esis.wAgentCodeIn06, esis.wAgentCodeIn07, esis.wAgentCodeIn08, esis.wAgentCodeIn09, 
			esis.wAgentCodeIn10, esis.wIntroducerCodeIn01, esis.wIntroducerCodeIn02, esis.wRollTypeCode, esis.wCompCommRate, esis.wCommRate01, esis.wCommRate02, esis.wCommRate03, esis.wCommRate04, 
			esis.wCommRate05, esis.wCommRate06, esis.wCommRate07, esis.wCommRate08, esis.wCommRate09, esis.wCommRate10, esis.wIntroCommRate01, esis.wIntroCommRate02, esis.wCompDrinkRate, esis.wDrinkRate01,
			esis.wDrinkRate02, esis.wDrinkRate03, esis.wDrinkRate04, esis.wDrinkRate05, esis.wDrinkRate06, esis.wDrinkRate07, esis.wDrinkRate08, esis.wDrinkRate09, esis.wDrinkRate10, esis.wIntroDrinkRate01, 
			esis.wIntroDrinkRate02, esis.wStatus, esis.wUpdBy, esis.wUpdDt, esis.wDrinkToCashRate, esis.wDrinkPeriod, esis.wDrinkStatus, esis.wUpdBy_Drink, esis.wUpdDt_Drink, esis.wEffectYearMth, esis.wExpireYearMth, 
			esis.wDrinkToCashRate_Share, esis.wLineGrp, esis.wAgentLevel01, esis.wAgentLevel02, esis.wAgentLevel03, esis.wAgentLevel04, esis.wAgentLevel05, esis.wAgentLevel06, esis.wAgentLevel07, esis.wAgentLevel08, 
			esis.wAgentLevel09, esis.wAgentLevel10, esis.wCurrCode, esis.wFxRate, esis.wSettleCurrCode, esis.wRemark,--OP#29498 esis.wPlayType, 
			esis.wCageCodeIn, esis.wRewardsCodeIn01, esis.wRewardsCommRate01, esis.wRewardsDrinkRate01 
			FROM @sRtnSettleItemList esis
			INNER JOIN  dbo.mAgent ma ON esis.wAgentCodeIn = ma.wAgentCodeIn
			INNER JOIN  #sCapitalAgentList_SetSettleItemSet cma ON ma.wUpLvlAgentCodeIn = cma.wAgentCodeIn
			/*OP#29498 INNER JOIN dbo.mChip mc2
				ON mc2.wChipCode = esis.wChipCode
				AND mc2.wCompNo = esis.wCompNo */
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = esis.wCompNo
			WHERE --esis.RowID = @setRecRowID AND  
				esis.wExpireYearMth = ''
				AND mc.wNotForRolling = 0
				AND esis.wStatus = 'C' --確認的才會Sync,  2019-08-04 16:58:42
				AND esis.wType = 'I'
				--OP#29498 AND mc2.wChipType IN ('A','AB')
				AND esis.wRollTypeCode IN ('I', 'C', 'S')

		IF EXISTS(SELECT 1 FROM #sSettleItemList_Ag_SetSettleItemSet)
		BEGIN
			DECLARE @sUpdateJson AS NVARCHAR(MAX),@sBaseJson AS NVARCHAR(MAX);

				SELECT @sBaseJson = (
					SELECT TestMode =  0,
						    NonceToken = ''
	
						FOR JSON PATH
				) ;   		
		--2019-07-31 17:34 OP#31524  Two way update commission setting(同步Sync到AgentProfileCommSet) ***s***
		--Sync的條件: 1.戶口的上線一定是股東,有股本  2.有改佣金/Drink
			;WITH cteChangeList AS (
				SELECT esis.*
					FROM #sSettleItemList_Ag_SetSettleItemSet esis
					LEFT JOIN  #settleItemOrg_SetSettleItemSet  orgsis ON esis.RowID = orgsis.RowID
					WHERE orgsis.RowID IS  NULL OR 
							(orgsis.RowID IS NOT NULL AND (esis.wStatus <> orgsis.wStatus OR  esis.wCommRate02 <> orgsis.wCommRate02 OR IIF(esis.wDrinkRate10 > 0, 'Y', 'N') <> IIF(orgsis.wDrinkRate10 > 0, 'Y', 'N')))
			),
			cteAgentCommList AS (
			  SELECT 
					AgentCodeIn = esis.wAgentCodeIn,
					LocationGrp = mc.wLocationGrp,
					CompNo = esis.wCompNo,
					CageCodeIn = esis.wCageCodeIn,
					CurrCode = esis.wCurrCode,
					RollTypeGroup = CASE WHEN (esis.wRollTypeCode = 'CI') THEN 'IOU' 
						 WHEN (esis.wRollTypeCode = 'S') THEN 'CAPTITAL' 
						 WHEN (esis.wRollTypeCode = 'C') THEN 'CASH' 
					END,
					CommRate = esis.wCommRate02 * 10,
					HavePoint = IIF(esis.wDrinkRate10 > 0, 'Y', 'N')
				FROM cteChangeList esis
			/*OP#29498	INNER JOIN dbo.mChip mc2
					ON mc2.wChipCode = esis.wChipCode
					AND mc2.wCompNo = esis.wCompNo */
				INNER JOIN dbo.mCompany mc
					ON mc.wCompNo = esis.wCompNo
				WHERE esis.wExpireYearMth = ''
					AND mc.wNotForRolling = 0
					AND esis.wStatus = 'C' --確認的才會Sync,  2019-08-01 16:26:52 
					AND esis.wType = 'I'
				--OP#29498	AND mc2.wChipType IN ('A','AB')
					AND esis.wRollTypeCode IN ('CI', 'C', 'S')
					AND mc.wStatus = 'A' --2019-08-09 18:05:45 OP#31524 同步時Check Company Status='A', 否則Sync到佣金設定時會有Error ***s***
						GROUP BY esis.wAgentCodeIn, mc.wLocationGrp, esis.wCompNo, esis.wCageCodeIn, esis.wCurrCode, esis.wRollTypeCode, esis.wCommRate02, esis.wDrinkRate10
			)
			SELECT @sUpdateJson = (
				SELECT *
					FROM cteAgentCommList 
					FOR JSON PATH);
			PRINT(@sUpdateJson)
			IF ISNULL(@sUpdateJson,'') <> ''
			BEGIN
				EXEC SUNERP.[spa].[SetProcessUpdateCommissionSettingToAgentProfileCommSet] @pBaseJson = @sBaseJson ,             -- nvarchar(max)
                                       @pJson = @sUpdateJson,                 -- nvarchar(max)
                                       @pMainCompNo = @pMainCompNo,             -- int
                                       @pReturnResultSet = 'N',       -- char(1)
                                       @pErrCode = @pErrCode OUTPUT, -- int
                                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
            
				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END	
			END

		END

		

		-----		
	    COMMIT
		--ROLLBACK TRAN
		SET @pErrCode = 0
		SET @pErrMsg = 'OK'
		

			--DELETE FROM #sDataSet WHERE RowID = (SELECT TOP 1 RowID FROM #sDataSet)
			delete top(1) from #sDataSet
			set @sLoopStart = @sLoopStart + 1;
		END
	
		-- Return RowID affected
		--SELECT RowID = RowID FROM #sDataSet;
		SELECT * FROM @sRtnSettleItemList srsil
	   
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
		SELECT ERROR_LINE() AS ErrorLine;
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	--EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#settleItemTemp') IS NOT NULL
		DROP TABLE #settleItemTemp
	IF OBJECT_ID('tempdb..#prvSettleItemTemp') IS NOT NULL
		DROP TABLE #prvSettleItemTemp
	IF OBJECT_ID('tempdb..#compLineGrpRecTemp') IS NOT NULL
		DROP TABLE #compLineGrpRecTemp
	IF OBJECT_ID('tempdb..#oldLevelRecTemp') IS NOT NULL
		DROP TABLE #oldLevelRecTemp
	IF OBJECT_ID('tempdb..#copyCompNoLstTemp') IS NOT NULL
		DROP TABLE #copyCompNoLstTemp
	IF OBJECT_ID('tempdb..#changeLstTemp') IS NOT NULL
		DROP TABLE #changeLstTemp
	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
		DROP TABLE #sDataSet
	IF OBJECT_ID('tempdb..#sAgentProfileCommSet_SetSettleItemSet') IS NOT NULL
		DROP TABLE #sAgentProfileCommSet_SetSettleItemSet;
	IF OBJECT_ID('tempdb..#settleItemOrg_SetSettleItemSet') IS NOT NULL
		DROP TABLE #settleItemOrg_SetSettleItemSet;
		--#sCapitalAgentList_SetSettleItemSet
	IF OBJECT_ID('tempdb..#sCapitalAgentList_SetSettleItemSet') IS NOT NULL
		DROP TABLE #sCapitalAgentList_SetSettleItemSet;
	IF OBJECT_ID('tempdb..#sSettleItemList_Ag_SetSettleItemSet') IS NOT NULL
		DROP TABLE  #sSettleItemList_Ag_SetSettleItemSet;
END
GO
