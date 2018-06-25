SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalSequences] 
--    EXEC [util].[RecalSequences] @pTableName = 'eChipTran,eIOUTran'
(
	@pTableName		NVARCHAR(2000) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sTmp TABLE (
		wName varchar(100),
		wLen int,
		wCompNo int,
		wTableName varchar(100),
		wMaxRowID bigint,
		wCurRowIDStr varchar(14),
		wCurrRowID bigint
	)
    	
	SELECT 
    	IDENTITY(INT) AS ID,
		*, 
        current_value AS NewCurrValue
	INTO 
    	#tmpSequences 
	FROM 
    	sys.sequences s
	LEFT JOIN
    	dbo.fnSplit(@pTableName, ',') tbl ON s.name LIKE 'seq' + tbl.item + '%' AND tbl.item != ''
    WHERE
    	@pTableName = '' OR tbl.item IS NOT NULL

	
	DECLARE @sLoopCount INT = (
			SELECT COUNT(*)
			FROM #tmpSequences
			)
			,@sLoopStart INT = 0,
			@sHasCompNo INT = 1

	DECLARE @sName varchar(100),
			@sOldCurrValue sql_variant,
			@sTableName varchar(100),
			@sCompNo int,
			@sCompNoStr varchar(4),
			@sCurruntValue int,
			@sCompLen int = 0,
			@sDynamicSql		NVARCHAR(1000),
			@sMaxValue	BIGINT

	WHILE(@sLoopStart < @sLoopCount)
	BEGIN
		SELECT @sName = name, @sOldCurrValue = current_value FROM #tmpSequences
		WHERE 
			ID = @sLoopStart + 1

		IF ISNUMERIC(SUBSTRING(@sName,LEN(@sName)-3, 4)) <> 0 BEGIN
			SET @sCompLen = 4
			SET @sCompNoStr = SUBSTRING(@sName, LEN(@sName)-3, 4)
			SET @sCompNo = CONVERT(int, @sCompNoStr)
			SET @sTableName = SUBSTRING(@sName, 4, LEN(@sName)-(@sCompLen+3))
		END
		ELSE IF ISNUMERIC(SUBSTRING(@sName,LEN(@sName)-2, 3)) <> 0 BEGIN
			SET @sCompLen = 3
			SET  @sCompNoStr = SUBSTRING(@sName, LEN(@sName)-2, 3)
			SET @sCompNo = CONVERT(int, @sCompNoStr)
			SET @sTableName = SUBSTRING(@sName, 4, LEN(@sName)-(@sCompLen+3))
		END
		ELSE IF ISNUMERIC(SUBSTRING(@sName,LEN(@sName)-1, 2)) <> 0 BEGIN
			SET @sCompLen = 2
			SET  @sCompNoStr = SUBSTRING(@sName, LEN(@sName)-1, 2)
			SET @sCompNo = CONVERT(int, @sCompNoStr)
			SET @sTableName = SUBSTRING(@sName, 4, LEN(@sName)- (@sCompLen+3))
		END
		ELSE BEGIN
			SET @sCompLen = 0
			SET @sTableName = SUBSTRING(@sName, 4, LEN(@sName)- (@sCompLen+3))
		END

		--IF EXISTS( SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = @sTableName
  --      AND  COLUMN_NAME = 'wCompNo')
		--	SET @sHasCompNo = 1
		--ELSE
		--	SET @sHasCompNo = 0
		
		IF (EXISTS (SELECT * 
                 FROM INFORMATION_SCHEMA.TABLES 
                 WHERE TABLE_SCHEMA = 'dbo' 
                 AND  TABLE_NAME = @sTableName))
		BEGIN
			--IF(@sHasCompNo = 1 AND @sCompLen > 0)
			--	SET @sDynamicSql = CONCAT('SELECT @sMaxValue = Max(RowID) FROM ',@sTableName,' WHERE wCompNo = ',@sCompNo);
			--ELSE
			--	SET @sDynamicSql = CONCAT('SELECT @sMaxValue = Max(RowID) FROM ',@sTableName);

			--DECLARE @sCompLen int = 2
			SET @sDynamicSql = CONCAT('SELECT @sMaxValue = Max(CASE WHEN ',@sCompLen,' = 2 AND LEN(RowID) = 12 THEN RowID ELSE 
						CASE WHEN ',@sCompLen,' = 3 AND LEN(RowID) = 13 THEN RowID ELSE
						CASE WHEN ',@sCompLen,' = 4 AND LEN(RowID) = 14 THEN RowID ELSE 0 END END END) FROM ',@sTableName,' WHERE CONVERT(bigint, SUBSTRING(CONVERT(varchar, RowID), 1, ',@sCompLen,')) = ',@sCompNo);

   			EXEC sp_executesql @sDynamicSql, N'@sMaxValue bigint output', @sMaxValue OUTPUT;

			DECLARE @sMaxValueStr varchar(14), @sCurValueStr varchar(14)

			SET @sMaxValueStr = (CAST(@sMaxValue AS varchar(14)))
			IF(LEN(@sMaxValueStr) >= 12) BEGIN
				SET @sCurValueStr = SUBSTRING(@sMaxValueStr, @sCompLen+1, LEN(@sMaxValueStr)-@sCompLen)
				SET @sCurruntValue = CONVERT(INT, @sCurValueStr)

				UPDATE #tmpSequences 
				SET
					NewCurrValue = @sCurruntValue
				WHERE 
					#tmpSequences.ID = @sLoopStart + 1
				if (@sOldCurrValue <> @sCurruntValue) BEGIN
					SET @sDynamicSql = CONCAT('ALTER SEQUENCE ', @sName, ' RESTART WITH ',@sCurruntValue + 1, ' INCREMENT BY 1 MINVALUE 10000 MAXVALUE 99999999999999')
					EXEC sp_executesql @sDynamicSql;
				END
			--INSERT INTO @sTmp
			--(
			--    wName,
			--    wLen,
			--    wCompNo,
			--    wTableName,
			--	wMaxRowID,
			--	wCurRowIDStr,
			--	wCurrRowID
			--)
			--VALUES
			--(
			--    @sName,
			--	LEN(@sName),
			--	@sCompNo,
			--	SUBSTRING(@sName,4,LEN(@sName)-(@sCompLen+3)),
			--	@sMaxValue,
			--	@sCurValueStr,
			--	@sCurruntValue
			--)
			END --if LEN(@sMaxValueStr) >= 12
		END --if table exist

		SET @sLoopStart = @sLoopStart + 1
	END--while

	SELECT * FROM #tmpSequences ts

	--UPDATE seq
	--SET
	--    seq.current_value = ts.NewCurrValue
	--FROM sys.sequences seq
	--INNER JOIN dbo.#tmpSequences ts ON ts.name = seq.name

	--SELECT * from @sTmp
END

GO
