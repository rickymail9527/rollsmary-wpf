SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SetTripSMSTrace]
(
	/*
		版面:RollsMary卡的入場和離場, CRM的開始行程，更新行程，結束行程
	*/
	@pXML		    XML,
	@pDtlXML        XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT, --這個用LoginInfo.wCompNo
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
			print('[test].[SetTripSMSTrace] start');
	DECLARE	@sBeginTranCount     INT = 0,
			@sDocHandle		     INT,
			@sDtlDocHandle		 INT,
			@sCteIndex           INT = 1,
			@sCteCount			 INT = 0,
			@sTripDtlIndex       INT = 1,
			@sTripDtlCount       INT = 0,
			@sThisTableName		 VARCHAR(200) = 'eTripDtl',

			@sAgentCodeIn		 VARCHAR(14),
			@sCompNo			 INT, --這個用單的公司
			@sTripRid			 BIGINT,
			@sTripTitle			 NVARCHAR(30),
			@sTripRemark		 NVARCHAR(200),
			@sTravelPeriodFromDt DATETIME2(7),
			@sTravelPeroidToDt   DATETIME2(7),
			@sSMSType			 VARCHAR(20), --進場(PlaceIn)，離場(PlaceOut)，開始行程(StartTrip)，更新行程(UpdateTrip)，結束行程(EndTrip)   當InfoType為Header的時候需要傳
			@sInfoType			 VARCHAR(20), --'Header','DateInfo','UpdateInfo','AgentInfo','PlaceInfo','BookingTripInfo','PreTripMsg','CurTripMsg','CompInfo','Footer'     可以傳多個，用逗號分隔開
			@sUpdBy				 BIGINT,
			@sUpdDt				 DATETIME2(7) = GETDATE(),

			@sLocationGrp 		 VARCHAR(15),
			@sCurTripDtlRid		 BIGINT,
			@sCurTableName       VARCHAR(30),
			@sCurTableRid        BIGINT,		
			@sCurInfoType		 VARCHAR(20),
			@sCurPriority		 INT,
			@sCurTripMsg		 NVARCHAR(MAX),
			@sTripXMLStr			 NVARCHAR(MAX),
			@sTripDtlXMLStr		 NVARCHAR(MAX),
			@sIsNewTripDtl       CHAR(1) = 'N'
			
    DECLARE @sReturnRid TABLE(
		RowID BIGINT
	)

	DECLARE @sInfoTypeAll TABLE(
		RowID INT IDENTITY(1,1),
		wInfoType VARCHAR(20),
		wPriority INT
	)

	DECLARE @sTempTripSMSTrace TABLE(
		wInfoType VARCHAR(20),
		wPriority INT,
		wMsg NVARCHAR(500),
		RecordState VARCHAR(1)
	)
	    
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	EXEC sp_xml_preparedocument @sDtlDocHandle OUTPUT, @pDtlXML

	--獲取參數放到臨時表
	SELECT
	    *
	INTO
	    #sDataSetParam
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wAgentCodeIn VARCHAR(14),wCompNo INT,wLocationGrp VARCHAR(15),wTripRid BIGINT,wTripTitle NVARCHAR(30),wTripRemark NVARCHAR(200),
		wTravelPeriodFromDt DATETIME2(7),wTravelPeriodToDt DATETIME2(7),
	    wSMSType VARCHAR(20),wInfoType VARCHAR(20),wUpdBy BIGINT,wUpdDt DATETIME2(7)
	)

	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY wTableName), 
	    *
	INTO
	    #sDataSetDtlParam
	FROM OPENXML (@sDtlDocHandle, 'DataSet/Record', 1)
	WITH (
		wTableName VARCHAR(30), wTableRid BIGINT, RecordState VARCHAR(1)
	)

	SELECT @sAgentCodeIn = wAgentCodeIn,
		   @sCompNo = wCompNo,
		   @sLocationGrp = wLocationGrp,
		   @sTripRid = wTripRid,
		   @sTripTitle = wTripTitle,
		   @sTripRemark = wTripRemark,
		   @sTravelPeriodFromDt = wTravelPeriodFromDt,
		   @sTravelPeroidToDt = wTravelPeriodToDt,
		   @sSMSType = wSMSType,
		   @sInfoType = wInfoType,
		   @sUpdBy = wUpdBy,
		   @sUpdDt = ISNULL(wUpdDt,GETDATE())
	FROM #sDataSetParam

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		print('[test].[SetTripSMSTrace] start 003');
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				print('[test].[SetTripSMSTrace] start 004');
		IF @pActionType = 'I'
		BEGIN
					print(concat('[test].[SetTripSMSTrace] start 005','@sTripRid=',@sTripRid));
			IF (ISNULL(@sTripRid,0) = 0)
			BEGIN
				--還沒綁定trip,先加trip

				IF (ISNULL(@sLocationGrp,'') <> '' AND ISNULL(@sCompNo,0) <> 0)
				BEGIN
					SELECT @sLocationGrp = wLocationGrp
					FROM dbo.mCompany 
					WHERE wCompNo = @sCompNo AND
						  wStatus = 'A'
				END

				SELECT TOP 1 @sTripRid = t.RowID 
				FROM dbo.eTrip t 
				INNER JOIN dbo.fnGetMDAgentLst() ma ON t.wAgentCodeIn = ma.wAgentCodeIn 
				WHERE t.wAgentCodeIn = @sAgentCodeIn AND 
					  t.wLocationGrp = @sLocationGrp AND 
					  t.wStartDateTime <= @sUpdDt AND 
					  t.wEndDateTime >= @sUpdDt AND 
					  t.wStatus = 'O'
				ORDER BY t.wUpdDt DESC

				IF ISNULL(@sTripRid,0) = 0 AND ISNULL(@sTripTitle,'') <> '' AND ISNULL(@sTripRemark,'') <> '' AND @sTravelPeriodFromDt IS NOT NULL AND @sTravelPeroidToDt IS NOT NULL
				BEGIN
					SELECT @sTripXMLStr =
					(SELECT @sAgentCodeIn AS wAgentCodeIn, @sTripTitle AS wTripTitle, @sTripRemark AS wRemark, @sLocationGrp AS wLocationGrp,@sTravelPeriodFromDt AS wStartDateTime, @sTravelPeroidToDt AS wEndDateTime,
						@sUpdDt AS wCreateDateTime, 'O' AS wStatus, @sUpdBy AS wUpdBy, @sUpdDt AS wUpdDt,'I' AS RecordState
					FOR XML RAW('Record'),ROOT('DataSet'));

					print(concat('before [SetProcessTrip],0001',@pErrMsg))
					INSERT INTO @sReturnRid(RowID)
					EXEC [spa].[SetProcessTrip] @sTripXMLStr,NULL,@pMainCompNo,0,'','N',@pErrCode OUTPUT,@pErrMsg OUTPUT
							print(concat('before [SetProcessTrip],0002',@pErrMsg))

					IF(ISNULL(@pErrMsg,'') <> '')
					BEGIN
						RAISERROR(@pErrMsg,11,1)
					END

					SELECT @sTripRid = RowID
					FROM @sReturnRid
				END 
			END
		END
		
		--存在eTrip,就直接綁定上 
		IF(ISNULL(@sTripRid,0) > 0) AND (SELECT COUNT(1) FROM #sDataSetDtlParam) > 0
		BEGIN
			--這裡需要update eTripDtl的信息
			SELECT @sTripDtlXMLStr =
			(SELECT ds.wTableName AS wTableName, ds.wTableRid AS wTableRid, 'A' AS wStatus, @sUpdBy AS wUpdBy, @sUpdDt AS wUpdDt, ds.RecordState AS RecordState
			FROM #sDataSetDtlParam ds
			FOR XML RAW('Record'),ROOT('DataSet'));

			print('[test].[SetTripSMSTrace] start 007');

			EXEC [spa].[SetTripDtl] @sTripDtlXMLStr,@pMainCompNo,0,@pNonceToken,'N',@pErrCode,@pErrMsg
			print('[test].[SetTripSMSTrace] start 008');
			IF(ISNULL(@pErrMsg,'') <> '')
			BEGIN
				RAISERROR(@pErrMsg,11,1)
			END
		END
			print('[test].[SetTripSMSTrace] start 009');

		INSERT INTO @sInfoTypeAll(wInfoType,wPriority)
		SELECT lu.wCode,CAST(lu.wTitle AS INT)
		FROM dbo.mLookUp lu
		WHERE lu.wType = 'TRIPSMSINFOTYPE' AND
				lu.wActive = 'Y'
		ORDER BY lu.wTitle

		SELECT @sCteCount = COUNT(1)
		FROM @sInfoTypeAll
	        
	    IF @pActionType = 'I' 
		BEGIN     
			IF (SELECT COUNT(1) FROM dbo.eTripSMSTrace WHERE wTripRid = @sTripRid) = 0
			BEGIN
				WHILE @sCteIndex <= @sCteCount
				BEGIN
					SELECT @sCurInfoType = wInfoType, @sCurPriority = wPriority
					FROM @sInfoTypeAll
					WHERE RowID = @sCteIndex

					INSERT INTO @sTempTripSMSTrace(wInfoType,wPriority,wMsg,RecordState)
					VALUES  (@sCurInfoType,@sCurPriority,dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sCurInfoType,NULL,NULL),'I')

					SET @sCteIndex = @sCteIndex + 1
				END
			END
			ELSE
			BEGIN
				SET @pErrMsg = N'Exists trip in eTripSMSTrace'
				RAISERROR(@pErrMsg,11,1)
			END
	    END
		ELSE
		BEGIN
			IF @sSMSType IN ('PlaceIn','PlaceOut','StartTrip','UpdateTrip','EndTrip')
			BEGIN
				SELECT @sCurInfoType = wInfoType, @sCurPriority = wPriority
				FROM @sInfoTypeAll
				WHERE wInfoType = @sInfoType

				SELECT @sCurPriority = ISNULL(MAX(wPriority),@sCurPriority)
				FROM dbo.eTripSMSTrace 
				WHERE wTripRid = @sTripRid AND 
						wInfoType = @sCurInfoType

				IF (SELECT COUNT(1) FROM @sTempTripSMSTrace WHERE wInfoType = @sCurInfoType) > 0 --用臨時表一次行插入需要控制好wPriority
				BEGIN
					SELECT @sCurPriority = IIF(MAX(wPriority) > @sCurPriority,MAX(wPriority),@sCurPriority)
					FROM @sTempTripSMSTrace
					WHERE wInfoType = @sCurInfoType
				END 

				IF (SELECT COUNT(1) 
					FROM dbo.eTripSMSTrace tts
					WHERE tts.wTripRid = tts.wTripRid AND
						  tts.wInfoType = 'Header' AND
						  tts.wMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,'',NULL,NULL)) = 0
				BEGIN
					INSERT INTO @sTempTripSMSTrace(wInfoType,wPriority,wMsg,RecordState)
					VALUES  (@sCurInfoType,@sCurPriority + 1,dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sCurInfoType,NULL,NULL),'I') 
				END
				ELSE
				BEGIN
					INSERT INTO @sTempTripSMSTrace(wInfoType,wPriority,wMsg,RecordState)
					VALUES  (@sCurInfoType,@sCurPriority,dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sCurInfoType,NULL,NULL),'U') 
				END
			END
		END
					print('[test].[SetTripSMSTrace] start 010');
		SELECT @sCurInfoType = wInfoType, @sCurPriority = wPriority
		FROM @sInfoTypeAll
		WHERE wInfoType = @sInfoType

		SET @sTripDtlIndex = 1 
		SELECT @sTripDtlCount = COUNT(1)
		FROM #sDataSetDtlParam

		WHILE @sTripDtlIndex <= @sTripDtlCount
		BEGIN
			SELECT @sCurTableName = wTableName,@sCurTableRid = wTableRid
			FROM #sDataSetDtlParam
			WHERE wRowNum = @sTripDtlIndex

			SET @sCurTripDtlRid = NULL
			SELECT @sCurTripDtlRid = RowID
			FROM dbo.eTripDtl
			WHERE wTripRid = @sTripRid AND
					wTableName = @sCurTableName AND
					wTableRid = @sCurTableRid AND
					wStatus = 'A'
					
			IF ISNULL(@sCurTripDtlRid,0) <> 0
			BEGIN
				IF (SELECT COUNT(1) FROM dbo.eTripSMSTrace WHERE wTripRid = @sTripRid AND wInfoType = @sCurInfoType AND wTripDtlRid = @sCurTripDtlRid) = 0  
				BEGIN
					SELECT @sCurPriority = MAX(wPriority)
					FROM dbo.eTripSMSTrace 
					WHERE wTripRid = @sTripRid AND 
							wInfoType = @sCurInfoType

					IF (SELECT COUNT(1) FROM @sTempTripSMSTrace WHERE wInfoType = @sCurInfoType) > 0 --用臨時表一次行插入需要控制好wPriority
					BEGIN
						SELECT @sCurPriority = IIF(MAX(wPriority) > @sCurPriority,MAX(wPriority),@sCurPriority)
						FROM @sTempTripSMSTrace
						WHERE wInfoType = @sCurInfoType
					END 

					INSERT INTO @sTempTripSMSTrace(wInfoType,wPriority,wMsg,RecordState)
					VALUES  (@sCurInfoType,@sCurPriority + 1,dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sCurInfoType,@sCurTableName,@sCurTableRid),'I')
				END
				ELSE
				BEGIN
					SELECT @sCurPriority =	wPriority	
					FROM dbo.eTripSMSTrace 
					WHERE wTripRid = @sTripRid AND 
						  wInfoType = @sCurInfoType AND
						  wTripDtlRid = @sCurTripDtlRid

					INSERT INTO @sTempTripSMSTrace(wInfoType,wPriority,wMsg,RecordState)
					VALUES  (@sCurInfoType,@sCurPriority,dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sCurInfoType,@sCurTableName,@sCurTableRid),'U')
				END
			END
		END
					print('[test].[SetTripSMSTrace] start 011');
		--因為是批量一次性插入數據的，wPriority是算出來的，正常情況下應該不會出現相同的wPriority的情況
		IF (SELECT COUNT(1) 
			FROM dbo.eTripSMSTrace tst 
			INNER JOIN @sTempTripSMSTrace ttst ON ttst.wInfoType = tst.wInfoType AND ttst.wPriority = tst.wPriority
			WHERE tst.wTripRid = @sTripRid AND
				  ttst.RecordState = 'I'
			) > 0
		BEGIN
					print('[test].[SetTripSMSTrace] start 013a');
			INSERT INTO dbo.eTripSMSTrace(wTripRid,wInfoType,wPriority,wIsNew,wMsg,wUpdDt,wUpdBy)
			SELECT @sTripRid,wInfoType,wPriority,'Y',wMsg,@sUpdDt,@sUpdBy
			FROM @sTempTripSMSTrace
			WHERE RecordState = 'I'
					print('[test].[SetTripSMSTrace] start 013b');
		END
		ELSE
		BEGIN
			print('[test].[SetTripSMSTrace] start 013c');
			SET @pErrMsg = N'Exists the same wPriority,please retry'
			RAISERROR(@pErrMsg,11,1)
		END
		print('[test].[SetTripSMSTrace] start 013');
		UPDATE tst
		SET wIsNew = 'Y',wMsg = ttst.wMsg,wUpdDt = @sUpdDt,wUpdBy = @sUpdBy
		FROM dbo.eTripSMSTrace tst
		INNER JOIN @sTempTripSMSTrace ttst ON ttst.wInfoType = tst.wInfoType AND ttst.wPriority = tst.wPriority
		WHERE tst.wTripRid = @sTripRid AND
			  ttst.RecordState = 'U'

		--更新部分需要全部的wIsNew = 'Y'之後再update
		UPDATE dbo.eTripSMSTrace
		SET wMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,'UpdateInfo','',NULL)
		WHERE wTripRid = @sTripRid AND wInfoType = 'UpdateInfo'
					print('[test].[SetTripSMSTrace] start 012');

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
		print(concat('[test].[SetTripSMSTrace],@sBeginTranCount=',@sBeginTranCount,',@xstate=',@xstate));
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
						PRINT('[test].[SetTripSMSTrace],00cc')
	        ROLLBACK;
			PRINT('[test].[SetTripSMSTrace] bbbb')
			-- Write Log
	  		--EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END
		PRINT(concat('[test].[SetTripSMSTrace] aaaaa,',@pErrMsg))
	        
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle
	EXEC sp_xml_removedocument @sDtlDocHandle
	
	PRINT(concat('[test].[SetTripSMSTrace] drop before ',''))
	IF object_id('tempdb..#sDataSetParam') IS NOT NULL
	begin
		PRINT(concat('[test].[SetTripSMSTrace] drop before #sDataSetParam',''))
		DROP TABLE #sDataSetParam
				PRINT(concat('[test].[SetTripSMSTrace] drop after #sDataSetParam',''))
	end

	IF object_id('tempdb..#sDataSetDtlParam') IS NOT NULL
	begin
		DROP TABLE #sDataSetDtlParam
	end




END
GO
