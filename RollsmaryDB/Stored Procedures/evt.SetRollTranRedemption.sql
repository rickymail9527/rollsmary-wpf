SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [evt].[SetRollTranRedemption]
	(
		/*
			禮品管理
		*/
		
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eRollTranRedemption', -- For RowID
	    	@sBeginTranCount		INT = 0,
			@sLoopStart				INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sNow					datetime2 = dbo.fnUTC8Now()
	        
	 --   DECLARE @sReturnRowID TABLE (
	 --   	RowID		BIGINT
	 --   )

		--SELECT * FROM @sReturnRowID
		--RETURN
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mGift
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetRollTranRedemption
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCurDateTime datetime2(7),wAgentCodeIn varchar(14),wCompNo int,wDate Date,wRollTranRID bigint,
			wRollingKey numeric(22,4),wRolling numeric(22,4),wRollingRatio numeric(12,4),wIsOverdueHoldComm char(1),
			wUpdBy bigint,wUpdDt datetime2(7), wIsOverdue char(1), wIsPenalty char(1), RecordState VARCHAR(1)
	    )		
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetRollTranRedemption))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetRollTranRedemption WHERE wRowNum = @sLoopStart) = 'I' BEGIN
				
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
				
						INSERT INTO 
							[evt].[eRollTranRedemption](RowID, wCurDateTime, wAgentCodeIn, wCompNo, wDate, wRollTranRID,
							wRollingKey, wRolling, wRollingRatio, wIsOverdueHoldComm, wUpdBy, wUpdDt, wIsOverdue, wIsPenalty)
						SELECT
	            			-- Can use dbo.fnGetAllFieldNameInTable('mGift','','N','N','N','') to get below string
							@sRowID, ISNULL(wCurDateTime,@sNow), wAgentCodeIn, wCompNo, wDate, wRollTranRID,
							wRollingKey, wRolling, wRollingRatio, wIsOverdueHoldComm, wUpdBy, ISNULL(wUpdDt,@sNow), wIsOverdue, wIsPenalty
						FROM
							#sDataSet_SetRollTranRedemption
						WHERE 
							wRowNum = @sLoopStart

						--UPDATE srtr SET 
						--	RowID = @sRowID
						--FROM 
						--	#sDataSet_SetRollTranRedemption
						--WHERE 
						--	wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetRollTranRedemption where wRowNum = @sLoopStart) = 'U' BEGIN

						UPDATE 
							ct
						SET
							RowID = tmp.RowID, 
							wCurDateTime = tmp.wCurDateTime, 
							wAgentCodeIn = tmp.wAgentCodeIn, 
							wCompNo = tmp.wCompNo, 
							wDate = tmp.wDate, 
							wRollTranRID = tmp.wRollTranRID,
							wRollingKey = tmp.wRollingKey, 
							wRolling = tmp.wRolling, 
							wRollingRatio = tmp.wRollingRatio, 
							wIsOverdueHoldComm = tmp.wIsOverdueHoldComm, 
							wUpdBy = tmp.wUpdBy, 
							wUpdDt = @sNow,
							wIsOverdue = tmp.wIsOverdue,
							wIsPenalty = tmp.wIsPenalty
						FROM
	            			[evt].[eRollTranRedemption] ct 
						INNER JOIN
	            			#sDataSet_SetRollTranRedemption tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart


					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetRollTranRedemption where wRowNum = @sLoopStart) = 'D' BEGIN

						--Delete mean update wExpireDate to now

						UPDATE 
							ct
						SET
							wStatus = 'T', wUpdBy = tmp.wUpdBy, wUpdDt = @sNow					
						FROM
	            			[evt].[eRollTranRedemption] ct 
						INNER JOIN
	            			#sDataSet_SetRollTranRedemption tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart  

					END

					Set @sLoopStart = @sLoopStart + 1
			END

				
			-- Return RowID affected
            SELECT  RowID = RowID
            FROM    #sDataSet_SetRollTranRedemption;
 				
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
