SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE view [scvfin].[vwAgentBalRollingDay] as
select wDate, wAgentCodeIn, wCompNo, wCurrCode, wYearMth, 
/*A數 & B數, WithoutInstant = not include 即出*/
wRollingAPlay, wRollingAPlayHKD, wRollingAPlay_WithoutInstant, wRollingAPlayHKD_WithoutInstant, wWinLossAPlay, wWinLossAPlayHKD,
wRollingBPlay, wRollingBPlayHKD, wRollingBPlay_WithoutInstant, wRollingBPlayHKD_WithoutInstant, wWinLossBPlay, wWinLossBPlayHKD,
/*C = Cash*/
wRollingAPlayTypeC, wRollingAPlayTypeCHKD, wRollingAPlayTypeC_WithoutInstant, wRollingAPlayTypeCHKD_WithoutInstant, 
wRollingBPlayTypeC, wRollingBPlayTypeCHKD, wRollingBPlayTypeC_WithoutInstant, wRollingBPlayTypeCHKD_WithoutInstant, 
/*S = 股本*/
wRollingAPlayTypeS, wRollingAPlayTypeSHKD, wRollingAPlayTypeS_WithoutInstant, wRollingAPlayTypeSHKD_WithoutInstant,
wRollingBPlayTypeS, wRollingBPlayTypeSHKD, wRollingBPlayTypeS_WithoutInstant, wRollingBPlayTypeSHKD_WithoutInstant,
/*I = IOU*/
wRollingAPlayTypeI, wRollingAPlayTypeIHKD, wRollingAPlayTypeI_WithoutInstant, wRollingAPlayTypeIHKD_WithoutInstant,
wRollingBPlayTypeI, wRollingBPlayTypeIHKD, wRollingBPlayTypeI_WithoutInstant, wRollingBPlayTypeIHKD_WithoutInstant,
/*CI = 公司U*/
wRollingAPlayTypeCI, wRollingAPlayTypeCIHKD, wRollingAPlayTypeCI_WithoutInstant, wRollingAPlayTypeCIHKD_WithoutInstant,
wRollingBPlayTypeCI, wRollingBPlayTypeCIHKD, wRollingBPlayTypeCI_WithoutInstant, wRollingBPlayTypeCIHKD_WithoutInstant,
/*MI = 月息*/
wRollingAPlayTypeMI, wRollingAPlayTypeMIHKD, wRollingAPlayTypeMI_WithoutInstant, wRollingAPlayTypeMIHKD_WithoutInstant,
wRollingBPlayTypeMI, wRollingBPlayTypeMIHKD, wRollingBPlayTypeMI_WithoutInstant, wRollingBPlayTypeMIHKD_WithoutInstant,
/*EasyBet A & B*/
wEasyBetAPlay, wEasyBetAPlayHKD, wEasyBetSettledAPlay, wEasyBetSettledAPlayHKD, wEasyBetSettledAPlay_WithoutInstant, wEasyBetSettledAPlayHKD_WithoutInstant,
wEasyBetBPlay, wEasyBetBPlayHKD, wEasyBetSettledBPlay, wEasyBetSettledBPlayHKD, wEasyBetSettledBPlay_WithoutInstant, wEasyBetSettledBPlayHKD_WithoutInstant,
/*Tel A & B*/
wTelAPlay, wTelAPlay_WithoutInstant, wTelAPlayHKD, wTelAPlayHKD_WithoutInstant, wWinLossTelAPlay, wWinLossTelAPlayHKD,
wTelBPlay, wTelBPlay_WithoutInstant, wTelBPlayHKD, wTelBPlayHKD_WithoutInstant, wWinLossTelBPlay, wWinLossTelBPlayHKD,
/*Oversea*/
wForeignTran, wForeignTranHKD, wWinLossForeign, wWinLossForeignHKD,
/*Program*/
wProgramRollingAPlay, wProgramRollingAPlayHKD, wWinLossProgramAPlay, wWinLossProgramAPlayHKD,
/*即出 A & B*/
wRollingInstantSettledAPlay, wRollingInstantSettledAPlayHKD, 
wRollingInstantSettledBPlay, wRollingInstantSettledBPlayHKD
from mAgentBalRollingDay;
GO
