SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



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
		@cCompNo INT,
		@cFromDeviceUID VARCHAR(50),
		@cToDeviceUID VARCHAR(50),
		@cSeatType VARCHAR(5),
		@cUpdBy BIGINT,
		@sXMLStr NVARCHAR(MAX),
        @sQuickTraning INT,
        @sSameFollower INT
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT,
		wToDeviceUID VARCHAR(50)
	)

	DECLARE @sFloorPlanSeat TABLE(
		RowID BIGINT,
		wCustWinLossTranRID BIGINT,
		wTableCodeIn VARCHAR(14),
		wSeatID INT,
		--wUpdBy BIGINT,
		--wUpdDt DATETIME2,
		RecordState VARCHAR(1),
		wSeatType VARCHAR(5)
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
		wUpdDt	DATETIME2,
		wUpdBy BIGINT,
		wCompNo INT,
		wFromDeviceUID VARCHAR(50),
		wToDeviceUID VARCHAR(50),
		wSeatType VARCHAR(5)
	)
	
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		CREATE TABLE #stemp_allCustWinLossTran(
			RowID BIGINT,
			wCustName nvarchar(50),
			wRollTranNo	varchar(14)			
		)		

		INSERT INTO #stemp_allCustWinLossTran
			SELECT pt.RowID,ptc.CustName AS wCustName,pt.RollTranNo AS wRollTranNo FROM dbo.PitTran pt
				INNER JOIN dbo.PitTranCust ptc ON ptc.PitTranRID=pt.RowID 

        --無論是有正在交數給別人的請求還是別人正在交數過來的請求，都要先處理了才能交數 20171102
        SET @sQuickTraning = (SELECT COUNT(*) FROM RollsMary.[dbo].[mQuickTranRequest] ct  WITH(NOLOCK)
			                    INNER JOIN #sQuickTran tmp ON (ct.wToFollowBy = tmp.wToFollowBy OR ct.wFromFollowBy = tmp.wToFollowBy) 
                                AND ct.wCustWinLossTranRID > 0 AND tmp.wCustWinLossTranRID > 0 AND ct.wAction = 'REQUEST' AND tmp.wAction = 'REQUEST');
        
        --Task #44737 判斷交數接收人和枱跟單員工是否同一個人,避免交數時枱已經改變跟單人 --20180228
        SET @sSameFollower = (SELECT COUNT(*) FROM RollsMary.[dbo].[eCustWinLossTableStaff] ts WITH(NOLOCK)
                                INNER JOIN #sQuickTran tmp ON ts.wTableRID = tmp.wToTableCodeIn AND ts.wFollowBy <> tmp.wToFollowBy
                                WHERE ts.wStatus = 'O' AND tmp.wCustWinLossTranRID > 0 AND tmp.wAction = 'REQUEST')
		IF (@sQuickTraning > 0 OR @sSameFollower > 0) AND @pActionType = 'I'
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = CASE WHEN @sQuickTraning > 0 THEN N'有交數請求需要先處理' ELSE N'該枱號原跟單員工不一致，請刷新后再操作' END;

			--往mQuickTranLog寫入一條wStatusCode = 0000(交數俾人)的交數記錄 20171208
			INSERT INTO RollsMary.dbo.mQuickTranLog(wQuickTranID,wStatusCode,wDetail,wCompNo,wUsrID,wDeviceID,wUpdDt)
			SELECT TOP 1 q.RowID,'0000',
				ISNULL(fm.wCName,N'') + N'將' + ISNULL(a.wAgentCode,N'') + N' ' + ISNULL(a.wCName,N'') + N' ' + ISNULL(wl.wCustName,N'') + N'交到' + ISNULL(tt.wTableCName,N'') + N' ' + CONVERT(CHAR(1),wToSeatID) + N'號位, 交給' + ISNULL(tm.wCName,N''),
				q.wCompNo,q.wFromFollowBy,q.wFromDeviceUID,@cUpdDt
			FROM #sQuickTran q 
			LEFT JOIN #stemp_allCustWinLossTran wl WITH (NOLOCK)
				ON q.wCustWinLossTranRID = wl.RowID
			LEFT JOIN RollsMary.dbo.eRollTran r WITH (NOLOCK)
				ON r.wTranNo = wl.wRollTranNo
			LEFT JOIN RollsMary.dbo.mAgent a 
				ON r.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN RollsMary.dbo.mTable tt 
				ON tt.wTableCodeIn = q.wToTableCodeIn
			LEFT JOIN RollsMary.dbo.mUsr fm 
				ON fm.RowID = q.wFromFollowBy
			LEFT JOIN RollsMary.dbo.mUsr tm 
				ON tm.RowID = q.wToFollowBy

			--往mQuickTranLog寫入一條wStatusCode = 0005(對方有其他交數請求)的交數記錄 20171208
			INSERT INTO RollsMary.dbo.mQuickTranLog(wQuickTranID,wStatusCode,wDetail,wCompNo,wUsrID,wDeviceID,wUpdDt)
			SELECT TOP 1 q.RowID,CASE WHEN @sQuickTraning > 0 THEN '0005' ELSE '0006' END, 
                        CASE WHEN @sQuickTraning > 0 THEN (ISNULL(tm.wCName,N'') + N'有其他交數請求') ELSE N'該枱號原跟單員工不一致' END,
                         q.wCompNo,q.wFromFollowBy,q.wFromDeviceUID,@cUpdDt
			FROM #sQuickTran q 
			LEFT JOIN RollsMary.dbo.mUsr tm 
				ON tm.RowID = q.wToFollowBy

			--RAISERROR(@pErrMsg,16,1)
			RETURN;
		END

		IF (SELECT COUNT(*)
			FROM
	           RollsMary.[dbo].[mQuickTranRequest] ct  WITH(NOLOCK)
			INNER JOIN
	            #sQuickTran tmp ON ct.RowID = tmp.RowID  AND ct.wAction = 'CONFIRM') > 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg=N'該交數請求已完成';
			--RAISERROR(@pErrMsg,16,1)
			RETURN;
		END
		ELSE IF (SELECT COUNT(*)
			FROM
	           RollsMary.[dbo].[mQuickTranRequest] ct  WITH(NOLOCK)
			INNER JOIN
	            #sQuickTran tmp ON ct.RowID = tmp.RowID  AND ct.wAction = 'CANCEL') > 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg=N'該交數請求已取消';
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
				SELECT wCustWinLossTranRID,wFromFollowBy,wFromTableCodeIn,wFromSeatID,wToFollowBy,wToTableCodeIn,wToSeatID,wAction,@cUpdDt,wCompNo,wFromDeviceUID,wToDeviceUID,ISNULL(wSeatType,'SIT'),ISNULL(wUpdBy,wFromFollowBy) FROM #sQuickTran tmp
				OPEN cur
				FETCH NEXT FROM cur INTO @cCustWinLossTranRID,@cFromFollowBy,@cFromTableCodeIn,@cFromSeatID,@cToFollowBy,@cToTableCodeIn,@cToSeatID,@cAction,@cUpdDt,@cCompNo,@cFromDeviceUID,@cToDeviceUID,@cSeatType,@cUpdBy
				WHILE @@FETCH_STATUS = 0
				BEGIN
					SELECT TOP 1 @sRowID=RowID FROM RollsMary.[dbo].[mQuickTranRequest] WHERE wCustWinLossTranRID < 0 AND wToFollowBy = @cToFollowBy AND wToDeviceUID = @cToDeviceUID
					IF @@ROWCOUNT = 1
					BEGIN
						UPDATE 
							ct
						SET
							wFromFollowBy = @cFromFollowBy,wCustWinLossTranRID = @cCustWinLossTranRID,wFromTableCodeIn = @cFromTableCodeIn,wFromSeatID = @cFromSeatID,
							wToFollowBy = @cToFollowBy,wToTableCodeIn=@cToTableCodeIn,wToSeatID=@cToSeatID,wAction=@cAction,wUpdDt = @cUpdDt,wUpdBy = @cUpdBy
							,wCompNo=@cCompNo,wFromDeviceUID=ISNULL(@cFromDeviceUID,wFromDeviceUID),wToDeviceUID=ISNULL(@cToDeviceUID,wToDeviceUID),wSeatType = @cSeatType
						FROM
							RollsMary.[dbo].[mQuickTranRequest] ct  WITH (ROWLOCK)
						WHERE RowID = @sRowID
					END
					ELSE
					BEGIN
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
						INSERT INTO 
						RollsMary.[dbo].[mQuickTranRequest](RowID,wCustWinLossTranRID,wFromFollowBy ,wFromTableCodeIn,wFromSeatID,wToFollowBy,wToTableCodeIn,wToSeatID,wAction,wUpdDt,wCompNo,wFromDeviceUID,wToDeviceUID,wSeatType,wUpdBy)
						VALUES(@sRowID,@cCustWinLossTranRID,@cFromFollowBy,@cFromTableCodeIn,@cFromSeatID,@cToFollowBy,@cToTableCodeIn,@cToSeatID,@cAction,@cUpdDt,@cCompNo,@cFromDeviceUID,@cToDeviceUID,@cSeatType,@cUpdBy)
					END
					FETCH NEXT FROM cur INTO @cCustWinLossTranRID,@cFromFollowBy,@cFromTableCodeIn,@cFromSeatID,@cToFollowBy,@cToTableCodeIn,@cToSeatID,@cAction,@cUpdDt,@cCompNo,@cFromDeviceUID,@cToDeviceUID,@cSeatType,@cUpdBy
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
					RollsMary.[dbo].[mQuickTranRequest](RowID,wCustWinLossTranRID,wFromFollowBy ,wFromTableCodeIn,wFromSeatID,wToFollowBy,wToTableCodeIn,wToSeatID,wAction,wUpdDt,wCompNo,wFromDeviceUID,wToDeviceUID,wSeatType,wUpdBy)
				SELECT
					ds.RowID,wCustWinLossTranRID,wFromFollowBy,wFromTableCodeIn,wFromSeatID,ISNULL(wToFollowBy,ts.wFollowBy),wToTableCodeIn,wToSeatID,wAction,@cUpdDt,wCompNo,wFromDeviceUID,wToDeviceUID,ISNULL(wSeatType,'SIT'),ISNULL(wUpdBy,wFromFollowBy)
				FROM
					#sQuickTran ds
				LEFT JOIN RollsMary.dbo.eCustWinLossTableStaff AS ts ON ts.wTableRID = CONVERT(BIGINT,ds.wToTableCodeIn) AND ts.wStatus = 'O'

				--往mQuickTranLog寫入一條wStatusCode = 0000(交數俾人)的交數記錄 20171208
				INSERT INTO RollsMary.dbo.mQuickTranLog(wQuickTranID,wStatusCode,wDetail,wCompNo,wUsrID,wDeviceID,wUpdDt)
				SELECT TOP 1 q.RowID,'0000',
					ISNULL(fm.wCName,N'') + N'將' + ISNULL(a.wAgentCode,N'') + N' ' + ISNULL(a.wCName,N'') + N' ' + ISNULL(wl.wCustName,N'') + N'交到' + ISNULL(tt.wTableCName,N'') + N' ' + CONVERT(CHAR(1),wToSeatID) + N'號位, 交給' + ISNULL(tm.wCName,N''),
					q.wCompNo,q.wFromFollowBy,q.wFromDeviceUID,@cUpdDt
				FROM #sQuickTran q 
				LEFT JOIN #stemp_allCustWinLossTran wl WITH (NOLOCK)
					ON q.wCustWinLossTranRID = wl.RowID
				LEFT JOIN RollsMary.dbo.eRollTran r WITH (NOLOCK)
					ON r.wTranNo = wl.wRollTranNo
				LEFT JOIN RollsMary.dbo.mAgent a 
					ON r.wAgentCodeIn = a.wAgentCodeIn
				LEFT JOIN RollsMary.dbo.mTable tt 
					ON tt.wTableCodeIn = q.wToTableCodeIn
				LEFT JOIN RollsMary.dbo.mUsr fm 
					ON fm.RowID = q.wFromFollowBy
				LEFT JOIN RollsMary.dbo.mUsr tm 
					ON tm.RowID = q.wToFollowBy
			END
			
		END
		ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ct
			SET
	            wFromFollowBy = tmp.wFromFollowBy, wCustWinLossTranRID  = tmp.wCustWinLossTranRID, wFromTableCodeIn = tmp.wFromTableCodeIn, wFromSeatID = tmp.wFromSeatID,
				wToFollowBy = tmp.wToFollowBy, wToTableCodeIn = tmp.wToTableCodeIn, wToSeatID = tmp.wToSeatID, wSeatType = ISNULL(tmp.wSeatType,'SIT'), wAction=tmp.wAction, wUpdDt =@cUpdDt, wUpdBy = tmp.wUpdBy
				--wCompNo=tmp.wCompNo,wFromDeviceUID=ISNULL(tmp.wFromDeviceUID,ct.wFromDeviceUID),wToDeviceUID=ISNULL(tmp.wToDeviceUID,ct.wToDeviceUID)
			FROM
	            RollsMary.[dbo].[mQuickTranRequest] ct  WITH (ROWLOCK)
			INNER JOIN
	            #sQuickTran tmp ON (tmp.RowID > 0 AND ct.wCustWinLossTranRID > 0 AND ct.wToFollowBy = tmp.wToFollowBy AND ct.wAction = 'REQUEST')
				OR (tmp.RowID = -1 AND ct.wCustWinLossTranRID < 0 AND ct.wToFollowBy = tmp.wToFollowBy AND ct.wToDeviceUID = tmp.wToDeviceUID AND ct.wAction = 'REQUEST')--confirm all refresh request if user navigate to view

			IF @@ROWCOUNT >= 1 AND (SELECT TOP 1 tmp.wAction FROM #sQuickTran tmp WHERE wCustWinLossTranRID > 0) = 'CONFIRM'
			BEGIN
				 INSERT INTO @sFloorPlanSeat(RowID,wCustWinLossTranRID,wSeatID,wTableCodeIn,RecordState,wSeatType)
				 SELECT 0,tmp.wCustWinLossTranRID, tmp.wFromSeatID, tmp.wFromTableCodeIn, 'D' ,null
				 FROM RollsMary.[dbo].[mQuickTranRequest] ct INNER JOIN #sQuickTran tmp ON ct.RowID = tmp.RowID

				 INSERT INTO @sFloorPlanSeat(RowID,wCustWinLossTranRID,wSeatID,wTableCodeIn,RecordState,wSeatType)
				 SELECT 0,tmp.wCustWinLossTranRID, tmp.wToSeatID, tmp.wToTableCodeIn, 'I' ,tmp.wSeatType
				 FROM RollsMary.[dbo].[mQuickTranRequest] ct INNER JOIN #sQuickTran tmp ON ct.RowID = tmp.RowID

				 SET @sXMLStr = ( SELECT RowID,
											wCustWinLossTranRID,
											wTableCodeIn,
											wSeatID,
											RecordState,
											wSeatType
									FROM    @sFloorPlanSeat
								FOR
									XML RAW('Record') ,
										ROOT('DataSet')
								)
				 EXEC RollsMary.[spa].[SetFloorPlanSeat]
							@pXML = @sXMLStr,
							@pMainCompNo = @pMainCompNo,
							@pNonceToken = @pNonceToken,
							@pErrCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT	

				 --往mQuickTranLog寫入一條wStatusCode = 0002(接受交數)的交數記錄 20171208
				 INSERT INTO RollsMary.dbo.mQuickTranLog(wQuickTranID,wStatusCode,wDetail,wCompNo,wUsrID,wDeviceID,wUpdDt)
				 SELECT TOP 1 q.RowID,'0002',
					ISNULL(tm.wCName,N'') + N'接受' + ISNULL(fm.wCName,N'') + N'客人'+ ISNULL(a.wAgentCode,N'') + N' ' + ISNULL(a.wCName,N'') + N' ' + ISNULL(wl.wCustName,N'') + N'的交數',
					q.wCompNo,q.wToFollowBy,q.wToDeviceUID,@cUpdDt
				 FROM #sQuickTran q 
				 LEFT JOIN #stemp_allCustWinLossTran wl WITH (NOLOCK)
					 ON q.wCustWinLossTranRID = wl.RowID
				 LEFT JOIN RollsMary.dbo.eRollTran r WITH (NOLOCK)
					 ON r.wTranNo = wl.wRollTranNo
				 LEFT JOIN RollsMary.dbo.mAgent a 
					 ON r.wAgentCodeIn = a.wAgentCodeIn
				 LEFT JOIN RollsMary.dbo.mUsr fm 
					 ON fm.RowID = q.wFromFollowBy
				 LEFT JOIN RollsMary.dbo.mUsr tm 
					 ON tm.RowID = q.wToFollowBy
			END

			IF @@ROWCOUNT >= 0 AND (SELECT TOP 1 tmp.wAction FROM #sQuickTran tmp WHERE wCustWinLossTranRID > 0) = 'CANCEL'
			BEGIN
				--往mQuickTranLog寫入一條wStatusCode = 0003或0004(發起人或接收人取消交數)的交數記錄,q.wToDeviceUID=''表示發起人取消 20171208
				INSERT INTO RollsMary.dbo.mQuickTranLog(wQuickTranID,wStatusCode,wDetail,wCompNo,wUsrID,wDeviceID,wUpdDt)
				SELECT TOP 1 q.RowID,CASE WHEN ISNULL(q.wToDeviceUID,'') = '' THEN '0003' ELSE '0004' END,
					CASE WHEN ISNULL(q.wToDeviceUID,'') = '' THEN ISNULL(fm.wCName,N'') ELSE ISNULL(tm.wCName,N'') END + N'取消'
					+ ISNULL(fm.wCName,N'') + N'客人'+ ISNULL(a.wAgentCode,N'') + N' ' + ISNULL(a.wCName,N'') + N' ' + ISNULL(wl.wCustName,N'') + N'的交數',
					q.wCompNo,CASE WHEN ISNULL(q.wToDeviceUID,'') = '' THEN q.wFromFollowBy ELSE q.wToFollowBy END,
					CASE WHEN ISNULL(q.wToDeviceUID,'') = '' THEN q.wFromDeviceUID ELSE q.wToDeviceUID END,@cUpdDt
				FROM #sQuickTran q 
				LEFT JOIN #stemp_allCustWinLossTran wl WITH (NOLOCK)
					ON q.wCustWinLossTranRID = wl.RowID
				LEFT JOIN RollsMary.dbo.eRollTran r WITH (NOLOCK)
					ON r.wTranNo = wl.wRollTranNo
				LEFT JOIN RollsMary.dbo.mAgent a 
					ON r.wAgentCodeIn = a.wAgentCodeIn
				LEFT JOIN RollsMary.dbo.mUsr fm 
					ON fm.RowID = q.wFromFollowBy
				LEFT JOIN RollsMary.dbo.mUsr tm 
					ON tm.RowID = q.wToFollowBy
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
		
		-- set sqlDependency Notice
		EXEC RollsMary.[spa].[SetSqlDependencyNotice] 'mQuickTranRequest', @sRowID, NULL;

		-- Return RowID affected
		SELECT
	        RowID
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
	  	EXEC RollsMary.spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
	IF OBJECT_ID('tempdb..#sQuickTran') IS NOT NULL
            DROP TABLE #sQuickTran
	IF OBJECT_ID('tempdb..#stemp_allCustWinLossTran') IS NOT NULL
				DROP TABLE #stemp_allCustWinLossTran
			
END


GO
