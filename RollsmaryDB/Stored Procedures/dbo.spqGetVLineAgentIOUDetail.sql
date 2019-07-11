SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetVLineAgentIOUDetail]
(
/*
	exec [dbo].[spqGetVLineAgentIOUDetail] 'VV1'
	exec [dbo].[spqGetVLineAgentIOUDetail] '', '2014-11-05', '2014-11-06'
*/
	@pAgentCode			AS nvarchar(20) = '',
	@pFromDate			AS DATETIME2(7) = null,
	@pToDate			AS DATETIME2(7) = null,
	@pPageSize			AS int = 50,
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
		SELECT  ROW_NUMBER() OVER(ORDER BY v.wAgentCode,v.wBorrower,v.wDate DESC) AS wRowNum, v.*
			FROM [dbo].[vwIOUTran] AS v
			WHERE v.wLineGrp = 'V' AND RIGHT(wTranType, 1) = 'O'
				AND (@pAgentCode = '' OR v.wAgentCode= @pAgentCode OR v.wAgentCode_Old = @pAgentCode) 
				AND (@pFromDate is null OR v.wCurDateTime >= @pFromDate)
				AND (@pToDate is null OR v.wCurDateTime <= DateAdd(MILLISECOND, -3, DateAdd(day, 1, @pToDate)) )
	),tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT 
    	RowID, wAgentCode, wBorrower,wAmount, isnull(wAmount - wTotSetAmt, 0) AS wOutstanding , wDate,
		wCurDateTime, wRefNo, 
        Case when wStatus = 'O' then DATEDIFF(day,wCurDateTime,Dateadd(HOUR, 8, getutcdate())) - wCreditDay else 0 end AS wDayPassed,  
        wCreditDay,wIOUType, wStatus ,tCount.wRecordCount
	FROM tResult, tCount
	WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	ORDER BY wRowNum;
END
GO
