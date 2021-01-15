
CREATE PROCEDURE [CRMspa].[SetDiary]
	/*
		declare @pXML XML
		set @pXML=''
		exec CRMspa.SetDiary @pXML, 'I', 0, 'Token23123', 0 , ''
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
	        @sThisTableName			VARCHAR(50) = 'eCRMDiary',		-- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
		
	    -- dbml
	 --   DECLARE @sReturnRowID TABLE (
	 --   	RowID bigint NOT NULL,
		--	wParentRID bigint NOT NULL,
		--	wType varchar(10) NOT NULL,			
		--	wSeqNo int NOT NULL,
		--	wDate datetime2(7) NOT NULL,
		--	wTitle nvarchar(100) NOT NULL,
		--	wRefRID bigint NOT NULL,		
		--	wDeptRID bigint NOT NULL,
		--	wAgentCodeIn varchar(14) NOT NULL,
		--	wRelateToType varchar(10) NOT NULL,
		--	wRelateToRID bigint not null,
		--	wCaseDate datetime NULL,
		--	wIsHighPriority char(1) NOT NULL,
		--	wStatus char(1) NOT NULL, 
		--	wCreateBy bigint NOT NULL,
		--	wCreateDt datetime2(7) NOT NULL,
		--	wLineGrp nvarchar(10) NOT NULL ,
		--	wRemark nvarchar(2000) NOT NULL ,
		--	wUpdBy bigint NOT NULL,
		--	wUpdDt datetime2(7) NOT NULL
	 --   )
		--SELECT * FROM @sReturnRowID; RETURN
		
		    
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eCRMDiary
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				RowID bigint ,
				wParentRID bigint ,
				wType varchar(10) ,
				wSeqNo int ,
				wDate datetime2(7) ,
				wTitle nvarchar(100),
				wRefRID bigint ,
				wDeptRID bigint ,
				wAgentCodeIn varchar(14) ,
				wRelateToType varchar(10) ,
				wRelateToRID bigint ,
				wCaseDate datetime,
				wIsHighPriority char(1) ,
				wStatus char(1) , 
				wCreateBy bigint ,
				wCreateDt datetime2(7) ,
				wLineGrp nvarchar(10),
				wRemark nvarchar(2000),
				wUpdBy bigint ,
				wUpdDt datetime2(7) 
			)
	    
    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				declare @sSeqNo int

				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    	


				set @sSeqNo=1

				SELECT TOP 1
        			@sSeqNo = wSeqNo+1 				
				FROM 
        			dbo.eCRMDiary
				WHERE 
        			wParentRID = (Select Top 1 wParentRID from #sDataSet where  wParentRID>0)
					and wParentRID>0
				ORDER BY
        			wSeqNo DESC
					        
				-- Insert
				INSERT INTO 
					dbo.eCRMDiary (RowID, wParentRID, wType, wSeqNo, wDate, wTitle, wRefRID, wDeptRID, 
										wAgentCodeIn, wRelateToType, wRelateToRID, wCaseDate, wIsHighPriority, wStatus, 
										wCreateBy, wCreateDt, wLineGrp, 
										wRemark, wUpdBy, wUpdDt)
				SELECT
	         			RowID, wParentRID, wType, @sSeqNo as wSeqNo, wDate, wTitle, wRefRID, wDeptRID, 
						wAgentCodeIn, wRelateToType, wRelateToRID, wCaseDate, wIsHighPriority, wStatus, 
						wCreateBy, sysdatetime(), wLineGrp, 
                         wRemark, wUpdBy, sysdatetime()

				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					h
	            SET	            	 
					 wParentRID =tmp.wParentRID, 
					 wType =tmp.wType,  
					 wSeqNo =tmp.wSeqNo, 
					 wDate =tmp.wDate, 
					 wTitle =tmp.wTitle,
					 wRefRID =tmp.wRefRID, 
					 wDeptRID =tmp.wDeptRID, 
					 wAgentCodeIn =tmp.wAgentCodeIn, 
					 wRelateToType=tmp.wRelateToType,
					 wRelateToRID= tmp.wRelateToRID,
					 wCaseDate =tmp.wCaseDate, 
					 wIsHighPriority =tmp.wIsHighPriority, 
					 wStatus =tmp.wStatus, 
					 wCreateBy =tmp.wCreateBy, 
					 wCreateDt =tmp.wCreateDt, 
					 wLineGrp =tmp.wLineGrp, 
                     wRemark =tmp.wRemark, 
					 wUpdBy =tmp.wUpdBy, 
					 wUpdDt =sysdatetime()
	            FROM
	            	dbo.eCRMDiary h 
	            INNER JOIN
	            	#sDataSet tmp ON h.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN	     
				DELETE dbo.mCRMDeptShift WHERE RowID IN (SELECT RowID FROM #sDataSet);				
	        END
	
			-- Return RowID affected
			SELECT
	        	*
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
	        -- Return RowID affected
			SELECT
	        	*
	        FROM
	        	#sDataSet
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL 
			DROP TABLE #sDataSet		
	END