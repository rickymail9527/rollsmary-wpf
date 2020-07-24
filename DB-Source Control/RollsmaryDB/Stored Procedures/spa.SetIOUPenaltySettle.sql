SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****24- eIOUPenaltySettle ****/
	 CREATE PROCEDURE [spa].[SetIOUPenaltySettle]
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
	        @sThisTableName			VARCHAR(50) = 'eIOUPenaltySettle', -- For RowID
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
	    
	    --  eIOUPenaltySettle
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetIOUPenaltySettle
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wPenaltyRID bigint,wSettleRID bigint,
	                    wCurrCode varchar(3),wFxRate numeric(12, 6),wAmount numeric(18, 4),wAmountHKD numeric(18, 4),wType varchar(3),
	                    wUpdBy bigint,wUpdDt datetime2(7),wSettleInstantTranNo varchar(20),wMType varchar(10),wAmountOrg numeric(18, 4)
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
				UPDATE #sDataSet_SetIOUPenaltySettle SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetIOUPenaltySettle
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_SetIOUPenaltySettle SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenaltySettle
				INSERT INTO 
					[dbo].[eIOUPenaltySettle](RowID,wCompNo,wCageCodeIn,wPenaltyRID,wSettleRID,
	                    wCurrCode,wFxRate,wAmount,wAmountHKD,wType,
	                    wUpdBy,wUpdDt,wSettleInstantTranNo,wMType,wAmountOrg)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenaltySettle','','N','N','N','') to get below string
						RowID,wCompNo,wCageCodeIn,wPenaltyRID,wSettleRID,
	                    wCurrCode,wFxRate,wAmount,wAmountHKD,wType,
	                    wUpdBy,wUpdDt,wSettleInstantTranNo,wMType,wAmountOrg
				FROM
					#sDataSet_SetIOUPenaltySettle

				--------------------------------------------------------------------------------------------------------------
				--Update eIOUPenalty
				DECLARE @sXMLStr VARCHAR(MAX) = '',
				@sRtnXML XML

				SET @sXMLStr = (
				SELECT 
				ioup.RowID
				,ioup.wCompNo
				,ioup.wCageCodeIn
				,ioup.wDate
				,ioup.wShift
				,ioup.wCurDateTime
				,ioup.wPeriodCodeIn
				,ioup.wTranNo
				,ioup.wAgentCodeIn
				,ioup.wInAmt
				,ioup.wOutAmt
				,ioup.wSettleTranNo
				,ioup.wTotSettleAmt + ds.wAmount AS wTotSettleAmt
				,ioup.wItemType
				,ioup.wRemark
				,ioup.wUpdBy
				,ioup.wUpdDt
				,ioup.wRefNo
				,ioup.wIOURid
				,ioup.wCreateDate
				,ioup.wAmount
				,ioup.wCreditDays
				,ioup.wPenaltyStartDate
				,ioup.wBFRemain
				,ioup.wRtnAmt
				,ioup.wRtnDate
				,ioup.wPenaltyDays
				,ioup.wPenaltyRate
				,ioup.wCurPenalty
				,ioup.wRemainAmt
				,ioup.wDisable_Permanent
				,ioup.wDisable_Current
				,CASE WHEN ioup.wTotSettleAmt + ds.wAmount = ioup.wInAmt THEN 'C' ELSE 'O' END AS wStatus
				,ioup.wActionType
				,ioup.wLastSettleDate
				,ioup.wPenaltyRID
				,ioup.wSystem
				,ioup.wYearMth
				,ioup.wLastGenDate
				,ioup.wSettleInstantTranNo
				,ioup.wMType
				,ioup.wSettleType
				,ioup.wCurrCode
				,ioup.wFxRate
				,ioup.wInAmtHKD
				,ioup.wOutAmtHKD
				,ioup.wTotSettleAmtHKD + (ds.wAmount * ioup.wFxRate) AS wTotSettleAmtHKD
				,ioup.wAmountHKD
				,ioup.wBFRemainHKD
				,ioup.wRtnAmtHKD
				,ioup.wCurPenaltyHKD
				,ioup.wRemainAmtHKD
				,ioup.wGuid

				FROM dbo.eIOUPenalty ioup 
				INNER JOIN #sDataSet_SetIOUPenaltySettle ds
				ON ioup.RowID = ds.wPenaltyRID
				FOR XML RAW('Record'), ROOT('DataSet') )
			
				EXEC [spa].[SetIOUPenalty] @sXMLStr, 'U', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRtnXML OUTPUT
				--------------------------------------------------------------------------------------------------------------
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenaltySettle','','N','N','Y','tmp') to get below string
						wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wPenaltyRID = tmp.wPenaltyRID,wSettleRID = tmp.wSettleRID,wCurrCode = tmp.wCurrCode,
	                    wFxRate = tmp.wFxRate,wAmount = tmp.wAmount,wAmountHKD = tmp.wAmountHKD,wType = tmp.wType,wUpdBy = tmp.wUpdBy,
	                    wUpdDt = tmp.wUpdDt,wSettleInstantTranNo = tmp.wSettleInstantTranNo,wMType = tmp.wMType,wAmountOrg = tmp.wAmountOrg
	            FROM
	            	[dbo].[eIOUPenaltySettle] ct 
	            INNER JOIN
	            	#sDataSet_SetIOUPenaltySettle tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eIOUPenaltySettle] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetIOUPenaltySettle);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 10014001;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet_SetIOUPenaltySettle
	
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
