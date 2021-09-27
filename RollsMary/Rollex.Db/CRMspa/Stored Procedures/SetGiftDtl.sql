

CREATE PROCEDURE [CRMspa].[SetGiftDtl]
	/*
		declare @pXML XML
		set @pXML='<DataSet><Record RowID="1" wGiftRID="10000000010001" wName="testdssdf" wStatus="A" wLineGrp="" wUpdBy="100000010010" wUpdDt="2016-06-02 20:27:47.218920" /></DataSet>'
		exec CRMspa.SetGiftDtl @pXML, 'D', 10, '2321321321', 0 , ''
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
	        @sThisTableName			VARCHAR(50) = 'mCRMGiftDtl', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    
	    -- dbml
	 --   DECLARE @sReturnRowID TABLE (
	 --   	RowID			bigint NOT NULL,
		--	wGiftRID		bigint not null,			
		--	wName			nvarchar(100) NOT NULL,
		--	wStatus			char(1) not NULL,
		--	wLineGrp		nvarchar(10) not null,
		--	wUpdBy			bigint not NULL,
		--	wUpdDt			datetime2(7) NULL
	 --   )
		--SELECT * FROM @sReturnRowID; RETURN
		
		    
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mCRMHotel
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				RowID bigint, 				
				wGiftRID bigint,
				wName nvarchar(100), 
				wStatus	char(1), 
				wLineGrp nvarchar(10), 
				wUpdBy	bigint,
				wUpdDt datetime2(7)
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
					        
				-- Insert
				INSERT INTO 
					dbo.mCRMGiftDtl (RowID, wGiftRID, wName, wStatus, wLineGrp, wUpdBy, wUpdDt)
				SELECT
	         		RowID, wGiftRID, wName, wStatus, wLineGrp, wUpdBy, SYSDATETIME()
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					h
	            SET
	            	RowID			=tmp.RowID, 
					wGiftRID		=tmp.wGiftRID, 
					wName			=tmp.wName, 
					wStatus			=tmp.wStatus, 
					wLineGrp		=tmp.wLineGrp,
					wUpdBy			=tmp.wUpdBy, 
					wUpdDt			=SYSDATETIME()
	            FROM
	            	dbo.mCRMGiftDtl h 
	            INNER JOIN
	            	#sDataSet tmp ON h.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN	        	
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
				declare @sIsTranExist char(1)
				if (Exists(Select RowID from dbo.mCRMExpense with (nolock) where wGiftDtlRID IN (SELECT RowID FROM #sDataSet))
					or Exists(Select RowID from dbo.mCRMExpenseDtl with (nolock) where wGiftDtlRID IN (SELECT RowID FROM #sDataSet))
				    )
				begin
					set @sIsTranExist ='Y'
				end				
				if @sIsTranExist ='Y'
				begin
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END
				ELSE
				BEGIN
					DELETE dbo.mCRMGiftDtl WHERE RowID IN (SELECT RowID FROM #sDataSet);
				END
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
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL 
			DROP TABLE #sDataSet		
	END