SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



Create VIEW [test].[vwAgentBal]
AS
SELECT 
wAgentCodeIn
,wCompNo
,wCageCodeIn
,wCounter
,wCurrCode
,wStoreCashChip
,wMthInterestAmt
,wCapitalAmt
,wForeignCapitalAmt
,wFreezeAmt
,wYellowAmt
,wOperateAmt
,wHoldChipAmt
,wGroupMarkerAmt
,wStoreChip
,wChip_Store
,wChip_Win
,wLineGrp
FROM mAgentBal





GO
