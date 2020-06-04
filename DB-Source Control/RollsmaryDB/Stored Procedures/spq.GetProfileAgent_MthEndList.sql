SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_MthEndList]
(
/*
 版面:戶口個人化設定管理 List
 select * from magent where wAgentcodeIn = '1000010016'
   exec [spq].[GetProfileAgent_MthEndList]  '', 'Y'
   exec [spq].[GetProfileAgent_MthEndList]  '', 'N'
*/
	@pAgentCodeIn VARCHAR(14),
	@pIncludeSubAgent VARCHAR(1), --Y/N
	@pPageNum		 int = 1,
	@pPageSize		 int = 20
)
AS 
BEGIN
	SET NOCOUNT ON;

	--dbml
	/*
	DECLARE @sResult AS TABLE (
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wAgentCode_Old NVARCHAR(20),
		wRecordCount INT,
		wIsMthEndSet VARCHAR(1),--Y/N  月結條件
		wIsSettleInstantSet VARCHAR(1), --即出條件
		wIsPointSet VARCHAR(1), --積分期限
		wIsBPlaySet  VARCHAR(1), --B佣條件
		wIsPenaltySet VARCHAR(1), --罰息設定
		wIsOthersSet VARCHAR(1) --其他設定記錄
	)

	SELECT * FROM @sResult ; RETURN;
	*/
	
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	CREATE TABLE #sAgentList (
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wAgentCode_Old NVARCHAR(20),
		wRecordCount INT
	)

	--月結條件	即出條件	積分期限	B佣條件	罰息設定


	IF @pIncludeSubAgent = 'Y'
	BEGIN
		;WITH cteAgentList AS (
			SELECT ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wAgentCode_Old,
				ROW_NUMBER() OVER (ORDER BY ma.wAgentCode_Display) AS wRowNum
			FROM dbo.mAgent ma
			WHERE ((@pAgentCodeIn = '' AND  ma.wLineGrp <> 'V')  OR ma.wUpLvlAgentCodeIn = @pAgentCodeIn) AND ma.wType = 'AGENT'
			AND ma.wStatus IN('A','I') AND ma.wAgentLevel > 1 
		),
		tCount AS (
			SELECT COUNT(*) AS wRecordCount FROM cteAgentList
		)
		INSERT INTO #sAgentList ( wAgentCodeIn,
		                          wAgentCode_Display,
		                          wAgentCode_Old,
								  wRecordCount )
		SELECT wAgentCodeIn, wAgentCode_Display, wAgentCode_Old, wRecordCount
		FROM cteAgentList ,tCount		
		ORDER BY wRowNum
		OFFSET (@pPageNum-1) * @pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
	END
	ELSE
	BEGIN
		;WITH cteAgentList AS (
			SELECT ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wAgentCode_Old,
				ROW_NUMBER() OVER (ORDER BY ma.wAgentCode_Display) AS wRowNum
			FROM dbo.mAgent ma
			WHERE ((@pAgentCodeIn = '' AND  ma.wLineGrp <> 'V') OR ma.wAgentCodeIn = @pAgentCodeIn ) AND ma.wType = 'AGENT'
			AND ma.wStatus IN('A','I') AND ma.wAgentLevel > 1  
		),
		tCount AS (
			SELECT COUNT(*) AS wRecordCount FROM cteAgentList
		)
		INSERT INTO #sAgentList ( wAgentCodeIn,
		                          wAgentCode_Display,
		                          wAgentCode_Old,
								  wRecordCount )
		SELECT wAgentCodeIn, wAgentCode_Display, wAgentCode_Old,wRecordCount
		FROM cteAgentList ,tCount		
		ORDER BY wRowNum
		OFFSET (@pPageNum-1) * @pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
	END

	


	;WITH cteResult AS (
		SELECT ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wAgentCode_Old,
			   wRecordCount,
			   ISNULL(wIsMthEndSet,'N') AS wIsMthEndSet,
			   ISNULL(wIsSettleInstantSet,'N') AS wIsSettleInstantSet,
			   ISNULL(wIsPointSet,'N') AS wIsPointSet,
			   ISNULL(wIsBPlaySet,'N') AS wIsBPlaySet,
			   ISNULL(wIsPenaltySet,'N') AS wIsPenaltySet,
			   ISNULL(wIsOthersSet,'N') AS wIsOthersSet
			FROM #sAgentList AS ma 
			LEFT JOIN dbo.eProfileAgent AS  pa ON ma.wAgentCodeIn = pa.wAgentCodeIn
	)
	SELECT r.wAgentCodeIn, r.wAgentCode_Display, r.wAgentCode_Old,
			wRecordCount,
			wIsMthEndSet,
			wIsSettleInstantSet,
			wIsPointSet,
			wIsBPlaySet,
			wIsPenaltySet,
			wIsOthersSet
		FROM cteResult r
		ORDER BY r.wAgentCode_Display;

	
	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList;



END
GO
