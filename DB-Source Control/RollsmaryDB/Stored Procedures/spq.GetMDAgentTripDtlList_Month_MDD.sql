SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDAgentTripDtlList_Month_MDD]
( 
	/*
		EXEC [spq].[GetMDAgentTripDtlList_Month_MDD] N'<DataSet>
				<Record RowID="99000000010023" />
				<Record RowID="99000000010024" />
				<Record RowID="99000000010025" /> 
				<Record RowID="99000000010026" />
				 <Record RowID="99000000010027" />
				<Record RowID="99000000010028" />
				<Record RowID="99000000010029" />
				<Record RowID="99000000010030" />
				<Record RowID="99000000010031" />
				<Record RowID="99000000010033" />
			</DataSet>','201709','0001-01-01',10,'',1000000124,'201709',N'<DataSet xmlns=""><Record wFieldName="wGroupType" wType="COMBOBOX" wCondition="EQUAL" wValue="PRODUCT_ROLLING_A"/></DataSet>'
		版面：市場部-->客戶跟進及追蹤-->客戶旅途追蹤-->右邊ListView的旅程內容
	*/
	@pXML				XML ,
	@pYearMth			VARCHAR(6),
	@pCurrDate			DATE,
	@pCompNo			INT,
	@pLineGrp			VARCHAR(50) = '',
	@pUsrRid			BIGINT,
	@pConditionYearMth  VARCHAR(6),
	@pConditionXML		XML,
	@pRole		     VARCHAR(10),
	@pTeamRID			BIGINT
)
AS
BEGIN 
	SET NOCOUNT ON;

	DECLARE @sLocationGrp		VARCHAR(15),
			@sMDAgentListCount	INT,
			@pSpGroupCode		VARCHAR(50),

			@cAgentCodeIn		VARCHAR(14),
			
			@cAgentCodeInCon	VARCHAR(20),
			@cTripTypeCon       VARCHAR(20)

	DECLARE @sTotTable AS TABLE(
		wRowNum		INT,
		wTableName  VARCHAR(30)
	)

	DECLARE @sTempAgentActiviesTable AS TABLE(
		wTripRid	BIGINT,
		wTableName  VARCHAR(30),
		wTableRid	BIGINT,
		wTableType	VARCHAR(30)
	)

	DECLARE @sAgentActiviesTable AS TABLE(
		wRowNum             INT,
		wAgentActiviesRID   BIGINT,
		wTripRid            BIGINT,
		wTableName          VARCHAR(30),
		wTableRid           BIGINT,
		wTableType          VARCHAR(30)
	)

	DECLARE @sTmpAgentList TABLE(
		wUsrRiD BIGINT,
		wRole VARCHAR(10),
		wAgentCodeIn VARCHAR(14)
	)

	DECLARE @sResult AS TABLE (
		wTripRid		BIGINT,
		wDateTime		DATETIME2,
		wLocation		NVARCHAR(100),
		wAgentCodeIn	VARCHAR(14),
		wTableType		VARCHAR(30),
		wTitle1			NVARCHAR(100),       
		wTitle2			NVARCHAR(100),       
		wTitle3			NVARCHAR(100)   
	)
	-- for demo 	
	--SELECT * FROM @sResult RETURN;
	

	CREATE TABLE #sMDAgentList (
		wAgentCodeIn VARCHAR(14)
	);

	DECLARE	@sCount			INT,
			@sIndex			INT,
			@sTableName		VARCHAR(30),
			@sBookingType	VARCHAR(30),
			@sInnerCount	INT,
			@sInnerIndex	INT,
			@sDocHandle		INT


	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eTrip
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sTrip
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (RowID BIGINT)

	/***********************************Search Condition***********************************/
	SELECT * INTO #sCon FROM dbo.fnGetSearchCondition(@pConditionXML) AS fgsc;
	--SELECT * FROM #sCon;

	SELECT @cAgentCodeIn = CAST(sc.wValue AS VARCHAR(14)), @cAgentCodeInCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'UC_AGENT';

	SELECT @pSpGroupCode = CAST(sc.wValue AS VARCHAR(50)) FROM #sCon AS sc WHERE sc.wFieldName = 'wGroupType';
	INSERT INTO #sMDAgentList(wAgentCodeIn) EXEC spq.GetMD_AgentList_DataAnalysisDtl @pUsrRid,@pConditionYearMth,@pLineGrp,@pSpGroupCode,@pRole,@pTeamRID;
	SET @sMDAgentListCount = (SELECT COUNT(smal.wAgentCodeIn) FROM #sMDAgentList smal)

	--獲取User跟進的戶口   (如果是Leader的話，要同時獲取Member的跟進戶口)
	;WITH cteAllTeamMembers AS (
		SELECT RowID, wUsrRID, wRole, wTeamRID, wStatus, wYearMth FROM dbo.eTeamMembers AS etm WITH (nolock)
		UNION ALL
		SELECT RowID, wUsrRID, wRole, wTeamRID, wStatus, wYearMth FROM arch.vwTeamMembers AS vtm WITH (nolock)
	)
	INSERT INTO @sTmpAgentList(wUsrRiD,wRole,wAgentCodeIn)
	SELECT etm.wUsrRID,etm.wRole,maf.wAgentCodeIn
	FROM cteAllTeamMembers etm WITH(NOLOCK)
	INNER JOIN dbo.mAgentFollowDtl mafd WITH(NOLOCK) ON mafd.wUsrRid = etm.wUsrRID
	INNER JOIN dbo.mAgentFollow maf WITH(NOLOCK) ON maf.wOrgRID = mafd.wAgentFollowRid
	INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = maf.wAgentCodeIn
	LEFT JOIN #sMDAgentList mda ON ma.wAgentCodeIn = mda.wAgentCodeIn
	WHERE etm.wTeamRID = @pTeamRID AND
		  ((@pRole = 'MEMBER' AND etm.wUsrRID = @pUsrRid) OR (@pRole = 'VP' OR @pRole = 'DIRECTOR' OR @pRole = 'MANAGER' OR @pRole = 'LEADER')) AND
		  etm.wStatus = 'A' AND
		  etm.wYearMth = '' AND
		  maf.wStatus = 'A' AND
		  maf.wYearMth = '' AND
		  mafd.wUsrRid = etm.wUsrRID AND
		  mafd.wStatus = 'A' AND
		  mafd.wYearMth = '' AND
		  (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp) AND
		  ((@sMDAgentListCount > 0 AND mda.wAgentCodeIn IS NOT NULL) OR (ISNULL(@sMDAgentListCount, 0) = 0 AND ISNULL(@pSpGroupCode, '') = ''))
	GROUP BY etm.wUsrRID,etm.wRole,maf.wAgentCodeIn

	SELECT @sLocationGrp = wLocationGrp
	FROM dbo.mCompany
	WHERE wCompNo = @pCompNo AND 
		  wStatus = 'A'

	INSERT INTO @sAgentActiviesTable(wAgentActiviesRID,wTripRid,wTableName,wTableRid)
	SELECT aa.RowID, td.wTripRid, aa.wTableName, aa.wTableRid
	FROM dbo.eAgentActivities aa WITH(NOLOCK)
	INNER JOIN dbo.eTripDtl td WITH(NOLOCK) ON td.wAgentActivitiesRid = aa.RowID 
	INNER JOIN #sTrip t WITH(NOLOCK) ON t.RowID = td.wTripRid
	WHERE((ISNULL(@pYearMth,'')  <> '' AND ((CONVERT(VARCHAR(6), aa.wStartDateTime, 112) = @pYearMth) OR 
				                            (CONVERT(VARCHAR(6), aa.wEndDateTime, 112) = @pYearMth))) OR
			(ISNULL(@pCurrDate,'')  <> '' AND ((CONVERT(DATE, aa.wStartDateTime) = @pCurrDate) OR 
				                                (CONVERT(DATE, aa.wEndDateTime) = @pCurrDate)))) AND
			aa.wTableName IN ('eBooking','eLimoOrder','eCustWinLossTran') AND
			aa.wStatus = 'A' AND
			td.wStatus = 'A' AND
			ISNULL(t.RowID,0) <> 0

	INSERT INTO @sAgentActiviesTable(wAgentActiviesRID,wTripRid,wTableName,wTableRid)
	SELECT aa.RowID, 0, aa.wTableName, aa.wTableRid
	FROM dbo.eAgentActivities aa WITH(NOLOCK)
	LEFT JOIN dbo.eTripDtl td WITH(NOLOCK) ON td.wAgentActivitiesRid = aa.RowID AND td.wStatus = 'A'
	INNER JOIN @sTmpAgentList tal ON tal.wAgentCodeIn = aa.wAgentCodeIn
	INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON aa.wAgentCodeIn = ma.wAgentCodeIn
	WHERE((ISNULL(@pYearMth,'')  <> '' AND ((CONVERT(VARCHAR(6), aa.wStartDateTime, 112) = @pYearMth) OR 
				                            (CONVERT(VARCHAR(6), aa.wEndDateTime, 112) = @pYearMth))) OR
			(ISNULL(@pCurrDate,'')  <> '' AND ((CONVERT(DATE, aa.wStartDateTime) = @pCurrDate) OR 
				                                (CONVERT(DATE, aa.wEndDateTime) = @pCurrDate)))) AND
			(@pLineGrp = '' OR @pLineGrp IN(ma.wLineGrp,ma.wViewGrp)) AND
			(ISNULL(@cAgentCodeIn,'') = '' OR (aa.wAgentCodeIn = @cAgentCodeIn AND @cAgentCodeInCon = 'EQUAL')) AND
			aa.wLocationGrp = @sLocationGrp AND
			aa.wTableName IN ('eBooking','eLimoOrder','eCustWinLossTran') AND
			aa.wStatus = 'A' AND
			td.RowID IS NULL --在eTripDtl裡面沒有的顯示為“紅色！”

	INSERT INTO @sTotTable (wRowNum,wTableName)
	SELECT ROW_NUMBER() OVER(ORDER BY wTableName),wTableName 
	FROM @sAgentActiviesTable AS atl
	GROUP BY wTableName

	SELECT @sCount = COUNT(0) FROM @sTotTable 


	--获取wTableName,wTableRid,wTableType 保存至 @sTempAgentActiviesTable
	SET @sIndex = 1;
	WHILE @sIndex <= @sCount BEGIN
		
		SELECT  @sTableName = wTableName FROM @sTotTable WHERE wRowNum = @sIndex

		--eBooking 
		IF @sTableName = 'eBooking' BEGIN		
			IF (SELECT COUNT(0) FROM @sTempAgentActiviesTable) > 0 BEGIN
				DELETE @sTempAgentActiviesTable 
			END 
			-- 从eTripDtl 中获取wTableName,wTableRid,保存至 @sTempAgentActiviesTable
			--INSERT INTO @sTempAgentActiviesTable (wTripRid,wTableName,wTableRid)
			--	SELECT dtl.wTripRid,wTableName, wTableRid 
			--	FROM eTripDtl AS dtl 
			--	INNER JOIN #sTrip AS t ON dtl.wTripRid = t.RowID
			--	WHERE wStatus = 'A' AND wTableName = @sTableName
			--	GROUP BY dtl.wTripRid, wTableName,wTableRid
			
			--UPDATE data SET wTableType = eb.wBookingType
			--FROM  @sTempAgentActiviesTable AS data
			--INNER JOIN [CRM].[dbo].[eBooking] AS eb ON data.wTableName = @sTableName AND  eb.RowID = data.wTableRid

			INSERT INTO @sTempAgentActiviesTable (wTripRid,wTableName,wTableRid)
			SELECT aat.wTripRid,aat.wTableName,aat.wTableRid
			FROM @sAgentActiviesTable aat
			WHERE aat.wTableName = @sTableName

			UPDATE data 
			SET wTableType = eb.wBookingType
			FROM  @sTempAgentActiviesTable AS data
			INNER JOIN [CRM].[dbo].[eBooking] AS eb ON data.wTableName = @sTableName AND  eb.RowID = data.wTableRid
             

			--酒店入住（eAgentActivies的酒店只存放一條記錄，但是界面顯示的入住和退房要分開）
			;WITH cteRoomInBooking AS(
				SELECT 
					wTripRid = data.wTripRid,
					wLocation = hotel.wName,				-- 酒店名稱
					wDateTime = room.wStartDate,			-- 入住時間
					wAgentCodeIn = eb.wReqAgentCodeIn,		-- 要求戶口
					wTableType ='ROOMIN',
					wTitle1 = CONCAT('ROOMIN_',ISNULL(hotel.wName,' - ')),
					wTitle2 = CONCAT('ROOMIN_',ISNULL(room.wRoomNo,' - ')),
					wTitle3 = CONCAT('ROOMIN_',ISNULL(p.wCustomer,' - ')) 
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eb.RowID = data.wTableRid AND data.wTableType = eb.wBookingType 
				INNER JOIN [CRM].[dbo].[eBookingRoom] AS room ON data.wTableType = 'ROOM' AND room.wBookingRid = eb.RowID				
				LEFT JOIN [CRM].[dbo].[mHotel] AS hotel ON hotel.RowID = room.wHotelRid
				LEFT JOIN [CRM].[dbo].[mHotelRoom] AS hr ON hr.RowID = room.wHotelRoomRid
				LEFT JOIN (
					SELECT
						a.wRoomBookingRid,
						wCustomer = STUFF(
							(SELECT '， ' + p.wCName
							FROM  [CRM].[dbo].[ePassengerDetails] pd
							INNER JOIN  [CRM].[dbo].[mPerson] p ON pd.wPersonRid = p.RowID
							WHERE pd.wRoomBookingRid = a.wRoomBookingRid
							FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
					FROM  [CRM].[dbo].[ePassengerDetails] AS a
					WHERE a.wRoomBookingRid > 0
					GROUP BY a.wRoomBookingRid
				) AS p ON p.wRoomBookingRid = room.RowID
				WHERE eb.wBookingType = 'ROOM' AND
					  ((ISNULL(@pYearMth,'')  <> '' AND (CONVERT(VARCHAR(6), room.wStartDate, 112) = @pYearMth)) OR
						(ISNULL(@pCurrDate,'')  <> '' AND (CONVERT(DATE, room.wStartDate) = @pCurrDate)))  
			),
			--酒店退房（eAgentActivies的酒店只存放一條記錄，但是界面顯示的入住和退房要分開）
			cteRoomOutBooking AS(
				SELECT		
					wTripRid = data.wTripRid,							
					wLocation = hotel.wName,				-- 酒店名稱
					wDateTime = room.wEndtDate,				-- 退房時間,
					wAgentCodeIn = eb.wReqAgentCodeIn,		-- 要求戶口
					wTableType = 'ROOMOUT',
					wTitle1 =CONCAT('ROOMOUT_',ISNULL(hotel.wName,' - ')),
					wTitle2 = CONCAT('ROOMOUT_',ISNULL(room.wRoomNo,' - ')), -- IIF(ISNULL(room.wRoomNo,'') = '','ROOMOUT_', CONCAT('ROOMOUT_',room.wRoomNo)),
					wTitle3 = CONCAT('ROOMOUT_',ISNULL(p.wCustomer,' - '))	
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eb.RowID = data.wTableRid AND data.wTableType = eb.wBookingType 
				INNER JOIN [CRM].[dbo].[eBookingRoom] AS room ON data.wTableType = 'ROOM' AND room.wBookingRid = eb.RowID
				LEFT JOIN [CRM].[dbo].[mHotel] AS hotel ON hotel.RowID = room.wHotelRid
				LEFT JOIN [CRM].[dbo].[mHotelRoom] AS hr ON hr.RowID = room.wHotelRoomRid
				LEFT JOIN (
					SELECT
						a.wRoomBookingRid,
						wCustomer = STUFF(
							(SELECT '， ' + p.wCName
							FROM  [CRM].[dbo].[ePassengerDetails] pd
							INNER JOIN  [CRM].[dbo].[mPerson] p ON pd.wPersonRid = p.RowID
							WHERE pd.wRoomBookingRid = a.wRoomBookingRid
							FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
					FROM [CRM].[dbo].[ePassengerDetails] AS a
					WHERE a.wRoomBookingRid > 0
					GROUP BY a.wRoomBookingRid
				) AS p ON p.wRoomBookingRid = room.RowID
				WHERE eb.wBookingType = 'ROOM' AND
					  ((ISNULL(@pYearMth,'')  <> '' AND (CONVERT(VARCHAR(6), room.wEndtDate, 112) = @pYearMth)) OR
						(ISNULL(@pCurrDate,'')  <> '' AND (CONVERT(DATE, room.wEndtDate) = @pCurrDate)))  
			),
			--（私人飛機）
			ctePPBooking AS (
				SELECT 
					wTripRid = data.wTripRid,
					wLocation = ap1.wName,			-- 出發機場
					wDateTime = rout.wTakeOffDt,			-- 出發時間					
					wAgentCodeIn = eb.wReqAgentCodeIn,		-- 要求戶口
					wTableType = eb.wBookingType,
					wTitle1 = CONCAT('PP_',IIF(ISNULL(ap1.wName,'') = '',' - ',CONCAT(DATEPART(HOUR,wTakeOffDt),':',DATEPART(MINUTE,wTakeOffDt),' ',ap1.wName,' – Terminal 1 '))) ,
					wTitle2 =  CONCAT('PP_',IIF(ISNULL(ap2.wName,'') = '',' - ',CONCAT(DATEPART(HOUR,wArrivalDt),':',DATEPART(MINUTE,wArrivalDt),' ',ap2.wName,' – Terminal 2 ')))  ,
					wTitle3 =  CONCAT('PP_', ISNULL(p.wCustomer,' - '))
					--wContent =CONCAT(N'<私人飛機> | 起飛地點 :',ap1.wName,N' – Terminal 1 | 到達時間/地點 : ',ap2.wName,N'– Terminal 2 | 客人 : ',p.wCustomer)
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eb.RowID = data.wTableRid AND data.wTableType = eb.wBookingType 
				INNER JOIN [CRM].[dbo].[eBookingPrivatePlane] AS pp ON pp.wBookingRid = eb.RowID
				LEFT JOIN [CRM].[dbo].[ePrivatePlaneRouteDtl] AS rout ON rout.wBookingPrivatePlaneRid = pp.RowID
				LEFT JOIN (SELECT RowID, wCName AS wName FROM [CRM].[dbo].[mAirport]) AS ap1 ON ap1.RowID = rout.wDepartureAirportRid
				LEFT JOIN (SELECT RowID, wCName AS wName FROM [CRM].[dbo].[mAirport]) AS ap2 ON ap2.RowID = rout.wArrivalAirportRid	
				LEFT JOIN(
					SELECT
					a.wBookingRid,
					wCustomer = STUFF(
						(SELECT '， ' + p.wCName
						FROM [CRM].[dbo].[ePassengerDetails] pd
						INNER JOIN [CRM].[dbo].[mPerson] p ON pd.wPersonRid = p.RowID
						WHERE pd.wBookingRid = a.wBookingRid
						FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
					FROM [CRM].[dbo].[ePassengerDetails] AS a
					GROUP BY a.wBookingRid
				) AS p ON p.wBookingRid = eb.RowID
				WHERE eb.wBookingType = 'PP'  	
			),
			-- 流動登機 Content : <登機服務> 
			cteChkInSvc AS (
				SELECT 
					wTripRid = data.wTripRid,
					wLocation = '',
					wDateTime = cis.wArrivalTimeToG15nG16,	-- 到達G15/G16時間
					wAgentCodeIn = eb.wReqAgentCodeIn,		-- 要求戶口	
					wTableType = eb.wBookingType,					
					wTitle1 =  CONCAT('CHKINSVC_', ISNULL(p.wCustomer,' - ')),
					wTitle2 = '',
					wTitle3 = ''
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eb.RowID = data.wTableRid AND data.wTableType = eb.wBookingType 
				INNER JOIN [CRM].[dbo].[eBookingCheckInService] AS cis ON cis.wBookingRid = eb.RowID
				LEFT JOIN(
					SELECT
					a.wBookingRid,
					wCustomer = STUFF(
						(SELECT '， ' + p.wCName
						FROM [CRM].[dbo].[ePassengerDetails] pd
						INNER JOIN [CRM].[dbo].[mPerson] p ON pd.wPersonRid = p.RowID
						WHERE pd.wBookingRid = a.wBookingRid
						FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
					FROM [CRM].[dbo].[ePassengerDetails] AS a
					GROUP BY a.wBookingRid
				) AS p ON p.wBookingRid = eb.RowID
				WHERE eb.wBookingType = 'CHK_IN_SVC'  
			),
			---- 機場服務 
			ctePUpSvc AS (
				SELECT 
					wTripRid = data.wTripRid,
					--wContent = CONCAT(N'<機場接送服務> | 服務 : ',CASE ps.wServiceType WHEN 'PU' THEN N'接機' WHEN 'DO' Then N'送機' WHEN 'EC' THEN N'快速通關' ELSE '' END,N' | 客人 : ',p.wCustomer), 	 -- 服務類型
					wLocation = CASE ps.wServiceType WHEN 'PU' THEN aa.wName ELSE da.wName END,	-- 地點(if 服務 = 接機 then 地點 = 目的地 else 地點 = 出發地）
					wDateTime = ps.wApplyDt,				-- 使用時間					
					wAgentCodeIn = eb.wReqAgentCodeIn,		-- 要求戶口		
					wTableType = eb.wBookingType,							
					wTitle1 =CONCAT('PICKUPSERVICE_',CASE ps.wServiceType WHEN 'PU' THEN N'接機' WHEN 'DO' THEN N'送機' WHEN 'EC' THEN N'快速通關' ELSE ' - ' END) ,
					wTitle2 =CONCAT('PICKUPSERVICE_', CASE ps.wServiceType WHEN 'PU' THEN ISNULL(aa.wName,' - ') ELSE ISNULL(da.wName,' - ') END),	
					wTitle3 =  CONCAT('PICKUPSERVICE_', ISNULL(p.wCustomer,' - ')) 	
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eb.RowID = data.wTableRid AND data.wTableType = eb.wBookingType 
				LEFT JOIN [CRM].[dbo].[eBookingPickUpService] AS ps ON ps.wBookingRid = eb.RowID
				LEFT JOIN ( SELECT RowID,  wCName AS wName FROM [CRM].[dbo].[mAirport]) AS da ON da.RowID =ps.wDepartAirport
				LEFT JOIN ( SELECT RowID, wCName AS wName FROM [CRM].[dbo].[mAirport] ) AS aa ON aa.RowID = ps.wDestination
				LEFT JOIN(
					SELECT
						a.wBookingRid,
						wCustomer = STUFF(
							(SELECT '， ' + p.wCName
							FROM [CRM].[dbo].[ePassengerDetails] pd
							INNER JOIN [CRM].[dbo].[mPerson] p ON pd.wPersonRid = p.RowID
							WHERE pd.wBookingRid = a.wBookingRid
							FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
					FROM [CRM].[dbo].[ePassengerDetails] AS a
					GROUP BY a.wBookingRid
				) AS p ON p.wBookingRid = eb.RowID
				WHERE eb.wBookingType = 'PICKUP_SERVICE'  			
			),
			-- 飛機票 
			cteAirTicket AS (
				SELECT
					wTripRid = data.wTripRid,
					wDateTime = rout.wTakeOffDt,
					wLocation = ap1.wName,			-- 出發機場
					wAgentCodeIn = eb.wReqAgentCodeIn,		-- 要求戶口
					--wContent = CONCAT(N'<飛機> | 起飛地點 : ',ap1.wName,N' – Terminal 1 | 到達時間/地點 : ',ap2.wName,N' – Terminal 2 | 客人 : ',p.wCustomer)
					wTableType = eb.wBookingType,		
					wTitle1 = CONCAT('AIRTICKET_',IIF(ISNULL(ap1.wName,'') = '',' - ',CONCAT(DATEPART(HOUR,rout.wTakeOffDt),':',DATEPART(MINUTE,rout.wTakeOffDt),' ',ap1.wName,' – Terminal 1'))) ,
					wTitle2 =CONCAT('AIRTICKET_',IIF(ISNULL(ap2.wName,'') = '',' - ',CONCAT(DATEPART(HOUR,rout.wArrivalDt),':',DATEPART(MINUTE,rout.wArrivalDt),' ',ap2.wName,' – Terminal 2'))) , --CONCAT('AIRTICKET_',ISNULL(ap2.wName,' - ')),	
					wTitle3 = CONCAT('AIRTICKET_',ISNULL(p.wCustomer, ' - '))  
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eb.RowID = data.wTableRid AND data.wTableType = eb.wBookingType 
				INNER JOIN [CRM].[dbo].[eBookingAirTicket] AS air ON air.wBookingRid = eb.RowID
				LEFT JOIN (SELECT * FROM [CRM].[dbo].[eAirTicketRouteDtl] WHERE wType = 'AIRTICKET' AND wStatus = 'A') AS rout ON rout.wTypeRid = air.RowID
				LEFT JOIN (SELECT RowID, wCName AS wName FROM [CRM].[dbo].[mAirport]) AS ap1 ON ap1.RowID = rout.wDepartureAirportRid
				LEFT JOIN (SELECT RowID, wCName AS wName FROM [CRM].[dbo].[mAirport]) AS ap2 ON ap2.RowID = rout.wArrivalAirportRid 
				LEFT JOIN(
					SELECT
						a.wBookingRid,
						wCustomer = STUFF(
							(SELECT '， ' + p.wCName
							FROM [CRM].[dbo].[ePassengerDetails] pd
							INNER JOIN [CRM].[dbo].[mPerson] p ON pd.wPersonRid = p.RowID
							WHERE pd.wBookingRid = a.wBookingRid
							FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
					FROM [CRM].[dbo].[ePassengerDetails] AS a
					GROUP BY a.wBookingRid
				) AS p ON p.wBookingRid = eb.RowID		
				WHERE eb.wBookingType = 'AIRTICKET'	 							
			),
			-- 門票
			 cteShowTicket AS (
				SELECT
					wTripRid = data.wTripRid,
					wLocation = '',			
					wDateTime = bs.wShowDt,						-- 節目時間
					wAgentCodeIn = eb.wReqAgentCodeIn,		-- 要求戶口	
					wTableType = eb.wBookingType,		
					--wContent = CONCAT(N'<門票預訂> | 節目 : ',ms.wName),					-- 節目名稱
					wTitle1 = CONCAT('SHOWTICKET_',ISNULL(ms.wName,' - ')),	-- 節目名稱
					wTitle2 = '',
					wTitle3 = ''
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eb.RowID = data.wTableRid AND data.wTableType = eb.wBookingType 
				INNER JOIN [CRM].[dbo].[eBookingShow] AS bs ON bs.wBookingRid = eb.RowID
				LEFT JOIN [CRM].[dbo].[mShow] AS ms ON ms.RowID = bs.wShowRid
				WHERE eb.wBookingType = 'SHOWTICKET'  		 
			 ),
			 -- 船票
			 cteFerry AS (
				SELECT
					wTripRid = data.wTripRid,
					wLocation = '',
					--wContent = CONCAT(N'<船票預訂> | 路線 : ',rout.wRouteTitle) ,				-- 航線
					wDateTime = bf.wDepartDt,				-- 出發時間
					wAgentCodeIn = eb.wReqAgentCodeIn,		-- 要求戶口
					wTableType = eb.wBookingType,	
					wTitle1 = CONCAT('FERRY_',ISNULL(rout.wRouteTitle, ' - ')) ,		
					wTitle2 = '',
					wTitle3 = ''
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eb.RowID = data.wTableRid AND data.wTableType = eb.wBookingType 
				INNER JOIN [CRM].[dbo].[eBookingFerry] AS bf ON bf.wBookingRid = eb.RowID
				LEFT JOIN (
					SELECT   
						RowId = mr.RowID ,
						wRouteTitle = CASE WHEN wIsTwoWay = 'Y' THEN lpFrom.wTitle + '<->' + lpTo.wTitle ELSE lpFrom.wTitle + '->' + lpTo.wTitle END
					FROM  [CRM].[dbo].[mRoute] mr					
					INNER JOIN [CRM].[dbo].[mLookUp] lpFrom ON lpFrom.wCode = mr.wRouteFrom AND lpFrom.wLangCd = 'zh-TW' AND mr.wVehicle = 'FERRY' AND lpFrom.wType = 'FERRY_ROUTE_LOCATION'
					INNER JOIN [CRM].[dbo].[mLookUp] lpTo ON lpTo.wCode = mr.wRouteTo AND lpTo.wLangCd = 'zh-TW' AND (mr.wVehicle = 'FERRY' AND lpTo.wType = 'FERRY_ROUTE_LOCATION')
					WHERE mr.wStatus = 'A'
				) rout ON rout.RowId = bf.wRouteRid
				WHERE eb.wBookingType = 'FERRY'	 	 
			 ),
			 -- 直升機
			 cteHeli AS (
				SELECT
					wTripRid = data.wTripRid,
					wLocation = '',			
					wDateTime = heli.wDepartDt,			-- 出發時間
					wAgentCodeIn = eb.wReqAgentCodeIn,		-- 要求戶口
					wTableType = eb.wBookingType,
					--wContent = CONCAT(N'<直昇機預訂> | 路線 : ',rout.wRouteTitle) ,				-- 航線
					wTitle1 = CONCAT('HELI_',ISNULL(rout.wRouteTitle,' - ')) ,
					wTitle2 = '',
					wTitle3 = ''
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eb.RowID = data.wTableRid AND data.wTableType = eb.wBookingType 
				INNER JOIN [CRM].[dbo].[eBookingHeli] AS heli ON heli.wBookingRid = eb.RowID
				LEFT JOIN (
					SELECT  
						RowId = mr.RowID ,
						wRouteTitle = CASE WHEN wIsTwoWay = 'Y' THEN lpFrom.wTitle + '<->' + lpTo.wTitle ELSE lpFrom.wTitle + '->' + lpTo.wTitle END
					FROM [CRM].[dbo].[mRoute] AS mr
					INNER JOIN [CRM].[dbo].[mLookUp] AS lpFrom ON lpFrom.wCode = mr.wRouteFrom AND lpFrom.wLangCd = 'zh-TW' AND mr.wVehicle = 'HELI' AND lpFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
					INNER JOIN [CRM].[dbo].[mLookUp] AS lpTo ON lpTo.wCode = mr.wRouteTo AND lpTo.wLangCd = 'zh-TW' AND mr.wVehicle = 'HELI' AND lpTo.wType = 'HELICOPTER_ROUTE_LOCATION'
					WHERE mr.wStatus = 'A'
				) AS rout ON rout.RowId = heli.wRouteRid
				WHERE eb.wBookingType = 'HELI'  	
			 
			 ),
			 ---- 警察開路
			 cteLeadingSvc AS (
				SELECT
					wTripRid = data.wTripRid,
					wLocation = region.wTitle,				-- 地點
					wDateTime = lead.wStartDt,				-- 使用時間
					wAgentCodeIn = eb.wReqAgentCodeIn,		-- 要求戶口
					--wContent = CONCAT(N'<警察開路> | 客人 : ',p.wCustomer)
					wTableType = eb.wBookingType,
					wTitle1 = CONCAT('LEADINGSERVICE_',ISNULL(region.wTitle,' - ')) ,
					wTitle2 =CONCAT('LEADINGSERVICE_',ISNULL( p.wCustomer,' - ')),
					wTitle3 = ''
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eb.RowID = data.wTableRid AND data.wTableType = eb.wBookingType 
				INNER JOIN [CRM].[dbo].[eBookingLeading] AS lead ON lead.wBookingRid = eb.RowID
				LEFT JOIN [CRM].[dbo].[mLookUp] AS region ON region.wCode = lead.wRegion AND wType = 'REGION' AND wLangCd = 'zh-TW'
				LEFT JOIN(
					SELECT
						a.wBookingRid,
						wCustomer = STUFF(
							(SELECT '， ' + p.wCName
							FROM [CRM].[dbo].[ePassengerDetails] pd
							INNER JOIN [CRM].[dbo].[mPerson] p ON pd.wPersonRid = p.RowID
							WHERE pd.wBookingRid = a.wBookingRid
							FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
					FROM [CRM].[dbo].[ePassengerDetails] AS a
					GROUP BY a.wBookingRid
				) AS p ON p.wBookingRid = eb.RowID
				WHERE eb.wBookingType = 'LEADING_SERVICE'  			 		 
			 ),
			 --餐厅
			 cteRestaurant AS (
				SELECT
					wTripRid = data.wTripRid,
					wLocation = mr.wName,					-- 餐廳名稱
					wDateTime = br.wBookingDt,				-- 預訂時間
					wAgentCodeIn = eb.wReqAgentCodeIn,		-- 要求戶口
					--wContent = CONCAT(N'<餐廳預訂> | 餐廳 : mr.wName',' | 人數 : ',br.wNoOfPpl)
					wTableType = eb.wBookingType,
					wTitle1 = CONCAT('RESTAURANT_',ISNULL(mr.wName,'')),
					wTitle2 = CONCAT('RESTAURANT_',ISNULL(CONVERT( NVARCHAR(100),br.wNoOfPpl),' - ')),
					wTitle3 = ''
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eb.RowID = data.wTableRid AND data.wTableType = eb.wBookingType 
				INNER JOIN [CRM].[dbo].[eBookingRestaurant] AS br ON br.wBookingRid = eb.RowID
				LEFT JOIN [CRM].[dbo].[mRestaurant] AS mr ON mr.RowID = br.wRestaurantRid
				WHERE eb.wBookingType = 'RESTAURANT'  	 
			 ),
			 --導遊服務
			 cteTour AS (
				SELECT
					wTripRid = data.wTripRid,
					wLocation = region.wTitle,				-- 地點
					wDateTime = tour.wStartDt,				-- 使用時間
					wAgentCodeIn = eb.wReqAgentCodeIn,		-- 要求戶口
					wTableType = eb.wBookingType,
					wTitle1 = CONCAT( 'TOUR_',ISNULL(region.wTitle,' - ')),	
					wTitle2 = CONCAT( 'TOUR_',ISNULL( p.wCustomer,' - ')),
					wTitle3 = ''
					--wContent = CONCAT(N'<導遊服務> | 客人 : ',p.wCustomer)
				FROM [CRM].[dbo].[eBooking] AS eb
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eb.RowID = data.wTableRid AND data.wTableType = eb.wBookingType 
				INNER JOIN [CRM].[dbo].[eBookingTourGuide] AS tour ON tour.wBookingRid = eb.RowID
				LEFT JOIN [CRM].[dbo].[mLookUp] AS region ON  region.wCode = tour.wRegion AND wType = 'REGION' AND wLangCd = 'zh-TW'
				LEFT JOIN(
					SELECT
						a.wBookingRid,
						wCustomer = STUFF(
							(SELECT '， ' + p.wCName
							FROM [CRM].[dbo].[ePassengerDetails] pd
							INNER JOIN [CRM].[dbo].[mPerson] p ON pd.wPersonRid = p.RowID
							WHERE pd.wBookingRid = a.wBookingRid
							FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
					FROM [CRM].[dbo].[ePassengerDetails] AS a
					GROUP BY a.wBookingRid
				) AS p ON p.wBookingRid = eb.RowID
				WHERE eb.wBookingType = 'TOUR' 
			 
			 )

			 INSERT INTO @sResult (wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3)
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3 FROM cteRoomInBooking		
				 UNION ALL		 
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3 FROM cteRoomOutBooking
				 UNION ALL
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3 FROM ctePPBooking
				 UNION ALL
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3  FROM cteChkInSvc
				 UNION ALL
				  SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3  FROM ctePUpSvc
				 UNION ALL
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3  FROM cteAirTicket
				 UNION ALL
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3  FROM cteShowTicket
				 UNION ALL
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3  FROM cteFerry
				 UNION ALL
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3  FROM cteHeli
				 UNION ALL
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3  FROM cteLeadingSvc
				 UNION ALL
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3  FROM cteRestaurant
				 UNION ALL
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3  FROM cteTour
			

		END

		IF @sTableName = 'eLimoOrder' BEGIN				
			IF (SELECT COUNT(0) FROM @sTempAgentActiviesTable) > 0 BEGIN
				DELETE @sTempAgentActiviesTable 
			END 
			-- 从eTripDtl 中获取wTableName,wTableRid,保存至 @sTempAgentActiviesTable
			--INSERT INTO @sTempAgentActiviesTable (wTripRid,wTableName,wTableRid)
			--	SELECT dtl.wTripRid,wTableName, wTableRid 
			--	FROM eTripDtl AS dtl 
			--	INNER JOIN #sTrip AS t ON dtl.wTripRid = t.RowID
			--	WHERE wStatus = 'A' AND wTableName = @sTableName
			--	GROUP BY dtl.wTripRid, wTableName,wTableRid

			INSERT INTO @sTempAgentActiviesTable (wTripRid,wTableName,wTableRid)
			SELECT aat.wTripRid,aat.wTableName,aat.wTableRid
			FROM @sAgentActiviesTable aat
			WHERE aat.wTableName = @sTableName
			
			;WITH cteTrain AS (
				SELECT DISTINCT
						wTripRid = data.wTripRid,
						wLocation = REPLACE(STUFF((SELECT ',' + tol.wCheckpointTitle  FROM dbo.eLimoOrderDtl tol WHERE tol.wLimoOrderRid = data.wTableRid FOR XML PATH('')),1,1,''),',',' > '),		-- 地點
						wDateTime = eto.wServiceTime,				-- 預訂時間
						wAgentCodeIn = eto.wAgentCodeIn,		-- 要求戶口
						wTableType ='ETRAINOP',
						wTitle1 = CONCAT('ETRAINOP_', REPLACE(STUFF((SELECT ',' + tol.wCheckpointTitle  FROM dbo.eLimoOrderDtl tol WHERE tol.wLimoOrderRid = data.wTableRid FOR XML PATH('')),1,1,''),',',' > ')),
						wTitle2 = CONCAT('ETRAINOP_',ISNULL(CONVERT( NVARCHAR(100),eto.wPassengerLst),' - ')),
						wTitle3 =  CONCAT('ETRAINOP_',ISNULL(CONVERT( NVARCHAR(100),eto.wNumPassengers),' - '))
				FROM dbo.eLimoOrder AS eto
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND eto.RowID = data.wTableRid 
				LEFT JOIN dbo.eLimoOrderDtl AS etol ON etol.wLimoOrderRid = eto.RowID			
			)
			 INSERT INTO @sResult (wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3)
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3 FROM cteTrain		
		END

		IF @sTableName = 'eCustWinLossTran' BEGIN
			IF (SELECT COUNT(0) FROM @sTempAgentActiviesTable) > 0 BEGIN
				DELETE @sTempAgentActiviesTable 
			END 

			--INSERT INTO @sTempAgentActiviesTable (wTripRid,wTableName,wTableRid)
			--SELECT dtl.wTripRid,wTableName, wTableRid 
			--FROM eTripDtl AS dtl 
			--INNER JOIN #sTrip AS t ON dtl.wTripRid = t.RowID
			--WHERE wStatus = 'A' AND wTableName = @sTableName
			--GROUP BY dtl.wTripRid, wTableName,wTableRid

			INSERT INTO @sTempAgentActiviesTable (wTripRid,wTableName,wTableRid)
			SELECT aat.wTripRid,aat.wTableName,aat.wTableRid
			FROM @sAgentActiviesTable aat
			WHERE aat.wTableName = @sTableName

			;WITH cteCustWinLossTran AS (
				SELECT DISTINCT
						wTripRid = data.wTripRid,
						wLocation = c.wCName,		-- 地點
						wDateTime = cwlt.wStartTime,				-- 入場時間
						wAgentCodeIn = rt.wAgentCodeIn,		-- 戶口
						wTableType ='CUSTWINLOSSTRAN',
						wTitle1 = CONCAT('CUSTWINLOSSTRAN_', c.wCName),
						wTitle2 = CONCAT('CUSTWINLOSSTRAN_',CONCAT(IIF(ISNULL(cwlt.wCustName,'') = '',cwlt.wCustName,cwlt.wCustName),'(',mc.wNickName,')')),--eCustWinLossTran沒有wNickName，直接用wCustName
						wTitle3 = CONCAT('CUSTWINLOSSTRAN_',CONCAT('[',CASE WHEN ISNULL(rt.wShowType,'A') IN('A','B') THEN ISNULL(rt.wShowType,'A')
																			WHEN ISNULL(rt.wShowType,'A')='BX' THEN N'偷' END,
																	   CASE WHEN ISNULL(rt.wTelbSessionID,'')!='' THEN N',電' END,
																	   CASE	WHEN ISNULL(rt.wRefNoOperate,'')!= '' THEN N',營' END,
																    ']')) --數類
				FROM dbo.eCustWinLossTran AS cwlt
				INNER JOIN dbo.eRollTran AS rt ON rt.wTranNo = cwlt.wRollTranNo
				INNER JOIN @sTempAgentActiviesTable AS data ON data.wTableName = @sTableName AND cwlt.RowID = data.wTableRid
				LEFT JOIN dbo.mCustomer mc ON mc.RowID = cwlt.wCustomerRid
				LEFT JOIN dbo.mCompany c ON c.wCompNo = cwlt.wCompNo 	
			)
			 INSERT INTO @sResult (wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3)
				 SELECT wTripRid,wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3 FROM cteCustWinLossTran		
		END

		SET @sIndex = @sIndex + 1;
	END



	SELECT wTripRid, wLocation,wDateTime,wAgentCodeIn,wTableType,wTitle1,wTitle2,wTitle3 FROM @sResult;

	IF OBJECT_ID('tempdb..#sTrip') IS NOT NULL
		DROP TABLE #sTrip
	IF OBJECT_ID('tempdb..#sCon') IS NOT NULL
		DROP TABLE #sCon
	IF OBJECT_ID('tempdb..#sMDAgentList') IS NOT NULL
		DROP TABLE #sMDAgentList

END




GO
