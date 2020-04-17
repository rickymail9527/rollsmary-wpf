SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [spq].[GetVLineSyncLog]
(
/*
exec [spq].[GetVLineSyncLog] @pFailOnly=NULL, @pPageSize=100,@pPageNo = 1,@pStatus='',@pFromDate=NULL,@pToDate=NULL
exec [spq].[GetVLineSyncLog] @pFailOnly=NULL, @pPageSize=200,@pPageNo = 1,@pStatus='',@pFromDate='2015-10-25 23:42:34',@pToDate='2015-11-25 23:42:59'
*/
	@pFailOnly			AS nvarchar(10) = 'N',
	@pPageSize			AS int = 100,
	@pPageNo			AS int = 1,
	@pStatus			AS nvarchar(1) = '', -- Empty, O, C
	@pFromDate		    AS datetime2,
	@pToDate            AS datetime2
)
AS
BEGIN
	SET NOCOUNT ON;
	--for dbml
	 --DECLARE  @tbl TABLE(
		-- wRowNum BIGINT, 
		-- RowID BIGINT,
		-- wCurDateTime DATETIME2,
		-- wApiName nvarchar(50),
		-- wQueryStr nvarchar(max),
		-- wPostData nvarchar(max),
		-- wTranType varchar(1),
		-- wSrc varchar(10),
		-- wResponse nvarchar(max),
		-- wFailCnt int,
		-- wReferRID bigint,
		-- wStatus varchar(1),
		-- wUpdDt datetime,
		-- wActionDt datetime,
		-- wType varchar(10)
	 --);
	 --SELECT [RowID], [wCurDateTime],[wApiName],[wQueryStr],[wPostData] ,[wTranType],[wSrc] ,
		-- [wFailCnt],[wReferRID],[wStatus],[wUpdDt] ,[wActionDt] ,[wType], (SELECT COUNT(*) FROM @tbl) AS wRecordCount
	 --FROM @tbl;
		
	DECLARE @dFirstRow	AS NVARCHAR(20),
			@dLastRow	AS NVARCHAR(20);
	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END

	SELECT @dFirstRow = CONVERT(NVARCHAR(20), (@pPageNo -1)*@pPageSize +1),
			@dLastRow = CONVERT(NVARCHAR(20), @pPageNo * @pPageSize);

	CREATE TABLE #tbl (
		wRowNum BIGINT, 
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
	@sUnionSql AS       NVARCHAR(MAX),
	@sSqlCondtion AS	NVARCHAR(200) = '',
	@sSql2Condtion AS	NVARCHAR(200) = '';
	
	SELECT @sDbName = db_name();

	IF @pFailOnly = 'Y' BEGIN
		SET @sSqlCondtion = ' AND [wTranType] = ''O'' AND [wFailCnt] > 0';
		SET @sSql2Condtion =' AND [wTranType] = ''O''';
	END

	IF @pStatus = 'O' 
		BEGIN
			SET @sSqlCondtion = @sSqlCondtion + ' AND [wStatus] = ''O''';
			SET @sSql2Condtion = @sSql2Condtion + ' AND [wStatus] = ''O''';
		END
	ELSE IF @pStatus = 'C' 
		BEGIN		
			SET @sSqlCondtion = @sSqlCondtion + ' AND [wStatus] = ''C''';
			SET @sSql2Condtion = @sSql2Condtion + ' AND [wStatus] = ''C''';
		END
	IF @pFromDate IS NOT NULL 
	   BEGIN
	        SET @sSqlCondtion = @sSqlCondtion + ' AND [wCurDateTime] >= ''' + CONVERT(varchar(23),@pFromDate,121)+ '''';
			SET @sSql2Condtion = @sSql2Condtion + ' AND [wCurDateTime] >= ''' + CONVERT(varchar(23),@pFromDate,121)+ '''';
	   END
	IF @pToDate IS NOT NULL
	   BEGIN
	        SET @sSqlCondtion = @sSqlCondtion + ' AND [wCurDateTime] <= ''' + CONVERT(varchar(23),@pToDate,121)+ '''';
			SET @sSql2Condtion = @sSql2Condtion + ' AND [wCurDateTime] <= ''' + CONVERT(varchar(23),@pToDate,121)+ '''';
	   END

	SET @sSql = 
   			'SELECT 
				[RowID], 
				[wCurDateTime],
				[wApiName] = [wApiName], 
				[wQueryStr] = [wQueryStr], 
				[wPostData] = [wPostData],
				[wTranType] = [wTranType],
				[wSrc] = [wSrc],
				[wStatus] = [wStatus],
				[wType] = [wType],
				[wFailCnt],[wReferRID],[wUpdDt] ,wActionDt = [wUpdDt] 
			FROM  ' + 
				@sDbName + '_Sync.dbo.eApiLog AS al WHERE [wType] =  ''SYNC'' AND wApiName LIKE ''Smart%'' ' + @sSqlCondtion;

	SET @sSql2 = 
   			'SELECT 
				[RowID], 
				[wCurDateTime],
				[wApiName] = [wApiName], 
				[wQueryStr] = [wQueryStr], 
				[wPostData] = [wPostData],
				[wTranType] = [wTranType],
				[wSrc] = [wSrc],
				[wStatus] = [wStatus],
				[wType] = [wType],
				[wFailCnt],[wReferRID],[wUpdDt] ,wActionDt = [wUpdDt] 
			FROM  ' + 
				@sDbName + '_Sync.dbo.eApiLogDoneVLine AS aldvl WHERE [wType] =  ''SYNC'' AND wApiName LIKE ''Smart%'' ' + @sSql2Condtion;

	SET @sUnionSql = 'SELECT TOP ' + CONVERT(NVARCHAR(20), @pPageSize) + ' * ' + 
					 'FROM (SELECT ROW_NUMBER() OVER(ORDER BY unionTbl.wCurDateTime DESC) AS wRowNum, * FROM (' + @sSql + ' UNION ' + @sSql2 + ') AS unionTbl) AS finalTbl ' + 
					 'WHERE finalTbl.wRowNum BETWEEN ' + @dFirstRow + ' AND ' + @dLastRow;
	
	--PRINT @sUnionSql;
	INSERT INTO #tbl([wRowNum], [RowID], [wCurDateTime],[wApiName],[wQueryStr],[wPostData] ,[wTranType],[wSrc],[wStatus], [wType],[wFailCnt],[wReferRID], [wUpdDt] ,[wActionDt])   
		EXECUTE(@sUnionSql);

	SELECT [RowID], [wCurDateTime],[wApiName],[wQueryStr],[wPostData] ,[wTranType],[wSrc] ,[wFailCnt],[wReferRID],[wStatus],[wUpdDt] ,[wActionDt] ,[wType], (SELECT COUNT(*) FROM #tbl) AS wRecordCount
		FROM #tbl;	

	IF OBJECT_ID('tempdb..#tbl') IS NOT NULL
		DROP TABLE #tbl
END
GO
