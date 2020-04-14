SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCustWinLossTableStaff_ShifCut] 
(
	/*
		版面：Ipad場面平面圖-->交接	
		備註 : 枱號跟單員工交接
			 exec [spa].[SetCustWinLossTableStaff_ShifCut] N'<DataSet><Record RowID="0" wTableCodeIn="1000000003" wFollowBy="1000000253" wStartDt="0001-01-01 00:00:00.000000" wStatus="O"/></DataSet>',10,null,null
	*/
	@pXML  XML,
	@pMainCompNo INT,
	@pErrCode		INT  OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN

SET NOCOUNT ON;
	DECLARE		@sBeginTranCount	INT = 0,
				@sDocHandle			INT,
				@sRecCount			INT = 0,
				@sRuningIndex		INT = 1,
				@sThisTableName		VARCHAR(50) = 'eCustWinLossTableStaff', -- For RowID
				@sRowID				BIGINT = 0,
				@sCount				int,
				@sXMLStr			NVARCHAR(MAX)

	SET @sBeginTranCount = @@TRANCOUNT;
	
	DECLARE @sReturnRowID TABLE (RowID BIGINT)

	--SELECT * FROM @sReturnRowID RETURN;

	CREATE TABLE #sNewStaff(
		wRowNum INT , RowID bigint, wTableRID bigint,wTableCodeIn VARCHAR(14),  wFollowBy bigint, wStartDt datetime2, wEndDt datetime2, 
		wStatus char(1), wUpdDt datetime2, wAuthBy bigint, wRemark nvarchar(1000)	
	)

    DECLARE @sTranLog AS TABLE  (
		RowID bigint , wCustWinLossTranRID bigint ,wStatus CHAR(1),  wOperationType varchar(400), wCustomerRid bigint , wAgentStaffName nvarchar(100), 
		wAgentNickName NVARCHAR(80), wTableCodeIn varchar(14), wSeatType varchar(5), wSeatID int , wOccupiedTable char(1), wCapitalRemark nvarchar(1000), 
		wLeaveRemark nvarchar(400), wCustRemark nvarchar(400), wLikeRemark nvarchar(400), wOperateType varchar(5), 
		wPlayType varchar(10), wFollowBy bigint , wPendingFollowBy bigint , wTableFollowBy bigint , wUpdBy bigint , wUpdDt DATETIME2,
		wWinLoss_IPad numeric(18,4),wStatus_IPad nchar(1),wEndTime_IPad datetime2,wRemark_IPad nvarchar(400),wCapitalRemark_IPad nvarchar(1000),wLeaveRemark_IPad nvarchar(200),
		wPlayRatio NUMERIC(18,4), wTopAmt NUMERIC(18,4), wRemark NVARCHAR(200), wStartTime DATETIME2, wEndTime DATETIME2, wCurrCode VARCHAR(3), wWinLoss NUMERIC(18,4), 
		wRollingAmt NUMERIC(18,4), wRefNoBPlay VARCHAR(200), wCustName NVARCHAR(50)
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eCustWinLossTableStaff
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_CustWinLossTableStaff
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint, wTableRID bigint,wTableCodeIn VARCHAR(14),  wFollowBy bigint,wOrgFollowBy BIGINT, wStartDt datetime2, wEndDt datetime2, 
		wStatus char(1), wUpdDt datetime2, wAuthBy bigint, wRemark nvarchar(1000),wIsSameFollower INT ,wAction VARCHAR(1)
	)

	BEGIN TRY
	IF @sBeginTranCount = 0 
		BEGIN
			BEGIN TRAN
		END

		UPDATE #sDataSet_CustWinLossTableStaff SET wTableRID = CONVERT(BIGINT,wTableCodeIn),wAction = 'I';

		INSERT INTO #sDataSet_CustWinLossTableStaff
		        ( RowID ,
				  wTableRID,
				  wTableCodeIn,
				  wFollowBy,
				  wOrgFollowBy,
				  wStatus,
		          wAction
		        )
		SELECT DISTINCT cwt.RowID,cwt.wTableRID,CAST(cwt.wTableRID AS VARCHAR(14)),s.wFollowBy,s.wOrgFollowBy,cwt.wStatus,'C'
			FROM RollsMary.dbo.eCustWinLossTableStaff  AS cwt 
			INNER JOIN #sDataSet_CustWinLossTableStaff AS s ON cwt.wFollowBy = s.wOrgFollowBy		
		WHERE  cwt.wTableRID NOT IN (SELECT wTableRID FROM #sDataSet_CustWinLossTableStaff)
		AND cwt.wStatus = 'O';

		--判斷原跟單員工是否正確
		UPDATE s SET s.wIsSameFollower = CASE WHEN s.wOrgFollowBy = cwts.wFollowBy THEN 0 ELSE 1 END
			FROM #sDataSet_CustWinLossTableStaff AS s
			INNER JOIN RollsMary.dbo.eCustWinLossTableStaff AS cwts ON s.wTableRID = cwts.wTableRID
		WHERE cwts.wStatus = 'O' AND s.wAction = 'I';

		IF (SELECT SUM(ISNULL(wIsSameFollower,0)) FROM #sDataSet_CustWinLossTableStaff WHERE wAction = 'I') > 0 BEGIN
			SET @pErrCode = 1003;
			SET @pErrMsg = N'該枱號原跟單員工不一致';
			RAISERROR (@pErrMsg, 16, 1);		
		END
		 
		;WITH cteCage AS(
			SELECT t.wCompNo,t.wCageCodeIn
			FROM RollsMary.dbo.eCustWinLossTableStaff AS cwt 
			LEFT JOIN RollsMary.dbo.mTable  AS t ON cwt.wTableRID = t.RowID  
			INNER JOIN #sDataSet_CustWinLossTableStaff AS d ON cwt.wFollowBy = d.wFollowBy
			WHERE cwt.wStatus = 'O' AND ISNULL(t.wCompNo,'') <>  '' AND ISNULL(t.wCageCodeIn,'') <> '' AND d.wAction = 'I'
			GROUP BY t.wCompNo,t.wCageCodeIn
			UNION 
			SELECT t.wCompNo,t.wCageCodeIn 
			FROM #sDataSet_CustWinLossTableStaff  AS d
			LEFT JOIN RollsMary.dbo.mTable AS t ON d.wTableRID = t.RowID	
			WHERE d.wAction = 'I'
			GROUP BY t.wCompNo,t.wCageCodeIn		 
			)
				 			
		SELECT @sCount = COUNT(0) FROM cteCage  		
		IF  @sCount > 1
		BEGIN
			SET @pErrCode = 1003;
			SET @pErrMsg = N'跟單員工正在其他廳跟單';
			RAISERROR (@pErrMsg, 16, 1);		
		END

        --Task #44737 判斷原跟單員工是否有交數請求正在進行 --20180228
        IF( SELECT COUNT(*) FROM RollsMary.dbo.mQuickTranRequest AS qtr
            INNER JOIN #sDataSet_CustWinLossTableStaff AS s ON qtr.wToFollowBy = s.wOrgFollowBy
            WHERE qtr.wCustWinLossTranRID > 0 AND qtr.wAction = 'REQUEST' AND qtr.wToFollowBy = s.wOrgFollowBy) > 0
        BEGIN
            SET @pErrCode = 1003;
			SET @pErrMsg = N'有交數請求需要先處理';
			RAISERROR (@pErrMsg, 16, 1);
        END
        --Task #44737 END
		     
		INSERT INTO #sNewStaff
		    ( 
				wRowNum,
		        wTableRID ,
		        wTableCodeIn ,
		        wFollowBy ,
		        wStartDt ,
		        wEndDt ,
		        wStatus ,
		        wUpdDt ,
		        wAuthBy ,
		        wRemark
		    )
		SELECT ROW_NUMBER()OVER(ORDER BY wTableRID),  wTableRID,wTableCodeIn, wFollowBy, GETDATE(), wEndDt, 'O', GETDATE(), wOrgFollowBy, wRemark 
			FROM #sDataSet_CustWinLossTableStaff 
		--WHERE wAction = 'I'			--沒有客人的枱默認都換成新的跟單人(沒有客人的枱不會在[spq].[GetCustWinLossTableStaff_ShifCut]中顯示.) 20170516 
		GROUP BY wTableRID,wTableCodeIn, wFollowBy, wEndDt, wOrgFollowBy, wRemark 


		SELECT @sRecCount = COUNT(*) FROM #sNewStaff;
		WHILE @sRuningIndex <= @sRecCount BEGIN
			EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
			UPDATE #sNewStaff SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	        SET @sRuningIndex = @sRuningIndex + 1;
		END    

		UPDATE cts SET cts.wStatus = 'C',cts.wEndDt = GETDATE()
			FROM RollsMary.dbo.eCustWinLossTableStaff AS cts 
			INNER JOIN #sDataSet_CustWinLossTableStaff AS s ON cts.wTableRID = s.wTableRID
		WHERE cts.wStatus = 'O'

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
		SELECT  RowID, wTableRID, wFollowBy, wStartDt, wEndDt, wStatus, wUpdDt, wAuthBy, wRemark FROM #sNewStaff
		--當該跟單人沒有客人時界面會傳過來一個wTableRID=0的記錄過來
		WHERE wTableRID <> 0

		---Task #35630 增加日誌log	----------begin	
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
				data.wFollowBy,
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
				INNER JOIN #sNewStaff AS data ON cwl.wTableCodeIn = data.wTableCodeIn	
				LEFT JOIN RollsMary.dbo.eCustWinLossDtl_Draft AS cwdr  ON cwdr.wCustWinLossTranRID = cwl.RowID		
				WHERE ISNULL(cwl.RowID,'') <> '' AND  cwl.wStatus = 'O' 			
		)			
		INSERT INTO @sTranLog
			    ( 
			        wCustWinLossTranRID ,
				   wOperationType,
				   wStatus,
			        wCustomerRid ,
			        wAgentStaffName ,
				   wAgentNickName,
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
				   wWinLoss_IPad,
				   wStatus_IPad,
				   wEndTime_IPad,
				   wRemark_IPad,
				   wCapitalRemark_IPad,
				   wLeaveRemark_IPad,
			        wUpdBy ,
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
		SELECT	   wCustWinLossTranRID ,
				   '14',
				   wStatus,
			        wCustomerRid ,
			        wAgentStaffName ,
				   wNickName,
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
				   wWinLoss_IPad,
				   wStatus_IPad,
				   wEndTime_IPad,
				   wRemark_IPad,
				   wCapitalRemark_IPad,
				   wLeaveRemark_IPad,
			        wFollowBy ,
			        dbo.fnUTC8Now(),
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
		FROM cteCwl
					
		SET @sXMLStr = (	
				SELECT
					wCustWinLossTranRID ,
					wOperationType,
					wStatus,
			        wCustomerRid ,
			        wAgentStaffName ,
					wAgentNickName,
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
				   wWinLoss_IPad,
				   wStatus_IPad,
				   wEndTime_IPad,
				   wRemark_IPad,
				   wCapitalRemark_IPad,
				   wLeaveRemark_IPad,
			        wUpdBy ,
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
				FROM @sTranLog AS tempXML
							FOR XML RAW('Record'),
								ROOT('DataSet')		
			)			

			EXEC RollsMary.spa.SetCustWinLossTranLog 
				@pXML = @sXMLStr, -- xml
				@pActionType = 'I', -- char(1)
				@pMainCompNo = @pMainCompNo, -- int
				@pNonceToken = null, -- varchar(64)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT-- nvarchar(200)
			
		---Task #35630 增加日誌log	----------end



		IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0
		BEGIN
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
	  	EXEC RollsMary.spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		
	END CATCH	
	
	IF OBJECT_ID('tempdb..#sDataSet_CustWinLossTableStaff') IS NOT NULL 
		DROP TABLE #sDataSet_CustWinLossTableStaff
	IF OBJECT_ID('tempdb..#sNewStaff') IS NOT NULL 
		DROP TABLE #sNewStaff
	
END









GO
