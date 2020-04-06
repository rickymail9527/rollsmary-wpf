SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO







CREATE VIEW [testmdRpt].[vwAgentCreditBal_MD] AS 

WITH cteCurrFx AS
(
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')
)
,cteChipB AS
(
		SELECT mab.wAgentCodeIn,SUM(mab.wStoreCashChip * curr.wFxRate) AS wBAmount
		FROM dbo.mAgentBal mab
		LEFT JOIN cteCurrFx curr ON mab.wCurrCode = curr.wCurrCode
		GROUP BY wAgentCodeIn
)
,cte_AgentIOUPenalty AS (
		SELECT eip.wAgentCodeIn
		,ISNULL(SUM((eip.wInAmt - eip.wTotSettleAmt) * curr.wFxRate),0) AS  wIOUPenalty
		FROM dbo.eIOUPenalty eip 
		LEFT JOIN cteCurrFx curr
		ON eip.wCurrCode = curr.wCurrCode
		AND curr.wToCurrCode = 'HKD'
		WHERE eip.wStatus = 'O' AND eip.wDisable_Permanent != 1 AND eip.wDisable_Current != 1 AND ISNULL(eip.wActionType,'') = ''
		GROUP BY eip.wAgentCodeIn
) 
SELECT
mac.wAgentCodeIn, 
chipB.wBAmount, -- 存卡
(mac.wCapitalAmt + mac.wMthInterestAmt + mac.wCreditAmt + mac.wCreditCapitalAmt + mac.wMasterCasinoCreditAmt) AS wCredit_Sum, -- 總批額
mac.wCapitalAmt, --  股本
mac.wMthInterestAmt, -- 月息
mac.wFreezeAmt, -- 凍結
p.wIOUPenalty, -- 罰息
(mac.wTTLOutstanding_CAP + mac.wTTLOutstanding_MTH + mac.wTTLOutstanding_MASTER + mac.wTTLOutstanding_CREDIT 
+ mac.wTTLOutstanding_IOU + mac.wTTLOutstanding_CIO + mac.wOutstanding_CH 
+ mac.wTTLOutstanding_F + mac.wTTLOutstanding_Y) AS wTTLOutstanding_Sum, --總已簽額
(mac.wTTLOutstanding_CAP + mac.wTTLOutstanding_MTH + mac.wTTLOutstanding_MASTER + mac.wTTLOutstanding_CREDIT 
+ mac.wTTLOutstanding_IOU + mac.wTTLOutstanding_CIO + mac.wOutstanding_CH ) AS wTTLOutstanding_M, --已簽M
mac.wTTLOutstanding_F, -- 已簽海外
mac.wTTLOutstanding_Y, -- 已簽營運
(mac.wTTLOutstanding_CAP_N + mac.wTTLOutstanding_MTH_N + mac.wTTLOutstanding_MASTER_N + mac.wTTLOutstanding_CREDIT_N 
+ mac.wTTLOutstanding_IOU_N + mac.wTTLOutstanding_CIO_N + mac.wOutstanding_CH_N 
+ mac.wTTLOutstanding_F_N + mac.wTTLOutstanding_Y_N) AS wTTLOutstanding_Sum_N, --總已簽額 - 未過期
(mac.wTTLOutstanding_CAP_N + mac.wTTLOutstanding_MTH_N + mac.wTTLOutstanding_MASTER_N + mac.wTTLOutstanding_CREDIT_N 
+ mac.wTTLOutstanding_IOU_N + mac.wTTLOutstanding_CIO_N + mac.wOutstanding_CH_N) AS wTTLOutstanding_M_N, --已簽M - 未過期
mac.wTTLOutstanding_F_N, -- 已簽海外 – 未過期
mac.wTTLOutstanding_Y_N, -- 已簽營運 – 未過期
mac.wUpdDt
FROM mAgentCredit mac
LEFT JOIN cteChipB chipB ON chipB.wAgentCodeIn = mac.wAgentCodeIn
LEFT JOIN cte_AgentIOUPenalty p ON p.wAgentCodeIn = mac.wAgentCodeIn
INNER JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = mac.wAgentCodeIn
WHERE mac.wType = 'LIVE' AND ma.wLineGrp <> 'V'







GO
