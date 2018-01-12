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
		RowID bigint , wCustWinLossTranRID bigint , wOperationType varchar(400), wCustomerRid bigint , wAgentStaffName nvarchar(100), 
		wTableCodeIn varchar(14), wSeatType varchar(5), wSeatID int , wOccupiedTable char(1), wCapitalRemark nvarchar(400), 
		wLeaveRemark nvarchar(400), wCustRemark nvarchar(400), wLikeRemark nvarchar(400), wOperateType varchar(5), 
		wPlayType varchar(10), wFollowBy bigint , wPendingFollowBy bigint , wTableFollowBy bigint , wUpdBy bigint , wUpdDt datetime2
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
			FROM dbo.eCustWinLossTableStaff  AS cwt 
			INNER JOIN #sDataSet_CustWinLossTableStaff AS s ON cwt.wFollowBy = s.wOrgFollowBy		
		WHERE  cwt.wTableRID NOT IN (SELECT wTableRID FROM #sDataSet_CustWinLossTableStaff)
		AND cwt.wStatus = 'O';

		--判斷原跟單員工是否正確
		UPDATE s SET s.wIsSameFollower = CASE WHEN s.wOrgFollowBy = cwts.wFollowBy THEN 0 ELSE 1 END
			FROM #sDataSet_CustWinLossTableStaff AS s
			INNER JOIN dbo.eCustWinLossTableStaff AS cwts ON s.wTableRID = cwts.wTableRID
		WHERE cwts.wStatus = 'O' AND s.wAction = 'I';

		IF (SELECT SUM(ISNULL(wIsSameFollower,0)) FROM #sDataSet_CustWinLossTableStaff WHERE wAction = 'I') > 0 BEGIN
			SET @pErrCode = 1003;
			SET @pErrMsg = N'該枱號原跟單員工不一致';
			RAISERROR (@pErrMsg, 16, 1);		
		END
		 
		;WITH cteCage AS(
			SELECT t.wCompNo,t.wCageCodeIn
			FROM dbo.eCustWinLossTableStaff AS cwt 
			LEFT JOIN dbo.mTable  AS t ON cwt.wTableRID = t.RowID  
			INNER JOIN #sDataSet_CustWinLossTableStaff AS d ON cwt.wFollowBy = d.wFollowBy
			WHERE cwt.wStatus = 'O' AND ISNULL(t.wCompNo,'') <>  '' AND ISNULL(t.wCageCodeIn,'') <> '' AND d.wAction = 'I'
			GROUP BY t.wCompNo,t.wCageCodeIn
			UNION 
			SELECT t.wCompNo,t.wCageCodeIn 
			FROM #sDataSet_CustWinLossTableStaff  AS d
			LEFT JOIN dbo.mTable AS t ON d.wTableRID = t.RowID	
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
			FROM dbo.eCustWinLossTableStaff AS cts 
			INNER JOIN #sDataSet_CustWinLossTableStaff AS s ON cts.wTableRID = s.wTableRID
		WHERE cts.wStatus = 'O'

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
		SELECT  RowID, wTableRID, wFollowBy, wStartDt, wEndDt, wStatus, wUpdDt, wAuthBy, wRemark FROM #sNewStaff
		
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
			FROM dbo.eRollTran ert
		),
		cteCwl AS (
				SELECT cwl.RowID AS wCustWinLossTranRID,cwl.wCustomerRid,rt.wAgentStaffName,cwl.wTableCodeIn,cwl.wSeatType,cwld.wSeatID,
				cwl.wOccupiedTable,cwl.wCapitalRemark,cwl.wLeaveRemark,cwl.wCustRemark,cwl.wLikeRemark,cwl.wOperateType,cwl.wPlayType,
				data.wFollowBy				 
				FROM dbo.eCustWinLossTran AS cwl
				LEFT JOIN dbo.eCustWinLossDtl AS cwld ON cwl.RowID = cwld.wCustWinLossTranRID
				LEFT OUTER JOIN cteAllRollTran AS rt ON cwl.wRollTranNo = rt.wTranNo	
				INNER JOIN #sNewStaff AS data ON cwl.wTableCodeIn = data.wTableCodeIn	
				WHERE ISNULL(cwl.RowID,'') <> '' AND  cwl.wStatus = 'O' 			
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
					'14',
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
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		
	END CATCH	
	
	IF OBJECT_ID('tempdb..#sDataSet_CustWinLossTableStaff') IS NOT NULL 
		DROP TABLE #sDataSet_CustWinLossTableStaff
	IF OBJECT_ID('tempdb..#sNewStaff') IS NOT NULL 
		DROP TABLE #sNewStaff
	
END








GO


