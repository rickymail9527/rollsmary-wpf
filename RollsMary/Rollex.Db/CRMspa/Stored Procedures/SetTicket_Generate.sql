


CREATE PROCEDURE [CRMspa].[SetTicket_Generate]
	/*
		--  CRM > 票務管理 -> 船票紀錄(Generate)
		--------------------------------------------
		-- Generate in Batch
		--------------------------------------------
		declare @pXML XML
		declare @pErrCode int
		declare @pErrMsg nvarchar(200)
		set @pXML='
		<DataSet>
  <Record wRowNum="0" RowID="0" wBatchNo="" wType="SHIP" wCounterRID="99000000010008" wIssueLocation="LOCAL" wExchangeBy="COUPON" wTickTypeRID="141" wTickRouteRID="10000000010000" wCurrCode="HKD" wPrice="100" wPrefix="X" wStartNo="1" wEndNo="10" wExpireDate="2099-12-31 00:00:00.000000" wCreateBy="100000010010" wCreateDt="0001-01-01 00:00:00.000000" wStatus="A" wLineGrp="" wUpdBy="100000010010" wUpdDt="0001-01-01 00:00:00.000000" />
</DataSet>'
		set @pErrCode=0
		set @pErrMsg =''
		exec CRMspa.SetTicket_Generate @pXML, 'I', 10, '2321321321', @pErrCode output , @pErrMsg output
		select @pErrCode , @pErrMsg
		
		-----------------------------
		-- Delete by Batch No.
		--------------------------------
		declare @pXML XML
		declare @pErrCode int
		declare @pErrMsg nvarchar(200)
		set @pXML='
		<DataSet>
		  <Record	RowID="0" wType="SHIP" wCounterRID="99000000010008" wIssueLocation="LOCAL" 
					wTickTypeRID="138" wTickRouteRID="-1" wBatchNo="201608090948351662968"
					wExchangeBy="COUPON" wCurrCode="HKD" wPrice="200" wStatus="A" wLineGrp="" wPrefix="F" wStartNo="1" wEndNo="10"
					wExpireDate="2017-12-31" wCreateBy="100000010010" wCreateDt="2016-08-08" wUpdBy="100000010010" wUpdDt="2016-08-08" />
		</DataSet>'
		set @pErrCode=0
		set @pErrMsg =''
		exec CRMspa.SetTicket_Generate @pXML, 'D', 10, '2321321321', @pErrCode output , @pErrMsg output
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
	        @sThisTableName			VARCHAR(50) = 'eCRMTicket', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	  
	    -- dbml	
		/*	
	   DECLARE @sReturnRowID TABLE (
			wRowNum			bigint			not null,
			RowID			bigint			NOT NULL,
			wBatchNo		varchar(25)		NOT NULL,			
			wType			varchar(10)		NOT NULL, 
			wCounterRID		bigint			NOT NULL, 
			wIssueLocation	varchar(5)		NOT NULL, 
			wExchangeBy		varchar(10)		NOT NULL, 
			wTickTypeRID	bigint			NOT NULL, 
			wTickRouteRID	bigint			NOT NULL,
			wCurrCode		varchar(3)		NOT NULL,  
			wPrice			numeric(18,4)	NOT NULL,  
			wPrefix			varchar(2)		NOT NULL,
			wStartNo		bigint			NOT NULL,
			wEndNo			bigint			NOT NULL,
			wExpireDate		datetime2(7)	NOT NULL,
			wCreateBy		bigint			NOT NULL,  
			wCreateDt		datetime2(7)	NOT NULL,
			wStatus			char(1)			NOT NULL,   
			wLineGrp		nvarchar(10)	NOT NULL,  
			wUpdBy			bigint			NOT NULL,  
			wUpdDt			datetime2(7)	NOT NULL  
	    )
		SELECT * FROM @sReturnRowID; RETURN
		*/

		Create Table #sCRMTicket
		(	
			wRowNum			bigint not null,
			RowID			bigint NOT NULL,
			wBatchNo		varchar(25) NOT NULL,
			wType			varchar(10) NOT NULL,
			wCounterRID		bigint NOT NULL,
			wIssueLocation	varchar(5) NOT NULL,
			wExchangeBy		varchar(10) NOT NULL,
			wTickTypeRID	bigint NOT NULL,
			wTickRouteRID	bigint NOT NULL,
			wCurrCode		varchar(3) NOT NULL,
			wPrice			numeric(18, 4) NOT NULL,
			wTicketNo		varchar(10) NOT NULL,			
			wExpireDate		datetime2(7) NOT NULL,
			wStatus			char(1) NOT NULL,
			wSettleRID		bigint NOT NULL,
			wCreateBy		bigint NOT NULL,
			wCreateDt		datetime2(7) NOT NULL,
			wLineGrp		nvarchar(10) NOT NULL,
			wUpdBy			bigint NOT NULL,
			wUpdDt			datetime2(7) NOT NULL
		)

		    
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
				RowID			bigint,
				wBatchNo		varchar(25),
				wType			varchar(10),
				wCounterRID		bigint,
				wIssueLocation	varchar(5),
				wExchangeBy		varchar(10),
				wTickTypeRID	bigint,
				wTickRouteRID	bigint,
				wCurrCode		varchar(3),
				wPrice			numeric(18,4),
				wPrefix			varchar(2),
				wStartNo		bigint,
				wEndNo			bigint,
				wExpireDate		datetime2(7),
				wCreateBy		bigint,
				wCreateDt		datetime2(7),
				wStatus			char(1),
				wLineGrp		nvarchar(10),
				wUpdBy			bigint,
				wUpdDt			datetime2(7)
			)	    
		

		BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking				
			declare @sCheckType VARCHAR(15)
			declare @sCheckExistCount int
			declare @sCheckRowID bigint
			declare @sBatchNo varchar(25)
		
			-- Generate Records and Checking
			IF @pActionType = 'I' 
			begin	
				declare @sStartNo bigint
				declare @sEndNo bigint
				declare @sDigit int				
				declare @sRowNum bigint	
				Select Top 1 @sCheckType=wType, @sStartNo=wStartNo, @sEndNo=wEndNo from #sDataSet		
				set @sBatchNo=replace(replace(replace(replace(convert(varchar(30), SYSDATETIME(), 126),'-',''),'T', ''),':',''),'.','')
				if @sCheckType='SHIP'
				BEGIN
					
					set @sDigit=6		--len(cast(@sEndNo as varchar))
					set @sRowNum =1	
					WHILE @sStartNo <= @sEndNo
					BEGIN
						insert into #sCRMTicket (wRowNum, RowID, wBatchNo, wType, wCounterRID, wIssueLocation, wExchangeBy, wTickTypeRID, wTickRouteRID, wCurrCode, wPrice, 
								    wTicketNo, 
									wExpireDate, wStatus, wSettleRID, wCreateBy, wCreateDt, wLineGrp, wUpdBy,wUpdDt)
						Select @sRowNum, RowID, @sBatchNo as wBatchNo, wType, wCounterRID, wIssueLocation, wExchangeBy, wTickTypeRID, wTickRouteRID, wCurrCode, wPrice, 
								   wPrefix+dbo.fnFillZero(@sStartNo, @sDigit) as wTicketNo, 
									wExpireDate, wStatus, -1 as wSettleRID, wCreateBy, wCreateDt, wLineGrp, wUpdBy, wUpdDt
						 from #sDataSet
						set @sStartNo=@sStartNo+1
						set @sRowNum=@sRowNum + 1
					END   
					--Select * from #sCRMTicket order by wRowNum
					
					Select 
						@sCheckExistCount=count(*) 
					from 
						dbo.eCRMTicket e
					inner join 
						#sCRMTicket s on s.wType=e.wType and s.wTicketNo=e.wTicketNo
					where
						s.wType=@sCheckType
						and e.wStatus='A'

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
				
				
				UPDATE #sCRMTicket SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sCRMTicket
				
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sCRMTicket SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END 
				--
				UPDATE #sCRMTicket set	wCreateDt=SYSDATETIME(), 
										wUpdDt =SYSDATETIME() 					
				
				INSERT INTO 
						dbo.eCRMTicket (RowID, wBatchNo, wType, wCounterRID, wIssueLocation, wExchangeBy, wTickTypeRID, wTickRouteRID, wCurrCode, wPrice, wTicketNo, wExpireDate, 
							 wStatus, wSettleRID, wCreateBy, wCreateDt, wLineGrp, wUpdBy, wUpdDt)				
					SELECT
	         			RowID, wBatchNo, wType, wCounterRID, wIssueLocation, wExchangeBy, wTickTypeRID, wTickRouteRID, wCurrCode, wPrice, wTicketNo, wExpireDate, 
                         wStatus, wSettleRID, wCreateBy, wCreateDt, wLineGrp, wUpdBy, wUpdDt
					FROM
						#sCRMTicket
				
	        END
	   --     ELSE IF @pActionType = 'U' BEGIN
	   --     	-- Comment field(s) not allow to update
	   --     	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				--UPDATE 
				--	h
	   --         SET            	
				--	wRefRID			= tmp.wRefRID,
				--	wOptionRID		= tmp.wOptionRID,
				--	wCurrCode		= tmp.wCurrCode,
				--	wValue			= tmp.wValue,
				--	wStatus			= tmp.wStatus,
				--	wLineGrp		= tmp.wLineGrp,
				--	wUpdBy			= tmp.wUpdBy,
				--	wUpdDt			= SYSDATETIME()
	   --         FROM
	   --         	dbo.mCRMTransport h 
	   --         INNER JOIN
	   --         	#sDataSet tmp ON h.RowID = tmp.RowID

	   --     END
	        ELSE IF @pActionType = 'D' BEGIN
	        	
	        	-- Delete is not allowed for many transaction tables
				declare @sIsTranExist char(1)				
				set @sIsTranExist ='N'	
				Select Top 1 @sCheckType=wType, @sBatchNo=wBatchNo from #sDataSet
				if @sCheckType='SHIP'
				begin
					if (Exists(Select RowID from dbo.eCRMTicket with (nolock) where wType='SHIP' and wStatus ='S' and wBatchNo =@sBatchNo))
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
						dbo.eCRMTicket 
					WHERE 
						wBatchNo=@sBatchNo
						
				END
	        END
	
			-- Return RowID affected
			select	* from #sDataSet
			
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
				--ROLLBACK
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
		IF OBJECT_ID('tempdb..#sCRMTicket') IS NOT NULL 
			DROP TABLE #sCRMTicket						
	END