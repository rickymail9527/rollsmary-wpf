SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE VIEW [testmdRpt].[vwAgentBalRollingDay_MD] AS 

SELECT
r.wAgentCodeIn,
r.wDate,
r.wYearMth,
r.wCompNo,
r.wCurrCode,
r.wRollingAPlay,
r.wRollingAPlayHKD,
r.wRollingKeyAPlay,
r.wRollingKeyAPlayHKD,
r.wTelAPlay,
r.wTelAPlayHKD,
r.wRollingInstantSettledAPlay,
r.wRollingInstantSettledAPlayHKD,
r.wRollingAPlayTypeC,
r.wRollingAPlayTypeCHKD,
r.wRollingAPlayTypeS,
r.wRollingAPlayTypeSHKD,
r.wRollingAPlayTypeI,
r.wRollingAPlayTypeIHKD,
r.wRollingAPlayTypeCI,
r.wRollingAPlayTypeCIHKD,
r.wRollingAPlayTypeMI,
r.wRollingAPlayTypeMIHKD,
r.wRollingBPlay,
r.wRollingBPlayHKD,
r.wRollingKeyBPlay,
r.wRollingKeyBPlayHKD,
r.wTelBPlay,
r.wTelBPlayHKD,
r.wRollingInstantSettledBPlay,
r.wRollingInstantSettledBPlayHKD,
r.wRollingBPlayTypeC,
r.wRollingBPlayTypeCHKD,
r.wRollingBPlayTypeS,
r.wRollingBPlayTypeSHKD,
r.wRollingBPlayTypeI,
r.wRollingBPlayTypeIHKD,
r.wRollingBPlayTypeCI,
r.wRollingBPlayTypeCIHKD,
r.wRollingBPlayTypeMI,
r.wRollingBPlayTypeMIHKD,
r.wForeignTran,
r.wForeignTranHKD,
r.wWinLossAPlay,
r.wWinLossAPlayHKD,
r.wWinLossBPlay,
r.wWinLossBPlayHKD,
r.wWinLossForeign,
r.wWinLossForeignHKD,
r.wWinLossTelAPlay,
r.wWinLossTelAPlayHKD,
r.wWinLossTelBPlay,
r.wWinLossTelBPlayHKD,
r.wRollingAPlay_WithoutInstant,
r.wRollingAPlayHKD_WithoutInstant,
r.wRollingAPlayTypeC_WithoutInstant,
r.wRollingAPlayTypeS_WithoutInstant,
r.wRollingAPlayTypeI_WithoutInstant,
r.wRollingAPlayTypeCI_WithoutInstant,
r.wRollingAPlayTypeMI_WithoutInstant,
r.wRollingAPlayTypeCHKD_WithoutInstant,
r.wRollingAPlayTypeSHKD_WithoutInstant,
r.wRollingAPlayTypeIHKD_WithoutInstant,
r.wRollingAPlayTypeCIHKD_WithoutInstant,
r.wRollingAPlayTypeMIHKD_WithoutInstant,
r.wRollingBPlay_WithoutInstant,
r.wRollingBPlayHKD_WithoutInstant,
r.wRollingBPlayTypeC_WithoutInstant,
r.wRollingBPlayTypeS_WithoutInstant,
r.wRollingBPlayTypeI_WithoutInstant,
r.wRollingBPlayTypeCI_WithoutInstant,
r.wRollingBPlayTypeMI_WithoutInstant,
r.wRollingBPlayTypeCHKD_WithoutInstant,
r.wRollingBPlayTypeSHKD_WithoutInstant,
r.wRollingBPlayTypeIHKD_WithoutInstant,
r.wRollingBPlayTypeCIHKD_WithoutInstant,
r.wRollingBPlayTypeMIHKD_WithoutInstant,
r.wEasyBetAPlay,
r.wEasyBetAPlayHKD,
r.wEasyBetBPlay,
r.wEasyBetBPlayHKD
FROM dbo.mAgentBalRollingDay r
INNER JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = r.wAgentCodeIn
WHERE ma.wLineGrp <> 'V'
AND r.wDate >= CONVERT(DATE, DATEADD(MONTH, -6, GETDATE()))


GO
