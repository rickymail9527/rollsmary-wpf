


CREATE PROCEDURE [CRMspa].[SetTransport]
	/*
		--  CRM > 票務管理 -> 船票航線管理
		declare @pXML XML
		declare @pErrCode int
		declare @pErrMsg nvarchar(200)
		set @pXML='
		<DataSet>
		  <Record RowID="0" wType="SHIP_ROUTE" wRefRID="124" wOptionRID="143" wOption="S" wCurrCode="" wValue="0" wStatus="A" wLineGrp="" wUpdBy="100000010010" wUpdDt="0001-01-01 00:00:00.000000" />
		</DataSet>'
		set @pErrCode=0
		set @pErrMsg =''
		exec CRMspa.SetTransport @pXML, 'I', 10, '2321321321', @pErrCode output , @pErrMsg output
		select @pErrCode , @pErrMsg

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
	        @sThisTableName			VARCHAR(50) = 'mCRMTransport', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	   
	    -- dbml	
		/*	
	   DECLARE @sReturnRowID TABLE (
			RowID		bigint			NOT NULL, 
			wType		varchar(15)		NOT NULL, 
			wRefRID		bigint			NOT NULL, 
			wOptionRID	bigint			NOT NULL, 
			wOption		varchar(10)		NOT NULL, 
			wCurrCode	varchar(3)		NOT NULL,  
			wValue		numeric(18,4)	NOT NULL,  
			wStatus		char(1)			NOT NULL,   
			wLineGrp	nvarchar(10)	NOT NULL,  
			wUpdBy		bigint			NOT NULL,  
			wUpdDt		datetime2(7)	NOT NULL  
	    )
		SELECT * FROM @sReturnRowID; RETURN
		*/
		    
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (		
				RowID		bigint, 
				wType		varchar(15),
				wRefRID		bigint,
				wOptionRID	bigint, 
				wOption		varchar(10),
				wCurrCode	varchar(3), 
				wValue		numeric(18,4),
				wStatus		char(1), 
				wLineGrp	nvarchar(10),
				wUpdBy		bigint,
				wUpdDt		datetime2(7)
			)	    
		
		BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking				
			declare @sCheckType VARCHAR(15)
			declare @sCheckExistCount int
			declare @sCheckRowID bigint
		
			Select Top 1 @sCheckRowID=RowID, @sCheckType = wType from #sDataSet
		
			if isnull(@sCheckType,'')='' 
			begin
				SET @pErrCode = 5;
				RAISERROR ('Missing wType Key', 16, 1);
			end
			else if (@pActionType ='U' and isnull(@sCheckRowID ,0)=0)
			begin
				SET @pErrCode = 6;
				RAISERROR ('Missing RowID when update', 16, 1);
			end
		
			-- Checking

			IF @pActionType = 'I' 
			begin
			
				if @sCheckType='SHIP_ROUTE'
				BEGIN
					Select 
						@sCheckExistCount=count(*) 
					from 
						dbo.mCRMTransport m
					inner join 
						#sDataSet s on s.wType=m.wType and s.wRefRID=m.wRefRID and s.wOptionRID=m.wOptionRID and s.wOption=m.wOption and s.wLineGrp=m.wLineGrp
					where
						m.wType=@sCheckType

					set @sCheckExistCount=isnull(@sCheckExistCount,0)
					if @sCheckExistCount>0
					begin
						SET @pErrCode = 7;
						RAISERROR ('Duplicated Record', 16, 1);
					end
				END
				else if @sCheckType='SHIP_TICKPRICE'
				BEGIN
					Select 
						@sCheckExistCount=count(*) 
					from 
						dbo.mCRMTransport m
					inner join 
						#sDataSet s on s.wType=m.wType and s.wRefRID=m.wRefRID and s.wOptionRID=m.wOptionRID and s.wLineGrp=m.wLineGrp
					where
						m.wType=@sCheckType

					set @sCheckExistCount=isnull(@sCheckExistCount,0)
					if @sCheckExistCount>0
					begin
						SET @pErrCode = 7;
						RAISERROR ('Duplicated Record', 16, 1);
					end
				END
			
			end
			else if @pActionType = 'U' 
			begin
			
				if @sCheckType='SHIP_ROUTE'
				BEGIN
					Select 
						@sCheckExistCount=count(*) 
					from 
						dbo.mCRMTransport m
					inner join 
						#sDataSet s on s.wType=m.wType and s.wRefRID=m.wRefRID and s.wOptionRID=m.wOptionRID and s.wOption=m.wOption and s.wLineGrp=m.wLineGrp
					where
						m.wType=@sCheckType
						and m.RowID<>@sCheckRowID

					set @sCheckExistCount=isnull(@sCheckExistCount,0)
					if @sCheckExistCount>0
					begin
						SET @pErrCode = 7;
						RAISERROR ('Duplicated Record', 16, 1);
					end
				END
				else if @sCheckType='SHIP_TICKPRICE'
				BEGIN
					Select 
						@sCheckExistCount=count(*) 
					from 
						dbo.mCRMTransport m
					inner join 
						#sDataSet s on s.wType=m.wType and s.wRefRID=m.wRefRID and s.wOptionRID=m.wOptionRID and s.wLineGrp=m.wLineGrp
					where
						m.wType=@sCheckType
						and m.RowID<>@sCheckRowID

					set @sCheckExistCount=isnull(@sCheckExistCount,0)
					if @sCheckExistCount>0
					begin
						SET @pErrCode = 7;
						RAISERROR ('Duplicated Record', 16, 1);
					end
				END
			end
			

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

			
				INSERT INTO 
						dbo.mCRMTransport (RowID, wType, wRefRID, wOptionRID, wOption, wCurrCode, wValue, wStatus, wLineGrp, wUpdBy, wUpdDt)				
					SELECT
	         			RowID, wType, wRefRID, wOptionRID, wOption, wCurrCode, wValue, wStatus, wLineGrp, wUpdBy, SYSDATETIME() as wUpdDt
					FROM
						#sDataSet


	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					h
	            SET            	
					wRefRID			= tmp.wRefRID,
					wOptionRID		= tmp.wOptionRID,
					wCurrCode		= tmp.wCurrCode,
					wValue			= tmp.wValue,
					wStatus			= tmp.wStatus,
					wLineGrp		= tmp.wLineGrp,
					wUpdBy			= tmp.wUpdBy,
					wUpdDt			= SYSDATETIME()
	            FROM
	            	dbo.mCRMTransport h 
	            INNER JOIN
	            	#sDataSet tmp ON h.RowID = tmp.RowID

	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
				declare @sIsTranExist char(1)				
				set @sIsTranExist ='N'	
				if @sCheckType='SHIP_ROUTE'
				begin
					if (Exists(Select RowID from dbo.mCRMTransport with (nolock) where wType='SHIP_TICKPRICE' and wRefRID IN (SELECT RowID FROM #sDataSet))	)
					begin
						set @sIsTranExist ='Y'	
					end
				end

				if @sIsTranExist ='Y'
				begin
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END
				ELSE
				BEGIN
					DELETE 
						dbo.mCRMTransport 
					WHERE 
						RowID IN (SELECT RowID FROM #sDataSet) 
						
				END
	        END
	
			-- Return RowID affected
			select	* from #sDataSet
			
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
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1)  AND @@trancount > 0 BEGIN		
				-- transaction created within this sp
	            ROLLBACK;
			END
	        -- Return RowID affected
			select	* from #sDataSet
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL 
			DROP TABLE #sDataSet				
	END