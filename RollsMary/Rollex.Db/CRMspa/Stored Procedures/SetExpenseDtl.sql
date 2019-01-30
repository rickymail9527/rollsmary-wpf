

CREATE PROCEDURE [CRMspa].[SetExpenseDtl]
	/*
		declare @pXML XML
		set @pXML=''
		exec CRMspa.SetExpenseDtl @pXML, 'I', 10, '2321321321', 0 , ''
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
	        @sThisTableName			VARCHAR(50) = 'mCRMExpenseDtl', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	
	    -- dbml
	 --   DECLARE @sReturnRowID TABLE (
	 --   	RowID		bigint not null,
		--	wExpRID		bigint not null,	
		--	wName		nvarchar(100) NOT NULL,
		--	wGiftRID	bigint not null,			
		--	wGiftDtlRID bigint not null,			
		--	wSearchKey	nvarchar(20) not NULL,			
		--	wStatus		char(1) not NULL,	
		--	wLineGrp	nvarchar(10) not null,
		--	wUpdBy		bigint not NULL,
		--	wUpdDt		datetime2(7) not NULL
	 --   )
		--SELECT * FROM @sReturnRowID; RETURN
	
		    
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mCRMExpense
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				RowID		bigint,			 		
				wExpRID		bigint,			 		
				wName		nvarchar(100),
				wGiftRID	bigint,			
				wGiftDtlRID bigint,			
				wSearchKey	nvarchar(20),			
				wStatus		char(1),	
				wLineGrp	nvarchar(10),
				wUpdBy		bigint,
				wUpdDt		datetime2(7)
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
					dbo.mCRMExpenseDtl (RowID, wExpRID, wName, wGiftRID, wGiftDtlRID, wSearchKey, wStatus, wLineGrp, wUpdBy, wUpdDt)
				SELECT
					 RowID, wExpRID, wName, wGiftRID, wGiftDtlRID, wSearchKey, wStatus, wLineGrp, wUpdBy, SYSDATETIME()
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					h
	            SET					
	            	RowID		=tmp.RowID,
					wExpRID		=tmp.wExpRID,
					wName		=tmp.wName,
					wGiftRID	=tmp.wGiftRID, 
					wGiftDtlRID	=tmp.wGiftDtlRID,
					wSearchKey	=tmp.wSearchKey, 
					wStatus		=tmp.wStatus, 
					wLineGrp	=tmp.wLineGrp,
					wUpdBy		=tmp.wUpdBy,
					wUpdDt		=SYSDATETIME()
	            FROM
	            	dbo.mCRMExpenseDtl h 
	            INNER JOIN
	            	#sDataSet tmp ON h.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            declare @sIsTranExist char(1)
				--if (isnull((Select count(*) from dbo.mCRMExpense with (nolock) where wGiftRID IN (SELECT RowID FROM #sDataSet) ), 0)>0
				--	or isnull((Select count(*) from dbo.mCRMExpenseDtl with (nolock) where wGiftRID IN (SELECT RowID FROM #sDataSet) ), 0)>0
				--	or isnull((Select count(*) from dbo.mCRMGiftDtl with (nolock) where wGiftRID IN (SELECT RowID FROM #sDataSet) ), 0)>0 )

				--begin
				--	set @sIsTranExist ='Y'
				--end

				-- Wait for other checking
				set @sIsTranExist='N'
				if @sIsTranExist ='Y'
				begin
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END
				ELSE
				BEGIN
					DELETE dbo.mCRMExpenseDtl WHERE RowID IN (SELECT RowID FROM #sDataSet);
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