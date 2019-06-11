SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetVLineCageIOUDetail]
(

	@pCompNo			AS int,
	@pPageSize			AS int = 0,
	@pPageNo			AS int = 1
	
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dFirstRow	AS int,
			@dLastRow	AS int;
	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END

	SELECT @dFirstRow = (@pPageNo -1)*@pPageSize +1,
			@dLastRow = @pPageNo * @pPageSize;


	WITH tResult AS(
		SELECT  ROW_NUMBER() OVER(ORDER BY v.wAgentCode,v.wBorrower,v.wDate DESC) AS wRowNum,v.*
			FROM [dbo].[vwIOUTran] AS v
			WHERE v.wLineGrp = 'V' AND (v.wCompNo= @pCompNo)
	),tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT RowID, wAgentCode, wBorrower, wAmount, wDate, wCurDateTime, wRefNo, Case when wStatus = 'O' then DATEDIFF(day,wCurDateTime,Dateadd(HOUR, 8, getutcdate())) - wCreditDay else 0 end AS wDayPassed,  wCreditDay,wIOUType, wStatus ,tCount.wRecordCount
		FROM tResult, tCount
		WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum;
END



GO
