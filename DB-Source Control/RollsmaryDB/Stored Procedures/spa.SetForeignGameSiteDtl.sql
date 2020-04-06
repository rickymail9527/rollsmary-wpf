SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****36- mForeignGameSiteDtl ****/
	 CREATE PROCEDURE [spa].[SetForeignGameSiteDtl]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'mForeignGameSiteDtl', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		  
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mForeignGameSiteDtl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wForeignGameSiteRID varchar(30),wType varchar(15),wValueFrom numeric(18, 4),wValueTo numeric(18, 4),
	                    wCommRate_Cash numeric(18, 4),wDrinkRate_Cash numeric(18, 4),wCommRate_IOU numeric(18, 4),wDrinkRate_IOU numeric(18, 4),wExtraCommRate numeric(18, 4),
	                    wExtraCond_RollTimesCheckIn numeric(18, 4),wTotalLossFrom numeric(18, 4),wTotalLossTo numeric(18, 4),wDiscountRebateRate numeric(18, 4),wExtraDiscountRebateRate numeric(18, 4),
	                    wExtraCond_CreditDay int,wExtraCond_TotalLossFrom numeric(18, 4),wExtraCond_TotalLossTo numeric(18, 4),wRemark nvarchar(500),wCreateDateTime datetime2(7),
	                    wTerminatedDateTime datetime2(7),wUpdBy bigint,wUpdDt datetime2(7),wStatus char(1),wCapitalFxRate numeric(12, 6),
	                    wCapitalFxRateDiv numeric(12, 6)
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					-- MAIN Logic here, example here is inserting dataset to mForeignGameSiteDtl
					INSERT INTO 
						[dbo].[mForeignGameSiteDtl](wForeignGameSiteRID,wType,wValueFrom,wValueTo,
							wCommRate_Cash,wDrinkRate_Cash,wCommRate_IOU,wDrinkRate_IOU,wExtraCommRate,
							wExtraCond_RollTimesCheckIn,wTotalLossFrom,wTotalLossTo,wDiscountRebateRate,wExtraDiscountRebateRate,
							wExtraCond_CreditDay,wExtraCond_TotalLossFrom,wExtraCond_TotalLossTo,wRemark,wCreateDateTime,
							wTerminatedDateTime,wUpdBy,wUpdDt,wStatus,wCapitalFxRate,
							wCapitalFxRateDiv)
					SELECT
	            		-- Can use dbo.fnGetAllFieldNameInTable('mForeignGameSiteDtl','','N','N','N','') to get below string
						wForeignGameSiteRID,wType,wValueFrom,wValueTo,
							wCommRate_Cash,wDrinkRate_Cash,wCommRate_IOU,wDrinkRate_IOU,wExtraCommRate,
							wExtraCond_RollTimesCheckIn,wTotalLossFrom,wTotalLossTo,wDiscountRebateRate,wExtraDiscountRebateRate,
							wExtraCond_CreditDay,wExtraCond_TotalLossFrom,wExtraCond_TotalLossTo,wRemark,wCreateDateTime,
							wTerminatedDateTime,wUpdBy,wUpdDt,wStatus,wCapitalFxRate,
							wCapitalFxRateDiv
					FROM
						#sDataSet WHERE wRowNum = @sRuningIndex

					UPDATE #sDataSet SET RowID = @@IDENTITY WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mForeignGameSiteDtl','','N','N','Y','tmp') to get below string
						wForeignGameSiteRID = tmp.wForeignGameSiteRID,wType = tmp.wType,wValueFrom = tmp.wValueFrom,wValueTo = tmp.wValueTo,wCommRate_Cash = tmp.wCommRate_Cash,
	                    wDrinkRate_Cash = tmp.wDrinkRate_Cash,wCommRate_IOU = tmp.wCommRate_IOU,wDrinkRate_IOU = tmp.wDrinkRate_IOU,wExtraCommRate = tmp.wExtraCommRate,wExtraCond_RollTimesCheckIn = tmp.wExtraCond_RollTimesCheckIn,
	                    wTotalLossFrom = tmp.wTotalLossFrom,wTotalLossTo = tmp.wTotalLossTo,wDiscountRebateRate = tmp.wDiscountRebateRate,wExtraDiscountRebateRate = tmp.wExtraDiscountRebateRate,wExtraCond_CreditDay = tmp.wExtraCond_CreditDay,
	                    wExtraCond_TotalLossFrom = tmp.wExtraCond_TotalLossFrom,wExtraCond_TotalLossTo = tmp.wExtraCond_TotalLossTo,wRemark = tmp.wRemark,wCreateDateTime = tmp.wCreateDateTime,wTerminatedDateTime = tmp.wTerminatedDateTime,
	                    wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wStatus = tmp.wStatus,wCapitalFxRate = tmp.wCapitalFxRate,wCapitalFxRateDiv = tmp.wCapitalFxRateDiv
	            FROM
	            	[dbo].[mForeignGameSiteDtl] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	DELETE [dbo].[mForeignGameSiteDtl] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            --SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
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
	END
GO
