SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCalendarInfoList_ByTripRid] 
(/*
	版面：市場部 -> 
	Remark:根據查數易的戶口，查日曆的某月
	exec [spq].[GetCalendarInfoList_ByTripRid] 99000000010000, '2017-10-26', '2017-11-01'
*/
  @pTripRID  BIGINT, --旅程
  @pFromDate    DATE,   --日曆的開始日 e.g.2017-7-30
  @pToDate     DATE    --日期的結束日  e.g. 2017-9-3
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sCntDay INT = 2;--每天顯示的記錄數

	WITH cteAllCalendarInfo AS (
	   SELECT RowID, wReferRid, wAgentCodeIn, wTitle, wType, wLocation, wDate, wStartTime, wEndTime, wRemark, wUpdby, wUpdDt 
	   FROM dbo.eCalendarInfo AS eci
	   UNION ALL
	   SELECT RowID, wReferRid, wAgentCodeIn, wTitle, wType, wLocation, wDate, wStartTime, wEndTime, wRemark, wUpdby, wUpdDt 
	   FROM arch.vwCalendarInfo AS vci
     )
	SELECT 	c.RowID
      ,c.wReferRid
      ,c.wAgentCodeIn
      ,c.wTitle
      ,c.wType
      ,c.wLocation
      ,c.wDate
      ,c.wStartTime
      ,c.wEndTime
      ,c.wRemark
      ,c.wUpdby
      ,c.wUpdDt
	FROM cteAllCalendarInfo AS c
	WHERE (@pTripRID = c.wReferRid)  AND 
		  (@pFromDate <= CAST(c.wStartTime AS DATE) AND @pToDate >= CAST(c.wStartTime AS DATE) OR
		  (@pFromDate <= CAST(c.wEndTime AS DATE) AND @pToDate >= CAST(c.wEndTime AS DATE)) OR
		  (@pFromDate >=  CAST(c.wStartTime AS DATE) AND @pToDate <=  CAST(c.wEndTime AS DATE)) )

END

GO
