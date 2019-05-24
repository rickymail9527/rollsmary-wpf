CREATE PROCEDURE [spa].[SetCustWinLossTableStaff]
(
	/*
		版面: ipad場面平面圖-->枱號跟單員工
		備註:設置枱號跟單員工
		exec   [spa].[SetCustWinLossTableStaff]  N'<DataSet><Record RowID="0" wTableCodeIn="123" wFollowBy="1000000001" wAuthBy="1000000124"  /></DataSet>','I',10,NULL,0,NULL,NULL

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
	    @sThisTableName			VARCHAR(50) = 'eCustWinLossTableStaff', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
		@sRecFollowByCount      INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sCount					INT ,
		@sXMLStr				NVARCHAR(MAX),
		@sOperationType			varchar(10)
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	        
	--SELECT * FROM @sReturnRowID
	--RETURN

	DECLARE @sTranLog AS TABLE  (
		RowID bigint , wCustWinLossTranRID bigint , wOperationType varchar(400), wCustomerRid bigint , wAgentStaffName nvarchar(100), 
		wTableCodeIn varchar(14), wSeatType varchar(5), wSeatID int , wOccupiedTable char(1), wCapitalRemark nvarchar(400), 
		wLeaveRemark nvarchar(400), wCustRemark nvarchar(400), wLikeRemark nvarchar(400), wOperateType varchar(5), 
		wPlayType varchar(10), wFollowBy bigint , wPendingFollowBy bigint , wTableFollowBy bigint , wUpdBy bigint , wUpdDt datetime2
	)

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eCustWinLossTableStaff
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_CustWinLossTableStaff
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint, wTableRID bigint,wTableCodeIn VARCHAR(14),  wFollowBy bigint, wStartDt datetime2, wEndDt datetime2, 
		wStatus char(1), wUpdDt datetime2, wAuthBy bigint, wRemark nvarchar(1000),wExit INT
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
					
				-- Set RowID by Sequence
			UPDATE #sDataSet_CustWinLossTableStaff SET RowID = 0, wTableRID = CONVERT(BIGINT,wTableCodeIn) ,wStartDt = GETDATE(),wUpdDt = GETDATE(),wStatus= 'O',wAuthBy = ISNULL(wAuthBy,wFollowBy);

			IF (SELECT COUNT(0) FROM  dbo.eCustWinLossTableStaff WHERE wStatus = 'O' AND wTableRID  IN (
					SELECT wTableRID FROM #sDataSet_CustWinLossTableStaff )) > 0  BEGIN			
				SET @pErrCode = 1003;
				SET @pErrMsg = N'此枱號的跟單員工正在跟單';
				RAISERROR (@pErrMsg, 16, 1);
			
			END

			;WITH cteCage AS(
				SELECT t.wCompNo,t.wCageCodeIn
				FROM dbo.eCustWinLossTableStaff AS cwt 
				LEFT JOIN dbo.mTable  AS t ON cwt.wTableRID = t.RowID  
				INNER JOIN #sDataSet_CustWinLossTableStaff AS d ON cwt.wFollowBy = d.wFollowBy
				WHERE cwt.wStatus = 'O' AND ISNULL(t.wCompNo,'') <>  '' AND ISNULL(t.wCageCodeIn,'') <> ''
				GROUP BY t.wCompNo,t.wCageCodeIn
				UNION 
				SELECT t.wCompNo,t.wCageCodeIn 
				FROM #sDataSet_CustWinLossTableStaff  AS d
				LEFT JOIN dbo.mTable AS t ON d.wTableRID = t.RowID			 
				GROUP BY t.wCompNo,t.wCageCodeIn
			 )				 			
			SELECT @sCount = COUNT(0) FROM cteCage  
			IF  @sCount > 1
			BEGIN
				SET @pErrCode = 1003;
				SET @pErrMsg = N'跟單員工正在其他廳跟單';
				RAISERROR (@pErrMsg, 16, 1);		
			END


			SELECT @sRecCount = COUNT(*) FROM #sDataSet_CustWinLossTableStaff;
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				UPDATE #sDataSet_CustWinLossTableStaff SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        			
			SET @sOperationType = '12';
			INSERT INTO dbo.eCustWinLossTableStaff
			        ( RowID ,
			          wTableRID ,
			          wFollowBy ,
			          wStartDt ,
			          wEndDt ,
			          wStatus ,
			          wUpdDt ,
			          wAuthBy ,
			          wRemark
			        )
			SELECT RowID, wTableRID, wFollowBy, wStartDt, wEndDt, wStatus, wUpdDt, wAuthBy, wRemark
			FROM #sDataSet_CustWinLossTableStaff;


	    END
	    ELSE IF @pActionType = 'U' BEGIN

			UPDATE #sDataSet_CustWinLossTableStaff SET wTableRID = CONVERT(BIGINT,wTableCodeIn), wEndDt = ISNULL(wEndDt,GETDATE()),wAuthBy = ISNULL(wAuthBy,wFollowBy);

			UPDATE  s SET s.wExit = CASE WHEN cwt.wFollowBy = s.wFollowBy THEN 0 ELSE 1 END
			FROM #sDataSet_CustWinLossTableStaff AS s
			INNER JOIN   dbo.eCustWinLossTableStaff AS cwt ON cwt.wTableRID = s.wTableRID
			WHERE cwt.wStatus = 'O';

			IF (SELECT SUM(wExit) FROM #sDataSet_CustWinLossTableStaff ) > 0 BEGIN						
				SET @pErrCode = 1003;
				SET @pErrMsg = N'只能取消自己負責的台號';
				RAISERROR (@pErrMsg, 16, 1);			
			END
			SET @sOperationType = '15';
			UPDATE cwt SET
				wTableRID = s.wTableRID,
				wFollowBy = s.wFollowBy,
				wEndDt = s.wEndDt,
				wStatus = s.wStatus,
				wAuthBy = s.wAuthBy,
				wRemark = s.wRemark		
			FROM dbo.eCustWinLossTableStaff AS cwt
			INNER JOIN #sDataSet_CustWinLossTableStaff AS s ON cwt.wTableRID = s.wTableRID
			WHERE cwt.wStatus = 'O';

	    END
	    ELSE IF @pActionType = 'D' BEGIN
	     
		   --UPDATE dbo.eCustWinLossTableStaff SET wStatus = 'D' WHERE RowID IN (SELECT RowID FROM #sDataSet_CustWinLossTableStaff);

	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	

		---Task #35630 增加日誌log	----begin	
		;WITH cteAllRollTran AS
		(
			SELECT 
				ert.wAgentCodeIn,
				ert.wTranNo,
				ert.wCardCode,
				ISNULL(ert.wShowType, '') AS wShowType,
				ert.wAgentStaffName,
				ert.wRefNoBPlay
			FROM dbo.eRollTran ert
		),
		cteCwl AS (
				SELECT cwl.RowID AS wCustWinLossTranRID,cwl.wCustomerRid,rt.wAgentStaffName,cwl.wTableCodeIn,cwl.wSeatType,cwld.wSeatID,
				cwl.wOccupiedTable,cwl.wCapitalRemark,cwl.wLeaveRemark,cwl.wCustRemark,cwl.wLikeRemark,cwl.wOperateType,cwl.wPlayType,
				data.wFollowBy				 
				FROM dbo.eCustWinLossTran AS cwl
				LEFT JOIN dbo.eCustWinLossDtl AS cwld ON cwl.RowID = cwld.wCustWinLossTranRID
				LEFT OUTER JOIN cteAllRollTran AS rt ON cwl.wRollTranNo = rt.wTranNo	
				INNER JOIN #sDataSet_CustWinLossTableStaff AS data ON cwl.wTableCodeIn = data.wTableCodeIn
				WHERE ISNULL(cwl.RowID,'') <> '' AND  cwl.wStatus = 'O' 
				--WHERE cwl.wTableCodeIn
		)			
		INSERT INTO @sTranLog
			    ( 
			        wCustWinLossTranRID ,
					wOperationType,
			        wCustomerRid ,
			        wAgentStaffName ,
			        wTableCodeIn ,
			        wSeatType ,
			        wSeatID ,
			        wOccupiedTable ,
			        wCapitalRemark ,
			        wLeaveRemark ,
			        wCustRemark ,
			        wLikeRemark ,
			        wOperateType ,
			        wPlayType ,
			        wTableFollowBy ,
			        wUpdBy ,
			        wUpdDt
			    )		
		SELECT    wCustWinLossTranRID ,
					@sOperationType,
			        wCustomerRid ,
			        wAgentStaffName ,
			        wTableCodeIn ,
			        wSeatType ,
			        wSeatID ,
			        wOccupiedTable ,
			        wCapitalRemark ,
			        wLeaveRemark ,
			        wCustRemark ,
			        wLikeRemark ,
			        wOperateType ,
			        wPlayType ,
			        wFollowBy ,
			        wFollowBy ,
			        dbo.fnUTC8Now()
		FROM cteCwl
					
		SET @sXMLStr = (	
				SELECT
					wCustWinLossTranRID ,
					wOperationType,
			        wCustomerRid ,
			        wAgentStaffName ,
			        wTableCodeIn ,
			        wSeatType ,
			        wSeatID ,
			        wOccupiedTable ,
			        wCapitalRemark ,
			        wLeaveRemark ,
			        wCustRemark ,
			        wLikeRemark ,
			        wOperateType ,
			        wPlayType ,
			        wTableFollowBy ,
			        wUpdBy ,
			        wUpdDt
				FROM @sTranLog AS tempXML
							FOR XML RAW('Record'),
								ROOT('DataSet')		
			)			

			EXEC spa.SetCustWinLossTranLog 
				@pXML = @sXMLStr, -- xml
				@pActionType = 'I', -- char(1)
				@pMainCompNo = @pMainCompNo, -- int
				@pNonceToken = @pNonceToken, -- varchar(64)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg =   @pErrMsg OUTPUT -- nvarchar(200)
		
		---Task #35630 增加日誌log	----end


		--output RowID
		SELECT TOP 1 @pRtnRowID = RowID FROM #sDataSet_CustWinLossTableStaff;

	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

		-- Return RowID affected
		--SELECT
	 --       RowID = RowID
	 --   FROM
	 --      #sDataSet_CustWinLossTableStaff 
			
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


