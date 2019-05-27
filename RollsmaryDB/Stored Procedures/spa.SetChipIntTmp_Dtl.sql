SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****12- eChipIntTmp_Dtl ****/
	 CREATE PROCEDURE [spa].[SetChipIntTmp_Dtl]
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
	        @sThisTableName			VARCHAR(50) = 'eChipIntTmp_Dtl', -- For RowID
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
	    
	    --  eChipIntTmp_Dtl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID int,wPeriod char(6),wAgentCodeIn varchar(14),wDate date,wShift1_Open numeric(18, 4),
	                    wShift1_Close numeric(18, 4),wShift2_Open numeric(18, 4),wShift2_Close numeric(18, 4),wShift3_Open numeric(18, 4),wShift3_Close numeric(18, 4),
	                    wShift1_Interest numeric(18, 4),wShift2_Interest numeric(18, 4),wShift3_Interest numeric(18, 4),wShift1_OverDueIOUAmt numeric(18, 4),wShift2_OverDueIOUAmt numeric(18, 4),
	                    wShift3_OverDueIOUAmt numeric(18, 4),wShift1_IOUAmt numeric(18, 4),wShift2_IOUAmt numeric(18, 4),wShift3_IOUAmt numeric(18, 4),wTotalInterest numeric(18, 4),
	                    wTotalInterestOverDueDeduct numeric(18, 4),wCurrCode char(3),wFxRate numeric(12, 6),wUserLineGrp nvarchar(10)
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
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eChipIntTmp_Dtl
				INSERT INTO 
					[dbo].[eChipIntTmp_Dtl](RowID,wPeriod,wAgentCodeIn,wDate,wShift1_Open,
	                    wShift1_Close,wShift2_Open,wShift2_Close,wShift3_Open,wShift3_Close,
	                    wShift1_Interest,wShift2_Interest,wShift3_Interest,wShift1_OverDueIOUAmt,wShift2_OverDueIOUAmt,
	                    wShift3_OverDueIOUAmt,wShift1_IOUAmt,wShift2_IOUAmt,wShift3_IOUAmt,wTotalInterest,
	                    wTotalInterestOverDueDeduct,wCurrCode,wFxRate,wUserLineGrp)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eChipIntTmp_Dtl','','N','N','N','') to get below string
					RowID,wPeriod,wAgentCodeIn,wDate,wShift1_Open,
	                    wShift1_Close,wShift2_Open,wShift2_Close,wShift3_Open,wShift3_Close,
	                    wShift1_Interest,wShift2_Interest,wShift3_Interest,wShift1_OverDueIOUAmt,wShift2_OverDueIOUAmt,
	                    wShift3_OverDueIOUAmt,wShift1_IOUAmt,wShift2_IOUAmt,wShift3_IOUAmt,wTotalInterest,
	                    wTotalInterestOverDueDeduct,wCurrCode,wFxRate,wUserLineGrp
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eChipIntTmp_Dtl','','N','N','Y','tmp') to get below string
	wPeriod = tmp.wPeriod,wAgentCodeIn = tmp.wAgentCodeIn,wDate = tmp.wDate,wShift1_Open = tmp.wShift1_Open,wShift1_Close = tmp.wShift1_Close,
	                    wShift2_Open = tmp.wShift2_Open,wShift2_Close = tmp.wShift2_Close,wShift3_Open = tmp.wShift3_Open,wShift3_Close = tmp.wShift3_Close,wShift1_Interest = tmp.wShift1_Interest,
	                    wShift2_Interest = tmp.wShift2_Interest,wShift3_Interest = tmp.wShift3_Interest,wShift1_OverDueIOUAmt = tmp.wShift1_OverDueIOUAmt,wShift2_OverDueIOUAmt = tmp.wShift2_OverDueIOUAmt,wShift3_OverDueIOUAmt = tmp.wShift3_OverDueIOUAmt,
	                    wShift1_IOUAmt = tmp.wShift1_IOUAmt,wShift2_IOUAmt = tmp.wShift2_IOUAmt,wShift3_IOUAmt = tmp.wShift3_IOUAmt,wTotalInterest = tmp.wTotalInterest,wTotalInterestOverDueDeduct = tmp.wTotalInterestOverDueDeduct,
	                    wCurrCode = tmp.wCurrCode,wFxRate = tmp.wFxRate,wUserLineGrp = tmp.wUserLineGrp
	            FROM
	            	[dbo].[eChipIntTmp_Dtl] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eChipIntTmp_Dtl] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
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
