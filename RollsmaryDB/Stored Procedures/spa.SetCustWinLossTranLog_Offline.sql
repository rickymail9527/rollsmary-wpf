SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spa].[SetCustWinLossTranLog_Offline]
(
	/*
		版面： 場面管理->客人; 場面平面圖->客人
		備註 : Task #35630 場面客人 日誌log
		
	*/
	
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pRtnRowID		BIGINT = 0		OUTPUT,
	@pErrCode		INT = 0			OUTPUT,
	@pErrMsg		NVARCHAR(200)	OUTPUT,
	@pOfflineRIDMappingXML	XML OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eCustWinLossTranLog', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sStep					INT = 1
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	CREATE TABLE #sDataSet_OfflineRIDMapping (
		RowID BIGINT ,
		wTranDtlRID BIGINT ,
		wTableName VARCHAR(50) ,
		wOfflineRID BIGINT ,
		wMappingStr VARCHAR(50) ,
		wOnlineRID BIGINT
		);

	--SELECT * FROM @sReturnRowID
	--RETURN

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eCustWinLossTranLog
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_CustWinLossTranLog
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint , wCustWinLossTranRID bigint , wStep INT ,wStatus CHAR(1), wOperationType varchar(400), wCustomerRid bigint , wAgentStaffName nvarchar(100), 
		wAgentNickName NVARCHAR(80), wTableCodeIn varchar(14), wSeatType varchar(5), wSeatID int , wOccupiedTable char(1), wCapitalRemark nvarchar(1000), 
		wLeaveRemark nvarchar(400), wCustRemark nvarchar(400), wLikeRemark nvarchar(400), wOperateType varchar(5), 
		wPlayType varchar(10), wFollowBy bigint , wPendingFollowBy bigint , wTableFollowBy bigint ,wWinLoss_IPad numeric(18,4),	wStatus_IPad nchar(1),	
		wEndTime_IPad datetime2,wRemark_IPad nvarchar(400),	wCapitalRemark_IPad nvarchar(1000),	wLeaveRemark_IPad nvarchar(200), wUpdBy bigint , wUpdDt DATETIME2,
		wPlayRatio NUMERIC(18,4), wTopAmt NUMERIC(18,4), wRemark NVARCHAR(200), wStartTime DATETIME2, wEndTime DATETIME2, wCurrCode VARCHAR(3), wWinLoss NUMERIC(18,4), 
		wRollingAmt NUMERIC(18,4), wRefNoBPlay VARCHAR(200), wCustName NVARCHAR(50)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	    IF @pActionType = 'I' BEGIN

			IF (SELECT  COUNT(0) FROM dbo.eCustWinLossTranLog 		
					WHERE wCustWinLossTranRID IN (SELECT wCustWinLossTranRID FROM #sDataSet_CustWinLossTranLog)) > 0 BEGIN
				SELECT  TOP 1   @sStep = ISNULL(wStep,1) + 1 
					FROM dbo.eCustWinLossTranLog 
				WHERE wCustWinLossTranRID IN (SELECT wCustWinLossTranRID FROM #sDataSet_CustWinLossTranLog)
				ORDER BY wStep DESC
			END
			 		
			-- Set RowID by Sequence
			SELECT @sRecCount = COUNT(*) FROM #sDataSet_CustWinLossTranLog;
			
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				UPDATE #sDataSet_CustWinLossTranLog SET RowID = @sRowID ,wStep = @sStep WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    	

			INSERT INTO dbo.eCustWinLossTranLog
				(	RowID,
					wCustWinLossTranRID,
					wStep,
					wStatus,
					wOperationType,
					wCustomerRid,
					wAgentStaffName,
					wAgentNickName ,
					wTableCodeIn,
					wSeatType,
					wSeatID,
					wOccupiedTable,
					wCapitalRemark,
					wLeaveRemark,
					wCustRemark,
					wLikeRemark,
					wOperateType,
					wPlayType,
					wFollowBy,
					wPendingFollowBy,
					wTableFollowBy,
					wWinLoss_IPad,
					wStatus_IPad,
					wEndTime_IPad,
					wRemark_IPad,
					wCapitalRemark_IPad,
					wLeaveRemark_IPad,
					wUpdBy,
					wUpdDt,
					wPlayRatio,
					wTopAmt,
					wRemark,
					wStartTime,
					wEndTime,
					wCurrCode,
					wWinLoss,
					wRollingAmt,
					wRefNoBPlay,
					wCustName
				)
			 SELECT
				RowID, wCustWinLossTranRID, wStep, wStatus, wOperationType, wCustomerRid, wAgentStaffName, wAgentNickName, wTableCodeIn, wSeatType, wSeatID,
				wOccupiedTable, wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wOperateType, wPlayType, wFollowBy, wPendingFollowBy, wTableFollowBy,
				wWinLoss_IPad, wStatus_IPad, wEndTime_IPad, wRemark_IPad, wCapitalRemark_IPad, wLeaveRemark_IPad, wUpdBy, wUpdDt, wPlayRatio, wTopAmt, wRemark, wStartTime,
				wEndTime, wCurrCode, wWinLoss, wRollingAmt, wRefNoBPlay, wCustName
			 FROM #sDataSet_CustWinLossTranLog;
			

	    END
	    ELSE IF @pActionType = 'U' BEGIN
			
			UPDATE cwlg SET 
				wCustWinLossTranRID = tmp.wCustWinLossTranRID,
				wStatus = tmp.wStatus,
				wOperationType = tmp.wOperationType,
				wCustomerRid = tmp.wCustomerRid,
				wAgentStaffName = tmp.wAgentStaffName,
				wAgentNickName = tmp.wAgentNickName,
				wTableCodeIn = tmp.wTableCodeIn,
				wSeatType = tmp.wSeatType,
				wSeatID = tmp.wSeatID,
				wOccupiedTable = tmp.wOccupiedTable,
				wCapitalRemark = tmp.wCapitalRemark,
				wLeaveRemark = tmp.wLeaveRemark,
				wCustRemark = tmp.wCustRemark,
				wLikeRemark = tmp.wLikeRemark,
				wOperateType = tmp.wOperateType,
				wPlayType = tmp.wPlayType,
				wFollowBy = tmp.wFollowBy,
				wPendingFollowBy = tmp.wPendingFollowBy,
				wTableFollowBy = tmp.wTableFollowBy,
				wWinLoss_IPad = tmp.wWinLoss_IPad,
				wStatus_IPad = tmp.wStatus_IPad,
				wEndTime_IPad = tmp.wEndTime_IPad,
				wRemark_IPad = tmp.wRemark_IPad,
				wCapitalRemark_IPad = tmp.wCapitalRemark_IPad,
				wLeaveRemark_IPad = tmp.wLeaveRemark_IPad,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = tmp.wUpdDt,
				wPlayRatio = tmp.wPlayRatio, 
				wTopAmt = tmp.wTopAmt, 
				wRemark = tmp.wRemark, 
				wStartTime = tmp.wStartTime, 
				wEndTime = tmp.wEndTime, 
				wCurrCode = tmp.wCurrCode, 
				wWinLoss = tmp.wWinLoss, 
				wRollingAmt = tmp.wRollingAmt, 
				wRefNoBPlay = tmp.wRefNoBPlay, 
				wCustName = tmp.wCustName
			FROM dbo.eCustWinLossTranLog AS cwlg
			INNER JOIN #sDataSet_CustWinLossTranLog AS tmp ON cwlg.RowId = tmp.RowID
		

	    END
	    ELSE IF @pActionType = 'D' BEGIN
	       		
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		--output RowID
		SELECT TOP 1 @pRtnRowID = RowID FROM #sDataSet_CustWinLossTranLog;

		--Offline Tran Dtl Row Mapping
			INSERT INTO #sDataSet_OfflineRIDMapping(RowID ,wTranDtlRID ,wTableName ,wOfflineRID ,wMappingStr ,wOnlineRID)
			select 0 ,0,'eCustWinLossTranLog',RowID, RowID,0
			FROM #sDataSet_CustWinLossTranLog

	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
			SET @pOfflineRIDMappingXML = (
			SELECT sdsorm.RowID ,
					sdsorm.wTranDtlRID ,
					sdsorm.wTableName ,
					sdsorm.wOfflineRID ,
					sdsorm.wMappingStr ,
					sdsorm.wOnlineRID
			FROM #sDataSet_OfflineRIDMapping sdsorm
			FOR XML RAW('Record'), ROOT('DataSet')
			);

	    END

		-- Return RowID affected
		--SELECT
	 --       RowID = RowID
	 --   FROM
	 --      #sDataSet_CustWinLossTranLog 
			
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

	IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
		DROP TABLE #sDataSet_OfflineRIDMapping	
END
















GO
