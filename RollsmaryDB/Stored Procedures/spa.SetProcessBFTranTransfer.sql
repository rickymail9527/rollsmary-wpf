SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessBFTranTransfer]
(
	/*
		版面:月結-->調整積分管理-->Dtl的新增/修改/刪除
	*/
	@pXML		 XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode	 INT = 0 OUTPUT,
	@pErrMsg	 NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50), -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eBFTranTransfer
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	    *
	INTO
	    #sDataSetProcess
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,wGuid VARCHAR(30),wLocation VARCHAR(50),wLocationGrp VARCHAR(15),wFrAgentCodeIn VARCHAR(14),
	                wToAgentCodeIn VARCHAR(14),wTotalAmt NUMERIC(18, 4),wPeriodCodeIn VARCHAR(14),
					wCurrCode VARCHAR(3),wIsShare BIT,wPointType VARCHAR(20),
					wRemark NVARCHAR(150),wCurDateTime DATETIME2(7),wUpdBy BIGINT,wUpdDt DATETIME2(7)
	)

	-- Hot Fix Start
	UPDATE ebt SET ebt.wPeriodCodeIn = msp.wPeriodCodeIn
	FROM #sDataSetProcess ebt
	LEFT JOIN dbo.mSettlePeriod msp
		ON msp.wCompNo = SUBSTRING(ebt.wPeriodCodeIn,0, 3)
	WHERE 
		SUBSTRING(msp.wPeriodCodeIn,0, 9) = SUBSTRING(ebt.wPeriodCodeIn,0, 9)
		AND msp.wPeriodCodeIn <> ebt.wPeriodCodeIn
		AND msp.wYear + msp.wMonth = SUBSTRING(ebt.wPeriodCodeIn,4, 6)
	-- End

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		DECLARE     @cLocation VARCHAR(50),
					@cLocationGrp VARCHAR(15),
					@cFrAgentCodeIn VARCHAR(14),
					@cToAgentCodeIn VARCHAR(14),
					@cTotalAmt NUMERIC(18, 4),
					--@cTotalAmtHKD  numeric(18, 4),
					@cPeriodCodeIn VARCHAR(14),
					@cIsShare BIT,
					@cRemark NVARCHAR(150),
					@cCurDateTime DATETIME2 (7),
					@cCompNo INT,
					@sGUID VARCHAR(30),

					@cCageCodeIn VARCHAR(14),
					@cCurrCode VARCHAR(3),
					@cDate DATETIME,
					@cRowID BIGINT,
					@cGuid  VARCHAR(30),
					@cBFRID BIGINT,
					@cUpdBy BIGINT,
					@cUpdDt DATETIME,
					@cFxRate NUMERIC(12, 4),
					
					@dLastSettleDate datetime,
					@setAmt DECIMAL(18,4) = 0,
					@curSetAmt DECIMAL(18,4)  = 0,
					@setAmtHKD DECIMAL(18,4)  = 0,
					@curSetAmtHKD DECIMAL(18,4)  = 0,

					@dRowID BIGINT,
					@dCurrCode VARCHAR(3),
					@dFxRate NUMERIC(12, 4),
					@dInAmt NUMERIC(18, 4),
					@dInAmtHKD NUMERIC(18, 4),
					@dTotSetAmt NUMERIC(18, 4),
					@dTotSetAmtHKD NUMERIC(18, 4),

					@cPointType VARCHAR(20),

					@pBFTranXML XML,
					@pBFTranSettleXML XML;

		DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		DECLARE cur1 CURSOR LOCAL FOR
		SELECT RowID, wGuid, wLocation, wLocationGrp,wFrAgentCodeIn,wToAgentCodeIn,wTotalAmt,wPeriodCodeIn,wCurrCode,wIsShare,wPointType,wRemark,wCurDateTime,wUpdBy,wUpdDt FROM #sDataSetProcess --WHERE RowID IN (SELECT RowID FROM @sReturnRowID)
		OPEN cur1
		FETCH NEXT FROM cur1 INTO @cRowID, @cGuid,@cLocation,@cLocationGrp,@cFrAgentCodeIn,@cToAgentCodeIn,@cTotalAmt,@cPeriodCodeIn,@cCurrCode,@cIsShare,@cPointType,@cRemark,@cCurDateTime,@cUpdBy,@cUpdDt
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF @cTotalAmt > 0
			BEGIN
				IF @pActionType = 'I' BEGIN
					SELECT @sGUID = dbo.fnGetGuid(@pMainCompNo, 'TRP') --獲取一個wGuid

					--Insert data to eBFTranTransfer
					SELECT @pXML = 
						(SELECT 
						     RowID = @cRowID, wGuid = @sGUID, wLocation = @cLocation, wLocationGrp = @cLocationGrp,
							 wFrAgentCodeIn = @cFrAgentCodeIn, wToAgentCodeIn = @cToAgentCodeIn, wTotalAmt = @cTotalAmt,
							 wPeriodCodeIn = @cPeriodCodeIn,wCurrCode = @cCurrCode, wIsShare = @cIsShare, 
							 wPointType = @cPointType, wRemark = @cRemark,wCurDateTime = @cCurDateTime, 
							 wUpdBy = @cUpdBy, wUpdDt = @cUpdDt
							 FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC [spa].[SetBFTranTransfer] @pXML,@pActionType,@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

					SET @curSetAmt = ISNULL(@cTotalAmt,0); 
					--wAmtHKD應該要用回原先添加積分時候的匯率
					--SET @curSetAmtHKD = ISNULL(@cTotalAmtHKD,0);

					DECLARE cur2 CURSOR LOCAL FOR
					SELECT 
						q.RowID, q.wCurrCode, q.wFxRate , q.wInAmt, q.wInAmtHKD, q.wTotSetAmt, q.wTotSetAmtHKD
					FROM eBFTran q 
					INNER JOIN mSettlePeriod sp ON q.wPeriodCodeIn = sp.wPeriodCodeIn
					LEFT JOIN mCompany c ON c.wCompNo = q.wCompNo
					WHERE (ISNULL(@cLocation, '') = '' OR c.wLocation = @cLocation) AND 
							(ISNULL(@cLocationGrp, '') = '' OR c.wLocationGrp = @cLocationGrp) AND 
							((@cIsShare = 1 AND c.wDrinkGrp = 0) OR (@cIsShare = 0 AND c.wDrinkGrp = 1)) AND --是否通用根據wDrinkGrp判斷，1表示永利，0表示通用
							q.wAgentCodeIn = @cFrAgentCodeIn AND q.wInAmt > 0 AND q.wStatus = 'O' AND
							q.wItemGrp = N'DRINK' AND q.wActionType = '' AND
							(q.wExpirePeriod = '' OR q.wExpirePeriod >= Substring(@cPeriodCodeIn, 4, 6)) AND
							((sp.wYear + sp.wMonth) <= Substring(@cPeriodCodeIn, 4, 6)) AND 
							q.wCurrCode = @cCurrCode  AND
							q.wPointType = @cPointType
					ORDER BY q.wExpirePeriod, sp.wYear, sp.wMonth
					OPEN cur2
					FETCH NEXT FROM cur2 INTO @dRowID, @dCurrCode,  @dFxRate , @dInAmt, @dInAmtHKD, @dTotSetAmt, @dTotSetAmtHKD
					WHILE @curSetAmt > 0 AND @@FETCH_STATUS = 0
					BEGIN
							
						SET @setAmt = 0;
						SET @setAmtHKD = 0;
						--Update Header
						SET @setAmt = CASE WHEN (@dInAmt - @dTotSetAmt) >= @curSetAmt THEN @curSetAmt ELSE ISNULL(@dInAmt - @dTotSetAmt, 0) END;
						--SET @curSetAmt = @curSetAmt - @setAmt;

						--原先這裡是用目前相應地區的匯率,而積分轉的話應該要跟回原來的匯率
						--SET @setAmtHKD = CASE WHEN (@dInAmtHKD - @dTotSetAmtHKD) >= @curSetAmtHKD THEN @curSetAmtHKD ELSE ISNULL(@dInAmtHKD - @dTotSetAmtHKD, 0) END;
						--SET @curSetAmtHKD = @curSetAmtHKD - @setAmtHKD;
						--這裡扣取wAmtHKD的時候先用原來的wFxRate,
						SET @setAmtHKD = CASE WHEN (@dInAmtHKD - @dTotSetAmtHKD) >= (@curSetAmt * @dFxRate) THEN (@curSetAmt * @dFxRate) ELSE ISNULL(@dInAmtHKD - @dTotSetAmtHKD, 0) END;
                        SET @curSetAmt = @curSetAmt - @setAmt;
						    
						Set @dTotSetAmt = @dTotSetAmt + @setAmt;
						Set @dTotSetAmtHKD = @dTotSetAmtHKD + @setAmtHKD;
						SELECT @pBFTranXML = 
							(SELECT 
								q.[RowID],q.[wCompNo],q.[wCageCodeIn],q.[wPeriodCodeIn],q.[wDate],q.[wShift],q.[wCurDateTime],q.[wTranNo],q.[wAgentCodeIn],q.[wFrAgentCodeIn],q.[wCurrCode],q.[wInAmt],q.[wOutAmt],q.[wExpirePeriod]
									,q.[wActionType],q.[wItemGrp],q.[wRemark],q.[wUpdBy],q.[wUpdDt],q.[wSettleTranNo],q.[wPeriodCodeIn_Process],q.[wBFRID],q.[wSettleInstantTranNo],q.[wFxRate],q.[wInAmtHKD],q.[wOutAmtHKD],q.[wExpGroup]
									,wTotSetAmt = @dTotSetAmt
									,wTotSetAmtHKD = @dTotSetAmtHKD
									,wLastSettleDate = (SELECT CASE WHEN @cDate > MAX(s.wDate) THEN @cDate ELSE MAX(s.wDate) END FROM eBFTranSettle sd LEFT JOIN eBFTran s on s.RowID = sd.wSettleRID WHERE sd.wBFRID = q.RowID)
									,wStatus = CASE WHEN q.wInAmt = @dTotSetAmt THEN 'C' ELSE 'O' END
									,wPointType, wMonthlyInterestRID
							FROM eBFTran q WHERE RowID = @dRowID FOR XML RAW('Record'), ROOT('DataSet'))

						EXEC [spa].[SetBFTran] @pBFTranXML,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

						--新增一條扣減記錄,這個時候的輸入期應該要同原來一樣,如果要同轉的時候一樣,用下面注釋的這個
						--SELECT @pBFTranXML =
						--	(SELECT 
						--		RowID = 0,q.[wCompNo],q.[wCageCodeIn],wPeriodCodeIn = @cPeriodCodeIn,q.[wDate],q.[wShift],wCurDateTime = @cCurDateTime,wTranNo = NULL,q.[wAgentCodeIn],wFrAgentCodeIn = '',q.[wCurrCode],wInAmt = 0,wOutAmt = @setAmt,q.[wExpirePeriod]
						--			,wActionType = 'ADJ',wItemGrp = N'DRINK',wRemark = @cRemark,wUpdBy = @cUpdBy,wUpdDt = @cUpdDt,wSettleTranNo = '',wPeriodCodeIn_Process = (CONCAT(CAST(q.[wCompNo] as VARCHAR(14)),'_',SUBSTRING(@cPeriodCodeIn, 4, 6),'_00')),wBFRID = NULL,wSettleInstantTranNo = NULL,q.[wFxRate],wInAmtHKD = 0,wOutAmtHKD = @setAmtHKD,wExpGroup = NULL
						--			,wTotSetAmt = 0
						--			,wTotSetAmtHKD = 0
						--			,wLastSettleDate = NULL
						--			,wStatus = 'O'
						--			,q.[wPointType]
						--			,wMonthlyInterestRID = NULL
						--			,wIsTransfer = 'Y'
						--			,wGuid = @sGUID
						--	FROM eBFTran q WHERE RowID = @dRowID FOR XML RAW('Record'), ROOT('DataSet'))

						--新增一條扣減記錄,輸入期同轉的輸入期一樣
						SELECT @pBFTranXML =
							(SELECT 
								RowID = 0,q.[wCompNo],q.[wCageCodeIn],q.[wPeriodCodeIn],q.[wDate],q.[wShift],wCurDateTime = @cCurDateTime,wTranNo = NULL,q.[wAgentCodeIn],wFrAgentCodeIn = '',q.[wCurrCode],wInAmt = 0,wOutAmt = @setAmt,q.[wExpirePeriod]
									,wActionType = 'ADJ',wItemGrp = N'DRINK',wRemark = @cRemark,wUpdBy = @cUpdBy,wUpdDt = @cUpdDt,wSettleTranNo = '',q.[wPeriodCodeIn_Process],wBFRID = NULL,wSettleInstantTranNo = NULL,q.[wFxRate],wInAmtHKD = 0,wOutAmtHKD = @setAmtHKD,wExpGroup = NULL
									,wTotSetAmt = 0
									,wTotSetAmtHKD = 0
									,wLastSettleDate = NULL
									,wStatus = 'O'
									,q.[wPointType]
									,wMonthlyInterestRID = NULL
									,wIsTransfer = 'Y'
									,wGuid = @sGUID
							FROM eBFTran q WHERE RowID = @dRowID FOR XML RAW('Record'), ROOT('DataSet'))

						INSERT INTO @sReturnRowID
						EXEC [spa].[SetBFTran] @pBFTranXML,'I',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
						--獲取新插入扣減記錄的RowID
						SELECT TOP 1 @cRowID = RowID FROM @sReturnRowID
						DELETE FROM @sReturnRowID WHERE RowID = @cRowID

						SELECT @cCompNo = wCompNo,@cCageCodeIn = wCageCodeIn FROM eBFTran WHERE RowID = @dRowID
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
								wUpdDt = @cUpdDt,
								wGuid = @sGUID
							FOR XML RAW('Record'), ROOT('DataSet'))

						EXEC [spa].[SetBFTranSettle] @pBFTranSettleXML,'I',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

						--插入新戶口的數據
						SELECT @pBFTranXML =
							(SELECT 
								RowID = 0,q.[wCompNo],q.[wCageCodeIn],q.[wPeriodCodeIn],q.[wDate],q.[wShift],wCurDateTime = @cCurDateTime,wTranNo = NULL,wAgentCodeIn = @cToAgentCodeIn,wFrAgentCodeIn = '',q.[wCurrCode],wInAmt = @setAmt,wOutAmt = 0,q.[wExpirePeriod]
									,wActionType = '',wItemGrp = N'DRINK',wRemark = @cRemark,wUpdBy = @cUpdBy,wUpdDt = @cUpdDt,wSettleTranNo = '',q.[wPeriodCodeIn_Process],wBFRID = NULL,wSettleInstantTranNo = NULL,q.[wFxRate],wInAmtHKD = @setAmtHKD,wOutAmtHKD = 0,wExpGroup = NULL
									,wTotSetAmt = 0
									,wTotSetAmtHKD = 0
									,wLastSettleDate = NULL
									,wStatus = 'O'
									,q.[wPointType]
									,wMonthlyInterestRID = NULL
									,wIsTransfer = 'Y'
									,wGuid = @sGUID
							FROM eBFTran q WHERE RowID = @dRowID FOR XML RAW('Record'), ROOT('DataSet'))

						EXEC [spa].[SetBFTran] @pBFTranXML,'I',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

						FETCH NEXT FROM cur2 INTO @dRowID, @dCurrCode,  @dFxRate , @dInAmt, @dInAmtHKD, @dTotSetAmt, @dTotSetAmtHKD
					END
					CLOSE cur2
					DEALLOCATE cur2
					END
                ELSE IF @pActionType = 'U' BEGIN
				    --在Update eBFTranTransfer備註的時候暫時不需要update eBFTran 和 eBFTranSettle的備註
					SELECT @pXML = 
						(SELECT 
						     RowID = @cRowID, wGuid = @cGuid, wLocation = @cLocation, wLocationGrp = @cLocationGrp,
							 wFrAgentCodeIn = @cFrAgentCodeIn, wToAgentCodeIn = @cToAgentCodeIn, wTotalAmt = @cTotalAmt,
							 wPeriodCodeIn = @cPeriodCodeIn, wCurrCode = @cCurrCode, wIsShare = @cIsShare,
							 wPointType = @cPointType, wRemark = @cRemark, wCurDateTime = @cCurDateTime,
							 wUpdBy = @cUpdBy, wUpdDt = @cUpdDt
							 FOR XML RAW('Record'), ROOT('DataSet'))
					EXEC [spa].[SetBFTranTransfer] @pXML,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
				END
				ELSE IF @pActionType = 'D' BEGIN

				    --判斷是否有扣減記錄,如果扣減記錄存在,則不能刪除
				    IF((SELECT SUM(wTotSetAmt) FROM eBFTran WHERE wGuid = @cGuid AND wIsTransfer = 'Y' AND wAgentCodeIn = @cToAgentCodeIn) <> 0)
					BEGIN
						SET @pErrCode = 1
						SET @pErrMsg = N'扣減記錄存在,不能刪除'
						RAISERROR (@pErrMsg, 11, 1)
					END

					SELECT @pBFTranXML = 
						(SELECT 
							e.[RowID],e.[wCompNo],e.[wCageCodeIn],e.[wPeriodCodeIn],e.[wDate],e.[wShift],e.[wCurDateTime],e.[wTranNo],e.[wAgentCodeIn],e.[wFrAgentCodeIn],e.[wCurrCode],e.[wInAmt],e.[wOutAmt],e.[wExpirePeriod]
							,e.[wActionType],e.[wItemGrp],e.[wRemark],e.[wUpdBy],e.[wUpdDt],e.[wSettleTranNo],e.[wPeriodCodeIn_Process],e.[wBFRID],e.[wSettleInstantTranNo],e.[wFxRate],e.[wInAmtHKD],e.[wOutAmtHKD],e.[wExpGroup]
							,e.wTotSetAmt - s.wAmount AS wTotSetAmt
							,e.wTotSetAmtHKD- s.wAmountHKD AS wTotSetAmtHKD
							,wLastSettleDate = (SELECT MAX(s.wDate) FROM eBFTranSettle sd LEFT JOIN eBFTran s on s.RowID = sd.wSettleRID WHERE sd.wBFRID = e.RowID AND sd.wGuid <> @cGuid)
							,wStatus = CASE WHEN e.wInAmt = e.wTotSetAmt - s.wAmount THEN 'C' ELSE 'O' END
							,e.wPointType, wMonthlyInterestRID
						FROM  eBFTran e INNER JOIN eBFTranSettle s ON e.RowID = s.wBFRID --(SELECT TOP 1 * FROM  ORDER BY wUpdDt DESC)
						WHERE s.wGuid = @cGuid  FOR XML RAW('Record'), ROOT('DataSet'))
						
					EXEC [spa].[SetBFTran] @pBFTranXML,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

					--刪除eBFTranSettle中wGuid = @cGuid
					SELECT @pBFTranSettleXML = 
						(SELECT * 
						FROM eBFTranSettle WHERE wGuid = @cGuid
						FOR XML RAW('Record'), ROOT('DataSet'))
					EXEC [spa].[SetBFTranSettle] @pBFTranSettleXML,'D',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

					--刪除eBFTranSettle中wGuid = @cGuid AND wIsTransfer = 'Y'的扣減記錄  和 新增的新戶口新記錄
					SELECT @pBFTranXML = 
						(SELECT * 
						FROM eBFTran WHERE wGuid = @cGuid AND wIsTransfer = 'Y'
						FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC [spa].[SetBFTran] @pBFTranXML,'D',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

					--刪除eBFTranTransfer的數據
					SELECT @pXML = 
						(SELECT 
						     RowID = @cRowID, wGuid = @cGuid, wLocation = @cLocation, wLocationGrp = @cLocationGrp,
							 wFrAgentCodeIn = @cFrAgentCodeIn, wToAgentCodeIn = @cToAgentCodeIn, wTotalAmt = @cTotalAmt,
							 wPeriodCodeIn = @cPeriodCodeIn, wCurrCode = @cCurrCode, wIsShare = @cIsShare,
							 wPointType = @cPointType, wRemark = @cRemark, wCurDateTime = @cCurDateTime,
							 wUpdBy = @cUpdBy, wUpdDt = @cUpdDt
							 FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC [spa].[SetBFTranTransfer] @pXML,'D',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
					
				END
			END

			FETCH NEXT FROM cur1 INTO @cRowID, @cGuid,@cLocation,@cLocationGrp,@cFrAgentCodeIn,@cToAgentCodeIn,@cTotalAmt,@cPeriodCodeIn,@cCurrCode,@cIsShare,@cPointType,@cRemark,@cCurDateTime,@cUpdBy,@cUpdDt
		END
		CLOSE cur1
		DEALLOCATE cur1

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
