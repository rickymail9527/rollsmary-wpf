SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE VIEW [mdRpt].[vwAgentCreditBal_MD] AS 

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
),
cteIOUMaxDayPass AS (
		SELECT MAX(   CASE
						  WHEN miou.wMType IN ( 'Y', 'F' ) THEN
							  DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), dbo.fnUTC8Now()) - ISNULL(miou.wCreditDay, 0) + 1
						  ELSE DATEDIFF(DAY, miou.wCurDateTime, dbo.fnUTC8Now()) - ISNULL(miou.wCreditDay, 0) + 1
					  END
				  ) AS wMaxDayPassed,
			   miou.wAgentCodeIn
		FROM dbo.mAgentIOU AS miou
		WHERE miou.wOutstandingHKD > 0 AND miou.wOverdue = 'Y'
		GROUP BY miou.wAgentCodeIn
)
SELECT
mac.wAgentCodeIn, 
chipB.wBAmount, -- 存卡
(mac.wCapitalAmt + mac.wMthInterestAmt + mac.wCreditAmt + mac.wCreditCapitalAmt + mac.wMasterCasinoCreditAmt) AS wCredit_Sum, -- 總批額
mac.wCapitalAmt, --  股本
mac.wMthInterestAmt, -- 月息
mac.wFreezeAmt, -- 凍結
p.wIOUPenalty, -- 罰息
ISNULL(imdp.wMaxDayPassed, 0) AS wMaxDayPassed, -- 批額戶口最長過期天數
(mac.wOutstanding_CAP + mac.wOutstanding_MTH + mac.wOutstanding_MASTER + mac.wOutstanding_CREDIT 
+ mac.wOutstanding_IOU + mac.wOutstanding_CIO + mac.wOutstanding_CH 
+ mac.wOutstanding_F + mac.wOutstanding_Y) AS wOutstanding_Sum, --總已簽額
(mac.wOutstanding_CAP + mac.wOutstanding_MTH + mac.wOutstanding_MASTER + mac.wOutstanding_CREDIT 
+ mac.wOutstanding_IOU + mac.wOutstanding_CIO + mac.wOutstanding_CH ) AS wOutstanding_M, --已簽M
mac.wOutstanding_F, -- 已簽海外
mac.wOutstanding_Y, -- 已簽營運
(mac.wOutstanding_CAP_N + mac.wOutstanding_MTH_N + mac.wOutstanding_MASTER_N + mac.wOutstanding_CREDIT_N 
+ mac.wOutstanding_IOU_N + mac.wOutstanding_CIO_N + mac.wOutstanding_CH_N 
+ mac.wOutstanding_F_N + mac.wOutstanding_Y_N) AS wOutstanding_Sum_N, --總已簽額 - 未過期
(mac.wOutstanding_CAP_N + mac.wOutstanding_MTH_N + mac.wOutstanding_MASTER_N + mac.wOutstanding_CREDIT_N 
+ mac.wOutstanding_IOU_N + mac.wOutstanding_CIO_N + mac.wOutstanding_CH_N) AS wOutstanding_M_N, --已簽M - 未過期
mac.wOutstanding_F_N, -- 已簽海外 – 未過期
mac.wOutstanding_Y_N, -- 已簽營運 – 未過期
mac.wUpdDt
FROM mAgentCredit mac
LEFT JOIN cteChipB chipB ON chipB.wAgentCodeIn = mac.wAgentCodeIn
LEFT JOIN cte_AgentIOUPenalty p ON p.wAgentCodeIn = mac.wAgentCodeIn
LEFT JOIN cteIOUMaxDayPass imdp ON imdp.wAgentCodeIn = mac.wAgentCodeIn AND imdp.wMaxDayPassed > 0
INNER JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = mac.wAgentCodeIn
WHERE mac.wType = 'LIVE' AND ma.wLineGrp <> 'V'









GO
