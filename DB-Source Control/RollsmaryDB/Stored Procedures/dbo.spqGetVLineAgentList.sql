SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetVLineAgentList]
(

	@pAgentCode			as nvarchar(20) = '',
	@pShowDtl			as varchar(2),  --Y/N
	@pPageSize			as int = 0,
	@pPageNo			as int = 1
	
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

	SET @pAgentCode = ISNULL(@pAgentCode,'');
	
	WITH tResult AS(
		SELECT  ROW_NUMBER() OVER(ORDER BY a.wAgentCode,a.wCreateDate DESC) AS wRowNum,a.*
			FROM [dbo].[mAgent] AS a
			WHERE a.wLineGrp = 'V' AND (@pAgentCode = '' OR a.wAgentCode= @pAgentCode OR a.wAgentCode_Old = @pAgentCode) 
	),tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT a.RowID, a.wAgentCode, a.wAgentCodeIn, a.wCName, a.wCreateDate, a.wNationality, a.wIDNo, a.wSex, a.wTel, a.wType, tCount.wRecordCount 
		FROM tResult AS a, tCount
		WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum;

END
GO
