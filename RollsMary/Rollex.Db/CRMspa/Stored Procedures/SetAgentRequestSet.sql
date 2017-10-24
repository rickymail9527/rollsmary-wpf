

CREATE PROCEDURE [CRMspa].[SetAgentRequestSet]
	/*
		declare @pXML XML
		set @pXML=''
		exec CRMspa.SetAgentRequestSet @pXML, 'I', 0, 'Token23123', 0 , ''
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
	        @sThisTableName			VARCHAR(50) = 'mCRMAgentRequestSet', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
		/*
	    -- dbml
	    DECLARE @sReturnRowID TABLE (
				 RowID bigint not null, 
				 wAgentCodeIn varchar(14)  not null, 
				 wIsAppointmentAlert char(1) not null, 
				 wIsJoinEventAlert char(1) not null, 
				 wIsDOBAlert char(1)  not null, 
				 wIsEntertainmentAlert char(1) not null, 
				 wIsBenefitAlert char(1) not null, 
				 wIsPerformanceRpt char(1) not null, 
                 wIsConsumptionRpt char(1) not null, 
				 wIsRepaymentStatus char(1) not null, 
				 wOther nvarchar(100) not null, 				
				 wIsDinnerPartyByAgent  char(1) not null, 
				 wIsDinnerPartyByComp char(1) not null, 				
				 wIsGiftByAgent char(1) not null, 
				 wIsGiftByComp char(1) not null, 
                 wIsEventInvitation char(1) not null, 
				 wIs24HrsAssistant char(1) not null, 
				 wIsLimoService char(1) not null, 
				 wOtherService nvarchar(100) not null, 
				 wSpecAgentCodeIn varchar(14) not null, 			
				 wIsSpecDinnerPartyByAgent char(1) not null, 
                 wIsSpecDinnerPartyByComp char(1) not null, 				
				 wIsSpecGiftByAgent char(1) not null, 
				 wIsSpecGiftByComp char(1) not null, 
				 wIsSpecEventInvitation char(1) not null, 
				 wIsSpec24HrsAssistant char(1) not null, 
				 wIsSpecLimoService char(1) not null, 
                 wSpecOther nvarchar(100) not null, 
				 wIsEmail  char(1) not null, 
				 wIsPhone char(1) not null, 
				 wIsWeChat char(1) not null, 
				 wIsSMS char(1) not null, 
				 wOtherContactMethod nvarchar(100) not null, 			 
				 wUpdBy bigint not null, 
				 wUpdDt datetime2(7) not null
	    )
		SELECT * FROM @sReturnRowID; RETURN
		*/
		    
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mCRMAgentRequestSet
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				 RowID bigint, 
				 wAgentCodeIn varchar(14), 
				 wIsAppointmentAlert char(1), 
				 wIsJoinEventAlert char(1), 
				 wIsDOBAlert char(1), 
				 wIsEntertainmentAlert char(1), 
				 wIsBenefitAlert char(1), 
				 wIsPerformanceRpt char(1), 
                 wIsConsumptionRpt char(1), 
				 wIsRepaymentStatus char(1), 
				 wOther nvarchar(100), 				
				 wIsDinnerPartyByAgent  char(1), 
				 wIsDinnerPartyByComp char(1), 				
				 wIsGiftByAgent char(1), 
				 wIsGiftByComp char(1), 
                 wIsEventInvitation char(1), 
				 wIs24HrsAssistant char(1), 
				 wIsLimoService char(1), 
				 wOtherService nvarchar(100), 
				 wSpecAgentCodeIn varchar(14), 			
				 wIsSpecDinnerPartyByAgent char(1), 
                 wIsSpecDinnerPartyByComp char(1), 			
				 wIsSpecGiftByAgent char(1), 
				 wIsSpecGiftByComp char(1), 
				 wIsSpecEventInvitation char(1), 
				 wIsSpec24HrsAssistant char(1), 
				 wIsSpecLimoService char(1), 
                 wSpecOther nvarchar(100), 
				 wIsEmail  char(1), 
				 wIsPhone char(1), 
				 wIsWeChat char(1), 
				 wIsSMS char(1), 
				 wOtherContactMethod nvarchar(100), 				 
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
				
				--Remove the Old Setting
				delete 
				from 
					dbo.mCRMAgentRequestSet
				where 
					wAgentCodeIn in (Select wAgentCodeIn from #sDataSet)

				-- Gen RowID
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    	
					        
				-- Insert
				INSERT INTO 
					dbo.mCRMAgentRequestSet (RowID, wAgentCodeIn, wIsAppointmentAlert, wIsJoinEventAlert, wIsDOBAlert, wIsEntertainmentAlert, wIsBenefitAlert, wIsPerformanceRpt, 
                         wIsConsumptionRpt, wIsRepaymentStatus, wOther, wIsDinnerPartyByAgent, wIsDinnerPartyByComp, wIsGiftByAgent, wIsGiftByComp, 
                         wIsEventInvitation, wIs24HrsAssistant, wIsLimoService, wOtherService, wSpecAgentCodeIn, wIsSpecDinnerPartyByAgent, 
                         wIsSpecDinnerPartyByComp, wIsSpecGiftByAgent, wIsSpecGiftByComp, wIsSpecEventInvitation, wIsSpec24HrsAssistant, wIsSpecLimoService, 
                         wSpecOther, wIsEmail, wIsPhone, wIsWeChat, wIsSMS, wOtherContactMethod, wUpdBy, wUpdDt)
				SELECT
	         		 RowID, wAgentCodeIn, wIsAppointmentAlert, wIsJoinEventAlert, wIsDOBAlert, wIsEntertainmentAlert, wIsBenefitAlert, wIsPerformanceRpt, 
                         wIsConsumptionRpt, wIsRepaymentStatus, wOther, wIsDinnerPartyByAgent, wIsDinnerPartyByComp, wIsGiftByAgent, wIsGiftByComp, 
                         wIsEventInvitation, wIs24HrsAssistant, wIsLimoService, wOtherService, wSpecAgentCodeIn, wIsSpecDinnerPartyByAgent, 
                         wIsSpecDinnerPartyByComp, wIsSpecGiftByAgent, wIsSpecGiftByComp, wIsSpecEventInvitation, wIsSpec24HrsAssistant, wIsSpecLimoService, 
                         wSpecOther, wIsEmail, wIsPhone, wIsWeChat, wIsSMS, wOtherContactMethod, wUpdBy, SYSDATETIME()
				FROM
					#sDataSet
	        END			
	        ELSE IF @pActionType = 'U' BEGIN
	        	UPDATE 
					h
	            SET				
					 wAgentCodeIn= tmp.wAgentCodeIn, 
					 wIsAppointmentAlert= tmp.wIsAppointmentAlert, 
					 wIsJoinEventAlert= tmp.wIsJoinEventAlert, 
					 wIsDOBAlert= tmp.wIsDOBAlert, 
					 wIsEntertainmentAlert= tmp.wIsEntertainmentAlert, 
					 wIsBenefitAlert= tmp.wIsBenefitAlert, 
					 wIsPerformanceRpt= tmp.wIsPerformanceRpt, 
                     wIsConsumptionRpt= tmp.wIsConsumptionRpt, 
					 wIsRepaymentStatus= tmp.wIsRepaymentStatus, 
					 wOther= tmp.wOther, 
					 wIsDinnerPartyByAgent= tmp.wIsDinnerPartyByAgent, 
					 wIsDinnerPartyByComp= tmp.wIsDinnerPartyByComp, 
					 wIsGiftByAgent= tmp.wIsGiftByAgent, 
					 wIsGiftByComp= tmp.wIsGiftByComp, 
                     wIsEventInvitation= tmp.wIsEventInvitation, 
					 wIs24HrsAssistant= tmp.wIs24HrsAssistant, 
					 wIsLimoService= tmp.wIsLimoService, 
					 wOtherService= tmp.wOtherService, 
					 wSpecAgentCodeIn= tmp.wSpecAgentCodeIn, 
					 wIsSpecDinnerPartyByAgent= tmp.wIsSpecDinnerPartyByAgent, 
                     wIsSpecDinnerPartyByComp= tmp.wIsSpecDinnerPartyByComp, 
					 wIsSpecGiftByAgent= tmp.wIsSpecGiftByAgent, 
					 wIsSpecGiftByComp= tmp.wIsSpecGiftByComp, 
					 wIsSpecEventInvitation= tmp.wIsSpecEventInvitation, 
					 wIsSpec24HrsAssistant= tmp.wIsSpec24HrsAssistant, 
					 wIsSpecLimoService= tmp.wIsSpecLimoService, 
                     wSpecOther= tmp.wSpecOther, 
					 wIsEmail= tmp.wIsEmail, 
					 wIsPhone= tmp.wIsPhone, 
					 wIsWeChat= tmp.wIsWeChat, 
					 wIsSMS= tmp.wIsSMS, 
					 wOtherContactMethod= tmp.wOtherContactMethod, 
					 wUpdBy= tmp.wUpdBy, 
					 wUpdDt =SYSDATETIME()					
	            FROM
	            	dbo.mCRMAgentRequestSet h 
	            INNER JOIN
	            	#sDataSet tmp ON h.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
				DELETE dbo.mCRMAgentRequestSet WHERE RowID IN (SELECT RowID FROM #sDataSet);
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