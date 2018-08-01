create PROCEDURE [test].[Sync_RollsMary_To_RollsMary_Operate_Settle_New](
	--/*
	--版面:	營運管理
	--Remark: Sync RollsMary data to RollsMary_Operate

	--DECLARE @pRtnCode INT,@pMsg NVARCHAR(MAX)
    --EXEC [test].[Sync_RollsMary_To_RollsMary_Operate] @pRtnCode OUTPUT,@pMsg OUTPUT
	--SELECT @pRtnCode,@pMsg
	--*/
	@pRtnCode AS INT = 0 OUTPUT,
	@pMsg AS NVARCHAR(MAX) = '' OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sOperateTranDtlRID BIGINT,
		        @sOperateTranRID BIGINT,
				@sCompNo INT,
				@sStatusOperate VARCHAR(5) = '',
				@sUpdBy BIGINT

	BEGIN TRY

		CREATE TABLE #sOperateTran(
		      wTempRowID BIGINT IDENTITY(1,1) PRIMARY KEY,
			  RowID BIGINT
		)

		INSERT INTO #sOperateTran (RowID)
		SELECT RowID
		FROM [dbo].[eOperateTran]
		ORDER BY RowID

		DECLARE @sMinTempRowID BIGINT,
				@sMaxTempRowID BIGINT

		SELECT @sMinTempRowID = MIN(wTempRowID),@sMaxTempRowID=MAX((wTempRowID)) FROM #sOperateTran
		WHILE @sMinTempRowID <= @sMaxTempRowID
		BEGIN
			SELECT @sOperateTranRID = ot.RowID
			FROM #sOperateTran ot
			WHERE ot.wTempRowID = @sMinTempRowID

			IF (SELECT COUNT(1) FROM [dbo].[eOperateTranDtl] WHERE wOperateTranRID = @sOperateTranRID) > 0
			BEGIN
				SELECT TOP 1 @sOperateTranRID=otd.wOperateTranRID, @sCompNo=otd.wCompNo, @sStatusOperate=otd.wStatusOperate, @sUpdBy=otd.wUpdBy
				FROM [dbo].[eOperateTranDtl] otd
				WHERE otd.wOperateTranRID =  @sOperateTranRID
				ORDER BY otd.RowID DESC

				--注意：已經結算的需要從新算過之後Update eOperateTranSettleDtl的數據（wCapitalCommission,wCommissionHKD,wRealWinLossHKD） 
				--需要新建一個sp,參考eOperateTempSettleProcess,刪除和插入數據到eOperateTranSettle的部分屏蔽掉即可，
				--SELECT @sOperateTranSettleCnt = COUNT(1) FROM #sOperateTranSettle WHERE wOperateTranRID = @sOperateTranRID AND wType NOT LIKE 'TEMP_%'
				IF @sStatusOperate = '11' BEGIN
					--PRINT('begin set eOperateTranSettleDtl')
					--EXEC [test].[Sync_OperateTempSettleProcess] @sCompNo, @sOperateTranRID, @sUpdBy, @sCompNo, @pRtnCode OUTPUT, @pMsg OUTPUT
					--PRINT('end set eOperateTranSettleDtl')

					IF @pMsg <>  '' AND @pMsg <> 'OK'
					BEGIN
						RAISERROR(@pMsg,16,1);
					END
				END
				ELSE
				BEGIN
					--臨時計算
					--如果單的狀態為 要求離場(6) 或者 已經離場(10)
					IF @sStatusOperate = '6' OR @sStatusOperate = '10'
					BEGIN
						--注意:這裡要調用eOperateTempSettleProcess
						--需要從RollsMary那邊獲取pCurSettleDate 和 pSettleShift這兩個參數
						--PRINT('begin temp settle')

						DECLARE @sCurSettleDate DATETIME2,
								@sSettleShift CHAR(1)

						SELECT @sCurSettleDate = wDate, @sSettleShift = c.wShift
						FROM [RollsMary].[dbo].[eCompShift] c
						WHERE c.wComplete = 0
				
						--EXEC [spa].[eOperateTempSettleProcess] @sCompNo, @sOperateTranRID, @sUpdBy, @sCompNo, @sCurSettleDate, @sSettleShift, @pRtnCode OUTPUT, @pMsg OUTPUT

						--PRINT('end temp settle')

						IF @pMsg <>  '' AND @pMsg <> 'OK'
						BEGIN
							RAISERROR(@pMsg,16,1);
						END
					END
				END
			END

			SET @sMinTempRowID = @sMinTempRowID + 1
		END

		IF OBJECT_ID('tempdb..#sOperateTran') IS NOT NULL
		DROP TABLE #sOperateTran
		IF OBJECT_ID('tempdb..#sOperateTranDtl') IS NOT NULL
		DROP TABLE #sOperateTranDtl
		IF OBJECT_ID('tempdb..#sOperateTranSettle') IS NOT NULL
		DROP TABLE #sOperateTranSettle

	
	END TRY
	BEGIN CATCH
		--IF XACT_STATE() != 0
		--	AND @@trancount > 0
		--BEGIN
		--	CLOSE settle_cursor;
		--	DEALLOCATE settle_cursor;
		--END
		SELECT @pMsg = ERROR_MESSAGE();
		PRINT('@pMsg:'+@pMsg);
		PRINT('@sOperateTranRID:'+ CAST(@sOperateTranRID AS VARCHAR(100)));
		IF OBJECT_ID('tempdb..#sOperateTran') IS NOT NULL
		DROP TABLE #sOperateTran
	END CATCH	
END