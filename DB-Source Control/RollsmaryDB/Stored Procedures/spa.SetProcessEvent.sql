SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [spa].[SetProcessEvent]
	(
		/*
			活動管理
		*/
		
	    @pXML_Event     XML,
		@pXML_EventDtl  XML,
		@pXML_EventGift XML,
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
	    	@sBeginTranCount		INT = 0,
	        @sDocHandle_Event		INT,
			@sDocHandle_EventDtl	INT,
			@sDocHandle_EventGift	INT,
			@sXMLStr				NVARCHAR(MAX)	= ''
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle_Event OUTPUT, @pXML_Event
		EXEC sp_xml_preparedocument @sDocHandle_EventDtl OUTPUT, @pXML_EventDtl
		EXEC sp_xml_preparedocument @sDocHandle_EventGift OUTPUT, @pXML_EventGift
	    
	    --  eEvent
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetProcessEvent
	    FROM OPENXML (@sDocHandle_Event, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wName NVARCHAR(100), wCurDateTime DATETIME2, wDeptRid BIGINT, wStartDate DATETIME2, wEndDate DATETIME2, wGiftExpireDt DATETIME2, wStatus CHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2
	    )		
	    
		-- eEventDtl
		SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetProcessEventDtl
	    FROM OPENXML (@sDocHandle_EventDtl, 'DataSet/Record', 1)
		WITH (
			tmpRowID BIGINT, RowID BIGINT, wCurDateTime DATETIME2, wEventRid BIGINT, wEventRuleRid BIGINT, wStatus CHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2, RecordState VARCHAR(1)
	    )	
		
		-- eEventGift
		SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetProcessEventGift
	    FROM OPENXML (@sDocHandle_EventGift, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCurDateTime DATETIME2, wEventDtlRid BIGINT, wGiftRid BIGINT, wValue NUMERIC(18,4), wQuantity INT, wUsedQuantity INT, wStatus CHAR(1), wIsVoid CHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2, RecordState VARCHAR(1)
	    )	

		--SELECT * FROM #sDataSet_SetProcessEvent
		--SELECT * FROM #sDataSet_SetProcessEventDtl
		--SELECT * FROM #sDataSet_SetProcessEventGift


		--------------------------------------------------------------------------------------------------------------------------------------------
		DECLARE @sRowID BIGINT
		
		DECLARE @sSetEvent_Rtn TABLE(
			RowID BIGINT
		)

		DECLARE @sSetEventDtl_Rtn TABLE (
			tmpRowID BIGINT,
	    	RowID		BIGINT
	    )

		DECLARE @sSetEventGift_Rtn TABLE (
	    	RowID		BIGINT
	    )
		--------------------------------------------------------------------------------------------------------------------------------------------
    
	    BEGIN TRY
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
				IF @pActionType = 'I' BEGIN
					
					INSERT INTO @sSetEvent_Rtn
					EXEC spa.SetEvent
						@pXML = @pXML_Event, -- xml
					    @pActionType = @pActionType, -- char(1)
					    @pMainCompNo = @pMainCompNo, -- int
					    @pNonceToken = '', -- varchar(64)
					    @pRtnTable = 'Y', -- char(1)
					    @pErrCode = @pErrCode, -- int
					    @pErrMsg = @pErrMsg -- nvarchar(200)
					
					SELECT TOP 1 @sRowID = RowID FROM @sSetEvent_Rtn

					UPDATE ds_dtl SET wEventRid = @sRowID FROM #sDataSet_SetProcessEventDtl ds_dtl

					---------------------------------------------------------------------------------------------------------------
					SET @sXMLStr = '';

					SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						tmpRowID , RowID , wCurDateTime , wEventRid , wEventRuleRid , wStatus , wUpdBy , wUpdDt , RecordState 
						FROM #sDataSet_SetProcessEventDtl FOR XML RAW('Record'), TYPE)
						FOR XML PATH('DataSet')
					)

					INSERT INTO @sSetEventDtl_Rtn
					EXEC spa.SetEventDtl
						@pXML = @sXMLStr, -- xml
					    @pMainCompNo = @pMainCompNo, -- int
					    @pNonceToken = '', -- varchar(64)
					    @pRtnTable = 'Y', -- char(1)
					    @pErrCode = @pErrCode, -- int
					    @pErrMsg = @pErrMsg -- nvarchar(200)
					
					--SELECT * FROM @sSetEventDtl_Rtn

					UPDATE ds_gift SET ds_gift.wEventDtlRid = rtn_dtl.RowID 
					FROM #sDataSet_SetProcessEventGift ds_gift 
					INNER JOIN @sSetEventDtl_Rtn rtn_dtl
					ON rtn_dtl.tmpRowID = ds_gift.wEventDtlRid

					---------------------------------------------------------------------------------------------------------------

					SET @sXMLStr = '';

					SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						RowID , wCurDateTime , wEventDtlRid , wGiftRid , wValue , wQuantity , wUsedQuantity , wStatus , wIsVoid , wUpdBy , wUpdDt , RecordState  
						FROM #sDataSet_SetProcessEventGift FOR XML RAW('Record'), TYPE)
						FOR XML PATH('DataSet')
					)
					
					INSERT INTO @sSetEventGift_Rtn
					EXEC spa.SetEventGift
						@pXML = @sXMLStr, -- xml
					    @pMainCompNo = @pMainCompNo, -- int
					    @pNonceToken = '', -- varchar(64)
					    @pRtnTable = 'Y', -- char(1)
					    @pErrCode = @pErrCode, -- int
					    @pErrMsg = @pErrMsg -- nvarchar(200)
					
					--SELECT * FROM @sSetEventGift_Rtn

					---------------------------------------------------------------------------------------------------------------

					--SELECT * FROM #sDataSet_SetProcessEvent
					--SELECT * FROM #sDataSet_SetProcessEventDtl
					--SELECT * FROM #sDataSet_SetProcessEventGift

				END	
				ELSE 
				IF @pActionType IN ('U','D') BEGIN

					PRINT '111'
					INSERT INTO @sSetEvent_Rtn
					EXEC spa.SetEvent
						@pXML = @pXML_Event, -- xml
					    @pActionType = @pActionType, -- char(1)
					    @pMainCompNo = @pMainCompNo, -- int
					    @pNonceToken = '', -- varchar(64)
					    @pRtnTable = 'Y', -- char(1)
					    @pErrCode = @pErrCode, -- int
					    @pErrMsg = @pErrMsg -- nvarchar(200)
					
					PRINT '222'
					SELECT TOP 1 @sRowID = RowID FROM #sDataSet_SetProcessEvent

					UPDATE ds_dtl SET wEventRid = @sRowID FROM #sDataSet_SetProcessEventDtl ds_dtl WHERE RecordState = 'I'

					-----------------------------------------------------------------------------------------------------------------
					SET @sXMLStr = '';

					SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						tmpRowID , RowID , wCurDateTime , wEventRid , wEventRuleRid , wStatus , wUpdBy , wUpdDt , RecordState 
						FROM #sDataSet_SetProcessEventDtl FOR XML RAW('Record'), TYPE)
						FOR XML PATH('DataSet')
					)

					INSERT INTO @sSetEventDtl_Rtn
					EXEC spa.SetEventDtl
						@pXML = @sXMLStr, -- xml
					    @pMainCompNo = @pMainCompNo, -- int
					    @pNonceToken = '', -- varchar(64)
					    @pRtnTable = 'Y', -- char(1)
					    @pErrCode = @pErrCode, -- int
					    @pErrMsg = @pErrMsg -- nvarchar(200)
					
					--SELECT * FROM @sSetEventDtl_Rtn

					UPDATE ds_gift SET ds_gift.wEventDtlRid = rtn_dtl.RowID 
					FROM #sDataSet_SetProcessEventGift ds_gift 
					INNER JOIN @sSetEventDtl_Rtn rtn_dtl
					ON rtn_dtl.tmpRowID = ds_gift.wEventDtlRid
					WHERE ds_gift.RecordState = 'I'

					-----------------------------------------------------------------------------------------------------------------

					SET @sXMLStr = '';

					SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						RowID , wCurDateTime , wEventDtlRid , wGiftRid , wValue , wQuantity , wUsedQuantity , wStatus , wIsVoid , wUpdBy , wUpdDt , RecordState  
						FROM #sDataSet_SetProcessEventGift FOR XML RAW('Record'), TYPE)
						FOR XML PATH('DataSet')
					)
					
					INSERT INTO @sSetEventGift_Rtn
					EXEC spa.SetEventGift
						@pXML = @sXMLStr, -- xml
					    @pMainCompNo = @pMainCompNo, -- int
					    @pNonceToken = '', -- varchar(64)
					    @pRtnTable = 'Y', -- char(1)
					    @pErrCode = @pErrCode, -- int
					    @pErrMsg = @pErrMsg -- nvarchar(200)
					
					--SELECT * FROM @sSetEventGift_Rtn

					---------------------------------------------------------------------------------------------------------------

					--SELECT * FROM #sDataSet_SetProcessEvent
					--SELECT * FROM #sDataSet_SetProcessEventDtl
					--SELECT * FROM #sDataSet_SetProcessEventGift


				END
							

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
	

		EXEC sp_xml_removedocument @sDocHandle_Event
		EXEC sp_xml_removedocument @sDocHandle_EventDtl 
		EXEC sp_xml_removedocument @sDocHandle_EventGift 
	END
GO
