SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****31- mBank ****/
	 CREATE PROCEDURE [spa].[SetIOUPenaltyAgentDtlTran]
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
	        @sThisTableName			VARCHAR(50) = 'eIOUPenaltyAgentDtlTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mBank
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetIOUPenaltyAgentDtlTran
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			wPenaltyRID bigint,
			wPenaltyDtlRID bigint,
			wPenaltySettleRID bigint,
			wAgentCodeIn varchar(14) ,
			wCurDateTime datetime2(7) ,
			wFreezeRate numeric(12, 6) ,
			wCurrCode varchar(3) ,
			wFxRate numeric(12, 6) ,
			wAmount numeric(18, 4) ,
			wAmountHKD numeric(18, 4) ,
			wType varchar(3) ,
			wStatus char(1),
			wTotSettleAmt numeric(18, 4),
			wTotSettleAmtHKD numeric(18, 4) ,
			wUpdBy bigint ,
			wUpdDt datetime2(7) ,
			wAdjRowID BIGINT
			,wFreezeDtlRID BIGINT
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

				-- Update wToSetAmt
				IF ((SELECT COUNT(1) FROM #sDataSet_SetIOUPenaltyAgentDtlTran WHERE wType = 'ADJ') > 0)
				BEGIN
					
					--Check Over Return
					IF ((SELECT COUNT(1) 
					FROM dbo.eIOUPenaltyAgentDtlTran iouagd 
					INNER JOIN #sDataSet_SetIOUPenaltyAgentDtlTran ds
					ON iouagd.wPenaltyRID = ds.wPenaltyRID
					AND iouagd.wPenaltyDtlRID = ds.wPenaltyDtlRID
					AND iouagd.wAgentCodeIn = ds.wAgentCodeIn
					AND iouagd.wType <> 'ADJ'
					AND iouagd.RowID = ds.wAdjRowID
					WHERE iouagd.wAmount < (iouagd.wTotSettleAmt + ds.wAmount)) > 1)
					BEGIN
						SET @pErrCode = 10013001
;
						RAISERROR (N'還息金額過大 SetIOUPenaltyAgentDtlTran', 16, 1);
					END 

					UPDATE iouagd SET 
					iouagd.wTotSettleAmt = iouagd.wTotSettleAmt + ds.wAmount
					, iouagd.wTotSettleAmtHKD = (iouagd.wTotSettleAmt + ds.wAmount) * iouagd.wFxRate
					, iouagd.wStatus = CASE WHEN iouagd.wAmount = (iouagd.wTotSettleAmt + ds.wAmount) THEN 'C' ELSE 'O' END 
					FROM dbo.eIOUPenaltyAgentDtlTran iouagd 
					INNER JOIN #sDataSet_SetIOUPenaltyAgentDtlTran ds
					ON iouagd.wPenaltyRID = ds.wPenaltyRID
					AND iouagd.wPenaltyDtlRID = ds.wPenaltyDtlRID
					AND iouagd.wAgentCodeIn = ds.wAgentCodeIn
					AND iouagd.wType <> 'ADJ'
					AND iouagd.RowID = ds.wAdjRowID

				END

				-- Set RowID by Sequence
				UPDATE #sDataSet_SetIOUPenaltyAgentDtlTran SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetIOUPenaltyAgentDtlTran
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_SetIOUPenaltyAgentDtlTran SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenaltyAgentDtlTran
				INSERT INTO 
					[dbo].[eIOUPenaltyAgentDtlTran](RowID,wPenaltyRID,wPenaltyDtlRID,wPenaltySettleRID,wAgentCodeIn,
								wCurDateTime,wFreezeRate,wCurrCode,wFxRate,wAmount,
								wAmountHKD,wType,wStatus, wTotSettleAmt, wTotSettleAmtHKD, wUpdBy,wUpdDt, wFreezeDtlRID
								)
				SELECT
					RowID,wPenaltyRID, wPenaltyDtlRID,wPenaltySettleRID,wAgentCodeIn,
								wCurDateTime,wFreezeRate,wCurrCode,wFxRate,round(wAmount,0,1),
								round(wAmount,0,1) * wFxRate ,wType,wStatus, wTotSettleAmt, wTotSettleAmtHKD,wUpdBy,wUpdDt, wFreezeDtlRID
				FROM
					#sDataSet_SetIOUPenaltyAgentDtlTran
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenaltyAgentDtlTran','','N','N','Y','tmp') to get below string
					wPenaltyRID = tmp.wPenaltyRID,
				wPenaltyDtlRID = tmp.wPenaltyDtlRID,wPenaltySettleRID = tmp.wPenaltySettleRID,wAgentCodeIn = tmp.wAgentCodeIn,wCurDateTime = tmp.wCurDateTime,wFreezeRate = tmp.wFreezeRate,
	                    wCurrCode = tmp.wCurrCode,wFxRate = tmp.wFxRate, wAmount = round(tmp.wAmount,0,1), wAmountHKD = round(tmp.wAmount,0,1) * tmp.wFxRate, wType = tmp.wType, 
						wStatus = tmp.wStatus, wTotSettleAmt = tmp.wTotSettleAmt, wTotSettleAmtHKD = tmp.wTotSettleAmtHKD,
						wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt, wFreezeDtlRID = tmp.wFreezeDtlRID
	            FROM
	            	[dbo].[eIOUPenaltyAgentDtlTran] ct 
	            INNER JOIN
	            	#sDataSet_SetIOUPenaltyAgentDtlTran tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN

				UPDATE ds SET ds.wPenaltyRID = iouagd.wPenaltyRID 
				,ds.wPenaltyDtlRID = iouagd.wPenaltyDtlRID
				,ds.wAgentCodeIn = iouagd.wAgentCodeIn
				,ds.wType = iouagd.wType
				,ds.wAmount =iouagd.wAmount
				FROM #sDataSet_SetIOUPenaltyAgentDtlTran ds
				INNER JOIN dbo.eIOUPenaltyAgentDtlTran iouagd 
				ON ds.RowID = iouagd .RowID

				-- Update wToSetAmt
				IF ((SELECT COUNT(1) FROM #sDataSet_SetIOUPenaltyAgentDtlTran WHERE wType = 'ADJ') > 0)
				BEGIN
					UPDATE iouagd SET
					iouagd.wTotSettleAmt = iouagd.wTotSettleAmt - ds.wAmount
					, iouagd.wTotSettleAmtHKD = (iouagd.wTotSettleAmt - ds.wAmount) * iouagd.wFxRate
					, iouagd.wStatus = CASE WHEN iouagd.wAmount = (iouagd.wTotSettleAmt - ds.wAmount) THEN 'C' ELSE 'O' END 
					FROM dbo.eIOUPenaltyAgentDtlTran iouagd 
					INNER JOIN #sDataSet_SetIOUPenaltyAgentDtlTran ds
					ON iouagd.wPenaltyRID = ds.wPenaltyRID
					AND iouagd.wPenaltyDtlRID = ds.wPenaltyDtlRID
					AND iouagd.wAgentCodeIn = ds.wAgentCodeIn
					AND iouagd.wFreezeDtlRID = ds.wFreezeDtlRID
					AND iouagd.wType <> 'ADJ'
				END

	        	DELETE [dbo].[eIOUPenaltyAgentDtlTran] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetIOUPenaltyAgentDtlTran);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	   --         SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet_SetIOUPenaltyAgentDtlTran
	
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
