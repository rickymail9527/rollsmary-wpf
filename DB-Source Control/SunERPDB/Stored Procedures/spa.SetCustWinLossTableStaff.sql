SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCustWinLossTableStaff]
(
	/*
		版面: ipad場面平面圖-->枱號跟單員工 ; 場面->枱號跟單員工管理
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
		RowID bigint , wCustWinLossTranRID bigint , wStatus CHAR(1),wOperationType varchar(400), wCustomerRid bigint , wAgentStaffName nvarchar(100), 
		wAgentNickName NVARCHAR(80), wTableCodeIn varchar(14), wSeatType varchar(5), wSeatID int , wOccupiedTable char(1), wCapitalRemark nvarchar(1000), 
		wLeaveRemark nvarchar(400), wCustRemark nvarchar(400), wLikeRemark nvarchar(400), wOperateType varchar(5), 
		wPlayType varchar(10), wFollowBy bigint , wPendingFollowBy bigint , wTableFollowBy bigint , wUpdBy bigint , wUpdDt DATETIME2,
		wWinLoss_IPad numeric(18,4),wStatus_IPad nchar(1),wEndTime_IPad datetime2,wRemark_IPad nvarchar(400),wCapitalRemark_IPad nvarchar(1000),wLeaveRemark_IPad nvarchar(200),
		wPlayRatio NUMERIC(18,4), wTopAmt NUMERIC(18,4), wRemark NVARCHAR(200), wStartTime DATETIME2, wEndTime DATETIME2, wCurrCode VARCHAR(3), wWinLoss NUMERIC(18,4), 
		wRollingAmt NUMERIC(18,4), wRefNoBPlay VARCHAR(200), wCustName NVARCHAR(50)
	)


	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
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

			IF (SELECT COUNT(0) FROM  RollsMary.dbo.eCustWinLossTableStaff WHERE wStatus = 'O' AND wTableRID  IN (
					SELECT wTableRID FROM #sDataSet_CustWinLossTableStaff )) > 0  BEGIN			
				SET @pErrCode = 1003;
				SET @pErrMsg = N'此枱號的跟單員工正在跟單';
				RAISERROR (@pErrMsg, 16, 1);
			
			END

			;WITH cteCage AS(
				SELECT t.wCompNo,t.wCageCodeIn
				FROM RollsMary.dbo.eCustWinLossTableStaff AS cwt 
				LEFT JOIN RollsMary.dbo.mTable  AS t ON cwt.wTableRID = t.RowID  
				INNER JOIN #sDataSet_CustWinLossTableStaff AS d ON cwt.wFollowBy = d.wFollowBy
				WHERE cwt.wStatus = 'O' AND ISNULL(t.wCompNo,'') <>  '' AND ISNULL(t.wCageCodeIn,'') <> ''
				GROUP BY t.wCompNo,t.wCageCodeIn
				UNION 
				SELECT t.wCompNo,t.wCageCodeIn 
				FROM #sDataSet_CustWinLossTableStaff  AS d
				LEFT JOIN RollsMary.dbo.mTable AS t ON d.wTableRID = t.RowID			 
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
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				UPDATE #sDataSet_CustWinLossTableStaff SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        			
			SET @sOperationType = '12';
			INSERT INTO RollsMary.dbo.eCustWinLossTableStaff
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
			INNER JOIN  RollsMary.dbo.eCustWinLossTableStaff AS cwt ON cwt.wTableRID = s.wTableRID
			WHERE cwt.wStatus = 'O';

			IF (SELECT SUM(wExit) FROM #sDataSet_CustWinLossTableStaff ) > 0 BEGIN						
				SET @pErrCode = 1003;
				SET @pErrMsg = N'只能取消自己負責的台號';
				RAISERROR (@pErrMsg, 16, 1);			
			END
			SET @sOperationType = '15';
			UPDATE cwt SET
				cwt.wTableRID = s.wTableRID,
				cwt.wFollowBy = s.wFollowBy,
				cwt.wEndDt = s.wEndDt,
				cwt.wUpdDt = s.wEndDt,
				cwt.wStatus = s.wStatus,
				cwt.wAuthBy = s.wAuthBy,
				cwt.wRemark = s.wRemark		
			FROM RollsMary.dbo.eCustWinLossTableStaff AS cwt
			INNER JOIN #sDataSet_CustWinLossTableStaff AS s ON cwt.wTableRID = s.wTableRID
			WHERE cwt.wStatus = 'O';

	    END
	    ELSE IF @pActionType = 'D' BEGIN
			--場面->枱號跟單員工管理: 因為佢地有時無交數就收工, 所以佢地想人手清空經手人, 再重新assign過 20170919
		 	UPDATE #sDataSet_CustWinLossTableStaff SET  wTableCodeIn = CONVERT(VARCHAR(14),wTableRID),  wEndDt = ISNULL(wEndDt,GETDATE()),wAuthBy = ISNULL(wAuthBy,wFollowBy);

			SET @sOperationType = '15';

			UPDATE cwt SET
				cwt.wEndDt = s.wEndDt,
				cwt.wStatus = s.wStatus,
				cwt.wAuthBy = s.wAuthBy	
			FROM RollsMary.dbo.eCustWinLossTableStaff AS cwt
			INNER JOIN #sDataSet_CustWinLossTableStaff AS s ON cwt.RowID = s.RowID
			WHERE cwt.wStatus = 'O';

	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	  --      SET @pErrCode = 1;
			--RAISERROR ('Deleted operation is not allowed', 16, 1);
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
			FROM RollsMary.dbo.eRollTran ert
		),
		cteCwl AS (
				SELECT cwl.RowID AS wCustWinLossTranRID,cwl.wCustomerRid,rt.wAgentStaffName,ma.wNickName,cwl.wTableCodeIn,cwl.wSeatType,cwld.wSeatID,
				cwl.wOccupiedTable,cwl.wCapitalRemark,cwl.wLeaveRemark,cwl.wCustRemark,cwl.wLikeRemark,cwl.wOperateType,cwl.wPlayType,cwl.wStatus,
				tmp.wFollowBy,tmp.wAuthBy,
				cwdr.wRemark AS wRemark_IPad,
				cwdr.wWinLoss AS wWinLoss_IPad,
				cwdr.wStatus AS wStatus_IPad,
				cwdr.wEndTime AS wEndTime_IPad,
				cwdr.wCapitalRemark_IPad AS wCapitalRemark_IPad,
				cwdr.wLeaveRemark_IPad AS wLeaveRemark_IPad,
				ISNULL(ebpta.wRatio, 0.0000) AS wPlayRatio,
				ISNULL(ebpt.wCapLimitAmt, 0.0000) AS wTopAmt,
				cwl.wRemark,
				cwl.wRealStartTime AS wStartTime,
				cwl.wRealEndTime AS wEndTime,
				cwl.wCurrCode,
				cwl.wWinLoss,
				cwl.wRollingAmt,
				rt.wRefNoBPlay,
				cwl.wCustName	 
				FROM RollsMary.dbo.eCustWinLossTran AS cwl
				LEFT JOIN RollsMary.dbo.eCustWinLossDtl AS cwld ON cwl.RowID = cwld.wCustWinLossTranRID
				LEFT OUTER JOIN cteAllRollTran AS rt ON cwl.wRollTranNo = rt.wTranNo
				LEFT JOIN RollsMary.dbo.eBPlayTran AS ebpt ON ebpt.wRefNo = rt.wRefNoBPlay
				LEFT JOIN RollsMary.dbo.eBPlayTranAgent AS ebpta ON ebpta.wBPlayTranRID = ebpt.RowID
				LEFT JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = rt.wAgentCodeIn 
				INNER JOIN #sDataSet_CustWinLossTableStaff AS tmp ON cwl.wTableCodeIn = tmp.wTableCodeIn
				LEFT JOIN RollsMary.dbo.eCustWinLossDtl_Draft AS cwdr  ON cwdr.wCustWinLossTranRID = cwl.RowID	
				WHERE ISNULL(cwl.RowID,'') <> '' AND  cwl.wStatus = 'O' 
				--WHERE cwl.wTableCodeIn
		)			
	     INSERT INTO @sTranLog (	 wCustWinLossTranRID,
	   						 wStatus,
	   						 wOperationType,
	   						 wCustomerRid,
	   						 wAgentStaffName,
	   						 wAgentNickName,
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
	   		cteCwl.wCustWinLossTranRID,
	   		'O',
	   		@sOperationType,
	   		cteCwl.wCustomerRid,
	   		cteCwl.wAgentStaffName,
	   		cteCwl.wNickName,
	   		cteCwl.wTableCodeIn,
	   		cteCwl.wSeatType,
	   		cteCwl.wSeatID,
	   		cteCwl.wOccupiedTable,
	   		cteCwl.wCapitalRemark,
	   		cteCwl.wLeaveRemark,
	   		cteCwl.wCustRemark,
	   		cteCwl.wLikeRemark,
	   		cteCwl.wOperateType,
	   		cteCwl.wPlayType,
	   		cteCwl.wFollowBy,
	   		cteCwl.wWinLoss_IPad,
	   		cteCwl.wStatus_IPad,
	   		cteCwl.wEndTime_IPad,
	   		cteCwl.wRemark_IPad,
	   		cteCwl.wCapitalRemark_IPad,
	   		cteCwl.wLeaveRemark_IPad,
	   		cteCwl.wAuthBy,
	   		RollsMary.dbo.fnUTC8Now(),
	   		cteCwl.wPlayRatio,
	   		cteCwl.wTopAmt,
	   		cteCwl.wRemark,
	   		cteCwl.wStartTime,
	   		cteCwl.wEndTime,
	   		cteCwl.wCurrCode,
	   		cteCwl.wWinLoss,
	   		cteCwl.wRollingAmt,
	   		cteCwl.wRefNoBPlay,
	   		cteCwl.wCustName
	     FROM cteCwl;
					
		SET @sXMLStr = (	
				SELECT
				    tempXML.wCustWinLossTranRID,
				    tempXML.wStatus,
				    tempXML.wOperationType,
				    tempXML.wCustomerRid,
				    tempXML.wAgentStaffName,
				    tempXML.wAgentNickName,
				    tempXML.wTableCodeIn,
				    tempXML.wSeatType,
				    tempXML.wSeatID,
				    tempXML.wOccupiedTable,
				    tempXML.wCapitalRemark,
				    tempXML.wLeaveRemark,
				    tempXML.wCustRemark,
				    tempXML.wLikeRemark,
				    tempXML.wOperateType,
				    tempXML.wPlayType,
				    tempXML.wTableFollowBy,
				    tempXML.wWinLoss_IPad,
				    tempXML.wStatus_IPad,
				    tempXML.wEndTime_IPad,
				    tempXML.wRemark_IPad,
				    tempXML.wCapitalRemark_IPad,
				    tempXML.wLeaveRemark_IPad,
				    tempXML.wUpdBy,
				    tempXML.wUpdDt,
				    tempXML.wPlayRatio,
				    tempXML.wTopAmt,
				    tempXML.wRemark,
				    tempXML.wStartTime,
				    tempXML.wEndTime,
				    tempXML.wCurrCode,
				    tempXML.wWinLoss,
				    tempXML.wRollingAmt,
				    tempXML.wRefNoBPlay,
				    tempXML.wCustName
				FROM @sTranLog AS tempXML
							FOR XML RAW('Record'),
								ROOT('DataSet')		
			)			

			EXEC RollsMary.spa.SetCustWinLossTranLog 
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
	  	EXEC RollsMary.spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sys.sp_xml_removedocument @sDocHandle
END






















GO
