SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignTranSettleV2] 
	@pForeignTourNo VARCHAR(20)
AS
BEGIN
	SET NOCOUNT ON;


	;WITH cteAllForeignTranSettle AS (
	   SELECT
		  efts.wForeignTourNo,
		  efts.wForeignTranRID,
		  efts.wAgentCodeIn,
		  efts.wForeignAgentCodeIn,
		  efts.wParticipantName,
		  efts.wType,
		  efts.wRatio,
		  efts.wCapitalCurrCode,
		  efts.wCapitalRealWinLoss,
		  efts.wCapitalDrink,
		  efts.wCapitalTips,
		  efts.wCapitalExpense,
		  efts.wCapitalCashOut,
		  efts.wCapitalCashIn,
		  efts.wCapitalAirTicketRebate,
		  efts.wCapitalRedEnv,
		  efts.wCapitalPettyCash,
		  efts.wCapitalExpRebate,
		  efts.wSettleCurrCode,
		  efts.wSettleRealWinLoss,
		  efts.wSettleExpense,
		  efts.wSettleAirTicketRebate,
		  efts.wSettleRedEnv,
		  efts.wSettlePettyCash,
		  efts.wSettleDrink,
		  efts.wSettleExpRebate,
		  efts.wSettleCashOut,
		  efts.wSettleCashIn,
		  efts.wSettleDiscountRebate,
		  efts.wFxRate,
		  efts.wDateFxRate,
		  efts.wCapitalCommission,
		  efts.wSettleCommission
	   FROM dbo.eForeignTranSettle AS efts
	   UNION ALL
	   SELECT
		  vfts.wForeignTourNo,
		  vfts.wForeignTranRID,
		  vfts.wAgentCodeIn,
		  vfts.wForeignAgentCodeIn,
		  vfts.wParticipantName,
		  vfts.wType,
		  vfts.wRatio,
		  vfts.wCapitalCurrCode,
		  vfts.wCapitalRealWinLoss,
		  vfts.wCapitalDrink,
		  vfts.wCapitalTips,
		  vfts.wCapitalExpense,
		  vfts.wCapitalCashOut,
		  vfts.wCapitalCashIn,
		  vfts.wCapitalAirTicketRebate,
		  vfts.wCapitalRedEnv,
		  vfts.wCapitalPettyCash,
		  vfts.wCapitalExpRebate,
		  vfts.wSettleCurrCode,
		  vfts.wSettleRealWinLoss,
		  vfts.wSettleExpense,
		  vfts.wSettleAirTicketRebate,
		  vfts.wSettleRedEnv,
		  vfts.wSettlePettyCash,
		  vfts.wSettleDrink,
		  vfts.wSettleExpRebate,
		  vfts.wSettleCashOut,
		  vfts.wSettleCashIn,
		  vfts.wSettleDiscountRebate,
		  vfts.wFxRate,
		  vfts.wDateFxRate,
		  vfts.wCapitalCommission,
		  vfts.wSettleCommission
	   FROM arch.vwForeignTranSettle AS vfts
	),
	cteForeignSettle AS (
	SELECT		
		efts.wForeignTourNo,
		efts.wForeignTranRID, 
		efts.wAgentCodeIn,
		efts.wForeignAgentCodeIn,
		efts.wParticipantName,
		efts.wType, 
		efts.wRatio, 	
		efts.wCapitalCurrCode, 
		ABS(SUM(efts.wCapitalCommission)) AS wCapitalCommission,		
		efts.wCapitalRealWinLoss + SUM(efts.wCapitalCommission) +
		CASE WHEN efts.wRatio > 0 THEN
			efts.wCapitalAirTicketRebate													-- 機票回贈
			+ efts.wCapitalRedEnv															-- 紅包
			+ efts.wCapitalPettyCash														-- 零用現金
			+ efts.wCapitalTips																-- 水錢
			- (SUM(efts.wCapitalCashOut) + SUM(efts.wCapitalCashIn))						-- 現金
			-																				-- 超額消費
			CASE WHEN (efts.wCapitalExpRebate - efts.wCapitalDrink + efts.wCapitalExpense) < 0 THEN 
				efts.wCapitalExpRebate - efts.wCapitalDrink + efts.wCapitalExpense
			ELSE 
				0
			END
		ELSE 
			0 
		END AS wCapitalRealWinLoss,
		efts.wCapitalExpense,
		(efts.wCapitalCashOut + efts.wCapitalCashIn) AS wCapitalCash,
		efts.wCapitalDrink,
		efts.wCapitalAirTicketRebate,
		efts.wCapitalRedEnv,
		efts.wCapitalPettyCash,
		efts.wCapitalExpRebate,		

		efts.wSettleCurrCode,
		ABS(SUM(efts.wSettleCommission)) AS wSettleCommission,		
		efts.wSettleRealWinLoss + SUM(efts.wSettleCommission)	+
		CASE WHEN efts.wRatio > 0 THEN
			efts.wSettleAirTicketRebate 													-- 機票回贈
			+ efts.wSettleRedEnv 															-- 紅包
			+ efts.wSettlePettyCash 														-- 零用現金
			+ (efts.wCapitalTips * efts.wFxRate)											-- 水錢
			+ (SUM(efts.wSettleCashOut) + SUM(efts.wSettleCashIn)) 							-- 現金
			-																				-- 超額消費
			CASE WHEN (efts.wSettleExpRebate - efts.wSettleDrink + efts.wSettleExpense) < 0 THEN 
				efts.wSettleExpRebate - efts.wSettleDrink + efts.wSettleExpense
			ELSE 
				0
			END
		ELSE 
			0
		END AS wSettleRealWinLoss,
		efts.wSettleDrink,
		efts.wSettleDiscountRebate,
		(efts.wSettleCashOut + efts.wSettleCashIn) AS wSettleCash,
		efts.wSettleExpense,
		efts.wSettleAirTicketRebate,
		efts.wSettleRedEnv,
		efts.wSettlePettyCash,
		efts.wSettleExpRebate,
		efts.wFxRate,
		efts.wDateFxRate
	FROM cteAllForeignTranSettle efts 
	WHERE efts.wForeignTourNo = @pForeignTourNo
	GROUP BY 
		efts.wForeignTourNo,
		efts.wForeignTranRID, 
		efts.wAgentCodeIn,
		efts.wForeignAgentCodeIn,
		efts.wParticipantName,
		efts.wType,
		efts.wRatio,

		efts.wCapitalCurrCode,
		efts.wCapitalRealWinLoss,
		efts.wCapitalDrink,		
		efts.wCapitalTips,
		efts.wCapitalExpense,
		efts.wCapitalCashOut,
		efts.wCapitalCashIn,
		efts.wCapitalAirTicketRebate,
		efts.wCapitalRedEnv,
		efts.wCapitalPettyCash,
		efts.wCapitalExpRebate,

		efts.wSettleCurrCode,
		efts.wSettleRealWinLoss,
		efts.wSettleExpense,
		efts.wSettleAirTicketRebate,
		efts.wSettleRedEnv,
		efts.wSettleDrink,
		efts.wSettlePettyCash,
		efts.wSettleDrink,
		efts.wSettleExpRebate,
		efts.wSettleCashOut,
		efts.wSettleCashIn,
		efts.wSettleDiscountRebate,
		efts.wFxRate,
		efts.wDateFxRate
	)
	SELECT 
		cfs.wForeignTourNo,
        cfs.wForeignTranRID,
        cfs.wAgentCodeIn,
		m.wAgentCode,
		m.wAgentCode_Display,
		m.wCName AS wAgentCName,
        cfs.wForeignAgentCodeIn,
		m1.wAgentCode AS wForeignAgentCode,
		(CASE WHEN m1.RowID IS NULL THEN cfs.wParticipantName ELSE m1.wAgentCode_Display END) AS wForeignAgentCode_Display,
		(CASE WHEN isnull(cfs.wForeignAgentCodeIn, '') = '' THEN cfs.wParticipantName ELSE m1.wCName END) AS wForeignAgentCName,
        cfs.wParticipantName,
        cfs.wType,
        cfs.wRatio,
        cfs.wCapitalCurrCode,
        cfs.wCapitalCommission,
        cfs.wCapitalDrink,
        cfs.wCapitalExpense,
        cfs.wCapitalCash,
        cfs.wCapitalRealWinLoss,
		cfs.wCapitalAirTicketRebate,
		cfs.wCapitalRedEnv,
		cfs.wCapitalPettyCash,
		cfs.wCapitalExpRebate,        
        cfs.wSettleCurrCode,
        ROUND(cfs.wSettleCommission, 0) AS wSettleCommission,
        ROUND(cfs.wSettleDrink, 0) AS wSettleDrink,
        ROUND(cfs.wSettleDiscountRebate, 0) AS wSettleDiscountRebate,
		ROUND(cfs.wSettleCash, 0) AS wSettleCash,
        ROUND(cfs.wSettleRealWinLoss, 0) AS wSettleRealWinLoss,
		ROUND(cfs.wSettleExpense, 0) AS wSettleExpense,
		cfs.wFxRate,
		cfs.wDateFxRate
	FROM cteForeignSettle cfs
	LEFT OUTER JOIN dbo.mAgent AS m
		ON cfs.wAgentCodeIn = m.wAgentCodeIn
	LEFT OUTER JOIN dbo.mAgent AS m1
		ON cfs.wForeignAgentCodeIn = m1.wAgentCodeIn

END

GO
