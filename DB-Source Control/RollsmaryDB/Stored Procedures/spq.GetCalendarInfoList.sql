SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCalendarInfoList] 
(/*
	版面：查數易CRM - >日曆List
	Remark:根據查數易的戶口，查日曆的某月
*/
  @pAgentCodeIn  VARCHAR(30), --戶口
  @pFromDate    DATE,   --日曆的開始日 e.g.2017-7-30
  @pToDate     DATE,    --日期的結束日  e.g. 2017-9-3
  @pLineGrp VARCHAR(50) = ''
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
	  ,t.wAgentCode_Display 
	  ,t.wCName AS wAgentCName
	FROM cteAllCalendarInfo AS c INNER JOIN
		 dbo.mAgent AS t WITH(NOLOCK) ON c.wAgentCodeIn = t.wAgentCodeIn
	WHERE (@pAgentCodeIn = ''OR c.wAgentCodeIn = @pAgentCodeIn)  AND 
		(@pFromDate <= CAST(c.wStartTime AS DATE) AND @pToDate >= CAST(c.wStartTime AS DATE) OR
		 (@pFromDate <= CAST(c.wEndTime AS DATE) AND @pToDate >= CAST(c.wEndTime AS DATE)) OR
		(@pFromDate >=  CAST(c.wStartTime AS DATE) AND @pToDate <=  CAST(c.wEndTime AS DATE)) ) AND 
		(@pLineGrp = '' OR @pLineGrp IN(t.wLineGrp,t.wViewGrp))

END

GO
