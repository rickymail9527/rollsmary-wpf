SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessTrip]
(
/*
	Remark:用于CRM預計, RollsMary入場等Cal

	DECLARE @xml XML,  @xmlDtl XML,@pErrMsg nvarchar(200);
	SET @xml = CONVERT(XML,N'<DataSet><Record RowID="10000000010147" wAgentCodeIn="1000010233" wTripTitle="Demo1" wRemark="Remark" wLocationGrp="mac01" wStartDateTime="2017-09-09 00:00:00.0000000" wEndDateTime="2017-09-13 00:00:02.0000000" wCreateDateTime="2017-9-28 9:00" 
								wType = "BOOKING" wTripType ="GAMING" wStatus="A" wUpdBy="1" wUpdDt="2017-8-28 10:00" RecordState="U"/></DataSet>')
	EXEC [spa].[SetProcessTrip] @xml, '10',0,'','N','',@pErrMsg output
	SELECT @pErrMsg wMsg;
*/
      @pXML XML ,  --eTrip:wAgentCodeIn,wTripTitle,wLocationGrp,wType,wTripType,wStartDateTime,wEndDateTime,wCreateDateTime,wCreateBy
	     /*
		 wType: BOOKING / WALKIN
		 wTripType: TRAVEL / GAMING
		 */
	  --@pXMLDtl XML, --這個參數不用再傳:  wTableName,wTableRid   
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON ;

	DECLARE  
		@sRtnXML		     XML,
		@sRtnDocHandle	     INT,
		@sBeginTranCount     INT,
		@sDocHandle	         INT,
		@sRecCount	         INT,
		@sRuningIndex        INT = 0,
		@sRowID              BIGINT,
		@sThisTableName      VARCHAR(200) = 'eTrip',   
		@sCheckTripCnt       INT,
		@sXMLStr		     NVARCHAR(MAX),
		@sTripXMLStr         NVARCHAR(MAX),
		@sTripDtlXMLStr      NVARCHAR(MAX),
		@sTripStartDateTime  DATETIME2(7),
		@sTripEndDateTime    DATETIME2(7),
		@sIsChangeDateTime   CHAR(1) = 'Y',
		@sFlowGuid          UNIQUEIDENTIFIER = NEWID(),
		@sFlowStr			 NVARCHAR(MAX), --For Write Log, and xml will add wFlowLog_XXXX Field , Only For WriteFlowLog
		@sDtlRecCount		 INT,--eTripDtl需要Mapping記錄的數量,根據這個來check是否立即更新或放到QueProces
		@sDtlRecRunQueProcess   INT = 20,--超過這個數量後就保存到QueProcess
		@sOrgStatus          CHAR(1),
		@sNewStatus          CHAR(1),
		@sOrgLocationGrp	VARCHAR(15),
		@sNewLocationGrp    VARCHAR(15);


	DECLARE @rtnRidTable AS TABLE(
			RowID  BIGINT
		);

	DECLARE @sOrgTripDtl TABLE(
		wTableName VARCHAR(30),
		wTableRid BIGINT
	)

	DECLARE @sNewTripDtl TABLE(
		wTableName VARCHAR(30),
		wTableRid BIGINT
	)

	DECLARE @sUpdateTripDtl TABLE(
		wTripRid BIGINT,
		wParamTripRid  BIGINT, --用於傳入SetProcessTripActionFlow的wTripRid,因為如果停用Trip時,要傳null的wTripRid進去
		wTableName VARCHAR(30),
		wTableRid BIGINT,
		wAgentActivitiesRid BIGINT,
		RecordState CHAR(1),
		TripDtlRecordState CHAR(1)
	)

		SET @sBeginTranCount = @@trancount
		SELECT @pErrCode = 0, @pErrMsg = '';

		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

		SELECT
				wRowNum = ROW_NUMBER() OVER(ORDER BY wStartDateTime), 
				*
			INTO
				#sDataSet_SetTrip
			FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
			WITH (RowID BIGINT, wAgentCodeIn VARCHAR(14), wTripTitle NVARCHAR(30), wLocationGrp VARCHAR(15), wStartDateTime DATETIME2(7), wEndDateTime DATETIME2(7), wRemark NVARCHAR(200), wType VARCHAR(10), wTripType VARCHAR(10), wStatus CHAR(1), wCreateDateTime DATETIME2(7), wCreateBy BIGINT, wUpdBy BIGINT, wUpdDt DATETIME2(7), RecordState VARCHAR(1));    

		
		--EXEC sp_xml_removedocument @sDocHandle  

		--EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXMLDtl

		--SELECT
		--		wRowNum = ROW_NUMBER() OVER(ORDER BY wUpdDt), 
		--		*
		--	INTO
		--		#sDataSet_SetTripDtl
		--	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		--	WITH (RowID BIGINT,wTripRid BIGINT, wTableName VARCHAR(30), wTableRid BIGINT,  wStatus CHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2(7), RecordState VARCHAR(1)); 
			
		 
		--check是否有衝突   
		/*
		TRIP 是可以同一個AGENT 同一時間的 @2017-10-31
		但系統會自動判決一個就可以了
		因為USER 可以自己調整~

		SELECT @sCheckTripCnt = COUNT(*)  
			FROM [dbo].[eTrip] AS t INNER JOIN
				  #sDataSet_SetTrip AS ds ON (ds.RecordState = 'I' OR t.RowID <> ISNULL(ds.RowID,-1)) AND t.wAgentCodeIn = ds.wAgentCodeIn  AND t.wLocationGrp = ds.wLocationGrp
				  WHERE	 t.wStatus <> 'T' AND ((t.wStartDateTime <= ds.wStartDateTime  AND t.wEndDateTime >= ds.wStartDateTime) OR
			 (t.wStartDateTime <= ds.wEndDateTime  AND t.wEndDateTime >= ds.wEndDateTime) OR
			(t.wStartDateTime >= ds.wStartDateTime  AND t.wEndDateTime <=  ds.wEndDateTime)) ;
		*/
		 ----FlowLog
		 --SELECT  @sFlowStr =
		 --(SELECT t.*, CAST(t.wStartDateTime AS DATE) AS wDt  FROM	 [dbo].[eTrip] AS t INNER JOIN
			--	  #sDataSet_SetTrip AS ds ON (ds.RecordState = 'I' OR t.RowID <> ISNULL(ds.RowID,-1)) AND t.wAgentCodeIn = ds.wAgentCodeIn  AND t.wLocationGrp = ds.wLocationGrp AND t.wStatus <> 'T'
			--	  FOR XML RAW('Record'),ROOT('DataSet'));
		


		 --SELECT @sFlowStr = CONCAT('@@sCheckTripCnt=',@sCheckTripCnt);
		 --EXEC [util].[WriteFlowLog] @sFlowGuid,@sFlowStr,'SetProcessTrip_Pre'
		 BEGIN TRY
				   --IF @sCheckTripCnt > 0
				   --BEGIN
					  --SET @pErrMsg = 'err_EXIST_TRIP';
					  --SET @pErrCode = 100001;
					  --RAISERROR(@pErrMsg,11,1)
				   --END
				   	                
					IF @sBeginTranCount = 0
						BEGIN
							BEGIN TRAN;
						END;


					--EXEC [util].[WriteFlowLog] @sFlowGuid,@pXML,'SetProcessTrip_pXML'

					IF EXISTS ( SELECT  1
									FROM    #sDataSet_SetTrip
									WHERE   RecordState = 'I' )
							BEGIN
								-- Set RowID by Sequence
								UPDATE #sDataSet_SetTrip
								SET RowID = 0 WHERE RecordState = 'I';

								SET @sOrgStatus = 'O';
								SELECT @sNewStatus = wStatus FROM #sDataSet_SetTrip
												 WHERE RecordState = 'I';

								SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetTrip

								WHILE @sRuningIndex <= @sRecCount BEGIN
									 IF EXISTS ( SELECT 1 FROM #sDataSet_SetTrip
												 WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
										BEGIN
											SET @sXMLStr = '';
											SET @sXMLStr = (SELECT RowID, wAgentCodeIn, wTripTitle, wLocationGrp, wStartDateTime, wEndDateTime, wRemark, wType, wTripType, wStatus, SYSDATETIME() AS wCreateDateTime, wCreateBy, wUpdBy, wUpdDt,'I' AS  RecordState  
															FROM #sDataSet_SetTrip
															WHERE   RecordState = 'I' AND wRowNum = @sRuningIndex
														FOR XML RAW('Record'),ROOT('DataSet'));

											DELETE @rtnRidTable;											
											INSERT INTO @rtnRidTable				
											EXEC [spa].[SetTrip]  @sXMLStr,@pMainCompNo,@sFlowGuid,0,@pNonceToken,'Y', @pErrCode OUTPUT,@pErrMsg OUTPUT																			
        

											--EXEC [util].[WriteFlowLog] @sFlowGuid,@sXMLStr,'SetProcessTrip_SetTrip'

											SELECT @sRowID = RowID FROM @rtnRidTable

											UPDATE #sDataSet_SetTrip
											SET RowID = @sRowID 
											WHERE   RecordState = 'I' AND wRowNum = @sRuningIndex;

											--UPDATE #sDataSet_SetTripDtl
											--SET wTripRid = @sRowID

										END
									SET @sRuningIndex = @sRuningIndex + 1;
								END	

								--Dtl  Set RowID  By Sequence
								--SET @sRuningIndex = 0;
								--SET @sThisTableName = 'eTripDtl';
								--UPDATE  #sDataSet_SetTripDtl
								--SET RowID = 0 WHERE RecordState = 'I';

								--SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetTripDtl;

								--WHILE @sRuningIndex <= @sRecCount BEGIN
								--	IF EXISTS( SELECT 1 FROM #sDataSet_SetTripDtl
								--			   WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
								--	BEGIN
								--		EXEC spa.GetRowID  @pMainCompNo, @sThisTableName,@sRowID  OUTPUT
								--		UPDATE #sDataSet_SetTripDtl
								--		SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;

								--	END
								--	SET @sRuningIndex = @sRuningIndex + 1;
								--END

								--INSERT  INTO [dbo].[eTrip]  --改為	EXEC [spa].[SetTrip] 20171023
								--		( RowID, wAgentCodeIn, wTripTitle, wLocationGrp, wStartDateTime, wEndDateTime, wRemark, wType, wTripType, wStatus, wCreateDateTime, wCreateBy, wUpdBy, wUpdDt)

								
								 --INSERT  INTO [dbo].[eTripDtl] 改為  [spa].[SetTripDtl] 
									--	( RowID, wTripRid, wTableName, wTableRid, wStatus, wUpdby, wUpdDt)
								--SET @sXMLStr = '';
								--SET @sXMLStr = (SELECT RowID, wTripRid, wTableName, wTableRid, wStatus, wUpdby, SYSDATETIME() AS wUpdDt ,'I' AS  RecordState FROM #sDataSet_SetTripDtl
								--	--WHERE RecordState = 'I'
								--	ROW FOR XML RAW('Record'),ROOT('DataSet'));															
								--EXEC [spa].[SetTripDtl]  @sXMLStr,@pMainCompNo,0,@pNonceToken,'N', @pErrCode OUTPUT,@pErrMsg OUTPUT


								--SET @sXMLStr = '';
					 
					
								SELECT @sXMLStr =
									(SELECT  RowID AS wReferRid, wAgentCodeIn, wTripTitle AS wTitle, 'TRIP' AS wType, wLocationGrp AS wLocation, wStartDateTime AS wDate ,
											 wStartDateTime AS wStartTime, wEndDateTime AS wEndTime, wRemark, wUpdby, SYSDATETIME() AS wUpdDt,
											 'I' AS RecordState, @sFlowGuid AS wFlowGuid
											  FROM #sDataSet_SetTrip
		      							--WHERE   RecordState = 'I')
										ROW FOR XML RAW('Record'),ROOT('DataSet')) ;

			
								EXEC [spa].[SetCalendarInfo] @sXMLStr,@pMainCompNo,0,'','N', @pErrCode OUTPUT,@pErrMsg OUTPUT
						

								--INSERT  INTO [dbo].[eCalendarInfo]
				 --                       (  wReferRid, wAgentCodeIn, wTitle, wType, wLocation, wDate, wStartTime, wEndTime, wRemark, wUpdby, wUpdDt)
				 --                       SELECT  RowID, wAgentCodeIn, wTripTitle, 'TRIP', wLocationGrp, wStartDateTime, wStartDateTime, wEndDateTime, wRemark, wUpdby, wUpdDt FROM #sDataSet_SetTrip
		 

							END;
						
						--Update
						IF EXISTS ( SELECT  1
									FROM    #sDataSet_SetTrip
									WHERE   RecordState = 'U' )
							BEGIN
								IF EXISTS(SELECT 1 
										  FROM dbo.eTrip t 
										  INNER JOIN #sDataSet_SetTrip dst ON t.RowID = dst.RowID
										  WHERE t.wStartDateTime = dst.wStartDateTime AND t.wEndDateTime = dst.wEndDateTime)
								BEGIN
									SET @sIsChangeDateTime = 'N'
								END

								SELECT @sOrgStatus = t.wStatus,@sNewStatus = dst.wStatus,@sOrgLocationGrp = t.wLocationGrp, @sNewLocationGrp = dst.wLocationGrp
								FROM dbo.eTrip t 
								INNER JOIN #sDataSet_SetTrip dst ON t.RowID = dst.RowID

								--UPDATE t
								--	SET t.wTripTitle = dst.wTripTitle,
								--		t.wStartDateTime = dst.wStartDateTime,
								--		t.wEndDateTime = dst.wEndDateTime,
								--		t.wStatus = dst.wStatus,
								--		t.wRemark = dst.wRemark,
								--		t.wType = dst.wType,
								--		t.wTripType = dst.wTripType,
								--		t.wLocationGrp = dst.wLocationGrp,
								--		t.wUpdby = dst.wUpdby,
								--		t.wUpdDt = SYSDATETIME()
								--	FROM [dbo].[eTrip] AS t INNER JOIN 
								--	    #sDataSet_SetTrip as dst ON t.RowID = dst.RowID
								--		WHERE   dst.RecordState = 'U'
							
								SET @sXMLStr = '';
								SET @sXMLStr = (SELECT t.RowID, dst.wAgentCodeIn,  dst.wTripTitle,  dst.wLocationGrp,  dst.wStartDateTime,  dst.wEndDateTime,  dst.wRemark,  dst.wType,  dst.wTripType, dst.wStatus, t.wCreateDateTime, t.wCreateBy,  dst.wUpdBy, SYSDATETIME() AS wUpdDt,'U' AS  RecordState  
											FROM [dbo].[eTrip] AS t INNER JOIN 
									    #sDataSet_SetTrip as dst ON t.RowID = dst.RowID
										WHERE   dst.RecordState = 'U'
										 FOR XML RAW('Record'),ROOT('DataSet'));
															
								EXEC [spa].[SetTrip]  @sXMLStr,@pMainCompNo,@sFlowGuid,0,@pNonceToken,'N', @pErrCode OUTPUT,@pErrMsg OUTPUT																				
        
								--EXEC [util].[WriteFlowLog] @sFlowGuid,@sXMLStr,'SetProcessTrip_SetTrip'

								SET @sXMLStr = ''
								SELECT @sXMLStr =
									(SELECT  c.RowID, ds.RowID AS wReferRid, ds.wAgentCodeIn, ds.wTripTitle AS wTitle, 'TRIP' AS wType, ds.wLocationGrp AS wLocation, ds.wStartDateTime AS wDate ,
											 ds.wStartDateTime AS wStartTime, ds.wEndDateTime AS wEndTime, ds.wRemark, ds.wUpdby, SYSDATETIME() AS wUpdDt,
											 'U' AS RecordState, @sFlowGuid AS wFlowGuid
											  FROM #sDataSet_SetTrip AS ds INNER JOIN
												    dbo.eCalendarInfo AS c ON ds.RowID = c.wReferRid
		      								WHERE   RecordState = 'U'
											FOR XML RAW('Record'),ROOT('DataSet'));

			
								EXEC [spa].[SetCalendarInfo] @sXMLStr,@pMainCompNo,0,'','N', @pErrCode OUTPUT,@pErrMsg OUTPUT

							END;--Update

						--新增trip的時候需要發開始行程的SMS
						--begin Set eTripSMSTrace
						SELECT @sRowID = RowID
						FROM #sDataSet_SetTrip

						IF (ISNULL(@sOrgStatus,'O') <> 'A' AND @sNewStatus = 'A') 
						BEGIN
							SELECT @sTripXMLStr =
							(SELECT ds.wAgentCodeIn AS wAgentCodeIn,'MARY' AS wFromType,ds.wStartDateTime AS wStartDateTime,ds.wEndDateTime AS wEndDateTime, ds.wLocationGrp AS wLocationGrp,'StartTrip' AS wExtSMSType,
								'' AS wExtInfoType, ds.wUpdBy AS wUpdBy, ds.wUpdDt AS wUpdDt, 'OnlyUpdateTripSMSTrace' AS wExtFlowAction, @sFlowGuid AS wFlowGuid
							FROM #sDataSet_SetTrip ds
							FOR XML RAW('Record'),ROOT('DataSet'));

							EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr, @pMainCompNo, 0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
							IF ISNULL(@pErrMsg,'') <> ''
							BEGIN
								RAISERROR(@pErrMsg, 11, 1);
							END
						END
						--end

						--SET @sFlowStr = CONCAT('@sIsChangeDateTime=',@sIsChangeDateTime,',@sNewStatus=',@sNewStatus,',@sOrgStatus=',@sOrgStatus,',@sOrgLocationGrp=',@sOrgLocationGrp,',@sNewLocationGrp=',@sNewLocationGrp);
						--EXEC [util].[WriteFlowLog] @sFlowGuid,@sFlowStr, 'SetProcessTrip_CallSetProcessTripActionFlow_Pre'


						IF (ISNULL(@sOrgLocationGrp,'') <> ISNULL(@sNewLocationGrp,'')) OR (ISNULL(@sOrgStatus,'') = '' AND @sNewStatus = 'A') OR @sIsChangeDateTime = 'Y' OR (@sNewStatus ='T' AND @sOrgStatus <> @sNewStatus) OR (@sOrgStatus = 'T' AND  @sOrgStatus <> @sNewStatus)
						BEGIN
							--新增eTrip和修改eTrip的時間範圍，已經有轉碼或者預約的信息，都要加到eTripDtl裡面
							--begin Set eTripDtl 和 Set eTripSMSTrace
							/*******************************************
							需要更新的有
							1.eAgentActivities 未Mapping eTripDtl的並且在日期範圍內()
							2.dbo.eTripDtl有Mapping eTrip的
							wExtFlowAction="TripUpdate_ReMappingTripDtl"
							************************************/
							--eAgentActivities 未Mapping eTripDtl的並且在日期範圍內
							IF (@sNewStatus <> 'T')--停用後不用再找eAgentActivities
							BEGIN
								INSERT INTO @sUpdateTripDtl(wTripRid,wParamTripRid, wTableName, wTableRid,wAgentActivitiesRid,RecordState,TripDtlRecordState)
								SELECT ds.RowID, ds.RowID AS wParamTripRid,a.wTableName, a.wTableRid,a.RowID,'U','I'	
									FROM dbo.eAgentActivities AS a INNER JOIN
										  #sDataSet_SetTrip ds ON a.wAgentCodeIn = ds.wAgentCodeIn AND a.wLocationGrp = ds.wLocationGrp  LEFT JOIN
										 dbo.eTripDtl AS dtl ON a.RowID = dtl.wAgentActivitiesRid AND dtl.wStatus = 'A'
									WHERE dtl.wAgentActivitiesRid IS NULL AND a.wStatus = 'A' AND (a.wStartDateTime > = ds.wStartDateTime AND a.wStartDateTime <= ds.wEndDateTime) AND(a.wEndDateTime IS NULL OR(a.wEndDateTime <= ds.wEndDateTime));
							END

							--改LocationGrp時,將原先的Mapping delete
							IF ISNULL(@sOrgLocationGrp,'') <> ISNULL(@sNewLocationGrp,'')
							BEGIN
								INSERT INTO @sUpdateTripDtl(wTripRid,wParamTripRid, wTableName, wTableRid,wAgentActivitiesRid,RecordState,TripDtlRecordState)
									SELECT ds.RowID, ds.RowID AS wParamTripRid, dtl.wTableName, dtl.wTableRid,dtl.wAgentActivitiesRid,'U',	'D'
										FROM dbo.eTripDtl AS dtl INNER JOIN
										  #sDataSet_SetTrip ds ON dtl.wTripRid = ds.RowID INNER JOIN
										   dbo.eAgentActivities AS a ON dtl.wAgentActivitiesRid = a.RowID 
 										WHERE dtl.wStatus = 'A' AND ISNULL(ds.wLocationGrp,'') <> ISNULL(a.wLocationGrp,'');
							END

							--dbo.eTripDtl有Mapping eTrip的
							INSERT INTO @sUpdateTripDtl(wTripRid,wParamTripRid, wTableName, wTableRid,wAgentActivitiesRid,RecordState,TripDtlRecordState)
								SELECT ds.RowID, ds.RowID AS wParamTripRid, dtl.wTableName, dtl.wTableRid,dtl.wAgentActivitiesRid,'U','D'	
									FROM dbo.eTripDtl AS dtl INNER JOIN
									  #sDataSet_SetTrip ds ON dtl.wTripRid = ds.RowID INNER JOIN
									  dbo.eAgentActivities AS a ON dtl.wAgentActivitiesRid = a.RowID 
									WHERE dtl.wStatus = 'A' AND ISNULL(ds.wLocationGrp,'') = ISNULL(a.wLocationGrp,'') AND
										  (ds.wStatus = 'T' OR ds.wStartDateTime > a.wStartDateTime OR ds.wEndDateTime < a.wStartDateTime OR (a.wEndDateTime IS NOT NULL AND  ds.wEndDateTime < a.wEndDateTime));

							SELECT @sTripXMLStr =
								(SELECT a.RowID, ds.wAgentCodeIn,td.wTableName,td.wTableRid,'MARY' AS wFromType,a.wStatus,a.wCreateDateTime,
										a.wStartDateTime,a.wEndDateTime, a.wLocationGrp, td.wTripRid AS wTripRid, ds.wUpdBy, ds.wUpdDt AS wUpdDt,a.wExpCategory, td.RecordState, 
										'TripUpdate_ReMappingTripDtl' AS wExtFlowAction, @sFlowGuid AS wFlowGuid, @sNewStatus AS wTripStatus --T時要重新Assign
								FROM @sUpdateTripDtl td INNER JOIN
									  dbo.eAgentActivities AS a ON td.wAgentActivitiesRid = a.RowID INNER JOIN 
									  #sDataSet_SetTrip AS ds ON td.wTripRid = ds.RowID						

								 FOR XML RAW('Record'),ROOT('DataSet'));
								     
							--EXEC [util].[WriteFlowLog] @sFlowGuid,@sTripXMLStr, 'SetProcessTrip_CallSetProcessTripActionFlow_Mapping'

							SELECT @sDtlRecCount = COUNT(1) FROM @sUpdateTripDtl;

							IF @sDtlRecCount < = @sDtlRecRunQueProcess
							BEGIN
								EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr, @pMainCompNo, 0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
								IF ISNULL(@pErrMsg,'') <> ''
								BEGIN
									RAISERROR(@pErrMsg, 11, 1);
								END
							END
							ELSE
							BEGIN
								EXEC [spa].[SetQueProcsTripActionFlow] @sTripXMLStr, @pMainCompNo, 0,@pErrCode OUTPUT,@pErrMsg OUTPUT
								IF ISNULL(@pErrMsg,'') <> ''
								BEGIN
									RAISERROR(@pErrMsg, 11, 1);
								END
							END


							--停用後Trip重新Mapping,  要放到[spa].[SetProcessTripActionFlow] 處理

							--wParamTripRid  BIGINT, --用於傳入SetProcessTripActionFlow的wTripRid,因為如果停用Trip時,要傳null的wTripRid進去	
							--停用Trip後,要重新找新的Trip Mapping
							/*
							DELETE @sUpdateTripDtl;
							 IF @sNewStatus  = 'T'
							 BEGIN
									--刪除時,將上面更新的(停用) 設置為其他Trip用
									INSERT INTO @sUpdateTripDtl(wTripRid,wParamTripRid, wTableName, wTableRid,wAgentActivitiesRid,RecordState)
										SELECT s_stop.wTableRid ,s_stop.wTableRid  AS wParamTripRid,a.wTableName, a.wTableRid,a.RowID,'I'	
											FROM dbo.eAgentActivities AS a INNER JOIN
												 @sUpdateTripDtl as s_stop  ON a.RowID = s_stop.wAgentActivitiesRid LEFT JOIN
												 dbo.eTripDtl AS td ON a.RowID = td.wAgentActivitiesRid AND td.wStatus = 'A' 
											WHERE td.wAgentActivitiesRid IS NULL AND a.wStatus = 'A';
									
									SELECT @sTripXMLStr =
								(SELECT ds.wAgentCodeIn,td.wTableName,td.wTableRid,'MARY' AS wFromType,a.wStatus,a.wCreateDateTime,
										a.wStartDateTime,a.wEndDateTime, a.wLocationGrp, null AS wTripRid, ds.wUpdBy, ds.wUpdDt AS wUpdDt,a.wExpCategory, td.RecordState, 
										'TripUpdate_ReMappingTripDtl' AS wExtFlowAction, @sFlowGuid AS wFlowGuid
								FROM @sUpdateTripDtl td INNER JOIN
									  dbo.eAgentActivities AS a ON td.wAgentActivitiesRid = a.RowID INNER JOIN 
									  #sDataSet_SetTrip AS ds ON td.wTripRid = ds.RowID	
									 WHERE td.RecordState = 'I'	
								 FOR XML RAW('Record'),ROOT('DataSet'));
								     
									EXEC [util].[WriteFlowLog] @sFlowGuid,@sTripXMLStr, 'SetProcessTrip_CallSetProcessTripActionFlow_T_Mapping'

									EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr, @pMainCompNo, 0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
									IF ISNULL(@pErrMsg,'') <> ''
									BEGIN
										RAISERROR(@pErrMsg, 11, 1);
									END
							 END


							EXEC [util].[WriteFlowLog] @sFlowGuid,@sTripXMLStr, 'SetProcessTrip_CallSetProcessTripActionFlow'


							EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr, @pMainCompNo, 0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
							IF ISNULL(@pErrMsg,'') <> ''
							BEGIN
								RAISERROR(@pErrMsg, 11, 1);
							END
							*/

							/*
							INSERT INTO @sNewTripDtl(wTableName,wTableRid)
							SELECT aa.wTableName,aa.wTableRid
							FROM dbo.eAgentActivities aa
							INNER JOIN dbo.eTrip t ON t.wAgentCodeIn = aa.wAgentCodeIn
							WHERE t.RowID = @sRowID AND
								  aa.wStartDateTime >= t.wStartDateTime AND
								  aa.wEndDateTime <= t.wEndDateTime

							INSERT INTO @sOrgTripDtl(wTableName,wTableRid)
							SELECT wTableName,wTableRid
							FROM dbo.eTripDtl
							WHERE wTripRid = @sRowID

							INSERT INTO @sUpdateTripDtl(wTableName,wTableRid,RecordState)
							SELECT IIF(ntd.wTableName IS NULL,otd.wTableName,ntd.wTableName) AS wTableName,
									IIF(ntd.wTableRid IS NULL,otd.wTableRid,ntd.wTableRid) AS wTableRid,
									IIF(ntd.wTableRid IS NULL,'D',IIF(otd.wTableRid IS NULL,'I','U')) AS RecordState
							FROM @sNewTripDtl ntd
							FULL JOIN @sOrgTripDtl otd ON otd.wTableName = ntd.wTableName AND otd.wTableRid = ntd.wTableRid 

							SELECT @sTripXMLStr =
							(SELECT ds.wAgentCodeIn,utd.wTableName,utd.wTableRid,'MARY' AS wFromType,aa.wStatus,aa.wCreateDateTime,
								    aa.wStartDateTime,aa.wEndDateTime, aa.wLocationGrp, @sRowID AS wTripRid, ds.wUpdBy, ds.wUpdDt AS wUpdDt, utd.RecordState 
							FROM #sDataSet_SetTrip ds
							INNER JOIN @sUpdateTripDtl utd ON 1 = 1
							LEFT JOIN dbo.eAgentActivities aa ON aa.wTableName = utd.wTableName AND aa.wTableRid = utd.wTableRid
							FOR XML RAW('Record'),ROOT('DataSet'));

							*/



							--
							--end

							--begin 更新日期
							SELECT @sTripXMLStr =
							(SELECT ds.wAgentCodeIn ,'MARY' AS wFromType, @sRowID AS wTripRid,ds.wStartDateTime,ds.wEndDateTime, ds.wLocationGrp,'' AS wExtSMSType,
								'DateInfo' AS wExtInfoType, ds.wUpdBy, ds.wUpdDt, 'OnlyUpdateTripSMSTrace' AS wExtFlowAction, @sFlowGuid AS wFlowGuid
							FROM #sDataSet_SetTrip ds
							FOR XML RAW('Record'),ROOT('DataSet'));

							EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr, @pMainCompNo, 0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
							IF ISNULL(@pErrMsg,'') <> ''
							BEGIN
								RAISERROR(@pErrMsg, 11, 1);
							END
							--end 更新日期
						END

						--結束行程的時候需要發SMS
						--begin
						IF (ISNULL(@sOrgStatus,'O') <> 'C' AND @sNewStatus = 'C')
						BEGIN
							SELECT @sTripXMLStr =
							(SELECT ds.wAgentCodeIn AS wAgentCodeIn,'MARY' AS wFromType,@sRowID AS wTripRid,ds.wStartDateTime AS wStartDateTime,ds.wEndDateTime AS wEndDateTime, ds.wLocationGrp AS wLocationGrp,'EndTrip' AS wExtSMSType,
								'' AS wExtInfoType, ds.wUpdBy AS wUpdBy, ds.wUpdDt AS wUpdDt, 'OnlyUpdateTripSMSTrace' AS wExtFlowAction, @sFlowGuid AS wFlowGuid
							FROM #sDataSet_SetTrip ds
							FOR XML RAW('Record'),ROOT('DataSet'));

							EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr, @pMainCompNo, 0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
							IF ISNULL(@pErrMsg,'') <> ''
							BEGIN
								RAISERROR(@pErrMsg, 11, 1);
							END
						END
						--end

				 IF @sBeginTranCount = 0
					AND @@trancount > 0
					BEGIN
						IF @pTestMode = 1
							ROLLBACK;
						ELSE
							COMMIT;
					END;

				-- Return RowID List
				IF @pReturnResultSet = 'Y'
				BEGIN
					SELECT  RowID
					FROM #sDataSet_SetTrip;
				END;

		END TRY
		BEGIN CATCH
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);
        
        SET @sErrorNum = ERROR_NUMBER();
		SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 70001;
            END;

        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
            BEGIN
                IF @xstate != 0
                    ROLLBACK;
                -- Write Log
				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
					@pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
		BEGIN
			RAISERROR(@pErrMsg,16,1);
		END          			
                              
    END CATCH;
    EXEC sp_xml_removedocument @sDocHandle;
	IF OBJECT_ID('tempdb..#sDataSet_SetTrip') IS NOT NULL
        DROP TABLE #sDataSet_SetTrip;
    --IF OBJECT_ID('tempdb..#sDataSet_SetTripDtl') IS NOT NULL
    --    DROP TABLE #sDataSet_SetTripDtl;
 
END

GO
