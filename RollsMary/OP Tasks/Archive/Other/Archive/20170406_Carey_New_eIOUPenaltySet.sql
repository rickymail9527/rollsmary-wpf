CREATE TABLE #tmpRollSource(
	wStatus char(1),
	wRollSource varchar(15)
)

CREATE TABLE #tmpCurrCode(
	wLocationGrp varchar(15),
	wCurrCode varchar(3)
)

--INSERT INTO #tmpRollSource(wStatus,wRollSource) VALUES ('O',
INSERT INTO #tmpRollSource(wStatus,wRollSource) VALUES ('O','CAPITAL')
INSERT INTO #tmpRollSource(wStatus,wRollSource) VALUES ('O','CAPITAL_M')
INSERT INTO #tmpRollSource(wStatus,wRollSource) VALUES ('O','MTHINT')
INSERT INTO #tmpRollSource(wStatus,wRollSource) VALUES ('O','MTHINT_M')
INSERT INTO #tmpRollSource(wStatus,wRollSource) VALUES ('O','MASTER')
INSERT INTO #tmpRollSource(wStatus,wRollSource) VALUES ('O','CREDIT')
INSERT INTO #tmpRollSource(wStatus,wRollSource) VALUES ('O','CIO')
INSERT INTO #tmpRollSource(wStatus,wRollSource) VALUES ('O','IOU')
INSERT INTO #tmpRollSource(wStatus,wRollSource) VALUES ('O','HOLD_STORE')
INSERT INTO #tmpRollSource(wStatus,wRollSource) VALUES ('O','HOLD_COMM')

INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('mac01','HKD')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('mac01','CNY')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('philip01','HKD')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('philip01','CNY')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('philip01','PHP')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('kor01','KRW')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('kor01','CNY')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('aust01','AUD')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('aust01','CNY')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('aust01','HKD')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('viet01','USD')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('viet01','CNY')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('viet01','HKD')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('philip02','HKD')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('philip02','CNY')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('philip02','PHP')
INSERT INTO #tmpCurrCode(wLocationGrp,wCurrCode) VALUES ('philip02','TWD')

SELECT eis.wCompNo,eis.wCageCodeIn,eis.wCurDateTime,eis.wAgentCodeIn_Group,eis.wAgentCodeIn_Share,eis.wCreditDay_Share,eis.wPenaltyRate_Share,eis.wAgentCodeIn,
	eis.wCreditDay,eis.wPenaltyRate,eis.wType,eis.wStatus,eis.wRemark,eis.wUpdBy,eis.wUpdDt,tcc.wCurrCode,trs.wRollSource
INTO #tmpIOUPenaltySet
FROM dbo.eIOUPenaltySet eis
INNER JOIN dbo.mCompany mc ON eis.wCompNo = mc.wCompNo
INNER JOIN #tmpCurrCode tcc ON mc.wLocationGrp = tcc.wLocationGrp
INNER JOIN #tmpRollSource trs ON eis.wStatus = trs.wStatus
WHERE eis.wStatus = 'O' 
--AND eis.wAgentCodeIn_Share = '8600020946' AND eis.wAgentCodeIn_Group = '8600020945' AND mc.wLocationGrp = 'philip02'

SELECT * FROM #tmpIOUPenaltySet tis
ORDER BY wCompNo,wCageCodeIn,wAgentCodeIn_Group,wAgentCodeIn_Share,wAgentCodeIn,wCurrCode,wRollSource

DECLARE @sRecordCount int
DECLARE @sCTRowNo bigint = 0
SELECT @sRecordCount = count(*) FROM #tmpIOUPenaltySet t

--/*
exec [spa].[GetRowID_Mut] 95, 'eIOUPenaltySet', @sRecordCount, @sCTRowNo output
set @sCTRowNo -= @sRecordCount

INSERT INTO dbo.eIOUPenaltySet
	(RowID,wCompNo,wCageCodeIn,wCurDateTime,wAgentCodeIn_Group,wAgentCodeIn_Share,wCreditDay_Share,wPenaltyRate_Share,wAgentCodeIn,
	wCreditDay,wPenaltyRate,wType,wStatus,wRemark,wUpdBy,wUpdDt,wCurrCode,wRollSource)
SELECT (row_number() over (order by wCompNo,wCageCodeIn,wAgentCodeIn_Group,wAgentCodeIn_Share,wAgentCodeIn,wCurrCode,wRollSource)) + @sCTRowNo,
	wCompNo,wCageCodeIn,wCurDateTime,wAgentCodeIn_Group,wAgentCodeIn_Share,wCreditDay_Share,wPenaltyRate_Share,wAgentCodeIn,
	wCreditDay,wPenaltyRate,wType,wStatus,wRemark,wUpdBy,wUpdDt,wCurrCode,wRollSource
FROM #tmpIOUPenaltySet tis
--*/


SELECT *
--UPDATE eis SET eis.wStatus = 'C'
FROM dbo.eIOUPenaltySet eis
WHERE eis.wCurrCode = '' AND eis.wRollSource = ''

DROP TABLE #tmpCurrCode
DROP TABLE #tmpRollSource
DROP TABLE #tmpIOUPenaltySet
