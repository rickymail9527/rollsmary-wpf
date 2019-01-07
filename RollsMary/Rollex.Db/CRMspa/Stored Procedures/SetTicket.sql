

CREATE PROCEDURE [CRMspa].[SetTicket]
	/*
		declare @pXML XML
		set @pXML=''
		exec CRMspa.SetTicket @pXML, 'I', 10, '2321321321', '', 0 , ''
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
	        @sThisTableName			VARCHAR(50) = 'eCRMTicket', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	   
	    -- dbml
		/*
	    DECLARE @sReturnRowID TABLE (
			RowID			bigint NOT NULL,			 
			wBatchNo		varchar(25) NOT NULL,
			wType			varchar(10) NOT NULL, 
			wCounterRID		bigint NOT NULL,			  
			wIssueLocation	varchar(5) NOT NULL, 
			wExchangeBy		varchar(10) NOT NULL,			  
			wTickTypeRID	bigint NOT NULL,  
			wTickRouteRID	bigint NOT NULL,  
			wCurrCode		varchar(3) NOT NULL, 
			wPrice			numeric(18,4) NOT NULL, 
			wTicketNo		varchar(10) NOT NULL,  
			wExpireDate		datetime2(7) not null, 
            wStatus			char(1)	NOT NULL, 
			wSettleRID		bigint NOT NULL, 
			wCreateBy		bigint	NOT NULL, 
			wCreateDt		datetime2(7) not null, 
			wLineGrp		nvarchar(10) not null, 
			wUpdBy			bigint	NOT NULL, 
			wUpdDt			datetime2(7) not null 
	    )
		SELECT * FROM @sReturnRowID; RETURN
		*/
		    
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
				RowID			bigint ,			 
				wBatchNo		varchar(25),
				wType			varchar(10), 
				wCounterRID		bigint ,			  
				wIssueLocation	varchar(5), 
				wExchangeBy		varchar(10),  
				wTickTypeRID	bigint,
				wTickRouteRID	bigint,
				wCurrCode		varchar(3),
				wPrice			numeric(18,4),
				wTicketNo		varchar(10),  
				wExpireDate		datetime2(7),
				wStatus			char(1),
				wSettleRID		bigint,
				wCreateBy		bigint, 
				wCreateDt		datetime2(7), 
				wLineGrp		nvarchar(10), 
				wUpdBy			bigint	, 
				wUpdDt			datetime2(7)
			)
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	   --     IF @pActionType = 'I' BEGIN
				---- Set RowID by Sequence
				--UPDATE #sDataSet SET RowID = 0;
				--SELECT @sRecCount = COUNT(*) FROM #sDataSet
				--WHILE @sRuningIndex <= @sRecCount BEGIN
				--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				--	UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	   --             SET @sRuningIndex = @sRuningIndex + 1;
				--END    	
					        
				---- Insert
				--INSERT INTO 
				--	dbo.mCRMGift (RowID, wBatchNo, wType, wCounterRID, wIssueLocation, wExchangeBy, wTickTypeRID, wTickRouteRID, wCurrCode, wPrice, wTicketNo, wExpireDate, 
    --                     wStatus, wSettleRID, wCreateBy, wCreateDt, wLineGrp, wUpdBy, wUpdDt)
				--SELECT
	   --      		RowID, wBatchNo, wType, wCounterRID, wIssueLocation, wExchangeBy, wTickTypeRID, wTickRouteRID, wCurrCode, wPrice, wTicketNo, wExpireDate, 
    --                     wStatus, wSettleRID, wCreateBy, wCreateDt, wLineGrp, wUpdBy, SYSDATETIME() as wUpdDt
				--FROM
				--	#sDataSet
	   --     END
	         IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					h
	            SET
	            	RowID			=tmp.RowID,
					wBatchNo		=tmp.wBatchNo,
					wType			=tmp.wType,
					wCounterRID		=tmp.wCounterRID,
					wIssueLocation	=tmp.wIssueLocation,
					wExchangeBy		=tmp.wExchangeBy,	
					wTickTypeRID	=tmp.wTickTypeRID,
					wTickRouteRID	=tmp.wTickRouteRID,
					wCurrCode		=tmp.wCurrCode,
					wPrice			=tmp.wPrice,
					wTicketNo		=tmp.wTicketNo,
					wExpireDate		=tmp.wExpireDate,
					wStatus			=tmp.wStatus,
					wSettleRID		=tmp.wSettleRID,
					wCreateBy		=tmp.wCreateBy,
					wCreateDt		=tmp.wCreateDt,
					wLineGrp		=tmp.wLineGrp,
					wUpdBy			=tmp.wUpdBy,
					wUpdDt			=SYSDATETIME()
	            FROM
	            	dbo.eCRMTicket h 
	            INNER JOIN
	            	#sDataSet tmp ON h.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            declare @sIsTranExist char(1)				
				if ( Exists(Select RowID from dbo.eCRMTicket with (nolock) where wStatus='S' and RowID IN (SELECT RowID FROM #sDataSet))					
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
					DELETE dbo.eCRMTicket WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
			
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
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