SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****126- eCreditControlBookmark ****/
	 CREATE PROCEDURE [spa].[SetCreditControlBookmark]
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
	        @sThisTableName			VARCHAR(50) = 'eCreditControlBookmark', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
            @sNow					DATETIME2

        SET @sNow = dbo.fnUTC8Now();
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	    --select * from  @sReturnRowID
		    
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eCreditControlBookmark
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCurDateTime datetime2(7),wDate date,
	                    wShift char(1),wPeriodCodeIn varchar(14),wType varchar(5),wAgentCodeIn varchar(14),wRefNo varchar(15),wBookmarkStaff bigint,
	                    wBookmarkTeam char(1),wRemark nvarchar(100),wActive char(1),wUpdBy bigint,wUpdDt datetime2(7)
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
				
				-- Check Record If already have bookmark return error
				IF
					(SELECT COUNT(*) FROM eCreditControlBookmark ccb 
					INNER JOIN #sDataSet data 
					ON ccb.wAgentCodeIn = data.wAgentCodeIn
					AND ccb.wType = 'AGENT' 
					AND ccb.wActive = 'Y') > 0
				BEGIN
					SET @pErrCode = 1;
					RAISERROR ('Already Bookmark', 16, 1);
				END
				
				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        

				Update data Set 
				data.wPeriodCodeIn = sp.wPeriodCodeIn  
				,data.wShift = cs.wShift
				,data.wCurDateTime = @sNow
				,data.wUpdDt = @sNow
				,data.wDate = @sNow
				FROM
				#sDataSet data
                INNER JOIN eCompShift cs ON cs.wCompNo = data.wCompNo AND cs.wCageCodeIn = data.wCageCodeIn and cs.wComplete=0
				INNER JOIN mSettlePeriod sp ON sp.wCompNo = data.wCompNo AND sp.wCageCodeIn = data.wCageCodeIn And cs.wDate between sp.wStartDate And sp.wEndDate 

				
				-- MAIN Logic here, example here is inserting dataset to eCreditControlBookmark
				INSERT INTO 
					[dbo].[eCreditControlBookmark](RowID,wCompNo,wCageCodeIn,wCurDateTime,wDate,
	                    wShift,wPeriodCodeIn,wType,wAgentCodeIn,wRefNo,wBookmarkStaff,
	                    wBookmarkTeam,wRemark,wActive,wUpdBy,wUpdDt)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditControlBookmark','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wCurDateTime,wDate,
	                    wShift,wPeriodCodeIn,wType,wAgentCodeIn,wRefNo,wBookmarkStaff,
	                    wBookmarkTeam,wRemark,wActive,wUpdBy,wUpdDt
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditControlBookmark','','N','N','Y','tmp') to get below string
						wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wCurDateTime = tmp.wCurDateTime,wDate = tmp.wDate,wShift = tmp.wShift,
	                    wPeriodCodeIn = tmp.wPeriodCodeIn,wType = tmp.wType,wAgentCodeIn = tmp.wAgentCodeIn,wRefNo = tmp.wRefNo,wBookmarkStaff = tmp.wBookmarkStaff,wBookmarkTeam = tmp.wBookmarkTeam,
	                    wRemark = tmp.wRemark,wActive = tmp.wActive,wUpdBy = tmp.wUpdBy,wUpdDt = @sNow
	            FROM
	            	[dbo].[eCreditControlBookmark] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eCreditControlBookmark] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
            
            SET @pErrMsg = CAST(@pxml AS NVARCHAR(1000));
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
