SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[UpdateCustWinLossRemark_CopyAll]
(
	/*
		版面:  場面管理->客人管理
		備註:   全部複製 20170929 客人list 新修改  Mary果邊既ipad本金備註同ipad離枱備註加1個btn, 按後要入經手人之後copy到Mary本金備註/離枱備註

		

	*/

	@pCustWinLossTranRID	BIGINT,
	@pRemarkType			VARCHAR(10),	
	@pMainCompNo			INT,
	@pNonceToken			VARCHAR(64), 
	@pRtnRowID				BIGINT OUTPUT,
	@pErrCode				INT OUTPUT	,
	@pErrMsg				NVARCHAR(200) OUTPUT	
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRemarkTable AS TABLE (
			wRowNum INT,
			RowID BIGINT,
			wCustWinLossTranRID BIGINT,
			wRemarkType VARCHAR(10),
			wInputType VARCHAR(4),
			wAction VARCHAR(10),
			wAmt NUMERIC(18, 4),
			wAmtType VARCHAR(10),
			wSeqNo SMALLINT,
			wUpdDt DATETIME2(7),
			wDate DATE,
			wIsAddCapital CHAR(1),
			wRemark	NVARCHAR(1000)
	)

	DECLARE @sOrgCustWinLossTranLog AS TABLE (
		RowID bigint , wCustWinLossTranRID bigint , wStep INT ,wStatus CHAR(1), wOperationType varchar(400), wCustomerRid bigint , wAgentStaffName nvarchar(100), 
		wAgentNickName NVARCHAR(80), wTableCodeIn varchar(14), wSeatType varchar(5), wSeatID int , wOccupiedTable char(1), wCapitalRemark nvarchar(1000), 
		wLeaveRemark nvarchar(400), wCustRemark nvarchar(400), wLikeRemark nvarchar(400), wOperateType varchar(5), 
		wPlayType varchar(10), wFollowBy bigint , wPendingFollowBy bigint , wTableFollowBy bigint ,wWinLoss_IPad numeric(18,4),	wStatus_IPad nchar(1),	
		wEndTime_IPad datetime2,wRemark_IPad nvarchar(400),	wCapitalRemark_IPad nvarchar(1000),	wLeaveRemark_IPad nvarchar(200), wUpdBy bigint , wUpdDt DATETIME2,
		wPlayRatio NUMERIC(18,4), wTopAmt NUMERIC(18,4), wRemark NVARCHAR(200), wStartTime DATETIME2, wEndTime DATETIME2, wCurrCode VARCHAR(3), wWinLoss NUMERIC(18,4), 
		wRollingAmt NUMERIC(18,4), wRefNoBPlay VARCHAR(200), wCustName NVARCHAR(50)
	)

	DECLARE @sNewCustWinLossTranLog AS TABLE (
		RowID bigint , wCustWinLossTranRID bigint , wStep INT ,wStatus CHAR(1), wOperationType varchar(400), wCustomerRid bigint , wAgentStaffName nvarchar(100), 
		wAgentNickName NVARCHAR(80), wTableCodeIn varchar(14), wSeatType varchar(5), wSeatID int , wOccupiedTable char(1), wCapitalRemark nvarchar(1000), 
		wLeaveRemark nvarchar(400), wCustRemark nvarchar(400), wLikeRemark nvarchar(400), wOperateType varchar(5), 
		wPlayType varchar(10), wFollowBy bigint , wPendingFollowBy bigint , wTableFollowBy bigint ,wWinLoss_IPad numeric(18,4),	wStatus_IPad nchar(1),	
		wEndTime_IPad datetime2,wRemark_IPad nvarchar(400),	wCapitalRemark_IPad nvarchar(1000),	wLeaveRemark_IPad nvarchar(200), wUpdBy bigint , wUpdDt DATETIME2,
		wPlayRatio NUMERIC(18,4), wTopAmt NUMERIC(18,4), wRemark NVARCHAR(200), wStartTime DATETIME2, wEndTime DATETIME2, wCurrCode VARCHAR(3), wWinLoss NUMERIC(18,4), 
		wRollingAmt NUMERIC(18,4), wRefNoBPlay VARCHAR(200), wCustName NVARCHAR(50)
	)

	DECLARE
		@sThisTableName			VARCHAR(50) = 'eCustWinLossRemark', -- For RowID
		@sBeginTranCount		INT = 0,
		@sCount					INT,
		@sIndex					INT = 1,
		@sUpdt					DATETIME2 = SYSDATETIME(),
		@sRowID					BIGINT,
		@sOldXMLStr				NVARCHAR(MAX),
		@sXMLStr				NVARCHAR(MAX),
		@sRemark				NVARCHAR(1000)



	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	BEGIN TRY
	
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
      
		INSERT INTO @sRemarkTable
			    ( 
					wRowNum,
					RowID ,
			        wCustWinLossTranRID ,
			        wRemarkType ,
			        wInputType ,
			        wAction ,
			        wAmt ,
			        wAmtType ,
			        wSeqNo ,
			        wUpdDt ,
			        wDate ,
			        wIsAddCapital
			    )
		SELECT 
			   ROW_NUMBER() OVER(ORDER BY RowID),
				RowID,
				wCustWinLossTranRID ,
			    wRemarkType ,
			    '' ,
			    wAction ,
			    wAmt ,
			    wAmtType ,
			    wSeqNo ,
			    @sUpdt ,
			    wDate ,
			    wIsAddCapital
		FROM RollsMary.dbo.eCustWinLossRemark
		WHERE wCustWinLossTranRID = @pCustWinLossTranRID AND wRemarkType = @pRemarkType AND ISNULL(wInputType,'') = 'IPAD'
		
		IF (SELECT COUNT(0) FROM @sRemarkTable) <= 0 BEGIN
			SET @pErrCode = 1
			SET @pErrMsg = N'沒有可以複製的資料'
			RAISERROR (@pErrMsg, 11, 1)
		END

		SELECT @sCount = COUNT(0) FROM @sRemarkTable
		WHILE @sIndex <= @sCount BEGIN
			EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT	
			UPDATE @sRemarkTable SET RowID = @sRowID WHERE wRowNum = @sIndex;	
			SET @sIndex = @sIndex + 1;
		END

		-------------------------Task #38494 場面app修改ver3_寫log&&枱號跟單員工報表 part1 begin ------------
			
		INSERT INTO @sOrgCustWinLossTranLog
				( 
					wCustWinLossTranRID ,	        
					wCapitalRemark ,
					wLeaveRemark ,
					wCustRemark ,
					wLikeRemark ,
					wTableCodeIn ,
					wOperateType ,
					wPlayType ,				  				  				  				
					wStatus ,
					wAgentNickName ,
					wCustomerRid ,
					wAgentStaffName ,
					wSeatID ,
					wSeatType ,				  
					wOccupiedTable ,
					wRemark_IPad ,
					wWinLoss_IPad ,
					wStatus_IPad ,
					wEndTime_IPad ,
					wCapitalRemark_IPad ,
					wLeaveRemark_IPad ,
					wTableFollowBy ,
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
		EXEC [spq].[GetCustWinLossForLog] @pCustWinLossTranRID
	
		INSERT INTO @sNewCustWinLossTranLog
				(wCustWinLossTranRID, wStep, wStatus, wOperationType, wCustomerRid, wAgentStaffName, wAgentNickName, wTableCodeIn, wSeatType,wSeatID, wOccupiedTable, 
					wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wOperateType, wPlayType, wFollowBy,wPendingFollowBy, wTableFollowBy, 
					wWinLoss_IPad, wStatus_IPad, wEndTime_IPad, wRemark_IPad, wCapitalRemark_IPad, wLeaveRemark_IPad,wUpdBy,wUpdDt, wPlayRatio, wTopAmt, wRemark, 
					wStartTime, wEndTime, wCurrCode, wWinLoss, wRollingAmt, wRefNoBPlay, wCustName)
		SELECT  wCustWinLossTranRID, wStep, wStatus, wOperationType, wCustomerRid, wAgentStaffName, wAgentNickName, wTableCodeIn, wSeatType,wSeatID, wOccupiedTable, 
				wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wOperateType, wPlayType, wFollowBy,wPendingFollowBy, wTableFollowBy, 
				wWinLoss_IPad, wStatus_IPad, wEndTime_IPad, wRemark_IPad, wCapitalRemark_IPad, wLeaveRemark_IPad,wUpdBy,@sUpdt, wPlayRatio, wTopAmt, wRemark, 
				wStartTime, wEndTime, wCurrCode, wWinLoss, wRollingAmt, wRefNoBPlay, wCustName
		FROM @sOrgCustWinLossTranLog

		-------------------------Task #38494 場面app修改ver3_寫log&&枱號跟單員工報表 part1 end ------------
		DELETE  RollsMary.dbo.eCustWinLossRemark WHERE wCustWinLossTranRID = @pCustWinLossTranRID  AND wRemarkType = @pRemarkType  AND ISNULL(wInputType,'') = ''

		INSERT INTO RollsMary.dbo.eCustWinLossRemark
			        ( RowID ,
			          wCustWinLossTranRID ,
			          wRemarkType ,
			          wInputType ,
			          wAction ,
			          wAmt ,
			          wAmtType ,
			          wSeqNo ,
			          wUpdDt ,
			          wDate ,
			          wIsAddCapital
			        )
		SELECT  RowID,
				wCustWinLossTranRID ,
			    wRemarkType ,
			    wInputType,
			    wAction ,
			    wAmt ,
			    wAmtType ,
			    wSeqNo ,
			    wUpdDt ,
			    wDate ,
			    wIsAddCapital
		FROM @sRemarkTable


		IF	@pRemarkType = 'CAPITAL' BEGIN

			SELECT @sRemark = wCapitalRemark_IPad  FROM RollsMary.dbo.eCustWinLossDtl_Draft WHERE wCustWinLossTranRID = @pCustWinLossTranRID;

			UPDATE  RollsMary.dbo.eCustWinLossTran SET wCapitalRemark = @sRemark WHERE RowID IN (
				SELECT wCustWinLossTranRID FROM @sRemarkTable)	
					
			UPDATE @sNewCustWinLossTranLog SET wCapitalRemark = @sRemark;
								
		END 
		ELSE BEGIN
			SELECT @sRemark = wLeaveRemark_IPad  FROM RollsMary.dbo.eCustWinLossDtl_Draft WHERE wCustWinLossTranRID = @pCustWinLossTranRID;
			
			UPDATE  RollsMary.dbo.eCustWinLossTran SET wLeaveRemark = @sRemark WHERE RowID IN (
				SELECT wCustWinLossTranRID FROM @sRemarkTable)	
				
			UPDATE @sNewCustWinLossTranLog SET wLeaveRemark = @sRemark;			
		END

		-----------Task #38494 場面app修改ver3_寫log&&枱號跟單員工報表 20171016 part2 begin-----------------	

			
		SET @sOldXMLStr = (SELECT
				wCustWinLossTranRID, wStep, wStatus, wOperationType, wCustomerRid, wAgentStaffName, wAgentNickName, wTableCodeIn, wSeatType,wSeatID, wOccupiedTable, 
				wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wOperateType, wPlayType, wFollowBy,wPendingFollowBy, wTableFollowBy, 
				wWinLoss_IPad, wStatus_IPad, wEndTime_IPad, wRemark_IPad, wCapitalRemark_IPad, wLeaveRemark_IPad,wUpdBy,wUpdDt,
				wPlayRatio, wTopAmt, wRemark, wStartTime, wEndTime, wCurrCode, wWinLoss, wRollingAmt, wRefNoBPlay, wCustName
				FROM @sOrgCustWinLossTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			
				
		SET @sXMLStr = (SELECT
				wCustWinLossTranRID, wStep, wStatus, wOperationType, wCustomerRid, wAgentStaffName, wAgentNickName, wTableCodeIn, wSeatType,wSeatID, wOccupiedTable, 
				wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wOperateType, wPlayType, wFollowBy,wPendingFollowBy, wTableFollowBy, 
				wWinLoss_IPad, wStatus_IPad, wEndTime_IPad, wRemark_IPad, wCapitalRemark_IPad, wLeaveRemark_IPad,wUpdBy,wUpdDt,
				wPlayRatio, wTopAmt, wRemark, wStartTime, wEndTime, wCurrCode, wWinLoss, wRollingAmt, wRefNoBPlay, wCustName
				FROM @sNewCustWinLossTranLog AS tempXML FOR XML RAW('Record'),ROOT('DataSet'));
			

		EXEC RollsMary.[spa].[ProcessCustWinLossTranLog]
			@pXML = @sXMLStr, -- xml
			@pOldXML = @sOldXMLStr,
			@pActionType = 'I', -- char(1)
			@pMainCompNo = @pMainCompNo, -- int
			@pNonceToken = NULL, -- varchar(64)
			@pRtnRowID	= 0,
			@pErrCode = @pErrCode OUTPUT, -- int
			@pErrMsg = @pErrMsg  OUTPUT-- nvarchar(200)
		-----------Task #38494 場面app修改ver3_寫log&&枱號跟單員工報表 20171016 part2 end-----------------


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
	  	EXEC RollsMary.spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

END

























GO
