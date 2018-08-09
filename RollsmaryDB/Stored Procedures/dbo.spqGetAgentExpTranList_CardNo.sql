SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentExpTranList_CardNo]
(
	@pCardNo	AS varchar(50) = '',
	@pYearMonth AS varchar(6),
	@pPageNum int,
	@pPageSize int
)
AS
BEGIN

	SET NOCOUNT ON;
	DECLARE @sAgentCodeIn AS VARCHAR(14), @sCardCodeIn as varchar(14);
		DECLARE @dFirstRow	AS int,
			@dLastRow	AS int;

	IF @pPageSize <= 0
		SET @pPageSize = 0;

	SELECT @dFirstRow = (@pPageNum - 1) * @pPageSize + 1,
		   @dLastRow = @pPageNum * @pPageSize;


	SELECT @sAgentCodeIn = a.wAgentCodeIn,  @sCardCodeIn = c.wCardCodeIn
		FROM mAgentCard AS c LEFT OUTER JOIN
			 mAgent AS a ON c.wAgentCodeIn = a.wAgentCodeIn 
		WHERE wCardNo = @pCardNo;
PRINT @sAgentCodeIn;
PRINT @sCardCodeIn;
PRINT @pYearMonth;
    
	;WITH tResult AS (
	SELECT top 100 m.*,t.wCName AS wExpTypeName,ROW_NUMBER() OVER (ORDER BY wCurDateTime ASC) AS wRowNum  FROM vwExpTran m
	LEFT OUTER JOIN dbo.mExpense t ON m.wCompNo = t.wCompNo AND m.wExpTypeCode = t.wExpTypeCode
	WHERE  wAgentCodeIn = @sAgentCodeIn  AND wYearMth = @pYearMonth  AND t.wLevel = 0 and t.wType = 'TYPE'
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT tResult.*,tCount.* FROM tResult,tCount

		WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum;
END




GO
