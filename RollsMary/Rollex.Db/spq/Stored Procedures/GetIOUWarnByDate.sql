-- Stored Procedure

CREATE PROCEDURE [spq].[GetIOUWarnByDate]
(
/*借貸提示*/
	@pDate				AS			DATETIME = NULL,
	@pMType				As			VARCHAR(10)		-- IOU = noraml IOU, F = 海外, Y =營運, default SET to IOU until Special IOU part is done.

)
AS
BEGIN
	SET NOCOUNT ON	
	
	Select w.RowID,w.wDate, w.wReportType,w.wRecType, w.wAgentCodeIn, w.wShowOverDue, w.wShowSubLevel, 
		   w.wOverDueDays, w.wMessage, w.wSendDateTime,w.wStatus, w.wNeedNotSend, 0 as wIsSelect, (CASE WHEN w.wStatus = 'C' THEN 'Y' ELSE 'N' END) as wSend,
		   w.wMType
	From eIOUWarn w
	Where w.wStatus In ('I')
		And w.wDate = @pDate
		And (@pMType = '' OR w.wMType = @pMType)
END