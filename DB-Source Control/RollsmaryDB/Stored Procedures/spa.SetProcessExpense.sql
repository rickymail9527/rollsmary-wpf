SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessExpense]
(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
		@pUpdExpItem BIT = 1, 
		@pUpdExpPriceOnly BIT = 0, 
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'VwExpense', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		DECLARE @tempRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eVwExpense
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sProcessExpense
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wExpTypeRowID bigint,wExpTypeCageCodeIn varchar(14),
	                    wExpTypeCode varchar(30),wExpTypeCName nvarchar(30),wExpTypeEName nvarchar(30),wExpTypeSortNo int,wExpTargetCode varchar(30),
	                    wExpCode varchar(30),wExpSubCode1 varchar(30),wExpParentCode varchar(30),wCurrCode varchar(3),wFxRate numeric(12, 6),
	                    wSrcCName nvarchar(120),wSrcEName nvarchar(120),wExpDesc nvarchar(96),wPrice numeric(18, 4),wDeductType char(2),
	                    wStatus char(1),wTerminateDate date,wUpdBy bigint,wUpdDt datetime2(7),wSortNo int,
	                    wPrtGrp varchar(5),wLevel int,wL1_RowID bigint,wL1_CageCodeIn varchar(14),wL1_ExpCode varchar(30),
	                    wL1_CName nvarchar(30),wL1_EName nvarchar(30),wL2_RowID bigint,wL2_CageCodeIn varchar(14),wL2_ExpCode varchar(30),
	                    wL2_CName nvarchar(30),wL2_EName nvarchar(30),wL3_RowID bigint,wL3_CageCodeIn varchar(14),wL3_ExpCode varchar(30),
	                    wL3_CName nvarchar(30),wL3_EName nvarchar(30),wCompCName nvarchar(30),wCompEName nvarchar(40),wCompSeq int,
	                    wUpdCName nvarchar(30),wUpdEName nvarchar(40)
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
		DECLARE @cRowNum bigint,@cRowID bigint, @cL1_ExpCode varchar(30), @cL2_ExpCode varchar(30), @cL3_ExpCode varchar(30), @cL1_PrtGroup varchar(30),
				@cL2_CName nvarchar(30),@cL2_EName nvarchar(30),@cL3_CName nvarchar(30),@cL3_EName nvarchar(30),@cCompNo int,
				@pProcessXML XML,@cDateNow datetime = DATEADD(HOUR, 8,GETUTCDATE()),@addSign varchar(1) = '*';

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END


			DECLARE cur1 CURSOR LOCAL FOR
			SELECT wRowNum,RowID, wL1_ExpCode, wL2_ExpCode, wL3_ExpCode,wL2_CName,wL2_EName,wL3_CName,wL3_EName,wCompNo
			FROM #sProcessExpense
			OPEN cur1
			FETCH NEXT FROM cur1 INTO @cRowNum,@cRowID, @cL1_ExpCode, @cL2_ExpCode, @cL3_ExpCode,@cL2_CName,@cL2_EName,@cL3_CName,@cL3_EName,@cCompNo
			WHILE @@FETCH_STATUS = 0
			BEGIN
				--// Add Exp Item
				--// Add Expense Item (Level 1) -----------------------------------------------------
				IF @cL1_ExpCode = @addSign
				BEGIN
					SELECT @pProcessXML = 
						(SELECT
							wCompNo = pRec.wCompNo,
							wCageCodeIn = pRec.wCageCodeIn,
							wExpTypeCode = pRec.wExpTypeCode,
							wCurrCode = pRec.wCurrCode,
							wFxRate = ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = pRec.wCurrCode AND wToCurrCode = 'HKD'),0),
							wExpTargetCode = '',
							--wExpCode = @cL1_ExpCode,
							wExpSubCode1 = '',
							wExpParentCode = pRec.wExpTypeCode,
							wCName = ISNULL(pRec.wL1_CName,''),
							wEName = ISNULL(pRec.wL1_EName,''),
							wPrice = 0,
							wDeductType = pRec.wDeductType,
							wStatus = 'A',
							wTerminateDate = null,
							wPrtGrp = pRec.wPrtGrp,
							wUpdBy = pRec.wUpdBy,
							wUpdDt = pRec.wUpdDt,
							wSortNo = 0,
							wLevel = 1,
							wType = 'TARGET'
						FROM #sProcessExpense pRec WHERE wRowNum = @cRowNum
						FOR XML RAW('Record'), ROOT('DataSet'))

						DELETE FROM @tempRowID;

						INSERT INTO @tempRowID
						EXEC [spa].[SetExpense] @pProcessXML,'I',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
						
						UPDATE #sProcessExpense SET 
							wL1_ExpCode = (SELECT TOP 1 CONVERT(VARCHAR(30), RowID) FROM @tempRowID)
						WHERE wRowNum = @cRowNum

						SET @cL1_ExpCode = (SELECT TOP 1 CONVERT(VARCHAR(30), RowID) FROM @tempRowID);

						INSERT INTO @sReturnRowID(RowID)
						SELECT RowID FROM @tempRowID
				END
				ELSE IF ISNULL(@cL1_ExpCode,'') <> ''
				BEGIN
					IF OBJECT_ID('tempdb..#tempExpense_lv1') IS NOT NULL
						DROP TABLE #tempExpense_lv

					SELECT TOP 1 *
					INTO #tempExpense_lv1
					FROM  mExpense q
					WHERE q.wCompNo = @cCompNo AND q.wExpCode = @cL1_ExpCode
					IF (SELECT COUNT(*) FROM #tempExpense_lv1) > 0
					BEGIN
						UPDATE #sProcessExpense SET 
							wL1_ExpCode = (SELECT TOP 1 wExpCode FROM #tempExpense_lv1),
							wPrtGrp = (SELECT TOP 1 wPrtGrp FROM #tempExpense_lv1)
						WHERE wRowNum = @cRowNum	
					END

				END
				--// Add Expense Item (Level 2) -----------------------------------------------------
				IF @cL2_ExpCode = @addSign
				BEGIN
					SELECT @pProcessXML = 
						(SELECT
							wCompNo = pRec.wCompNo,
							wCageCodeIn = pRec.wCageCodeIn,
							wExpTypeCode = pRec.wExpTypeCode,
							wCurrCode = pRec.wCurrCode,
							wFxRate = ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = pRec.wCurrCode AND wToCurrCode = 'HKD'),0),
							wExpTargetCode = @cL1_ExpCode,
							--wExpCode = @cL2_ExpCode,
							wExpSubCode1 = '',
							wExpParentCode = @cL1_ExpCode,
							wCName = ISNULL(pRec.wL2_CName,''),
							wEName = ISNULL(pRec.wL2_EName,''),
							wPrice = 0,
							wDeductType = pRec.wDeductType,
							wStatus = 'A',
							wTerminateDate = null,
							wPrtGrp = '',
							wUpdBy = pRec.wUpdBy,
							wUpdDt = pRec.wUpdDt,
							wSortNo = 0,
							wLevel = 2,
							wType = 'EXPITEM'
						FROM #sProcessExpense pRec WHERE wRowNum = @cRowNum
						FOR XML RAW('Record'), ROOT('DataSet'))

						DELETE FROM @tempRowID;

						INSERT INTO @tempRowID
						EXEC [spa].[SetExpense] @pProcessXML,'I',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

						UPDATE #sProcessExpense SET 
							wL2_ExpCode = (SELECT TOP 1 CONVERT(VARCHAR(30), RowID) FROM @tempRowID)
						WHERE wRowNum = @cRowNum

						SET @cL2_ExpCode = (SELECT TOP 1 CONVERT(VARCHAR(30), RowID) FROM @tempRowID);

						INSERT INTO @sReturnRowID (RowID)
						SELECT RowID FROM @tempRowID
				END
				ELSE IF ISNULL(@cL2_ExpCode,'') <> ''
				BEGIN
						IF OBJECT_ID('tempdb..#tempExpense_lv2') IS NOT NULL
						DROP TABLE #tempExpense_lv2

						SELECT TOP 1 *
						INTO #tempExpense_lv2
						FROM  mExpense q
						WHERE q.wCompNo = @cCompNo AND q.wExpCode = @cL2_ExpCode

						IF (SELECT COUNT(*) FROM #tempExpense_lv2 WHERE wCName != @cL2_CName OR wEName != @cL2_EName) > 0 AND @pUpdExpItem = 1
						BEGIN
							UPDATE #sProcessExpense SET 
								wL2_ExpCode = (SELECT TOP 1 wExpCode FROM #tempExpense_lv2)
							WHERE wRowNum = @cRowNum			
										
							UPDATE #tempExpense_lv2 SET
									wCName = pRec.wL2_CName,
									wEName = pRec.wL2_EName,
									wUpdBy = pRec.wUpdBy,
									wUpdDt = pRec.wUpdDt
							FROM #sProcessExpense pRec WHERE wRowNum = @cRowNum 

							SELECT @pProcessXML = 
								(SELECT
									*
									FROM #tempExpense_lv2 pRec
								FOR XML RAW('Record'), ROOT('DataSet'))
						
							INSERT INTO @sReturnRowID
							EXEC [spa].[SetExpense] @pProcessXML,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
						END
				END
				

				--// Add Expense Item (Level 3) -----------------------------------------------------
				IF @cL3_ExpCode = @addSign
				BEGIN
					SELECT @pProcessXML = 
						(SELECT
							wCompNo = pRec.wCompNo,
							wCageCodeIn = pRec.wCageCodeIn,
							wExpTypeCode = pRec.wExpTypeCode,
							wCurrCode = pRec.wCurrCode,
							wFxRate = ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = pRec.wCurrCode AND wToCurrCode = 'HKD'),0),
							wExpTargetCode = @cL1_ExpCode,
							--wExpCode = @cL3_ExpCode,
							wExpSubCode1 = '',
							wExpParentCode = @cL2_ExpCode,
							wCName = ISNULL(pRec.wL3_CName,''),
							wEName = ISNULL(pRec.wL3_EName,''),
							wPrice = 0,
							wDeductType = pRec.wDeductType,
							wStatus = 'A',
							wTerminateDate = null,
							wPrtGrp = '',
							wUpdBy = pRec.wUpdBy,
							wUpdDt = pRec.wUpdDt,
							wSortNo = 0,
							wLevel = 3,
							wType = 'EXPITEM'
						FROM #sProcessExpense pRec WHERE wRowNum = @cRowNum
						FOR XML RAW('Record'), ROOT('DataSet'))

						DELETE FROM @tempRowID;

						INSERT INTO @tempRowID
						EXEC [spa].[SetExpense] @pProcessXML,'I',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

						UPDATE #sProcessExpense SET 
							wL3_ExpCode = (SELECT TOP 1 CONVERT(VARCHAR(30), RowID) FROM @tempRowID)
						WHERE wRowNum = @cRowNum

						SET @cL3_ExpCode = (SELECT TOP 1 CONVERT(VARCHAR(30), RowID) FROM @tempRowID);

						INSERT INTO @sReturnRowID (RowID)
						SELECT RowID FROM @tempRowID
				END
				ELSE IF ISNULL(@cL3_ExpCode,'') <> ''
				BEGIN
						IF OBJECT_ID('tempdb..#tempExpense_lv3') IS NOT NULL
						DROP TABLE #tempExpense_lv3

						SELECT TOP 1 *
						INTO #tempExpense_lv3
						FROM  mExpense q
						WHERE q.wCompNo = @cCompNo AND q.wExpCode = @cL3_ExpCode

						IF (SELECT COUNT(*) FROM #tempExpense_lv3 WHERE wCName != @cL3_CName OR wEName != @cL3_EName) > 0 AND @pUpdExpItem = 1
						BEGIN				
							UPDATE #sProcessExpense SET 
								wL3_ExpCode = (SELECT TOP 1 wExpCode FROM #tempExpense_lv3)
							WHERE wRowNum = @cRowNum
									
							UPDATE #tempExpense_lv3 SET
									wCName = pRec.wL3_CName,
									wEName = pRec.wL3_EName,
									wUpdBy = pRec.wUpdBy,
									wUpdDt = pRec.wUpdDt
							FROM #sProcessExpense pRec WHERE wRowNum = @cRowNum 

							SELECT @pProcessXML = 
								(SELECT
									*
									FROM #tempExpense_lv3 pRec
								FOR XML RAW('Record'), ROOT('DataSet'))
						
							INSERT INTO @sReturnRowID
							EXEC [spa].[SetExpense] @pProcessXML,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
						END
				END
				--// Add Exp Item END

				--// Add Exp Tran Setting -----------------------------------------------------------
				IF @pActionType = 'I'
				BEGIN
					SELECT @pProcessXML = 
						(SELECT
							wCompNo = pRec.wCompNo,
							wCageCodeIn = pRec.wCageCodeIn,
							wExpTypeCode = pRec.wExpTypeCode,
							wCurrCode = pRec.wCurrCode,
							wFxRate = ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = pRec.wCurrCode AND wToCurrCode = 'HKD'),0),--GetCurrRate(pRec.wCurrCode),
							wExpTargetCode = pRec.wL1_ExpCode,
							wExpCode = pRec.wL2_ExpCode,
							wExpSubCode1 = pRec.wL3_ExpCode,
							wExpParentCode = '',
							wCName = '',
							wEName = '',
							wPrice = pRec.wPrice,
							wDeductType = pRec.wDeductType,
							wStatus = pRec.wStatus,
							wTerminateDate = null,
							wPrtGrp = pRec.wPrtGrp,
							wUpdBy = pRec.wUpdBy,
							wUpdDt = @cDateNow,
							wSortNo = 0,
							wLevel = 0,
							wType = 'EXP'
						FROM #sProcessExpense pRec WHERE wRowNum = @cRowNum
						FOR XML RAW('Record'), ROOT('DataSet'))

					INSERT INTO @sReturnRowID
					EXEC [spa].[SetExpense] @pProcessXML,@pActionType,@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
				END
				ELSE IF @pActionType = 'U'
				BEGIN
					IF OBJECT_ID('tempdb..#tempExpense') IS NOT NULL
						DROP TABLE #tempExpense

					SELECT TOP 1 *
					INTO #tempExpense
					FROM  mExpense WHERE RowID = @cRowID

					IF (SELECT COUNT(*) FROM #tempExpense) > 0
					BEGIN
						IF @pUpdExpPriceOnly = 0
						BEGIN
							UPDATE #tempExpense SET
								wExpTypeCode = pRec.wExpTypeCode,
								wExpTargetCode = pRec.wL1_ExpCode,
								wExpCode = pRec.wL2_ExpCode,
								wExpSubCode1 = pRec.wL3_ExpCode,
								wStatus = pRec.wStatus,
								wTerminateDate = pRec.wTerminateDate
							FROM #sProcessExpense pRec WHERE wRowNum = @cRowNum 
						END

						UPDATE #tempExpense SET
								wPrice = pRec.wPrice,
								wUpdBy = pRec.wUpdBy,
								wUpdDt = pRec.wUpdDt
						FROM #sProcessExpense pRec WHERE wRowNum = @cRowNum 

						SELECT @pProcessXML = 
							(SELECT
								*
								FROM #tempExpense pRec
							FOR XML RAW('Record'), ROOT('DataSet'))
						
						INSERT INTO @sReturnRowID
						EXEC [spa].[SetExpense] @pProcessXML,@pActionType,@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
					END
				END

				FETCH NEXT FROM cur1 INTO @cRowNum,@cRowID, @cL1_ExpCode, @cL2_ExpCode, @cL3_ExpCode,@cL2_CName,@cL2_EName,@cL3_CName,@cL3_EName,@cCompNo
			END
			CLOSE cur1
			DEALLOCATE cur1
 
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	@sReturnRowID
	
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
