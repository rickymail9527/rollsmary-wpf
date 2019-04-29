SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [test].[spqGetVLineSyncLog]
(
	--exec test.spqGetVLineSyncLog 'N' , 5, 10
	@pFailOnly			AS nvarchar(10) = 'N',
	@pPageSize			AS int = 100,
	@pPageNo			AS int = 1
	
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dFirstRow	AS int,
			@dLastRow	AS int;
	
	IF (@pPageSize <= 0) BEGIN 
		SET @pPageSize = 1
	END

	IF(@pPageSize > 500) BEGIN
		SET @pPageSize = 500
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END

	SELECT @dFirstRow = (@pPageNo -1)*@pPageSize +1,
			@dLastRow = @pPageNo * @pPageSize;
	CREATE TABLE #tbl (
		RowID BIGINT,
		wCurDateTime DATETIME2,
		wApiName nvarchar(50),
		wQueryStr nvarchar(max),
		wPostData nvarchar(max),
		wTranType varchar(1),
		wSrc varchar(10),
		wResponse nvarchar(max),
		wFailCnt int,
		wReferRID bigint,
		wStatus varchar(1),
		wUpdDt datetime,
		wActionDt datetime,
		wType varchar(10)
	);
    
	DECLARE
	@sDbName AS 		NVARCHAR(100),
    @sSql AS			NVARCHAR(MAX),
    @sSql2 AS           NVARCHAR(MAX),
	@sSql3 AS           NVARCHAR(MAX);
    
	SELECT @sDbName = db_name();
	
	DECLARE @sRowID AS BIGINT;

	SET @sSql = 
   		'SELECT [RowID], [wCurDateTime],[wApiName],[wQueryStr],[wPostData] ,[wTranType],[wSrc] ,[wFailCnt],[wReferRID],[wStatus],[wUpdDt] ,[wActionDt] ,[wType] FROM  ' +
			 @sDbName + '_Sync.dbo.eApiLog WHERE [wType] =  ''SYNC'' AND wApiName LIKE ''Smart%''';
	SET @sSql2 = 
   		'SELECT [RowID], [wCurDateTime],[wApiName],[wQueryStr],[wPostData] ,[wTranType],[wSrc] ,[wFailCnt],[wReferRID],[wStatus],[wUpdDt] ,[wUpdDt] ,[wType] FROM  ' + 
			@sDbName + '_Sync.dbo.eApiLogDoneVLine WHERE [wType] =  ''SYNC'' AND wApiName LIKE ''Smart%''';

	IF @pFailOnly = 'Y' BEGIN
		SET @sSql = @sSql + ' AND [wTranType] = ''O'' AND [wFailCnt] > 0';
		SET @sSql2 = @sSql2 +' AND [wTranType] = ''O''';
	END

	SET @sSql3 = ';WITH cteAPILog AS (' 
				 + @sSql + ' 
				  UNION '  
				 + @sSql2 + '),
				cteAPILogGroup AS (
					SELECT ROW_NUMBER() OVER(ORDER BY [RowID])  AS [wRowID] ,[RowID], [wCurDateTime],[wApiName],
							[wQueryStr],[wPostData] ,[wTranType],[wSrc] ,[wFailCnt],[wReferRID],[wStatus],[wUpdDt] ,[wActionDt] ,[wType] 
				FROM cteAPILog)

				SELECT [RowID], [wCurDateTime],[wApiName],
						[wQueryStr],[wPostData] ,[wTranType],[wSrc] ,[wFailCnt],[wReferRID],[wStatus],[wUpdDt] ,[wActionDt] ,[wType] FROM cteAPILogGroup 
				WHERE [wRowID] BETWEEN ' + CAST(@dFirstRow AS NVARCHAR(4)) +  ' AND ' + CAST(@dLastRow AS NVARCHAR(4))
	
	
	INSERT INTO #tbl([RowID], [wCurDateTime],[wApiName],[wQueryStr],[wPostData] ,[wTranType],[wSrc] ,[wFailCnt],[wReferRID],[wStatus],[wUpdDt] ,[wActionDt] ,[wType])   
	EXECUTE(@sSql3);


	--INSERT INTO #tbl([RowID], [wCurDateTime],[wApiName],[wQueryStr],[wPostData] ,[wTranType],[wSrc] ,[wFailCnt],[wReferRID],[wStatus],[wUpdDt] ,[wActionDt] ,[wType])   
	--	EXECUTE(@sSql)

	--INSERT INTO #tbl([RowID], [wCurDateTime],[wApiName],[wQueryStr],[wPostData] ,[wTranType],[wSrc] ,[wFailCnt],[wReferRID],[wStatus],[wUpdDt] ,[wActionDt] ,[wType])   
	--	EXECUTE(@sSql2);

	--;WITH tResult AS(
	--	SELECT  ROW_NUMBER() OVER(ORDER BY v.RowID) AS wRowNum, v.*
	--		FROM #tbl AS v
		 
	--),tCount AS(
	--	SELECT COUNT(*) AS wRecordCount FROM tResult
	--)
	;WITH tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM #tbl
	)
    
	SELECT [RowID], [wCurDateTime],[wApiName],[wQueryStr],[wPostData] ,[wTranType],[wSrc] ,[wFailCnt],[wReferRID],[wStatus],[wUpdDt] ,[wActionDt] ,[wType],tCount.wRecordCount
	FROM #tbl, tCount
	--	WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	--	ORDER BY wRowNum;

	IF OBJECT_ID('tempdb..#tbl') IS NOT NULL
		DROP TABLE #tbl
END




GO
