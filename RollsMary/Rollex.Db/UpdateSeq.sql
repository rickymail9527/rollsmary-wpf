--Update seq to max rowID for compno = 10

DECLARE   @sCompNo			INT = 10;

DECLARE	  @sRecCount	    INT = 0,
	      @sRuningIndex	    INT = 1,
		  @sTableName       VARCHAR(100),
		  @sSql			    NVARCHAR(1000),
		  @sSeqName		    VARCHAR(100),
		  @sRowID		    BIGINT;

DECLARE @tTable as table(
	wRowNum int,
	wTableName varchar(100)
);


INSERT INTO @tTable(wRowNum,wTableName)

SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY TABLE_NAME),TABLE_NAME FROM information_schema.tables WHERE TABLE_TYPE = 'BASE TABLE' AND (TABLE_NAME LIKE 'e%' OR TABLE_NAME LIKE 'm%')

SELECT @sRecCount = COUNT(*) FROM @tTable;

WHILE (@sRuningIndex <= @sRecCount)
BEGIN
  SELECT @sTableName = wTableName FROM @tTable WHERE wRowNum = @sRuningIndex;
  SET  @sRuningIndex = @sRuningIndex +1;
  SET @sRowID = 0;
  SET @sSeqName = CONCAT('[dbo].[seq', @sTableName, @sCompNo, ']');
  
   BEGIN TRY
	  SET @sSql = 'SELECT @sRowID = MAX(RowID) FROM '+@sTableName;

	   EXEC sp_executesql @sSql, N'@sRowID AS BIGINT OUTPUT', @sRowID = @sRowID OUTPUT;
	END TRY
    BEGIN CATCH
		 CONTINUE;
	END CATCH
	 IF   @sRowID > 1000010001
	 BEGIN
		  EXEC spa.GetRowID @sCompNo,@sTableName,NULL

		  IF @sRowID > 99999999999999 BEGIN
			SET @sSql = CONCAT('ALTER SEQUENCE ',@sSeqName, ' RESTART WITH ',@sRowID, ' INCREMENT BY 1 MINVALUE 10000 MAXVALUE 9999999999999999');
		  END
		  ELSE BEGIN
			SET @sSql = CONCAT('ALTER SEQUENCE ',@sSeqName, ' RESTART WITH ',@sRowID, ' INCREMENT BY 1 MINVALUE 10000 MAXVALUE 99999999999999');
		  END
		 SELECT @sRowID;
		  EXEC sp_executesql @sSql;
	END

END

--SELECT * FROM @tTable;