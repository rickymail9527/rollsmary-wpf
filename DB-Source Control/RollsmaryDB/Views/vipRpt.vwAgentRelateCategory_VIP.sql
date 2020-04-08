SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE VIEW [vipRpt].[vwAgentRelateCategory_VIP] AS 

WITH cteDC AS
(
	SELECT ma.wAgentCodeIn, 'DIRECT_CREDIT' AS wRelateCategory
	FROM dbo.mAgent ma
	WHERE ma.wIsDirectCreditAcc = 'Y' AND ma.wStatus <> 'T'
),
cteBadDebts AS
(
	SELECT mae.wAgentCodeIn, 'BAD_DEBTS' AS wRelateCategory
	FROM dbo.mAgentExt mae
	INNER JOIN dbo.mAgent ma ON mae.wAgentCodeIn = ma.wAgentCodeIn
	WHERE mae.wCreditBlackList = 'Y' AND ma.wStatus <> 'T'
),
cteStopM AS
(
	SELECT mae.wAgentCodeIn, 'STOP_M' AS wRelateCategory
	FROM dbo.mAgentExt mae
	INNER JOIN dbo.mAgent ma ON mae.wAgentCodeIn = ma.wAgentCodeIn
	WHERE mae.wStopM = 'Y' AND ma.wStatus <> 'T'
),
cteMDAgent AS (
	SELECT wAgentCodeIn, 'MD_CLIENT' AS wRelateCategory FROM dbo.fnGetMDAgentLst() 
),
cteCurrDate AS (
	SELECT msp.wYear + msp.wMonth AS wCurrYearMth
	FROM dbo.mSettlePeriod msp
	WHERE msp.wCompNo = 95 AND dbo.fnUTC8Now() BETWEEN msp.wStartDate AND msp.wEndDate
),
cteBefore12YearMth AS (
	SELECT ( CONVERT(NVARCHAR(6), DATEADD(MONTH, -11, CONVERT(DATETIME, cd.wCurrYearMth + '01')), 112) ) AS wBefore12YearMth FROM cteCurrDate AS cd
),
cteLoyAltyAB AS (
	SELECT ertd.wAgentCodeIn, 'LOYALTY_AB' AS wRelateCategory
    FROM(	
         SELECT RowID, wAgentCodeIn, wYear, wMonth
	     FROM dbo.eRollTranDtl
	     UNION ALL
	     SELECT RowID, wAgentCodeIn, wYear, wMonth
	     FROM arch.vwRollTranDtl
		 ) ertd
    WHERE ertd.wYear+ertd.wMonth BETWEEN (SELECT wBefore12YearMth FROM cteBefore12YearMth) AND (SELECT wCurrYearMth FROM cteCurrDate)
	GROUP BY ertd.wYear + ertd.wMonth,ertd.wAgentCodeIn
    HAVING COUNT(1) = 12
),
cteLowCredit AS (
	SELECT mai.wAgentCodeIn,'LOW_CREDIT' AS wRelateCategory
	FROM dbo.mAgentIdentity mai
    WHERE mai.wValue = 'Y' AND mai.wType='LOW_CREDIT'
),
cteCancelCredit AS (
	SELECT mai.wAgentCodeIn,'CANCEL_CREDIT' AS wRelateCategory
	FROM dbo.mAgentIdentity mai
    WHERE mai.wValue = 'Y' AND mai.wType='CANCEL_CREDIT'
),
--No_Follow
cteInLine AS (
	SELECT ma.wAgentCodeIn, CASE WHEN md.wUpdDt > ISNULL(ma.wUpdDt,ma.wCreateDate) THEN md.wUpdDt ELSE ISNULL(ma.wUpdDt,ma.wCreateDate) END AS wUpdDt
	FROM dbo.mAgent ma WITH (NOLOCK)
	INNER JOIN mAgentMD md WITH (NOLOCK)
	ON ma.wUpLvlAgentCodeIn = md.wAgentCodeIn
	AND md.wStatus = 'A'
	WHERE ma.wType IN ('AGENT', 'STORE') AND ma.wStatus = 'A' AND md.wType = 'INCLUDE_LINE'
), cteExLine AS (
   SELECT ma.wAgentCodeIn
   FROM dbo.mAgent ma WITH (NOLOCK)
   INNER JOIN mAgentMD md WITH (NOLOCK)
   ON ma.wUpLvlAgentCodeIn = md.wAgentCodeIn
   AND md.wStatus = 'A'
   WHERE ma.wType IN ('AGENT', 'STORE') AND ma.wStatus = 'A' AND md.wType = 'EXCLUDE_LINE'
), cteLine AS (
	SELECT il.wAgentCodeIn, il.wUpdDt FROM cteInLine il
	LEFT JOIN cteExLine el
	ON il.wAgentCodeIn = el.wAgentCodeIn
	WHERE el.wAgentCodeIn IS NULL
), 
cteInAgent AS (
	SELECT il.wAgentCodeIn, il.wUpdDt FROM cteLine il
	UNION ALL
	SELECT ma.wAgentCodeIn, CASE WHEN md.wUpdDt > ISNULL(ma.wUpdDt,ma.wCreateDate) THEN md.wUpdDt ELSE ISNULL(ma.wUpdDt,ma.wCreateDate) END AS wUpdDt
	FROM dbo.mAgent ma WITH (NOLOCK)
	INNER JOIN mAgentMD md WITH (NOLOCK)
	ON ma.wAgentCodeIn = md.wAgentCodeIn
	AND md.wStatus = 'A'
	WHERE ma.wType IN ('AGENT', 'STORE') AND ma.wStatus = 'A' AND md.wType = 'INCLUDE_AGENT'
), 
cteInAgent_Group AS (
	SELECT il.wAgentCodeIn, MAX(il.wUpdDt) AS wUpdDt FROM cteInAgent il GROUP BY il.wAgentCodeIn
), 
cteExAgent AS (
	SELECT ma.wAgentCodeIn
	FROM dbo.mAgent ma WITH (NOLOCK)
	INNER JOIN mAgentMD md WITH (NOLOCK)
	ON ma.wAgentCodeIn = md.wAgentCodeIn
	AND md.wStatus = 'A'
	WHERE ma.wType IN ('AGENT', 'STORE') AND ma.wStatus = 'A' AND md.wType = 'EXCLUDE_AGENT'
),
cteAgent AS (
    SELECT il.wAgentCodeIn, il.wUpdDt FROM cteInAgent_Group il
	LEFT JOIN cteExAgent el
	ON il.wAgentCodeIn = el.wAgentCodeIn
	WHERE el.wAgentCodeIn IS NULL
),	
cteAgentLebel AS (
	SELECT mal.wLabelCode
	FROM dbo.mAgentLabel mal
	WHERE mal.wLang = 'zh-TW' AND (mal.wLabelCode <> 'EXP_BOSS_SPECIAL' OR (mal.wLabelCode = 'EXP_BOSS_SPECIAL' AND mal.wDepartmentCD = 'ROOM'))																															
),
cteMDFollow AS (
	SELECT rd.wAgentCodeIn, ISNULL(mf.wStatus,'T') AS wStatus
	FROM (SELECT * FROM cteAgent 
	     INNER JOIN cteAgentLebel ll ON ll.wLabelCode = 'MD_CLIENT') rd 
	LEFT JOIN mAgentFollow mf WITH (NOLOCK) 
	ON rd.wAgentCodeIn = mf.wAgentCodeIn
	WHERE rd.wLabelCode = 'MD_CLIENT' AND mf.wYearMth = '' AND mf.wStatus = 'A'
),
cteRollList AS (
		SELECT DISTINCT smal.wAgentCodeIn FROM cteAgent smal
		INNER JOIN dbo.eRollTran ert WITH (NOLOCK) 
			ON ert.wAgentCodeIn = smal.wAgentCodeIn
),
cteNoFollow AS (
	SELECT DISTINCT mda.wAgentCodeIn, 'NO_FOLLOW' AS wRelateCategory
	FROM cteAgent mda
	LEFT JOIN cteMDFollow mf WITH (NOLOCK) 
		ON mf.wAgentCodeIn = mda.wAgentCodeIn
	LEFT JOIN cteRollList cr WITH (NOLOCK) 
		ON cr.wAgentCodeIn = mda.wAgentCodeIn
	WHERE mf.wAgentCodeIn IS NULL AND cr.wAgentCodeIn IS NULL
),
cteStatusRecover AS (
	SELECT ag.wAgentCodeIn,'STATUS_RECOVER' AS wRelateCategory
	FROM dbo.mAgent ag
	INNER JOIN dbo.mAgentExt ext WITH (NOLOCK) 
    ON ag.wAgentCodeIn = ext.wAgentCodeIn
    WHERE ag.wType IN ('AGENT', 'STORE') AND ISNULL(ext.wStatusRecoverCount, 0) > 0
),
cte90DayInactive AS (
	SELECT ai.wAgentCodeIn,'90DAY_INACTIVE' AS wRelateCategory
	FROM dbo.mAgentLossRecover ai
    WHERE ai.w90DaysLost + IIF(ai.wDaysPassAfterLastRoll >= 90 AND ai.wDaysPassAfterLastRoll < 180, 1, 0) > 0
),
cte180DayInactive AS (
	SELECT ai.wAgentCodeIn,'180DAY_INACTIVE' AS wRelateCategory
	FROM dbo.mAgentLossRecover ai
	WHERE ai.w180DaysLost + IIF(ai.wDaysPassAfterLastRoll >= 180, 1, 0) > 0
),
cteMDRecover AS(
	SELECT ai.wAgentCodeIn,'MD_RECOVER' AS wRelateCategory
	FROM dbo.mAgentLossRecover ai
	WHERE ai.wRecovery > 0
),
cteRtn AS (

	SELECT mai.wAgentCodeIn, mai.wType AS wRelateCategory FROM dbo.mAgentIdentity mai
	INNER JOIN mAgent ma ON ma.wAgentCodeIn = mai.wAgentCodeIn
	WHERE wValue = 'Y'AND ma.wStatus <> 'T'
	UNION
	SELECT * FROM cteDC
	UNION
	SELECT * FROM cteBadDebts
	UNION
	SELECT * FROM cteStopM
	UNION
	SELECT * FROM cteMDAgent
	UNION
	SELECT * FROM cteLoyAltyAB
	UNION
	SELECT * FROM cteLowCredit
	UNION
	SELECT * FROM cteCancelCredit
	UNION
	SELECT * FROM cteNoFollow
	UNION
	SELECT * FROM cteStatusRecover
	UNION
	SELECT * FROM cte90DayInactive
	UNION
	SELECT * FROM cte180DayInactive
	UNION
	SELECT * FROM cteMDRecover
)

SELECT rt.* FROM 
cteRtn rt INNER JOIN dbo.mAgent ma
ON rt.wAgentCodeIn = ma.wAgentCodeIn
AND ma.wLineGrp <> 'V'





GO
