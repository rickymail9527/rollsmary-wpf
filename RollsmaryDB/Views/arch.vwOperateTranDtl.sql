SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwOperateTranDtl]
AS
SELECT
	  otd.RowID,
      otd.wOperateTranRID,
      otd.wSeqNo,
      otd.wCompNo,
      otd.wCageCodeIn,
      otd.wCurDateTime,
      otd.wDate,
      otd.wShift,
      otd.wGunterID,
      otd.wPeriodCodeIn,
      otd.wGameSite,
      otd.wGameSiteTax,
      otd.wAgentCodeIn,
      otd.wIntroducer,
      otd.wRollTranNo,
      otd.wMutiplyPercentage,
      otd.wCommType,
      otd.wCommRate,
      otd.wTableName,
      otd.wPlayType,
      otd.wRemark,
      otd.wStatusPlace,
      otd.wStatusOperate,
      otd.wStatusSMS,
      otd.wCapital,
      otd.wCapitalTemp,
      otd.wCapitalTempSMS,
      otd.wCapitalCurrCode,
      otd.wCapitalFxRate,
      otd.wCapitalFxRateDiv,
      otd.wCustAmount,
      otd.wCustCurrCode,
      otd.wCustFxRate,
      otd.wCustFxRateDiv,
      otd.wAmount,
      otd.wCapitalToCompFxRate,
      otd.wCapitalToCompFxRateDiv,
      otd.wCustToCompFxRate,
      otd.wCustToCompFxRateDiv,
      otd.wRolling,
      otd.wWinLoss,
      otd.wSendAgentSMS,
      otd.wOpenBalance,
      otd.wStartBy,
      otd.wEndBy,
      otd.wUpdBy,
      otd.wUpdDt,
      otd.wOpenBalanceRemark,
      otd.wGunterLogin,
      otd.wGunterPassword,
      otd.wExternalAgentCodeName,
      otd.wFollowStaff,
      otd.wCapitalTempRemark,
      otd.wMainDailySeqNo,
      otd.wOnTableCapitalAmt,
      otd.wCustBetRemark,
      otd.wCapitalTempSMSStr,
      otd.wInDateTime,
      otd.wOutDateTime,
      otd.wAuthBy,
      otd.wSettleCurrCode
FROM [RollsMary].[dbo].[eOperateTranDtl] AS otd
WHERE 1 = 0;









GO
