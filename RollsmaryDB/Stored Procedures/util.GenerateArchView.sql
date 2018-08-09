SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[GenerateArchView]
	/*
		DECLARE	@return_value int,
				@pRtnCode int,
				@pErrMessage nvarchar(2000)

		EXEC	@return_value = [util].[GenerateArchView]
				@pDbPath = N'',
				@pViewName_Alter = N'',
				@pTableName_CreateView = N'',
				@pPreview = N'Y',
				@pRtnCode = @pRtnCode OUTPUT,
				@pErrMessage = @pErrMessage OUTPUT

		SELECT	@pRtnCode as N'@pRtnCode',
				@pErrMessage as N'@pErrMessage'

		SELECT	'Return Value' = @return_value
		GO
	*/
	@pDbPath VARCHAR(50) ='',
	@pViewName_Alter VARCHAR(50) ='',		-- if want to alter existing View, input this parameter, eg vwCompWinLossTran
	@pTableName_CreateView VARCHAR(50) ='',		-- if want to create non existing View, input this parameter, eg eAgentActivities
	@pPreview VARCHAR(50) ='Y',
	@pRtnCode INT = 0 OUTPUT,
	@pErrMessage NVARCHAR(2000) = '' OUTPUT
AS
SET NOCOUNT ON
SET XACT_ABORT ON

BEGIN
	BEGIN TRY
		DECLARE @cuAction VARCHAR(1)
		DECLARE @cuTableName sysname
		DECLARE @cuColumnCount INT
		DECLARE @cuColumnsortID INT
		DECLARE @cuColumnID INT
		DECLARE @cuSelectColumn NVARCHAR(500)
		--
		DECLARE @sSql NVARCHAR(MAX) = ''
		DECLARE @sDbPath VARCHAR(50)= (CASE WHEN @pDbPath = '' THEN '[RollsMary].[dbo]' ELSE @pDbPath END)
		DECLARE @sTableViewName VARCHAR(50)

		CREATE TABLE #sGenArchViewList (
			wAction VARCHAR(1),	-- I, U
			wSchemaName sysname,
			wViewName sysname
		)

		CREATE TABLE #sPreviewList (
			wTableName VARCHAR(50),
			wViewName VARCHAR(50),
			wQuery NVARCHAR(MAX)
		)
	
		-----------------------------------------------
		-- Checking
		IF (@pViewName_Alter != '' AND @pTableName_CreateView != '') BEGIN
			SET @pErrMessage = N'@pViewName_Alter And @pTableName_CreateView 不能同時輸入'
			SET @pRtnCode = -1
			RETURN -1
		END
		IF (@pViewName_Alter != '') BEGIN
			IF (SELECT COUNT(*)		
				FROM sys.views v 
				INNER JOIN sys.schemas s ON s.schema_id = v.schema_id 
				INNER JOIN INFORMATION_SCHEMA.VIEWS iv ON v.name = iv.TABLE_NAME AND s.name = iv.TABLE_SCHEMA
				WHERE 
					s.name = 'arch'
					AND iv.Table_Catalog = 'Rollsmary'
					AND iv.TABLE_NAME= @pViewName_Alter) = 0 
			BEGIN
				SET @pErrMessage = @pViewName_Alter + N' 不存在'
				SET @pRtnCode = -1
				RETURN -1
			END
		END
		IF (@pTableName_CreateView != '') BEGIN
			IF (SELECT COUNT(*)		
				FROM sys.views v 
				INNER JOIN sys.schemas s ON s.schema_id = v.schema_id 
				INNER JOIN INFORMATION_SCHEMA.VIEWS iv ON v.name = iv.TABLE_NAME AND s.name = iv.TABLE_SCHEMA
				WHERE 
					s.name = 'arch'
					AND iv.Table_Catalog = 'Rollsmary'
					AND iv.TABLE_NAME= 'vw' + SUBSTRING(@pTableName_CreateView, 2, 100)) > 0 
			BEGIN
				SET @pErrMessage = @pTableName_CreateView + ' (' + 'vw' + SUBSTRING(@pTableName_CreateView, 2, 100) + ')' + N' 已存在'
				SET @pRtnCode = -1
				RETURN -1
			END			
		END

		-- Get Current Arch view List 
		IF (@pTableName_CreateView = '') BEGIN
			INSERT INTO #sGenArchViewList (wAction, wSchemaName, wViewName )
			SELECT 'U', s.name AS wSchemaName, v.name AS wViewName			
			FROM sys.views v 
			INNER JOIN sys.schemas s ON s.schema_id = v.schema_id 
			INNER JOIN INFORMATION_SCHEMA.VIEWS iv ON v.name = iv.TABLE_NAME AND s.name = iv.TABLE_SCHEMA
			WHERE 
				s.name = 'arch'
				AND iv.Table_Catalog = 'Rollsmary'
				AND (@pViewName_Alter = '' OR iv.TABLE_NAME= @pViewName_Alter)
		END
		ELSE BEGIN
			INSERT INTO #sGenArchViewList (wAction, wSchemaName, wViewName )
			SELECT 'I', 'arch' AS wSchemaName, 'vw' + SUBSTRING(@pTableName_CreateView, 2, 100) AS wViewName
		END

		-- Re-gen the View which already existed
		DECLARE QUERYINFO CURSOR FOR
			SELECT 
				vl.wAction,
				t.name AS wTableName,
				ccount.ColumnCount AS wColumnCount,
				ROW_NUMBER() OVER (PARTITION BY t.name ORDER BY c.column_id) AS wColumnSortID,
				c.column_id AS wColumnId,			
				c.name AS wSelectColumn
			FROM sys.tables t
			INNER JOIN sys.columns c ON t.object_id=c.object_id
			INNER JOIN (
				SELECT object_id,COUNT(*) AS ColumnCount
				FROM sys.columns
				GROUP BY object_id
			) ccount ON t.object_id = ccount.object_id
			INNER JOIN #sGenArchViewList vl ON vl.wViewName = 'vw' + SUBSTRING(t.name, 2, 100)	
			ORDER BY t.Name,c.column_id

		OPEN QUERYINFO
		FETCH NEXT FROM QUERYINFO INTO @cuAction, @cuTableName, @cuColumnCount, @cuColumnsortID, @cuColumnID, @cuSelectColumn
		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF @cuColumnID = 1
			BEGIN
				SET @sSql = (CASE WHEN @cuAction = 'I' THEN 'CREATE' ELSE 'ALTER' END) + ' VIEW ' +
							'[arch].[vw' + SUBSTRING(@cuTableName, 2, 100) + ']'  + 
							CHAR(13) + CHAR(10) + 'AS'  + 
							CHAR(13) + CHAR(10) + 'SELECT ' + 
							CHAR(13) + CHAR(10) + CHAR(9) + 'arc.' + @cuSelectColumn + (CASE WHEN @cuColumnsortID != @cuColumnCount THEN ' ,' ELSE '' END)
			END
			ELSE
			BEGIN
				SET @sSql = @sSql + CHAR(13) + CHAR(10) + CHAR(9) + 'arc.' + @cuSelectColumn + (CASE WHEN @cuColumnsortID != @cuColumnCount THEN ' ,' ELSE '' END)
			END  

			IF @cuColumnsortID = @cuColumnCount
			BEGIN
				SET @sSql = @sSql + CHAR(13) + CHAR(10) + 'FROM ' + @sDbPath + '.' + @cuTableName + ' AS arc'
				SET @sSql = @sSql + CHAR(13) + CHAR(10) + 'WHERE 1 = 0;'

				IF (@pPreview = 'Y') BEGIN
					--PRINT @sSql
					INSERT INTO #sPreviewList (wTableName, wViewName, wQuery)
						SELECT @cuTableName, 'vw' + SUBSTRING(@cuTableName, 2, 100), @sSql				
				END 
				ELSE
				BEGIN
					EXEC sys.sp_executesql @sSql
				END
				SET @sSql = ''    
			END 

			FETCH NEXT FROM QUERYINFO INTO @cuAction, @cuTableName, @cuColumnCount, @cuColumnsortID, @cuColumnID, @cuSelectColumn
		END
		CLOSE QUERYINFO
		DEALLOCATE QUERYINFO

		-- Preview List
		IF (@pPreview = 'Y') BEGIN
			SELECT * FROM #sPreviewList

			SELECT 'missing view' AS wMissing, * 
			FROM #sGenArchViewList ga
			LEFT JOIN #sPreviewList p ON ga.wViewName = p.wViewName
			WHERE p.wViewName IS null
		END
    
		SET @pRtnCode = 1
		SET @pErrMessage = ''
		RETURN 0
	END TRY
	BEGIN CATCH
		SET @pErrMessage = ERROR_MESSAGE()
		SET @pRtnCode = -1
		SELECT @pRtnCode, @pErrMessage
		RETURN -1
	END CATCH
	
	------------------------------------------------
	IF OBJECT_ID('tempdb..#sGenArchViewList') IS NOT NULL
		DROP TABLE #sGenArchViewList

	IF OBJECT_ID('tempdb..#sPreviewList') IS NOT NULL
		DROP TABLE #sPreviewList

END




GO
