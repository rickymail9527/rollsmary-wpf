CREATE  PROCEDURE [spa].[SetCustWinLossTranLog]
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
	@pErrMsg		NVARCHAR(200)	OUTPUT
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
		RowID bigint , wCustWinLossTranRID bigint , wStep INT , wOperationType varchar(400), wCustomerRid bigint , wAgentStaffName nvarchar(100), 
		wTableCodeIn varchar(14), wSeatType varchar(5), wSeatID int , wOccupiedTable char(1), wCapitalRemark nvarchar(400), 
		wLeaveRemark nvarchar(400), wCustRemark nvarchar(400), wLikeRemark nvarchar(400), wOperateType varchar(5), 
		wPlayType varchar(10), wFollowBy bigint , wPendingFollowBy bigint , wTableFollowBy bigint , wUpdBy bigint , wUpdDt datetime2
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
				   (RowID	,
					wCustWinLossTranRID	,
					wStep,
					wOperationType	,
					wCustomerRid	,
					wAgentStaffName	,
					wTableCodeIn	,
					wSeatType	,
					wSeatID	,
					wOccupiedTable	,
					wCapitalRemark	,
					wLeaveRemark	,
					wCustRemark	,
					wLikeRemark	,
					wOperateType	,
					wPlayType	,
					wFollowBy	,
					wPendingFollowBy	,
					wTableFollowBy	,
					wUpdBy	,
					wUpdDt	
			        )
			SELECT RowID, wCustWinLossTranRID, wStep,wOperationType, wCustomerRid, wAgentStaffName, wTableCodeIn, wSeatType, wSeatID,
				   wOccupiedTable, wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wOperateType, wPlayType, wFollowBy,
				   wPendingFollowBy, wTableFollowBy, wUpdBy, wUpdDt
			FROM #sDataSet_CustWinLossTranLog
			

	    END
	    ELSE IF @pActionType = 'U' BEGIN
			
			UPDATE cwlg SET 
				wCustWinLossTranRID = data.wCustWinLossTranRID,
				wOperationType = data.wOperationType,
				wCustomerRid = data.wCustomerRid,
				wAgentStaffName = data.wAgentStaffName,
				wTableCodeIn = data.wTableCodeIn,
				wSeatType = data.wSeatType,
				wSeatID = data.wSeatID,
				wOccupiedTable = data.wOccupiedTable,
				wCapitalRemark = data.wCapitalRemark,
				wLeaveRemark = data.wLeaveRemark,
				wCustRemark = data.wCustRemark,
				wLikeRemark = data.wLikeRemark,
				wOperateType = data.wOperateType,
				wPlayType = data.wPlayType,
				wFollowBy = data.wFollowBy,
				wPendingFollowBy = data.wPendingFollowBy,
				wTableFollowBy = data.wTableFollowBy,
				wUpdBy = data.wUpdBy,
				wUpdDt = data.wUpdDt
			FROM dbo.eCustWinLossTranLog AS cwlg
			INNER JOIN #sDataSet_CustWinLossTranLog AS data ON cwlg.RowId = data.RowID
		

	    END
	    ELSE IF @pActionType = 'D' BEGIN
	       		
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		--output RowID
		SELECT TOP 1 @pRtnRowID = RowID FROM #sDataSet_CustWinLossTranLog;

	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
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
END














GO


