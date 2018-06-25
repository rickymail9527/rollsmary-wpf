SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [spa].[GenIOUWarnOneDayToOverdueSMS]
/*
	版面:每天job都會call一次，然後獲取所有的Marker借貸日期“前一天”到插入數據到eQueProcs,再發給所有戶口跟進人（R#43375,OP#15508）
*/
AS
BEGIN
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sOverDueDays INT = -1, --  -1代表一天后到期
			@sXML XML;

	SELECT @sXML = (SELECT iou.wRefNo --借貸單號
					FROM dbo.mAgentIOU iou
					WHERE DATEDIFF(DAY,ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime),@sNow) + 1 -iou.wCreditDay = @sOverDueDays AND
						  iou.wOverdue <> 'Y' AND --未過期
						  iou.wOutstanding <> 0 --尚欠額不為0
					FOR XML RAW('Record'), ROOT('DataSet'));

	EXEC [spa].[SetQueProcs] 'IOUWARN_ONEDAYTOOVERDUESMS', @sXML, 0, '';
END 
GO
