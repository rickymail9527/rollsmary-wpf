SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****127- eCreditControl ****/
	 CREATE PROCEDURE [spa].[SetCreditControlNotice]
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
	        @sThisTableName			VARCHAR(50) = 'eCreditControlNotice', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
			@sNow					DATETIME2,
	        @sDocHandle				INT
	        
			SET @sNow = dbo.fnUTC8Now() 
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	--	SELECT * FROM @sReturnRowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eCreditControl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCurDateTime datetime2(7),wDate DATE,wShift CHAR(1),wPeriodCodeIn VARCHAR(14),wAgentCodeIn varchar(14),
	                    wTitle nvarchar(1000),wTelNo varchar(200),wCreditAmt numeric(18,4),wCreditDate DATE,wIOUOutstanding numeric(18,4),
						wIOUOutstandingExpire numeric(18,4),wLastExpireDay INT,wPenalty numeric(18,4), wResponse nvarchar(1000),
						 wSolution nvarchar(1000), wCenterRemark nvarchar(1000), wCEORemark nvarchar(1000),
	                    wUpdBy bigint,wUpdDt datetime2(7),wLastReturnDate DATE,wLastReturnAmt  numeric(18,4),wNotice NVARCHAR(MAX)
	                    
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
				
				-- MAIN Logic here, example here is inserting dataset to eCreditControl
				INSERT INTO dbo.eCreditControlNotice
				        ( RowID ,wCompNo ,wCageCodeIn ,wCurDateTime ,wDate ,wShift ,wPeriodCodeIn ,
				          wAgentCodeIn ,wTitle ,wTelNo ,wCreditAmt ,wCreditDate ,wIOUOutstanding ,
				          wIOUOutstandingExpire ,wLastExpireDay ,wPenalty ,wResponse ,wSolution ,
				          wCenterRemark ,wCEORemark ,wUpdBy ,wUpdDt,wLastReturnDate,wLastReturnAmt,wNotice
				        )
				
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditControl','','N','N','N','') to get below string
					 RowID ,wCompNo ,wCageCodeIn ,@sNow ,wDate ,wShift ,wPeriodCodeIn ,
				          wAgentCodeIn ,wTitle ,wTelNo ,wCreditAmt ,wCreditDate ,wIOUOutstanding ,
				          wIOUOutstandingExpire ,wLastExpireDay ,wPenalty ,wResponse ,wSolution ,
				          wCenterRemark ,wCEORemark ,wUpdBy ,@sNow,wLastReturnDate,wLastReturnAmt,wNotice
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditControl','','N','N','Y','tmp') to get below string
						wCompNo = tmp.wCompNo ,wCageCodeIn= tmp.wCageCodeIn ,wDate= tmp.wDate,
						wShift = tmp.wShift ,wPeriodCodeIn = tmp.wPeriodCodeIn ,wCurDateTime = tmp.wCurDateTime,
				          wAgentCodeIn  =tmp.wAgentCodeIn,wTitle = tmp.wTitle,wTelNo =tmp.wTelNo ,wCreditAmt = tmp.wCreditAmt,wCreditDate = tmp.wCreditDate,
						  wIOUOutstanding = tmp.wIOUOutstanding ,wIOUOutstandingExpire = tmp.wIOUOutstandingExpire,wLastExpireDay = tmp.wLastExpireDay ,wPenalty  = tmp.wPenalty,
						  wResponse =tmp.wResponse,wSolution = tmp.wSolution ,wCenterRemark = tmp.wCenterRemark ,wCEORemark = tmp.wCEORemark ,wUpdBy = tmp.wUpdBy ,wUpdDt = @sNow,
						  wLastReturnDate = tmp.wLastReturnDate,wLastReturnAmt = tmp.wLastReturnAmt,
						  wNotice = tmp.wNotice
	            FROM
	            	[dbo].[eCreditControlNotice] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eCreditControl] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
