SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTripSMSTrace]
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
			@sCurRecordState     CHAR(1),		
			@sCurInfoType		 VARCHAR(20),
			@sCurPriority		 INT,
			@sCurMsg		 NVARCHAR(MAX),
			@sTripXMLStr		 NVARCHAR(MAX),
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
		wTripDtlRid BIGINT,
		wInfoType VARCHAR(20),
		wPriority INT,
		wMsg NVARCHAR(500),
		RecordState VARCHAR(1)
	)

	DECLARE @sOrgRollTranComp TABLE(
		wCompNo INT
	)

	DECLARE @sNewRollTranComp TABLE(
		wCompNo INT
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
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		--IF @pActionType = 'I'
		--BEGIN
			IF (ISNULL(@sTripRid,0) = 0)
			BEGIN
				--還沒綁定trip,先加trip

				IF (ISNULL(@sLocationGrp,'') = '' AND ISNULL(@sCompNo,0) <> 0)
				BEGIN
					SELECT @sLocationGrp = wLocationGrp
					FROM dbo.mCompany 
					WHERE wCompNo = @sCompNo AND
						  wStatus = 'A'
				END
				--PRINT('ddddddd')
				--PRINT(@sUpdDt)
				SELECT TOP 1 @sTripRid = t.RowID 
				FROM dbo.eTrip t 
				--INNER JOIN dbo.fnGetMDAgentLst() ma ON t.wAgentCodeIn = ma.wAgentCodeIn  -- OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉 2018-01-29				
				WHERE t.wAgentCodeIn = @sAgentCodeIn AND 
					  t.wLocationGrp = @sLocationGrp AND 
					  t.wStartDateTime <= @sUpdDt AND 
					  t.wEndDateTime >= @sUpdDt AND 
					  t.wStatus IN ('O','A')
				ORDER BY t.wUpdDt DESC
				--PRINT(@sAgentCodeIn)
				--PRINT(@sLocationGrp)
				--PRINT('cccccccc')
				--PRINT(@sTripRid)
				IF ISNULL(@sTripRid,0) = 0 AND ISNULL(@sTripTitle,'') <> '' AND ISNULL(@sTripRemark,'') <> '' AND @sTravelPeriodFromDt IS NOT NULL AND @sTravelPeroidToDt IS NOT NULL
				BEGIN
					SELECT @sTripXMLStr =
					(SELECT @sAgentCodeIn AS wAgentCodeIn, @sTripTitle AS wTripTitle, @sTripRemark AS wRemark, @sLocationGrp AS wLocationGrp,@sTravelPeriodFromDt AS wStartDateTime, @sTravelPeroidToDt AS wEndDateTime,
						@sUpdDt AS wCreateDateTime, 'WALKIN' AS wType, 'ROLLING' AS wTripType, 'O' AS wStatus, @sUpdBy AS wUpdBy, @sUpdDt AS wUpdDt,'I' AS RecordState
					FOR XML RAW('Record'),ROOT('DataSet'));

					INSERT INTO @sReturnRid(RowID)
					EXEC [spa].[SetProcessTrip] @sTripXMLStr,NULL,@pMainCompNo,0,'','N',@pErrCode OUTPUT,@pErrMsg OUTPUT

					IF(ISNULL(@pErrMsg,'') <> '')
					BEGIN
						RAISERROR(@pErrMsg,11,1)
					END

					SELECT @sTripRid = RowID
					FROM @sReturnRid
				END 
			END
		--END

		IF ISNULL(@sTripRid,0) <> 0
		BEGIN
				--存在eTrip,就直接綁定上 
			IF (SELECT COUNT(1) FROM #sDataSetDtlParam) > 0
			BEGIN
				--這裡需要update eTripDtl的信息
				IF (SELECT COUNT(1) FROM #sDataSetDtlParam WHERE wTableName = 'eRollTran') > 0 AND @sInfoType = 'PlaceInfo'
				BEGIN
					INSERT INTO @sNewRollTranComp(wCompNo)
					SELECT DISTINCT rt.wCompNo
					FROM #sDataSetDtlParam dsdp
					INNER JOIN dbo.eRollTran rt ON rt.RowID = dsdp.wTableRid
					WHERE dsdp.wTableName = 'eRollTran' AND
						  dsdp.RecordState IN ('I','U')

					INSERT INTO @sOrgRollTranComp(wCompNo)
					SELECT wTableRid
					FROM dbo.eTripDtl
					WHERE wTripRid = @sTripRid AND
						  wTableName = 'eRollTranComp'

					INSERT INTO #sDataSetDtlParam(wTableName,wTableRid,RecordState)
					SELECT 'eRollTranComp',IIF(nrtc.wCompNo IS NULL,ortc.wCompNo,nrtc.wCompNo),IIF(nrtc.wCompNo IS NULL,'D',IIF(ortc.wCompNo IS NULL,'I','U'))
					FROM @sNewRollTranComp nrtc
					FULL JOIN @sOrgRollTranComp ortc ON ortc.wCompNo = nrtc.wCompNo --eRollTranComp存放的是所有eRollTran的場館，存放的是wCompNo
					--SELECT * FROM #sDataSetDtlParam
				END

				SELECT @sTripDtlXMLStr =
				(SELECT td.RowID AS RowID, @sTripRid AS wTripRid,ds.wTableName AS wTableName, ds.wTableRid AS wTableRid, 'A' AS wStatus, @sUpdBy AS wUpdBy, @sUpdDt AS wUpdDt, ds.RecordState AS RecordState
				FROM #sDataSetDtlParam ds
				LEFT JOIN dbo.eTripDtl td ON td.wTableName = ds.wTableName AND td.wTableRid = ds.wTableRid
				FOR XML RAW('Record'),ROOT('DataSet'));

				SELECT @sTripDtlXMLStr AS xmlstr
				--PRINT('ggggggg')
				EXEC [spa].[SetTripDtl] @sTripDtlXMLStr,@pMainCompNo,0,@pNonceToken,'N',@pErrCode,@pErrMsg
				IF(ISNULL(@pErrMsg,'') <> '')
				BEGIN
					RAISERROR(@pErrMsg,11,1)
				END

				--eTripSMSTrace裡面只需要保存所有轉碼卡對應的場館
				IF(SELECT COUNT(1) FROM #sDataSetDtlParam WHERE wTableName = 'eRollTran') > 0 AND @sInfoType = 'PlaceInfo'
				BEGIN
					DELETE FROM #sDataSetDtlParam
					WHERE wTableName = 'eRollTran'
				END
				--SELECT * FROM #sDataSetDtlParam
				--PRINT('hhhhhhhh')
				--PRINT(@pErrMsg)

				--因為需要重新排序,所以存到了新的表
				INSERT INTO @sNewDataSetDtlParam(wRowNum,wTableName,wTableRid,RecordState)
				SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY wTableName),wTableName,wTableRid,RecordState
				FROM #sDataSetDtlParam
			END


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
						INSERT INTO @sTempTripSMSTrace(wTripDtlRid,wInfoType,wPriority,wMsg,RecordState)
						VALUES  (NULL,@sCurInfoType,@sCurPriority + 1,@sCurMsg,'I') 
					END
					ELSE
					BEGIN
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
			
			IF(@sInfoType IN ('PlaceInfo','BookingTripInfo','CurTripMsg'))
			BEGIN
				SELECT @sCurInfoType = wInfoType, @sCurPriority = wPriority
				FROM @sInfoTypeAll
				WHERE wInfoType = @sInfoType

				SET @sTripDtlIndex = 1 
				SELECT @sTripDtlCount = COUNT(1)
				FROM @sNewDataSetDtlParam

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

					--PRINT('king')
					--PRINT(@sCurTableRid)
					--PRINT(@sCurTableName)
					--PRINT(@sInfoType)
					IF ISNULL(@sCurTripDtlRid,0) <> 0
					BEGIN
						--PRINT('@sCurTripDtlRid')
						--PRINT(@sCurTripDtlRid)
						IF (@sCurRecordState = 'I')  
						BEGIN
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
						END
						ELSE IF(@sCurRecordState = 'U')
						BEGIN
							SELECT @sCurPriority =	wPriority	
							FROM dbo.eTripSMSTrace 
							WHERE wTripRid = @sTripRid AND 
								  wInfoType = @sCurInfoType AND
								  wTripDtlRid = @sCurTripDtlRid

							INSERT INTO @sTempTripSMSTrace(wTripDtlRid,wInfoType,wPriority,wMsg,RecordState)
							VALUES  (@sCurTripDtlRid,@sCurInfoType,@sCurPriority,dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,@sCurInfoType,@sCurTableName,@sCurTableRid),'U')
						END
						ELSE IF(@sCurRecordState = 'D')
						BEGIN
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
			IF @sInfoType = 'DateInfo'
			BEGIN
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

			--SELECT * FROM @sTempTripSMSTrace
			--因為是批量一次性插入數據的，wPriority是算出來的，正常情況下應該不會出現相同的wPriority的情況
			IF (SELECT COUNT(1) 
				FROM dbo.eTripSMSTrace tst 
				INNER JOIN @sTempTripSMSTrace ttst ON ttst.wInfoType = tst.wInfoType AND ttst.wPriority = tst.wPriority
				WHERE tst.wTripRid = @sTripRid AND
						ttst.RecordState = 'I'
				) = 0
			BEGIN
				INSERT INTO dbo.eTripSMSTrace(wTripRid,wTripDtlRid,wInfoType,wPriority,wIsNew,wMsg,wUpdDt,wUpdBy)
				SELECT @sTripRid,wTripDtlRid,wInfoType,wPriority,'Y',wMsg,@sUpdDt,@sUpdBy
				FROM @sTempTripSMSTrace
				WHERE RecordState = 'I'
			END
			ELSE
			BEGIN
				SET @pErrMsg = N'Exists the same wPriority,please retry'
				RAISERROR(@pErrMsg,11,1)
			END

			UPDATE tst
			SET wIsNew = 'Y',wMsg = ttst.wMsg,wUpdDt = @sUpdDt,wUpdBy = @sUpdBy
			FROM dbo.eTripSMSTrace tst
			INNER JOIN @sTempTripSMSTrace ttst ON ttst.wInfoType = tst.wInfoType AND ttst.wPriority = tst.wPriority
			WHERE tst.wTripRid = @sTripRid AND
				  ttst.RecordState = 'U'

			DELETE tst
			FROM dbo.eTripSMSTrace tst
			INNER JOIN @sTempTripSMSTrace ttst ON ttst.wInfoType = tst.wInfoType AND ttst.wPriority = tst.wPriority
			WHERE tst.wTripRid = @sTripRid AND
				  ttst.RecordState = 'D'

			--更新部分需要全部的wIsNew = 'Y'之後再update,並且只有改了以下幾種信息才需要update
			IF @sInfoType IN ('DateInfo','PlaceInfo','BookingTripInfo','CurTripMsg','CompInfo')
			BEGIN
			    UPDATE dbo.eTripSMSTrace
				SET wMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,'UpdateInfo','',NULL),wUpdBy = @sUpdBy,wUpdDt = @sUpdDt
				WHERE wTripRid = @sTripRid AND wInfoType = 'UpdateInfo'
			END

			IF @sInfoType IN ('PlaceInfo','BookingTripInfo','CurTripMsg') AND (SELECT COUNT(1) FROM dbo.eTripSMSTrace WHERE wTripRid = @sTripRid AND wInfoType = @sInfoType AND ISNULL(wTripDtlRid,0) <> 0) > 0
			BEGIN
				UPDATE tst
				SET tst.wIsNew = 'Y',tst.wUpdBy = @sUpdBy,tst.wUpdDt = @sUpdDt,wMsg = CASE wInfoType WHEN 'PlaceInfo' THEN N'<場面資訊>[*]'
														   WHEN 'BookingTripInfo' THEN N'<預約行程>[*]'
														   WHEN 'CurTripMsg' THEN N'<行程簡報>[*]' 
														   ELSE '' END
				FROM dbo.eTripSMSTrace tst
				WHERE tst.wTripRid = @sTripRid AND
					  tst.wInfoType = @sInfoType AND
					  ISNULL(tst.wTripDtlRid,0) = 0

				IF @sInfoType = 'PlaceInfo'
				BEGIN
					UPDATE dbo.eTripSMSTrace
					SET wMsg = dbo.fnGetTripSMSMsg(@sAgentCodeIn,@sTripRid,@sSMSType,'PlaceInfoEnd','',NULL),wUpdBy = @sUpdBy,wUpdDt = @sUpdDt
					WHERE wTripRid = @sTripRid AND wInfoType = 'PlaceInfoEnd'
				END	  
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
	    IF @sBeginTranCount = 0 BEGIN
			IF (@xstate = 1 OR @xstate = -1) 
			BEGIN
				-- transaction created within this sp
				ROLLBACK;
			END
			-- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END
		ELSE
		BEGIN
			RAISERROR(@pErrMsg,16, 1);
		END
	        
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle
	EXEC sp_xml_removedocument @sDtlDocHandle
END

GO
