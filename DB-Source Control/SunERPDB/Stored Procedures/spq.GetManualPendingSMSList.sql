SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetManualPendingSMSList]
(   
	  @pStartDateTime DATETIME2,
	  @pEndDateTime DATETIME2,
	  @pPage INT,
	  @pPageSize INT
)
AS
BEGIN
SET NOCOUNT ON
	DECLARE @sStartRow INT
	SET @sStartRow = (@pPage - 1) * @pPageSize
	;WITH tResult AS (
	SELECT
		qp.RowID,
		qp.ActionDT,
		qp.JsonRequest
	FROM
		[SUNERP].[dbo].[SMSQueProcs] qp
	WHERE
		(@pStartDateTime IS NULL OR qp.ActionDT >= @pStartDateTime)
	AND
		(@pEndDateTime IS NULL OR qp.ActionDT <= @pEndDateTime)
	AND
		qp.RecStatus = 'O'
	AND
		qp.SMSType = 'MANUAL'
	),tCount AS (
		SELECT RecordCount = COUNT(1) FROM tResult
	)
	SELECT tResult.*, RecordCount
			FROM tResult, tCount
	ORDER BY
		ActionDT
	OFFSET @sStartRow ROWS FETCH NEXT @pPageSize ROWS ONLY
END
GO
