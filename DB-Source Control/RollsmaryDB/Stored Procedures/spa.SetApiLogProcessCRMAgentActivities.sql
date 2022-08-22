SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
CREATE PROCEDURE [spa].[SetApiLogProcessCRMAgentActivities](
/*
	用于將CRM 的寫到Mary的ApiLog更新到eAgentActivities,eTrip, eTripDtl等table

	DECLARE @pErrorMsg NVARCHAR(50);
	EXEC [spa].[SetApiLogProcessCRMAgentActivities] @pBookingRid=10000000006900, @pBookingType='',@pBookingStatus='', @pTestMode=0,@pReturnResultSet='', @pErrCode='', @pErrorMsg=@pErrorMsg OUTPUT
	SELECT @pErrorMsg AS wResult;
*/
    @pBookingRid  BIGINT, --eBooking.wRowID/  eGift.RowID(@pBookingType = 'eGift')/eContactTranParticipant.RowID
	@pBookingType VARCHAR(30) = '',--eGift/eContactTranParticipant/eComplaint/eAdvice/eBooking.wBookingType 
	@pBookingStatus VARCHAR(10) = '',  --預留,這個暫時不用,直接從crm讀取
	@pTestMode		INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pReturnResultSet  CHAR(1) = 'N',--Y: RETURN, N:Not Return
	@pErrCode		INT OUTPUT,
	@pErrorMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN

	SET NOCOUNT ON;
	-- 2019-04-17：fixed exception Snapshot isolation transaction failed accessing database 'RollsMary_Sync' because snapshot isolation is not allowed in this database
	--IF @@trancount = 0
	--	SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 
	DECLARE @sXMLStr	NVARCHAR(MAX),
			@sFlowGuid  UNIQUEIDENTIFIER = NEWID(),
			@sAgentCodeIn  VARCHAR(14),
			@sFlowLogStr NVARCHAR(MAX),
			@sBookingType  VARCHAR(30),
			@sBookingStatus  VARCHAR(10),
			@sBookingRidExist BIGINT, --check 是否存在記錄
			@sAgentActivitiesStatus  VARCHAR(1) = 'A',--A/T;
			@sStartDateTime	 DATETIME2,--開始時間,
			@sEndDateTime	 DATETIME2,--結束時間
			@sExpCategory	NVARCHAR(20), --消費類型
			@sUpdBy		BIGINT,--更新UpdBy
			@sErrCode  INT
	/*
	  @pBookingType
		1.eGift
		2.eContactTranParticipant
		3.eBooking.wBookingType類型：
		(1) ROOM			（酒店預訂，如果酒店預訂沒有房間，不存在此記錄）
		(2) PP				（私人飛機）
		(3) CHK_IN_SVC		（流動登機）
		(4) PICKUP_SERVICE	（機場貴賓服務）
		(5) AIRTICKET		（飛機票）
		(6) SHOWTICKET		（門票）
		(7) FERRY			（船票）
		(8) HELI			（直升機）
		(9) RESTAURANT		（餐廳）
		(10) LEADING_SERVICE（警察開路）
		(11) TOUR			（導遊服務）

	*/
							
	IF @pBookingType = 'eGift'
	BEGIN
		SELECT @sBookingType = 'eGift', @sBookingRidExist = eg.RowID,@sBookingStatus = eg.wStatus,@sAgentCodeIn = eg.wReqAgentCodeIn, @sStartDateTime = wDate,
			@sUpdBy = eg.wUpdBy
			FROM [CRM].[dbo].[eGift] AS eg 
			WHERE eg.RowID = @pBookingRid;
	END
	ELSE IF(@pBookingType = 'eContactTranParticipant')
	BEGIN
		DECLARE @sContactStatus VARCHAR(20);
		SELECT @sBookingType = 'eContactTranParticipant', @sBookingRidExist = ctp.RowID,@sBookingStatus = ctp.wStatus,@sContactStatus = c.wContactStatus, @sAgentCodeIn = ctp.wAgentCodeIn, @sStartDateTime = CAST(c.wDateFrom AS DATETIME2(0)),
				@sEndDateTime = CAST(c.wDateTo AS DATETIME2(0)),
				@sUpdBy = ctp.wUpdBy
			FROM [CRM].[dbo].[eContactTranParticipant] AS ctp INNER JOIN
			     [CRM].[dbo].[eContactTran] AS c ON ctp.wContactTranRid = c.RowID 
			WHERE ctp.RowID = @pBookingRid;	

		IF @sContactStatus = 'CANCELLED'
		BEGIN
			SET @sBookingStatus = 'T';
		END
	END
	ELSE IF (@pBookingType = 'eComplaint') --OP#16291:API : /ApiSUNMD/v1/GetAgentActivityByDate 針對目前的所有類型資料, 都需要有activityRowid
	BEGIN
		DECLARE @sComplaintStatus VARCHAR(30);

		 SELECT   @sBookingType = @pBookingType,
				  @sBookingRidExist = ec.RowID,
				 @sBookingStatus = ec.wStatus,
				 @sStartDateTime = ec.wTranDt,
				 @sAgentCodeIn = ec.wAgentCodeIn,
				 @sComplaintStatus = wComplaintStatus
            FROM CRM.dbo.eComplaint AS ec;

		IF @sComplaintStatus = 'CANCEL'
		BEGIN
			SET @sBookingStatus = 'T';	
		END
	END
	ELSE IF (@pBookingType = 'eAdvice') --OP#16291
	BEGIN
		DECLARE @sAdviceStatus VARCHAR(20);
		SELECT  @sBookingType = @pBookingType,
				@sBookingRidExist = ec.RowID,
				@sBookingStatus = ec.wStatus,
				@sStartDateTime = ec.wDate,
				@sAgentCodeIn = ec.wAgentCodeIn,
				@sAdviceStatus = wAdviceStatus
            FROM CRM.dbo.eAdvice AS ec;

		IF @sAdviceStatus  IN ('CANCEL', 'REJECT')
		BEGIN
			SET @sBookingStatus = 'T';	
		END
	END
	ELSE
	BEGIN
		SELECT @sBookingType = wBookingType, @sBookingRidExist = eb.RowID,@sAgentCodeIn = eb.wReqAgentCodeIn,
			@sUpdBy = eb.wUpdBy
			FROM [CRM].[dbo].[eBooking] AS eb 
			WHERE eb.RowID = @pBookingRid;
	END

	-- OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉 2018-01-29
	/*
	IF dbo.fnIsMDAgent(@sAgentCodeIn) = 0
	BEGIN
		SET @sFlowLogStr = CONCAT(N'不是市場部的Agent*,不進行Trip處理1',',@sAgentCodeIn=',@sAgentCodeIn);
		EXEC [util].[WriteFlowLog] @sFlowGuid,@sFlowLogStr,'SetApiLogProcessCRMAgentActivities_Begin';
		RAISERROR(@sFlowLogStr,16,1);
	END
	*/

	SET @sFlowLogStr = CONCAT('@pBookingRid=',@pBookingRid,',@sBookingType=',@sBookingType,',@sBookingRidExist=',@sBookingRidExist,',@sAgentCodeIn=',@sAgentCodeIn);
	EXEC [util].[WriteFlowLog] @sFlowGuid,@sFlowLogStr,'SetApiLogProcessCRMAgentActivities_Begin'
	
	IF @sBookingRidExist IS NULL BEGIN
		IF @pBookingType = 'eGift'
		BEGIN
			SET @pErrorMsg = 'Error  Record Not Exist in [CRM].[dbo].[eGift] ';
			RAISERROR(N'Error, Record Not Exist in [CRM].[dbo].[eGift] ',16,1);
		END	
		ELSE
		BEGIN
			SET @pErrorMsg = 'Error  Record Not Exist in [CRM].[dbo].[eBooking] ';
			RAISERROR(N'Error, Record Not Exist in [CRM].[dbo].[eBooking] ',16,1);
		END
	END

		/*	wExpCategory:   "DINE" = 食
				"STAY" = 住
				"TRAVEL" = 行
				"SHOPPING" = 購
				"ENTERTAINMENT" = 樂
				wExpCategory = @sInfoType
	
	*/
	SET @sExpCategory = CASE WHEN @sBookingType = 'RESTAURANT' THEN 'DINE'
							 WHEN @sBookingType = 'ROOM' THEN 'STAY'
							 WHEN @sBookingType IN('PP','PP','CHK_IN_SVC','PICKUP_SERVICE','AIRTICKET','SHOWTICKET','FERRY','HELI','LEADING_SERVICE','TOUR') THEN 'TRAVEL'
							-- WHEN @sBookingType = '' THEN 'SHOPPING'
							-- WHEN @sBookingType = '' THEN 'ENTERTAINMENT'
						 ELSE '' END; 

-- 1.酒店預訂
---2.酒店退房
	IF @sBookingType IN ('ROOM') 
	BEGIN
	/*
		wBookingStatus類型含義：
		(1) P	（處理中，下單）
		(2) CL	（取消）
		(3) UQ	（不達標）
		(4) C	（確認消費，付款）
		(5) RF	（退款）
		(6) CI	（入住）
		(7) CO	（退房）
		(8) ECI	（提前入住）
		(9) LC	（延遲入住）
		(10) ECO（提前退房）
		(11) EX （續房）
	*/
	   SELECT @sBookingStatus = room.wBookingStatus,
	   			@sStartDateTime = room.wStartDate,			-- 入住時間
				@sEndDateTime = room.wEndtDate				-- 退房時間,
	 	FROM [CRM].[dbo].[eBooking] AS eb INNER JOIN [CRM].[dbo].[eBookingRoom] AS room ON room.wBookingRid = eb.RowID
		WHERE eb.RowID = @pBookingRid;

		--Flow Log
	   	SET @sFlowLogStr = CONCAT('@pBookingRid=',@pBookingRid,',@sBookingStatus=',@sBookingStatus,',@sStartDateTime=',@sStartDateTime,',@sEndDateTime=',@sEndDateTime);
		EXEC [util].[WriteFlowLog] @sFlowGuid,@sFlowLogStr,'SetApiLogProcessCRMAgentActivities_ROOM'

		IF @sBookingStatus IN ('CL','RF') 
		BEGIN
			SET @sAgentActivitiesStatus = 'T'; --取消的訂單,要將eAgentActivities.wStatus = 'T',同時,取消eTripDtl Mapping(wStatus = 'T')

		END

	END
	-- 4.飛機票
	/*
		wBookingStatus類型：
		SELECT wCode, CONCAT('（', wTitle, '）'), wDescr FROM dbo.mLookUp WHERE wType = 'AIR_TICKET_STATUS' AND wLangCd = 'zh-TW'
	
		(1) C	(完成)
		(2) CL	(取消)
		(3) CO	(改票中)
		(4) DL	(刪除)
		(5) P	(處理中)
		(6) RF	(已退款)
		(7) UQ	(不達標)
	*/
	ELSE IF @sBookingType = 'AIRTICKET' BEGIN
		
		SELECT
			@sBookingStatus =  air.wBookingStatus,		-- 預訂狀態
			@sStartDateTime = MIN(rout.wTakeOffDt),			-- 出發時間
			@sEndDateTime = MAX(rout.wArrivalDt)			-- 到過時間
		 FROM [CRM].[dbo].[eBooking] AS eb
			INNER JOIN [CRM].[dbo].[eBookingAirTicket] AS air ON air.wBookingRid = eb.RowID
			LEFT JOIN (SELECT * FROM [CRM].[dbo].[eAirTicketRouteDtl] WHERE wType = 'AIRTICKET' AND wStatus = 'A') AS rout ON rout.wTypeRid = air.RowID
			WHERE eb.RowID = @pBookingRid
			GROUP BY air.wBookingRid,air.wBookingStatus;

		
		IF @sBookingStatus IN ('CL','DL','RF') 
		BEGIN
			SET @sAgentActivitiesStatus = 'T'; --取消的訂單,要將eAgentActivities.wStatus = 'T',同時,取消eTripDtl Mapping(wStatus = 'T')

		END
	END


	 -- 5.流動登機
	/*
		wBookingStatus類型：
		SELECT wCode, CONCAT('（', wTitle, '）'), wDescr FROM dbo.mLookUp WHERE wType = 'BOARDING_SERVICE_PASSENGER_STATUS' AND wLangCd = 'zh-TW'
	
		(1) C	(完成)
		(2) CL	(取消)
		(3) P	(處理中)
		(4) RF	(已退款)
		(5) UQ	(不達標)
	*/
	ELSE IF @sBookingType = 'CHK_IN_SVC' BEGIN
		SELECT
			@sBookingStatus = cis.wBookingStatus,		-- 預訂狀態
			@sStartDateTime = cis.wArrivalTimeToG15nG16,	-- 到達G15/G16時間
			@sEndDateTime = NULL 
			FROM [CRM].[dbo].[eBooking] AS eb INNER JOIN 
				[CRM].[dbo].[eBookingCheckInService] AS cis ON cis.wBookingRid = eb.RowID
			WHERE eb.RowID = @pBookingRid;

			IF @sBookingStatus IN ('CL','RF') 
			BEGIN
				SET @sAgentActivitiesStatus = 'T'; --取消的訂單,要將eAgentActivities.wStatus = 'T',同時,取消eTripDtl Mapping(wStatus = 'T')

			END

	END

	-- 6.機場服務
	/*
		wBookingStatus類型：
		SELECT wCode, CONCAT('（', wTitle, '）'), wDescr FROM dbo.mLookUp WHERE wType = 'PICK_UP_SERVICE_STATUS' AND wLangCd = 'zh-TW'
	
		(1) C	(完成)
		(2) CL	(取消)
		(3) P	(處理中)
		(4) RF	(已退款)
		(5) UQ	(不達標)
		(6) DL	(刪除)
	*/
	ELSE IF @sBookingType = 'PICKUP_SERVICE' BEGIN
		SELECT 	@sBookingStatus = ps.wBookingStatus,			-- 預訂狀態
				@sStartDateTime = ps.wApplyDt,				-- 使用時間
				@sEndDateTime = NULL
			FROM [CRM].[dbo].[eBooking] AS eb
			LEFT JOIN [CRM].[dbo].[eBookingPickUpService] AS ps ON ps.wBookingRid = eb.RowID
			WHERE eb.RowID = @pBookingRid;
	END	

	-- 7.門票
	/*
		wBookingStatus類型：
		SELECT wCode, CONCAT('（', wTitle, '）'), wDescr FROM dbo.mLookUp WHERE wType = 'PERFORMANCE_TICKET_STATUS' AND wLangCd = 'zh-TW'
	
		(1) C	(完成)
		(2) CL	(取消)
		(3) DL	(刪除)
		(4) P	(處理中)
		(5) RF	(已退款)
		(6) UQ	(不達標)
	*/
	ELSE IF @sBookingType = 'SHOWTICKET' BEGIN
		SELECT 
			@sBookingStatus = bs.wBookingStatus,			-- 預訂狀態
			@sStartDateTime = bs.wShowDt,				-- 節目時間
			@sEndDateTime = NULL
		 FROM [CRM].[dbo].[eBooking] AS eb INNER JOIN 
			  [CRM].[dbo].[eBookingShow] AS bs ON bs.wBookingRid = eb.RowID
		 WHERE eb.RowID = @pBookingRid;
	END	

	-- 8.船票
	/*
		wBookingStatus類型：
		SELECT wCode, CONCAT('（', wTitle, '）'), wDescr FROM dbo.mLookUp WHERE wType = 'FERRY_STATUS' AND wLangCd = 'zh-TW'
	
		(1) C	(完成)
		(2) CL	(取消)
		(3) DL	(刪除)
		(4) P	(處理中)
		(5) RF	(已退款)
		(6) UQ	(不達標)
	*/
	ELSE IF @sBookingType = 'FERRY' BEGIN
			SELECT @sBookingStatus = bf.wBookingStatus,			-- 預訂狀態
					@sStartDateTime = bf.wDepartDt,				-- 出發時間
					@sEndDateTime = NULL
				FROM [CRM].[dbo].[eBooking] AS eb INNER JOIN 
					[CRM].[dbo].[eBookingFerry] AS bf ON bf.wBookingRid = eb.RowID
				WHERE eb.RowID = @pBookingRid;
	END


	-- 9.直升機
	/*
		wBookingStatus類型：
		SELECT wCode, CONCAT('（', wTitle, '）'), wDescr FROM dbo.mLookUp WHERE wType = 'HELICOPTER_BOOKING_STATUS' AND wLangCd = 'zh-TW'
	
		(1) C	(完成)
		(2) CL	(取消)
		(3) CO	(改票中)
		(4) DL	(刪除)
		(5) P	(處理中)
		(6) RF	(已退款)
		(7) UQ	(不達標)
	*/
	ELSE IF @sBookingType = 'HELI' BEGIN
		SELECT
			@sBookingStatus = heli.wBookingStatus,		-- 預訂狀態 
			@sStartDateTime = heli.wDepartDt,			-- 出發時間
			@sEndDateTime = NULL
			FROM [CRM].[dbo].[eBooking] AS eb INNER JOIN 
				 [CRM].[dbo].[eBookingHeli] AS heli ON heli.wBookingRid = eb.RowID
			WHERE eb.RowID = @pBookingRid;

	END

	-- 10.餐廳
	/*
		wBookingStatus類型：
		SELECT wCode, CONCAT('（', wTitle, '）'), wDescr FROM dbo.mLookUp WHERE wType = 'RESTAURANT_BOOKING_STATUS' AND wLangCd = 'zh-TW'
	
		(1) C	(完成)
		(2) CL	(取消)
		(3) DL	(刪除)
		(3) P	(處理中)
		(4) UQ	(不達標)
	*/
	ELSE IF @sBookingType = 'RESTAURANT' BEGIN
		SELECT @sBookingStatus = br.wBookingStatus,			-- 預訂狀態
				@sStartDateTime =  br.wBookingDt,				-- 預訂時間
				@sEndDateTime = NULL
			FROM [CRM].[dbo].[eBooking] AS eb INNER JOIN 
				[CRM].[dbo].[eBookingRestaurant] AS br ON br.wBookingRid = eb.RowID
			WHERE eb.RowID = @pBookingRid;
	END

	-- 11.私人飛機
	/*
		wBookingStatus類型：
		SELECT wCode, CONCAT('（', wTitle, '）'), wDescr FROM dbo.mLookUp WHERE wType = 'PRIVATE_PLANE_BOOKING_STATUS' AND wLangCd = 'zh-TW'
	
		(1) C	(完成)
		(2) CL	(取消)
		(3) CO	(改票中)
		(4) DL	(刪除)
		(5) P	(處理中)
		(6) RF	(已退款)
		(7) UQ	(不達標)
	*/
	ELSE IF @sBookingType = 'PP' BEGIN
		SELECT @sBookingStatus = pp.wBookingStatus,			-- 預訂狀態
				@sStartDateTime =   rout.wTakeOffDt,			-- 出發時間
				@sEndDateTime = rout.wArrivalDt				-- 到過時間
			FROM [CRM].[dbo].[eBooking] AS eb
			INNER JOIN [CRM].[dbo].[eBookingPrivatePlane] AS pp ON pp.wBookingRid = eb.RowID
			LEFT JOIN [CRM].[dbo].[ePrivatePlaneRouteDtl] AS rout ON rout.wBookingPrivatePlaneRid = pp.RowID
			WHERE eb.RowID = @pBookingRid;
	END

	-- 12.警察開路
	/*
		wBookingStatus類型：
		SELECT wCode, CONCAT('（', wTitle, '）'), wDescr FROM dbo.mLookUp WHERE wType = 'LEADING_SERVICE_STATUS' AND wLangCd = 'zh-TW'
	
		(1) C	(完成)
		(2) CL	(取消)
		(3) DL	(刪除)
		(4) P	(處理中)
		(5) RF	(已退款)
		(6) UQ	(不達標)
	*/
	ELSE IF @sBookingType = 'LEADING_SERVICE' BEGIN
			SELECT 
				@sBookingStatus = lead.wBookingStatus,		-- 預訂狀態
				@sStartDateTime = lead.wStartDt,				-- 使用時間
				@sEndDateTime = NULL
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN [CRM].[dbo].[eBookingLeading] AS lead ON lead.wBookingRid = eb.RowID
				WHERE eb.RowID = @pBookingRid;
	END
	ELSE IF @sBookingType = 'TOUR' BEGIN
		-- TOUR 	（導遊服務） select *  from [CRM].[dbo].[eBookingTourGuide]
		SELECT @sBookingStatus = tour.wBookingStatus,
				@sStartDateTime = tour.wStartDt,
				@sEndDateTime = tour.wEndtDt
			FROM [CRM].[dbo].[eBooking] AS eb
			INNER JOIN [CRM].[dbo].[eBookingTourGuide] AS tour ON tour.wBookingRid = eb.RowID
			WHERE eb.RowID = @pBookingRid;
	END



	IF @sBookingStatus IN ('CL','DL','RF','T') 
	BEGIN
		SET @sAgentActivitiesStatus = 'T'; --取消的訂單,要將eAgentActivities.wStatus = 'T',同時,取消eTripDtl Mapping(wStatus = 'T')

	END
	/*XML Formate:<DataSet><Record RowID="0" wAgentCodeIn="1000010181"  wTableName="eBooking" wTableRid="10000000006807" wFromType="CRM"  wStartDateTime="2017-08-29 10:00" wEndDateTime="2017-08-29" 
					wStatus="A" wCreateDateTime="2017-10-25 9:30" wCreateSrc="demo" wUpdBy="1" wUpdDt="2017-8-28 10:00"  RecordState="I" wCompNo="" wExtFlowAction=""/></DataSet>*/

      --eGift/eContactTranParticipant/eComplaint/eAdvice/eBooking.wBookingType
	SELECT @sXMLStr =
		(SELECT @sAgentCodeIn AS wAgentCodeIn, (CASE WHEN @sBookingType IN('eGift','eContactTranParticipant','eComplaint','eAdvice') THEN @sBookingType  ELSE 'eBooking' END) AS wTableName,@pBookingRid AS wTableRid, 'CRM' AS wFromType, @sStartDateTime AS wStartDateTime, @sEndDateTime AS wEndDateTime,
				@sAgentActivitiesStatus AS wStatus,  CONCAT('SetApiLogProcessCRMAgentActivities_',@sBookingType) AS wCreateSrc,@sUpdBy AS wUpdBy,SYSDATETIME() AS wUpdDt,@sExpCategory AS wExpCategory, 'I' AS RecordState, '0' AS wCompNo, '' AS wExtFlowAction
			--FROM [CRM].[dbo].[eBooking] AS eb 
			--WHERE eb.RowID = @pBookingRid
		FOR XML RAW('Record'),ROOT('DataSet'));

	DECLARE @sGuid UNIQUEIDENTIFIER = NEWID();
     EXEC util.WriteFlowLog @pFlowGuid = @sGuid, -- uniqueidentifier
                            @pContext = @sXMLStr,  -- xml
                            @pCreateSrc = N'SetApiLogProcessCRMAgentActivities', -- nvarchar(100)
                            @pResult = N'',    -- nvarchar(200)
                            @pCreateBy = 0  ;   -- bigint
   IF @sStartDateTime IS NULL
   BEGIN
		SET @pErrCode = '1001'
		SET @pErrorMsg = CONCAT('CRM @sStartDateTime IS NULL ','@pBookingRid=',@pBookingRid, ' @sBookingType=',@sBookingType);
   END 
   ELSE IF ISNULL(@sXMLStr,'') = '' OR LEN(@sXMLStr) = 0
   BEGIN
	  SET @pErrCode = '1002'
	  SET @pErrorMsg =CONCAT('Error @pXML IS NULL @ sp SetApiLogProcessCRMAgentActivities','@pBookingRid=',@pBookingRid, ' @sBookingType=',@sBookingType);
   END
     
	--EXEC
	IF ISNULL(@pErrorMsg,'') = '' 
	BEGIN
		DECLARE @pRtnActivitiesRid BIGINT,
				@pRtnTripRid BIGINT,
				@pRtnTripDtlRid BIGINT
		EXEC [spa].[SetProcessTripActionFlow] @pXML = @sXMLStr,                                   -- xml
											  @pMainCompNo = 0,                               -- int
											  @pTestMode = 0,                                 -- int
											  @pNonceToken = '',                              -- varchar(64)
											  @pReturnResultSet = 'N',                         -- char(1)
											  @pRtnActivitiesRid = @pRtnActivitiesRid OUTPUT, -- bigint
											  @pRtnTripRid = @pRtnTripRid OUTPUT,             -- bigint
											  @pRtnTripDtlRid = @pRtnTripDtlRid OUTPUT,       -- bigint
											  @pErrCode = @pErrCode OUTPUT,                   -- int
											  @pErrMsg = @pErrorMsg OUTPUT ;                    -- nvarchar(200)
	
	END

END
GO
