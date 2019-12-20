SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [testmdRpt].[vwAgentRelateCategory_MD] AS 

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
)

SELECT rt.* FROM 
cteRtn rt INNER JOIN dbo.mAgent ma
ON rt.wAgentCodeIn = ma.wAgentCodeIn
AND ma.wLineGrp <> 'V'






GO
