SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetSettleTranPokerComm_TryRun]
	(
	@pXML XML,
	@pMainCompNo INT,
	@pNonceToken			VARCHAR(64), 
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'eSettleTranPokerComm_TryRun', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sLoopStart INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT,
		@sActionType CHAR(1);

	DECLARE @sReturnRowID TABLE (RowID BIGINT)
	--RETURN SELECT * from @sReturnRowID

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	 SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	INTO #sDataSet_SettleTranPokerComm_TryRun
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCompNo INT,
			wPokerDate DATE,
			wYearMth VARCHAR(6),
			wCurrCode VARCHAR(3),
			wAgentCodeIn VARCHAR(14),
			wUpLvlAgentCodeIn VARCHAR(14),
			wTotalCashAmt NUMERIC(18,4),
			wTotalIOUAmt NUMERIC(18,4),
			wTotalCashCommAmt NUMERIC(18,4),
			wTotalIOUCommAmt NUMERIC(18,4),
			wCashCommRate NUMERIC(12,6),
			wIOUCommRate NUMERIC(12,6),
			wIOURefNo VARCHAR(15),
			wCurDateTime DATETIME2(7),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			RecordState VARCHAR(1)
	)

	 BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
			SET @sLoopStart = 1
			SET @sRecCount = (SELECT COUNT(*) FROM #sDataSet_SettleTranPokerComm_TryRun);

			WHILE (@sLoopStart <= @sRecCount)
			BEGIN
				SELECT @sActionType  = RecordState FROM #sDataSet_SettleTranPokerComm_TryRun WHERE wRowNum = @sLoopStart;
				 
				IF @sActionType = 'I' 
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					UPDATE #sDataSet_SettleTranPokerComm_TryRun SET RowID = @sRowID

					INSERT INTO dbo.eSettleTranPokerComm_TryRun
					(
					    RowID,
					    wCompNo,
					    wPokerDate,
					    wYearMth,
					    wCurrCode,
					    wAgentCodeIn,
					    wUpLvlAgentCodeIn,
					    wTotalCashAmt,
					    wTotalIOUAmt,
					    wTotalCashCommAmt,
					    wTotalIOUCommAmt,
					    wCashCommRate,
					    wIOUCommRate,
					    wIOURefNo,
					    wCurDateTime,
					    wUpdBy,
					    wUpdDt
					)
					SELECT 
						RowID,
						wCompNo,
						wPokerDate,
						wYearMth,
						wCurrCode,
						wAgentCodeIn,
						wUpLvlAgentCodeIn,
						wTotalCashAmt,
						wTotalIOUAmt,
						wTotalCashCommAmt,
						wTotalIOUCommAmt,
						wCashCommRate,
						wIOUCommRate,
						wIOURefNo,
						wCurDateTime,
						wUpdBy,
						wUpdDt
					FROM #sDataSet_SettleTranPokerComm_TryRun WHERE wRowNum = @sLoopStart

				END
				ELSE IF @sActionType = 'U' BEGIN
	        		-- Comment field(s) not allow to update
	        		-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				
					UPDATE estpc SET
						estpc.wCompNo = tmp.wCompNo,
					    estpc.wPokerDate = tmp.wPokerDate,
					    estpc.wYearMth = tmp.wYearMth,
					    estpc.wCurrCode = tmp.wCurrCode,
					    estpc.wAgentCodeIn = tmp.wAgentCodeIn,
					    estpc.wUpLvlAgentCodeIn = tmp.wUpLvlAgentCodeIn,
					    estpc.wTotalCashAmt = tmp.wTotalCashAmt,
					    estpc.wTotalIOUAmt = tmp.wTotalIOUAmt,
					    estpc.wTotalCashCommAmt = tmp.wTotalCashCommAmt,
					    estpc.wTotalIOUCommAmt = tmp.wTotalIOUCommAmt,
					    estpc.wCashCommRate = tmp.wCashCommRate,
					    estpc.wIOUCommRate = tmp.wIOUCommRate,
					    estpc.wIOURefNo = tmp.wIOURefNo,
					    estpc.wCurDateTime = tmp.wCurDateTime,
					    estpc.wUpdBy = tmp.wUpdBy,
					    estpc.wUpdDt = tmp.wUpdDt
					FROM 
					dbo.eSettleTranPokerComm_TryRun AS estpc INNER JOIN #sDataSet_SettleTranPokerComm_TryRun tmp ON c.RowID = tmp.RowID

				END
				ELSE IF @sActionType = 'D' BEGIN
	        		--DELETE [dbo].[mBank] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        		-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1

			END
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet_SettleTranPokerComm_TryRun
	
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
