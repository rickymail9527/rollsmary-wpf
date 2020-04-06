SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	/****160- eCounterBalDtl ****/
	 CREATE PROCEDURE [spa].[SetCounterBalDtl_Offline]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64),
		@pOfflineParamUpdateXML	XML OUTPUT,
		@pOfflineRIDMappingXML	XML OUTPUT, 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eCounterBalDtl', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
			        
	    --DECLARE @sReturnRowID TABLE (
	    --	RowID		BIGINT
	    --)

	    --SELECT * FROM @sReturnRowID
	    --RETURN
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eCounterBalDtl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wTranNo varchar(14),wCurDateTime datetime2(7),
	                    wItemCode varchar(15),wChipCode varchar(10),wAmount numeric(18, 4),wUpdBy bigint,wUpdDt datetime2(7),
	                    wPeriodCodeIn varchar(14),wRemark nvarchar(100),wCurrCode char(3),wFxRate numeric(12, 6)
	    )

		--Offline Tran Dtl Row Mapping
		CREATE TABLE #sDataSet_OfflineRIDMapping (
			RowID BIGINT ,
			wHeadTranDtlRID BIGINT ,
			wTailTranDtlRID BIGINT ,
			wTableName VARCHAR(50) ,
			wOfflineRID BIGINT ,
			wMappingStr VARCHAR(50) ,
			wOnlineRID BIGINT ,
			wIsDeleted CHAR(1)
		);
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			DECLARE @sWrongChipCount INT = 0;


			WITH cteWriteCounterBal AS (
				SELECT ecb.RowID, ecb.wTranNo, ecb.wCompNo, ecb.wCageCodeIn, ecb.wChipCode FROM RollsMary_Offline.dbo.eCounterBal ecb
			), cteReadCounterBal AS (
				SELECT ecb.RowID, ecb.wTranNo, ecb.wCompNo, ecb.wCageCodeIn, ecb.wChipCode FROM RollsMary.dbo.eCounterBal ecb
				LEFT JOIN cteWriteCounterBal wcb ON wcb.RowID = ecb.RowID
				WHERE wcb.RowID IS NULL
			), cteCounterBal AS (
				SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wChipCode FROM cteWriteCounterBal
				UNION ALL
				SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wChipCode FROM cteReadCounterBal
			)
			SELECT @sWrongChipCount = COUNT(*) FROM #sDataSet d
			INNER JOIN cteCounterBal ecb
				ON ecb.wTranNo = d.wTranNo
				AND ecb.wCompNo = d.wCompNo
				AND ecb.wCageCodeIn = d.wCageCodeIn
			WHERE 
				ecb.wChipCode != d.wChipCode

			IF @sWrongChipCount > 0 BEGIN
				RAISERROR (N'籌碼代號不相同', 16, 1);
			END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId_Offline @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eCounterBalDtl
				INSERT INTO 
					[dbo].[eCounterBalDtl](RowID,wCompNo,wCageCodeIn,wTranNo,wCurDateTime,
	                    wItemCode,wChipCode,wAmount,wUpdBy,wUpdDt,
	                    wPeriodCodeIn,wRemark,wCurrCode,wFxRate)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCounterBalDtl','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wTranNo,wCurDateTime,
	                    wItemCode,wChipCode,wAmount,wUpdBy,wUpdDt,
	                    wPeriodCodeIn,wRemark,wCurrCode,wFxRate
				FROM
					#sDataSet

				--Offline Tran Dtl Row Mapping
				INSERT INTO #sDataSet_OfflineRIDMapping
						(	RowID ,
							wHeadTranDtlRID ,
							wTailTranDtlRID ,
							wTableName ,
							wOfflineRID ,
							wMappingStr ,
							wOnlineRID ,
							wIsDeleted
						)
				SELECT TOP 1
							0 , -- RowID - bigint
							0 , -- wHeadTranDtlRID - bigint
							0 , -- wTailTranDtlRID - bigint
							'eCounterBalDtl' , -- wTableName - varchar(50)
							RowID , -- wOfflineRID - bigint
							CAST(RowID AS VARCHAR(50)) , -- wMappingStr - varchar(50)
							0 , -- wOnlineRID - bigint
							'Y'
                FROM #sDataSet;
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCounterBalDtl','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wTranNo = tmp.wTranNo,wCurDateTime = tmp.wCurDateTime,wItemCode = tmp.wItemCode,
	                    wChipCode = tmp.wChipCode,wAmount = tmp.wAmount,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wPeriodCodeIn = tmp.wPeriodCodeIn,
	                    wRemark = tmp.wRemark,wCurrCode = tmp.wCurrCode,wFxRate = tmp.wFxRate
	            FROM
	            	[dbo].[eCounterBalDtl] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	DELETE [dbo].[eCounterBalDtl] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            -- SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END

			-- Start Alfred Offline Output 20180314
			IF @pActionType = 'I'
			BEGIN
			    SET @pOfflineParamUpdateXML = (
					SELECT RowID
					FROM #sDataSet
					FOR XML RAW('Record'), ROOT('DataSet')
				);
			END
			-- End Alfred Offline Output 20180314

			-- Start Offline Tran Dtl Row Mapping Output 20180424
			SET @pOfflineRIDMappingXML = (
				SELECT sdsorm.RowID ,
						sdsorm.wHeadTranDtlRID ,
						sdsorm.wTailTranDtlRID ,
						sdsorm.wTableName ,
						sdsorm.wOfflineRID ,
						sdsorm.wMappingStr ,
						sdsorm.wOnlineRID ,
						sdsorm.wIsDeleted
				FROM #sDataSet_OfflineRIDMapping sdsorm
				FOR XML RAW('Record'), ROOT('DataSet')
			);
			-- End Offline Tran Dtl Row Mapping Output 20180424
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet
	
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
