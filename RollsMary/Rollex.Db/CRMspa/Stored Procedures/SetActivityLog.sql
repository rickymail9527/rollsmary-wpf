
CREATE PROCEDURE [CRMspa].[SetActivityLog]
	/*
		declare @pXML XML
		set @pXML='<DataSet>
		 <Record RowID="0" wActionType="U" wType="SERVICEJOB" wAgentCodeIn="-1" wDate="2016-07-20T00:00:00" wDataCode="Test" wTranType="" wRecRID="0" wLogDesc="" wRemark="test" wUpdBy="-1" wUpdDt="2016-07-15T00:00:00" />
		</DataSet>'

		exec CRMspa.SetActivityLog @pXML, 'I', 0, 'Token23123', 0 , ''
		
	*/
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
	        @sThisTableName			VARCHAR(50) = 'eCRMActivityLog', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	   /*
	    -- dbml
	    DECLARE @sReturnRowID TABLE (
	    	RowID bigint NOT NULL,
			wActionType char(1) NOT NULL,
			wType varchar(20) NOT NULL,
			wAgentCodeIn varchar(14) NOT NULL,
			wDate datetime2(7) NOT NULL,
			wDataCode varchar(50) NOT NULL,
			wTranType varchar(50) NOT NULL,
			wRecRID bigint NOT NULL,
			wLogDesc nvarchar(4000) NOT NULL,
			wRemark nvarchar(300) NOT NULL,
			wUpdBy bigint NOT NULL,
			wUpdDt datetime2(7) NOT NULL
	    )
		SELECT * FROM @sReturnRowID; RETURN
		*/
		    
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eCRMActivityLog
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataLog
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				RowID bigint,
				wActionType char(1) ,
				wType varchar(20) ,
				wAgentCodeIn varchar(14),
				wDate datetime2(7) ,
				wDataCode varchar(50),
				wTranType varchar(50) ,
				wRecRID bigint,
				wLogDesc nvarchar(4000),
				wRemark nvarchar(300),
				wUpdBy bigint,
				wUpdDt datetime2(7)
			)
	    
    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataLog SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataLog
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataLog SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    	
					        
				-- Insert
				INSERT INTO 
						dbo.eCRMActivityLog (RowID, wActionType, wType, wAgentCodeIn, wDate, wDataCode, wTranType, wRecRID, wLogDesc, wRemark, wUpdBy, wUpdDt)
					SELECT
	         			RowID, wActionType, wType, wAgentCodeIn, wDate, wDataCode, wTranType, wRecRID, wLogDesc, wRemark, wUpdBy, SYSDATETIME()
					FROM
						#sDataLog
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					h
	            SET
	            	RowID		= tmp.RowID, 
					wActionType = tmp.wActionType, 
					wType		= tmp.wType, 
					wAgentCodeIn= tmp.wAgentCodeIn, 
					wDate		= tmp.wDate, 
					wDataCode	= tmp.wDataCode, 
					wTranType	= tmp.wTranType, 
					wRecRID		= tmp.wRecRID, 
					wLogDesc	= tmp.wLogDesc, 
					wRemark		= tmp.wRemark, 
					wUpdBy		= tmp.wUpdBy, 
					wUpdDt		=SYSDATETIME()
	            FROM
	            	dbo.eCRMActivityLog h 
	            INNER JOIN
	            	#sDataLog tmp ON h.RowID = tmp.RowID
	        END
	   --     ELSE IF @pActionType = 'D' BEGIN
				--DELETE dbo.eCRMActivityLog WHERE RowID IN (SELECT RowID FROM #sDataLog);		
	   --     END
	
			-- Return RowID affected
			--SELECT
	  --      	*
	  --      FROM
	  --      	#sDataLog
	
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
	        print @pErrMsg
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataLog') IS NOT NULL 
			DROP TABLE #sDataLog		
	END