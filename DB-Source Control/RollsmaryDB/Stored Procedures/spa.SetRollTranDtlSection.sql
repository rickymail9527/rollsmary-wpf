SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****158- eRollTranDtlSection ****/
	 CREATE PROCEDURE [spa].[SetRollTranDtlSection]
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
	        @sThisTableName			VARCHAR(50) = 'eRollTranDtlSection', -- For RowID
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
	    
	    --  eRollTranDtlSection
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_RollTranDtlSection
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wTranNo varchar(14),wCurDateTime DATETIME2, wGuid VARCHAR(30), wSection int
	    )
	    
		---------------------------------------------------------------------------------------------

		--Update Section
		;WITH cteSection AS (
			SELECT sdsrtds.wTranNo, ISNULL(MAX(ertds.wSection),0) AS wCurrentSection FROM #sDataSet_RollTranDtlSection sdsrtds
			LEFT JOIN dbo.eRollTranDtlSection ertds
			ON ertds.wTranNo = sdsrtds.wTranNo
			GROUP BY sdsrtds.wTranNo
		)

		UPDATE sdsrtds SET sdsrtds.wSection = cs.wCurrentSection + 1
		FROM #sDataSet_RollTranDtlSection sdsrtds
		INNER JOIN cteSection cs
		ON cs.wTranNo = sdsrtds.wTranNo
	    
		---------------------------------------------------------------------------------------------

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet_RollTranDtlSection SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_RollTranDtlSection
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_RollTranDtlSection SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eRollTranDtlSection
				INSERT INTO 
					dbo.eRollTranDtlSection
					(
					    RowID,
					    wTranNo,
					    wCurDateTime,
					    wGuid,
					    wSection
					)					
				SELECT
	            	RowID,
					wTranNo,
					wCurDateTime,
					wGuid,
					wSection
				FROM
					#sDataSet_RollTranDtlSection
	        END
	        ELSE IF @pActionType = 'U' BEGIN
				SET @pErrCode = 1;
				RAISERROR ('Update operation is not allowed', 16, 1);
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eRollTranDtlSection] WHERE RowID IN (SELECT RowID FROM #sDataSet_RollTranDtlSection);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_RollTranDtlSection
	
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
