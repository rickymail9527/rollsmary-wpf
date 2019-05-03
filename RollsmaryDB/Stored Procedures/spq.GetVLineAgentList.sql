SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetVLineAgentList]
(

	@pAgentCode			as nvarchar(20) = '',
	@pShowDtl			as nvarchar(2),  --Y/N
	@pPageSize			as int = 0,
	@pPageNo			as int = 1
	
)
AS
BEGIN
	SET NOCOUNT ON; 
	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END
 
	SET @pAgentCode = ISNULL(@pAgentCode,'');

	;WITH tResult AS(
		SELECT  ROW_NUMBER() OVER(ORDER BY 
									--a.wAgentCode,
									a.wAgentCode_Old,
									a.wCreateDate DESC) AS wRowNum,a.*
			FROM [dbo].[mAgent] AS a
			WHERE a.wLineGrp = 'V' AND (
			--a.wAgentCode 
			a.wAgentCode_Old= @pAgentCode OR @pAgentCode = '')
	),tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT a.RowID, 		
		--a.wAgentCode_Old
		a.wAgentCode  as wAgentCode, 
		a.wAgentCodeIn, a.wCName, a.wCreateDate, a.wNationality, a.wIDNo, a.wSex, a.wTel, a.wType, tCount.wRecordCount 
		FROM tResult AS a, tCount
		--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum
		OFFSET (@pPageNo -1)*@pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END
GO
