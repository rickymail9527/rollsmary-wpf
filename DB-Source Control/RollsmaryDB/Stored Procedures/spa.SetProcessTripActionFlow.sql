SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spa].[SetProcessTripActionFlow](
/*
	Handle Trip 所有的case...
	e.g. 現在轉碼卡入場, call 一下這個process sp
	step 1: insert eAgentActivities
	step 2: check active etrip
	step 3: if yes insert etripdtl
	step 4: etripdtl inserted so insert smstrace table


	DECLARE @xml XML, @pErrMsg nvarchar(200),@pActivitiesRid BIGINT, @pTripRidRid  BIGINT, @pTripDtlRid BIGINT;
	SET @xml = CONVERT(XML,N'<DataSet><Record RowID="0" wAgentCodeIn="1000010181"  wTableName="eBooking" wTableRid="10000000006807" wFromType="CRM" wTripRid="10000000010010"  wStartDateTime="2017-08-29 8:00" wEndDateTime="2017-08-29" 
					wStatus="A" wCreateDateTime="2017-10-25 9:30" wCreateSrc="demo" wUpdBy="1" wUpdDt="2017-8-28 10:00" wExpCategory="" wWholeDay="" wNew="" wReminder="" wReminderDt="" RecordState="I"  wCompNo="" wExtFlowAction="" wExtSMSType="" wExtInfoType=""/></DataSet>')
	EXEC [spa].[SetProcessTripActionFlow] @xml,10, 0,'','Y',@pActivitiesRid  OUTPUT,@pTripRidRid OUTPUT,@pTripDtlRid OUTPUT,'',@pErrMsg output
	SELECT @pErrMsg AS Result,@pActivitiesRid AS pActivitiesRid, @pTripRidRid AS pTripRidRid, @pTripDtlRid AS pTripDtlRid ;

	DECLARE @sTableRid BIGINT = '10000000006807'
	SELECT TOP 2 'eAgentActivities',* FROM [dbo].[eAgentActivities] WHERE wTableRid = @sTableRid   ORDER BY RowID DESC
	SELECT 'eTrip',*  FROM eTrip WHERE   RowID IN(SELECT wTripRid FROM eTripDtl WHERE wTableRid =  @sTableRid)
	SELECT 'eTripDtl',*  FROM eTripDtl WHERE wTableRid = @sTableRid 
	SELECT 'eTripSMSTrace',*  FROM eTripSMSTrace WHERE wTripRid  IN(SELECT wTripRid FROM eTripDtl WHERE wTableRid =  @sTableRid)
	DECLARE @sFlowGuid  UNIQUEIDENTIFIER;
	SELECT TOP 1 @sFlowGuid = wFlowGuid FROM RollsMary_Sync.dbo.eFlowLog ORDER BY RowID desc
	SELECT  * FROM RollsMary_Sync.dbo.eFlowLog WHERE wFlowGuid = @sFlowGuid  order by RowID 

*/
  	  @pXML		    XML,
	  @pMainCompNo INT = 10,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
	  @pReturnResultSet CHAR(1) = 'N',
	  @pRtnActivitiesRid  BIGINT OUTPUT,--eAgentActivities.wAgentActivitiesRid
	  @pRtnTripRid  BIGINT  OUTPUT,  -- eTrip.RowID
	  @pRtnTripDtlRid BIGINT  OUTPUT,  --eTripDtl.RowID
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

/*
	@pXML 參數說明
	wAgentCodeIn: "要求戶口", 在CRM上佢叫 "使用戶口"
	wTableName: Activities相關的table, CRM全部是eBooking
	wTableRid:  wTableName的RowID
	wFromType: CRML/LIMO/MARY
	wTripRid:eTrip.RowID, 可以傳NULL,  當有值時,要check wStartDateTime &  wEndDateTime?
	wStartDateTime:開始時間
	wEndDateTime:結束時間 
	wStatus: A/T,  A:相關記錄正常, T:相關記錄刪除
	wCreateDateTime: Create時間
	wCreateSrc:在哪個sp調用,用於Debug時快速定位到哪個位置
	wUpdBy: 修改by
	wUpdDt: Update時間 
	wExpCategory:   "DINE" = 食
					"STAY" = 住
					"TRAVEL" = 行
					"SHOPPING" = 購
					"ENTERTAINMENT" = 樂					 
				 				   									  
	RecordState: I/U/D
	TripDtlRecordState: I/U/D
	wCompNo: 用于wFromType="MARY"查wLocationGrp
	wExtFlowAction: NoUpdateAgentActivities/OnlyUpdateTripSMSTrace一些額外流程的操作,
					1.NoUpdateAgentActivities: 不用更新eAgentActivities, 
					2.TripUpdate_ReMappingTripDtl: 新來自Trip的日期範圍/wStatus,不需要更新eAgentActivities,並且step 3 RecordState='U'時,check到不在範圍的,不用報Error, 修改eTripDtl.wStatus='T'
					3.OnlyUpdateTripSMSTrace: 有一些操作不需要處理step1~step3,  只需要發sms .e.g開始行程 ,結束行程 
	wExtSMSType: 正常的情況下不會傳,額外的流程.e.g 開始行程,沒有wTableName & wTableRid定位不了SMSType的情況下傳
	wExtInfoType: 正常的情況下不會傳,額外的流程.e.g 開始行程,沒有wTableName & wTableRid定位不了InfoType的情況下傳
	wTripStatus: T時要重新綁定新的Trip

*/
)AS
BEGIN
 	SET NOCOUNT ON;
	SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	--[spa].[SetAgentActivities]

    DECLARE @sThisTableName VARCHAR(50) = 'eAgentActivities' ,
        @sBeginTranCount	INT = 0 ,
        @sDocHandle			INT,
        @sRecCount			INT = 0,
	    @sRuningIndex		INT = 1,

		@sFlowGuid          UNIQUEIDENTIFIER = NEWID(),
		@sFlowStr			 NVARCHAR(MAX), --For Write Log, and xml will add wFlowLog_XXXX Field , Only For WriteFlowLog
		@sFlowKey   		NVARCHAR(MAX),
		@sFlowStrAll		NVARCHAR(MAX),
		@sActivitiesXMLStr  NVARCHAR(MAX),
		@sTripDtlXMLStr		NVARCHAR(MAX),
		@sIsFlowLog			CHAR(1)  = 'Y',--Y/N 重新Mapping時不Log
		@sNow				DATETIME2 = dbo.fnUTC8Now();

		DECLARE @rtnRidTable AS TABLE(
			RowID  BIGINT
		);
		DECLARE @rtntRipDtlTable AS TABLE(
			RowID  BIGINT,
			RecordState VARCHAR(1)
		);

	    SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wUpdDt ) ,
                *
        INTO    #sDs_AgentActivities
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
         RowID BIGINT, wAgentCodeIn VARCHAR(14), wLocationGrp VARCHAR(15),wFromType VARCHAR(10), wTableName VARCHAR(30), wTableRid BIGINT, wTripRid BIGINT, wStartDateTime DATETIME2, wEndDateTime DATETIME2 , wStatus CHAR(1), wCreateDateTime DATETIME2, 
		 wCreateBy BIGINT,wCreateSrc NVARCHAR(100), wUpdBy BIGINT, wUpdDt DATETIME2,wExpCategory NVARCHAR(20),wWholeDay CHAR(1),wReminder CHAR(1), wReminderDt DATETIME2,RecordState VARCHAR(1),TripDtlRecordState VARCHAR(1),wCompNo INT,wExtFlowAction VARCHAR(50), wExtSMSType VARCHAR(20), wExtInfoType VARCHAR(50),wTripStatus CHAR(1),wFlowGuid UNIQUEIDENTIFIER);        

	  SELECT TOP 1 @sFlowGuid = wFlowGuid FROM #sDs_AgentActivities WHERE wFlowGuid IS NOT NULL;
	  SET @sFlowGuid = ISNULL(@sFlowGuid,NEWID());



	  BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			EXEC [util].[WriteFlowLog] @sFlowGuid,@pXML, 'SetProcessTripActionFlow_pXML'

			UPDATE #sDs_AgentActivities
					SET RowID = 0 WHERE RecordState = 'I';	

			SELECT @sRecCount = COUNT(*) FROM #sDs_AgentActivities;

			WHILE @sRuningIndex <= @sRecCount BEGIN
			     /********************************************
			      --step 1: insert eAgentActivities
				  wTableName,  wTableRid唯一 
				 ********************************************/
					DECLARE 
							--@p從xml傳過來的參數
							@pAgentCodeIn  VARCHAR(14),--從xml參數了取得的,也命名為@p,以區分是查出來的
							@pLocationGrp  VARCHAR(10),
							@pFromType	VARCHAR(10),--CRM/LIMO/MARY
							@pTableRid BIGINT,
							@pTableName VARCHAR(30),
							@pTripRid   BIGINT, --可以傳NULL,  當有值時,要check wStartDateTime &  wEndDateTime
							@pStartDateTime DATETIME2,--開始時間 -- 2019-04-17：exception (242) The conversion of a datetime2 data type to a datetime data type resulted in an out-of-range value.
							@pEndDateTime  DATETIME2, --結束時間 -- 2019-04-17：exception (242) The conversion of a datetime2 data type to a datetime data type resulted in an out-of-range value.
							@pStatus  CHAR(1), --A/T
							@pExpCategory NVARCHAR(20),
							@pRecordState VARCHAR(1),--I/U/D
							@pTripDtlRecordState  VARCHAR(1) = 'I', --I/U/D
							@pCompNo	INT,
							@pExtFlowAction VARCHAR(50),--wExtFlowAction:一些額外流程的操作
							@pExtSMSType	VARCHAR(20),
							@pExtInfoType   VARCHAR(50),
							@pTripStatus    CHAR(1), --T時,要重新Mapping eAgentActivities到新的Trip

							--內部param
							@sRowID BIGINT = NULL,
							@sTripRid  BIGINT =NULL, --eTrip.RowID
							@sLocationGrp VARCHAR(10) = NULL,--如果@pLocationGrp沒有值,則重新取得
							@sTripLocationGrp VARCHAR(10) = NULL,--修改時,如果Trip LocationGrp跟wLocationGrp不一致,則將原本的eTripDtl Mapping 設置為T
							@sCRMBookingType VARCHAR(30) = NULL,--CRM的 BookingType

							--Step3 Param
							@sOldTripDtl_TripRid  BIGINT = NULL,--用於Check TripRid有沒變.
							@sOldTripDtlRid	BIGINT = NULL,--如果有更改@pTripRid ,則要處理兩個步驟,一個刪除原來的,一個新增一條
							@sOldTripDtlStatus  CHAR(1) = NULL,--A/T
							@sIsChangedTripRid		CHAR(1) = 'N',--Y/N  Y:刪除舊的eTripDtl N:不刪除
							@sTripDtlRid  BIGINT = NULL,
							@sTripDtlStatus  CHAR(1) = NULL,--A/T
							@sTripDtlRecordState  VARCHAR(1) = 'I', --I/U/D

							--Step3 Param
							@sSmsTripXMLStr NVARCHAR(MAX),
							@sSmsTripDtlXMLStr NVARCHAR(MAX),
							@sSMSType			 VARCHAR(20), --進場(PlaceIn)，離場(PlaceOut)，開始行程(StartTrip)，更新行程(UpdateTrip)，結束行程(EndTrip)   當InfoType為Header的時候需要傳
							@sInfoType			 VARCHAR(50), --"BookingTripInfo_Stay" 住，"BookingTripInfo_Trip": 行,'Header','DateInfo','UpdateInfo','AgentInfo','PlaceInfo','BookingTripInfo','PreTripMsg','CurTripMsg','CompInfo','Footer'   

							@sIsRunStep1  BIT = 1,--1/0   1: 運行Step1, 0: 不運行Step1
							@sIsRunStep2  BIT = 1,--1/0   1: 運行Step2, 0: 不運行Step2
							@sIsRunStep3  BIT = 1,--1/0   1: 運行Step3, 0: 不運行Step3
							@sIsRunStep4  BIT = 1;--1/0   1: 運行Step4, 0: 不運行Step4


					--從xml取得參數,以方便處理step
					SELECT	@pAgentCodeIn = wAgentCodeIn,						
							@pLocationGrp = wLocationGrp,
							@pFromType = wFromType,
							@pTableRid = wTableRid,
							@pTableName = wTableName,
							@pTripRid = wTripRid,
							@pStartDateTime = wStartDateTime,
							@pEndDateTime  =  wEndDateTime,
							@pStatus = wStatus, 
							@pExpCategory = wExpCategory,
							@pRecordState = RecordState, 
							@pTripDtlRecordState = TripDtlRecordState,
							@pCompNo	= wCompNo,
							@pExtFlowAction = wExtFlowAction,
							@pExtSMSType = wExtSMSType,
							@pExtInfoType = wExtInfoType,
							@pTripStatus = wTripStatus
						FROM #sDs_AgentActivities WHERE  wRowNum = @sRuningIndex;

					SET @sLocationGrp = @pLocationGrp; --如果@pLocationGrp沒有值,則重新取得

					IF @pExtFlowAction = 'TripUpdate_ReMappingTripDtl' AND @pTestMode = 0
					BEGIN
						SET @sIsFlowLog = 'N';
					END
					SET @sFlowKey = CONCAT(@sFlowKey,'@pAgentCodeIn=',@pAgentCodeIn,',@pTableRid=',@pTableRid,',@pTableName=',@pTableName,',@pTripRid=',@pTripRid,' ',@sRuningIndex,'/',@sRecCount,',*S0_0*,');

					--根據@sExtFlowAction 判斷在執行哪些Step --NoUpdateAgentActivities/TripUpdate_ReMappingTripDtl/OnlyUpdateTripSMSTrace
					IF @pExtFlowAction IN('NoUpdateAgentActivities','TripUpdate_ReMappingTripDtl')
					BEGIN
						SET @sIsRunStep1 = 0;
						SET @sFlowKey = CONCAT(@sFlowKey,'*S0_1*,')
					END
					ELSE IF @pExtFlowAction = 'OnlyUpdateTripSMSTrace'
					BEGIN
						SET @sIsRunStep1 = 0;
						SET @sIsRunStep2 = 0;
						SET @sIsRunStep3 = 0;
						SET @sFlowKey = CONCAT(@sFlowKey,'*S0_2*')
					END
					

					IF EXISTS(SELECT 1 FROM #sDs_AgentActivities AS ds INNER JOIN 
											[dbo].[eAgentActivities] AS a ON ds.wTableName = a.wTableName AND ds.wTableRid = a.wTableRid 
										WHERE  ds.wRowNum = @sRuningIndex )
					BEGIN
						--wTableName, wTableRid 唯一,當存在時,僅更新
						SET @pRecordState = 'U';
						SELECT @sRowID = a.RowID FROM #sDs_AgentActivities AS ds INNER JOIN 
											[dbo].[eAgentActivities] AS a ON ds.wTableName = a.wTableName AND ds.wTableRid = a.wTableRid 
										WHERE  ds.wRowNum = @sRuningIndex;

						UPDATE ds
							SET RowID = @sRowID
							FROM #sDs_AgentActivities AS ds
							WHERE ds.wRowNum = @sRuningIndex;

						SET @pRtnActivitiesRid = @sRowID;
						SET @sFlowKey = CONCAT(@sFlowKey,'*S0_3*,');
					END
					ELSE IF @pRecordState = 'U' AND NOT EXISTS(SELECT 1 FROM #sDs_AgentActivities AS ds INNER JOIN 
											[dbo].[eAgentActivities] AS a ON ds.wTableName = a.wTableName AND ds.wTableRid = a.wTableRid 
										WHERE  ds.wRowNum = @sRuningIndex)
					BEGIN
						SET @pRecordState = 'I';
						SET @sFlowKey = CONCAT(@sFlowKey,'*S0_3a*,');
					END
					
					SET @sFlowKey =CONCAT('eAgentActivities.RowID=',@sRowID,',Step1~4=',@sIsRunStep1,@sIsRunStep2,@sIsRunStep3,@sIsRunStep4, @sFlowKey,',')

					
					SELECT @sFlowStr = CONCAT(',@pLocationGrp=',@pLocationGrp, ',@pRecordState=',@pRecordState,',@pExtFlowAction=',@pExtFlowAction,',@sRuningIndex=',@sRuningIndex,',@sRecCount',@sRecCount);
					SET @sFlowStrAll =  CONCAT(@sFlowKey, @sFlowStrAll,@sFlowStr);

					SET @pRecordState = CASE WHEN ISNULL(@pRecordState,'') = '' THEN 'I' ELSE  @pRecordState END;

					--找LocationGrp
					IF ISNULL(@sLocationGrp,'') = ''
					BEGIN
						IF (@pFromType = 'MARY')
						BEGIN
							IF (ISNULL(@pCompNo,0) <> 0)
							BEGIN
								SELECT @sLocationGrp = wLocationGrp
								FROM dbo.mCompany 
								WHERE wCompNo = @pCompNo AND
										wStatus = 'A'
							END
							SET @sFlowKey = CONCAT(@sFlowKey, '*S1_1*,');
						END
						ELSE IF (@pFromType = 'CRM')
						BEGIN
							DECLARE @sCrmRegion AS VARCHAR(30),@sTempCrmBookingType AS varchar(30);

							IF @pTableName = 'eBooking'
							BEGIN
								SELECT @sTempCrmBookingType = wBookingType FROM [CRM].[dbo].[eBooking] AS eb  WHERE eb.RowID = @pTableRid;
							END
			  
							/*
							OP#16291 要加上Location處理  2018-02-02 
								* eAgentContact  --mac01
								* eContactTranParticipant --mac01 (地點可以手填->eContactTran.wLocation)
								* eComplaint   --根據 eComplaint.wComplainCompNo 取
								* eAdvice -- mac01
							*/
							--酒店預定分地區
							IF @pTableName = 'eBooking' AND @sTempCrmBookingType = 'ROOM' 				
							BEGIN
								SELECT @sCrmRegion = bh.wRegion
									FROM [CRM].[dbo].[eBooking] AS eb LEFT JOIN 
										[CRM].[dbo].[eBookingRoom] AS br ON br.wBookingRid = eb.RowID LEFT JOIN
										[CRM].[dbo].[eBookingHotel] AS bh ON bh.RowID = br.wHotelBookingRid 
									WHERE  eb.RowID = @pTableRid ;

								---要加Mapping數據, 酒店預定才需要Mapping
								SELECT @sLocationGrp = map.wTitle
								FROM [dbo].[mLookUp] AS map 
								WHERE  map.wType = 'CRM_REGION_MAP' AND map.wCode = @sCrmRegion ;	

								IF ISNULL(@sLocationGrp,'') = '' --2018-02-02 找不到就用mac01
								BEGIN
									SET @sLocationGrp = 'mac01';
								END
							END
							ELSE IF @pTableName = 'eComplaint' --OP#16291  eComplaint   --根據 eComplaint.wComplainCompNo 取
							BEGIN
								SELECT @sLocationGrp = wLocationGrp
								FROM [CRM].[dbo].[eComplaint] AS ec
										LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ec.wComplainCompNo
								WHERE ec.RowID = @pTableRid
							END
							ELSE IF @pTableName = 'eGift'
							BEGIN
								SELECT @sLocationGrp = c.wLocationGrp 
									FROM [CRM].[dbo].[eGift] AS g LEFT JOIN
										  dbo.mCompany AS c ON g.wCompNo = c.wCompNo
									WHERE g.RowID = @pTableRid;										
							END
							ELSE
							BEGIN
								SET @sLocationGrp = 'mac01';
							END
															
							SET @sFlowKey = CONCAT(@sFlowKey, '*S1_2*,');			
						END
						ELSE IF (@pFromType = 'LIMO')
						BEGIN
							SET @sLocationGrp = 'mac01';--LIMO 一定是mac01
						END


						IF ISNULL(@sLocationGrp,'') = '' --2018-02-02 找不到就用mac01
						BEGIN
							SET @sLocationGrp = 'mac01';
						END
						SET @sFlowKey = CONCAT(@sFlowKey, '*S1_3*,');
						SET @sFlowStr = CONCAT('@pFromType=',@pFromType,',@pCompNo=',@pCompNo,'@sLocationGrp=',@sLocationGrp,',@sCrmRegion=',@sCrmRegion,'@sLocationGrp=',@sLocationGrp);
						SET @sFlowStrAll = CONCAT(@sFlowStrAll,'*S1_3*,',@sFlowStr);
					END

					UPDATE #sDs_AgentActivities SET wLocationGrp = @sLocationGrp WHERE  wRowNum = @sRuningIndex;

					--更新eAgentActivities
					SET @sFlowKey = CONCAT(@sFlowKey,'*S1_0*,')
					IF (@sIsRunStep1 = 1)
					BEGIN
						SET @sFlowKey = CONCAT(@sFlowKey, '*S1_0*,');
						--wExpCategory NVARCHAR(20),wWholeDay CHAR(1),wReminder CHAR(1), wReminderDt 
						SELECT @sActivitiesXMLStr =
							(SELECT RowID,wAgentCodeIn,wFromType,ISNULL(@sLocationGrp,'') AS wLocationGrp, wTableName,wTableRid, wStartDateTime,wEndDateTime,wStatus,ISNULL(wCreateDateTime,wUpdDt) AS wCreateDateTime, 
							   ISNULL(wCreateBy,wUpdBy) AS wCreateBy,wUpdBy, ISNULL(wExpCategory,'') AS wExpCategory, ISNULL(wWholeDay,'N') AS wWholeDay, ISNULL(wReminder,'N') AS wReminder, wReminderDt,wCreateSrc, wUpdDt,@pRecordState AS RecordState
								FROM #sDs_AgentActivities WHERE  wRowNum = @sRuningIndex
								FOR XML RAW('Record'),ROOT('DataSet'));

						SET @sFlowKey = CONCAT(@sFlowKey, '*S1_4*,');

						--Check @sActivitiesXMLStr

						IF @pStartDateTime IS NULL
						BEGIN
							SET @pErrMsg = 'Start DateTime is null';
							RAISERROR('SetProcessTripActionFlow Error',16,1);
						END

						INSERT INTO @rtnRidTable
						EXEC [spa].[SetAgentActivities] @sActivitiesXMLStr,@pMainCompNo,@sFlowGuid,@pTestMode,'','Y',@pErrCode OUTPUT,@pErrMsg OUTPUT

						IF ISNULL(@pErrMsg,'') <> '' 
						BEGIN
							--EXEC  [util].[WriteFlowLog] @sFlowGuid, @sActivitiesXMLStr, 'SetProcessTripActionFlow_Step2_SetAgentActivities',@pErrMsg ;
							RAISERROR(@pErrMsg,16,1);
						END

						--返回的 RowID
						SELECT @sRowID = RowID FROM @rtnRidTable;

						UPDATE #sDs_AgentActivities 
							SET RowID = @sRowID 
							WHERE  wRowNum = @sRuningIndex;

						SET @pRtnActivitiesRid = @sRowID;

					END	
					
				

				-- OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉 2018-01-29
				/*
			     --check是不是市場部的AGENT 
				IF @pExtFlowAction NOT IN('NoUpdateAgentActivities','TripUpdate_ReMappingTripDtl') 
				BEGIN
					IF ([dbo].[fnIsMDAgent](@pAgentCodeIn) = 0)
					BEGIN
						--不是市場部的,不繼續處理
						SET @sRuningIndex = @sRuningIndex + 1;
						SET @pErrCode = 10001;
						SET @pErrMsg = CONCAT(N'不是市場部的Agent,不進行Trip處理',',@sAgentCodeIn=',@pAgentCodeIn);
						SET @sFlowStr = @pErrMsg;
						SET @sFlowKey = CONCAT(@sFlowKey,'*SA_1*,');
						SET @sFlowStrAll = CONCAT(@sFlowStrAll,'*SA_1*,',@sFlowStr);
						--EXEC [util].[WriteFlowLog] @sFlowGuid,@sFlowStr,'SetProcessTripActionFlow_Step1_Return';
					
						CONTINUE;
					END
				END
				*/

				SELECT @sFlowStr =  CONCAT(@sRuningIndex,'/',@sRecCount,',@sIsRunStep1(insert eAgentActivities)=',@sIsRunStep1,',@pStatus=',@pStatus,',@pRecordState=',@pRecordState,',@sTripRid=',@sTripRid,',@sTripDtlRid=',@sTripDtlRid,',@sTripDtlRecordState=',@sTripDtlRecordState)
				SET @sFlowKey = CONCAT(@sFlowKey, '*SA_2*,')
				SET @sFlowStrAll = CONCAT(@sFlowStrAll,'*SA_2*,',@sFlowStr);
			    
				/********************************************
				--step 2: check active etrip
						@sAgentCodeIn,@sStartDateTime ,@sEndDateTime, @sLocationGrp  
						根據這4個Param check active eTrip
			    ********************************************/
				SET @sFlowKey = CONCAT(@sFlowKey, '*S2_0*,')
				IF (@sIsRunStep2 = 1)
				BEGIN
					SET @sFlowKey = CONCAT(@sFlowKey, '*S2_1*,');

					DECLARE @sTmpExtFlowStr NVARCHAR(50);	
					IF @pStatus = 'T'
					BEGIN
						SET @sFlowKey = CONCAT(@sFlowKey, '*S2_1D*,');
						SET @sTripDtlRecordState = 'D';
					END
																											 																					   																											   																													  
					IF  ISNULL(@pTripRid,0) <> 0
					BEGIN
						/*
							如果將eTrip.wStatus修改為T,要將eTripDtl.wStatus也設置為'T'
						*/
						SET @sFlowKey = CONCAT(@sFlowKey, '*S2_1A*,');

						SET @sTmpExtFlowStr ='@pTripRid IS NOT NULL';
						DECLARE  @sTmpAgentCodeIn  VARCHAR(14),@sTmpStartDateTime  DATETIME2, @sTmpEndDateTime DATETIME2, @sTmpLocationGrp VARCHAR(15),@sTripStatus VARCHAR(1);
						SELECT TOP 1 @sTripRid = t.RowID, @sTmpAgentCodeIn = t.wAgentCodeIn, @sTmpStartDateTime = t.wStartDateTime, @sTmpEndDateTime = t.wEndDateTime, @sTmpLocationGrp = t.wLocationGrp,
									 @sTripStatus = t.wStatus,
									 @sTripLocationGrp = t.wLocationGrp
								FROM [dbo].[eTrip] AS t
								WHERE t.RowID = @pTripRid --AND t.wStatus <> 'T'
								ORDER BY t.wCreateDateTime DESC;
						--TripUpdate_ReMappingTripDtl: 新來自Trip的日期範圍/wStatus,不需要更新eAgentActivities,並且step 3 RecordState='U'時,check到不在範圍的,不用報Error, 修改eTripDtl.wStatus='T'

						IF (@pExtFlowAction = 'TripUpdate_ReMappingTripDtl') AND (@sTripStatus = 'T' OR ISNULL(@sTmpLocationGrp,'') <> ISNULL(@sLocationGrp,'') OR @pTripDtlRecordState = 'D')
						BEGIN
							SET @sFlowKey = CONCAT(@sFlowKey, '*S2_2*,');
							SET @sTripDtlRecordState = 'D';
						END
						ELSE IF @sTmpAgentCodeIn <> @pAgentCodeIn
						BEGIN
							SET @sFlowKey = CONCAT(@sFlowKey, '*S2_3*,');
							SET @pErrCode = 10021;
							SET @pErrMsg  = CONCAT(N'Error,AgentCodeIn不一致: 傳入的wAgentCodeIn與從eTrip(RowID=wTripRid)取出的戶口不一致,wTripRid=',@pTripRid,',@pAgentCodeIn=',@pAgentCodeIn,',eTrip.wAgentCodeIn=',@sTmpAgentCodeIn);
							RAISERROR(@pErrMsg, 11, 1);
						END	
						ELSE IF(@sTmpLocationGrp <> @sLocationGrp)
						BEGIN
							SET @sFlowKey = CONCAT(@sFlowKey, '*S2_4*,');
							SET @pErrCode = 10022;
							SET @pErrMsg  = CONCAT(N'Error, Trip LocationGrp不一致:查出來的LocationGrp與從eTrip(RowID=wTripRid)取出的,wTripRid=',@pTripRid,',sLocationGrp=',@sLocationGrp,',eTrip.wLocationGrp=',@sTmpLocationGrp);
							RAISERROR(@pErrMsg, 11, 1);
						END						
						ELSE IF	 @pStartDateTime IS NOT NULL AND ((@sTmpStartDateTime  > @pStartDateTime) OR (@pStartDateTime > @sTmpEndDateTime))
						BEGIN
							SET @sFlowKey = CONCAT(@sFlowKey, '*S2_5*,');
						 --TripUpdate_ReMappingTripDtl: 新來自Trip的日期範圍/wStatus,不需要更新eAgentActivities,並且step 3 RecordState='U'時,check到不在範圍的,不用報Error, 修改eTripDtl.wStatus='T'
							IF @pExtFlowAction = 'TripUpdate_ReMappingTripDtl' AND	@pRecordState = 'U'
							BEGIN
								SET @sFlowKey = CONCAT(@sFlowKey, '*S2_6*,');
								SET @sTripDtlRecordState = 'D';
							END
							ELSE
							BEGIN
								SET @pErrCode = 10023;
								SET @pErrMsg  = CONCAT(N'Error, Trip StartDateTime不一致:@pStartDateTime不在eTrip(RowID=wTripRid)的範圍內,','@pStartDateTime=',@pStartDateTime,',eTrip.wStartDateTime=', @sTmpStartDateTime,',eTrip.wEndDateTime',@sTmpEndDateTime);
								RAISERROR(@pErrMsg, 11, 1);
							END
						END	
						ELSE IF (@pEndDateTime IS NOT NULL AND @sTmpEndDateTime < @pEndDateTime)
						BEGIN
							SET @sFlowKey = CONCAT(@sFlowKey, '*S2_7*,');
							--TripUpdate_ReMappingTripDtl: 新來自Trip的日期範圍/wStatus,不需要更新eAgentActivities,並且step 3 RecordState='U'時,check到不在範圍的,不用報Error, 修改eTripDtl.wStatus='T'
							IF @pExtFlowAction = 'TripUpdate_ReMappingTripDtl' AND	@pRecordState = 'U'
							BEGIN
								SET @sTripDtlRecordState = 'D';
								SET @sFlowKey = CONCAT(@sFlowKey, '*S2_8*,');
							END
							ELSE
							BEGIN
								SET @pErrCode = 10024;
								SET @pErrMsg  = CONCAT(N'Error, Trip EndDateTime不一致:@pEndDateTime不在eTrip(RowID=wTripRid)的範圍內,wTripRid=',@pTripRid,'eTrip.wEndDateTime=', @sTmpEndDateTime,',@pEndDateTime=',@pEndDateTime);
								RAISERROR(@pErrMsg, 11, 1);
							END	
						END


					END	
					ELSE
					BEGIN
						SET @sFlowKey = CONCAT(@sFlowKey, '*S2_9*,');
						SET @sTmpExtFlowStr ='@pTripRid IS  NULL';
						IF EXISTS(SELECT 1 FROM dbo.eTripDtl WHERE wAgentActivitiesRid = @pRtnActivitiesRid AND wStatus = 'A')
						BEGIN
							SELECT @sTripRid = wTripRid ,@sTripDtlRid = RowID FROM dbo.eTripDtl WHERE wAgentActivitiesRid = @pRtnActivitiesRid AND wStatus = 'A';
							SET @sFlowKey = CONCAT(@sFlowKey, '*S2_10*,');
						END
						ELSE	
						BEGIN
							SELECT TOP 1 @sTripRid = t.RowID 
								FROM [dbo].[eTrip] AS t
								WHERE (t.wAgentCodeIn = @pAgentCodeIn) AND 
									(t.wStartDateTime <= @pStartDateTime) AND (@pStartDateTime <=t.wEndDateTime) AND
									(@pEndDateTime IS NULL OR t.wEndDateTime >= @pEndDateTime) AND
									(t.wLocationGrp = @sLocationGrp) AND
									t.wStatus <> 'T' 
									ORDER BY t.wCreateDateTime DESC;--t.wStatus IN('O','A','C');  --wStatus: O/A/C/T O未處理, A處理中,C完成,T停用
							SET @sFlowKey = CONCAT(@sFlowKey, '*S2_11*,');
						END
					END

					SET @pRtnTripRid = @sTripRid;
					SET @sFlowKey = CONCAT(@sFlowKey, '*S2_12*,');

				END
				ELSE
				BEGIN
					--來自OnlyUpdateTripSMSTrace
					SET @sFlowKey = CONCAT(@sFlowKey, '*S2_13*,');
					IF  ISNULL(@pTripRid,0) = 0
				    BEGIN
						SELECT TOP 1 @sTripRid = t.RowID 
								FROM [dbo].[eTrip] AS t
								WHERE (t.wAgentCodeIn = @pAgentCodeIn) AND 
									(t.wStartDateTime <= @pStartDateTime) AND (@pStartDateTime <=t.wEndDateTime) AND
									(@pEndDateTime IS NULL OR t.wEndDateTime >= @pEndDateTime) AND
									(t.wLocationGrp = @sLocationGrp) AND
									t.wStatus <> 'T' 
									ORDER BY t.wCreateDateTime DESC;
					END
					ELSE
					BEGIN
						SET @sTripRid = @pTripRid;
					END

				END

				--FlowLog
			    IF @sIsFlowLog = 'Y'
				BEGIN
					SELECT @sFlowStr = CONCAT(@sRuningIndex,'/',@sRecCount,',@sIsRunStep2( check active etrip)=',@sIsRunStep2,'')
					EXEC [util].[WriteFlowLogStr] @sFlowGuid,@sFlowStr,'SetProcessTripActionFlow_Step2_end'
			    END
			
				/********************************************/
				-- step 3: if yes insert etripdtl
			   /********************************************/
			   IF @sIsFlowLog = 'Y'
			   BEGIN
				   SELECT @sFlowStr =  CONCAT(@sRuningIndex,'/',@sRecCount,',@sIsRunStep3(SetTripDtl)=',@sIsRunStep3,',@pStatus=',@pStatus,',@pRecordState=',@pRecordState,',@sTripRid=',@sTripRid,',@sTripDtlRid=',@sTripDtlRid,',@sTripDtlRecordState=',@sTripDtlRecordState)
				   EXEC [util].[WriteFlowLogStr] @sFlowGuid,@sFlowStr,'SetProcessTripActionFlow_Step3_Start'
			   END

			   SET @sFlowKey = CONCAT(@sFlowKey, '*S3_0*,');
			   IF (@sIsRunStep3 = 1)
			   BEGIN
			   		SET @sFlowKey = CONCAT(@sFlowKey, '*S3_1*,');
				    --eAgentActivities刪除時,要刪除eTripDtl相關的Mapping
				    IF @pStatus = 'T' OR @pRecordState = 'D'
					BEGIN
						SET @sFlowKey = CONCAT(@sFlowKey, '*S3_2*,');
						SET @sTripDtlRecordState='D';
					END

					--找出eTripDtl
					IF ISNULL(@sTripRid,0) <> 0
					BEGIN
						SET @sFlowKey = CONCAT(@sFlowKey, '*S3_3*,');
						SELECT @sOldTripDtl_TripRid = dtl.wTripRid,
							 @sOldTripDtlRid = dtl.RowID,
							@sOldTripDtlStatus = dtl.wStatus 
							FROM [dbo].[eTripDtl] AS dtl INNER JOIN
								#sDs_AgentActivities AS ds ON dtl.wTableName = ds.wTableName AND dtl.wTableRid = ds.wTableRid  
							  WHERE ds.wRowNum = @sRuningIndex  AND dtl.wStatus = 'A'; --AND dtl.wTripRid = @sTripRid
						IF (ISNULL(@sOldTripDtl_TripRid,0) <> ISNULL(@sTripRid,0))
						BEGIN
							SET @sIsChangedTripRid = 'Y';
							SET @sTripDtlRecordState = 'I'; --新增部份
							SET @sTripDtlRid = NULL;  --新增部份
							SET @sFlowKey = CONCAT(@sFlowKey, '*S3_4*,');
						END

					END
					ELSE
					BEGIN
							SELECT @sTripDtlRid = dtl.RowID,
									@sTripDtlStatus = dtl.wStatus 
							FROM [dbo].[eTripDtl] AS dtl INNER JOIN
								#sDs_AgentActivities AS ds ON dtl.wTableName = ds.wTableName AND dtl.wTableRid = ds.wTableRid  
							  WHERE ds.wRowNum = @sRuningIndex  AND dtl.wStatus = 'A' AND dtl.wTripRid = @sTripRid;
							SET @sFlowKey = CONCAT(@sFlowKey, '*S3_5*,');
					END

					--FlowLog
					IF @sIsFlowLog = 'Y'
				    BEGIN
						SELECT @sFlowStr = CONCAT(@sRuningIndex,'/',@sRecCount,',@sIsRunStep3(insert etripdtl)=',@sIsRunStep3,',@sTripRid=',@sTripRid,',@sOldTripDtl_TripRid=',@sOldTripDtl_TripRid,',@sIsChangedTripRid=',@sIsChangedTripRid)
						EXEC [util].[WriteFlowLogStr] @sFlowGuid,@sFlowStr,'SetProcessTripActionFlow_Step3_Start'
					END

					--更新eTripDtl 
					IF ISNULL(@sTripRid,0) <> 0
					BEGIN
						SET @sFlowKey = CONCAT(@sFlowKey, '*S3_6*,');
						--更改wTripRid
						if (@sIsChangedTripRid = 'Y') --
						BEGIN
							SET @sFlowKey = CONCAT(@sFlowKey, '*S3_7*,');
							--DELETE 舊的eTripDtl
							SELECT @sTripDtlXMLStr = 
								 (SELECT dtl.RowID , dtl.wTripRid , dtl.wTableName, dtl.wTableRid, 'T' AS  wStatus, ds.wUpdBy, ds.wUpdDt, dtl.wAgentActivitiesRid ,
									'D'  AS  RecordState, @sFlowGuid AS wFlowGuid
									FROM [dbo].[eTripDtl] AS dtl INNER JOIN
										#sDs_AgentActivities AS ds ON dtl.wTableName = ds.wTableName AND dtl.wTableRid = ds.wTableRid  
										WHERE ds.wRowNum = @sRuningIndex  AND dtl.wStatus = 'A' AND dtl.wTripRid = @sOldTripDtl_TripRid
									FOR XML RAW('Record'),ROOT('DataSet'));

							EXEC [spa].[SetTripDtl]  @sTripDtlXMLStr,@pMainCompNo,@sFlowGuid,0,@pNonceToken,'N', @pErrCode OUTPUT,@pErrMsg OUTPUT

							IF ISNULL(@pErrMsg,'') <> '' 
							BEGIN
								--PRINT(@pErrMsg);
								RAISERROR(@pErrMsg,16,1);
							END

							--新增eTripDtl
							--@sTripDtlRecordState已經在Step 2根據eTrip的Status check有沒需要delete
							SET @sTripDtlRecordState  = (CASE WHEN @sTripDtlRecordState='D' THEN @sTripDtlRecordState ELSE 'I' END);

							SELECT @sTripDtlXMLStr = 
								 (SELECT 0 AS RowID, @sTripRid AS wTripRid, ds.wTableName, ds.wTableRid,'A' AS wStatus, ds.wUpdBy, ds.wUpdDt, @sRowID AS wAgentActivitiesRid,
									@sTripDtlRecordState  AS  RecordState
									FROM #sDs_AgentActivities AS ds  WHERE ds.wRowNum = @sRuningIndex
								FOR XML RAW('Record'),ROOT('DataSet'));
						
							SET @sFlowKey = CONCAT(@sFlowKey, '*S3_8*,');
							DELETE @rtntRipDtlTable;

							INSERT INTO @rtntRipDtlTable
							EXEC [spa].[SetTripDtl]  @sTripDtlXMLStr,@pMainCompNo,@sFlowGuid,0,@pNonceToken,'Y', @pErrCode OUTPUT,@pErrMsg OUTPUT

							SELECT @pRtnTripDtlRid = RowID,@sTripDtlRecordState = RecordState FROM @rtntRipDtlTable;

							IF ISNULL(@pErrMsg,'') <> '' 
							BEGIN
								--PRINT(@pErrMsg);
								RAISERROR(@pErrMsg,16,1);
							END
							
							--IF @sIsFlowLog = 'Y' BEGIN
							--	EXEC [util].[WriteFlowLog] @sFlowGuid, @sTripDtlXMLStr, 'SetProcessTripActionFlow_Step3_SetTripDtl_Changes_Trip',@pErrMsg;
							--END

						END
						ELSE
						BEGIN
							  SET @sFlowKey = CONCAT(@sFlowKey, '*S3_9*,');
							 --有active eTrip
							-- PRINT(N'-有active eTrip')
							 --要更新eTripDtl(條件1.沒有記錄 , 2.eTripDtl.wStatus <> eAgentActivities.wStatus)
							IF (@sTripDtlRid IS NULL OR  @pStatus <> @sTripDtlStatus OR @sTripDtlRecordState='D' OR (@sTripStatus = 'T' AND @sTripDtlStatus <> 'T') OR (@sTripStatus <> 'T' AND @sTripDtlStatus = 'T'))
							BEGIN
								SET @sFlowKey = CONCAT(@sFlowKey, '*S3_10*,');
								SET @sTripDtlRecordState  = (CASE WHEN @sTripDtlRecordState='D' THEN @sTripDtlRecordState  WHEN  @sTripDtlRid IS NULL THEN 'I' ELSE 'U' END) ;

								SELECT @sTripLocationGrp = wLocationGrp FROM dbo.eTrip WHERE RowID = @sTripRid;
								--如果更改LocationGrp,並且eAgentActivities.wLocationGrp與eTrip不一致,則刪
								IF @sTripDtlRecordState <> 'D' AND ISNULL(@sTripRid,0) <> 0 AND ISNULL(@sLocationGrp,'') <> ISNULL(@sTripLocationGrp,'')
								BEGIN
									SET @sFlowKey = CONCAT(@sFlowKey, '*S3_11*,');
									SET @sTripDtlRecordState = 'D';
									--IF @sIsFlowLog = 'Y' BEGIN
									--	EXEC [util].[WriteFlowLog]  @sFlowGuid, '@sTripDtlRecordState = D', 'SetProcessTripActionFlow_Step3_SetTripDtl_d' 
									--END
								END

								--新增時,如果有已經eTripDtl.wStatus="T"的,直接改為A
								IF @sTripDtlRecordState = 'I' AND (EXISTS(SELECT 1  FROM [dbo].[eTripDtl] AS dtl INNER JOIN
													dbo.eTrip AS t ON dtl.wTripRid = t.RowID INNER JOIN
													#sDs_AgentActivities AS ds ON dtl.wTableName = ds.wTableName AND dtl.wTableRid = ds.wTableRid  AND t.wLocationGrp = ds.wLocationGrp
												  WHERE ds.wRowNum = @sRuningIndex AND dtl.wTripRid = @sTripRid )) --AND dtl.wStatus = 'T' 發現有記錄為'A'的情況, Fix
								BEGIN
									SET @sFlowKey = CONCAT(@sFlowKey, '*S3_12*,');
									SET @sTripDtlRecordState = 'U';
									SELECT @sTripDtlRid = dtl.RowID 
											FROM [dbo].[eTripDtl] AS dtl INNER JOIN
													dbo.eTrip AS t ON dtl.wTripRid = t.RowID INNER JOIN
													#sDs_AgentActivities AS ds ON dtl.wTableName = ds.wTableName AND dtl.wTableRid = ds.wTableRid  AND t.wLocationGrp = ds.wLocationGrp
												  WHERE ds.wRowNum = @sRuningIndex AND dtl.wTripRid = @sTripRid ; --AND dtl.wStatus = 'T' 發現有記錄為'A'的情況, Fix
								END

								SELECT @sTripDtlXMLStr = 
								 (SELECT @sTripDtlRid AS RowID, @sTripRid AS wTripRid, ds.wTableName, ds.wTableRid, ds.wStatus, ds.wUpdBy, ds.wUpdDt, @sRowID AS wAgentActivitiesRid,
									@sTripDtlRecordState  AS  RecordState
									FROM #sDs_AgentActivities AS ds  WHERE ds.wRowNum = @sRuningIndex
								FOR XML RAW('Record'),ROOT('DataSet'));

								DELETE @rtntRipDtlTable;
								SET @sFlowKey = CONCAT(@sFlowKey, '*S3_12A*,');

								INSERT INTO @rtntRipDtlTable
								EXEC [spa].[SetTripDtl]  @sTripDtlXMLStr,@pMainCompNo,@sFlowGuid,0,@pNonceToken,'Y', @pErrCode OUTPUT,@pErrMsg OUTPUT

								SELECT @pRtnTripDtlRid = RowID, @sTripDtlRecordState = RecordState FROM @rtntRipDtlTable;

								IF ISNULL(@pErrMsg,'') <> '' 
								BEGIN
									--PRINT(@pErrMsg);
									--EXEC [util].[WriteFlowLog] @sFlowGuid, @sTripDtlXMLStr, 'SetProcessTripActionFlow_Step3_SetTripDtl',@pErrMsg;
									RAISERROR(@pErrMsg,16,1);
								END

							END	
							ELSE
							BEGIN
								SET @sFlowKey = CONCAT(@sFlowKey, '*S3_13*,');
								--For sms處理,避免再新增
								SET @sTripDtlRecordState = 'U';
							END	
						END				
					END
					ELSE IF @sTripRid IS NULL
					BEGIN
						SET @sFlowKey = CONCAT(@sFlowKey, '*S3_14*,');
					  --沒有active eTrip,
					  IF @sTripDtlRid IS NOT NULL
					  BEGIN
					  	SET @sFlowKey = CONCAT(@sFlowKey, '*S3_15*,');
						--刪除eTripDtl
						SET @sTripDtlRecordState = 'D';
						SELECT @sTripDtlXMLStr = 
							 (SELECT @sTripDtlRid AS wRowID, ds.RowID AS wTripRid, ds.wTableName, ds.wTableRid, ds.wStatus, ds.wUpdBy, ds.wUpdDt,
								@sTripDtlRecordState AS  RecordState
								FROM #sDs_AgentActivities AS ds  WHERE ds.wRowNum = @sRuningIndex
							FOR XML RAW('Record'),ROOT('DataSet'));

							SET @pRtnTripDtlRid = @sTripDtlRid;
														
							EXEC [spa].[SetTripDtl]  @sTripDtlXMLStr,@pMainCompNo,@sFlowGuid,0,@pNonceToken,'N', @pErrCode OUTPUT,@pErrMsg OUTPUT;
							
							BEGIN
								--EXEC [util].[WriteFlowLog] @sFlowGuid, @sActivitiesXMLStr, 'SetProcessTripActionFlow_Step3_SetTripDtl_Delete',@pErrMsg;
								RAISERROR(@pErrMsg, 11, 1);
							END
					  END
					END
					ELSE
					BEGIN
						SET @sFlowKey = CONCAT(@sFlowKey, '*S3_16*,');
						--For sms處理,避免再新增
						SET @sTripDtlRecordState = 'U';
					END				
			   END

			   SET @pRtnTripDtlRid = @sTripDtlRid;
				
				IF @sIsFlowLog = 'Y' BEGIN
				   SELECT @sFlowStr =  CONCAT(@sRuningIndex,'/',@sRecCount,',@sIsRunStep3(SetTripDtl)=',@sIsRunStep3,',@pStatus=',@pStatus,',@pRecordState=',@pRecordState,',@sTripRid=',@sTripRid,',@sTripDtlRid=',@sTripDtlRid,',@sTripDtlRecordState=',@sTripDtlRecordState)
				   EXEC [util].[WriteFlowLogStr] @sFlowGuid,@sFlowStr,'SetProcessTripActionFlow_Step3_end'
				END
			    /********************************************/
				--step 4: etripdtl inserted so insert smstrace table
			   /********************************************/
				SET @sFlowKey = CONCAT(@sFlowKey, '*S4_0*,');

				IF(@sIsRunStep4 = 1)
				BEGIN
					SET @sFlowKey = CONCAT(@sFlowKey, '*S4_1*,');
					-- SMSType & InfoType
					IF @pFromType = 'CRM'
					BEGIN										
						SET @sFlowKey = CONCAT(@sFlowKey, '*S4_2*,');
						IF (@pTableName = 'eGift')
						BEGIN
							--CRM那邊的禮遇也需要加SetProcessTripActionFlow,因為需要刷新禮遇的信息 wTableName = 'eGift' 
							SET @sSMSType = ''	
							SET @sInfoType = 'CompInfo';
							SET @sFlowKey = CONCAT(@sFlowKey, '*S4_3*,');
						END
						ELSE	
							BEGIN
							SELECT @sCRMBookingType = eb.wBookingType
	 									FROM [CRM].[dbo].[eBooking] AS eb INNER JOIN 
											 [CRM].[dbo].[eBookingRoom] AS room ON room.wBookingRid = eb.RowID  INNER JOIN
											 #sDs_AgentActivities AS ds ON eb.RowID = ds.wTableRid
										WHERE ds.wRowNum = @sRuningIndex;
							SET @sSMSType = 'UpdateTrip';
							--要根據@sCRMBookingType來判斷,是屬於住還是行,還沒寫整理
							IF (@sCRMBookingType ='ROOM') BEGIN
								SET @sInfoType =  'BookingTripInfo_Stay' 
							END
							ELSE IF(@sCRMBookingType IN ('AIRTICKET','CHK_IN_SVC','PICKUP_SERVICE','FERRY','HELI','PP','TOUR'))
							BEGIN
									SET @sInfoType =   'ROOM';							
							END
							ELSE IF @sCRMBookingType = 'SHOWTICKET'
							BEGIN
								SET @sInfoType = 'BookingTripInfo_Entertainment';
							END
							ELSE IF  @sCRMBookingType = 'RESTAURANT'
							BEGIN
								SET @sInfoType = 'BookingTripInfo_Dine';

							END
							SET @sFlowKey = CONCAT(@sFlowKey, '*S4_4*,');
						END			
					END
					ELSE IF (@pFromType = 'LIMO')
					BEGIN
						SET  @sSMSType = 'UpdateTrip';
						SELECT @sInfoType = 'BookingTripInfo_Travel';
						SET @sFlowKey = CONCAT(@sFlowKey, '*S4_5*,');
					END
					ELSE IF(@pFromType = 'MARY')
					BEGIN
						SET @sFlowKey = CONCAT(@sFlowKey, '*S4_6*,');
						--SMS Type
						IF ISNULL(@pExtSMSType,'') <> ''
						BEGIN
							SET @sSMSType = @pExtSMSType;
						END
						ELSE	
						BEGIN
							SET @sSMSType = '';
							IF @pTableName = 'eCustWinLossTran'
							BEGIN
								SET @sSMSType = 'PlaceIn';
							END
						END	

						--InfoType
						IF ISNULL(@pExtInfoType,'') <> ''
						BEGIN
							SET @sInfoType = @pExtInfoType;
						END
						ELSE
						BEGIN
							SET @sInfoType = '';
							IF @pTableName = 'eCustWinLossTran'
							BEGIN
								SET @sInfoType = 'PlaceInfo';
							END	
							ELSE IF @pTableName = 'eMDContactNotes'
							BEGIN
								SET @sInfoType = 'CurTripMsg';
							END	
						END	

					END

				 /*BookingTripInfo_Trip --->BookingTripInfo_Travel  行
					BookingTripInfo_Happy --->BookingTripInfo_Entertainment  樂
					BookingTripInfo_Food  --->BookingTripInfo_Dine  食
					BookingTripInfo_Shopping      購      新加的
					BookingTripInfo_Stay    住

						wExpCategory:   "DINE" = 食
					"STAY" = 住
					"TRAVEL" = 行
					"SHOPPING" = 購
					"ENTERTAINMENT" = 樂	

					wExpCategory = @sInfoType
				*/
				SET   @sInfoType = CASE WHEN @pExpCategory = 'DINE' THEN 'BookingTripInfo_Dine'
										WHEN  @pExpCategory = 'STAY' THEN 'BookingTripInfo_Stay'
										WHEN  @pExpCategory = 'TRAVEL' THEN 'BookingTripInfo_Travel'
										WHEN  @pExpCategory = 'SHOPPING' THEN 'BookingTripInfo_Shopping'
										WHEN  @pExpCategory = 'ENTERTAINMENT' THEN 'BookingTripInfo_Entertainment'
									ELSE @sInfoType END;
									

					--更改wTripRid SMS
					if (@sIsChangedTripRid = 'Y') --
					BEGIN
							SET @sFlowKey = CONCAT(@sFlowKey, '*S4_7*,');
							--DELETE 舊的eTripDtl
							SELECT @sTripDtlXMLStr = 
								 (SELECT dtl.RowID , dtl.wTripRid , dtl.wTableName, dtl.wTableRid, 'T' AS  wStatus, ds.wUpdBy, ds.wUpdDt, dtl.wAgentActivitiesRid ,
									'D'  AS  RecordState, @sFlowGuid AS wFlowGuid
									FROM [dbo].[eTripDtl] AS dtl INNER JOIN
										#sDs_AgentActivities AS ds ON dtl.wTableName = ds.wTableName AND dtl.wTableRid = ds.wTableRid  
										WHERE ds.wRowNum = @sRuningIndex  AND dtl.wStatus = 'A' AND dtl.wTripRid = @sOldTripDtl_TripRid
									FOR XML RAW('Record'),ROOT('DataSet'));

							--DELETE 舊的eTripDtl SMS
						 	SELECT @sSmsTripXMLStr =
								(SELECT @pAgentCodeIn AS wAgentCodeIn, @pCompNo AS wCompNo,@sOldTripDtl_TripRid AS wTripRid, @sLocationGrp AS wLocationGrp, @sSMSType AS wSMSType,ds.wStartDateTime AS wTravelPeriodFromDt,
											ds.wEndDateTime AS wTravelPeriodToDt,
									@sInfoType AS wInfoType, ds.wUpdBy, ds.wUpdDt  FROM #sDs_AgentActivities AS ds WHERE  ds.wRowNum = @sRuningIndex
								FOR XML RAW('Record'),ROOT('DataSet'));


							SELECT @sSmsTripDtlXMLStr =
							(SELECT ds.wTableName, ds.wTableRid, 'D' AS RecordState FROM #sDs_AgentActivities AS ds WHERE  ds.wRowNum = @sRuningIndex
							FOR XML RAW('Record'),ROOT('DataSet'));

							---2019-02-20 R#56063 停掉SMS這兩個Type, 即SMS_MD_TRIP &  SMS_CUSTWINLOSS_GAMBLERS_TRIP，即停止寫入數據到dbo.eTripSMSTrace
							--EXEC [spa].[SetProcessTripSMSTrace] @sSmsTripXMLStr, @sSmsTripDtlXMLStr,@sFlowGuid,@pTestMode, 'D',@pMainCompNo,'',@sIsFlowLog,@sFlowKey OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;

							IF ISNULL(@pErrMsg,'') <> ''
							BEGIN
								--EXEC [util].[WriteFlowLog] @sFlowGuid, @sSmsTripXMLStr, 'SetProcessTripActionFlow_Step4_SetSMSTrace_TripXML',@pErrMsg;
								RAISERROR(@pErrMsg, 11, 1);
							END		


					END

					SELECT @sSmsTripXMLStr =
					(SELECT @pAgentCodeIn AS wAgentCodeIn, @pCompNo AS wCompNo,@sTripRid AS wTripRid, @sLocationGrp AS wLocationGrp, @sSMSType AS wSMSType,ds.wStartDateTime AS wTravelPeriodFromDt,
								ds.wEndDateTime AS wTravelPeriodToDt,
						@sInfoType AS wInfoType, ds.wUpdBy, ds.wUpdDt  FROM #sDs_AgentActivities AS ds WHERE  ds.wRowNum = @sRuningIndex
					FOR XML RAW('Record'),ROOT('DataSet'));

					SELECT @sSmsTripDtlXMLStr =
					(SELECT ds.wTableName, ds.wTableRid, @sTripDtlRecordState AS RecordState FROM #sDs_AgentActivities AS ds WHERE  ds.wRowNum = @sRuningIndex
					FOR XML RAW('Record'),ROOT('DataSet'));
				
					SET @sFlowKey = CONCAT(@sFlowKey, '*S4_8*,');
					---2019-02-20 R#56063 停掉SMS這兩個Type, 即SMS_MD_TRIP &  SMS_CUSTWINLOSS_GAMBLERS_TRIP，即停止寫入數據到dbo.eTripSMSTrace
					--EXEC [spa].[SetProcessTripSMSTrace] @sSmsTripXMLStr, @sSmsTripDtlXMLStr,@sFlowGuid,@pTestMode, @sTripDtlRecordState,@pMainCompNo,'',@sIsFlowLog,@sFlowKey OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;

					IF ISNULL(@pErrMsg,'') <> ''
					BEGIN
						--EXEC [util].[WriteFlowLog] @sFlowGuid, @sSmsTripXMLStr, 'SetProcessTripActionFlow_Step4_SetSMSTrace_TripXML',@pErrMsg;
						RAISERROR(@pErrMsg, 11, 1);
					END			   
			   	END--End Step4

				IF @sIsFlowLog = 'Y' BEGIN
					SELECT @sFlowStr =  CONCAT(@sRuningIndex,'/',@sRecCount,',@sIsRunStep4(insert smstrace)=',@sIsRunStep4);
				   EXEC [util].[WriteFlowLogStr] @sFlowGuid,@sFlowStr,'SetProcessTripActionFlow_Step4_end'
				END

				SET @sRuningIndex = @sRuningIndex +1;
			END	
		
		SET @sFlowKey = CONCAT(@sFlowKey, '*S5_0*,');
		IF @pTripStatus = 'T' AND @pExtFlowAction = 'TripUpdate_ReMappingTripDtl'
		BEGIN
			SET @sFlowKey = CONCAT(@sFlowKey, '*S5_1*,');
			DECLARE @sTripXMLStr NVARCHAR(MAX);
			SELECT @sTripXMLStr =
								(SELECT a.wAgentCodeIn, a.wTableName,a.wTableRid,a.wFromType,a.wStatus,a.wCreateDateTime,
										a.wStartDateTime,a.wEndDateTime, a.wLocationGrp, null AS wTripRid, a.wUpdBy, a.wUpdDt,a.wExpCategory, 'I' AS RecordState, 
										'TripUpdate_ReMappingTripDtl' AS wExtFlowAction, @sFlowGuid AS wFlowGuid
								     FROM dbo.eAgentActivities AS a INNER JOIN
												  #sDs_AgentActivities ds ON a.RowID = ds.RowID  LEFT JOIN
												 dbo.eTripDtl AS dtl ON a.RowID = dtl.wAgentActivitiesRid AND dtl.wStatus = 'A'
											WHERE dtl.wAgentActivitiesRid IS NULL AND a.wStatus = 'A'						

										FOR XML RAW('Record'),ROOT('DataSet'));

		    EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr, @pMainCompNo, 0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
			IF ISNULL(@pErrMsg,'') <> ''
			BEGIN
				RAISERROR(@pErrMsg, 11, 1);
			END

		END


		EXEC [util].[WriteFlowLog] @sFlowGuid,@sFlowKey,'SetProcessTripActionFlow_FlowKey', @pErrMsg 
			
		EXEC [util].[WriteFlowLog] @sFlowGuid,@sFlowStrAll,'SetProcessTripActionFlow_FlowStrAll', @pErrMsg

		SET @sFlowKey = CONCAT(@sFlowKey, '*SC_A*,');
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			  IF @pTestMode = 1 BEGIN
				ROLLBACK;
				SET @sFlowKey = CONCAT(@sFlowKey, '*SC_B*,');
			  END
			  ELSE BEGIN
				COMMIT;
				SET @sFlowKey = CONCAT(@sFlowKey, '*SC_C*,');
			  END
		END



		IF @pReturnResultSet = 'Y'
		BEGIN
			SELECT RowID
				FROM #sDs_AgentActivities;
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
			--PRINT(@pErrMsg)
			
	        IF @sBeginTranCount = 0  BEGIN
				-- transaction created within this sp
				IF (@xstate = 1 OR @xstate = -1)
				BEGIN
					ROLLBACK;
				END

				-- Write Log
	  			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
				SET @sFlowKey = CONCAT(@sFlowKey, '*S5_2*,');
				EXEC [util].[WriteFlowLog] @sFlowGuid,@sFlowKey,'SetProcessTripActionFlow_FlowKey', @pErrMsg 
			
				EXEC [util].[WriteFlowLog] @sFlowGuid,@sFlowStrAll,'SetProcessTripActionFlow_FlowStrAll', @pErrMsg

			END
			ELSE
			BEGIN
				RAISERROR(@pErrMsg, 16,1)
			END
	      
			
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sDs_AgentActivities') IS NOT NULL 
			DROP TABLE #sDs_AgentActivities
	END
GO
