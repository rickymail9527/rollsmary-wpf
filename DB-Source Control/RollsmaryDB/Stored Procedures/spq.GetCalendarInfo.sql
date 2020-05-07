SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCalendarInfo]
    /*
	  版面：日曆Dtl
	  EXEC 	[spq].[GetCalendarInfo] 1
	*/
    @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
	   SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    WITH cteAllCalendarInfo AS (
	   SELECT RowID, wReferRid, wAgentCodeIn, wTitle, wType, wLocation, wDate, wStartTime, wEndTime, wRemark, wUpdby, wUpdDt
	   FROM dbo.eCalendarInfo AS eci WITH (nolock)
	   UNION ALL
	   SELECT RowID, wReferRid, wAgentCodeIn, wTitle, wType, wLocation, wDate, wStartTime, wEndTime, wRemark, wUpdby, wUpdDt 
	   FROM arch.vwCalendarInfo AS vci WITH (nolock)
    )
    SELECT
	   ci_t.RowID,
	   ci_t.wReferRid,
	   ci_t.wAgentCodeIn,
	   ci_t.wTitle,
	   ci_t.wType,
	   ci_t.wLocation,
	   ci_t.wDate,
	   ci_t.wStartTime,
	   ci_t.wEndTime,
	   ci_t.wRemark,
	   ci_t.wUpdby,
	   ci_t.wUpdDt,
	   'N' AS RecordState
    FROM cteAllCalendarInfo ci_t
    WHERE @pRowID = ci_t.RowID;
END;
GO
