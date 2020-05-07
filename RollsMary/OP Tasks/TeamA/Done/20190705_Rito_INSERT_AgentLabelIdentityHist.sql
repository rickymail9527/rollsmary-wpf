DECLARE @pNow datetime2 = dbo.fnUTC8Now(), @pYearMth varchar(6) = '201810';

SELECT wAgentCodeIn,
	wDepartmentCD,
	max(wYearMth) AS wYearMth,
	wType
INTO #sDataSet_AgentLabelIdentityHist
FROM mAgentLabelIdentityHist
GROUP BY wAgentCodeIn,wDepartmentCD,wType;

INSERT INTO dbo.mAgentLabelIdentityHist
(
	wAgentCodeIn,
	wDepartmentCD,
	wYearMth,
	wType,
	wValue,
	wUpdBy,
	wUpdDt
)
SELECT malih.wAgentCodeIn AS wAgenCodeIn, 
	malih.wDepartmentCD AS wDepartmentCD, 
	dbo.fnAddYearMth(malih.wYearMth,1) AS wYearMth,
	malih.wType AS wType,
	'N' AS wValue,
	'1000000000' AS wUpdBy,
	@pNow AS wUpdDt
FROM #sDataSet_AgentLabelIdentityHist AS malih
WHERE wYearMth <= @pYearMth
ORDER BY malih.wAgentCodeIn;

DROP TABLE #sDataSet_AgentLabelIdentityHist;