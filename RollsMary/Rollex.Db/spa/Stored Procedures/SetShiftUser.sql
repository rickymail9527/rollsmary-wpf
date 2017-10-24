/****87- eShifUser ****/
	 CREATE PROCEDURE [spa].[SetShiftUser]
	(
	    @pXML		    XML,
		@pDateCount     INT,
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
	        @sThisTableName			VARCHAR(50) = 'eShiftUser', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID FROM eShiftUser return
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eShiftUser
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wLineGrp nvarchar(10),wDutyCompNo int,
	                    wDate date,wShift char(1),wUserRID bigint,wUpdBy bigint,wUpdDt datetime2(7), wDeptCode varchar(30),
						wStartDt datetime2(7), wEndDt datetime2(7), wGuid varchar(30),wType VARCHAR(15),wOperateLocationGrp BIGINT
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
				---- Set RowID by Sequence
				--UPDATE #sDataSet SET RowID = 0;
				--SELECT @sRecCount = COUNT(*) FROM #sDataSet
				--WHILE @sRuningIndex <= @sRecCount BEGIN
				--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				--	UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	   --             SET @sRuningIndex = @sRuningIndex + 1;
				--END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eShiftUser
					

				INSERT INTO 
					[dbo].[eShiftUser](wCompNo,wCageCodeIn,wLineGrp,wDutyCompNo, wDeptCode,
						wDate,wShift,wUserRID, wStartDt, wEndDt, wUpdBy,wUpdDt, wGuid,wType,wOperateLocationGrp)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eShiftUser','','N','N','N','') to get below string
					wCompNo,wCageCodeIn,wLineGrp,wDutyCompNo, wDeptCode,
						wDate,wShift,wUserRID,wStartDt,wEndDt,
						 --wStartDt,wEndDt,
						wUpdBy,wUpdDt,wGuid,wType,wOperateLocationGrp
				FROM
					#sDataSet
				
				
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eShiftUser','','N','N','Y','tmp') to get below string
						wCompNo = tmp.wCompNo, wDeptCode = tmp.wDeptCode, wCageCodeIn = tmp.wCageCodeIn,wLineGrp = tmp.wLineGrp,
						wDutyCompNo = tmp.wDutyCompNo,wDate = tmp.wDate,
	                    wShift = tmp.wShift,wUserRID = tmp.wUserRID,
						wStartDt = tmp.wStartDt, 
						wEndDt = tmp.wEndDt,
						wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wType = tmp.wType,wOperateLocationGrp =tmp.wOperateLocationGrp
	            FROM
	            	[dbo].[eShiftUser] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eShiftUser] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				DELETE FROM eShiftUser
	            WHERE RowID IN (SELECT RowID FROM #sDataSet)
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