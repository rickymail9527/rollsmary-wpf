SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSettleTranGenUpdate]
	/* 
		Set SetSettleTran_TryRun-wNeedGen to 'Y' When Rolling, Expense, BFDrink, BFExp...Changed 
	*/
	@pAgentCodeIn	varchar(14),
	@pYearMth		varchar(6),
	@pCompNo		int,
	@pMainCompNo    int,
	@pErrCode		int = 0 OUTPUT,
	@pErrMsg		nvarchar(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	-----------------------------------------------------------------------------
	CREATE TABLE #sAgentList (wAgentCodeIn VARCHAR(14));
	
	DECLARE @sXMLStr			NVARCHAR(MAX) = ''
	DECLARE @sLastSettleYearMth VARCHAR(6)
	DECLARE @sRecCount			INT

	-----------------------------------------------------------------------------
	/*
	INSERT INTO #sAgentList
	SELECT wLvlAgentCodeIn
	FROM dbo.fnGetLevelListWithFilter(NULL, @pYearMth, 'N', 'Y', @pAgentCodeIn, '', 0, 'Y')
	*/

	INSERT INTO #sAgentList
	SELECT wLvlAgentCodeIn		
	FROM mAgentLevel v
	Where wAgentCodeIn = @pAgentCodeIn
		AND wEffectYearMth <= @pYearMth AND (wExpireYearMth='' OR wExpireYearMth >= @pYearMth)

	SELECT @sLastSettleYearMth = MAX(est.wYearMth)
	FROM dbo.eSettleTran est
	WHERE est.wSettleLineGrp = ''

	-----------------------------------------------------------------------------
	SELECT @sRecCount = COUNT(1)
	FROM dbo.eSettleTran_TryRun est
	INNER JOIN #sAgentList sa
		ON sa.wAgentCodeIn = est.wAgentCodeIn
	WHERE est.wYearMth >= @pYearMth
		AND est.wYearMth >= @sLastSettleYearMth
		AND est.wNeedGen <> 'Y'
 
	IF (@sRecCount > 0)
	BEGIN
		SET @sXMLStr = '';
		SET @sXMLStr = (
				SELECT RowID = est.RowID,
					wCompNo = est.wCompNo,
					wCageCodeIn = est.wCageCodeIn,
					wSettleTranNo = est.wSettleTranNo,
					wYearMth = est.wYearMth,
					wDate = est.wDate,
					wCurDateTime = est.wCurDateTime,
					wShift = est.wShift,
					wSettleType = est.wSettleType,
					wAgentCodeIn = est.wAgentCodeIn,
					wCurrCode = est.wCurrCode,
					wC_Roll = est.wC_Roll,
					wC_Comm = est.wC_Comm,
					wC_Drink = est.wC_Drink,
					wS_Roll = est.wS_Roll,
					wS_Comm = est.wS_Comm,
					wS_Drink = est.wS_Drink,
					wI_Roll = est.wI_Roll,
					wI_Comm = est.wI_Comm,
					wI_Drink = est.wI_Drink,
					wCI_Roll = est.wCI_Roll,
					wCI_Comm = est.wCI_Comm,
					wCI_Drink = est.wCI_Drink,
					wBFDrink = est.wBFDrink,
					wBFDrinkDeduct = est.wBFDrinkDeduct,
					wBFExp = est.wBFExp,
					wBFExpDeduct = est.wBFExpDeduct,
					wPenalty = est.wPenalty,
					wPenaltyDeduct = est.wPenaltyDeduct,
					wCurTotComm = est.wCurTotComm,
					wCurTotDrink = est.wCurTotDrink,
					wCurTotExp = est.wCurTotExp,
					wCurTotExp_Card = est.wCurTotExp_Card,
					wDrinkToNextMonth = est.wDrinkToNextMonth,
					wDrinkToCash = est.wDrinkToCash,
					wDrinkRemain = est.wDrinkRemain,
					wExpRemain = est.wExpRemain,
					wCommission = est.wCommission,
					wCommissionCutoff = est.wCommissionCutoff,
					wStatus = est.wStatus,
					wPaidCompNo = est.wPaidCompNo,
					wPaidDate = est.wPaidDate,
					wPaidShift = est.wPaidShift,
					wPaidBy = est.wPaidBy,
					wPaidDt = est.wPaidDt,
					wUpdBy = est.wUpdBy,
					wUpdDt = est.wUpdDt,
					wSettleLineGrp = est.wSettleLineGrp,
					wCurTotDrinkRemain = est.wCurTotDrinkRemain,
					wRecBy = est.wRecBy,
					wRemark = est.wRemark,
					wRemarkCancel = est.wRemarkCancel,
					wDrinkToCashRate = est.wDrinkToCashRate,
					wLocationGrp = est.wLocationGrp,
					wCurTotExp_Org = est.wCurTotExp_Org,
					wCurTotExp_CardOrg = est.wCurTotExp_CardOrg,
					wCurTotExpFxRate = est.wCurTotExpFxRate,
					wGlobalPoint_InHKD = est.wGlobalPoint_InHKD,
					wGlobalPointUse_InHKD = est.wGlobalPointUse_InHKD,
					wGlobalPointUse_InForeignCurr = est.wGlobalPointUse_InForeignCurr,
					wGlobalPointFxRateToLocal = est.wGlobalPointFxRateToLocal,
					wCommissionCutoffHKD = est.wCommissionCutoffHKD,
					wCentralUpdBy = est.wCentralUpdBy,
					wAuthBy = est.wAuthBy,
					wIVRAuthBy = est.wIVRAuthBy,
					wIVRAuthDt = est.wIVRAuthDt,
					wExpRemainFinal_Normal = est.wExpRemainFinal_Normal,
					wExpRemainFinal_Card = est.wExpRemainFinal_Card,
					wCustomerRid = est.wCustomerRid,
					wDrinkShareExpirePeriod = est.wDrinkShareExpirePeriod,
					wDrinkNonShareExpirePeriod = est.wDrinkNonShareExpirePeriod,
					wGuid = est.wGuid,
					wGuidSettle = est.wGuidSettle,
					wGuidSettleVoid = est.wGuidSettleVoid,
					wBFExpRemain = est.wBFExpRemain,
					wBFExpRemainFinal_Normal = est.wBFExpRemainFinal_Normal,
					wBFExpRemainFinal_Card = est.wBFExpRemainFinal_Card,
					wNeedGen = 'Y'
				FROM dbo.eSettleTran_TryRun est
				INNER JOIN #sAgentList sa
					ON sa.wAgentCodeIn = est.wAgentCodeIn
				WHERE est.wYearMth >= @pYearMth
					AND est.wYearMth >= @sLastSettleYearMth
					--and wCompNo = @pCompNo
					AND est.wNeedGen <> 'Y'
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
		--select @sXMLStr
		exec [spa].[SetSettleTran_TryRun] @sXMLStr, 'U', @pMainCompNo, '', @pErrCode output,@pErrMsg OUTPUT
		--IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
	END

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList
END
GO
