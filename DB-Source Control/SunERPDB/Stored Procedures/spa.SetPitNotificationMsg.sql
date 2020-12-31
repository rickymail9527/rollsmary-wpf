SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitNotificationMsg]
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pRecType		VARCHAR(30),
	@pFollowBy		BIGINT,
	@pTableAmt		NUMERIC(18,4),
	@pRecStatus		CHAR(1),
	@pReferRID		BIGINT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	/*
		SHIFTSUM_ST			-- 正開始圍數
		SHIFTSUM_ED			-- 圍數完成
		CAGE_ADDCAPITAL_?	-- 入場
		CAGE_CHECKIN_?		-- 加彩
		CAGE_DEPOSIT_?		-- 存款
		CAGE_WITHDRAWAL_?	-- 取款
		CAGE_TRANSFER_?		-- 轉賬
		CAGE_PAYCOMM_?		-- 出佣

		CH_SEAT_COMPLETE	-- 轉枱完成
		CH_SEAT_CANCEL		-- 轉枱取消
		CH_SEAT_REJECT		-- 轉枱拒絕
		CH_SEAT_PENDING		-- 轉枱中

	*/

	DECLARE 
		@sBeginTranCount	INT = 0,
		@sContentMsg		NVARCHAR(500),
		@sAgentCodeDisplay	NVARCHAR(200),
		@sCName				NVARCHAR(200),
		@sTranType			VARCHAR(20) = '',
		@sTranTypeDesc		NVARCHAR(20) = '',
		@sRecStatusDesc		NVARCHAR(20) = '',
		@sFromTable			NVARCHAR(20) = '',
		@sToTable			NVARCHAR(20) = '',
		@sTableAmtDesc		NVARCHAR(30) = '',
		@sTableRID			BIGINT = 0,
		@sShiftDate			DATE,
		@sNow				DATETIME2(7) = dbo.fnUTC8Now(),
		@sXML				xml

	SELECT @sShiftDate = ps.PitDate FROM dbo.PitShift ps
	WHERE 
		ps.CompNo = @pCompNo
		AND ps.CageCodeIn = @pCageCodeIn
		AND ps.EndDT = [dbo].[fnShiftCurrEndDT]()


	IF @pRecType = 'SHIFTSUM_ST' BEGIN
		SET @sContentMsg = CAST(@sShiftDate AS VARCHAR(10)) + N' 正開始圍數 '
	END 
	ELSE 
	IF @pRecType = 'SHIFTSUM_ED' BEGIN
		SET @sContentMsg = CAST(@sShiftDate AS VARCHAR(10)) + N' 圍數完成 '
	END

	IF @pRecType = 'CAGE' BEGIN
		
		SELECT 
			@sAgentCodeDisplay = ma.wAgentCode_Display,
			@sCName = ma.wCName,
			@sTranType = ptr.TranType
		FROM dbo.PitTranRequest ptr
		INNER JOIN RollsMary.dbo.mAgent ma
			ON ma.wAgentCodeIn = ptr.AgentCodeIn
		WHERE 
			ptr.RowID = @pReferRID
		
		SELECT @sTranTypeDesc = lui.Title FROM dbo.LookUpItem lui
		WHERE lui.RecCode = @sTranType
			AND lui.RecType = 'CAGE_REQ'
		
		SELECT @sRecStatusDesc = lui.Title FROM dbo.LookUpItem lui
		WHERE lui.RecCode = @pRecStatus
			AND lui.RecType = 'CAGE_REQ_STATUS'

		
		SET @sContentMsg = @sAgentCodeDisplay + ' ' + @sCName + N' 的' + @sTranTypeDesc + @sRecStatusDesc
		SET @pRecType = @pRecType + '_' + @sTranType + '_' + @pRecStatus

	END

	IF @pRecType = 'CH_SEAT' BEGIN		
		SELECT 
			@sAgentCodeDisplay = ma.wAgentCode_Display,
			@sCName = ma.wCName
		FROM dbo.PitTran pt
		INNER JOIN RollsMary.dbo.mAgent ma
			ON ma.wAgentCodeIn = pt.AgentCodeIn
		WHERE 
			pt.RowID = @pReferRID
		
		IF (@pRecStatus NOT IN ('R', 'B')) BEGIN
			SELECT TOP 1 
				@sFromTable = mt.wTableCName + '(' + CASE WHEN pts.SeatType = 'SIT' THEN CAST(pts.SeatID AS VARCHAR(1)) ELSE N'企' END + ')',
				@sTableRID = pts.TableRID
			FROM dbo.PitTranSeat pts
			INNER JOIN RollsMary.dbo.mTable mt
				ON mt.RowID = pts.TableRID
			WHERE 
				pts.PitTranRID = @pReferRID
				AND pts.RecStatus = 'T'
			ORDER BY pts.CrtTimestamp DESC
        
			SELECT 
				@sToTable = mt.wTableCName + '(' + CASE WHEN pts.SeatType = 'SIT' THEN CAST(pts.SeatID AS VARCHAR(1)) ELSE N'企' END + ')',
				@sTableRID = CASE WHEN @pRecStatus != 'A' THEN pts.TableRID ELSE @sTableRID END
			FROM dbo.PitTranSeat pts
			INNER JOIN RollsMary.dbo.mTable mt
				ON mt.RowID = pts.TableRID
			WHERE 
				pts.PitTranRID = @pReferRID
				AND pts.RecStatus IN ('A', 'P')

			SET @pRecType = @pRecType + '_' + CASE WHEN @pRecStatus = 'A' THEN 'COMPLETE' ELSE 'PENDING' END
		END ELSE BEGIN
			SELECT TOP 1 
				@sToTable = mt.wTableCName + '(' + CASE WHEN pts.SeatType = 'SIT' THEN CAST(pts.SeatID AS VARCHAR(1)) ELSE N'企' END + ')',
				@sTableRID = pts.TableRID
			FROM dbo.PitTranSeat pts
			INNER JOIN RollsMary.dbo.mTable mt
				ON mt.RowID = pts.TableRID
			WHERE 
				pts.PitTranRID = @pReferRID
				AND pts.RecStatus = 'T'
			ORDER BY pts.CrtTimestamp DESC
        
			SELECT 
				@sFromTable = mt.wTableCName + '(' + CASE WHEN pts.SeatType = 'SIT' THEN CAST(pts.SeatID AS VARCHAR(1)) ELSE N'企' END + ')'
			FROM dbo.PitTranSeat pts
			INNER JOIN RollsMary.dbo.mTable mt
				ON mt.RowID = pts.TableRID
			WHERE 
				pts.PitTranRID = @pReferRID
				AND pts.RecStatus IN ('A', 'P')

			SET @pRecType = @pRecType + '_' + CASE WHEN @pRecStatus = 'R' THEN 'CANCEL' ELSE 'REJECT' END
		END

		IF @pTableAmt > 0 BEGIN
			SET @sTableAmtDesc = N' | 枱面數 ' + CAST(RollsMary.dbo.FormatNumber(@pTableAmt / 10000,0,0) AS VARCHAR(15))
		END
		
		SET @sContentMsg = @sAgentCodeDisplay + ' ' + @sCName + N' 由' + @sFromTable + N' 轉到 ' + @sToTable + @sTableAmtDesc

	END

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	IF ISNULL(@sContentMsg, '') <> '' 
	BEGIN

		BEGIN TRY
			-- Try to make the transaction scope as small as possible to reduce locking

			IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN
			END

			SELECT @sXML = ''
			SELECT @sXML = (
				SELECT 
					0 AS RowID,
					@pCompNo AS CompNo,
					@pCageCodeIn AS CageCodeIn,
					@sNow AS CrtTimestamp,
					@sShiftDate AS PitDate,
					@pReferRID AS ReferRID,
					@sTableRID AS TableRID,
					@pFollowBy AS FollowBy,
					@pRecType AS RecType,
					@sContentMsg AS ContentMsg,
					'A' AS RecStatus,
					'N' IsRead,
					1000000000 AS UpdBy,
					@sNow AS UpdDT,
					'I' AS RecordState
				FOR XML RAW('Record'),
					ROOT('DataSet')
				);

			
			EXEC spa.SetPitNotification @pXML = @sXML,                 -- xml
										@pMainCompNo = @pCompNo,             -- int
										@pTestMode = @pTestMode,               -- int
										@pNonceToken = '',            -- varchar(64)
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END
		
		END TRY
		BEGIN CATCH
			DECLARE 
        		@sErrorNum INT, 
				@sCatchErrorMessage NVARCHAR(4000), 
				@xstate INT,
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
				SET @sErrorNum = ERROR_NUMBER(); 
				SET @sCatchErrorMessage = ERROR_MESSAGE(); 
				SET @xstate = XACT_STATE(); 
				SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
			IF ISNULL(@pErrCode, 0) = 0 BEGIN
        		SET @pErrCode = 999;
			END
			SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
			IF @sBeginTranCount = 0 BEGIN
				IF @xstate <> 0
				ROLLBACK;
			        
			-- Write Log
  			EXEC spa.WriteErrorLog @pCompNo, @pCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
			END
			ELSE
					THROW
		END CATCH
	END

END






GO
