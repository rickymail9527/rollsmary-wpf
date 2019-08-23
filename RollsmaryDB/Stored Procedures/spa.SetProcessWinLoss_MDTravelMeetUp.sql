SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessWinLoss_MDTravelMeetUp]
(
/*
	版面: 場面管理->客戶接觸->客戶旅程
	Remark:
			declare @pMsg nvarchar(200)
			exec  [spa].[SetProcessWinLoss_MDTravelMeetUp] N'<DataSet><Record RowID="10000000020706"  wTripRid ="123" wAgentCodeIn="333" wLineGrp=""  wStartDateTime="2017-10-11 15:54:18.680" wEndDateTime="2017-10-12 15:54:18.680" wUpdBy="0" wUpdDt="2017-10-12 15:54:18.680" wFieldIdentity="CUST" /> </DataSet>','U',10,NULL,null,@pMsg output
			select @pMsg

*/
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64) ,
	@pErrCode		INT OUTPUT,
	@pErrMsg		NVARCHAR(200)  OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	 DECLARE @sBeginTranCount	INT =0,
			 @sDocHandle		INT ,
			 @sCreateDt			DATETIME2=SYSDATETIME(),
			 @sUpdateDt			DATETIME2=SYSDATETIME(),
			 @sWinLossRowID		BIGINT,
			 @sLineGrp			NVARCHAR(10), 
			 @sCurrCode			VARCHAR(3),
			 @sMDAgentType	VARCHAR(15),
			 @sXMLStr			NVARCHAR(MAX),
			 @sWinLossXML		NVARCHAR(MAX)
	 
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	----dbml
	--SELECT * FROM @sReturnRowID
	--RETURN
	 
	CREATE TABLE #sWinLoss(
		RowID bigint ,
		wCompLocation varchar(50) ,
		wCompLocationGrp varchar(15) ,
		wCompNo int ,
		wCageCodeIn varchar(14) ,
		wRollTranNo varchar(14) ,
		wDate date ,
		wCustName nvarchar(100) ,
		wIDNo varchar(50),
		wIDType varchar(50),
		wIsCertification char(1),
		wCapitalAmt numeric(18,4) ,
		wCapitalRemark nvarchar(1000) ,
		wLeaveRemark nvarchar(400) ,
		wCustRemark nvarchar(100) ,
		wLikeRemark nvarchar(400) ,
		wStartTime datetime2 ,
		wEndTime datetime2 ,
		wWinLoss numeric(18,4) ,
		wWinLossHKD numeric(18,4) ,
		wTableCodeIn varchar(14) ,
		wRealStartTime datetime2 ,
		wCurrCode varchar(3) ,
		wFxRate numeric(12,6) ,
		wOperateType varchar(5) ,
		wPlayType varchar(10) ,
		wRealEndTime datetime2 ,
		wStatus char(1) ,
		wRemark nvarchar(400) ,
		wUpdBy bigint ,
		wUpdDt datetime2 ,
		wAgentCodeIn varchar(14) ,
		wAgentCode nvarchar(40) ,
		wCardCode nvarchar(5) ,
		wLineGrp nvarchar(10) ,
		wViewGrp nvarchar(10) ,
		wAgentCName nvarchar(30) ,
		wAgentEName nvarchar(40) ,
		wAgentNickName NVARCHAR(40),
		wCreateDate datetime2 ,
		wAccountType varchar(10) ,
		wSort1 nvarchar(20) ,
		wSort2 nvarchar(20) ,
		wSort3 nvarchar(20) ,
		wMthInterestAmt numeric(18,4),
		wShareAmt numeric(18,4) ,
		wStoreCashChip numeric(18,4) ,
		wCustomerRid bigint ,
		wAgentStaffName nvarchar(50) ,
		wUpdByCName nvarchar(30) ,
		wUsrId varchar(15) ,
		wCompCName nvarchar(30) ,
		wRollingAmt numeric(18,4) ,
		wBatchNo varchar(14) ,
		wAgentCode_Display nvarchar(60) ,
		wTableName nvarchar(30) ,
		wRoomCName nvarchar(50) ,
		wEliteCodeIn varchar(14) ,
		wIsOperateTran char(1) ,
		wTranNo varchar(14) ,
		wOperateTranDtlRID bigint ,
		wOpStatusOperate varchar(5) ,
		wOpStatusPlace varchar(5) ,
		wOpAmount numeric(18,4) ,
		wOpRolling numeric(18,4) ,
		wOpWinLoss numeric(18,4) ,
		wRouteUsrID nvarchar(50) ,
		wRouteSessionID nvarchar(50) ,
		wRefNoBPlay varchar(200) ,
		wBPlaySeqNo int ,
		wAgentType varchar(15) ,
		wMDAgentType NVARCHAR(15),
		wChipCode varchar(10) ,
		wSeatID int ,
		wRollTranRollingAmt numeric(18,4) ,
		wRelateCustWLTranRID bigint ,
		wGameCName nvarchar(50) ,
		wGameRid bigint ,
		wIsShareGame char(1) ,
		wIsGambleTableUp char(1) ,
		wGambleTableUpAmt numeric(18,4) ,
		wPotentialSMS char(1) ,
		wSeatType varchar(5) ,
		wOccupiedTable char(1) ,
		wSMSRemark nvarchar(200) ,
		wShowSMSRemark char(1),
		wIpadRemark NVARCHAR(400),
		wIpadWinLoss NUMERIC(18,4),
		wIpadStatus CHAR(1),
		wIpadEndTime DATETIME2,
		wIpadCapitalRemark NVARCHAR(1000),
		wIpadLeaveRemark NVARCHAR(200),
		wIpadTableAmount numeric(18,4) ,
		wFollower		NVARCHAR(30),
		wOpenSMSStatus  char(1),
		wCnt int,
		wLastRowID bigint,
		wLastStatus char(1),
		wLastPotentialSMS CHAR(1),
		wAdmissionID bigint,
		wZoneCD varchar(10)
	) 

		
		        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    

	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
			RowID BIGINT,wAgentCodeIn VARCHAR(14),wTripRid BIGINT,wLineGrp NVARCHAR(10),wCompNo INT,wStartDateTime DATETIME2,wEndDateTime DATETIME2,wUpdBy BIGINT,wUpdDt DATETIME2,wMDAgentType VARCHAR(15)
	)
	 

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	   	 SELECT @sLineGrp = wLineGrp, @sWinLossRowID = RowID, @sMDAgentType = wMDAgentType  FROM #sDataSet 

		SELECT @sCurrCode = cwl.wCurrCode 
			FROM dbo.eCustWinLossTran AS cwl
			LEFT JOIN dbo.eCustWinLossDtl AS cwdtl ON cwl.RowID = cwdtl.wCustWinLossTranRID
		WHERE cwl.RowID = @sWinLossRowID

		INSERT INTO #sWinLoss
				( RowID, wCompLocation, wCompLocationGrp, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCustName, wIDNo, wIDType,
					wIsCertification, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wStartTime, wEndTime,
					wWinLoss, wWinLossHKD, wTableCodeIn, wRealStartTime, wCurrCode, wFxRate, wOperateType, wPlayType,
					wRealEndTime, wStatus, wRemark, wUpdBy, wUpdDt, wAgentCodeIn, wAgentCode, wCardCode, wLineGrp, wViewGrp,
					wAgentCName, wAgentEName, wAgentNickName, wCreateDate, wAccountType, wSort1, wSort2, wSort3, wMthInterestAmt,
					wShareAmt, wStoreCashChip, wCustomerRid, wAgentStaffName, wUpdByCName, wUsrId, wCompCName, wRollingAmt,
					wBatchNo, wAgentCode_Display, wTableName, wRoomCName, wEliteCodeIn, wIsOperateTran, wTranNo,
					wOperateTranDtlRID, wOpStatusOperate, wOpStatusPlace, wOpAmount, wOpRolling, wOpWinLoss, wRouteUsrID,
					wRouteSessionID, wRefNoBPlay, wBPlaySeqNo, wAgentType, wMDAgentType, wChipCode, wSeatID, wRollTranRollingAmt,
					wRelateCustWLTranRID, wGameCName, wGameRid, wIsShareGame, wIsGambleTableUp, wGambleTableUpAmt, wPotentialSMS,
					wSeatType, wOccupiedTable, wSMSRemark, wShowSMSRemark, wIpadRemark, wIpadWinLoss, wIpadStatus, wIpadEndTime,
					wIpadCapitalRemark, wIpadLeaveRemark, wIpadTableAmount, wFollower,wOpenSMSStatus,  
					wLastRowID, wLastStatus, wLastPotentialSMS, wAdmissionID, wZoneCD, wCnt)
		EXEC [spq].[GetCustWinLoss_PLACE] 
			@pLineGrp = @sLineGrp,
			@pRowID = @sWinLossRowID,
			@pCurrCode = @sCurrCode,
			@pPageSize = 1,
			@pPageNum = 1

	    IF @pActionType = 'U' BEGIN

			UPDATE #sWinLoss SET wMDAgentType = @sMDAgentType;
			SET @sWinLossXML = (SELECT  * FROM #sWinLoss FOR XML RAW('Record'), ROOT('DataSet'))		;		

			EXEC  [spa].[SetCustWinLossTran]
				@pXML =	@sWinLossXML ,
				@pActionType =	'U' ,
				@pMainCompNo =	@pMainCompNo ,
				@pNonceToken =	@pNonceToken ,
				@pErrCode =	@pErrCode OUTPUT,
				@pErrMsg =	@pErrMsg OUTPUT
			IF @pErrMsg <>  '' AND @pErrMsg <> 'OK'
			BEGIN
				RAISERROR(@pErrMsg,16,1);
			END
			
							
			SELECT @sXMLStr = (SELECT ds.wAgentCodeIn AS wAgentCodeIn,'eCustWinLossTran' AS wTableName, IIF(cwltrl.RowID IS  NULL,ds.RowID, cwlt.wRelateCustWLTranRID) AS wTableRid,'MARY' AS wFromType,  
								    IIF(cwltrl.RowID IS  NULL,ISNULL(cwlt.wRealStartTime,ds.wStartDateTime), ISNULL(cwltrl.wRealStartTime,cwltrl.wStartTime)) AS wStartDateTime, 
									IIF(ds.wTripRid IS NOT NULL,NULL,IIF(cwltrl.RowID IS  NULL ,ISNULL(cwlt.wRealEndTime,ds.wEndDateTime),ISNULL(cwltrl.wRealEndTime,cwltrl.wEndTime))) AS wEndDateTime,
									'A' AS wStatus, @sCreateDt AS wCreateDateTime,
									ds.wTripRid AS wTripRid ,'I' AS RecordState,
									ds.wUpdBy AS wUpdBy, ds.wUpdDt AS wUpdDt, 'spa.SetProcessMDTravelMeetUp' AS wCreateSrc,ds.wCompNo AS wCompNo
								FROM #sDataSet AS ds INNER JOIN
									dbo.eCustWinLossTran AS cwlt ON ds.RowID = cwlt.RowID LEFT JOIN
									dbo.eCustWinLossTran  AS cwltrl ON cwlt.wRelateCustWLTranRID = cwltrl.RowID
								FOR XML RAW('Record'),ROOT('DataSet'))
			SELECT @sXMLStr AS xmlStr;
			EXEC [spa].[SetProcessTripActionFlow] @sXMLStr,@pMainCompNo,0,@pNonceToken,'N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
			IF ISNULL(@pErrMsg,'') <> ''
			BEGIN
				RAISERROR(@pErrMsg, 11, 1);
			END
	    END

	
		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSet
	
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
