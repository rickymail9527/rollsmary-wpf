-- Stored Procedure

CREATE PROCEDURE [spq].[GetIOUWarnByRID]
(
/*借貸提示*/
	@pRowID				AS			bigint

)
AS
BEGIN
	SET NOCOUNT ON	
	
	Select w.RowID,w.wDate, w.wReportType,w.wRecType, w.wAgentCodeIn, w.wShowOverDue, w.wShowSubLevel, 
		   w.wOverDueDays, w.wMessage, w.wSendDateTime,w.wStatus, w.wNeedNotSend, 0 as wIsSelect, (CASE WHEN w.wStatus = 'C' THEN 'Y' ELSE 'N' END) as wSend,
		   w.wMType
	From eIOUWarn w
	Where w.RowID = @pRowID
END