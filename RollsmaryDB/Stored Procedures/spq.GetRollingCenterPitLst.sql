SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRollingCenterPitLst] 
(
	@pJson NVARCHAR(MAX)
)
AS
BEGIN	

DECLARE @sRollTranNo VARCHAR(14)

;

WITH tmptab AS(
SELECT *
FROM OPENJSON(@pJson) 
  WITH (sRollTranNo varchar(14) '$.sRollTranNo'
	) 
)		 
SELECT @sRollTranNo = tmptab.sRollTranNo FROM tmptab 

;WITH cteTmpPitTranRoll AS (
SELECT 
ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
ptr.PitTranRID, 
pt.CompNo, 
pt.CageCodeIn, 
ptr.PitDate,
pt.AgentType,
pt.RollTranNo,
ptr.WinLoss 
FROM sunerp.dbo.PitTranRoll ptr
INNER JOIN SUNERP.dbo.PitTran pt
ON pt.RowID = ptr.PitTranRID
INNER JOIN SUNERP.dbo.PitShift ps
ON ps.CompNo = pt.CompNo
AND ps.CageCodeIn = pt.CageCodeIn
WHERE 
pt.RollTranNo = @sRollTranNo
AND ptr.PitDate = ps.PitDate
AND (
(pt.RecStatus = 'A' AND pt.CheckInDT <= ps.EndDT AND pt.PitDate <= ps.PitDate) -- 個更完結前入場 * 有唔同要留意
OR (pt.RecStatus = 'T' AND 
((pt.CheckOutDT >= ps.StartDT AND pt.CheckOutDT <= ps.EndDT) -- 當日離場
OR (pt.CheckInDT <= ps.StartDT AND pt.CheckOutDT > ps.EndDT AND pt.PitDate <= ps.PitDate) -- 已離場 + 當日在場 * 有唔同要留意
OR (pt.CheckInDT >= ps.StartDT AND pt.CheckInDT <= ps.EndDT AND pt.PitDate <= ps.PitDate) -- 已離場 + 當日入場 * 有唔同要留意
OR (pt.CheckOutDT < ps.StartDT AND pt.IsNextShiftCheckOut = 'Y' AND pt.CheckOutPitDate >= ps.PitDate) -- 已離場 + 跨更離場 * 有唔同要留意
)
)
)
AND pt.RecStatus <> 'D'
)
SELECT 
pr.PitTranRID,
pr.CompNo,
pr.CageCodeIn,
pr.PitDate,
pr.AgentType,
ptc.CustName,
pr.RollTranNo,
pr.WinLoss 
FROM cteTmpPitTranRoll pr 
INNER JOIN SUNERP.dbo.PitTranCust ptc
ON ptc.PitTranRID = pr.PitTranRID
AND ((pr.AgentType = 'AGENT' AND ptc.CustType IN ('CUST', 'WALKIN', 'TELBCUST'))
OR pr.AgentType = 'GAMBLERS' AND ptc.CustType IN ('OWNER', 'BOSS', 'TELBCUST')) 
WHERE pr.RowNum = 1
   
END
GO
