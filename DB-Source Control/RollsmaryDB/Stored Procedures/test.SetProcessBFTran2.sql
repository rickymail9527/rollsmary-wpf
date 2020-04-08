SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SetProcessBFTran2]
--InsertVwBFTran(vwBFTran pRec) wcf.views.cs

/*
	版面: 欠前消費記錄, 積分累數記錄
*/
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D/R
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eBFTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
			@sIsSingleRtn			BIT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		
		--edmx 
		--SELECT @sRowID AS RowID

	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eBFTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSetProcess
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wPeriodCodeIn varchar(14),wDate date,
	                    wShift char(1),wCurDateTime datetime2(7),wTranNo varchar(14),wAgentCodeIn varchar(14),wFrAgentCodeIn varchar(14),
	                    wCurrCode varchar(3),wInAmt numeric(18, 4),wOutAmt numeric(18, 4),wExpirePeriod varchar(8),wActionType varchar(5),
	                    wItemGrp varchar(15),wRemark nvarchar(150),wTotSetAmt numeric(18, 4),wLastSettleDate date,wStatus char(1),
	                    wUpdBy bigint,wUpdDt datetime2(7),wSettleTranNo varchar(15),wPeriodCodeIn_Process varchar(14),wBFRID bigint,
	                    wSettleInstantTranNo varchar(20),wFxRate numeric(12, 4),wInAmtHKD numeric(18, 4),wOutAmtHKD numeric(18, 4),wTotSetAmtHKD numeric(18, 4),
	                    wExpGroup varchar(10),wGuid varchar(30),wPointType varchar(20),wMonthlyInterestRID bigint,wIsTransfer char(1), wYear varchar(4), wMonth varchar(2)
	    )

		--OP#25788 Feature 積分累數記錄  
		IF(@pActionType = 'I' AND EXISTS(SELECT 1 FROM #sDataSetProcess ds INNER JOIN dbo.mCompany mc ON ds.wCompNo = mc.wCompNo WHERE mc.wDrinkGrp <> 1 AND ds.wPointType  IN('WYNN_POINT','WYNN_NONSHARE_POINT')))
		BEGIN
			SET @pErrCode = 1002;
			SET @pErrMsg = N'不是永利公司，不能新增永利積分';
			RAISERROR(@pErrMsg,16,1);
		END


		SELECT * FROM #sDataSetProcess;
		SELECT 1 FROM #sDataSetProcess ds INNER JOIN dbo.mCompany mc ON ds.wCompNo = mc.wCompNo WHERE mc.wDrinkGrp <> 1 AND ds.wPointType  IN('WYNN_POINT','WYNN_NONSHARE_POINT');
		SELECT @pActionType;
		RETURN;

		-- Hot Fix Start
		UPDATE ebt SET ebt.wPeriodCodeIn = msp.wPeriodCodeIn
		FROM #sDataSetProcess ebt
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wCompNo = ebt.wCompNo
			AND msp.wCageCodeIn = ebt.wCageCodeIn
			-- R# #33703
			AND msp.wYear = ebt.wYear
			AND msp.wMonth = ebt.wMonth

		--WHERE 
			--SUBSTRING(msp.wPeriodCodeIn,0, 9) = SUBSTRING(ebt.wPeriodCodeIn,0, 9)
			--AND msp.wPeriodCodeIn <> ebt.wPeriodCodeIn
			--AND msp.wYear + msp.wMonth = SUBSTRING(ebt.wPeriodCodeIn,4, 6)

		UPDATE ebt 
		SET 
			ebt.wYear = (CASE WHEN ebt.wMonth = 12 THEN ebt.wYear +1 ELSE ebt.wYear END),
			ebt.wMonth = (CASE WHEN ebt.wMonth = 12 THEN 01 ELSE ebt.wMonth + 1 END)
		FROM #sDataSetProcess ebt
		WHERE wItemGrp = 'DRINK' AND ebt.wInAmt > 0

		UPDATE ebt SET wPeriodCodeIn_Process = 
			ISNULL(msp.wPeriodCodeIn,CONVERT(VARCHAR,ebt.wCompNo) +'_'+ CAST(ebt.wYear AS varchar(4)) + RIGHT('00'+ CAST(ebt.wMonth AS varchar(2)), 2) + '_001')
		FROM #sDataSetProcess ebt
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wCompNo = ebt.wCompNo
			AND msp.wCageCodeIn = ebt.wCageCodeIn
			-- R# #33703
			AND msp.wYear = ebt.wYear
			AND msp.wMonth = ebt.wMonth

		--WHERE 
		--	SUBSTRING(msp.wPeriodCodeIn,0, 9) = SUBSTRING(wPeriodCodeIn_Process,0, 9)
		--	AND msp.wPeriodCodeIn <> wPeriodCodeIn_Process
		--	AND msp.wYear + msp.wMonth = SUBSTRING(wPeriodCodeIn_Process,4, 6)

		SELECT @pXML = (SELECT * FROM #sDataSetProcess FOR XML RAW('Record'), ROOT('DataSet'));
		-- End


		DECLARE @rRowID bigint;
	    IF @pActionType = 'R'
		BEGIN
			SET @sIsSingleRtn = 1;
			SET @pActionType = 'I'
			--UPDATE #sDataSetProcess SET wRemark = null
			SELECT @pXML = (SELECT * FROM #sDataSetProcess FOR XML RAW('Record'), ROOT('DataSet'));
			SET @rRowID = (SELECT TOP 1 RowId FROM #sDataSetProcess);
		END
	    
	    BEGIN TRY
			IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

		    INSERT INTO @sReturnRowID
			EXEC [spa].[SetBFTran] @pXML,@pActionType,@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
			
			SELECT @sRecCount = COUNT(*) FROM @sReturnRowID
			IF @sRecCount > 0 AND @pActionType = 'I'
			BEGIN
				UPDATE p SET RowID = r.RowID
				FROM #sDataSetProcess p inner join (SELECT ROW_NUMBER() OVER (ORDER BY RowID) As wRowNum,RowID FROM @sReturnRowID) r
				on p.wRowNum = r.wRowNum
			END
				
			--DECLARE @rRowNum bigint = 1;

			DECLARE @cCompNo int,
					@cAgentCodeIn varchar(14),
					@cCageCodeIn varchar(14),
					@cCurrCode varchar(3),
					@cItemGrp varchar(15),
					@cPeriodCodeIn_Process varchar(14),
					@cOutAmt  numeric(18, 4),
					@cOutAmtHKD  numeric(18, 4),
					@cDate datetime,
					@cRowID bigint,
					@cBFRID bigint,
					@cUpdBy bigint,
					@cUpdDt datetime,
					@cFxRate numeric(12, 4),
					
					@dLastSettleDate datetime,
					@setAmt decimal(18,4) = 0,
					@curSetAmt decimal(18,4)  = 0,
					@setAmtHKD decimal(18,4)  = 0,
					@curSetAmtHKD decimal(18,4)  = 0,

					@dRowID bigint,
					@dCurrCode varchar(3),
					@dFxRate numeric(12, 4),
					@dInAmt numeric(18, 4),
					@dInAmtHKD numeric(18, 4),
					@dTotSetAmt numeric(18, 4),
					@dTotSetAmtHKD numeric(18, 4),

					@cPointType varchar(20),

					@pBFTranXML XML,
					@pBFTranSettleXML XML;


			DECLARE cur1 CURSOR LOCAL FOR
			SELECT RowId, wOutAmt, wOutamtHKD,wDate,wCompNo,wAgentCodeIn,wCurrCode,wItemGrp,wBFRID,wUpdBy,wCageCodeIn,wUpdDt,wFxRate,wPeriodCodeIn_Process,wPointType FROM #sDataSetProcess --WHERE RowID IN (SELECT RowID FROM @sReturnRowID)
			OPEN cur1
			FETCH NEXT FROM cur1 INTO @cRowID, @cOutAmt ,@cOutAmtHKD,@cDate,@cCompNo,@cAgentCodeIn,@cCurrCode,@cItemGrp,@cBFRID,@cUpdBy,@cCageCodeIn,@cUpdDt,@cFxRate,@cPeriodCodeIn_Process,@cPointType
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF @sIsSingleRtn = 1 --ioUpdateBfTranSingle
				BEGIN
					SET @setAmt = 0;
					SET @setAmtHKD = 0;

					SELECT @pBFTranSettleXML = 
						(SELECT 
							wCompNo = @cCompNo,
							wCageCodeIn = @cCageCodeIn,
							wBFRID = @rRowID,
							wSettleRID =@cRowID,
							wCurrCode = @cCurrCode,
							wFxRate = @cFxRate,
							wAmount = @cOutAmt,
							wAmountHKD = @cOutAmtHKD,
							wUpdBy = @cUpdBy,
							wUpdDt = @cUpdDt
						FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC [spa].[SetBFTranSettle] @pBFTranSettleXML,'I',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

					SELECT @setAmt = SUM(ISNULL(wAmount,0)), @setAmtHKD = SUM(ISNULL(wAmountHKD,0))FROM eBFTranSettle WHERE wBFRID = @rRowID

					SELECT @pBFTranXML = 
						(SELECT 
							q.[RowID],q.[wCompNo],q.[wCageCodeIn],q.[wPeriodCodeIn],q.[wDate],q.[wShift],q.[wCurDateTime],q.[wTranNo],q.[wAgentCodeIn],q.[wFrAgentCodeIn],q.[wCurrCode],q.[wInAmt],q.[wOutAmt],q.[wExpirePeriod]
								,q.[wActionType],q.[wItemGrp],q.[wRemark],q.[wUpdBy],q.[wUpdDt],q.[wSettleTranNo],q.[wPeriodCodeIn_Process],q.[wBFRID],q.[wSettleInstantTranNo],q.[wFxRate],q.[wInAmtHKD],q.[wOutAmtHKD],q.[wExpGroup]
								,wTotSetAmt = @setAmt
								,wTotSetAmtHKD = @setAmtHKD
								,wLastSettleDate = (SELECT MAX(wSettleDate) FROM vwBFTranRtn WHERE wBFRID = @rRowID AND wSettleRID <> @cRowID)
								,wStatus = CASE WHEN q.wInAmt = @setAmt THEN 'C' ELSE 'O' END
								,q.[wGuid],q.[wPointType],q.[wMonthlyInterestRID],q.[wIsTransfer]
						FROM eBFTran q WHERE RowID = @rRowID FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC [spa].[SetBFTran] @pBFTranXML,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
				END
				ELSE IF @cOutAmt > 0
				BEGIN
					IF @pActionType IN ('U','D')
					BEGIN
						SELECT @pBFTranXML = 
							(SELECT 
								e.[RowID],e.[wCompNo],e.[wCageCodeIn],e.[wPeriodCodeIn],e.[wDate],e.[wShift],e.[wCurDateTime],e.[wTranNo],e.[wAgentCodeIn],e.[wFrAgentCodeIn],e.[wCurrCode],e.[wInAmt],e.[wOutAmt],e.[wExpirePeriod]
								,e.[wActionType],e.[wItemGrp],e.[wRemark],e.[wUpdBy],e.[wUpdDt],e.[wSettleTranNo],e.[wPeriodCodeIn_Process],e.[wBFRID],e.[wSettleInstantTranNo],e.[wFxRate],e.[wInAmtHKD],e.[wOutAmtHKD],e.[wExpGroup]
								,e.wTotSetAmt - s.wAmount AS wTotSetAmt
								,e.wTotSetAmtHKD- s.wAmountHKD AS wTotSetAmtHKD
								,wLastSettleDate = (SELECT MAX(wSettleDate) FROM vwBFTranRtn WHERE wBFRID = e.RowID AND wSettleRID <> @cRowID)
								,wStatus = CASE WHEN e.wInAmt = e.wTotSetAmt - s.wAmount THEN 'C' ELSE 'O' END
								,e.[wGuid],e.[wPointType],e.[wMonthlyInterestRID],e.[wIsTransfer]
							FROM  eBFTran e INNER JOIN eBFTranSettle s ON e.RowID = s.wBFRID --(SELECT TOP 1 * FROM  ORDER BY wUpdDt DESC)
							WHERE s.wSettleRID = @cRowID FOR XML RAW('Record'), ROOT('DataSet'))
						
						EXEC [spa].[SetBFTran] @pBFTranXML,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

						SELECT @pBFTranSettleXML = 
							(SELECT * 
							FROM eBFTranSettle WHERE wSettleRID = @cRowID
							FOR XML RAW('Record'), ROOT('DataSet'))

						EXEC [spa].[SetBFTranSettle] @pBFTranSettleXML,'D',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
					END
					
					IF @pActionType IN ('U','I')
					BEGIN
						SET @curSetAmt = ISNULL(@cOutAmt,0); 
						SET @curSetAmtHKD = ISNULL(@cOutAmtHKD,0);

						DECLARE cur2 CURSOR LOCAL FOR
						SELECT 
							q.RowID, q.wCurrCode, q.wFxRate , q.wInAmt, q.wInAmtHKD, q.wTotSetAmt, q.wTotSetAmtHKD
						FROM eBFTran q INNER JOIN mSettlePeriod sp ON q.wPeriodCodeIn = sp.wPeriodCodeIn
						WHERE q.wCompNo = @cCompNo AND q.wAgentCodeIn = @cAgentCodeIn AND q.wInAmt > 0 AND q.wStatus = 'O'
							AND q.wItemGrp = @cItemGrp AND q.wActionType = ''
							AND (q.wExpirePeriod = '' OR q.wExpirePeriod >= Substring(@cPeriodCodeIn_Process, 4, 6))
							AND q.wPeriodCodeIn_Process <= @cPeriodCodeIn_Process
							AND (@cBFRID IS NULL OR q.RowID = @cBFRID)
							AND ((@cItemGrp = 'BFEXP' ) OR (@cItemGrp = 'DRINK'))
							AND q.wCurrCode = @cCurrCode 
							AND (q.wPointType = @cPointType OR q.wPointType IS NULL)
						ORDER BY q.wExpirePeriod, sp.wYear, sp.wMonth
						OPEN cur2
						FETCH NEXT FROM cur2 INTO @dRowID, @dCurrCode,  @dFxRate , @dInAmt, @dInAmtHKD, @dTotSetAmt, @dTotSetAmtHKD
						WHILE @curSetAmt > 0 AND @@FETCH_STATUS = 0
						BEGIN
							
							SET @setAmt = 0;
							SET @setAmtHKD = 0;
							--Update Header
							SET @setAmt = CASE WHEN (@dInAmt - @dTotSetAmt) >= @curSetAmt THEN @curSetAmt ELSE ISNULL(@dInAmt - @dTotSetAmt, 0) END;
							SET @curSetAmt = @curSetAmt - @setAmt;

							SET @setAmtHKD = CASE WHEN (@dInAmtHKD - @dTotSetAmtHKD) >= @curSetAmtHKD THEN @curSetAmtHKD ELSE ISNULL(@dInAmtHKD - @dTotSetAmtHKD, 0) END;
							SET @curSetAmtHKD = @curSetAmtHKD - @setAmtHKD;
                            
							Set @dTotSetAmt = @dTotSetAmt + @setAmt;
							Set @dTotSetAmtHKD = @dTotSetAmtHKD + @setAmtHKD;
							SELECT @pBFTranXML = 
								(SELECT 
									q.[RowID],q.[wCompNo],q.[wCageCodeIn],q.[wPeriodCodeIn],q.[wDate],q.[wShift],q.[wCurDateTime],q.[wTranNo],q.[wAgentCodeIn],q.[wFrAgentCodeIn],q.[wCurrCode],q.[wInAmt],q.[wOutAmt],q.[wExpirePeriod]
										,q.[wActionType],q.[wItemGrp],q.[wRemark],q.[wUpdBy],q.[wUpdDt],q.[wSettleTranNo],q.[wPeriodCodeIn_Process],q.[wBFRID],q.[wSettleInstantTranNo],q.[wFxRate],q.[wInAmtHKD],q.[wOutAmtHKD],q.[wExpGroup]
										,wTotSetAmt = @dTotSetAmt
										,wTotSetAmtHKD = @dTotSetAmtHKD
										,wLastSettleDate = (SELECT CASE WHEN @cDate > MAX(wSettleDate) THEN @cDate ELSE MAX(wSettleDate) END  FROM vwBFTranRtn WHERE wBFRID = q.RowID)
										,wStatus = CASE WHEN q.wInAmt = @dTotSetAmt THEN 'C' ELSE 'O' END
										,q.[wGuid],q.[wPointType],q.[wMonthlyInterestRID],q.[wIsTransfer]
								FROM eBFTran q WHERE RowID = @dRowID FOR XML RAW('Record'), ROOT('DataSet'))

							EXEC [spa].[SetBFTran] @pBFTranXML,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;


							SELECT @pBFTranSettleXML = 
								(SELECT 
									RowID = 0,
									wCompNo = @cCompNo,
									wCageCodeIn = @cCageCodeIn,
									wBFRID = @dRowID,
									wSettleRID = @cRowID,
									wCurrCode =  @dCurrCode,
									wFxRate =  @dFxRate,
									wAmount = @setAmt,
									wAmountHKD = @setAmtHKD,
									wUpdBy = @cUpdBy,
									wUpdDt = @cUpdDt
								FOR XML RAW('Record'), ROOT('DataSet'))

							EXEC [spa].[SetBFTranSettle] @pBFTranSettleXML,'I',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

							FETCH NEXT FROM cur2 INTO @dRowID, @dCurrCode,  @dFxRate , @dInAmt, @dInAmtHKD, @dTotSetAmt, @dTotSetAmtHKD
						END
						CLOSE cur2
						DEALLOCATE cur2
					END
					
				END

				FETCH NEXT FROM cur1 INTO @cRowID, @cOutAmt ,@cOutAmtHKD,@cDate,@cCompNo,@cAgentCodeIn,@cCurrCode,@cItemGrp,@cBFRID,@cUpdBy,@cCageCodeIn,@cUpdDt,@cFxRate,@cPeriodCodeIn_Process,@cPointType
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
