
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [test].[Sync_OperateSettle_ForApiQueue]
	-- Add the parameters for the stored procedure here
	/*
	exec [test].[Sync_OperateSettle_ForApiQueue] 10,'2017-03-20',''
	*/
  @pSettleCount   INT,
  @pCurDateTime DATETIME2,
  @pRemainSyncCount  int OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	 DECLARE @pMsg nvarchar(500),
			@sRowID  bigint,
			@sMinTempRowID BIGINT,
			@sMaxTempRowID BIGINT,
			@sOperateTranDtlRID BIGINT,
		    @sOperateTranRID BIGINT,
			@sCompNo INT,
			@pRtnCode INT,
			@sStatusOperate VARCHAR(5) = '',
			@sUpdBy BIGINT
	 DECLARE @sTbOperateTran AS table(
		wTempRowID BIGINT IDENTITY(1,1) PRIMARY KEY,
		RowID  bigint,
		wOperateTranRID BIGINT
	)


		--結算
		INSERT INTO @sTbOperateTran(RowID,wOperateTranRID)
		SELECT TOP(@pSettleCount) otd.RowID, otd.wOperateTranRID
		FROM [dbo].[tmpSyncSettle] otd
		WHERE wIsSync = 'N' AND wIsSectionReady = 'Y'
		ORDER BY otd.RowID

		SELECT @sMinTempRowID = MIN(wTempRowID),@sMaxTempRowID=MAX((wTempRowID)) FROM @sTbOperateTran
		WHILE @sMinTempRowID <= @sMaxTempRowID
		BEGIN
			--print(@sMinTempRowID)
			SELECT @sOperateTranRID = ot.wOperateTranRID,@sRowID = RowID
			FROM @sTbOperateTran ot
			WHERE ot.wTempRowID = @sMinTempRowID

			BEGIN TRY
					--舊版會存在eOperateTranDtl沒數據的情況，這種不結算
			 IF (SELECT COUNT(1) FROM [dbo].[eOperateTranDtl] WHERE wOperateTranRID = @sOperateTranRID) > 0
				BEGIN
					SELECT TOP 1 @sOperateTranDtlRID =otd.RowID, @sOperateTranRID=otd.wOperateTranRID, @sCompNo=otd.wCompNo, @sStatusOperate=otd.wStatusOperate, @sUpdBy=otd.wUpdBy
					FROM [dbo].[eOperateTranDtl] otd
					WHERE otd.wOperateTranRID =  @sOperateTranRID
					ORDER BY otd.RowID

					--注意：已經結算的需要從新算過之後Update eOperateTranSettleDtl的數據（wCapitalCommission,wCommissionHKD,wRealWinLossHKD） 
					--需要新建一個sp,參考eOperateTempSettleProcess,刪除和插入數據到eOperateTranSettle的部分屏蔽掉即可，
					IF (SELECT COUNT(*) FROM eOperateTranSettle WHERE wOperateTranRID = @sOperateTranRID AND wType NOT LIKE 'TEMP_%') > 0 BEGIN
						--PRINT('begin set eOperateTranSettleDtl')
						EXEC [test].[Sync_OperateTempSettleProcess] @sCompNo, @sOperateTranRID, @sUpdBy, @sCompNo, @pRtnCode OUTPUT, @pMsg OUTPUT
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
				
							EXEC [spa].[eOperateTempSettleProcess] @sCompNo, @sOperateTranRID, @sUpdBy, @sCompNo, @sCurSettleDate, @sSettleShift, @pRtnCode OUTPUT, @pMsg OUTPUT

							--PRINT('end temp settle')

							IF @pMsg <>  '' AND @pMsg <> 'OK'
							BEGIN
								RAISERROR(@pMsg,16,1);
							END
						END
					END
				END
	
			END TRY
			BEGIN CATCH
				SELECT @pMsg = ERROR_MESSAGE();
				print(@pMsg);
				print('----------------error-------')
			END CATCH	
			--print('----------------ok-------')
	
			IF @pMsg = '' OR @pMsg = 'OK'
			BEGIN
				UPDATE [dbo].[tmpSyncSettle] SET wIsSync = 'Y', wIsSettled = 'Y',wSyncDate = GETDATE(),wSettledDate = GETDATE()
				WHERE RowID = @sRowID;
			END
			ELSE 
			BEGIN
				UPDATE [dbo].[tmpSyncSettle] SET wIsSync = 'Y', wIsSettled = 'N',wSyncDate = GETDATE(),wRemark = @pMsg
				WHERE RowID = @sRowID;
			END

     		SET @sMinTempRowID = @sMinTempRowID + 1
	   END


	  SELECT @pRemainSyncCount = COUNT(1) 		FROM [dbo].[tmpSyncSettle] otd
		WHERE wIsSync = 'N' AND wIsSectionReady = 'Y';

END