CREATE PROCEDURE  [spq].[GetVLineExpenseLst]
(
/*
	exec [spq].[GetVLineExpenseLst] '', '', '', 1000
	exec [spq].[GetVLineExpenseLst] '201410', '2014-11-28', '2014-11-30'   -- prefer yearMth first
	exec [spq].[GetVLineExpenseLst] '', '2014-01-09', '2014-01-09'
*/
	@pYearMonth			AS varchar(6) = '',  --201406
	@pFromDate			AS DATETIME2(7) = null,
	@pToDate			AS DATETIME2(7) = null,
	@pPageSize			AS int = 100,
	@pPageNo			AS int = 1
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dFDate AS Datetime,
			@dTDate AS Datetime,
			@dData	AS Datetime;


	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END


	IF (ISNULL(@pYearMonth, '') <> '' AND LEN(@pYearMonth) = 6) BEGIN
		SET @dData = CONVERT(DATETIME,@pYearMonth+'01');
			--FirstDayOfMonth & LastDayOfMonth
		SET @dFDate =  DATEADD(mm , DATEDIFF (mm, 0, @dData ), 0) ;
		SET @dTDate =  DATEADD(mm , DATEDIFF (mm, 0, @dData )+1, -1 );
	END	ELSE IF (ISNULL(@pFromDate, '') <> '' OR ISNULL(@pToDate, '') <> '') BEGIN
		IF (ISNULL(@pFromDate, '') <> '') BEGIN
			SET @dFDate = @pFromDate
		END
		IF (ISNULL(@pToDate, '') <> '') BEGIN
			SET @dTDate = DateAdd(MILLISECOND, -3, DateAdd(day, 1, @pToDate))
		END
	END ELSE BEGIN
		SET @dFDate = NULL;
		SET @dTDate = NULL;
	END


	;WITH tResult AS(
		SELECT  ROW_NUMBER() OVER(ORDER BY 
										--a.wAgentCode,
										a.wAgentCode_Old,
										v.wDate) AS wRowNum, 
			--a.wAgentCode, 
			a.wAgentCode_Old as wAgentCode, 
			v.*
			FROM [dbo].[eExpTran] AS v  WITH (NOLOCK) inner join magent a WITH (NOLOCK) ON v.wAgentCodeIn = a.wAgentCodeIn
			WHERE a.wLineGrp = 'V' AND (@dFDate IS NULL OR wDate BETWEEN @dFDate AND @dTDate)
	),tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT RowID, wAgentCode, wCompNo, wExpType,wAmount, wCustName, wDate, wCurDateTime, tCount.wRecordCount 
		FROM tResult, tCount
		--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum
		OFFSET (@pPageNo-1)*@pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END