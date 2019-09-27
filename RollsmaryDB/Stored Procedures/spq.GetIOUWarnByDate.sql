SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spq].[GetIOUWarnByDate]
(
/*借貸提示*/
	@pDate				AS			DATETIME = NULL,
	@pMType				As			VARCHAR(10)		-- IOU = noraml IOU, F = 海外, Y =營運, default SET to IOU until Special IOU part is done.
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUWarn VARCHAR(1);

	SET @sTable = 'eIOUWarn';
	SET @sDateTime = @pDate;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUWarn OUTPUT;
							
	;WITH cteAllIOUWarn AS (
	   SELECT RowID,wDate, wReportType,wRecType, wAgentCodeIn, wShowOverDue, wShowSubLevel, 
		   wOverDueDays, wMessage, wSendDateTime,wStatus, wNeedNotSend, wMType FROM dbo.eIOUWarn AS eiw
	   UNION ALL
	   SELECT RowID,wDate, wReportType,wRecType, wAgentCodeIn, wShowOverDue, wShowSubLevel, 
		   wOverDueDays, wMessage, wSendDateTime,wStatus, wNeedNotSend, wMType FROM arch.vwIOUWarn AS viw WHERE @sUseArcheIOUWarn = 'Y'
	)
	Select w.RowID,w.wDate, w.wReportType,w.wRecType, w.wAgentCodeIn, w.wShowOverDue, w.wShowSubLevel, 
		   w.wOverDueDays, w.wMessage, w.wSendDateTime,w.wStatus, w.wNeedNotSend, 0 as wIsSelect, (CASE WHEN w.wStatus = 'C' THEN 'Y' ELSE 'N' END) as wSend,
		   w.wMType
	From cteAllIOUWarn w
	Where w.wStatus In ('I')
		And w.wDate = @pDate
		And (@pMType = '' OR w.wMType = @pMType)
END
GO
