SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****43- mCurrency ****/
	 CREATE PROCEDURE [spa].[SetDepartment]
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
	        @sThisTableName			VARCHAR(50) = 'mDepartment', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN 
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mCurrency
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_setDepartment
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCode varchar(30), wCName nvarchar(50), wEName nvarchar(100), wDescr nvarchar(500), wCreateDate datetime2(7),
			wActive char(1), wUpdBy bigint, wUpdDt datetime2(7), wUserLineGrp nvarchar(10), wSeqNo SMALLINT, 
			wIsForAgentRemark CHAR(1), wIsRealDept CHAR(1), wDeptCode_CRM VARCHAR(15)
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
				--UPDATE #sDataSet_setDepartment SET RowID = 0;
				--SELECT @sRecCount = COUNT(*) FROM #sDataSet_setDepartment
				--WHILE @sRuningIndex <= @sRecCount BEGIN
				--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				--	UPDATE #sDataSet_setDepartment SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	   --             SET @sRuningIndex = @sRuningIndex + 1;
				--END    		        
				
				-- MAIN Logic here, example here is inserting dataset to mCurrency
				INSERT INTO 
					[dbo].[mDepartment](wCode,wCName,wEName,wDescr,wCreateDate,
	                    wActive,wUpdBy,wUpdDt,wUserLineGrp,wSeqNo, wIsForAgentRemark, wIsRealDept, wDeptCode_CRM)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','N','') to get below string
					wCode,wCName,wEName,wDescr,wCreateDate,
					wActive,wUpdBy,wUpdDt,wUserLineGrp,wSeqNo, wIsForAgentRemark, wIsRealDept, wDeptCode_CRM
				FROM
					#sDataSet_setDepartment
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					dp
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','Y','tmp') to get below string
						wCode = tmp.wCode,
						wCName = tmp.wCName,
						wEName = tmp.wEName,
						wDescr = tmp.wDescr,
						wCreateDate = tmp.wCreateDate,
						wActive = tmp.wActive,
	                    wUpdBy = tmp.wUpdBy,
						wUpdDt = tmp.wUpdDt,
						wUserLineGrp = tmp.wUserLineGrp,
						wSeqNo = tmp.wSeqNo,
						wIsForAgentRemark = tmp.wIsForAgentRemark, 
						wIsRealDept = tmp.wIsRealDept,
						wDeptCode_CRM = tmp.wDeptCode_CRM
	            FROM
	            	[dbo].[mDepartment] dp
	            INNER JOIN
	            	#sDataSet_setDepartment tmp ON dp.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mDepartment] WHERE RowID IN (SELECT RowID FROM #sDataSet_setDepartment);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet_setDepartment
	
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
	
	    EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sDataSet_setDepartment') IS NOT NULL 
			DROP TABLE #sDataSet_setDepartment
	END
GO
