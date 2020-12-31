
CREATE PROCEDURE [test].[Sync_RollsMary_To_RollsMary_Operate](
	--/*
	--版面:	營運管理
	--Remark: Sync RollsMary data to RollsMary_Operate

	--DECLARE @pRtnCode INT,@pMsg NVARCHAR(MAX)
 --   EXEC [test].[Sync_RollsMary_To_RollsMary_Operate] @pRtnCode OUTPUT,@pMsg OUTPUT
	--SELECT @pRtnCode,@pMsg

	--	DECLARE @pRtnCode INT,@pMsg NVARCHAR(MAX)
 --   EXEC [test].[Sync_RollsMary_To_RollsMary_Operate_Old] @pRtnCode OUTPUT,@pMsg OUTPUT
	--SELECT @pRtnCode,@pMsg
	--*/
	@pRtnCode AS INT = 0 OUTPUT,
	@pMsg AS NVARCHAR(MAX) = '' OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sTmpOperateTranDtlRID BIGINT,
			 @sTmpCapitalTempSMSStr VARCHAR(100);

	BEGIN TRY
        DECLARE @sOpAmt TABLE(
			RowId INT IDENTITY(1, 1),
			wOperateTranDtlRID BIGINT,
			wAmount NUMERIC(18,4)
		)

		DECLARE @sDtStartDate AS DATETIME;
		SET @sDtStartDate = GETDATE();

		DECLARE @sOpdCapital AS TABLE (
			wRowNum INT IDENTITY(1, 1),
			RowID BIGINT,wOperateTranRID BIGINT,wOperateTranDtlRID BIGINT,wSeqNo INT,wSectionNo INT,wStep INT,wCompNo INT,
	                wCurDateTime DATETIME2(7),wIsFromRollex BIT,wType VARCHAR(15),wOpAmount NUMERIC(18, 4),
					wCurCapital NUMERIC(18, 4),wRemark NVARCHAR(1000),wUpdBy BIGINT,wUpdDt DATETIME2(7)
	)
		
		CREATE TABLE #sOperateTranDtl(
		      wMainRowNum BIGINT IDENTITY(1,1) PRIMARY KEY,
			  RowID BIGINT,
			  wOperateTranRID BIGINT,
			  wCompNo INT,
			  wStatusOperate VARCHAR(4),
			  wUpdBy  BIGINT
		)

		

		DECLARE @sCapitalTempSMSStr VARCHAR(100),
			    @sOpAmount NUMERIC(18,4),
				@sOperateTranDtlCapitalXML XML,
				@sCapitalRowID INT,
				@sWinLossRowID INT,
				@sLastCapital NUMERIC(18,4),
				@sStep        INT,
				@sCurCapital  NUMERIC(18,4),
				@sRecCount				INT = 0,
				@sRuningIndex			INT = 1

		--DECLARE @sBeginTranCount INT = 0
		--SET @sBeginTranCount = @@trancount;

		-- INSERT INTO TABLE
		--IF @sBeginTranCount = 0 BEGIN
	 --       BEGIN TRAN
	 --   END
						
		
		---update eOperateTranDtl 
		---注意：還需要update的字段wTotCapitalTempSMS,需要拆成 ‘+’分開的
		UPDATE [dbo].[eOperateTranDtl] SET wLastSectionNo = 1,wLastSectionRolling = wRolling, wLastSectionWinLoss = wWinLoss,wLastRolling = wRolling,wLastWinLoss = wWinLoss,wTotCapitalTempSMS = CASE WHEN ISNULL(wCapitalTempSMSStr,'') = '' THEN 0 ELSE (SELECT SUM(CAST(REPLACE(item,',','') AS NUMERIC(18,4))) FROM dbo.fnSplit(wCapitalTempSMSStr,'+')) END

		--update eOperateTranComp
		UPDATE [dbo].[eOperateTranComp] SET wSectionNo = 1

		DECLARE @sOperateTranDtlRID BIGINT,
		        @sOperateTranRID BIGINT,
				@sCompNo INT,
				@sStatusOperate VARCHAR(5) = '',
				@sUpdBy BIGINT
				
		DECLARE @sMinTempRowID BIGINT,
				@sMaxTempRowID BIGINT
		


		INSERT INTO #sOperateTranDtl(RowID,wOperateTranRID,wCompNo,wStatusOperate,wUpdBy)
		SELECT otd.RowID, otd.wOperateTranRID, otd.wCompNo, otd.wStatusOperate, otd.wUpdBy
		FROM [dbo].[eOperateTranDtl] otd
		--WHERE RowID <10257  --重要這一句要去掉 ***********
		ORDER BY otd.wOperateTranRID

		SELECT @sMinTempRowID = MIN(wMainRowNum),@sMaxTempRowID=MAX((wMainRowNum)) FROM #sOperateTranDtl
		

		WHILE @sMinTempRowID <= @sMaxTempRowID
		BEGIN
			IF((@sMinTempRowID/300)*300 - @sMinTempRowID) = 0
			BEGIN
				PRINT(@sMinTempRowID);
				DECLARE @sPass int,
						@sRemain  int;
				set @sPass = (DATEDIFF(MINUTE,@sDtStartDate,GETDATE()));
				set @sRemain = @sPass * (@sMaxTempRowID/@sMinTempRowID);
				PRINT(N'已經運行' +CAST(@sPass AS NVARCHAR) + N'分鐘');
				PRINT(N'預計還要運行' +CAST(@sRemain AS NVARCHAR) + N'分鐘');
				SELECT N'已經運行' +CAST(@sPass AS NVARCHAR) + N'分鐘' AS wMsg,N'預計還要運行' +CAST(@sRemain AS NVARCHAR) + N'分鐘' as wMsg2;
			END

			SELECT 
			@sOperateTranDtlRID =RowID , @sOperateTranRID =wOperateTranRID , @sCompNo = wCompNo, @sStatusOperate = wStatusOperate, @sUpdBy = wUpdBy
			FROM #sOperateTranDtl WHERE wMainRowNum = @sMinTempRowID;

			IF (SELECT COUNT(1) FROM [dbo].[eOperateTranSettleDtl] WHERE wOperateTranDtlRID = @sOperateTranDtlRID) = 0
			BEGIN
				INSERT INTO
					[dbo].[eOperateTranSettleDtl](wOperateTranSettleRID,wOperateTranRID,wOperateTranDtlRID,wCurDateTime,
												wSectionNo,wOperateCompRID,wCommRate,wRatio,wMutiplyPercentage,wRolling,
												wWinLoss,wCapital,wCapitalTemp,wCapitalTempSMS,wCapitalTempSMSStr,
												wCapitalCommission,wCommissionHKD,wRealWinLossHKD,wUpdBy,wUpdDt,wSettleDateTime,wRemark)
				SELECT  ISNULL(ots.RowID,0) AS  wOperateTranSettleRID, otd.wOperateTranRID, otc.wOperateTranDtlRID,otd.wCurDateTime AS wCurDateTime, 
						otc.wSectionNo, otc.wOperateCompRID, otd.wCommRate, otc.wRatio, otd.wMutiplyPercentage, otd.wLastSectionRolling AS wRolling, otd.wLastSectionWinLoss AS wWinLoss, 
						wCapital, 0 AS wCapitalTemp, 0 AS wCapitalTempSMS, wCapitalTempSMSStr,0 AS wCapitalCommission,0 AS wCommissionHKD,
						0 AS wRealWinLossHKD, otd.wUpdBy AS wUpdBy, otd.wUpdDt AS wUpdDt, NULL AS wSettleDateTime,otd.wRemark
						FROM [dbo].[eOperateTranComp] AS otc INNER JOIN
							 [dbo].[eOperateTranDtl] AS otd  ON otc.wOperateTranDtlRID = otd.RowID AND otc.wSectionNo = otd.wLastSectionNo LEFT JOIN
							 [dbo].[eOperateTranSettle] AS ots ON ots.wOperateTranRID = otd.wOperateTranRID AND ots.wOperateCompRID = otc.wOperateCompRID
						WHERE  otc.wOperateTranDtlRID = @sOperateTranDtlRID 
			END
		    
			IF (SELECT COUNT(1) FROM [dbo].[eOperateTranDtlSection] WHERE wOperateTranDtlRID = @sOperateTranDtlRID) = 0
			BEGIN
				INSERT INTO 
					[dbo].[eOperateTranDtlSection](wOperateTranRID,wOperateTranDtlRID,wSectionNo,wCurDateTime,
						wCapital,wRolling,wWinLoss,wAmount,wOpenBalance,
						wOnTableCapitalAmt,wMutiplyPercentage,wCapitalTempSMSStr,wUpdBy,wUpdDt,
						wRemark)
				SELECT otd.wOperateTranRID, otd.RowID AS wOperateTranDtlRID, otd.wLastSectionNo, otd.wCurDateTime AS wCurDateTime, 
						otd.wCapital, otd.wLastSectionRolling AS wRolling, otd.wLastSectionWinLoss AS wWinLoss, otd.wAmount, otd.wOpenBalance, otd.wOnTableCapitalAmt,
						otd.wMutiplyPercentage, wCapitalTempSMSStr, otd.wUpdBy AS wUpdBy, otd.wUpdDt AS wUpdDt, otd.wRemark
						FROM [dbo].[eOperateTranDtl] AS otd
						WHERE  otd.RowID = @sOperateTranDtlRID
			END

			IF (SELECT COUNT(1) FROM [dbo].[eOperateTranDtlCapital] WHERE wOperateTranDtlRID = @sOperateTranDtlRID) = 0
			BEGIN
				SELECT @sCapitalTempSMSStr = wCapitalTempSMSStr
				FROM [dbo].[eOperateTranDtl]
				WHERE RowID = @sOperateTranDtlRID

				SET @sTmpOperateTranDtlRID = @sOperateTranDtlRID;
				SET @sTmpCapitalTempSMSStr =  @sCapitalTempSMSStr;

				DELETE FROM @sOpAmt
				SET @sCapitalRowID = 0
				SET @sLastCapital = 0

				INSERT INTO @sOpAmt( wOperateTranDtlRID,wAmount )
				SELECT @sOperateTranDtlRID AS wOperateTranDtlRID,(CASE WHEN ISNULL(@sCapitalTempSMSStr,'') = '' THEN (SELECT wCapital FROM eOperateTranDtl WHERE RowID = @sOperateTranDtlRID) ELSE CAST(REPLACE(item,',','') AS NUMERIC(18,4)) * 10000 END) AS wAmount FROM dbo.fnSplit(@sCapitalTempSMSStr,'+')

				SELECT TOP 1 @sCapitalRowID = RowID FROM @sOpAmt

				SELECT TOP 1 @sLastCapital = ISNULL(otdc.wCurCapital,0)
				FROM [dbo].[eOperateTranDtlCapital] otdc
				WHERE otdc.wOperateTranRID = @sOperateTranRID
				ORDER BY otdc.wStep DESC

				UPDATE oa SET wAmount = wAmount - ISNULL(@sLastCapital,0) FROM @sOpAmt oa WHERE RowId = @sCapitalRowID

				IF (SELECT ISNULL(wLastSectionWinLoss,0) FROM [dbo].[eOperateTranDtl] WHERE RowID = @sOperateTranDtlRID) <> 0
				BEGIN
					INSERT INTO @sOpAmt( wOperateTranDtlRID,wAmount )
					SELECT @sOperateTranDtlRID AS wOperateTranDtlRID,wLastSectionWinLoss AS wAmount
					FROM [dbo].[eOperateTranDtl]
					WHERE RowID = @sOperateTranDtlRID

					SELECT TOP 1 @sWinLossRowID = RowID FROM @sOpAmt ORDER BY RowId DESC
				END

			--	DELETE @sOpdCapital;
			--	INSERT INTO @sOpdCapital(RowID,wOperateTranRID,wOperateTranDtlRID,wSeqNo,wSectionNo,wStep,wCompNo,wCurDateTime,wIsFromRollex,wType,wOpAmount,
			--			wCurCapital,wRemark,wUpdBy,wUpdDt)
			--	SELECT otd.RowID,otd.wOperateTranRID, @sOperateTranDtlRID AS wOperateTranDtlRID, wSeqNo, 
			--				otd.wLastSectionNo AS wSectionNo, -1,otd.wCompNo, otd.wCurDateTime, 1 AS wIsFromRollex, (CASE WHEN ac.RowID = @sCapitalRowID THEN 'OPEN' ELSE (CASE WHEN ac.RowID = @sWinLossRowID THEN 'WINLOSS' ELSE 'ADDCAPITAL' END) END) AS wType,
			--				ac.wAmount AS wOpAmount, 0 AS wCurCapital, --wCurCapital已经放在spa.SetOperateTranDtlCapital处理
			--				otd.wRemark, otd.wUpdBy, otd.wUpdDt AS wUpdDt
			--		FROM eOperateTranDtl otd
			--		INNER JOIN @sOpAmt ac ON ac.wOperateTranDtlRID = otd.RowID
			--		WHERE otd.RowID = @sOperateTranDtlRID
				

			--	SELECT TOP 1 @sStep = ISNULL(otdc.wStep,0),@sCurCapital = ISNULL(otdc.wCurCapital,0)
			--FROM @sOpdCapital ds
			--LEFT JOIN [dbo].[eOperateTranDtlCapital] otdc ON otdc.wOperateTranRID = ds.wOperateTranRID
			--ORDER BY otdc.wStep DESC

			--SELECT @sRecCount = COUNT(*) FROM @sOpdCapital
			--SET @sRuningIndex = 1;
			--WHILE @sRuningIndex <= @sRecCount BEGIN
			--	SET @sStep = @sStep + 1;
			--	SELECT @sCurCapital = @sCurCapital + ( CASE WHEN ISNULL(wIsFromRollex,0) = 1 AND wType = 'WINLOSS' THEN 0 ELSE ISNULL(ds.wOpAmount,0) END) FROM @sOpdCapital AS ds WHERE wRowNum = @sRuningIndex --舊版是不算上輸贏數的
			--	UPDATE @sOpdCapital SET wStep = @sStep, wCurCapital = @sCurCapital WHERE wRowNum = @sRuningIndex
	  --          SET @sRuningIndex = @sRuningIndex + 1;
			--END 

			---- MAIN Logic here, example here is inserting dataset to eOperateTranDtlCapital
			--INSERT INTO 
			--	[dbo].[eOperateTranDtlCapital](wOperateTranRID,wOperateTranDtlRID,wSeqNo,wSectionNo,wStep,wCompNo,
	  --              wCurDateTime,wIsFromRollex,wType,wOpAmount,wCurCapital,wRemark,wUpdBy,wUpdDt)
			--SELECT
	  --          -- Can use dbo.fnGetAllFieldNameInTable('eOperateTranDtlCapital','','N','N','N','') to get below string
			--	wOperateTranRID,wOperateTranDtlRID,wSeqNo,wSectionNo,wStep,wCompNo,
	  --              wCurDateTime,ISNULL(wIsFromRollex,0),wType,wOpAmount,wCurCapital,wRemark,wUpdBy,ISNULL(wUpdDt,dbo.fnUTC8Now())
			--FROM
			--	@sOpdCapital

				SELECT @sOperateTranDtlCapitalXML = (SELECT otd.wOperateTranRID, @sOperateTranDtlRID AS wOperateTranDtlRID, wSeqNo, 
							otd.wLastSectionNo AS wSectionNo, otd.wCompNo, otd.wCurDateTime, 1 AS wIsFromRollex, (CASE WHEN ac.RowID = @sCapitalRowID THEN 'OPEN' ELSE (CASE WHEN ac.RowID = @sWinLossRowID THEN 'WINLOSS' ELSE 'ADDCAPITAL' END) END) AS wType,
							ac.wAmount AS wOpAmount, 0 AS wCurCapital, --wCurCapital已经放在spa.SetOperateTranDtlCapital处理
							otd.wRemark, otd.wUpdBy, otd.wUpdDt AS wUpdDt
					FROM eOperateTranDtl otd
					INNER JOIN @sOpAmt ac ON ac.wOperateTranDtlRID = otd.RowID
					WHERE otd.RowID = @sOperateTranDtlRID
					FOR XML RAW('Record'),ROOT('DataSet'));

					EXEC [test].[Sync_SetOperateTranDtlCapital]
						@pXML	= @sOperateTranDtlCapitalXML,
						@pActionType = 'I',
						@pMainCompNo = @sCompNo,
						@pNonceToken = '',
						@pErrCode	= @pRtnCode OUTPUT,
						@pErrMsg	= @pMsg		OUTPUT

					IF @pMsg <>  '' AND @pMsg <> 'OK'
					BEGIN
						--PRINT('Error------')
						PRINT(@sOperateTranDtlRID)
						PRINT(CAST(@sOperateTranDtlCapitalXML AS NVARCHAR(MAX)))
						RAISERROR(@pMsg,16,1);
					END
			END

			set @sMinTempRowID = @sMinTempRowID + 1;
		END

		--IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	 --       COMMIT
	 --   END
	 declare @sDbName nvarchar(50),
		      @sSql  nvarchar(4000),
			  @sRemainSyncCount  int,
			  @sAPILogErrMsg  nvarchar(100);

	  SELECT @sDbName = DB_NAME();			

	  SET @sSql =CONCAT('EXEC ',@sDbName,'.','[spa].[WriteApiLog]
				@pCompNo = 0,
				@pApiName = N','''SyncOperateSettle''',
				',@pQueryStr = N','''SYNCOPSETTLE''',
				',@pPostData = ''''',
				',@pTranType =','''O''',
				',@pSrc = ','''SYNC''',
				',@pResponse = ''''',
				',@pFailCnt = 0',
				',@pReferRID = ''''',
				',@pStatus = ','''O''',
				',@pActionDt = NULL',
				',@pType = ''''',
				',@pRtnCode = @sAPILogRtnCode OUTPUT',
				',@pErrMsg = @sAPILogErrMsg OUTPUT'
				);
	
			
	  EXEC sp_executesql @sSql,N'@sAPILogRtnCode int output, @sAPILogErrMsg NVARCHAR(1000) OUTPUT',@sRemainSyncCount OUTPUT ,@sAPILogErrMsg OUTPUT


		
	END TRY

	BEGIN CATCH	

		--IF XACT_STATE() != 0
		--	AND @@trancount > 0
		--BEGIN
			PRINT(ERROR_MESSAGE());
			PRINT('Error OperateTranDtlRID=')
			PRINT(@sTmpOperateTranDtlRID);
			PRINT('Error CapitalTempSMSStr=')
			PRINT(@sTmpCapitalTempSMSStr);

			--ROLLBACK TRANSACTION;

		--END
		SELECT @pMsg = ERROR_MESSAGE();
		
	END CATCH	

	 
	IF OBJECT_ID('tempdb..#sOperateTranDtl') IS NOT NULL
		DROP TABLE #sOperateTranDtl
	
	--BEGIN TRY
	--	--結算
	--	DECLARE settle_cursor SCROLL CURSOR FOR
	--	SELECT otd.RowID
	--	FROM [dbo].[eOperateTran] otd
	--	ORDER BY otd.RowID

	--	OPEN settle_cursor;
	--	FETCH NEXT FROM settle_cursor
	--	INTO @sOperateTranRID
	--	WHILE @@FETCH_STATUS = 0
	--	BEGIN
	--		--舊版會存在eOperateTranDtl沒數據的情況，這種不結算
	--	    IF (SELECT COUNT(1) FROM [dbo].[eOperateTranDtl] WHERE wOperateTranRID = @sOperateTranRID) > 0
	--		BEGIN
	--			SELECT TOP 1 @sOperateTranDtlRID =otd.RowID, @sOperateTranRID=otd.wOperateTranRID, @sCompNo=otd.wCompNo, @sStatusOperate=otd.wStatusOperate, @sUpdBy=otd.wUpdBy
	--			FROM [dbo].[eOperateTranDtl] otd
	--			WHERE otd.wOperateTranRID =  @sOperateTranRID
	--			ORDER BY otd.RowID

	--			--注意：已經結算的需要從新算過之後Update eOperateTranSettleDtl的數據（wCapitalCommission,wCommissionHKD,wRealWinLossHKD） 
	--			--需要新建一個sp,參考eOperateTempSettleProcess,刪除和插入數據到eOperateTranSettle的部分屏蔽掉即可，
	--			IF (SELECT COUNT(*) FROM eOperateTranSettle WHERE wOperateTranRID = @sOperateTranRID AND wType NOT LIKE 'TEMP_%') > 0 BEGIN
	--				PRINT('begin set eOperateTranSettleDtl')
	--				EXEC [test].[Sync_OperateTempSettleProcess] @sCompNo, @sOperateTranRID, @sUpdBy, @sCompNo, @pRtnCode OUTPUT, @pMsg OUTPUT
	--				PRINT('end set eOperateTranSettleDtl')

	--				IF @pMsg <>  '' AND @pMsg <> 'OK'
	--				BEGIN
	--					RAISERROR(@pMsg,16,1);
	--				END
	--			END
	--			ELSE
	--			BEGIN
	--				--臨時計算
	--				--如果單的狀態為 要求離場(6) 或者 已經離場(10)
	--				IF @sStatusOperate = '6' OR @sStatusOperate = '10'
	--				BEGIN
	--					--注意:這裡要調用eOperateTempSettleProcess
	--					--需要從RollsMary那邊獲取pCurSettleDate 和 pSettleShift這兩個參數
	--					PRINT('begin temp settle')

	--					DECLARE @sCurSettleDate DATETIME2,
	--							@sSettleShift CHAR(1)

	--					SELECT @sCurSettleDate = wDate, @sSettleShift = c.wShift
	--					FROM [RollsMary].[dbo].[eCompShift] c
	--					WHERE c.wComplete = 0
				
	--					EXEC [spa].[eOperateTempSettleProcess] @sCompNo, @sOperateTranRID, @sUpdBy, @sCompNo, @sCurSettleDate, @sSettleShift, @pRtnCode OUTPUT, @pMsg OUTPUT

	--					PRINT('end temp settle')

	--					IF @pMsg <>  '' AND @pMsg <> 'OK'
	--					BEGIN
	--						RAISERROR(@pMsg,16,1);
	--					END
	--				END
	--			END
	--		END

	--		FETCH NEXT FROM settle_cursor
	--		INTO @sOperateTranRID	
	--	END
	--	CLOSE settle_cursor;
	--	DEALLOCATE settle_cursor;
	--END TRY
	--BEGIN CATCH
	--	IF XACT_STATE() != 0
	--		AND @@trancount > 0
	--	BEGIN
	--		CLOSE settle_cursor;
	--		DEALLOCATE settle_cursor;
	--	END
	--	SELECT @pMsg = ERROR_MESSAGE();
	--END CATCH	
END