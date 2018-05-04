CREATE PROCEDURE [spq].[GetForeignTranDtl_ByRowID]
(
	@pRowID BIGINT = -1
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteForeignTranTotal AS (
		SELECT        
			wForeignTranRID, 
			MAX(eft.wSeqNo) AS wLastSeqNo,
			SUM(eftdr.wRolling) AS wRolling,
			SUM(eftdr.wCapital) AS wCapital,
			SUM(wWinLoss) AS wWinLoss
		FROM eForeignTranDtl eft
		INNER JOIN dbo.eForeignTranDtlRoll eftdr
			ON eft.RowID = eftdr.wForeignTranDtlRID
		WHERE 
			(wStatusForeign <> '9')
		GROUP BY wForeignTranRID
	)
    SELECT 
	   eftd.RowID,
       eftd.wForeignTranRID,
	   eft.wForeignTourNo,
	   eft.wRefNo,
       eftd.wSeqNo,
       eftd.wCompNo,
       eftd.wCageCodeIn,
       eftd.wCurDateTime,
       eftd.wDate,
       eftd.wShift,
       eftd.wGunterID,
       eftd.wPeriodCodeIn,
       eftd.wGameSite,
       eftd.wGameSiteTax,
	   eft.wGameSiteCode,
       eftd.wAgentCodeIn,
	   eft.wCustomerRID,
	   eft.wCustExtID,
	   eft.wCustExtName,
	   eft.wCustCName,
       eftd.wRollTranNo,       
       eft.wCompCommRate,
	   eft.wCompDrinkRate,
	   eft.wCompDiscountRebateRate,
	   eftd.wCommType,
       eftd.wDrinkRate,
       eftd.wDiscountRebateRate,
       eftd.wTableName,
	   eft.wCurrCode,
	   eft.wForeignType,
       eftd.wPlayType,
       eftd.wRemark,
       eftd.wStatusPlace,
       eftd.wStatusForeign,
       eftd.wStatusSMS,
       eftd.wCapitalType,
       eftd.wCapital,
	   eftd.wCapitalTypeTemp,
       eftd.wCapitalTemp,
       eftd.wCapitalTempSMS,
       eftd.wCapitalCurrCode,
       eftd.wCapitalFxRate,
       eftd.wCapitalFxRateDiv,
	   eftd.wDateFxRate,
	   eftd.wDateFxRateDiv,
       eftd.wCustAmount,
       eftd.wCustCurrCode,
       eftd.wCustFxRate,
       eftd.wCustFxRateDiv,
       eftd.wSettleCurrCode,
       eftd.wAmount,
       eftd.wCapitalToCompFxRate,
       eftd.wCapitalToCompFxRateDiv,
       eftd.wCustToCompFxRate,
       eftd.wCustToCompFxRateDiv,
       eftd.wRolling,
       eftd.wWinLoss,
       eftd.wSendAgentSMS,
       eftd.wOpenBalance,
       eftd.wOpenBalanceRemark,
       eftd.wStartBy,
       eftd.wEndBy,
       eftd.wUpdBy,
       eftd.wUpdDt,
       eftd.wGunterLogin,
       eftd.wGunterPassword,
       eftd.wExternalAgentCodeName,
       eftd.wFollowStaff,
       eftd.wCapitalTempRemark,
       eftd.wMainDailySeqNo,
       eftd.wOnTableCapitalAmt,
       eftd.wExpense,
       eftd.wCashOut,
       eftd.wCreditDay,
       eftd.wAirTicketRebate,
       eftd.wInDateTime,
       eftd.wOutDateTime,
       eftd.wAuthBy,
       eftd.wPoint,
       eftd.wFollowStaffTel,
       eftd.wCapitalThisGame,
       eftd.wCreditExpireDate,
       eftd.wQuickRepayDay,
       eftd.wQuickRepayExpireDate,
       eftd.wQuickRepayCommRebateRate,
       eftd.wForeignCashRollQuickRepayRebateRate,
	   'N' AS wIsAdminMode,
	   'N' AS wAddCustType,
	   pS.wCName AS wStartByCName, 
	   pE.wCName AS wEndByCName,
	   ISNULL(seq.wRolling, 0) AS wTotalCurRolling, 
	   ISNULL(seq.wWinLoss, 0) AS wTotalCurWinLoss, 
	   ISNULL(seq.wCapital, 0) AS wLastSeqCapital,
	   dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(eftd.wCustFxRateDiv) AS wLastSeqCustFxRate, 
	   dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(eftd.wCapitalFxRateDiv) AS wLastSeqCapitalFxRate,
	   eftd.wGambleTableDownAmt,
	   eftd.wGambleTableUpAmt,
	   eftd.wCapitalTmpStr,
	   eftd.wIsTourFinish
	FROM dbo.eForeignTranDtl eftd
	INNER JOIN dbo.eForeignTran eft
		ON eft.RowID = eftd.wForeignTranRID
	LEFT OUTER JOIN dbo.mUsr AS pS
        ON pS.RowID = eftd.wStartBy
    LEFT OUTER JOIN dbo.mUsr AS pE
        ON pE.RowID = eftd.wEndBy
	LEFT OUTER JOIN cteForeignTranTotal AS seq 
	   ON eft.RowID = seq.wForeignTranRID
	LEFT OUTER JOIN eForeignTranDtl AS otdLast 
	   ON eft.RowID = otdLast.wForeignTranRID AND otdLast.wSeqNo = seq.wLastSeqNo
	WHERE 
		eftd.RowID = @pRowID

END