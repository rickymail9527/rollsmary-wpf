SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCalendarInfoByDate]
(/*
	版面：查數易CRM - >日曆->某天的List
	Remark:根據查數易的戶口，查日曆的某月

	EXEC [spq].[GetCalendarInfoByDate] '','2017-01-07',''

	select * from eCalendarInfo
*/
  @pAgentCodeIn  VARCHAR(30), --戶口
  @pDate         DATE,
   @pLineGrp VARCHAR(50) = ''
  )
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCalendarInfo VARCHAR(1);

	SET @sTable = 'eCalendarInfo';
	SET @sDateTime = @pDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCalendarInfo OUTPUT; 	

	;WITH cteAllCalendarInfo AS (
	   SELECT RowID, wReferRid, wAgentCodeIn, wTitle, wType, wLocation, wDate, wStartTime, wEndTime, wRemark 
	   FROM dbo.eCalendarInfo AS eci WITH (nolock)
	   UNION ALL
	   SELECT RowID, wReferRid, wAgentCodeIn, wTitle, wType, wLocation, wDate, wStartTime, wEndTime, wRemark  
	   FROM arch.vwCalendarInfo AS vci WITH (nolock) WHERE @sUseArcheCalendarInfo = 'Y'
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
	FROM cteAllCalendarInfo AS c INNER JOIN
		 dbo.mAgent AS t WITH(NOLOCK) ON c.wAgentCodeIn = t.wAgentCodeIn
	WHERE (@pAgentCodeIn = '' OR c.wAgentCodeIn = @pAgentCodeIn) AND 
			(@pDate >= CAST(c.wStartTime AS DATE) AND @pDate <= CAST(c.wEndTime AS DATE)) AND
			(ISNULL(@pLineGrp,'') = '' OR @pLineGrp IN(t.wLineGrp,t.wViewGrp));
END
GO
