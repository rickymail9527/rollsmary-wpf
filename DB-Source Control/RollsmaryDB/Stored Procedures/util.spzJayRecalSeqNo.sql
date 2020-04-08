SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [util].[spzJayRecalSeqNo]
(
	/*
		exec util.spzJayRecalSeqNo 'Y', 'N', ''
		exec util.spzJayRecalSeqNo 'Y', 'N', 'eRollTran'
	*/
	@pGoUpdate		VARCHAR(1) = 'N',
    @pInsertMissing	VARCHAR(1) = 'N',
	@pTableCode	VARCHAR(50) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	-- All Table Supposed to have RowID SeqNo
    -- syscolumns.status != 128 means not identity column
	SELECT 
		c.wCompNo, sysobjects.name AS wTable, RowID = CAST(c.wCompNo AS BIGINT) * 100000000 + 10000  
	INTO
		#sSeqNo
	from sysobjects  
		Left JOIN syscolumns ON sysobjects.id = syscolumns.id
		Left JOIN systypes ON syscolumns.xtype=systypes.xtype
		cross join mCompany	c
	WHERE sysobjects.xtype='U' AND syscolumns.name = 'rowid' and syscolumns.colstat=0 and syscolumns.status != 128
			And (@pTableCode ='' Or sysobjects.name=@pTableCode)

	-- Loop the table to get lastest Rowid for each company.
    -- As the startup has trouble, compno get from the rowid first 2 digit
	DECLARE @sTable NVARCHAR(100)
	DECLARE @sSql NVARCHAR(MAX)
	DECLARE curTran CURSOR FOR 
		SELECT sysobjects.name  
		from sysobjects  
			Left JOIN syscolumns ON sysobjects.id = syscolumns.id
			Left JOIN systypes ON syscolumns.xtype=systypes.xtype
		WHERE sysobjects.xtype='U' AND syscolumns.name = 'rowid' and syscolumns.colstat=0 and syscolumns.status != 128
				And (@pTableCode ='' Or sysobjects.name=@pTableCode)
	OPEN curTran 
	FETCH NEXT FROM curTran INTO @sTable
	WHILE @@FETCH_STATUS = 0 BEGIN
		SET @sSql =  '
		UPDATE
			tmp
		SET
			tmp.RowID = cal.RowID
		FROM
			#sSeqNo tmp
		INNER JOIN
			(Select LEFT(RowID, 2) AS wCompNo, MAX(CASE WHEN LEN(RowID) = 10 THEN RowID ELSE 0 END) RowID 
		FROM ' + @sTable + ' GROUP BY LEFT(RowID, 2)) AS cal ON tmp.wTable = ''' + @sTable + ''' AND tmp.wCompNo = cal.wCompNo
		'
		
		BEGIN TRY
			exec sp_sqlexec @sSql
		END TRY
		BEGIN CATCH
	--
		END CATCH
	   
		FETCH NEXT FROM curTran INTO @sTable
	END
	CLOSE curTran
	DEALLOCATE curTran
	
    --select * from #sSeqNo;goto spExit
	-- Result, Row should be updated
	-- Show mSeqNo
	SELECT
    	s.wCompNo, s.wTableCode, s.wSeqNo, tmp.RowID AS wCalSeqNo, 
        wWarn = CASE WHEN tmp.RowID > ISNULL(s.wSeqNo, 0) THEN 'Y' ELSE 'N' END
	FROM
    	#sSeqNo tmp
	LEFT JOIN
		mSeqNo s ON s.wTableCode = tmp.wTable AND s.wCompNo = tmp.wCompNo
	WHERE
		tmp.wTable Not In ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio')		 
		AND s.wTableCode Not In ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio')
		AND s.wSeqNo != tmp.RowID OR (@pInsertMissing = 'Y' And s.wCompNo IS NULL)
		AND (@pTableCode='' Or s.wTableCode=@pTableCode)
	UNION ALL
	-- Show mSeqNoRollTran
	SELECT
    	s.wCompNo, s.wTableCode, s.wSeqNo, tmp.RowID AS wCalSeqNo, 
        wWarn = CASE WHEN tmp.RowID > ISNULL(s.wSeqNo, 0) THEN 'Y' ELSE 'N' END
	FROM
    	#sSeqNo tmp
	LEFT JOIN
		mSeqNoRollTran s ON s.wTableCode = tmp.wTable AND s.wCompNo = tmp.wCompNo 
	WHERE
		tmp.wTable In ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio')
		AND s.wTableCode In ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio')
		AND s.wSeqNo != tmp.RowID OR (@pInsertMissing = 'Y' And s.wCompNo IS NULL)
		AND (@pTableCode='' Or s.wTableCode=@pTableCode)
    
    -- Update
   	SET NOCOUNT OFF;
	IF @pGoUpdate = 'Y' BEGIN
		-- Update mSeqNo
		UPDATE
			s
		SET
			s.wSeqNo = tmp.RowID
		FROM
			mSeqNo s 
		INNER JOIN
			#sSeqNo tmp ON s.wTableCode = tmp.wTable AND s.wCompNo = tmp.wCompNo
		WHERE
			s.wTableCode Not In ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio')
			AND tmp.wTable Not In ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio')
			AND s.wSeqNo != tmp.RowID

		-- Update mSeqNoRollTran
		UPDATE
			s
		SET
			s.wSeqNo = tmp.RowID
		FROM
			mSeqNoRollTran s 
		INNER JOIN
			#sSeqNo tmp ON s.wTableCode = tmp.wTable AND s.wCompNo = tmp.wCompNo
		WHERE
			s.wTableCode In ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio')
			AND tmp.wTable In ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio')
			AND s.wSeqNo != tmp.RowID
    END
    
	IF @pInsertMissing = 'Y' BEGIN
		-- Insert mSeqNo
        INSERT INTO
        	mSeqNo (wCompNo, wTableCode, wSeqNo)
		SELECT
    		tmp.wCompNo, tmp.wTable, tmp.RowID
		FROM
    		#sSeqNo tmp
		LEFT JOIN
			mSeqNo s ON s.wTableCode = tmp.wTable AND s.wCompNo = tmp.wCompNo
		WHERE
			tmp.wTable Not In ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio')
			AND s.wTableCode Not In ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio')
			AND s.wCompNo IS NULL
			AND (@pTableCode='' Or s.wTableCode=@pTableCode)
		
		-- Insert mSeqNoRollTran
		INSERT INTO
        	mSeqNoRollTran (wCompNo, wTableCode, wSeqNo)
		SELECT
    		tmp.wCompNo, tmp.wTable, tmp.RowID
		FROM
    		#sSeqNo tmp
		LEFT JOIN
			mSeqNoRollTran s ON s.wTableCode = tmp.wTable AND s.wCompNo = tmp.wCompNo
		WHERE
			tmp.wTable In ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio')
			AND s.wTableCode In ('eRollTran', 'eRollTranDtl', 'eRollTranDtlRatio')
			And s.wCompNo IS NULL
			AND (@pTableCode='' Or s.wTableCode=@pTableCode)
	END
spExit:
	DROP TABLE #sSeqNo
END



GO
