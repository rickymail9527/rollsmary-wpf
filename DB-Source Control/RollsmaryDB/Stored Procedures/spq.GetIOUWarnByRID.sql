SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spq].[GetIOUWarnByRID]
(
/*借貸提示*/
	@pRowID				AS			bigint

)
AS
BEGIN
	SET NOCOUNT ON;	
	
	WITH cteAllIOUWarn AS (
	   SELECT RowID,wDate, wReportType,wRecType, wAgentCodeIn, wShowOverDue, wShowSubLevel, 
		   wOverDueDays, wMessage, wSendDateTime,wStatus, wNeedNotSend, wMType FROM dbo.eIOUWarn AS eiw
	   UNION ALL
	   SELECT RowID,wDate, wReportType,wRecType, wAgentCodeIn, wShowOverDue, wShowSubLevel, 
		   wOverDueDays, wMessage, wSendDateTime,wStatus, wNeedNotSend, wMType FROM arch.vwIOUWarn AS viw
	)
	Select w.RowID,w.wDate, w.wReportType,w.wRecType, w.wAgentCodeIn, w.wShowOverDue, w.wShowSubLevel, 
		   w.wOverDueDays, w.wMessage, w.wSendDateTime,w.wStatus, w.wNeedNotSend, 0 as wIsSelect, (CASE WHEN w.wStatus = 'C' THEN 'Y' ELSE 'N' END) as wSend,
		   w.wMType
	From cteAllIOUWarn w
	Where w.RowID = @pRowID
END
GO
