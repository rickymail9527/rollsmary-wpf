SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPDB_GetValue_SetPlaceQuitRollTran]
	/*
		版面:場面管理-->離場輸贏
		Remark:這個sp是RollsMary的SetPlaceQuitRollTran分Operate db的時候加上的
	*/
	@pXML XML,
	@pMainCompNo INT,
	@pCompNo INT,
	@pCustWinLoss NUMERIC(18, 4),
	@pUpdBy BIGINT,
	@pActionType CHAR(1),		--C:Check / U:Update
	@pCntProblemOperateStatusFirst INT OUTPUT,
	@pCntProblemOperateStatusSecond INT OUTPUT,
	@pMessage NVARCHAR(MAX) OUTPUT,
	@pErrMessage NVARCHAR(MAX) = '' OUTPUT 
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sDocHandle		   INT,
		    @sBeginTranCount   INT = 0,
			@sXMLStr AS NVARCHAR(MAX);

	DECLARE @sKeyList TABLE (
		wTableName   NVARCHAR(30),
	    wOperateTranDtlRID	BIGINT,
		wOperateTranRefNo VARCHAR (20),
		wRolling NUMERIC (22, 4)
	);

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	INSERT INTO @sKeyList(wTableName, wOperateTranDtlRID, wRolling)
	SELECT
	    wTableName, wOperateTranDtlRID, wRolling
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wTableName NVARCHAR(30),
		wOperateTranDtlRID	BIGINT,
		wOperateTranRefNo VARCHAR (20),
		wRolling NUMERIC (22, 4)
	);

	DECLARE @sCntRollTranOperate INT = 0

	SELECT @sCntRollTranOperate = COUNT(*)
	FROM @sKeyList
	WHERE wTableName = 'eRollTranDtlOperate'
		
	-- 有營運綁定
	IF @sCntRollTranOperate > 0
	BEGIN
		-- 檢查營運狀態
		SELECT @pCntProblemOperateStatusFirst = COUNT(*)
			FROM @sKeyList rtdo
			INNER JOIN eOperateTranDtl otd
				ON rtdo.wOperateTranDtlRID = otd.RowID
			WHERE rtdo.wTableName = 'eRollTranDtlOperate'
				AND (
					(
						otd.wStatusOperate <= 1
						OR otd.wStatusOperate >= 7
						)
					OR (
						otd.wStatusPlace = 1
						AND otd.wStatusOperate = 2
						) --未確定開場
					OR (
						otd.wStatusPlace = 2
						AND otd.wStatusOperate = 6
						) --已確認離場
					)
				AND otd.wStatusOperate <> 9

		IF @pCntProblemOperateStatusFirst > 0
		BEGIN
		   SET @pMessage = (
						SELECT wNow = GETDATE(),
							wStaffRID = @pUpdBy,
							rtdo.wOperateTranRefNo,
							rtdo.wOperateTranDtlRID,
							otd.wStatusOperate,
							otd.wStatusPlace,
							otd.wStatusSMS
						FROM @sKeyList rtdo
						INNER JOIN eOperateTranDtl otd
							ON rtdo.wOperateTranDtlRID = otd.RowID
						WHERE rtdo.wTableName = 'eRollTranDtlOperate'
							AND (
								(
									otd.wStatusOperate <= 1
									OR otd.wStatusOperate >= 7
									)
								OR (
									otd.wStatusPlace = 1
									AND otd.wStatusOperate = 2
									) --未確定開場
								OR (
									otd.wStatusPlace = 2
									AND otd.wStatusOperate = 6
									) --已確認離場
								)
						FOR XML AUTO
						)
		END

		-- 檢查訊息狀態, 是否已發離場訊息
		SELECT @pCntProblemOperateStatusSecond = COUNT(*)
		FROM @sKeyList rtdo 
		INNER JOIN eOperateTranDtl otd WITH (NOLOCK)
			ON rtdo.wOperateTranDtlRID = otd.RowID
		WHERE rtdo.wTableName = 'eRollTranDtlOperate'
			AND otd.wStatusSMS < 1
			AND otd.wStatusOperate NOT IN ('1','9') --OP#20401,設定中/已取消， 可以離場

		IF @pCntProblemOperateStatusSecond > 0
		BEGIN
			RETURN;
		END

	
	END
	BEGIN TRY
		/*
			當執行RollsMary的SetPlaceQuitRollTran返回OK的時候,才Update
		*/
		--IF @sBeginTranCount = 0 BEGIN
		--	BEGIN TRAN 
		--END

		IF @pActionType = 'U' BEGIN

			DECLARE @sOperateTranDtlRID  BIGINT,
					@sOperateTranRID   BIGINT,
					@sCurrentDateTime  DATETIME,
					@pSettleShift char(1),
					@sCurSettleDate DATETIME,
					@pRtnCode INT;

			SET @sCurrentDateTime = GETDATE();
			SET @sCurSettleDate = GETDATE();

					    
			--eOperateTranDtlCapital 上下數
			/*
			2017-3-9 強制離場不改變營運記錄的轉碼數及其它

		   DECLARE  @sRtnCode INT;

		   SELECT @sXMLStr = (SELECT wOperateTranRID, otd.RowID AS wOperateTranDtlRID,wSeqNo,otd.wLastSectionNo AS wSectionNo,
					wCompNo, @sCurrentDateTime AS wCurDateTime, 'WINLOSS' AS wType, @pCustWinLoss AS wOpAmount,wRemark, @pUpdBy AS wUpdBy,@sCurrentDateTime AS wUpdDt
					FROM @sKeyList rtdo
					INNER JOIN eOperateTranDtl otd
				ON rtdo.wOperateTranDtlRID = otd.RowID
			WHERE otd.wStatusOperate IN ('1', '2', '3', '4', '5', '6','7')
				AND rtdo.wTableName = 'eRollTran'
			 FOR XML RAW('Record'),ROOT('DataSet'));

			 EXEC [spa].[SetOperateTranDtlCapital] @sXMLStr, 'I', @pCompNo, NULL,@sRtnCode OUTPUT, @pErrMessage OUTPUT;
			 IF @pErrMessage <>  '' AND @pErrMessage <> 'OK'
			 BEGIN
				 RAISERROR(@pErrMessage,16,1);
			 END

			UPDATE otds 
					  SET wRolling = ISNULL(rtdo.wRolling, 0),
					       wWinLoss =  ISNULL(@pCustWinLoss, 0),
						   wCapital = otds.wCapital + ISNULL(@pCustWinLoss, 0),
						   wUpdBy = @pUpdBy,
							wUpdDt = GETDATE()
				FROM [dbo].[eOperateTranDtlSection] AS otds 
					INNER JOIN
					 @sKeyList rtdo 
						ON otds.wOperateTranDtlRID = otds.wOperateTranDtlRID
					INNER JOIN eOperateTranDtl otd
						ON rtdo.wOperateTranDtlRID = otd.RowID
					WHERE otd.wStatusOperate IN ('1', '2', '3', '4', '5', '6','7')
						AND rtdo.wTableName = 'eRollTran' AND otds.wSectionNo = otd.wLastSectionNo;


			--- Update 營運
			UPDATE otd
			SET wStatusOperate = '10',
				wStatusPlace = '2',
				--wRolling = ISNULL(rtdo.wRolling, 0),
				--otd.wWinLoss = ISNULL(@pCustWinLoss, 0),
				wRolling = ISNULL(rtdo.wRolling, 0) + otd.wRolling,
				otd.wWinLoss = ISNULL(@pCustWinLoss, 0) + otd.wWinLoss,
				wLastSectionRolling = ISNULL(rtdo.wRolling, 0),
				wLastRolling =  ISNULL(rtdo.wRolling, 0),
				wLastSectionWinLoss = ISNULL(@pCustWinLoss, 0),
				wLastWinLoss = ISNULL(@pCustWinLoss, 0),
				otd.wEndBy = @pUpdBy,
				wUpdBy = @pUpdBy,
				wUpdDt = GETDATE()
			FROM @sKeyList rtdo
			INNER JOIN eOperateTranDtl otd
				ON rtdo.wOperateTranDtlRID = otd.RowID
			WHERE otd.wStatusOperate IN ('1', '2', '3', '4', '5', '6','7')
				AND rtdo.wTableName = 'eRollTran'


			declare otd_cursor SCROLL CURSOR FOR
			SELECT otd.RowID,otd.wOperateTranRID
						FROM @sKeyList rtdo
						INNER JOIN eOperateTranDtl otd
							ON rtdo.wOperateTranDtlRID = otd.RowID
						WHERE otd.wStatusOperate = 10
							AND rtdo.wTableName = 'eRollTran'

 
			OPEN otd_cursor;

			FETCH NEXT FROM otd_cursor
			INTO @sOperateTranDtlRID, @sOperateTranRID;

			WHILE @@FETCH_STATUS = 0
			BEGIN
				PRINT('@sOperateDtlRowID=' + CONVERT(nvarchar,@sOperateTranDtlRID));
				SELECT @pSettleShift =  wShift FROM [dbo].[eOperateTranDtl] WHERE RowID = @sOperateTranDtlRID;

				--刪除舊的記錄
				DELETE  otsd
					FROM [dbo].[eOperateTranSettleDtl] AS otsd INNER JOIN
								[dbo].[eOperateTranDtl] AS otd  ON otsd.wOperateTranDtlRID = otd.RowID AND otsd.wSectionNo = otd.wLastSectionNo 
						WHERE otsd.wOperateTranDtlRID = @sOperateTranDtlRID;

				--新增記錄到 eOperateTranSettleDtl， 以記錄當前的Rolling, WinLoss
				SELECT @sXMLStr = (SELECT 0 AS RowID,0 AS  wOperateTranSettleRID, otd.wOperateTranRID, wOperateTranDtlRID,@sCurrentDateTime AS wCurDateTime, 
						wSectionNo, wOperateCompRID, otd.wCommRate, wRatio, otd.wMutiplyPercentage, otd.wLastSectionRolling AS wRolling, otd.wLastSectionWinLoss AS wWinLoss, 
						wCapital, wCapitalTemp, wCapitalTempSMS, wCapitalTempSMSStr,0 AS wCapitalCommission,0 AS wCommissionHKD,
						0 AS wRealWinLossHKD, @pUpdBy AS wUpdBy, @sCurrentDateTime AS wUpdDt, NULL AS wSettleDateTime,otd.wRemark
						FROM [dbo].[eOperateTranComp] AS otc INNER JOIN
								[dbo].[eOperateTranDtl] AS otd  ON otc.wOperateTranDtlRID = otd.RowID AND otc.wSectionNo = otd.wLastSectionNo 
						WHERE  otc.wOperateTranDtlRID = @sOperateTranDtlRID 
					FOR XML RAW('Record'),ROOT('DataSet'));
				EXEC [spa].[SetOperateTranSettleDtl] @sXMLStr, 'I', @pCompNo, NULL, @pRtnCode OUTPUT, @pErrMessage OUTPUT
				PRINT('---01');
				PRINT(@pErrMessage);
				IF @pErrMessage <>  '' AND @pErrMessage <> 'OK'
				BEGIN
					RAISERROR(@pErrMessage,16,1);
				END

				EXEC spa.eOperateTempSettleProcess @pCompNo, @sOperateTranRID, @pUpdBy, @pMainCompNo, @sCurSettleDate, @pSettleShift, @pRtnCode OUTPUT, @pErrMessage OUTPUT
				PRINT('---02');
				PRINT(@pErrMessage);
				IF @pErrMessage <>  '' AND @pErrMessage <> 'OK'
				BEGIN
					RAISERROR(@pErrMessage,16,1);
				END
																																																																						
				FETCH NEXT FROM otd_cursor
				INTO @sOperateTranDtlRID, @sOperateTranRID;

			END

			CLOSE otd_cursor;
			DEALLOCATE otd_cursor;

			*/

			SET @pErrMessage = '';
		
		END

		--IF @sBeginTranCount = 0 AND @@trancount > 0  BEGIN
		--	COMMIT
		--END
	END TRY

	BEGIN CATCH
		WHILE @@trancount <> 0
		BEGIN
			ROLLBACK TRAN
		END

		DECLARE @vLogInfo NVARCHAR(MAX),
			@sProc VARCHAR(100)
		DECLARE @sRtnCodeLog INT;
		DECLARE @sErrMessageLog NVARCHAR(MAX)

		SELECT @sProc = OBJECT_NAME(@@PROCID)

		SET @pErrMessage = 'UNHANDLED_EXCEPTION';

		EXEC spa.WriteErrorLog @pMainCompNo,
			@pCompNo,
			@sProc,
			@vLogInfo,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT

		SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
	END CATCH
		

END

GO
