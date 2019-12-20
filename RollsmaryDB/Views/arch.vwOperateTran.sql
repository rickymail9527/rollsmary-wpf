SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwOperateTran]
AS
SELECT
	  ot.RowID,
      ot.wCompNo,
      ot.wCageCodeIn,
      ot.wCurDateTime,
      ot.wDate,
      ot.wShift,
      ot.wPeriodCodeIn,
      ot.wRefNo,
      ot.wSPIOURefNo,
      ot.wIntroducer,
      ot.wAgentCodeIn,
      ot.wCustomerRID,
      ot.wCompCommRate,
      ot.wStatus,
      ot.wStatusSMS,
      ot.wMutiplyPercentage,
      ot.wCapitalHKD,
      ot.wRollingHKD,
      ot.wWinLossHKD,
      ot.wUpdBy,
      ot.wUpdDt,
      ot.wStartDate,
      ot.wEndDate,
      ot.wLastSeqNo,
      ot.wCustCName,
      ot.wIsMainIntroduce,
      ot.wIsAllowSubmitRatio,
      ot.wLastSubmitRatioDt,
      ot.wOccupiedPercentage,
      ot.wNotifiedComp,
      ot.wRefNoOutside,
      ot.wMultiplyOutside,
      ot.wCompGroup,
      ot.wIsBPlayCutOff
FROM [RollsMary].[dbo].[eOperateTran] AS ot
WHERE 1 = 0;









GO
