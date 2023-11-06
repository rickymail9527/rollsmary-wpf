CREATE PROCEDURE [spa].[SetQuickTranRequest]
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	--SET TRANSACTION ISOLATION LEVEL REPEATABLE READ
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'mQuickTranRequest', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		--@cRowID BIGINT ,
		@cCustWinLossTranRID BIGINT ,
		@cFromFollowBy BIGINT ,	
		@cFromTableCodeIn VARCHAR(14) ,
		@cFromSeatID INT ,
		@cToFollowBy BIGINT ,
		@cToTableCodeIn VARCHAR(14),
		@cToSeatID INT,
		@cAction VARCHAR(10),
		@cUpdDt		DATETIME2 = SYSDATETIME(),
		@sXMLStr NVARCHAR(MAX)
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	DECLARE @sFloorPlanSeat TABLE(
		RowID BIGINT,
		wCustWinLossTranRID BIGINT,
		wTableCodeIn VARCHAR(14),
		wSeatID INT,
		--wUpdBy BIGINT,
		--wUpdDt DATETIME2,
		RecordState VARCHAR(1)
	)
	
	--SELECT RowID FROM @sReturnRowID
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sQuickTran
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT ,
		wCustWinLossTranRID BIGINT ,
		wFromFollowBy BIGINT ,	
		wFromTableCodeIn VARCHAR(14) ,
		wFromSeatID INT ,
		wToFollowBy BIGINT ,
		wToTableCodeIn VARCHAR(14),
		wToSeatID INT,
		wAction VARCHAR(10),
		wUpdDt	DATETIME2
	)

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
		IF (SELECT COUNT(*)
			FROM
	            [dbo].[mQuickTranRequest] ct 
			INNER JOIN
	            #sQuickTran tmp ON ct.wToFollowBy = tmp.wFromFollowBy AND ct.wAction = 'REQUEST' AND tmp.wAction = 'REQUEST') > 0 AND @pActionType = 'I'
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg=N'有交數請求需要先處理';
			--RAISERROR(@pErrMsg,16,1)
			RETURN;
		END

		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
		END
	        
		IF @pActionType = 'I' BEGIN
			--refresh request
			IF (SELECT COUNT(1) FROM #sQuickTran WHERE wCustWinLossTranRID < 0) > 0
			BEGIN
				DECLARE cur CURSOR FOR
				SELECT wCustWinLossTranRID,wFromFollowBy,wFromTableCodeIn,wFromSeatID,wToFollowBy,wToTableCodeIn,wToSeatID,wAction,@cUpdDt FROM #sQuickTran tmp
				OPEN cur
				FETCH NEXT FROM cur INTO @cCustWinLossTranRID,@cFromFollowBy,@cFromTableCodeIn,@cFromSeatID,@cToFollowBy,@cToTableCodeIn,@cToSeatID,@cAction,@cUpdDt
				WHILE @@FETCH_STATUS = 0
				BEGIN
					SELECT TOP 1 @sRowID=RowID FROM [dbo].[mQuickTranRequest] WHERE wCustWinLossTranRID < 0 AND wToFollowBy = @cToFollowBy
					IF @@ROWCOUNT = 1
					BEGIN
						UPDATE 
							ct
						SET
							wFromFollowBy = @cFromFollowBy,wCustWinLossTranRID = @cCustWinLossTranRID,wFromTableCodeIn = @cFromTableCodeIn,wFromSeatID = @cFromSeatID,
							wToFollowBy = @cToFollowBy,wToTableCodeIn=@cToTableCodeIn,wToSeatID=@cToSeatID,wAction=@cAction,wUpdDt = @cUpdDt
						FROM
							[dbo].[mQuickTranRequest] ct 
						WHERE RowID = @sRowID
					END
					ELSE
					BEGIN
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
						INSERT INTO 
						[dbo].[mQuickTranRequest](RowID,wCustWinLossTranRID,wFromFollowBy ,wFromTableCodeIn,wFromSeatID,wToFollowBy,wToTableCodeIn,wToSeatID,wAction,wUpdDt)
						VALUES(@sRowID,@cCustWinLossTranRID,@cFromFollowBy,@cFromTableCodeIn,@cFromSeatID,@cToFollowBy,@cToTableCodeIn,@cToSeatID,@cAction,@cUpdDt)
					END
					FETCH NEXT FROM cur INTO @cCustWinLossTranRID,@cFromFollowBy,@cFromTableCodeIn,@cFromSeatID,@cToFollowBy,@cToSeatID,@cToSeatID,@cAction,@cUpdDt
				END
				CLOSE cur;
				DEALLOCATE cur;
			END
			ELSE--quicktran move seat
			BEGIN
				-- Set RowID by Sequence
				UPDATE #sQuickTran SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sQuickTran
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sQuickTran SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to mLookUp
				INSERT INTO 
					[dbo].[mQuickTranRequest](RowID,wCustWinLossTranRID,wFromFollowBy ,wFromTableCodeIn,wFromSeatID,wToFollowBy,wToTableCodeIn,wToSeatID,wAction,wUpdDt)
				SELECT
					ds.RowID,wCustWinLossTranRID,wFromFollowBy,wFromTableCodeIn,wFromSeatID,ISNULL(wToFollowBy,ts.wFollowBy),wToTableCodeIn,wToSeatID,wAction,@cUpdDt
				FROM
					#sQuickTran ds
				LEFT JOIN dbo.eCustWinLossTableStaff AS ts ON ts.wTableRID = CONVERT(BIGINT,ds.wToTableCodeIn) AND ts.wStatus = 'O'
			END
			
		END
		ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ct
			SET
	            wFromFollowBy = tmp.wFromFollowBy,wCustWinLossTranRID  = tmp.wCustWinLossTranRID,wFromTableCodeIn = tmp.wFromTableCodeIn,wFromSeatID = tmp.wFromSeatID,
				wToFollowBy = tmp.wToFollowBy,wToTableCodeIn=tmp.wToTableCodeIn,wToSeatID=tmp.wToSeatID,wAction=tmp.wAction,wUpdDt =@cUpdDt
			FROM
	            [dbo].[mQuickTranRequest] ct 
			INNER JOIN
	            #sQuickTran tmp ON ct.RowID = tmp.RowID 
				OR (tmp.RowID = -1 AND ct.wCustWinLossTranRID < 0 AND ct.wToFollowBy = tmp.wToFollowBy AND ct.wAction = 'REQUEST')--confirm all refresh request if user navigate to view

			IF @@ROWCOUNT = 1 AND (SELECT TOP 1 tmp.wAction FROM #sQuickTran tmp WHERE wCustWinLossTranRID > 0) = 'CONFIRM'
			BEGIN
				 INSERT INTO @sFloorPlanSeat(RowID,wCustWinLossTranRID,wSeatID,wTableCodeIn,RecordState)
				 SELECT 0,tmp.wCustWinLossTranRID, tmp.wFromSeatID, tmp.wFromTableCodeIn, 'D' 
				 FROM [dbo].[mQuickTranRequest] ct INNER JOIN #sQuickTran tmp ON ct.RowID = tmp.RowID

				 INSERT INTO @sFloorPlanSeat(RowID,wCustWinLossTranRID,wSeatID,wTableCodeIn,RecordState)
				 SELECT 0,tmp.wCustWinLossTranRID, tmp.wToSeatID, tmp.wToTableCodeIn, 'I' 
				 FROM [dbo].[mQuickTranRequest] ct INNER JOIN #sQuickTran tmp ON ct.RowID = tmp.RowID

				 SET @sXMLStr = ( SELECT RowID,
											wCustWinLossTranRID,
											wTableCodeIn,
											wSeatID,
											RecordState
									FROM    @sFloorPlanSeat
								FOR
									XML RAW('Record') ,
										ROOT('DataSet')
								)
				 EXEC [spa].[SetFloorPlanSeat]
							@pXML = @sXMLStr,
							@pMainCompNo = @pMainCompNo,
							@pNonceToken = @pNonceToken,
							@pErrCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT	
			END
		END
		ELSE IF @pActionType = 'D' BEGIN
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
		END

	
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
		END

			
		-- Return RowID affected
		SELECT
	        RowID = RowID
		FROM
	        #sQuickTran
			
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
	IF OBJECT_ID('tempdb..#sQuickTran') IS NOT NULL
            DROP TABLE #sQuickTran
END

GO


