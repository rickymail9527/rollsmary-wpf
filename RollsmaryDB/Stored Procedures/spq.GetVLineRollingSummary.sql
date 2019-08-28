SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVLineRollingSummary]
(

	--exec spq.GetVLineRollingSummary 'VE66', ''
	--exec GetVLineRollingSummary 'VE66', '201405'
	--exec GetVLineRollingSummary '', '201405'

	@pAgentCode			AS nvarchar(20) = '',
	@pYearMonth			AS varchar(6),  --201406
	@pPageSize			AS int = 0,
	@pPageNo			AS int = 1
	
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dFDate AS Datetime,
			@dTDate AS Datetime,
			@dData	AS Datetime;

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

	--IF ISNULL(@pYearMonth,'') = '' OR LEN(@pYearMonth) <> 6 BEGIN
	--	SET @dFDate = NULL;
	--	SET @dTDate = NULL;
	--END ELSE BEGIN
	--	SET @dData = CONVERT(DATETIME,@pYearMonth+'01');
	--		--FirstDayOfMonth & LastDayOfMonth
	--	SET @dFDate =  DATEADD(mm , DATEDIFF (mm, 0, @dData ), 0) ;
	--	SET @dTDate =  DATEADD(mm , DATEDIFF (mm, 0, @dData )+1, -1 );
	--END

	DECLARE @dYear AS varchar(4),
			@dMonth AS varchar(2);

	SET @dYear = SUBSTRING(@pYearMonth,1,4);
	SET @dMonth = SUBSTRING(@pYearMonth,5,2);

	SET @pAgentCode = ISNULL(@pAgentCode,'');

	/*Code For ready to write*/
	--WITH tResult AS(
	--	SELECT ROW_NUMBER() OVER(ORDER BY wDate,wCompNo) AS wRowNum,* 
	--		FROM [dbo].[vwRollTran] 
	--		WHERE wLineGrp = 'V' AND (wAgentCode = @pAgentCode OR @pAgentCode = '') AND (@dFDate IS NULL OR wDate BETWEEN @dFDate AND @dTDate)
	--  ),tCount AS(
	--	SELECT COUNT(*) AS wRecordCount FROM tResult
	--)
	--SELECT wCompNo, wRolling ,tCount.wRecordCount
	--	FROM tResult AS a, tCount
	--	WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	--	ORDER BY wRowNum;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMonth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamMembers VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMonth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wRolling, wPeriodCodeIn, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wRolling, wPeriodCodeIn, wShowType from dbo.eRollTran WITH (nolock)
	)
	SELECT rt.wCompNo, rt.wCageCodeIn
		,SUM(rt.wRolling) AS wRolling
	FROM (
		SELECT wAgentCodeIn
			,wCompNo
			,wCageCodeIn
		FROM mAgent
		WHERE 
			--(@pAgentCode = '' OR wAgentCode = @pAgentCode)
			(@pAgentCode = '' OR wAgentCode_Old = @pAgentCode)
			--AND wType = 'AGENT'
			--AND wStatus = 'A'
			AND wLineGrp = 'V'
		) AS ag
	LEFT JOIN cteAllRollTran AS rt
		ON ag.wAgentCodeIn = rt.wAgentCodeIn
	INNER JOIN mSettlePeriod AS sp
		ON rt.wPeriodCodeIn = sp.wPeriodCodeIn
		AND rt.wCompNo = sp.wCompNo AND rt.wCageCodeIn = sp.wCageCodeIn
	WHERE ((@dYear = '') OR (sp.wYear = @dYear AND sp.wMonth = @dMonth))
	AND ISNULL(rt.wShowType,'') in ('','BX','E')
	GROUP BY rt.wCompNo, rt.wCageCodeIn


END
GO
