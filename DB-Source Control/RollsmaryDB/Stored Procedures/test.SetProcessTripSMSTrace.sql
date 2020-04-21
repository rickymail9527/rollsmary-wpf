SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [test].[SetProcessTripSMSTrace]
(
	/*
		版面:RollsMary卡的入場和離場, CRM的開始行程，更新行程，結束行程

	DECLARE @xml XML, @xmlDtl XML,@pFlowGuid UNIQUEIDENTIFIER, @pErrMsg nvarchar(200);
	SET @pFlowGuid = NEWID();
	SET @xml = CONVERT(XML,N'<DataSet><Record wAgentCodeIn="1000010181" wCompNo="0" wTripRid="99000000010031" wLocationGrp="mac01" wSMSType="UpdateTrip" wTravelPeriodFromDt="2017-08-29T10:00:00" 
	wTravelPeriodToDt="2017-08-29T00:00:00" wInfoType="BookingTripInfo" wUpdBy="1" wUpdDt="2017-08-28T10:00:00"/></DataSet>')

	SET @xmlDtl = CONVERT(XML,N'<DataSet><Record wTableName="eBooking" wTableRid="10000000006807" RecordState="I"/></DataSet>')

	EXEC [spa].[SetProcessTripSMSTrace] @xml,@xmlDtl,@pFlowGuid,-1,'U',10,'','',@pErrMsg output
	SELECT @pErrMsg
	SELECT *  FROM dbo.eTripSMSTrace WHERE wTripRid='99000000010031'

	*/
	@pXML		    XML,
	@pDtlXML        XML,
	@pFlowGuid      UNIQUEIDENTIFIER,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT, --這個用LoginInfo.wCompNo
	@pNonceToken	VARCHAR(64), 
	@sIsFlowLog		CHAR(1),--Y/N
	@sFlowKey   	NVARCHAR(MAX) OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE	@sBeginTranCount     INT = 0,
			@sDocHandle		     INT,
			@sDtlDocHandle		 INT,
			@sCteIndex           INT = 1,
			@sCteCount			 INT = 0,
			@sTripDtlIndex       INT = 1,
			@sTripDtlCount       INT = 0,
			@sThisTableName		 VARCHAR(200) = 'eTripDtl',
			@sFlowStr			 NVARCHAR(MAX), --For Write Log
			@sAgentCodeIn		 VARCHAR(14),
			@sCompNo			 INT, --這個用單的公司
			@sTripRid			 BIGINT,
			@sTripTitle			 NVARCHAR(30),
			@sTripRemark		 NVARCHAR(200),
			@sTravelPeriodFromDt DATETIME2(7),
			@sTravelPeroidToDt   DATETIME2(7),
			@sSMSType			 VARCHAR(20), --進場(PlaceIn)，離場(PlaceOut)，開始行程(StartTrip)，更新行程(UpdateTrip)，結束行程(EndTrip)   當InfoType為Header的時候需要傳
			@sInfoType			 VARCHAR(50), --'Header','DateInfo','UpdateInfo','AgentInfo','PlaceInfo','BookingTripInfo','BookingTripInfo_Stay','BookingTripInfo_Travel','BookingTripInfo_Entertainment','BookingTripInfo_Dine','BookingTripInfo_Shopping','PreTripMsg','CurTripMsg','CompInfo','Footer'    
			@sUpdBy				 BIGINT,
			@sUpdDt				 DATETIME2(7) = GETDATE(),

			@sLocationGrp 		 VARCHAR(15),
			@sCurTripDtlRid		 BIGINT,
			@sCurTableName       VARCHAR(30),
			@sCurTableRid        BIGINT,
			@sCurRecordState     CHAR(1),		
			@sCurInfoType		 VARCHAR(50),
			@sCurPriority		 INT,
			@sCurMsg			 NVARCHAR(MAX),
			@sTripXMLStr		 NVARCHAR(MAX),
			@sTripDtlXMLStr		 NVARCHAR(MAX),
			@sIsNewTripDtl       CHAR(1) = 'N'
			
    DECLARE @sReturnRid TABLE(
		RowID BIGINT
	)

	DECLARE @sInfoTypeAll TABLE(
		RowID INT IDENTITY(1,1),
		wInfoType VARCHAR(50),
		wPriority INT
	)

	DECLARE @sTempTripSMSTrace TABLE(
		wTripDtlRid BIGINT,
		wInfoType VARCHAR(50),
		wPriority INT,
		wMsg NVARCHAR(3000),
		RecordState VARCHAR(1)
	)

	DECLARE @sNewDataSetDtlParam TABLE(
		wRowNum INT,
		wTableName VARCHAR(30), 
		wTableRid BIGINT, 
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
	    wSMSType VARCHAR(20),wInfoType VARCHAR(50),wUpdBy BIGINT,wUpdDt DATETIME2(7)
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
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
			
		SELECT '#001'
		  SET @sFlowKey = CONCAT(@sFlowKey,'*T0_0*,');
		  EXEC [util].[WriteFlowLog] @pFlowGuid, @pXML, '[spa].[SetProcessTripSMSTrace]_pXML';

		  EXEC [util].[WriteFlowLog] @pFlowGuid, @pDtlXML, '[spa].[SetProcessTripSMSTrace]_pDtlXML';

		  IF @sIsFlowLog = 'Y' BEGIN
			 SET @sFlowStr = CONCAT('@sTripRid=',@sTripRid,',@sSMSType=',@sSMSType,',@sInfoType=',@sInfoType,',@sLocationGrp=',@sLocationGrp,',@sTravelPeriodFromDt=',@sTravelPeriodFromDt,',@sTravelPeroidToDt=',@sTravelPeroidToDt);
			 EXEC [util].[WriteFlowLog] @pFlowGuid, @sFlowStr, '[spa].[SetProcessTripSMSTrace]_Ready';
		  END
		SET @sFlowKey = CONCAT(@sFlowKey,'*T1_0*,')
		IF ISNULL(@sTripRid,0) <> 0
		BEGIN
			SET @sFlowKey = CONCAT(@sFlowKey,'*T1_1*,');
				--存在eTrip,就直接綁定上 
			IF (SELECT COUNT(1) FROM #sDataSetDtlParam) > 0
			BEGIN
				--PRINT('1.3')
				SET @sFlowKey = CONCAT(@sFlowKey,'*T1_3*,');
				--因為需要重新排序,所以存到了新的表
				SELECT '#002'
				INSERT INTO @sNewDataSetDtlParam(wRowNum,wTableName,wTableRid,RecordState)
				SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY wTableName),wTableName,wTableRid,RecordState
				FROM #sDataSetDtlParam

				--2017-12-21 為了解決數據重複的問題，正常的數據td.RowID是一定有的，因為刪除的wStatus = 'T'
				UPDATE ndsdp
				SET ndsdp.RecordState = IIF(td.RowID IS NOT NULL, IIF(td.wStatus ='A',IIF(tst.RowID IS NULL,'I','U'),'D'),ndsdp.RecordState)
				FROM @sNewDataSetDtlParam ndsdp
				LEFT JOIN dbo.eTripDtl td ON td.wTableName = ndsdp.wTableName AND td.wTableRid = ndsdp.wTableRid AND td.wTripRid = @sTripRid
				LEFT JOIN dbo.eTripSMSTrace tst ON tst.wTripDtlRid = td.RowID AND tst.wTripRid = @sTripRid
				--SELECT '#sDataSetDtlParam',*
				--FROM #sDataSetDtlParam

				--SELECT '@sNewDataSetDtlParam',*
				--FROM @sNewDataSetDtlParam
			END

			--PRINT('1.4')
			SELECT '#003'
			SET @sFlowKey = CONCAT(@sFlowKey,'*T1_4*,');
			INSERT INTO @sInfoTypeAll(wInfoType,wPriority)
			SELECT lu.wCode,CAST(lu.wTitle AS INT)
			FROM dbo.mLookUp lu
			WHERE lu.wType = 'TRIPSMSINFOTYPE' AND
					lu.wActive = 'Y'
			ORDER BY lu.wTitle

			SELECT @sCteCount = COUNT(1)
			FROM @sInfoTypeAll
	        
			--PRINT('1.5')
			SET @sFlowKey = CONCAT(@sFlowKey,'*T1_5*,');
			--如果還沒有eTripSMSTrace，需要先插入模板數據
			IF (SELECT COUNT(1) FROM dbo.eTripSMSTrace WHERE wTripRid = @sTripRid) = 0
			BEGIN
				--PRINT('1.6')
				SET @sFlowKey = CONCAT(@sFlowKey,'*T1_6*,');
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
				IF @sSMSType IN ('StartTrip','UpdateTrip','EndTrip') --'PlaceIn','PlaceOut'已經放後面處理
				BEGIN
					--PRINT('1.7')
					SET @sFlowKey = CONCAT(@sFlowKey,'*T1_7*,');
					SELECT @sCurInfoType = wInfoType, @sCurPriority = wPriority
					FROM @sInfoTypeAll
					WHERE wInfoType = 'Header'

					SELECT @sCurPriority = ISNULL(MAX(wPriority),@sCurPriority)
					FROM dbo.eTripSMSTrace 
					WHERE wTripRid = @sTripRid AND 
							wInfoType = @sCurInfoType

					--IF (SELECT COUNT(1) FROM @sTempTripSMSTrace WHERE wInfoType = @sCurInfoType) > 0 --用臨時表一次行插入需要控制好wPriority
					--BEGIN
					--	SELECT @sCurPriority = IIF(MAX(wPriority) > @sCurPriority,MAX(wPriority),@sCurPriority)
					--	FROM @sTempTripSMSTrace
					--	WHERE wInfoType = @sCurInfoType
					--END 
					SELECT @sCurMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sCurInfoType,NULL,NULL)

					IF @sIsFlowLog = 'Y' BEGIN
						SET @sFlowStr = CONCAT('@sCurInfoType=',@sCurInfoType,',@sCurPriority=',@sCurPriority,',@sCurMsg=',@sCurMsg)
						EXEC [util].[WriteFlowLog] @pFlowGuid,@sFlowStr,'[spa].[SetProcessTripSMSTrace]_@sTempTripSMSTrace'
					END
					IF (SELECT COUNT(1) 
						FROM dbo.eTripSMSTrace tst
						WHERE tst.wTripRid = @sTripRid AND
								tst.wInfoType = @sCurInfoType AND
								tst.wMsg = @sCurMsg) = 0
					BEGIN
						--PRINT(N'需要插入')
						--PRINT(@sAgentCodeIn)
						--PRINT(@sTripRid)
						--PRINT(@sSMSType)
						--PRINT(@sCurInfoType)
						SET @sFlowKey = CONCAT(@sFlowKey,'*T1_7A*,');
						INSERT INTO @sTempTripSMSTrace(wTripDtlRid,wInfoType,wPriority,wMsg,RecordState)
						VALUES  (NULL,@sCurInfoType,@sCurPriority + 1,@sCurMsg,'I') 
					END
					ELSE
					BEGIN
						SET @sFlowKey = CONCAT(@sFlowKey,'*T1_7B*,');
						SELECT TOP 1 @sCurPriority = tst.wPriority
						FROM dbo.eTripSMSTrace tst
						WHERE tst.wTripRid = @sTripRid AND
								tst.wInfoType = @sCurInfoType AND
								tst.wMsg = @sCurMsg

						INSERT INTO @sTempTripSMSTrace(wTripDtlRid,wInfoType,wPriority,wMsg,RecordState)
						VALUES  (NULL,@sCurInfoType,@sCurPriority,@sCurMsg,'U') 
					END
				END
			END
			
			
			SELECT '#004'
			IF(@sInfoType IN ('PlaceInfo','BookingTripInfo_Stay','BookingTripInfo_Travel','BookingTripInfo_Entertainment','BookingTripInfo_Dine','BookingTripInfo_Shopping','CurTripMsg','CompInfo'))
			BEGIN
				SELECT @sCurInfoType = wInfoType, @sCurPriority = wPriority
				FROM @sInfoTypeAll
				WHERE wInfoType = @sInfoType

				SET @sTripDtlIndex = 1 
				SELECT @sTripDtlCount = COUNT(1)
				FROM @sNewDataSetDtlParam
				--PRINT('1.8')
				SET @sFlowKey = CONCAT(@sFlowKey,'*T1_8*,');
				WHILE @sTripDtlIndex <= @sTripDtlCount
				BEGIN
					SELECT @sCurTableName = wTableName,@sCurTableRid = wTableRid,@sCurRecordState = RecordState
					FROM @sNewDataSetDtlParam
					WHERE wRowNum = @sTripDtlIndex



					SET @sCurTripDtlRid = NULL
					SELECT @sCurTripDtlRid = RowID
					FROM dbo.eTripDtl
					WHERE wTripRid = @sTripRid AND
							wTableName = @sCurTableName AND
							wTableRid = @sCurTableRid

					IF @sIsFlowLog = 'Y' BEGIN
						SET @sFlowStr = CONCAT('@sCurTripDtlRid=',@sCurTripDtlRid,',@sTripRid=',@sTripRid,',@sCurTableName=',@sCurTableName,',@sCurTableRid=',@sCurTableRid, ',@sCurInfoType=',@sCurInfoType,',@sCurPriority=',@sCurPriority,',@sCurMsg=',@sCurMsg,',@sTripDtlIndex=',@sTripDtlIndex)
						EXEC [util].[WriteFlowLog] @pFlowGuid,@sFlowStr,'[spa].[SetProcessTripSMSTrace]_@sTempTripSMSTrace2'
					END
					--PRINT('king')
					--PRINT(@sCurTableRid)
					--PRINT(@sCurTableName)
					--PRINT(@sInfoType)
					IF ISNULL(@sCurTripDtlRid,0) <> 0
					BEGIN
						--PRINT('1.9')
						--PRINT(CONCAT('@sCurRecordState:',@sCurRecordState))
						--PRINT('@sCurTripDtlRid')
						--PRINT(@sCurTripDtlRid)
						SET @sFlowKey = CONCAT(@sFlowKey,'*T1_9*,');
						IF (@sCurRecordState = 'I')  
						BEGIN
							--PRINT('2.0')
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

							INSERT INTO @sTempTripSMSTrace(wTripDtlRid,wInfoType,wPriority,wMsg,RecordState)
							VALUES  (@sCurTripDtlRid,@sCurInfoType,@sCurPriority + 1,dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sCurInfoType,@sCurTableName,@sCurTableRid),'I')

							--PRINT(CONCAT('@sAgentCodeIn:',@sAgentCodeIn,',','@sTripRid:',@sTripRid,',','@sSMSType:',@sSMSType,',','@sCurInfoType:',@sCurInfoType,',','@sCurTableName:',@sCurTableName,',','@sCurTableRid:',@sCurTableRid))
							--PRINT(CONCAT('@sSMSMsg:',dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sCurInfoType,@sCurTableName,@sCurTableRid)))
						END
						ELSE IF(@sCurRecordState = 'U')
						BEGIN
							--PRINT('2.1')
							SET @sFlowKey = CONCAT(@sFlowKey,'*T2_1*,');
							SELECT @sCurPriority =	wPriority	
							FROM dbo.eTripSMSTrace 
							WHERE wTripRid = @sTripRid AND 
								  wInfoType = @sCurInfoType AND
								  wTripDtlRid = @sCurTripDtlRid

							INSERT INTO @sTempTripSMSTrace(wTripDtlRid,wInfoType,wPriority,wMsg,RecordState)
							VALUES  (@sCurTripDtlRid,@sCurInfoType,@sCurPriority,dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sCurInfoType,@sCurTableName,@sCurTableRid),'U')

							--PRINT(CONCAT('@sCurTripDtlRid:',@sCurTripDtlRid,',','@sCurPriority:',@sCurPriority,',','@sAgentCodeIn:',@sAgentCodeIn,',','@sTripRid:',@sTripRid,',','@sSMSType:',@sSMSType,',','@sCurInfoType:',@sCurInfoType,',','@sCurTableName:',@sCurTableName,',','@sCurTableRid:',@sCurTableRid))
						END
						ELSE IF(@sCurRecordState = 'D')
						BEGIN
							--PRINT('2.2')
							SET @sFlowKey = CONCAT(@sFlowKey,'*T2_2*,');
							SELECT @sCurPriority =	wPriority	
							FROM dbo.eTripSMSTrace 
							WHERE wTripRid = @sTripRid AND 
								  wInfoType = @sCurInfoType AND
								  wTripDtlRid = @sCurTripDtlRid

							INSERT INTO @sTempTripSMSTrace(wTripDtlRid,wInfoType,wPriority,wMsg,RecordState)
							VALUES  (@sCurTripDtlRid,@sCurInfoType,@sCurPriority,'','D')
						END
					END
					SET @sTripDtlIndex = @sTripDtlIndex + 1
				END
			END
			ELSE
			IF @sInfoType IN ('DateInfo')
			BEGIN
				--PRINT('2.3')
				SET @sFlowKey = CONCAT(@sFlowKey,'*T2_3*,');
				SET @sCurInfoType = @sInfoType

				SELECT @sCurPriority =	wPriority
				FROM dbo.eTripSMSTrace 
				WHERE wTripRid = @sTripRid AND 
					  wInfoType = @sCurInfoType

				IF ISNULL(@sCurPriority,0) <> 0
				BEGIN
					INSERT INTO @sTempTripSMSTrace(wTripDtlRid,wInfoType,wPriority,wMsg,RecordState)
					VALUES  (NULL,@sCurInfoType,@sCurPriority,dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sCurInfoType,NULL,NULL),'U')	
				END
			END

			
			SELECT '#006'
			--SELECT * FROM @sTempTripSMSTrace
			--因為是批量一次性插入數據的，wPriority是算出來的，正常情況下應該不會出現相同的wPriority的情況
			IF (SELECT COUNT(1) 
				FROM dbo.eTripSMSTrace tst 
				INNER JOIN @sTempTripSMSTrace ttst ON ttst.wInfoType = tst.wInfoType AND ttst.wPriority = tst.wPriority
				WHERE tst.wTripRid = @sTripRid AND
						ttst.RecordState = 'I'
				) = 0
			BEGIN
				--PRINT('2.4')
				SET @sFlowKey = CONCAT(@sFlowKey,'*T2_4*,');
				SELECT @sFlowStr = 
					(SELECT @sTripRid AS sTripRid,wTripDtlRid,wInfoType,wPriority,'Y' AS wIsNew,wMsg,@sUpdDt AS wUpdDt,@sUpdBy AS wUpdBy
				FROM @sTempTripSMSTrace
				WHERE RecordState = 'I' 
				FOR XML RAW('Record'),ROOT('DataSet'));

				IF @sIsFlowLog = 'Y' BEGIN
					EXEC [util].[WriteFlowLog] @pFlowGuid,@sFlowStr,'[spa].[SetProcessTripSMSTrace]_Ready_INSERT INTO dbo.eTripSMSTrace'
				END

				INSERT INTO dbo.eTripSMSTrace(wTripRid,wTripDtlRid,wInfoType,wPriority,wIsNew,wMsg,wUpdDt,wUpdBy)
				SELECT @sTripRid,wTripDtlRid,wInfoType,wPriority,'Y',wMsg,@sUpdDt,@sUpdBy
				FROM @sTempTripSMSTrace
				WHERE RecordState = 'I'
			END
			ELSE
			BEGIN
				--PRINT('2.5')
				SET @sFlowKey = CONCAT(@sFlowKey,'*T2_5*,');
				SET @pErrMsg = N'Exists the same wPriority,please retry'
				RAISERROR(@pErrMsg,11,1)
			END
			SELECT '#007'

			SELECT LEN(ttst.wMsg)
			FROM dbo.eTripSMSTrace tst
			INNER JOIN @sTempTripSMSTrace ttst ON ttst.wInfoType = tst.wInfoType AND ttst.wPriority = tst.wPriority
			WHERE tst.wTripRid = @sTripRid AND
				  ttst.RecordState = 'U'

			UPDATE tst
			SET wIsNew = 'Y',wMsg = ttst.wMsg,wUpdDt = @sUpdDt,wUpdBy = @sUpdBy
			FROM dbo.eTripSMSTrace tst
			INNER JOIN @sTempTripSMSTrace ttst ON ttst.wInfoType = tst.wInfoType AND ttst.wPriority = tst.wPriority
			WHERE tst.wTripRid = @sTripRid AND
				  ttst.RecordState = 'U'

			SELECT '#007.1'
			DELETE tst
			FROM dbo.eTripSMSTrace tst
			INNER JOIN @sTempTripSMSTrace ttst ON ttst.wInfoType = tst.wInfoType AND ttst.wPriority = tst.wPriority
			WHERE tst.wTripRid = @sTripRid AND
				  ttst.RecordState = 'D'

				  SELECT '#008'
			IF @sInfoType IN ('PlaceInfo','BookingTripInfo_Stay','BookingTripInfo_Travel','BookingTripInfo_Entertainment','BookingTripInfo_Dine','BookingTripInfo_Shopping','CurTripMsg','CompInfo') 
			BEGIN
				IF (SELECT COUNT(1) FROM dbo.eTripSMSTrace WHERE wTripRid = @sTripRid AND wInfoType = @sInfoType AND ISNULL(wTripDtlRid,0) <> 0) > 0
				BEGIN
					--PRINT('3.0')
					--預約行程的 [住]、[行]、[樂]、[食] 有更新的話需要 更新 預約行程的*號 
					IF @sInfoType IN ('BookingTripInfo_Stay','BookingTripInfo_Travel','BookingTripInfo_Entertainment','BookingTripInfo_Dine','BookingTripInfo_Shopping')
					BEGIN
						--PRINT('3.1')
						UPDATE tst
						SET tst.wIsNew = 'Y',tst.wUpdBy = @sUpdBy,tst.wUpdDt = @sUpdDt,wMsg = N'<預約行程>[*]'
						FROM dbo.eTripSMSTrace tst
						WHERE tst.wTripRid = @sTripRid AND
							  tst.wInfoType = 'BookingTripInfo'
					END
					ELSE
					BEGIN
						--PRINT('3.2')
						UPDATE tst
						SET tst.wIsNew = 'Y',tst.wUpdBy = @sUpdBy,tst.wUpdDt = @sUpdDt,wMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sInfoType,NULL,NULL)
						FROM dbo.eTripSMSTrace tst
						WHERE tst.wTripRid = @sTripRid AND
							  tst.wInfoType = @sInfoType AND
							  ISNULL(tst.wTripDtlRid,0) = 0
					END

					IF @sInfoType = 'PlaceInfo'
					BEGIN
						--PRINT('3.3')
						--refresh PlaceInfoEnd
						UPDATE dbo.eTripSMSTrace
						SET wMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,'PlaceInfoEnd','',NULL),wUpdBy = @sUpdBy,wUpdDt = @sUpdDt
						WHERE wTripRid = @sTripRid AND wInfoType = 'PlaceInfoEnd'

						--如果有已經離場的,eSMSTrace的Header裡面又沒有的話，就需要加上，沒離場的話，Header要去掉
						SELECT @sCurMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,'PlaceOut','Header',NULL,NULL)

						IF EXISTS(SELECT 1 
								  FROM dbo.eTripDtl td 
								  INNER JOIN dbo.eCustWinLossTran cwt ON cwt.RowID = td.wTableRid
								  WHERE td.wTripRid = @sTripRid AND 
								        td.wStatus = 'A' AND
										td.wTableName = 'eCustWinLossTran' AND
										cwt.wStatus = 'C')
						BEGIN
							--PRINT('3.4')
							--插入離場
							IF NOT EXISTS(SELECT 1
									  FROM dbo.eTripSMSTrace tst
									  WHERE tst.wTripRid = @sTripRid AND
											tst.wInfoType = 'Header' AND
											tst.wMsg = @sCurMsg)
							BEGIN
								SELECT @sCurPriority =	wPriority	
								FROM dbo.eTripSMSTrace 
								WHERE wTripRid = @sTripRid AND 
									  wInfoType = 'Header'

								INSERT INTO dbo.eTripSMSTrace(wTripRid,wTripDtlRid,wInfoType,wPriority,wIsNew,wMsg,wUpdDt,wUpdBy)
								SELECT @sTripRid,NULL,'Header',@sCurPriority + 1,'Y',@sCurMsg,@sUpdDt,@sUpdBy
							END
						END
						ELSE
						BEGIN
							--刪除離場
							IF EXISTS(SELECT 1
									  FROM dbo.eTripSMSTrace tst
									  WHERE tst.wTripRid = @sTripRid AND
											tst.wInfoType = 'Header' AND
											tst.wMsg = @sCurMsg)
							BEGIN
								--PRINT('3.5')
								SELECT @sCurPriority =	wPriority	
								FROM dbo.eTripSMSTrace 
								WHERE wTripRid = @sTripRid AND 
									  wInfoType = 'Header'

								DELETE tst
								FROM dbo.eTripSMSTrace tst
								WHERE tst.wTripRid = @sTripRid AND
									  tst.wInfoType = 'Header' AND
									  tst.wMsg = @sCurMsg
							END

							--插入進場
							SET @sCurMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,'PlaceIn','Header',NULL,NULL)
							IF NOT EXISTS(SELECT 1
									  FROM dbo.eTripSMSTrace tst
									  WHERE tst.wTripRid = @sTripRid AND
											tst.wInfoType = 'Header' AND
											tst.wMsg = @sCurMsg)
							BEGIN
								--PRINT('3.6')
								SELECT @sCurPriority =	wPriority	
								FROM dbo.eTripSMSTrace 
								WHERE wTripRid = @sTripRid AND 
									  wInfoType = 'Header'

								INSERT INTO dbo.eTripSMSTrace(wTripRid,wTripDtlRid,wInfoType,wPriority,wIsNew,wMsg,wUpdDt,wUpdBy)
								SELECT @sTripRid,NULL,'Header',@sCurPriority + 1,'Y',@sCurMsg,@sUpdDt,@sUpdBy
							END
						END
					END
				END
				ELSE
				BEGIN
					IF @sInfoType IN ('BookingTripInfo_Stay','BookingTripInfo_Travel','BookingTripInfo_Entertainment','BookingTripInfo_Dine','BookingTripInfo_Shopping')
					BEGIN
						--PRINT('3.7')
						UPDATE tst
						SET tst.wIsNew = 'Y',tst.wUpdBy = @sUpdBy,tst.wUpdDt = @sUpdDt,wMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,'BookingTripInfo','',NULL)
						FROM dbo.eTripSMSTrace tst
						WHERE tst.wTripRid = @sTripRid AND
							  tst.wInfoType = 'BookingTripInfo'
					END
					ELSE
					BEGIN
						--PRINT('3.8')
						--沒記錄的時候需要變回初始狀態
						UPDATE tst
						SET tst.wIsNew = 'N',tst.wUpdBy = @sUpdBy,tst.wUpdDt = @sUpdDt,wMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sInfoType,NULL,NULL)
						FROM dbo.eTripSMSTrace tst
						WHERE tst.wTripRid = @sTripRid AND
							  tst.wInfoType = @sInfoType AND
							  ISNULL(tst.wTripDtlRid,0) = 0
					END

					IF @sInfoType = 'PlaceInfo'
					BEGIN
						--PRINT('3.9')
						UPDATE dbo.eTripSMSTrace
						SET wMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,'PlaceInfoEnd','',NULL),wUpdBy = @sUpdBy,wUpdDt = @sUpdDt
						WHERE wTripRid = @sTripRid AND wInfoType = 'PlaceInfoEnd'

						IF NOT EXISTS(SELECT 1 
								  FROM dbo.eTripDtl td 
								  INNER JOIN dbo.eCustWinLossTran cwt ON cwt.RowID = td.wTableRid
								  WHERE td.wTripRid = @sTripRid AND 
								        td.wStatus = 'A' AND
										td.wTableName = 'eCustWinLossTran')
						BEGIN
							--沒有入場和離場，Header要刪除
							--PRINT('4.0')
							DELETE tst
							FROM dbo.eTripSMSTrace tst
							WHERE tst.wTripRid = @sTripRid AND
									tst.wInfoType = 'Header' AND
									tst.wMsg IN (dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,'PlaceIn','Header',NULL,NULL),dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,'PlaceOut','Header',NULL,NULL))
						END
					END
				END	  
			END 
			SELECT '#009'
			--更新部分需要全部的wIsNew = 'Y'之後再update,並且只有改了以下幾種信息才需要update
			IF @sInfoType IN ('DateInfo','PlaceInfo','BookingTripInfo_Stay','BookingTripInfo_Travel','BookingTripInfo_Entertainment','BookingTripInfo_Dine','BookingTripInfo_Shopping','CurTripMsg','CompInfo')
			BEGIN
				--PRINT('4.1')
				SET @sFlowKey = CONCAT(@sFlowKey,'*T4_1*,');
			    UPDATE dbo.eTripSMSTrace
				SET wMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,'UpdateInfo','',NULL),wUpdBy = @sUpdBy,wUpdDt = @sUpdDt
				WHERE wTripRid = @sTripRid AND wInfoType = 'UpdateInfo'
			END
			
		END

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
	    IF @sBeginTranCount = 0  BEGIN
			-- transaction created within this sp
			IF (@xstate = 1 OR @xstate = -1)
			BEGIN
				ROLLBACK;
			END
			-- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
			SET @sFlowKey = CONCAT(@sFlowKey,'*T4_2*,');
		END
		ELSE
		BEGIN
			RAISERROR(@pErrMsg, 16,1 );
		END
	        
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle
	EXEC sp_xml_removedocument @sDtlDocHandle
END

GO
