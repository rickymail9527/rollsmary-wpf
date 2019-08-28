SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[ReSyncTran](
	@pFromDt   DATETIME2,
	@pToDt     DATETIME2,
	@pACSId    NVARCHAR(MAX),
	@pTranType VARCHAR(10) = 'ALL',
	@pErrCode  INT = 0 OUTPUT,
	@pErrMsg   NVARCHAR(200) OUTPUT
)
AS
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	SET NOCOUNT ON;
	DECLARE
		@sBeginTranCount		INT = 0,
		@pMainCompNo            INT = 0,
		@sTableName             VARCHAR(100),
		@sRowID                 BIGINT,
		@sXML XML;

    DECLARE @sTable TABLE(
	    RowID   BIGINT,
		wCompNo INT,
		wTableName VARCHAR(100)
	)

	DECLARE @sRowIDTable TABLE(
	    RowID   NVARCHAR(4000)
	)

	SET @sBeginTranCount = @@trancount;
	IF(ISNULL(@pTranType,'') = '') 
		SET @pTranType = 'ALL';
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFromDt, '1900-01-01'))

		DECLARE @sTableForArch VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTableForArch = 'eRollTran';
		SET @sDateTime = ISNULL(@pFromDt, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

		IF(ISNULL(@pACSId,'') = '') BEGIN--RowID為空的話
		   IF(@pTranType = 'ALL') BEGIN
		      --eIOUTran
		      INSERT INTO @sTable 
			  SELECT RowID,wCompNo,'eIOUTran' FROM eIOUTran
			  WHERE ((@pFromDt IS NULL OR wCurDateTime >= @pFromDt) AND (@pToDt IS NULL OR wCurDateTime <= @pToDt ))

			  --eChipTran
			  INSERT INTO @sTable 
			  SELECT RowID,wCompNo,'eChipTran' FROM eChipTran
			  WHERE ((@pFromDt IS NULL OR wCurDateTime >= @pFromDt) AND (@pToDt IS NULL OR wCurDateTime <= @pToDt ))

			  --eRollTranDtl
			  ;WITH cteAllRollTranDtl AS (
				SELECT ertd.RowID, ertd.wCompNo, ertd.wRollDateTime FROM dbo.eRollTranDtl AS ertd
				UNION ALL
				SELECT vrtd.RowID, vrtd.wCompNo, vrtd.wRollDateTime FROM arch.vwRollTranDtl AS vrtd WHERE @sUseArchRollTran = 'Y' OR @pFromDt IS NULL
			   )
			  INSERT INTO @sTable
			  SELECT RowID,wCompNo,'eRollTranDtl' FROM cteAllRollTranDtl rtd
			  WHERE ((@pFromDt IS NULL OR wRollDateTime >= @pFromDt) AND (@pToDt IS NULL OR wRollDateTime <= @pToDt ))

			  --eExpTran
			  INSERT INTO @sTable 
			  SELECT RowID,wCompNo,'eExpTran' FROM eExpTran
			  WHERE ((@pFromDt IS NULL OR wCurDateTime >= @pFromDt) AND (@pToDt IS NULL OR wCurDateTime <= @pToDt ))
		   END
		   ELSE BEGIN
		      IF(@pTranType = 'IOU') BEGIN
			      INSERT INTO @sTable
				  SELECT RowID,wCompNo,'eIOUTran' FROM eIOUTran 
				  WHERE ((@pFromDt IS NULL OR wCurDateTime >= @pFromDt) AND (@pToDt IS NULL OR wCurDateTime <= @pToDt ))
			  END
			  ELSE IF(@pTranType = 'CHIP') BEGIN
			      INSERT INTO @sTable 
				  SELECT RowID,wCompNo,'eChipTran' FROM eChipTran
				  WHERE ((@pFromDt IS NULL OR wCurDateTime >= @pFromDt) AND (@pToDt IS NULL OR wCurDateTime <= @pToDt ))
			  END
			  ELSE IF(@pTranType = 'ROLL') BEGIN

				;WITH cteAllRollTranDtl AS (
				    SELECT ertd.RowID, ertd.wCompNo, ertd.wRollDateTime FROM dbo.eRollTranDtl AS ertd
				    UNION ALL
				    SELECT vrtd.RowID, vrtd.wCompNo, vrtd.wRollDateTime FROM arch.vwRollTranDtl AS vrtd WHERE @sUseArchRollTran = 'Y' OR @pFromDt IS NULL
				  )
			      INSERT INTO @sTable 
				  SELECT RowID,wCompNo,'eRollTranDtl' FROM cteAllRollTranDtl rtd
				  WHERE ((@pFromDt IS NULL OR wRollDateTime >= @pFromDt) AND (@pToDt IS NULL OR wRollDateTime <= @pToDt ))
			  END
			  ELSE IF(@pTranType = 'EXP') BEGIN
			      INSERT INTO @sTable 
				  SELECT RowID,wCompNo,'eExpTran' FROM eExpTran
				  WHERE ((@pFromDt IS NULL OR wCurDateTime >= @pFromDt) AND (@pToDt IS NULL OR wCurDateTime <= @pToDt ))
			  END
		   END
		END
		ELSE BEGIN
		    INSERT INTO @sRowIDTable
			SELECT item FROM dbo.fnSplit(@pACSId,',')
		    IF(@pTranType = 'ALL') BEGIN
			   --eIOUTran
			   INSERT INTO @sTable 
			   SELECT e.RowID,e.wCompNo,'eIOUTran' FROM eIOUTran e INNER JOIN @sRowIDTable r
			   ON e.RowID = r.RowID 

			   --eChipTran
			   INSERT INTO @sTable 
			   SELECT e.RowID,e.wCompNo,'eChipTran' FROM eChipTran e INNER JOIN @sRowIDTable r
			   ON e.RowID = r.RowID 

			   --eRollTranDtl
			   ;WITH cteAllRollTranDtl AS (
				    SELECT ertd.RowID, ertd.wCompNo FROM dbo.eRollTranDtl AS ertd
				    UNION ALL
				    SELECT vrtd.RowID, vrtd.wCompNo FROM arch.vwRollTranDtl AS vrtd
				  )
			   INSERT INTO @sTable 
			   SELECT e.RowID,e.wCompNo,'eRollTranDtl' FROM cteAllRollTranDtl e INNER JOIN @sRowIDTable r
			   ON e.RowID = r.RowID 

			   --eExpTran
			   INSERT INTO @sTable 
			   SELECT e.RowID,e.wCompNo,'eExpTran' FROM eExpTran e INNER JOIN @sRowIDTable r
			   ON e.RowID = r.RowID 
			END
			ELSE BEGIN
			   IF(@pTranType = 'IOU') BEGIN
			      INSERT INTO @sTable 
				  SELECT e.RowID,e.wCompNo,'eIOUTran' FROM eIOUTran e INNER JOIN @sRowIDTable r
				  ON e.RowID = r.RowID 
			   END
			   ELSE IF(@pTranType = 'CHIP') BEGIN
			      INSERT INTO @sTable 
				  SELECT e.RowID,e.wCompNo,'eChipTran' FROM eChipTran e INNER JOIN @sRowIDTable r
				  ON e.RowID = r.RowID 
			   END
			   ELSE IF(@pTranType = 'ROLL') BEGIN

				;WITH cteAllRollTranDtl AS (
				    SELECT ertd.RowID, ertd.wCompNo FROM dbo.eRollTranDtl AS ertd
				    UNION ALL
				    SELECT vrtd.RowID, vrtd.wCompNo FROM arch.vwRollTranDtl AS vrtd
				  )
			      INSERT INTO @sTable 
				  SELECT e.RowID,e.wCompNo,'eRollTranDtl' FROM cteAllRollTranDtl e INNER JOIN @sRowIDTable r
				  ON e.RowID = r.RowID 
			   END
			   ELSE IF(@pTranType = 'EXP') BEGIN
			      INSERT INTO @sTable 
				  SELECT e.RowID,e.wCompNo,'eExpTran' FROM eExpTran e INNER JOIN @sRowIDTable r
				  ON e.RowID = r.RowID 
			   END
			END
			  
		END

		DECLARE in_cursor CURSOR FOR
		SELECT RowID,wCompNo,wTableName FROM @sTable
		OPEN in_cursor;
		FETCH NEXT FROM in_cursor INTO @sRowID, @pMainCompNo, @sTableName
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SELECT @sXML=
				(SELECT @pMainCompNo		AS pCompMainNo,
						@sTableName		AS pTableName,
						@sRowID		AS pRowId,
						'I'	AS pActionType,
						'V'  AS pAgentLineGrp,
						'DEFAULT'		AS pSyncType,
						0				AS pIsPostNow
				FOR XML RAW('Record'), ROOT('DataSet'))

			EXEC [spa].[SetQueProcs] 'SYOTHGRP', @sXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
			FETCH NEXT FROM in_cursor INTO @sRowID, @pMainCompNo, @sTableName
		END;
		CLOSE in_cursor;
		DEALLOCATE in_cursor;

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
        
        RETURN (SELECT COUNT(*) FROM @sTable)
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)

		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(varchar,ERROR_LINE()));

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    -- Write Log
	  	--EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
RETURN 0


GO
