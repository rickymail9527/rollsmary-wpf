SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetSpecialIOUTranSource]
	(
		/*
			Marker V2, 借貸管理
		*/
		
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pRtnTable		CHAR(1) ,		-- Y | N
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eSpecialIOUTranSource', -- For RowID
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
	    
	    --  eSpecialIOUTranSource
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetSpecialIOUTranSource
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wAgentCodeIn VARCHAR(14), wCageCodeIn VARCHAR(14), wCounter VARCHAR(2), wOrgDate DATETIME2, wDate DATE, 
			wPeriodCodeIn VARCHAR(14), wShift CHAR(1), wCurDateTime DATETIME2, wCheckOutDateTime DATETIME2, wLastSettleDate DATE, wTranType VARCHAR(5), 
			wIOUType VARCHAR(10), wReturnType VARCHAR(10), wIOUSource VARCHAR(15), wRefNo VARCHAR(15), wRefRID BIGINT, wCurrCode VARCHAR(3), 
			wRateType CHAR(1), wFxRate NUMERIC(12,6), wAmount NUMERIC(18,4), wAmountHKD NUMERIC(18,4), wTotSetAmt NUMERIC(18,4), wTotSetAmtHKD NUMERIC(18,4), wMaxIOUHoldAmt NUMERIC(18,4), 
			wStatus CHAR(1), wIsVoid CHAR(1), wIOUContractNo NVARCHAR(50), wIOUContractNoAgentCodeIn VARCHAR(14), 
			wCreditAgentCodeIn VARCHAR(14), wCashIOUContractNo NVARCHAR(50), wGuid VARCHAR(30), wUpdBy BIGINT, wUpdDt DATETIME2, wAuthBy BIGINT, 
			wVoidRid BIGINT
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
				UPDATE #sDataSet_SetSpecialIOUTranSource SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetSpecialIOUTranSource
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_SetSpecialIOUTranSource SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eSpecialIOUTranSource
				INSERT INTO 
					[dbo].[eSpecialIOUTranSource](RowID, wCompNo, wAgentCodeIn, wCageCodeIn, wCounter, 
					wOrgDate, wDate, wPeriodCodeIn, wShift, wCurDateTime, 
					wCheckOutDateTime, wLastSettleDate, wTranType, wIOUType, wReturnType, 
					wIOUSource, wRefNo, wRefRID, wCurrCode, wRateType, 
					wFxRate, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, 
					wMaxIOUHoldAmt, wStatus, wIsVoid, 
					wIOUContractNo, wIOUContractNoAgentCodeIn, wCreditAgentCodeIn, wCashIOUContractNo, wGuid, 
					wUpdBy, wUpdDt, wAuthBy)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eSpecialIOUTranSource','','N','N','N','') to get below string
					RowID, wCompNo, wAgentCodeIn, wCageCodeIn, wCounter, 
					wOrgDate, wDate, wPeriodCodeIn, wShift, wCurDateTime, 
					wCheckOutDateTime, wLastSettleDate, wTranType, wIOUType, wReturnType, 
					wIOUSource, wRefNo, wRefRID, wCurrCode, wRateType, 
					wFxRate, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, 
					wMaxIOUHoldAmt, wStatus, wIsVoid, 
					wIOUContractNo, wIOUContractNoAgentCodeIn, wCreditAgentCodeIn, wCashIOUContractNo, wGuid, 
					wUpdBy, wUpdDt, wAuthBy
				FROM
					#sDataSet_SetSpecialIOUTranSource

				-- fill back data when return marker----------------------------------------------------------------------------------------------------------------------------------------
				-- 還單更新 借單
				IF EXISTS (
						SELECT 1
						FROM #sDataSet_SetSpecialIOUTranSource
						WHERE wTranType IN ('CIR', 'IR', 'SR', 'CWR', 'TSR')
						)
				BEGIN

					;WITH cteIOUO AS (
						SELECT iou_o.RowID,
							iou_o.wRefNo,
							iou_o.wIOUSource,
							iou_o.wCreditAgentCodeIn
						FROM #sDataSet_SetSpecialIOUTranSource tmp
						INNER JOIN eSpecialIOUTranSource iou_o(NOLOCK)
							ON tmp.wRefNo = iou_o.wRefNo
							AND iou_o.wIOUSource = tmp.wIOUSource
							AND iou_o.wCreditAgentCodeIn = tmp.wCreditAgentCodeIn
							AND iou_o.wTranType IN ('CIO', 'IO', 'SO')
					),cteIOUR AS (
						SELECT iou_o.RowID,
							wLastSettleDate = MAX(CASE WHEN iou.wIsVoid = 'Y' THEN NULL ELSE iou.wCurDateTime END),
							wAmount = SUM(iou.wAmount),
							wAmountHKD = SUM(iou.wAmountHKD)
						FROM cteIOUO iou_o
						inner JOIN eSpecialIOUTranSource iou(NOLOCK)
							ON  iou_o.wRefNo = iou.wRefNo
							AND iou_o.wIOUSource = iou.wIOUSource
							AND iou_o.wCreditAgentCodeIn = iou.wCreditAgentCodeIn
							AND iou.wTranType IN ('CIR', 'IR', 'SR')
						GROUP BY iou_o.RowID
						)

					UPDATE IOU
					SET IOU.wStatus = CASE WHEN IOU.wAmount = ISNULL(r.wAmount, 0) THEN 'C' ELSE 'O' END,
						IOU.wTotSetAmt = ISNULL(r.wAmount, 0),
						IOU.wTotSetAmtHKD = r.wAmount * IOU.wFxRate,						
						IOU.wLastSettleDate = r.wLastSettleDate
					FROM eSpecialIOUTranSource IOU
					INNER JOIN cteIOUR r
						ON IOU.RowID = r.RowID		
					WHERE IOU.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO');
				END
				----------------------------------------------------------------------------------------------------------------------------------------

	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eSpecialIOUTranSource','','N','N','Y','tmp') to get below string
					RowID = tmp.RowID, wCompNo = tmp.wCompNo, wAgentCodeIn = tmp.wAgentCodeIn, wCageCodeIn = tmp.wCageCodeIn, 
					wCounter = tmp.wCounter, wOrgDate = tmp.wOrgDate, wDate = tmp.wDate, wPeriodCodeIn = tmp.wPeriodCodeIn, 
					wShift = tmp.wShift, wCurDateTime = tmp.wCurDateTime, wCheckOutDateTime = tmp.wCheckOutDateTime, 
					wLastSettleDate = tmp.wLastSettleDate, wTranType = tmp.wTranType, wIOUType = tmp.wIOUType, wReturnType = tmp.wReturnType, 
					wIOUSource = tmp.wIOUSource, wRefNo = tmp.wRefNo, wRefRID = tmp.wRefRID, wCurrCode = tmp.wCurrCode, 
					wRateType = tmp.wRateType, wFxRate = tmp.wFxRate, wAmount = tmp.wAmount, wAmountHKD = tmp.wAmountHKD, 
					wTotSetAmt = tmp.wTotSetAmt, wTotSetAmtHKD = tmp.wTotSetAmtHKD, wMaxIOUHoldAmt = tmp.wMaxIOUHoldAmt, 
					wStatus = tmp.wStatus, wIsVoid = tmp.wIsVoid,  
					wIOUContractNo = tmp.wIOUContractNo, wIOUContractNoAgentCodeIn = tmp.wIOUContractNoAgentCodeIn, 
					wCreditAgentCodeIn = tmp.wCreditAgentCodeIn, wCashIOUContractNo = tmp.wCashIOUContractNo, wGuid = tmp.wGuid, 
					wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt, wAuthBy = tmp.wAuthBy
	            FROM
	            	[dbo].[eSpecialIOUTranSource] ct 
	            INNER JOIN
	            	#sDataSet_SetSpecialIOUTranSource tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	-- Check 借單----------------------------------------------------------------------------------------------------------------------------------------
				IF (
						SELECT COUNT(*)
						FROM #sDataSet_SetSpecialIOUTranSource ds
						WHERE ds.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
						) > 0
				BEGIN
					IF ((SELECT COUNT(1)
							FROM #sDataSet_SetSpecialIOUTranSource ds
							INNER JOIN dbo.eSpecialIOUTranSource iou
								ON ds.RowID = iou.RowID
							WHERE iou.wTotSetAmt <> 0
							) > 0)
					BEGIN
						SET @pErrCode = 11;
						SET @pErrMsg = N'借貸單已有還款記錄,不能刪除';

						RAISERROR (@pErrMsg,16,1);
					END;
				END;
								
				-- Check IsVoid---------------------------------------------------------------------------------------------------------------------------------------- 	
				IF ((SELECT COUNT(1)
					FROM #sDataSet_SetSpecialIOUTranSource ds
					INNER JOIN dbo.eSpecialIOUTranSource iou
						ON ds.RowID = iou.RowID
					WHERE ISNULL(iou.wIsVoid, 'N') != 'N'
					) > 0)
				BEGIN
					SET @pErrCode = 11;
					SET @pErrMsg = N'不能重覆刪除';

					RAISERROR (@pErrMsg,16,1);
				END;

				--Update & Insert Record--------------------------------------------------------------------------------------------------------------------------------------------------------

				UPDATE its
				SET wStatus = 'C',
					wIsVoid = 'Y',
					wUpdBy = tmp.wUpdBy,
					wUpdDt = tmp.wUpdDt
				FROM [dbo].[eSpecialIOUTranSource] its
				INNER JOIN #sDataSet_SetSpecialIOUTranSource tmp
					ON its.RowID = tmp.RowID

				-- Set RowID by Sequence
				UPDATE #sDataSet_SetSpecialIOUTranSource
				SET wVoidRid = RowId;

				SELECT @sRecCount = COUNT(*),
					@sRuningIndex = 1
				FROM #sDataSet_SetSpecialIOUTranSource;

				SET @sRuningIndex = 1;

				WHILE @sRuningIndex <= @sRecCount
				BEGIN
					EXEC spa.GetRowID @pMainCompNo,
						@sThisTableName,
						@sRowID OUTPUT;

					UPDATE #sDataSet_SetSpecialIOUTranSource
					SET RowID = @sRowID
					WHERE wRowNum = @sRuningIndex;

					SET @sRuningIndex = @sRuningIndex + 1;
				END;

				--Void 單機制--------------------------------------
				/*

				Void 還單
				原還單IsVoid = 'Y'
				多加一張 "負數" 還單	

				Void 借單
				原借單IsVoid = 'Y'
				多加一張 "正數" 還單

				*/
				
				IF (SELECT COUNT(*) FROM #sDataSet_SetSpecialIOUTranSource ds WHERE ds.wTranType IN ('CIR', 'IR', 'SR', 'CWR', 'TSR')) > 0
				BEGIN
					-- 還單
					INSERT INTO eSpecialIOUTranSource
					SELECT 
					ds.RowID
					,its.wCompNo
					,its.wAgentCodeIn
					,its.wCageCodeIn
					,its.wCounter
					,its.wOrgDate
					,ds.wDate
					,ds.wPeriodCodeIn
					,ds.wShift
					,ds.wCurDateTime
					,ds.wCurDateTime AS wCheckOutDateTime
					,its.wLastSettleDate
					,ds.wTranType
					,its.wIOUType
					,its.wReturnType
					,its.wIOUSource
					,its.wRefNo
					,its.wRefRID
					,its.wCurrCode
					,its.wRateType
					,its.wFxRate
					,its.wAmount * - 1
					,its.wAmountHKD * -1
					,0 AS wTotSetAmt
					,0 AS wTotSetAmtHKD
					,its.wMaxIOUHoldAmt * -1
					,'C' AS wStatus
					,'Y' AS wIsVoid
					,its.wIOUContractNo
					,its.wIOUContractNoAgentCodeIn
					,its.wCreditAgentCodeIn
					,its.wCashIOUContractNo
					,ds.wGuid
					,ds.wUpdBy
					,ds.wUpdDt
					,ds.wAuthBy
					FROM [dbo].[eSpecialIOUTranSource] its
					INNER JOIN #sDataSet_SetSpecialIOUTranSource ds
					ON its.RowID = ds.wVoidRid 
				END
				ELSE
				BEGIN
					-- 借單
					INSERT INTO eSpecialIOUTranSource
					SELECT 
					ds.RowID
					,its.wCompNo
					,its.wAgentCodeIn
					,its.wCageCodeIn
					,its.wCounter
					,its.wOrgDate
					,ds.wDate
					,ds.wPeriodCodeIn
					,ds.wShift
					,ds.wCurDateTime
					,ds.wCurDateTime AS wCheckOutDateTime
					,its.wLastSettleDate
					,REPLACE(ds.wTranType,'O','R') AS wTranType
					,its.wIOUType
					,its.wReturnType
					,its.wIOUSource
					,its.wRefNo
					,its.wRefRID
					,its.wCurrCode
					,its.wRateType
					,its.wFxRate
					,its.wAmount
					,its.wAmountHKD
					,0 AS wTotSetAmt
					,0 AS wTotSetAmtHKD
					,its.wMaxIOUHoldAmt
					,'C' AS wStatus
					,'Y' AS wIsVoid
					,its.wIOUContractNo
					,its.wIOUContractNoAgentCodeIn
					,its.wCreditAgentCodeIn
					,its.wCashIOUContractNo
					,ds.wGuid
					,ds.wUpdBy
					,ds.wUpdDt
					,ds.wAuthBy
					FROM [dbo].[eSpecialIOUTranSource] its
					INNER JOIN #sDataSet_SetSpecialIOUTranSource ds
					ON its.RowID = ds.wVoidRid  
				END

				-- fill back data when return marker----------------------------------------------------------------------------------------------------------------------------------------
				-- 還單更新 借單

				;WITH cteIOUO AS (
					SELECT iou_o.RowID,
						iou_o.wRefNo,
						iou_o.wIOUSource,
						iou_o.wCreditAgentCodeIn
					FROM #sDataSet_SetSpecialIOUTranSource tmp
					INNER JOIN eSpecialIOUTranSource iou_o(NOLOCK)
						ON tmp.wRefNo = iou_o.wRefNo
						AND iou_o.wIOUSource = tmp.wIOUSource
						AND iou_o.wCreditAgentCodeIn = tmp.wCreditAgentCodeIn
						AND iou_o.wTranType IN ('CIO', 'IO', 'SO')
				),cteIOUR AS (
					SELECT iou_o.RowID,
						wLastSettleDate = MAX(CASE WHEN iou.wIsVoid = 'Y' THEN NULL ELSE iou.wCurDateTime END),
						wAmount = SUM(iou.wAmount),
						wAmountHKD = SUM(iou.wAmountHKD)
					FROM cteIOUO iou_o
					inner JOIN eSpecialIOUTranSource iou(NOLOCK)
						ON  iou_o.wRefNo = iou.wRefNo
						AND iou_o.wIOUSource = iou.wIOUSource
						AND iou_o.wCreditAgentCodeIn = iou.wCreditAgentCodeIn
						AND iou.wTranType IN ('CIR', 'IR', 'SR')
					GROUP BY iou_o.RowID
					)
					
				UPDATE IOU
				SET IOU.wStatus = CASE WHEN IOU.wAmount = ISNULL(r.wAmount, 0) THEN 'C' ELSE 'O' END,
					IOU.wTotSetAmt = ISNULL(r.wAmount, 0),
					IOU.wTotSetAmtHKD = r.wAmount * IOU.wFxRate,						
					IOU.wLastSettleDate = r.wLastSettleDate
				FROM eSpecialIOUTranSource IOU
				INNER JOIN cteIOUR r
					ON IOU.RowID = r.RowID		
				WHERE IOU.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO');
				----------------------------------------------------------------------------------------------------------------------------------------
	        END
	
			-- Return RowID affected
            IF @pRtnTable = 'Y'
            BEGIN
                SELECT  RowID = RowID
                FROM    #sDataSet_SetSpecialIOUTranSource;
            END;

	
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
