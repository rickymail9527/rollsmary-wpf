SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetVLineRollingTranDtl]
(
/*
	exec [dbo].[spqGetVLineRollingTranDtl] '1000280322'
	exec [dbo].[spqGetVLineRollingTranDtl] '', '2014-11-04', '2014-11-06'
*/
	@pTranNo 			AS varchar(14),
	@pFromDate			AS DATETIME2(7) = null,
	@pToDate			AS DATETIME2(7) = null,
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
		SELECT  ROW_NUMBER() OVER(ORDER BY v.wAgentCode,v.wRollDateTime) AS wRowNum,v.*
			FROM [dbo].[vwRollTranDtl] AS v
			WHERE v.wLineGrp = 'V' 
				AND (ISNULL(@pTranNo, '') = '' OR v.wTranNo= @pTranNo)
				AND (@pFromDate is null OR v.wRollDateTime >= @pFromDate)
				AND (@pToDate is null OR v.wRollDateTime <= DateAdd(MILLISECOND, -3, DateAdd(day, 1, @pToDate)) )
	),tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT RowID, wAgentCode, wRolling,  wCompNo, wRollDateTime, wTranNo, wShift , wRemark, wIOURefNo,tCount.wRecordCount
		FROM tResult, tCount
		WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum;
END



GO
