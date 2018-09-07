SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spq].[GetCustomerLst](
	@pRowId         AS bigint,
	@pAgentCodeIn   AS varchar(14),
	@pCustCName     AS nvarchar(30),
	@pStatus        AS varchar(2),
	@pIDNo			AS varchar(30),
	@pGroup			AS varchar(10),
	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int,
	@pMsg			AS varchar(100) OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @dFirstRow	AS int,
			@dLastRow	AS int,

			--- 組合sql 語句
			@dSort		AS nvarchar(1000),
			@dWhere		AS nvarchar(max),
			@dCount		AS int,
			@dSql		AS nvarchar(max);

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
		SET @pPageSize = 0;

	SELECT @dFirstRow = (@pPageNum - 1) * @pPageSize + 1,
		   @dLastRow = @pPageNum * @pPageSize;

	SET @pRowId = ISNULL(@pRowId, -1);
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pCustCName = ISNULL(@pCustCName, '');
	SET @pStatus = ISNULL(@pStatus, '');
	SET @pIDNo = ISNULL(@pIDNo,'');
	SET @pGroup = ISNULL(@pGroup,'');
	SET @pMsg = 'OK';

	/* 用到sp_executesql，是因為查詢速度考量，速度會大幅提高*/

	--for wcf
	/*
	SELECT COUNT(RowID),RowID, wCompNo, wAgentCode, wAgentCodeIn, wCustCName, wCustEName, wIDNo, wNickName, wFeatureRemark, wAddress, wOccupation, wPost, wSex, wBirthDate, wBirthNationality,
		 wHavephoto, wIDType, wIDNationality, wCName, wStatus, wLikeRemark, wUpdBy, wUpdDt, wLineGrp, wAgentCode_Display, wGroup, wImportRid
		 FROM vwCustomer
	*/

	--- 組合查詢語句 ----- Start
	--- sort 語句
	SET @dSort = ' ROW_NUMBER() OVER (ORDER BY wAgentCode ASC, wCustCName ASC) AS wRowNum ';
	IF @pSort = 'STATUS' SET @dSort = ' ROW_NUMBER() OVER (ORDER BY wStatus ASC) AS wRowNum ';

	--- where 語句
	SET @dWhere = '(wStatus <> ''H'')';
	IF @pRowId > 0 	SET @dWhere += 'AND (RowID = ' + @pRowId +')';
	IF @pAgentCodeIn <> '' SET @dWhere += 'AND (wAgentCodeIn = ''' + @pAgentCodeIn +''')';	
	IF @pGroup <> '' SET @dWhere += 'AND (wGroup = ''' + @pGroup +''')';
	IF @pStatus <> '' SET @dWhere += 'AND (wStatus = ''' + @pStatus +''')';
	IF @pCustCName <> '' SET @dWhere += 'AND (wCustCName LIKE N''%' + @pCustCName +'%'')';
	IF @pIDNo <> '' SET @dWhere += 'AND (wIDNo LIKE ''%' + @pIDNo +'%'')';

	--- 查找 record count
	SET @dSql = 'SELECT @dCount = COUNT(1) FROM [dbo].[vwCustomer] WHERE' + @dWhere;	
	EXEC sp_executesql @dSql, N'@dCount AS INT OUTPUT', @dCount = @dCount OUTPUT;

	--- 返回查詢結果集
	SET @dSql = ' SELECT RowID, wCompNo, wAgentCode, wAgentCodeIn, wCustCName, wCustEName, wIDNo, wNickName, wFeatureRemark, wAddress, wOccupation, wPost, wSex, wBirthDate, wBirthNationality,'
		 +'wHavephoto, wIDType, wIDNationality, wCName, wStatus, wLikeRemark, wUpdBy, wUpdDt, wLineGrp, wAgentCode_Display, wGroup, wImportRid, '+ CAST(@dCount AS varchar(20)) +' AS wRecordCount'
		 +' FROM (SELECT ' + @dSort +', * FROM [dbo].[vwCustomer] WHERE' + @dWhere + ') AS tResult '
		 +' WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN @dCount ELSE @dLastRow END) ORDER BY wRowNum';
	EXEC sp_executesql @dSql, N'@dFirstRow AS INT, @dLastRow AS INT, @dCount AS INT', @dFirstRow = @dFirstRow, @dLastRow = @dLastRow, @dCount = @dCount;

END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH
GO
