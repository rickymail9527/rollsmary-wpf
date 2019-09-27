SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [spa].[SetRollTranDtlSourceRatio_Offline]
	(
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pOfflineRIDMappingXML XML OUTPUT,
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eRollTranDtlSourceRatio', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	    		
		CREATE TABLE #sDataSet_OfflineRIDMapping
		(
			RowID BIGINT,
			wHeadTranDtlRID BIGINT ,
			wTailTranDtlRID BIGINT ,
			wTableName VARCHAR(50),
			wOfflineRID BIGINT,
			wMappingStr VARCHAR(50),
			wOnlineRID BIGINT,
			wIsDeleted CHAR(1)
		);
			    
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eRollTranDtlBPlay
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetRollTranDtlSourceRatio
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wReferRID BIGINT, wSourceTypeCode VARCHAR(15), wRollInput NUMERIC(18,4), wRollRatio NUMERIC(18,4), wRatio NUMERIC(18,4), wUpdBy BIGINT, wUpdDt DATETIME2, wActionType CHAR(1)
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
			-----------------------------------------------------------------------------------------------------------------        
	        
			IF (SELECT COUNT(*) FROM #sDataSet_SetRollTranDtlSourceRatio WHERE wActionType = 'I') > 0 BEGIN

				-- Set RowID by Sequence
				UPDATE #sDataSet_SetRollTranDtlSourceRatio SET RowID = 0 WHERE wActionType = 'I';
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetRollTranDtlSourceRatio 
				WHILE @sRuningIndex <= @sRecCount BEGIN

					IF(SELECT COUNT(*) FROM #sDataSet_SetRollTranDtlSourceRatio WHERE wActionType = 'I' AND wRowNum = @sRuningIndex) > 0
					BEGIN
						EXEC spa.GetRowId_Offline @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
						UPDATE #sDataSet_SetRollTranDtlSourceRatio SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					END
	                
					SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eRollTranDtlBPlay
				INSERT INTO 
					[dbo].[eRollTranDtlSourceRatio](RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eRollTranDtlBPlay','','N','N','N','') to get below string
					RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt
				FROM
					#sDataSet_SetRollTranDtlSourceRatio
				WHERE
					wActionType = 'I'

				INSERT INTO #sDataSet_OfflineRIDMapping
				(
				    RowID,
			        wHeadTranDtlRID ,
					wTailTranDtlRID ,
				    wTableName,
				    wOfflineRID,
				    wMappingStr,
				    wOnlineRID,
				    wIsDeleted
				)
				SELECT	0,
						0,
						0,
						'eRollTranDtlSourceRatio',
						RowID,
						CAST(wSourceTypeCode AS VARCHAR(50)),
						0,
						'Y'
				FROM
					#sDataSet_SetRollTranDtlSourceRatio
				WHERE
					wActionType = 'I';
	        END
	        -----------------------------------------------------------------------------------------------------------------
			
			IF (SELECT COUNT(*) FROM #sDataSet_SetRollTranDtlSourceRatio WHERE wActionType = 'U') > 0  BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
					wReferRID = tmp.wReferRID, wSourceTypeCode = tmp.wSourceTypeCode, wRollInput = tmp.wRollInput, wRollRatio = tmp.wRollRatio, wRatio = tmp.wRatio, wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt
	            FROM
	            	[dbo].[eRollTranDtlSourceRatio] ct 
	            INNER JOIN
	            	#sDataSet_SetRollTranDtlSourceRatio tmp 
				ON ct.RowID = tmp.RowID
				WHERE tmp.wActionType = 'U'
	        END
	        -----------------------------------------------------------------------------------------------------------------
			
			IF (SELECT COUNT(*) FROM #sDataSet_SetRollTranDtlSourceRatio WHERE wActionType = 'D') > 0  BEGIN
	        	DELETE [dbo].[eRollTranDtlSourceRatio] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetRollTranDtlSourceRatio WHERE wActionType = 'D');
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            --SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
			-----------------------------------------------------------------------------------------------------------------

			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet_SetRollTranDtlSourceRatio

			-- Start Offline Tran Dtl Row Mapping Output 20180424
			SET @pOfflineRIDMappingXML =
			(
				SELECT sdsorm.RowID,
						sdsorm.wHeadTranDtlRID,
						sdsorm.wTailTranDtlRID,
						sdsorm.wTableName,
						sdsorm.wOfflineRID,
						sdsorm.wMappingStr,
						sdsorm.wOnlineRID,
						sdsorm.wIsDeleted
				FROM #sDataSet_OfflineRIDMapping sdsorm
				FOR XML RAW('Record'), ROOT('DataSet')
			);
			-- End Offline Tran Dtl Row Mapping Output 20180424

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END
			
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
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle
		IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
			DROP TABLE #sDataSet_OfflineRIDMapping	
	END

GO
