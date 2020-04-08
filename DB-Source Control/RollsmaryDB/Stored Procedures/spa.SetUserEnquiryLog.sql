SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****17- eUserEnquiryLog ****/
	 CREATE PROCEDURE [spa].[SetUserEnquiryLog]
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

		DECLARE
			@sDbName AS 		VARCHAR(100),
			@sSql AS			NVARCHAR(MAX)
    
		SELECT @sDbName = db_name();

		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eUserEnquiryLog', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--SELECT * FROM @sReturnRowID		RETURN 
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eUserEnquiryLog
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wRecordType varchar(50),wComputerName nvarchar(30),wAgentCodeIn varchar(14),wPage varchar(50),
	                    wPageName nvarchar(50),wAction varchar(50),wImgType nvarchar(50),wCompNo int,wUserRID bigint,
	                    wDateTime datetime2(7),wMacAddress varchar(100),wActionDesc nvarchar(1000)
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
		--IF CURRENT_USER IN ('RollsMaryUserReadOnly', 'RollexUserReadOnly') BEGIN
		--	SELECT RowID FROM #sDataSet AS sds
		--END 
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				--UPDATE #sDataSet SET RowID = 0;
				--SELECT @sRecCount = COUNT(*) FROM #sDataSet
				--WHILE @sRuningIndex <= @sRecCount BEGIN
				--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				--	UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	   --             SET @sRuningIndex = @sRuningIndex + 1;
				--END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eUserEnquiryLog
				--INSERT INTO 
				--	[RollsMary_Sync].[dbo].[eUserEnquiryLog](wRecordType,wComputerName,wAgentCodeIn,wPage,
	   --                 wPageName,wAction,wImgType,wCompNo,wUserRID,
	   --                 wDateTime,wMacAddress,wActionDesc)
				--SELECT
	   --         	-- Can use dbo.fnGetAllFieldNameInTable('eUserEnquiryLog','','N','N','N','') to get below string
				--	wRecordType,wComputerName,wAgentCodeIn,wPage,
	   --                 wPageName,wAction,wImgType,wCompNo,wUserRID,
	   --                 wDateTime,wMacAddress,wActionDesc
				--FROM
				--	#sDataSet

				
				SET @sSql = '
				INSERT INTO 
					' + @sDbName + '_Sync.[dbo].[eUserEnquiryLog](wRecordType,wComputerName,wAgentCodeIn,wPage,
	                    wPageName,wAction,wImgType,wCompNo,wUserRID,
	                    wDateTime,wMacAddress,wActionDesc)
				SELECT
					wRecordType,wComputerName,wAgentCodeIn,wPage,
	                    wPageName,wAction,wImgType,wCompNo,wUserRID,
	                    wDateTime,wMacAddress,wActionDesc
				FROM
					#sDataSet
				'

				EXECUTE(@sSql)
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				--UPDATE 
				--	ct
	   --         SET
	   --         	-- Can use dbo.fnGetAllFieldNameInTable('eUserEnquiryLog','','N','N','Y','tmp') to get below string
				--		wRecordType = tmp.wRecordType,wComputerName = tmp.wComputerName,wAgentCodeIn = tmp.wAgentCodeIn,wPage = tmp.wPage,wPageName = tmp.wPageName,
	   --                 wAction = tmp.wAction,wImgType = tmp.wImgType,wCompNo = tmp.wCompNo,wUserRID = tmp.wUserRID,wDateTime = tmp.wDateTime,
	   --                 wMacAddress = tmp.wMacAddress,wActionDesc = tmp.wActionDesc
	   --         FROM
	   --         	[RollsMary_Sync].[dbo].[eUserEnquiryLog] ct 
	   --         INNER JOIN
	   --         	#sDataSet tmp ON ct.RowID = tmp.RowID

				SET @sSql = '
				UPDATE 
					ct
	            SET
						wRecordType = tmp.wRecordType,wComputerName = tmp.wComputerName,wAgentCodeIn = tmp.wAgentCodeIn,wPage = tmp.wPage,wPageName = tmp.wPageName,
	                    wAction = tmp.wAction,wImgType = tmp.wImgType,wCompNo = tmp.wCompNo,wUserRID = tmp.wUserRID,wDateTime = tmp.wDateTime,
	                    wMacAddress = tmp.wMacAddress,wActionDesc = tmp.wActionDesc
	            FROM
	            	' + @sDbName + '_Sync.[dbo].[eUserEnquiryLog] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
				'

				EXECUTE(@sSql)
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eUserEnquiryLog] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
