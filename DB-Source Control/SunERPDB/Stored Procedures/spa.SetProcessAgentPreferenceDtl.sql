SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessAgentPreferenceDtl]
(
	    @pAgentCodeIn				VARCHAR(14)='1000010180',
		@pProcessCode				VARCHAR(50)='eGift',
		@pErrCode					INT = 0  OUTPUT,
		@pErrMsg					NVARCHAR(200)  OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sNow DATETIME2(7) = dbo.fnUTC8Now()
		

	DECLARE 
		@sRowID BIGINT,
		@sCrtTimestamp DATETIME2(7),
		@sAgentCodeIn VARCHAR(14),
		@sRefTable VARCHAR(50),
		@sRefRID BIGINT,
		@sPreferenceRID BIGINT,
		@sAgentPreferenceDtlJson NVARCHAR(MAX),
		@sPreferenceTranJson NVARCHAR(MAX),
		@sBaseJson NVARCHAR(MAX)= N'[{"TestMode":1,"NonceToken":""}]';
 
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
        DROP TABLE #tmpCurrRate;

	IF OBJECT_ID('tempdb..#tmpSetAgentPreferenceDtl') IS NOT NULL
        DROP TABLE #tmpSetAgentPreferenceDtl;
				 
	IF OBJECT_ID('tempdb..#DataSet_SetPreferenceTran') IS NOT NULL
        DROP TABLE #DataSet_SetPreferenceTran;

	IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
        DROP TABLE #sAgentGrouping;

   IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
        DROP TABLE #sCurrRate;
		/* For dbml
		SELECT CAST(1 AS bigint) RowID
		RETURN;
		*/

	CREATE TABLE #DataSet_SetPreferenceTran(
			RowNum INT,
			[RowID] [bigint] NOT NULL,
			[RefTable] [varchar] (50) NOT NULL,
			[RefRid] [bigint] NOT NULL,
			[PreferenceRID] [bigint] NOT NULL,
			[PreferenceType] [varchar] (50) NOT NULL,
			[IsLike] [char] (1)  NOT NULL,
			[IsOther] [char] (1)  NOT NULL,
			[RecValue] [nvarchar] (50)  NOT NULL,
			[RecValueNum] [numeric] (22, 6) NOT NULL,
			[Remark] [nvarchar] (200) NOT NULL,
			[RecStatus] [char] (1)NOT NULL,
			[SysPage] [varchar] (50)  NOT NULL,
			[UpdBy] [bigint] NOT NULL,
			[UpdDT] [datetime2] NOT NULL,
			UUID VARCHAR(30) NOT NULL,
			DeptCode VARCHAR(20) NOT NULL,
			RecordState VARCHAR(1)
	)

		 CREATE TABLE #sAgentGrouping
		(
			wAgentCodeIn    VARCHAR(14) NOT NULL,
			wLvlAgentCodeIn VARCHAR(14) NOT NULL UNIQUE (
															wAgentCodeIn,
															wLvlAgentCodeIn
														)
		);
		CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping
		ON #sAgentGrouping (wAgentCodeIn);

		  INSERT INTO #sAgentGrouping
		(
			wAgentCodeIn,
			wLvlAgentCodeIn
		)
		SELECT al.wAgentCodeIn,
			   al.wAgentCodeIn
		FROM RollsMary.dbo.mAgentLevel AS al
		WHERE al.wExpireYearMth = ''
			  AND
			  (
				  @pAgentCodeIn = ''
				  OR al.wAgentCodeIn = @pAgentCodeIn
			  )
		GROUP BY al.wAgentCodeIn
		ORDER BY al.wAgentCodeIn;



		CREATE TABLE #tmpSetAgentPreferenceDtl (
			wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
			[RowID] [bigint] NOT NULL ,
			[RefRid] [bigint] NOT NULL,
			[RefTable] [varchar] (20) NOT NULL,
			[RecStatus] [varchar] (1)  NOT NULL,
			[RecSystemType] [varchar] (50)  NOT NULL,
			RecCode  [varchar] (50)  NOT NULL,
			[RecDataType] [varchar] (20) NOT NULL,
			[RecString] [nvarchar] (4000)  NOT NULL,
			[RecTimestamp] [datetime2] NULL,
			[RecNumeric] [numeric] (22, 6) NOT NULL,
			[RecRemark] [nvarchar] (4000)  NOT NULL,
			[UpdDt] [datetime2] NOT NULL,
			RecordState varchar(1) NOT null
		);
				
 
 		DECLARE  @sSetAgentPreferenceDtl TABLE (
			RowNum BIGINT IDENTITY(1,1),
			[RowID] [bigint] NOT NULL ,
			[RefRid] [bigint] NOT NULL,
			[RefTable] [varchar] (20) NOT NULL,
			[RecStatus] [varchar] (1)  NOT NULL,
			[RecSystemType] [varchar] (50)  NOT NULL,
			RecCode  [varchar] (50)  NOT NULL,
			[RecDataType] [varchar] (20) NOT NULL,
			[RecString] [nvarchar] (4000)  NOT NULL,
			[RecTimestamp] [datetime2] NULL,
			[RecNumeric] [numeric] (22, 6) NOT NULL,
			[RecRemark] [nvarchar] (4000)  NOT NULL,
			[UpdDt] [datetime2] NOT NULL,
			RecordState varchar(1) NOT null
		);
				

		
			DECLARE @sDataSet_SetPreferenceTran  TABLE
			(	RowNum BIGINT IDENTITY(1,1),
				[RowID] [bigint]  ,
				[RefTable] [varchar] (50)  ,
				[RefRid] [bigint],
				[PreferenceRID] [bigint] ,
				[PreferenceType] [varchar] (50) ,
				[IsLike] [char] (1)  ,
				[IsOther] [char] (1) ,
				[RecValue] [nvarchar] (50) ,
				[RecValueNum] [numeric] (22, 6) ,
				[Remark] [nvarchar] (200) ,
				[RecStatus] [char] (1) ,
				[SysPage] [varchar] (50),
				[UpdBy] [bigint] ,
				[UpdDT] [datetime2] ,
				DeptCode VARCHAR(20),		
				RecordState VARCHAR(1)
			);
			

		CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	SELECT * FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '')		   


	   SELECT wToCurr AS wCurrCode,
           wCurr AS wToCurrCode,
           1 / ISNULL(wFxRate, 1) AS wFxRate,
           'D' AS wRateType
    INTO #sCurrRate
    FROM RollsMary.dbo.fnGetCurrListByDate('HKD', '', @sNow);


		
	DECLARE @sLangCd VARCHAR(10) = 'zh-TW'


	SET @sRowID = 0;

	BEGIN TRY
	
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
			
			BEGIN --消費模式
			 
			BEGIN 	--太陽行程交易次數/金額
			PRINT N'太陽行程交易次數/金額'





		   IF @pProcessCode='eBooking' BEGIN
			

			DECLARE @SunTripPreferenceRID BIGINT = (SELECT TOP 1 RowID FROM dbo.PreferenceSetting WHERE RecStatus='A' AND CName=N'太陽行程交易次數/金額')


			;WITH cteBookingDetail AS(
				SELECT  eb.wBookingType,
						eb.wReqAgentCodeIn,
						br.wTotalAmount,
						br.wCurrCode
				FROM CRM.dbo.eBookingRoom AS br
				INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid AND br.wStatus = 'A'
				INNER JOIN crm.dbo.mLookUp ml ON br.wPaymentMethod =ml.wType AND ml.wType ='PAYMENT_TYPE' AND ml.wCode IN ('ST-AP','ST-BT','ST-CASH','ST-CC','ST-WC')
				WHERE eb.wReqAgentCodeIn=@pAgentCodeIn
				UNION ALL                
				SELECT  eb.wBookingType,
						eb.wReqAgentCodeIn,
						ebs.wTotalAmt  AS wTotalAmount,
						ebs.wCurrCode
				FROM crm.dbo.eBookingShow ebs
				INNER JOIN crm.dbo.eBooking eb ON eb.RowID=ebs.wBookingRid
				INNER JOIN crm.dbo.mLookUp ml ON ebs.wPaymentMethod =ml.wType AND ml.wType ='PAYMENT_TYPE' AND ml.wCode IN ('ST-AP','ST-BT','ST-CASH','ST-CC','ST-WC')
				WHERE eb.wReqAgentCodeIn=@pAgentCodeIn
				UNION ALL                
				SELECT  eb.wBookingType,
						eb.wReqAgentCodeIn,
						ebhi.wTotalAmt  AS wTotalAmount,
						ebhi.wCurrCode
				FROM  crm.dbo.eBookingHeli ebhi
					INNER JOIN crm.dbo.eBooking eb ON eb.RowID=ebhi.wBookingRid
				INNER JOIN crm.dbo.mLookUp ml ON ebhi.wPaymentMethod =ml.wType AND ml.wType ='PAYMENT_TYPE' AND ml.wCode IN ('ST-AP','ST-BT','ST-CASH','ST-CC','ST-WC')
				WHERE eb.wReqAgentCodeIn=@pAgentCodeIn
				UNION ALL                
				SELECT  eb.wBookingType,
						eb.wReqAgentCodeIn,
						bat.wTotalAmt  AS wTotalAmount,
						bat.wCurrCode
				FROM CRM.dbo.eBookingAirTicket  bat
				 INNER JOIN CRM.dbo.eBooking eb ON eb.RowID=bat.wBookingRid
				INNER JOIN crm.dbo.mLookUp ml ON bat.wPaymentMethod =ml.wType AND ml.wType ='PAYMENT_TYPE' AND ml.wCode IN ('ST-AP','ST-BT','ST-CASH','ST-CC','ST-WC')
				WHERE eb.wReqAgentCodeIn=@pAgentCodeIn
				UNION ALL                
				SELECT  eb.wBookingType,
						eb.wReqAgentCodeIn,
						ebf.wTotalAmt  AS wTotalAmount,
						ebf.wCurrCode
				FROM  CRM.dbo.eBookingFerry ebf
				INNER JOIN  CRM.dbo.eBooking eb ON eb.RowID=ebf.wBookingRid
				INNER JOIN crm.dbo.mLookUp ml ON ebf.wPaymentMethod =ml.wType AND ml.wType ='PAYMENT_TYPE' AND ml.wCode IN ('ST-AP','ST-BT','ST-CASH','ST-CC','ST-WC')
				WHERE eb.wReqAgentCodeIn=@pAgentCodeIn
				UNION ALL                
				SELECT  eb.wBookingType,
						eb.wReqAgentCodeIn,
						ebpp.wTotalAmt  AS wTotalAmount,
						ebpp.wCurrCode
				FROM  CRM.dbo.eBookingPrivatePlane ebpp
				INNER JOIN  CRM.dbo.eBooking eb ON eb.RowID=ebpp.wBookingRid				
				INNER JOIN crm.dbo.mLookUp ml ON ebpp.wPaymentMethod =ml.wType AND ml.wType ='PAYMENT_TYPE' AND ml.wCode IN ('ST-AP','ST-BT','ST-CASH','ST-CC','ST-WC')
				WHERE eb.wReqAgentCodeIn=@pAgentCodeIn
				UNION ALL                
				SELECT  eb.wBookingType,
						eb.wReqAgentCodeIn,
						ebl.wTotalAmt  AS wTotalAmount,
						ebl.wCurrCode
				FROM  crm.dbo.eBookingLeading ebl
				INNER JOIN crm.dbo.eBooking eb ON eb .RowID=ebl.wBookingRid			
				INNER JOIN crm.dbo.mLookUp ml ON ebl.wPaymentMethod =ml.wType AND ml.wType ='PAYMENT_TYPE' AND ml.wCode IN ('ST-AP','ST-BT','ST-CASH','ST-CC','ST-WC')
				WHERE eb.wReqAgentCodeIn=@pAgentCodeIn
				UNION ALL                
				SELECT  eb.wBookingType,
						eb.wReqAgentCodeIn,
						ebcs.wTotalAmt  AS wTotalAmount,
						ebcs.wCurrCode
				FROM  crm.dbo.eBookingCheckInService ebcs
				INNER JOIN crm.dbo.eBooking eb ON eb .RowID=ebcs.wBookingRid	
				INNER JOIN crm.dbo.mLookUp ml ON ebcs.wPaymentMethod =ml.wType AND ml.wType ='PAYMENT_TYPE' AND ml.wCode IN ('ST-AP','ST-BT','ST-CASH','ST-CC','ST-WC')
				WHERE eb.wReqAgentCodeIn=@pAgentCodeIn
				UNION ALL                
				SELECT  eb.wBookingType,
						eb.wReqAgentCodeIn,
						ebps.wTotalAmt  AS wTotalAmount,
						ebps.wCurrCode						
				FROM  crm.dbo.eBookingPickUpService ebps
				INNER JOIN crm.dbo.eBooking eb ON eb .RowID=ebps.wBookingRid
				INNER JOIN crm.dbo.mLookUp ml ON ebps.wPaymentMethod =ml.wType AND ml.wType ='PAYMENT_TYPE' AND ml.wCode IN ('ST-AP','ST-BT','ST-CASH','ST-CC','ST-WC')
				WHERE eb.wReqAgentCodeIn=@pAgentCodeIn
				UNION ALL                
				SELECT  eb.wBookingType,
						eb.wReqAgentCodeIn,
						ebtg.wTotalAmt  AS wTotalAmount,
						ebtg.wCurrCode
				FROM  crm.dbo.eBookingTourGuide ebtg
				INNER JOIN crm.dbo.eBooking eb ON eb .RowID=ebtg.wBookingRid
				INNER JOIN crm.dbo.mLookUp ml ON ebtg.wPaymentMethod =ml.wType AND ml.wType ='PAYMENT_TYPE' AND ml.wCode IN ('ST-AP','ST-BT','ST-CASH','ST-CC','ST-WC')
				WHERE eb.wReqAgentCodeIn=@pAgentCodeIn
				UNION ALL     
				SELECT 'LIMO' AS wBookingType,
						elo.wAgentCodeIn AS wReqAgentCodeIn,
						od.actualPaidTotal  AS wTotalAmount,
						od.fxCd AS wCurrCode			
				FROM RollsMary.dbo.eLimoOrder elo
				INNER JOIN limoDb.limo.[Order] AS od ON elo.wOrderID=od.orderId
				INNER JOIN crm.dbo.mLookUp ml ON od.paymentMethod =ml.wType AND ml.wType ='PAYMENT_TYPE' AND ml.wCode IN ('ST-AP','ST-BT','ST-CASH','ST-CC','ST-WC')
			    WHERE elo.wAgentCodeIn=@pAgentCodeIn
				)

				INSERT INTO #DataSet_SetPreferenceTran
								(
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)				   
								SELECT 
									0  AS RowID,
									'mAgent' RefTable,
									@pAgentCodeIn RefRid,
									@SunTripPreferenceRID AS PreferenceRID,
									'SYSTEM' PreferenceType,
									'' AS IsLike,
									'Y' IsOther,
									CAST(COUNT(1) AS NVARCHAR(20))+N'次，'+CAST(CAST (SUM(cte.wTotalAmount/10000 * cr.wFxRate)AS NUMERIC(18,1))AS NVARCHAR(25))+N'萬HKD' AS RecValue,
									0 AS RecValueNum,
									'' Remark,
									'A' RecStatus,
									'' SysPage,
									0 AS UpdBy,
									@sNow UpdDT,
									'' AS UUID,
									''DeptCode,
									'I' AS RecordState
				FROM cteBookingDetail cte 
				INNER JOIN #tmpCurrRate AS cr ON cr.wCurrCode = cte.wCurrCode
				GROUP BY cte.wReqAgentCodeIn
								

			 END
                     
			 END

					BEGIN 	--尊華殿消費次數/金額
						IF @pProcessCode='ePurchase' BEGIN
								SELECT @sPreferenceRID=RowID FROM dbo.PreferenceSetting  WHERE CName=N'尊華殿消費次數/金額' AND RecStatus='A'

			
								INSERT INTO #DataSet_SetPreferenceTran
								(
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)				   
								SELECT 
									0  AS RowID,
									'mAgent' RefTable,
									@pAgentCodeIn RefRid,
									@sPreferenceRID AS PreferenceRID,
									'SYSTEM' PreferenceType,
									'' AS IsLike,
									'Y' IsOther,
									CAST(COUNT(1) AS NVARCHAR(10))+N'次，' +CAST(CAST(SUM(ep.wCost)/10000 AS INT) AS NVARCHAR(20))+N'萬HKD' AS RecValue,
									0 AS RecValueNum,
									'' Remark,
									'A' RecStatus,
									'' SysPage,
									0 AS UpdBy,
									@sNow UpdDT,
									'' AS UUID,
									''DeptCode,
									'I' AS RecordState
								FROM  CRM.dbo.ePurchase ep
								INNER JOIN CRM.dbo.mVendor mv ON mv.RowID=ep.wVendorRid
								WHERE   ep.wStatus='A'  AND ep.wAgentCodeIn=@pAgentCodeIn AND mv.wCName='尊華殿'
								GROUP BY ep.wVendorRid,mv.wCName	                                 

																	 
					   END

					END

					BEGIN 	--BTM消費次數/金額

					 IF @pProcessCode='eExpTran' BEGIN

						 DECLARE @sBTMPreferenceSettingRID BIGINT =0;

						SET  @sBTMPreferenceSettingRID =( SELECT RowID FROM dbo.PreferenceSetting WHERE CName=N'BTM消費次數/金額' AND RecStatus='A')
						 --SELECT * FROM RollsMary.dbo.mAgentCard WHERE wCardGroup='BNU'
						;WITH    cteCurrCodeLst
							  AS ( SELECT   *
								   FROM     RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla
						), cteExpCount AS (					
							 SELECT  @pAgentCodeIn AS AgentCodeIn,COUNT(1) AS expCount FROM RollsMary.dbo.eExpTran et
							 INNER JOIN RollsMary.dbo.mAgentCard mac  ON mac.wCardCodeIn=et.wCardCodeIn 
							 WHERE mac.wAgentCodeIn=@pAgentCodeIn AND mac.wCardGroup='BNU'--@pAgentCodeIn 
						)
							INSERT INTO #DataSet_SetPreferenceTran
									(
										RowID,
										RefTable,
										RefRid,
										PreferenceRID,
										PreferenceType,
										IsLike,
										IsOther,
										RecValue,
										RecValueNum,
										Remark,
										RecStatus,
										SysPage,
										UpdBy,
										UpdDT,
										UUID,
										DeptCode,
										RecordState
									)				   
									SELECT 
										0  AS RowID,
										'mAgent' RefTable,
										@pAgentCodeIn RefRid,
										@sBTMPreferenceSettingRID AS PreferenceRID,
										'SYSTEM' PreferenceType,
										'' AS IsLike,
										'Y' IsOther,
										CAST(cteec.expCount AS NVARCHAR(10))+N'次，'+CAST(CAST(SUM(ISNULL(et.wAmount, 0)/10000 * ccl.wFxRate)AS NUMERIC(18,2)) AS NVARCHAR(25))+N'萬HKD'  RecValue,
										0 AS RecValueNum,
										'' Remark,
										'A' RecStatus,
										'' SysPage,
										0 AS UpdBy,
										@sNow UpdDT,
										'' AS UUID,
										''DeptCode,
										'I' AS RecordState
						 FROM RollsMary.dbo.eExpTran et
						 INNER JOIN RollsMary.dbo.mAgentCard mac  ON mac.wCardCodeIn=et.wCardCodeIn 
						 LEFT JOIN cteCurrCodeLst ccl ON ccl.wCurrCode = et.wCurCode
						 INNER JOIN cteExpCount cteec ON cteec.AgentCodeIn=mac.wAgentCodeIn
						WHERE mac.wAgentCodeIn=@pAgentCodeIn AND  mac.wCardGroup='BNU'--@pAgentCodeIn 
						GROUP BY mac.wAgentCodeIn ,cteec.expCount

					END
                 
					END



					BEGIN 	--食
					
						IF @pProcessCode ='eBookingRestaurant' BEGIN
					          		 DECLARE @ptotalTime INT;	
									 SET   @ptotalTime	= ISNULL((SELECT	COUNT(1) 
										FROM crm.dbo.eBookingRestaurant ebr 
										INNER JOIN crm.dbo.eBooking eb ON eb.RowID=ebr.wBookingRid
										INNER JOIN crm.dbo.mRestaurant mr ON mr.RowID=ebr.wRestaurantRid
										WHERE eb.wReqAgentCodeIn=@pAgentCodeIn AND eb.wBookingStatus <>'CL'),0)
			
			 	 										   
									SELECT @sPreferenceRID=ps.RowID  FROM dbo.PreferenceSetting  ps
									INNER JOIN dbo.PreferenceSetting parent ON parent.PreferenceCd=ps.ParentCd AND parent.RecStatus='A'
									WHERE ps.CName=N'食' AND ps.RecStatus='A' AND parent.CName=N'消費模式'			


							
									 ;WITH cteRestaurant AS(			 
									 SELECT RowID,
											wName,
										   CASE WHEN  ISNULL(wCuisine,'') ='' THEN N'其他' ELSE wCuisine END AS wCuisine,
											wLevel,
											wPhone,
											wHotelRid,
											wAddress,
											wWorkHours,
											wRegion,
											wNoOfSeat,
											wIsSign,
											wIsBtm,
											wMinCharge,
											wMenu,
											wStatus,
											wSeqNo,
											wCrtDt,
											wCrtBy,
											wUpdDt,
											wUpdBy,
											wAwards,
											wDressRequire FROM crm.dbo.mRestaurant)		
									INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										  SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											@sPreferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											mr.wCuisine + CAST((COUNT(1)*100)/@ptotalTime AS nvarchar(40))  +'%' AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
					
										FROM crm.dbo.eBookingRestaurant ebr 
										INNER JOIN crm.dbo.eBooking eb ON eb.RowID=ebr.wBookingRid
										INNER JOIN cteRestaurant mr ON mr.RowID=ebr.wRestaurantRid
										WHERE eb.wReqAgentCodeIn=@pAgentCodeIn AND eb.wBookingStatus <>'CL'
										GROUP BY mr.wCuisine
                                 

						END
			
					END

					BEGIN 	--住
					IF @pProcessCode ='eBookingRestaurant' BEGIN
							 DECLARE @ptotalStayTime INT;	
		
							 SET   @ptotalStayTime	= ISNULL((SELECT	COUNT(1) 
								FROM CRM.dbo.eBookingRoom AS br
								INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid AND br.wStatus = 'A'
								INNER JOIN CRM.dbo.eHotelCheckIn AS hci ON hci.wRoomBookingRid = br.RowID AND hci.wStatus = 'A'
								INNER JOIN CRM.dbo.mHotel AS h ON h.RowID = hci.wHotelRid
								INNER JOIN CRM.dbo.mLookUp AS ml ON ml.wCode=h.wRegion AND ml.wType='CITY' AND ML.wLangCd='zh-tw'
								WHERE eb.wReqAgentCodeIn=@pAgentCodeIn AND eb.wBookingStatus <>'CL' AND br.wBookingStatus<>'CL'
							),0)						 
			
			
							SELECT @sPreferenceRID=ps.RowID  FROM dbo.PreferenceSetting  ps
							INNER JOIN dbo.PreferenceSetting parent ON parent.PreferenceCd=ps.ParentCd AND parent.RecStatus='A'
							WHERE ps.CName=N'住' AND ps.RecStatus='A' AND parent.CName=N'消費模式'			


								INSERT INTO #DataSet_SetPreferenceTran
								(
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)		
								  SELECT 	
				  					0  AS RowID,
									'mAgent' RefTable,
									@pAgentCodeIn RefRid,
									@sPreferenceRID AS PreferenceRID,
									'SYSTEM' PreferenceType,
									'' AS IsLike,
									'Y' IsOther,
									ml.wTitle+ CAST((COUNT(1)*100)/@ptotalStayTime AS nvarchar(40))  +'%' AS RecValue,
									0 AS RecValueNum,
									'' Remark,
									'A' RecStatus,
									'' SysPage,
									0 AS UpdBy,
									@sNow UpdDT,
									'' AS UUID,
									''DeptCode,
									'I' AS RecordState
								FROM CRM.dbo.eBookingRoom AS br
								INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid AND br.wStatus = 'A'
								INNER JOIN CRM.dbo.eHotelCheckIn AS hci ON hci.wRoomBookingRid = br.RowID AND hci.wStatus = 'A'
								INNER JOIN CRM.dbo.mHotel AS h ON h.RowID = hci.wHotelRid
								INNER JOIN CRM.dbo.mLookUp AS ml ON ml.wCode=h.wRegion AND ml.wType='CITY' AND ML.wLangCd='zh-tw'
								WHERE eb.wReqAgentCodeIn=@pAgentCodeIn AND eb.wBookingStatus <>'CL' AND br.wBookingStatus<>'CL'
								GROUP BY ml.wCode,ml.wTitle
					END
				

					END

					BEGIN 	--行
						IF @pProcessCode='eBookingHeli' OR @pProcessCode='eBookingFerry' OR @pProcessCode='eBookingPrivatePlane' OR @pProcessCode='eBookingAirTicket' OR @pProcessCode='eLimoOrder' BEGIN
					
									SELECT @sPreferenceRID=ps.RowID  FROM dbo.PreferenceSetting  ps
									INNER JOIN dbo.PreferenceSetting parent ON parent.PreferenceCd=ps.ParentCd AND parent.RecStatus='A'
									WHERE ps.CName=N'行' AND ps.RecStatus='A' AND parent.CName=N'消費模式'	
					
									/*

										INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										  SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											@sPreferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											ml.wTitle+ CAST((COUNT(1)*100)/@ptotalStayTime AS nvarchar(40))  +'%' AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,


											'I' AS RecordState*/

			
									;WITH cteResult AS (
										SELECT 'Limo ' + CAST(COUNT(1) AS NVARCHAR(10))+N'次' RecValue FROM RollsMary.dbo.eLimoOrder lo
										WHERE lo.wStatus<>'CANCELLED' AND LO.wAgentCodeIn=@pAgentCodeIn
										UNION ALL
										SELECT N'飛機 ' + CAST(COUNT(1) AS NVARCHAR(10))+N'次' RecValue FROM crm.dbo.eBookingAirTicket bat
										INNER JOIN crm.dbo.eBooking  eb ON eb.RowID=bat.wBookingRid
										WHERE eb.wReqAgentCodeIn=@pAgentCodeIn AND eb.wBookingStatus<>'CL'
										UNION ALL
										SELECT N'私人飛機 ' + CAST(COUNT(1) AS NVARCHAR(10))+N'次' RecValue FROM crm.dbo.eBookingPrivatePlane ebpp
										INNER JOIN crm.dbo.eBooking  eb ON eb.RowID=ebpp.wBookingRid
										WHERE eb.wReqAgentCodeIn=@pAgentCodeIn AND eb.wBookingStatus<>'CL'
										UNION ALL
										SELECT N'船 ' + CAST(COUNT(1) AS NVARCHAR(10))+N'次' RecValue FROM crm.dbo.eBookingFerry ebf
										INNER JOIN crm.dbo.eBooking  eb ON eb.RowID=ebf.wBookingRid
										WHERE eb.wReqAgentCodeIn=@pAgentCodeIn AND eb.wBookingStatus<>'CL'
										UNION ALL
										SELECT N'直昇機 ' + CAST(COUNT(1) AS NVARCHAR(10))+N'次' RecValue FROM crm.dbo.eBookingHeli ebhl
										INNER JOIN crm.dbo.eBooking  eb ON eb.RowID=ebhl.wBookingRid
										WHERE eb.wReqAgentCodeIn=@pAgentCodeIn AND eb.wBookingStatus<>'CL'
									)
										INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											@sPreferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										 FROM cteResult cte
								 END
                                         
						END

					BEGIN 	--購
					
					IF @pProcessCode='ePurchase' BEGIN
								SELECT @sPreferenceRID=ps.RowID  FROM dbo.PreferenceSetting  ps
								INNER JOIN dbo.PreferenceSetting parent ON parent.PreferenceCd=ps.ParentCd AND parent.RecStatus='A'
								WHERE ps.CName=N'購' AND ps.RecStatus='A' AND parent.CName=N'消費模式'			
		
								INSERT INTO #DataSet_SetPreferenceTran
								(
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)		
								 SELECT 	
				  					0  AS RowID,
									'mAgent' RefTable,
									@pAgentCodeIn RefRid,
									@sPreferenceRID AS PreferenceRID,
									'SYSTEM' PreferenceType,
									'' AS IsLike,
									'Y' IsOther,
									mic.wCName+ CAST((COUNT(1)*100)/@ptotalStayTime AS nvarchar(40))  +N'次' AS RecValue,
									0 AS RecValueNum,
									'' Remark,
									'A' RecStatus,
									'' SysPage,
									0 AS UpdBy,
									@sNow UpdDT,
									'' AS UUID,
									''DeptCode,
									'I' AS RecordState
								 FROM crm.dbo.ePurchase ep
								INNER JOIN crm.dbo.ePurchaseDtl epd ON epd.wPurchaseRid=ep.RowID
								INNER JOIN crm.dbo.mItem mi ON mi.RowID=epd.wItemRid
								INNER JOIN crm.dbo.mItemCategory mic ON mic.RowID=mi.wCategoryRid
								WHERE ep.wAgentCodeIn=@pAgentCodeIn AND ep.wStatus='A'
								GROUP BY mic.RowID,mic.wCName


					END           

					END		

					BEGIN 	--樂
					IF @pProcessCode='eBookingShow' BEGIN
						SELECT @sPreferenceRID=ps.RowID  FROM dbo.PreferenceSetting  ps
						INNER JOIN dbo.PreferenceSetting parent ON parent.PreferenceCd=ps.ParentCd AND parent.RecStatus='A'
						WHERE ps.CName=N'樂' AND ps.RecStatus='A' AND parent.CName=N'消費模式'		

				
						INSERT INTO #DataSet_SetPreferenceTran
						(
							RowID,
							RefTable,
							RefRid,
							PreferenceRID,
							PreferenceType,
							IsLike,
							IsOther,
							RecValue,
							RecValueNum,
							Remark,
							RecStatus,
							SysPage,
							UpdBy,
							UpdDT,
							UUID,
							DeptCode,
							RecordState
						)		
			 				 SELECT 	
				  			0  AS RowID,
							'mAgent' RefTable,
							@pAgentCodeIn RefRid,
							@sPreferenceRID AS PreferenceRID,
							'SYSTEM' PreferenceType,
							'' AS IsLike,
							'Y' IsOther,
							ml.wTitle+ CAST((COUNT(1)*100)/@ptotalStayTime AS nvarchar(40))  +N'次' AS RecValue,
							0 AS RecValueNum,
							'' Remark,
							'A' RecStatus,
							'' SysPage,
							0 AS UpdBy,
							@sNow UpdDT,
							'' AS UUID,
							''DeptCode,
							'I' AS RecordState
						FROM crm.dbo.eBooking eb
						INNER JOIN crm.dbo.eBookingShow ebs ON ebs.wBookingRid=eb.RowID
						INNER JOIN crm.dbo.eBookingShowTicket ebst ON ebst.wBookingShowRid=ebs.RowID
						INNER JOIN crm.dbo.mShowTicketPrice stp ON stp.RowID=ebst.wShowTicketPriceRid
						INNER JOIN crm.DBO.mShow ms ON ms.RowID=stp.wShowRid
						INNER JOIN crm.dbo.mLookUp ml ON ml.wCode=ms.wShowCatCode AND ml.wType='SHOW_CATEGORY' AND ml.wLangCd='zh-tw'
						WHERE eb.wReqAgentCodeIn=@pAgentCodeIn  AND ebs.wStatus='A'
						GROUP BY ml.wCode ,ml.wTitle
					END
                    			 			
					END		
			
					BEGIN   --消費 - 按金額比例

					IF @pProcessCode='eExpTran' BEGIN
						

					;WITH    cteCurrCodeLst
						  AS ( SELECT   *
							   FROM     RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla
							 ),
							  cteExpTran
						  AS ( SELECT   eet.wExpCategory ,
										SUM(ISNULL(eet.wAmountActual_CRM, 0) * ccl.wFxRate) AS wAmountHKD
							   FROM      RollsMary.dbo.eExpTran AS eet
										LEFT JOIN cteCurrCodeLst ccl ON ccl.wCurrCode = eet.wCurCode
							   WHERE    eet.wAgentCodeIn = @pAgentCodeIn
										AND eet.wExpGroup IN ( 'CRM', 'RCRM' )
										AND eet.wExpCategory IN ( N'住', N'樂', N'行', N'購', N'食', -- temporary use, will be deleted
																  'DINE', 'STAY', 'TRAVEL', 'SHOPPING', 'ENTERTAINMENT' )
								
							   GROUP BY eet.wExpCategory
							 ),cteAllExp AS(
									 SELECT    		'ALL' AS wExpCategory ,
												ISNULL(SUM(et.wAmountHKD), 0) AS wAmountHKD
									   FROM     cteExpTran et			
												 UNION
									   SELECT  	cteExpTran.wExpCategory ,
												cteExpTran.wAmountHKD
									   FROM     cteExpTran			  
					 
							 ),
							  cteResult AS (    
									 SELECT  @pAgentCodeIn AS wAgentCodeIn ,
									SUM(CASE WHEN cteAllExp.wExpCategory = 'ALL' THEN cteAllExp.wAmountHKD
											 ELSE 0
										END)  AS wAmountHKD ,
									SUM(CASE WHEN cteAllExp.wExpCategory IN ( N'食', 'DINE' ) THEN cteAllExp.wAmountHKD
											 ELSE 0
										END)  AS wAmountHKD_eat ,
									SUM(CASE WHEN cteAllExp.wExpCategory IN ( N'住', 'STAY' ) THEN cteAllExp.wAmountHKD
											 ELSE 0
										END) AS wAmountHKD_stay ,
									SUM(CASE WHEN cteAllExp.wExpCategory IN ( N'行', 'TRAVEL' ) THEN cteAllExp.wAmountHKD
											 ELSE 0
										END)  AS wAmountHKD_tran ,
									SUM(CASE WHEN cteAllExp.wExpCategory IN ( N'購', 'SHOPPING' ) THEN cteAllExp.wAmountHKD
											 ELSE 0
										END)  AS wAmountHKD_shop ,
									SUM(CASE WHEN cteAllExp.wExpCategory IN ( N'樂', 'ENTERTAINMENT' ) THEN cteAllExp.wAmountHKD
											 ELSE 0
										END)  AS wAmountHKD_entertain 
							FROM    cteAllExp
							)
							INSERT INTO #tmpSetAgentPreferenceDtl
							(
								RowID,
								RefRid,
								RefTable,
								RecStatus,
								RecSystemType,
								RecCode,
								RecDataType,
								RecString,
								RecTimestamp,
								RecNumeric,
								RecRemark,
								UpdDt,
								RecordState
							)	
										
							SELECT 0 AS RowID,
									@pAgentCodeIn AS RefRID,
									'mAgent' AS RefTable,
									'A',
									'TotalAmountHKD' AS RecSystemType,
									'eat' AS RecCode,
									'RecNumeric' RecDataType,
									'' AS RecString,
									NULL AS RecTimestamp,
									cteResult.wAmountHKD_eat AS RecNumeric,
									'' AS RecRemark,
									@sNow AS UpdDt,
									'I' AS RecordState
								 FROM cteResult			 
								 UNION ALL
								 SELECT 0 AS RowID,
									@pAgentCodeIn AS RefRID,
									'mAgent' AS RefTable,
									'A',
									'TotalAmountHKD' AS RecSystemType,
									'stay' AS RecCode,
									'RecNumeric' RecDataType,
									'' AS RecString,
									NULL AS RecTimestamp,
									cteResult.wAmountHKD_stay AS RecNumeric,
									'' AS RecRemark,
									@sNow AS UpdDt,
									'I' AS RecordState
								 FROM cteResult		
								 UNION ALL
								 SELECT 0 AS RowID,
									@pAgentCodeIn AS RefRID,
									'mAgent' AS RefTable,
									'A',
									'TotalAmountHKD' AS RecSystemType,
									'tran'AS RecCode,
									'RecNumeric' RecDataType,
									'' AS RecString,
									NULL AS RecTimestamp,
									cteResult.wAmountHKD_tran AS RecNumeric,
									'' AS RecRemark,
									@sNow AS UpdDt,
									'I' AS RecordState
								 FROM cteResult		
								 UNION ALL						 	
								 SELECT 0 AS RowID,
									@pAgentCodeIn AS RefRID,
									'mAgent' AS RefTable,
									'A',
									'TotalAmountHKD' AS SystemType,
									'shop' RecCode,
									'RecNumeric' RecDataType,
									'' AS RecString,
									NULL AS RecTimestamp,
									cteResult.wAmountHKD_shop AS RecNumeric,
									'' AS RecRemark,
									@sNow AS UpdDt,
									'I' AS RecordState
								 FROM cteResult		
								 UNION ALL
						 			 SELECT 0 AS RowID,
									@pAgentCodeIn AS RefRID,
									'mAgent' AS RefTable,
									'A',
									'TotalAmountHKD' AS SystemType,
									'entertain' AS RecCode,
									'RecNumeric' RecDataType,
									'' AS RecString,
									NULL AS RecTimestamp,
									cteResult.wAmountHKD_entertain AS RecNumeric,
									'' AS RecRemark,
									@sNow AS UpdDt,
									'I' AS RecordState
								 FROM cteResult		


				DECLARE @PreferenceSettingRID_eat bigint =(
				SELECT ps2.RowID FROM dbo.PreferenceSetting ps
				 INNER JOIN dbo.PreferenceSetting ps2 ON ps.PreferenceCd=ps2.ParentCd AND ps2.CName=N'食'
				 WHERE ps.CName=N'消費 - 按金額比例')

				 
				 DECLARE @PreferenceSettingRID_stay bigint =(
				SELECT ps2.RowID FROM dbo.PreferenceSetting ps
				 INNER JOIN dbo.PreferenceSetting ps2 ON ps.PreferenceCd=ps2.ParentCd AND ps2.CName=N'住'
				 WHERE ps.CName=N'消費 - 按金額比例')

				 DECLARE @PreferenceSettingRID_tran bigint =(
				SELECT ps2.RowID FROM dbo.PreferenceSetting ps
				 INNER JOIN dbo.PreferenceSetting ps2 ON ps.PreferenceCd=ps2.ParentCd AND ps2.CName=N'行'
				 WHERE ps.CName=N'消費 - 按金額比例')

				 DECLARE @PreferenceSettingRID_shop bigint =(
				SELECT ps2.RowID FROM dbo.PreferenceSetting ps
				 INNER JOIN dbo.PreferenceSetting ps2 ON ps.PreferenceCd=ps2.ParentCd AND ps2.CName=N'購'
				 WHERE ps.CName=N'消費 - 按金額比例')

				 DECLARE @PreferenceSettingRID_entertain bigint =(
				SELECT ps2.RowID FROM dbo.PreferenceSetting ps
				 INNER JOIN dbo.PreferenceSetting ps2 ON ps.PreferenceCd=ps2.ParentCd AND ps2.CName=N'樂'
				 WHERE ps.CName=N'消費 - 按金額比例')


				;WITH cteTotalAmt AS (
					SELECT SUM(tmpsapd.RecNumeric)  AS totalAmt
					FROM #tmpSetAgentPreferenceDtl tmpsapd 
					WHERE tmpsapd.RecSystemType='TotalAmountHKD'
				),cteTotatlAmtType AS (
					SELECT @PreferenceSettingRID_eat preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue
					FROM  #tmpSetAgentPreferenceDtl tmpsapd ,cteTotalAmt cteta
					WHERE tmpsapd.RecSystemType='TotalAmountHKD' AND tmpsapd.RecCode='eat' 
					UNION
					SELECT @PreferenceSettingRID_stay preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue
					FROM  #tmpSetAgentPreferenceDtl tmpsapd ,cteTotalAmt cteta
					WHERE tmpsapd.RecSystemType='TotalAmountHKD' AND tmpsapd.RecCode='stay' 
					UNION ALL
					SELECT @PreferenceSettingRID_tran preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue
					FROM  #tmpSetAgentPreferenceDtl tmpsapd ,cteTotalAmt cteta
					WHERE tmpsapd.RecSystemType='TotalAmountHKD' AND tmpsapd.RecCode='tran' 
					UNION ALL
					SELECT @PreferenceSettingRID_shop preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue
					FROM  #tmpSetAgentPreferenceDtl tmpsapd ,cteTotalAmt cteta
					WHERE tmpsapd.RecSystemType='TotalAmountHKD' AND tmpsapd.RecCode='shop' 
					UNION ALL
					SELECT @PreferenceSettingRID_entertain preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue
					FROM  #tmpSetAgentPreferenceDtl tmpsapd ,cteTotalAmt cteta
					WHERE tmpsapd.RecSystemType='TotalAmountHKD' AND tmpsapd.RecCode='entertain' 
				)
				INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											preferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										FROM cteTotatlAmtType cte

					END                    

			END			
			END
			
			BEGIN  --戶口資料
			
						BEGIN --每次逗留天數			
							IF @pProcessCode='mAgentInOutPeriod' BEGIN
								
								;WITH cteCurrCodeLst AS
								(
									SELECT fgcla.wCurrCode,
										   fgcla.wCName,
										   fgcla.wEName,
										   fgcla.wFxRate,
										   fgcla.wFxRateDivide,
										   fgcla.wFxRate_Mth,
										   fgcla.wFxRateDivide_Mth,
										   fgcla.wToCurrCode,
										   fgcla.wCurrCodeAvailable
									FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla
								),
									 cteEasyBetSessionID AS
								(
									SELECT ett.wSessionID
									FROM RollsMary.dbo.eTelebetTran AS ett
									WHERE ett.wAgentCodeIn = @pAgentCodeIn
								),
									 cteAllRollTran AS
								(
									SELECT vrt.RowID,
										   vrt.wAgentCodeIn,
										   vrt.wTranNo,
										   vrt.wRollingKey,
										   vrt.wCurrCode,
										   vrt.wStatus
									FROM RollsMary.arch.vwRollTran AS vrt WITH (NOLOCK)
									LEFT JOIN cteEasyBetSessionID AS cebs
										ON cebs.wSessionID = vrt.wTelbSessionID
									WHERE vrt.wAgentCodeIn = @pAgentCodeIn
										  AND cebs.wSessionID IS NULL
									UNION ALL
									SELECT rt.RowID,
										   rt.wAgentCodeIn,
										   rt.wTranNo,
										   rt.wRollingKey,
										   rt.wCurrCode,
										   rt.wStatus
									FROM RollsMary.dbo.eRollTran AS rt WITH (NOLOCK)
									LEFT JOIN cteEasyBetSessionID AS cebs
										ON cebs.wSessionID = rt.wTelbSessionID
									WHERE rt.wAgentCodeIn = @pAgentCodeIn
										  AND cebs.wSessionID IS NULL
								),
									 cteCapital AS
								(
									SELECT ert.wAgentCodeIn,
										   ISNULL(SUM(ert.wRollingKey * cteCurrCodeLst.wFxRate), 0) AS wCapital,
										   COUNT(1) AS wTotalRollCnt
									FROM cteAllRollTran AS ert
									INNER JOIN cteCurrCodeLst
										ON cteCurrCodeLst.wCurrCode = ert.wCurrCode
									WHERE ert.wAgentCodeIn = @pAgentCodeIn
										  AND ert.wStatus = 'C'
									GROUP BY ert.wAgentCodeIn
								),
									 cteAgentInOutPeriod AS
								(
									SELECT maiop.wAgentCodeIn,
										   ISNULL(SUM(maiop.wInDateCount), 0) AS wInDays,
										   ISNULL(SUM(maiop.wInCount), 0) AS wInCount,
										   ISNULL(SUM(maiop.wOutDateCount), 0) AS wOutDays,
										   ISNULL(SUM(maiop.wOutCount), 0) AS wOutCount
									FROM RollsMary.dbo.mAgentInOutPeriod AS maiop
									WHERE maiop.wAgentCodeIn = @pAgentCodeIn
										  AND maiop.wType = 'A'
									GROUP BY maiop.wAgentCodeIn
								)
								SELECT CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END ActivePeriodInDays        
								FROM RollsMary.dbo.mAgent AS ma
								LEFT JOIN cteCapital AS cl
									ON cl.wAgentCodeIn = ma.wAgentCodeIn
								LEFT JOIN cteAgentInOutPeriod AS iop
									ON iop.wAgentCodeIn = ma.wAgentCodeIn
								WHERE ma.wAgentCodeIn = @pAgentCodeIn;	
							END
                            				
						END

               			BEGIN --禮遇歷史

							IF @pProcessCode='eGift' BEGIN
								INSERT INTO #tmpSetAgentPreferenceDtl
								(
									RowID,
									RefRid,
									RefTable,
									RecStatus,
									RecSystemType,
									RecCode,
									RecDataType,
									RecString,
									RecTimestamp,
									RecNumeric,
									RecRemark,
									UpdDt,
									RecordState
								)
								SELECT 0 AS RowID,
											@pAgentCodeIn AS RefRID,
											'mAgent' AS RefTable,
											'A',
											'GiftHistory' AS SystemType,
											'TotalAmount' AS RecCode,
											'RecNumeric' RecDataType,
											'' AS RecString,
											NULL AS RecTimestamp,
											SUM(g.wAmount) AS RecNumeric,
											'' AS RecRemark,
											@sNow AS UpdDt,
											'I' AS RecordState			
										FROM CRM.dbo.eGift AS g
										LEFT JOIN RollsMary.dbo.mDepartment AS md
											ON md.wCode = g.wReqDeptCd
											   AND md.wUserLineGrp = ''
										LEFT JOIN CRM.dbo.mLookUp AS ml1
											ON g.wType = ml1.wCode
											   AND ml1.wType = 'GIFT_TYPE'
											   AND ml1.wStatus = 'A'
											   AND ml1.wLangCd = 'zh-tw'
										LEFT JOIN CRM.dbo.mLookUp AS ml2
											ON g.wType = ml2.wParentCode
											   AND g.wSubType = ml2.wCode
											   AND ml2.wType = 'GIFT_SUB_TYPE'
											   AND ml2.wStatus = 'A'
											   AND ml2.wLangCd = 'zh-tw'
										WHERE g.wStatus = 'A'
											 AND g.wReqAgentCodeIn = @pAgentCodeIn
									 GROUP BY  g.wReqAgentCodeIn 

									 UNION ALL                     
									 SELECT 0 AS RowID,
											@pAgentCodeIn AS RefRID,
											'mAgent' AS RefTable,
											'A',
											'GiftHistory' AS SystemType,
											'GiftCnt' RecCode,
											'RecNumeric' RecDataType,
											'' AS RecString,
											NULL AS RecTimestamp,
											COUNT(1)  AS RecNumeric,
											'' AS RecRemark,
											@sNow AS UpdDt,
											'I' AS RecordState			
										FROM CRM.dbo.eGift AS g
										LEFT JOIN RollsMary.dbo.mDepartment AS md
											ON md.wCode = g.wReqDeptCd
											   AND md.wUserLineGrp = ''
										LEFT JOIN CRM.dbo.mLookUp AS ml1
											ON g.wType = ml1.wCode
											   AND ml1.wType = 'GIFT_TYPE'
											   AND ml1.wStatus = 'A'
											   AND ml1.wLangCd = 'zh-tw'
										LEFT JOIN CRM.dbo.mLookUp AS ml2
											ON g.wType = ml2.wParentCode
											   AND g.wSubType = ml2.wCode
											   AND ml2.wType = 'GIFT_SUB_TYPE'
											   AND ml2.wStatus = 'A'
											   AND ml2.wLangCd = 'zh-tw'
										WHERE g.wStatus = 'A'
											 AND g.wReqAgentCodeIn = @pAgentCodeIn
									 GROUP BY  g.wReqAgentCodeIn 

					DECLARE @GiftHistoryRID_GiftCnt BIGINT=( SELECT ps2.RowID FROM dbo.PreferenceSetting ps
						 INNER JOIN dbo.PreferenceSetting ps2 ON ps.PreferenceCd=ps2.ParentCd AND ps2.CName=N'次數'
						 WHERE ps.CName=N'禮遇歷史')
						DECLARE @GiftHistoryRID_TotalAmount BIGINT=(  SELECT ps2.RowID  FROM dbo.PreferenceSetting ps
						 INNER JOIN dbo.PreferenceSetting ps2 ON ps.PreferenceCd=ps2.ParentCd AND ps2.CName=N'金額'
						 WHERE ps.CName=N'禮遇歷史')


						;WITH cteGiftHistory AS (
							SELECT @GiftHistoryRID_GiftCnt preferenceRID, CAST(cast ( tmpsapd.RecNumeric AS int) AS nvarchar(30)) RecValue
							FROM  #tmpSetAgentPreferenceDtl tmpsapd 
							WHERE tmpsapd.RecSystemType='GiftHistory' AND tmpsapd.RecCode='GiftCnt' 
							UNION
							SELECT @GiftHistoryRID_TotalAmount preferenceRID, CAST(cast (  tmpsapd.RecNumeric /10000  AS NUMERIC(18,1)) AS nvarchar(30))+N'萬' RecValue
							FROM  #tmpSetAgentPreferenceDtl tmpsapd 
							WHERE tmpsapd.RecSystemType='GiftHistory' AND tmpsapd.RecCode='TotalAmount' 							
						)
							INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											preferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										FROM cteGiftHistory cte


							END
                				
						END                                
			    
						BEGIN --申請免息
							IF @pProcessCode='CreditControlExt' BEGIN

								INSERT INTO #tmpSetAgentPreferenceDtl
								(
									RowID,
									RefRid,
									RefTable,
									RecStatus,
									RecSystemType,
									RecCode,
									RecDataType,
									RecString,
									RecTimestamp,
									RecNumeric,
									RecRemark,
									UpdDt,
									RecordState
								)
								SELECT 0 AS RowID,
											@pAgentCodeIn AS RefRID,
											'mAgent' AS RefTable,
											'A',
											'InterestFree' AS RecSystemType,
											'InterestFreeCnt' RecCode,
											'RecNumeric' RecDataType,
											'' AS RecString,
											NULL AS RecTimestamp,
											COUNT(1)  AS RecNumeric,
											'' AS RecRemark,
											@sNow AS UpdDt,
											'I' AS RecordState							
									FROM dbo.CreditControlExt cce
									left JOIN #tmpCurrRate AS cr ON cr.wCurrCode = cce.CurrCode
									 WHERE cce.RecType IN ('PENALTY')
									AND cce.RecStatus = 'A' AND cce.AgentCodeIn = @pAgentCodeIn
									GROUP BY cce.AgentCodeIn,cce.RecType
									UNION ALL
									SELECT 0 AS RowID,
											@pAgentCodeIn AS RefRID,
											'mAgent' AS RefTable,
											'A',
											'InterestFree' AS RecSystemType,
											'TotalAmount' AS RecCode,
											'RecNumeric' RecDataType,
											'' AS RecString,
											NULL AS RecTimestamp,
											ISNULL(SUM(cce.Amount* cr.wFxRate),0) AS RecNumeric,
											'' AS RecRemark,
											@sNow AS UpdDt,
											'I' AS RecordState					
									FROM dbo.CreditControlExt cce
									left JOIN #tmpCurrRate AS cr ON cr.wCurrCode = cce.CurrCode
									 WHERE cce.RecType IN ('PENALTY')
									AND cce.RecStatus = 'A' AND cce.AgentCodeIn = @pAgentCodeIn
									GROUP BY cce.AgentCodeIn,cce.RecType
				
						DECLARE @sInterestFreeRID_cnt bigint=(	SELECT ps2.RowID FROM dbo.PreferenceSetting ps
							INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND ps2.CName=N'場次'
							WHERE ps.CName=N'申請免息')
							
						DECLARE @sInterestFreeRID_amt bigint=(	SELECT ps2.RowID FROM dbo.PreferenceSetting ps
							INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND ps2.CName=N'金額'
							WHERE ps.CName=N'申請免息')

					;WITH cteInterestFree AS (
							SELECT @sInterestFreeRID_cnt preferenceRID, CAST(cast ( tmpsapd.RecNumeric AS int) AS nvarchar(30)) RecValue
							FROM  #tmpSetAgentPreferenceDtl tmpsapd 
							WHERE tmpsapd.RecSystemType='InterestFree' AND tmpsapd.RecCode='InterestFreeCnt' 
							UNION
							SELECT @sInterestFreeRID_amt preferenceRID, CAST(cast (  tmpsapd.RecNumeric /10000  AS NUMERIC(18,1)) AS nvarchar(30))+N'萬' RecValue
							FROM  #tmpSetAgentPreferenceDtl tmpsapd 
							WHERE tmpsapd.RecSystemType='InterestFree' AND tmpsapd.RecCode='TotalAmount' 							
						)
							INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											cte.preferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										FROM cteInterestFree cte



							END
                            				
						END
                
						BEGIN --最高借貸金額 - HKD萬
							IF @pProcessCode='eIOUTran' BEGIN
								 ;WITH cteAgentGrouping AS
									( ---此處過濾重複的股東單號	
										SELECT DISTINCT
											   fil.wAgentCodeIn,
											   fil.wAgentCodeIn AS wLvlAgentCodeIn
										FROM #sAgentGrouping AS fil
									),cteCapitalTranFreezeDtl AS (
										SELECT ectfd.wAgentCodeIn,
											   ectfd.wIOUAgentCodeIn,
											   ectfd.wIOURefNo,
											   SUM(ISNULL(ectfd.wFreezeAmtHKD - ectfd.wSettleAmtHKD,0) ) wFreezeAmtHKD,
											   SUM(ISNULL(ectfd.wFreezeAmt - ectfd.wSettleAmt,0) ) wFreezeAmt
										FROM RollsMary.dbo.eCapitalTranFreezeDtl ectfd
										 GROUP BY ectfd.wAgentCodeIn,ectfd.wIOUAgentCodeIn,ectfd.wIOURefNo

									 ),
										 cteBadDebtAgent AS
									(
										SELECT DISTINCT
											   wAgentCodeIn,
											   wBadDebt
										FROM RollsMary.dbo.mAgentIOU
										WHERE wBadDebt = 'Y'
									),							
									cteIOUList AS
									(
										SELECT
											fil.wAgentCodeIn AS wAgentCodeIn,
											ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1) AS wAmountHKD,
											CASE
												WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END
												ELSE 0
											END AS wOverdueHKD,
											ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1) AS wFreezeAmtHKD,						
											ISNULL(miou.wOutstandingHKD,0) AS wOutstandingHKD,
											ISNULL(miou.wOverdue,'N') AS wOverdue
										FROM RollsMary.dbo.mAgent AS ma
										LEFT JOIN RollsMary.dbo.mAgentIOU AS miou  ON miou.wAgentCodeIn = ma.wAgentCodeIn
										INNER JOIN cteAgentGrouping AS fil  ON ma.wAgentCodeIn = fil.wAgentCodeIn							
										LEFT JOIN #sCurrRate AS scr ON miou.wCurrCode = scr.wCurrCode
										LEFT JOIN cteBadDebtAgent AS bd  ON ma.wAgentCodeIn = bd.wAgentCodeIn
										WHERE miou.wRollSource NOT IN ( 'HOLD_COMM', 'HOLD_MAXIOU', 'HOLD_STORE' )
									)						
								INSERT INTO #tmpSetAgentPreferenceDtl
								(
									RowID,
									RefRid,
									RefTable,
									RecStatus,
									RecSystemType,
									RecCode,
									RecDataType,
									RecString,
									RecTimestamp,
									RecNumeric,
									RecRemark,
									UpdDt,
									RecordState
								)
								SELECT 0 AS RowID,
											@pAgentCodeIn AS RefRID,
											'mAgent' AS RefTable,
											'A',
											'AgentInfo' AS RecSystemType,
											'IOUMaxAmount' RecCode,
											'RecNumeric' RecDataType,
											'' AS RecString,
											NULL AS RecTimestamp,
											MAX(wAmountHKD)  AS RecNumeric,
											'' AS RecRemark,
											@sNow AS UpdDt,
											'I' AS RecordState		
											 FROM cteIOUList
											 
				DECLARE @sAgentInfoRID_IOUMaxAmount BIGINT =(	 SELECT RowID FROM dbo.PreferenceSetting WHERE CName=N'最高借貸金額 - HKD萬')
					
					;WITH cteAgentInfo AS (
							
							SELECT @sAgentInfoRID_IOUMaxAmount preferenceRID, CAST(cast (  tmpsapd.RecNumeric /10000  AS NUMERIC(18,1)) AS nvarchar(30))+N'萬' RecValue
							FROM  #tmpSetAgentPreferenceDtl tmpsapd 
							WHERE tmpsapd.RecSystemType='AgentInfo' AND tmpsapd.RecCode='IOUMaxAmount' 							
						)
						INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											cte.preferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										FROM cteAgentInfo cte


							END
                            
						 

						END

						BEGIN --加臨時額次數
							IF @pProcessCode='eCreditTran' BEGIN
								
							;WITH cteData AS
							(
								SELECT 
									   ISNULL(ect.wCreditPresetAmt, 0) AS wCreditCapitalPresetAmt									
								FROM RollsMary.dbo.eCreditTran AS ect
								INNER JOIN RollsMary.dbo.mSettlePeriod AS msp ON ect.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
								LEFT JOIN RollsMary.dbo.eCreditTranPreset AS ectp
									ON ectp.wCreditTranRefRID = ect.RowID
								WHERE ect.wAgentCodeIn = @pAgentCodeIn
							)     
								INSERT INTO #tmpSetAgentPreferenceDtl
								(
									RowID,
									RefRid,
									RefTable,
									RecStatus,
									RecSystemType,
									RecCode,
									RecDataType,
									RecString,
									RecTimestamp,
									RecNumeric,
									RecRemark,
									UpdDt,
									RecordState
								)
								SELECT 0 AS RowID,
									@pAgentCodeIn AS RefRID,
									'mAgent' AS RefTable,
									'A',
									'AgentInfo' AS SystemType,
									'CreditPresetAmtIncreaseCnt' RecCode,
									'RecNumeric' RecDataType,
									'' AS RecString,
									NULL AS RecTimestamp,
									COUNT(IIF(d.wCreditCapitalPresetAmt > 0, 1, NULL))   AS RecNumeric,
									'' AS RecRemark,
									@sNow AS UpdDt,
									'I' AS RecordState									
								FROM cteData AS d

					 DECLARE @sAgentInfoRID_CreditPresetAmtIncreaseCnt BIGINT=	(SELECT RowID FROM dbo.PreferenceSetting WHERE CName=N'加臨時額次數')
					 					
					;WITH cteAgentInfo AS (
							
							SELECT @sAgentInfoRID_CreditPresetAmtIncreaseCnt preferenceRID, CAST(cast (  tmpsapd.RecNumeric  AS int) AS nvarchar(30))+N'次' RecValue
							FROM  #tmpSetAgentPreferenceDtl tmpsapd 
							WHERE tmpsapd.RecSystemType='AgentInfo' AND tmpsapd.RecCode='CreditPresetAmtIncreaseCnt' 							
						)
							INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											cte.preferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										FROM cteAgentInfo cte



							END
                            
						END

						BEGIN --加額次數
							IF @pProcessCode='eCreditTran' BEGIN
								
								;WITH cteData AS
								(
									SELECT ISNULL(ect.wCreditAmtDiff, 0) + ISNULL(ect.wCreditCapitalAmtDiff, 0) + ISNULL(ect.wCapitalAmtDiff, 0) + ISNULL(ect.wForeignCapitalAmtDiff, 0)
										   + ISNULL(ect.wMasterCasinoCreditAmtDiff, 0) + ISNULL(ect.wMthInterestAmtDiff, 0) + ISNULL(ect.wPokerCreditAmtDiff,0) AS wTotalAmtDiff
									FROM RollsMary.dbo.eCreditTran AS ect
									INNER JOIN  RollsMary.dbo.mSettlePeriod AS msp ON ect.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
									LEFT JOIN  RollsMary.dbo.eCreditTranPreset AS ectp
										ON ectp.wCreditTranRefRID = ect.RowID
									WHERE ect.wAgentCodeIn = @pAgentCodeIn
								)     
								INSERT INTO #tmpSetAgentPreferenceDtl
								(
									RowID,
									RefRid,
									RefTable,
									RecStatus,
									RecSystemType,
									RecCode,
									RecDataType,
									RecString,
									RecTimestamp,
									RecNumeric,
									RecRemark,
									UpdDt,
									RecordState
								)
								SELECT 0 AS RowID,
									@pAgentCodeIn AS RefRID,
									'mAgent' AS RefTable,
									'A',
									'AgentInfo' AS RecSystemType,
									'CreditIncreaseCnt' RecCode,
									'RecNumeric' RecDataType,
									'' AS RecString,
									NULL AS RecTimestamp,
									 COUNT(IIF(d.wTotalAmtDiff > 0, 1, NULL))  AS RecNumeric,
									'' AS RecRemark,
									@sNow AS UpdDt,
									'I' AS RecordState		
									FROM cteData AS d    
									

					DECLARE @sAgentInfoRID_CreditIncreaseCnt BIGINT=(SELECT RowID FROM dbo.PreferenceSetting WHERE CName=N'加額次數');
					 					
					;WITH cteAgentInfo AS (
							
							SELECT @sAgentInfoRID_CreditIncreaseCnt preferenceRID, CAST(cast (  tmpsapd.RecNumeric  AS int) AS nvarchar(30))+N'次' RecValue
							FROM  #tmpSetAgentPreferenceDtl tmpsapd 
							WHERE tmpsapd.RecSystemType='AgentInfo' AND tmpsapd.RecCode='CreditIncreaseCnt' 							
						)
							INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											cte.preferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										FROM cteAgentInfo cte




							END
                            
						END

						BEGIN --自賭習慣 Y/N
							PRINT N'自賭習慣 Y/N'


						END						 

			END

			BEGIN --戶口操作個性
					BEGIN--喜歡處理存取業務場館
						IF @pProcessCode='eChipTran' BEGIN
							
							SELECT @sPreferenceRID=RowID FROM dbo.PreferenceSetting WHERE CName=N'喜歡處理存取業務場館' AND RecStatus='A'

							;WITH cteCageChipCnt AS(
								SELECT ct.wCageCodeIn,COUNT(1) chipCnt FROM RollsMary.dbo.eChipTran ct
									WHERE ct.wAgentCodeIn=@pAgentCodeIn
									GROUP BY ct.wCageCodeIn					
							)

							INSERT INTO #DataSet_SetPreferenceTran
							(
								RowID,
								RefTable,
								RefRid,
								PreferenceRID,
								PreferenceType,
								IsLike,
								IsOther,
								RecValue,
								RecValueNum,
								Remark,
								RecStatus,
								SysPage,
								UpdBy,
								UpdDT,
								UUID,
								DeptCode,
								RecordState
							)				   
							SELECT TOP 1
								0  AS RowID,
								'mAgent' RefTable,
								@pAgentCodeIn RefRid,
								@sPreferenceRID AS PreferenceRID,
								'SYSTEM' PreferenceType,
								'' AS IsLike,
								'Y' IsOther,
								mc.wCName AS RecValue,
								0 AS RecValueNum,
								'' Remark,
								'A' RecStatus,
								'' SysPage,
								0 AS UpdBy,
								@sNow UpdDT,
								'' AS UUID,
								''DeptCode,
								'I' AS RecordState
								FROM cteCageChipCnt ccc
								INNER JOIN RollsMary.dbo.mCage mc ON mc.wCageCodeIn=ccc.wCageCodeIn
								order BY chipCnt desc
						END

					END
                        
					BEGIN --取現金金額
							--SELECT @sPreferenceRID=RowID FROM dbo.PreferenceSetting WHERE CName= AND RecStatus='A'
							IF @pProcessCode='eChipTran' BEGIN
								DECLARE @sTotalExtractCnt INT

								SELECT @sTotalExtractCnt=  COUNT(1) FROM RollsMary.dbo.eChipTran 
									WHERE wAgentCodeIn=@pAgentCodeIn
									AND wTranType='CR'  AND wIsInternal = 'N'  AND wType = 'B'
																

								;WITH cteData AS(						
								SELECT 	COUNT(1) AS ChipTranCnt,
										N'1000萬以下'AS Range,
										CAST(   CAST(	CAST(COUNT(1) AS NUMERIC(17,1))*100 /@sTotalExtractCnt  AS NUMERIC(17,1))AS NVARCHAR(40)) +'%' AS RecValue																
									FROM RollsMary.dbo.eChipTran 
									WHERE wAgentCodeIn=@pAgentCodeIn
									AND wTranType='CR'  AND wIsInternal = 'N'  AND wType = 'B'
									AND (wCashChip*wFxRate)<10000000 						
									UNION ALL
									SELECT 
										COUNT(1) AS ChipTranCnt,
										  N'1000萬-5000萬' AS Range,
										  CAST(	 CAST(	CAST(COUNT(1) AS NUMERIC(17,1))*100 /@sTotalExtractCnt  AS NUMERIC(17,1))AS NVARCHAR(40)) +'%' AS RecValue													
									FROM RollsMary.dbo.eChipTran 
									WHERE wAgentCodeIn=@pAgentCodeIn
									AND wTranType='CR' and (wCashChip*wFxRate)>50000000	 AND wIsInternal = 'N'  AND wType = 'B'
										UNION ALL 
									SELECT 
											COUNT(1) AS ChipTranCnt,
											N'5000萬以上' AS Range,
											CAST( CAST(	CAST(COUNT(1) AS NUMERIC(17,1))*100 /@sTotalExtractCnt  AS NUMERIC(17,1))AS NVARCHAR(40)) +'%' AS RecValue									
									FROM RollsMary.dbo.eChipTran 
									WHERE wAgentCodeIn=@pAgentCodeIn
									AND wTranType='CR'  AND wIsInternal = 'N'  AND wType = 'B'
									AND (wCashChip*wFxRate)>=10000000  AND (wCashChip*wFxRate)<=50000000 
							
							)
							INSERT INTO #DataSet_SetPreferenceTran
								(
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)		
							 SELECT 
										0  AS RowID,
										'mAgent' RefTable,
										@pAgentCodeIn RefRid,
										ps.RowID AS PreferenceRID,
										'SYSTEM' PreferenceType,
										'' AS IsLike,
										'N' IsOther,
										RecValue AS RecValue,	
										0 AS RecValueNum,
										'' Remark,
										'A' RecStatus,
										'' SysPage,
										0 AS UpdBy,
										@sNow UpdDT,
										'' AS UUID,
										''DeptCode,
										'I' AS RecordState		
									FROM cteData
									INNER JOIN sunerp.dbo.PreferenceSetting ps ON ps.CName=cteData.Range AND ps.RecStatus='A'
									INNER JOIN sunerp.dbo.PreferenceSetting parent ON ps.ParentCd=parent.PreferenceCd AND parent.CName=N'取現金金額' AND parent.RecStatus='A'
									WHERE cteData.ChipTranCnt>0
							End



					END

					BEGIN --主要取現金幣值
                        IF @pProcessCode='eChipTran' BEGIN
							INSERT INTO #tmpSetAgentPreferenceDtl
							(
								RowID,
								RefRid,
								RefTable,
								RecStatus,
								RecSystemType,
								RecCode,
								RecDataType,
								RecString,
								RecTimestamp,
								RecNumeric,
								RecRemark,
								UpdDt,
								RecordState
							)
							SELECT 0 AS RowID,
										@pAgentCodeIn AS RefRID,
										'mAgent' AS RefTable,
										'A',
										'AgentInfo_MainCrAmountByCurr' AS RecSystemType,
										 ect.wChipCode RecCode,
										'RecNumeric' RecDataType,
										'' AS RecString,
										NULL AS RecTimestamp,
										SUM(wCashChip * wFxRate)  AS RecNumeric,
										'' AS RecRemark,
										@sNow AS UpdDt,
										'I' AS RecordState		
								-- wCashChipHKD ,ISNULL(mll.wTitle,wChipCode) wTitle
								FROM RollsMary.dbo.eChipTran 		ect
								WHERE wAgentCodeIn='1000010180'
								AND wTranType='CR'   AND wIsInternal = 'N'  AND ect.wType = 'B'
								GROUP BY wChipCode
								
							
							DECLARE @sMainCrAmountByCurr_USD BIGINT =	(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
								INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND [ps2].[CName]=N'美金'
								WHERE ps.CName=N'主要取現金幣值')
								
							DECLARE @sMainCrAmountByCurr_PHP BIGINT=(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
								INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND [ps2].[CName]=N'披索'
								WHERE ps.CName=N'主要取現金幣值')
															
							DECLARE @sMainCrAmountByCurr_HKD BIGINT=	(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
								INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND [ps2].[CName]=N'港幣'
								WHERE ps.CName=N'主要取現金幣值')
							
							DECLARE @sMainCrAmountByCurr_Other BIGINT=	(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
								INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND [ps2].[CName]=N'沒有特定'
								WHERE ps.CName=N'主要取現金幣值')
							

							;WITH cteTotal AS (
								SELECT SUM(RecNumeric) AS totalAmt FROM #tmpSetAgentPreferenceDtl WHERE RecSystemType='AgentInfo_MainCrAmountByCurr'							
							),cteAgentInfo AS (
								SELECT  @sMainCrAmountByCurr_HKD preferenceRID,CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta
								WHERE RecSystemType='AgentInfo_MainCrAmountByCurr' AND RecCode='HKD'
								UNION ALL
                                SELECT  @sMainCrAmountByCurr_USD preferenceRID,CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal  cteta
								WHERE RecSystemType='AgentInfo_MainCrAmountByCurr' AND RecCode='USD'
								UNION ALL
                                SELECT @sMainCrAmountByCurr_PHP preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta 
								WHERE RecSystemType='AgentInfo_MainCrAmountByCurr' AND RecCode='PHP'								
								UNION ALL
                                SELECT @sMainCrAmountByCurr_Other preferenceRID,CAST( CAST( SUM(tmpsapd.RecNumeric)/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta
								WHERE RecSystemType='AgentInfo_MainCrAmountByCurr' AND RecCode NOT IN ('HKD','USD','PHP')
								GROUP BY cteta.totalAmt
							)
							INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											cte.preferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										FROM cteAgentInfo cte
						


						END

					END         
						
					BEGIN --取款種類
						PRINT N'取款種類'
						 IF @pProcessCode='eChipTran'BEGIN

						DECLARE @sCashChipPreferenceSettingRID bigint=(SELECT TOP 1 ps2.RowID FROM dbo.PreferenceSetting  ps
																	  INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'現金碼'							
																		WHERE ps.CName=N'取款種類');


						DECLARE @sChipPreferenceSettingRID bigint=(SELECT TOP 1 ps2.RowID FROM dbo.PreferenceSetting  ps
																	  INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'現金'							
																		WHERE ps.CName=N'取款種類');

						WITH cteTotalCashChip AS (
						SELECT  SUM( CASE WHEN ISNULL(erc.RowID,0)=0 THEN 0 else ect.wCashChip * cr.wFxRate END )  wCashChip,
								SUM( ect.wCashChip   * cr.wFxRate )  AS totalCashChip						 
						FROM RollsMary.dbo.eChipTran ect
						left JOIN RollsMary.dbo.eRollingCentreDtl  erc ON erc.wGuid=ect.wGuid
						left JOIN #tmpCurrRate  cr ON cr.wCurrCode = ect.wCurrCode 								
						WHERE ect.wAgentCodeIn=@pAgentCodeIn
						)
						INSERT INTO #DataSet_SetPreferenceTran
								(
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)		
									SELECT 
										0  AS RowID,
										'mAgent' RefTable,
										@pAgentCodeIn RefRid,
										@sCashChipPreferenceSettingRID AS PreferenceRID,
										'SYSTEM' PreferenceType,
										'' AS IsLike,
										'N' IsOther,									
										cast ( cast (wCashChip/totalCashChip *100 AS NUMERIC(18,2)) AS  NVARCHAR(30)) +'%' AS RecValue,	
										0 AS RecValueNum,
										'' Remark,
										'A' RecStatus,
										'' SysPage,
										0 AS UpdBy,
										@sNow UpdDT,
										'' AS UUID,
										''DeptCode,
										'I' AS RecordState	
						 FROM cteTotalCashChip
						UNION ALL   
							SELECT 
										0  AS RowID,
										'mAgent' RefTable,
										@pAgentCodeIn RefRid,
										@sChipPreferenceSettingRID AS PreferenceRID,
										'SYSTEM' PreferenceType,
										'' AS IsLike,
										'N' IsOther,									
										cast ( cast ( (totalCashChip-wCashChip)/totalCashChip *100  AS NUMERIC(18,2))AS  NVARCHAR(30)) +'%' AS RecValue,	
										0 AS RecValueNum,
										'' Remark,
										'A' RecStatus,
										'' SysPage,
										0 AS UpdBy,
										@sNow UpdDT,
										'' AS UUID,
										''DeptCode,
										'I' AS RecordState	
							 FROM cteTotalCashChip

					END                    

					END

					BEGIN --存現金金額(HKD)
						IF @pProcessCode='eChipTran' BEGIN
							DECLARE @sCSTotal INT =( SELECT COUNT(1)csCnt								
									FROM RollsMary.dbo.eChipTran 
									WHERE wAgentCodeIn='1000010180'
									AND wTranType='CS'   AND wIsInternal = 'N'  AND wType = 'B'
							)
			

							;WITH cteResult AS (							
									SELECT  N'1000萬以下' Range, COUNT(1)csCnt								
									FROM RollsMary.dbo.eChipTran 
									WHERE wAgentCodeIn='1000010180'
									AND wTranType='CS'   AND wIsInternal = 'N'  AND wType = 'B'
									AND (wCashChip*wFxRate)<10000000 
									UNION ALL
									SELECT	 N'1001萬-5000萬' Range, COUNT(1) csCnt								
									FROM RollsMary.dbo.eChipTran 
									WHERE wAgentCodeIn='1000010180'
									AND wTranType='CS'   AND wIsInternal = 'N'  AND wType = 'B'
									AND (wCashChip*wFxRate)>=10000000  AND (wCashChip*wFxRate)<=50000000 
									UNION ALL
									SELECT	 N'5001萬-1億' Range, COUNT(1) csCnt								
									FROM RollsMary.dbo.eChipTran 
									WHERE wAgentCodeIn='1000010180'
									AND wTranType='CS'  AND wIsInternal = 'N'  AND wType = 'B' AND
									 (wCashChip*wFxRate)>50000000  AND (wCashChip*wFxRate)<=100000000 
									UNION ALL
									SELECT N'1億以上' Range, COUNT(1) csCnt								
									FROM RollsMary.dbo.eChipTran 
									WHERE wAgentCodeIn='1000010180' AND wIsInternal = 'N'  AND wType = 'B'
									AND wTranType='CS' and (wCashChip*wFxRate)>100000000 
							)	   
							INSERT INTO #DataSet_SetPreferenceTran
								(
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)		
								SELECT 
										0  AS RowID,
										'mAgent' RefTable,
										@pAgentCodeIn RefRid,
										ps.RowID AS PreferenceRID,
										'SYSTEM' PreferenceType,
										'' AS IsLike,
										'N' IsOther,									
										CAST(CAST(	CAST(csCnt AS NUMERIC(17,1))*100 /@sCSTotal  AS NUMERIC(17,1)) AS  NVARCHAR(20)) +'%' AS RecValue,	
										0 AS RecValueNum,
										'' Remark,
										'A' RecStatus,
										'' SysPage,
										0 AS UpdBy,
										@sNow UpdDT,
										'' AS UUID,
										''DeptCode,
										'I' AS RecordState		
								FROM cteResult cter
								INNER JOIN sunerp.dbo.PreferenceSetting ps ON ps.CName=cter.Range AND ps.RecStatus='A'
								INNER JOIN sunerp.dbo.PreferenceSetting parent ON ps.ParentCd=parent.PreferenceCd AND parent.CName=N'存現金金額(HKD)' AND parent.RecStatus='A'
								WHERE cter.csCnt>0
						END
                        		
					END

					BEGIN --主要存現金貨幣類型
						IF @pProcessCode='eChipTran' BEGIN
							
							INSERT INTO #tmpSetAgentPreferenceDtl
							(
								RowID,
								RefRid,
								RefTable,
								RecStatus,
								RecSystemType,
								RecCode,
								RecDataType,
								RecString,
								RecTimestamp,
								RecNumeric,
								RecRemark,
								UpdDt,
								RecordState
							)
							SELECT 0 AS RowID,
										@pAgentCodeIn AS RefRID,
										'mAgent' AS RefTable,
										'A',
										'AgentInfo_MainCsAmountByCurr' AS RecSystemType,
										wChipCode RecCode,
										'RecNumeric' RecDataType,
										'' AS RecString,
										NULL AS RecTimestamp,
										SUM(wCashChip * wFxRate)  AS RecNumeric,
										'' AS RecRemark,
										@sNow AS UpdDt,
										'I' AS RecordState		
								FROM RollsMary.dbo.eChipTran 
								WHERE wAgentCodeIn=@pAgentCodeIn
								AND wTranType='CS' AND wIsInternal = 'N'  AND wType = 'B'
								GROUP BY wChipCode


					
							DECLARE @sMainCsAmountByCurr_USD BIGINT =	(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
								INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND [ps2].[CName]=N'美金'
								WHERE ps.CName=N'主要存現金貨幣類型')
								
							DECLARE @sMainCsAmountByCurr_PHP BIGINT=(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
								INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND [ps2].[CName]=N'披索'
								WHERE ps.CName=N'主要存現金貨幣類型')
															
							DECLARE @sMainCsAmountByCurr_HKD BIGINT=	(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
								INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND [ps2].[CName]=N'港幣'
								WHERE ps.CName=N'主要存現金貨幣類型')
							
							DECLARE @sMainCsAmountByCurr_Other BIGINT=	(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
								INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND [ps2].[CName]=N'沒有特定'
								WHERE ps.CName=N'主要存現金貨幣類型')


							;WITH cteTotal AS (
								SELECT SUM(RecNumeric) AS totalAmt FROM #tmpSetAgentPreferenceDtl WHERE RecSystemType='AgentInfo_MainCsAmountByCurr'							
							),cteAgentInfo AS (
								SELECT  @sMainCsAmountByCurr_HKD preferenceRID,CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta
								WHERE RecSystemType='AgentInfo_MainCsAmountByCurr' AND RecCode='HKD'
								UNION ALL
                                SELECT  @sMainCsAmountByCurr_USD preferenceRID,CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal  cteta
								WHERE RecSystemType='AgentInfo_MainCsAmountByCurr' AND RecCode='USD'
								UNION ALL
                                SELECT @sMainCsAmountByCurr_PHP preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta 
								WHERE RecSystemType='AgentInfo_MainCsAmountByCurr' AND RecCode='PHP'								
								UNION ALL
                                SELECT @sMainCsAmountByCurr_Other preferenceRID,CAST( CAST( SUM(tmpsapd.RecNumeric)/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta
								WHERE RecSystemType='AgentInfo_MainCsAmountByCurr' AND RecCode NOT IN ('HKD','USD','PHP')
								GROUP BY cteta.totalAmt
							)
							INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											cte.preferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										FROM cteAgentInfo cte
						


						END
                        
					END

					BEGIN --存款種類
						PRINT N'存款種類'
						 IF @pProcessCode='eChipTran' BEGIN



							  ;WITH cteResult AS (							
										SELECT wStoreType,
											   SUM(wCashChip * wFxRate) RecNumeric
										FROM RollsMary.dbo.eChipTran  
										WHERE wAgentCodeIn=@pAgentCodeIn 
										AND wTranType='CS' AND wIsInternal = 'N'  AND wType = 'B' 
										AND wStoreType IN ('WIN','STORE_C','STORE_CH')
										GROUP BY wStoreType
								)
								INSERT INTO #tmpSetAgentPreferenceDtl
							(
								RowID,
								RefRid,
								RefTable,
								RecStatus,
								RecSystemType,
								RecCode,
								RecDataType,
								RecString,
								RecTimestamp,
								RecNumeric,
								RecRemark,
								UpdDt,
								RecordState
							)
							SELECT 0 AS RowID,
										@pAgentCodeIn AS RefRID,
										'mAgent' AS RefTable,
										'A',
										'agentPreference_CsAmountByStoreType' AS RecSystemType,
										wStoreType RecCode,
										'RecNumeric' RecDataType,
										'' AS RecString,
										NULL AS RecTimestamp,
										RecNumeric  AS RecNumeric,
										'' AS RecRemark,
										@sNow AS UpdDt,
										'I' AS RecordState		
								FROM cteResult cter



									
							DECLARE @sCsAmountByStoreType_STORE_C BIGINT=	(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
								INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND [ps2].[CName]=N'現金'
								WHERE ps.CName=N'存款種類')

							DECLARE @sCsAmountByStoreType_WIN BIGINT=	(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
								INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND [ps2].[CName]=N'籌碼'
								WHERE ps.CName=N'存款種類')

							DECLARE @sCsAmountByStoreType_STORE_CH BIGINT=	(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
								INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd =ps.PreferenceCd AND [ps2].[CName]=N'本票'
								WHERE ps.CName=N'存款種類')



							;WITH cteTotal AS (
								SELECT SUM(RecNumeric) AS totalAmt FROM #tmpSetAgentPreferenceDtl WHERE RecSystemType='agentPreference_CsAmountByStoreType'							
							),cteAgentInfo AS (
								SELECT  @sCsAmountByStoreType_STORE_C preferenceRID,CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta
								WHERE RecSystemType='agentPreference_CsAmountByStoreType' AND RecCode='STORE_C'
								UNION ALL
                                SELECT  @sCsAmountByStoreType_STORE_CH preferenceRID,CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal  cteta
								WHERE RecSystemType='agentPreference_CsAmountByStoreType' AND RecCode='STORE_CH'
								UNION ALL
                                SELECT @sCsAmountByStoreType_WIN preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta 
								WHERE RecSystemType='agentPreference_CsAmountByStoreType' AND RecCode='WIN'							
							
							)
							INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											cte.preferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										FROM cteAgentInfo cte
						

						  END                          
						  							
					END

					BEGIN --戶口交易操作人
							PRINT N'戶口交易操作人'
							


					END

					BEGIN --澳門去過之場館 - 按場次比例
						IF @pProcessCode='eRollTran' BEGIN

								SELECT @sPreferenceRID=ps.RowID  FROM  dbo.PreferenceSetting  ps
								INNER JOIN dbo.PreferenceSetting parent ON parent.PreferenceCd=ps.ParentCd AND parent.RecStatus='A'
								WHERE ps.CName=N'澳門去過之場館 - 按場次比例' AND ps.RecStatus='A' AND parent.CName=N'戶口操作個性'	

								;WITH cteTotal AS (
										SELECT  COUNT(1) totalCnt FROM RollsMary.dbo.eRollTran W
												INNER JOIN RollsMary.dbo.mCage mc ON mc.wCageCodeIn=w.wCageCodeIn
												WHERE wAgentCodeIn=@pAgentCodeIn AND W.wShift<=3		
								),cteResult AS (
										SELECT  W.wCageCodeIn ,mc.wCName,COUNT(1) cnt
										FROM RollsMary.dbo.eRollTran W 
										INNER JOIN RollsMary.dbo.mCage mc ON mc.wCageCodeIn=w.wCageCodeIn
										WHERE wAgentCodeIn=@pAgentCodeIn AND W.wShift<=3
										GROUP BY W.wCageCodeIn,mc.wCName
								)
								/*
								INSERT INTO #DataSet_SetPreferenceTran
								(
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)			*/	   
								SELECT 
										0  AS RowID,
										'mAgent' RefTable,
										@pAgentCodeIn RefRid,
										@sPreferenceRID AS PreferenceRID,
										'SYSTEM' PreferenceType,
										'' AS IsLike,
										'Y' IsOther, 
										cter.wCName+' '+ CAST(CAST((CAST(cter.cnt AS NUMERIC(17,1))*100)/ctet.totalCnt AS  NUMERIC(17,1)) AS NVARCHAR(40))  +'%' AS RecValue,		
										0 AS RecValueNum,
										'' Remark,
										'A' RecStatus,
										'' SysPage,
										0 AS UpdBy,
										@sNow UpdDT,
										'' AS UUID,
										''DeptCode,
										'I' AS RecordState		
								FROM cteResult cter,cteTotal ctet
					

					SELECT * FROM dbo.PreferenceSetting WHERE RowID='96'

					SELECT * FROM dbo.PreferenceSetting WHERE PreferenceCd LIKE '5_96%'
						END                       
						
				    END  
					
					BEGIN --開工地區 - 按轉碼比例								
						  IF @pProcessCode='eOPTranDtlSection' OR @pProcessCode='mAgentBalRollingDay' OR @pProcessCode='mAgentBalRollingMonth' BEGIN
								SELECT @sPreferenceRID=ps.RowID  FROM  dbo.PreferenceSetting  ps
								INNER JOIN dbo.PreferenceSetting parent ON parent.PreferenceCd=ps.ParentCd AND parent.RecStatus='A'
								WHERE ps.CName=N'開工地區 - 按轉碼比例' AND ps.RecStatus='A' AND parent.CName=N'戶口操作個性'		

								;WITH cteCageCodeIn AS (
									SELECT mcage.wCageCodeIn,mcage.wCName FROM RollsMary.dbo.mCage mcage
									INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=mcage.wCompNo AND mc.wLocation='macau'

								),cteGrpAmount AS (
									SELECT 'Y' wShowType,
										   ctecci.wCageCodeIn,
										   ctecci.wCName,
										   SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv))) AS wRollingHKD,
										   'Rolling' wAmountType
									FROM RollsMary.opt.eOPTranDtlSection AS eotd
									INNER JOIN RollsMary.dbo.mSettlePeriod AS msp
										ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn					
									LEFT JOIN #tmpCurrRate AS curr
										ON eotd.wCustCurrCode = curr.wCurrCode
									INNER JOIN cteCageCodeIn AS ctecci
										ON ctecci.wCageCodeIn = eotd.wCageCodeIn
									WHERE
										--eotd.wStatusOperate NOT IN ('4', '9')
										eotd.wStatusPlace = 2
										AND eotd.wStatusOperate = 11
									   AND eotd.wAgentCodeIn =@pAgentCodeIn
										AND eotd.wRolling <> 0
									GROUP BY ctecci.wCageCodeIn,ctecci.wCName
								UNION ALL
									SELECT 'A',
											ctecci.wCageCodeIn,
											ctecci.wCName,
										   SUM(mabrm.wRollingAPlayHKD_WithoutInstant),
										   'Rolling' wAmountType
									FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm									
									INNER JOIN cteCageCodeIn AS ctecci
											ON ctecci.wCageCodeIn = mabrm.wCageCodeIn
										WHERE mabrm.wAgentCodeIn=@pAgentCodeIn
									GROUP BY ctecci.wCageCodeIn,ctecci.wCName
								UNION ALL
									SELECT 'B',
											 ctecci.wCageCodeIn,
							  				 ctecci.wCName,
											  SUM(mabrm.wRollingBPlayHKD_WithoutInstant),
											 'Rolling' wAmountType
									FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm			
									INNER JOIN cteCageCodeIn AS ctecci
											ON ctecci.wCageCodeIn = mabrm.wCageCodeIn
									WHERE mabrm.wAgentCodeIn=@pAgentCodeIn
									GROUP BY ctecci.wCageCodeIn,ctecci.wCName
								UNION ALL
									SELECT 'F',
									   ctecci.wCageCodeIn,
										ctecci.wCName,
									   SUM(mabrd.wForeignTranHKD) AS wRollingHKD,
									   'Rolling' wAmountType
									FROM RollsMary.dbo.mAgentBalRollingDay AS mabrd				
									INNER JOIN cteCageCodeIn AS ctecci
											ON ctecci.wCageCodeIn = mabrd.wCageCodeIn
									WHERE mabrd.wAgentCodeIn=@pAgentCodeIn
									GROUP BY ctecci.wCageCodeIn,ctecci.wCName
								),cteTotal AS(
									SELECT SUM(ctegabc.wRollingHKD) wTotalRollingHKD FROM cteGrpAmount ctegabc						
															),cteGrpAmountByCage AS (
									SELECT wCageCodeIn,ctegabc.wCName,SUM(ctegabc.wRollingHKD) wRollingHKD FROM cteGrpAmount ctegabc						
									GROUP BY ctegabc.wCageCodeIn,ctegabc.wCName
								)
								INSERT INTO #DataSet_SetPreferenceTran
								(
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)				   
								SELECT 
										0  AS RowID,
										'mAgent' RefTable,
										@pAgentCodeIn RefRid,
										@sPreferenceRID AS PreferenceRID,
										'SYSTEM' PreferenceType,
										'' AS IsLike,
										'Y' IsOther,
										ctegabc.wCName+' '+ CAST(CAST((ctegabc.wRollingHKD*100  /ctet.wTotalRollingHKD)AS  NUMERIC(17,1)) AS NVARCHAR(40))  +'%' AS RecValue,	
										0 AS RecValueNum,
										'' Remark,
										'A' RecStatus,
										'' SysPage,
										0 AS UpdBy,
										@sNow UpdDT,
										'' AS UUID,
										''DeptCode,
										'I' AS RecordState															
								FROM  cteGrpAmountByCage ctegabc,
							  		  cteTotal ctet
								WHERE ctegabc.wRollingHKD > 0 AND CAST((ctegabc.wRollingHKD*100  /ctet.wTotalRollingHKD)AS  NUMERIC(17,1))>0		

						  END
							
					END

				 END

			BEGIN--賬房交易個性
					BEGIN --客人離場贏錢操作
						PRINT N'客人離場贏錢操作'
					END
					
					BEGIN --喜歡開工地點
						  IF @pProcessCode='eRollTran' BEGIN
								SELECT @sPreferenceRID=ps.RowID  FROM  dbo.PreferenceSetting  ps
								INNER JOIN dbo.PreferenceSetting parent ON parent.PreferenceCd=ps.ParentCd AND parent.RecStatus='A'
								WHERE ps.CName=N'喜歡開工地點' AND ps.RecStatus='A' AND parent.CName=N'開工個性'	

								;WITH cteTotal AS (
										SELECT  COUNT(1) totalCnt FROM RollsMary.dbo.eRollTran W
												INNER JOIN RollsMary.dbo.mCage mc ON mc.wCageCodeIn=w.wCageCodeIn
												WHERE wAgentCodeIn=@pAgentCodeIn AND W.wShift<=3		
								),cteResult AS (
										SELECT   TOP 1 W.wCageCodeIn ,mc.wCName,COUNT(1) cnt
										FROM RollsMary.dbo.eRollTran W 
										INNER JOIN RollsMary.dbo.mCage mc ON mc.wCageCodeIn=w.wCageCodeIn
										WHERE wAgentCodeIn=@pAgentCodeIn AND W.wShift<=3
										GROUP BY W.wCageCodeIn,mc.wCName
										ORDER BY COUNT(1) desc
								)
								INSERT INTO #DataSet_SetPreferenceTran
								(
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)				   
								SELECT
										0  AS RowID,
										'mAgent' RefTable,
										@pAgentCodeIn RefRid,
										@sPreferenceRID AS PreferenceRID,
										'SYSTEM' PreferenceType,
										'' AS IsLike,
										'Y' IsOther, 
										cter.wCName AS RecValue,		
										0 AS RecValueNum,
										'' Remark,
										'A' RecStatus,
										'' SysPage,
										0 AS UpdBy,
										@sNow UpdDT,
										'' AS UUID,
										''DeptCode,
										'I' AS RecordState		
								FROM cteResult cter,cteTotal ctet		
								WHERE cnt>0


						  END
							
					END

					BEGIN --戶口主要客源國籍
						IF @pProcessCode='mCustomer' BEGIN
							SELECT @sPreferenceRID=ps.RowID  FROM  dbo.PreferenceSetting  ps
							INNER JOIN dbo.PreferenceSetting parent ON parent.PreferenceCd=ps.ParentCd AND parent.RecStatus='A'
							WHERE ps.CName=N'戶口主要客源國籍' AND ps.RecStatus='A' AND parent.CName=N'開工個性'	
							

							;WITH cteTotalCnt AS(
									SELECT COUNT(1) TotalCnt FROM RollsMary.dbo.mCustomer  mc
									INNER JOIN RollsMary.dbo.mCountry mcoun ON mc.wIDNationality=mcoun.wCountryCode
									WHERE wAgentCodeIn=@pAgentCodeIn AND ISNULL(wIsTelbet,'N') <> 'Y' AND wIsCertification='Y' AND ISNULL(wIDNationality,'')<>'' 								
								),cteGrpNationalityCnt AS (
									SELECT wIDNationality,mcoun.wCName,COUNT(1) Cnt FROM RollsMary.dbo.mCustomer  mc
									INNER JOIN RollsMary.dbo.mCountry mcoun ON mc.wIDNationality=mcoun.wCountryCode
									WHERE wAgentCodeIn=@pAgentCodeIn AND ISNULL(wIsTelbet,'N') <> 'Y' AND wIsCertification='Y' AND ISNULL(wIDNationality,'')<>'' 
									GROUP BY wIDNationality ,mcoun.wCName
								)		
								INSERT INTO #DataSet_SetPreferenceTran
								(
								RowID,
								RefTable,
								RefRid,
								PreferenceRID,
								PreferenceType,
								IsLike,
								IsOther,
								RecValue,
								RecValueNum,
								Remark,
								RecStatus,
								SysPage,
								UpdBy,
								UpdDT,
								UUID,
								DeptCode,
								RecordState
							)				   
							SELECT
									0  AS RowID,
									'mAgent' RefTable,
									@pAgentCodeIn RefRid,
									@sPreferenceRID AS PreferenceRID,
									'SYSTEM' PreferenceType,
									'' AS IsLike,
									'Y' IsOther, 
								     ctegnc.wCName AS RecValue,		
									0 AS RecValueNum,
									'' Remark,
									'A' RecStatus,
									'' SysPage,
									0 AS UpdBy,
									@sNow UpdDT,
									'' AS UUID,
									''DeptCode,
									'I' AS RecordState	
								FROM cteGrpNationalityCnt ctegnc
						END                        							
					END

					BEGIN --開工地區
						IF @pProcessCode='eRollTran' BEGIN

							SELECT @sPreferenceRID=ps.RowID  FROM  dbo.PreferenceSetting  ps
							INNER JOIN dbo.PreferenceSetting parent ON parent.PreferenceCd=ps.ParentCd AND parent.RecStatus='A'
							WHERE ps.CName=N'開工地區' AND ps.RecStatus='A' AND parent.CName=N'開工個性'	

						
							
							SELECT ps.CName,ps2.* FROM dbo.PreferenceSetting ps
							INNER JOIN dbo.PreferenceSetting ps2 ON ps.PreferenceCd=ps2.ParentCd AND ps2.PreferenceType='SYSTEM'
							WHERE ps.PreferenceType='SYSTEM'

							;WITH cteTotal AS (
									SELECT  COUNT(1) totalCnt FROM RollsMary.dbo.eRollTran W
											INNER JOIN RollsMary.dbo.mCage mc ON mc.wCageCodeIn=w.wCageCodeIn
											WHERE wAgentCodeIn=@pAgentCodeIn AND W.wShift<=3		
							),cteResult AS (
									SELECT  W.wCageCodeIn ,mc.wCName,COUNT(1) cnt
									FROM RollsMary.dbo.eRollTran W 
									INNER JOIN RollsMary.dbo.mCage mc ON mc.wCageCodeIn=w.wCageCodeIn
									WHERE wAgentCodeIn=@pAgentCodeIn AND W.wShift<=3
									GROUP BY W.wCageCodeIn,mc.wCName
								
							)
							INSERT INTO #DataSet_SetPreferenceTran
							(
								RowID,
								RefTable,
								RefRid,
								PreferenceRID,
								PreferenceType,
								IsLike,
								IsOther,
								RecValue,
								RecValueNum,
								Remark,
								RecStatus,
								SysPage,
								UpdBy,
								UpdDT,
								UUID,
								DeptCode,
								RecordState
							)				   
							SELECT
									0  AS RowID,
									'mAgent' RefTable,
									@pAgentCodeIn RefRid,
									@sPreferenceRID AS PreferenceRID,
									'SYSTEM' PreferenceType,
									'' AS IsLike,
									'Y' IsOther, 
									cter.wCName AS RecValue,		
									0 AS RecValueNum,
									'' Remark,
									'A' RecStatus,
									'' SysPage,
									0 AS UpdBy,
									@sNow UpdDT,
									'' AS UUID,
									''DeptCode,
									'I' AS RecordState		
							FROM cteResult cter,cteTotal ctet		
							WHERE cnt>0
						END
                        					
					END

					BEGIN --開工貨幣 - 按轉碼比例
						  IF @pProcessCode='eOPTranDtlSection' or @pProcessCode='mAgentBalRollingDay' OR @pProcessCode='mAgentBalRollingMonth'
									
									SELECT @sPreferenceRID=ps.RowID  FROM  dbo.PreferenceSetting  ps
									INNER JOIN dbo.PreferenceSetting parent ON parent.PreferenceCd=ps.ParentCd AND parent.RecStatus='A'
									WHERE ps.CName=N'開工貨幣 - 按轉碼比例' AND ps.RecStatus='A' AND parent.CName=N'開工個性'		
							
									;WITH cteRollingSummary AS(
												   SELECT 'Y' wShowType,
														   SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv))) wRollingHKD,							   
														   eotd.wCustCurrCode  wCurrCode
												   FROM  RollsMary.opt.eOPTranDtlSection AS eotd
							   						LEFT JOIN #tmpCurrRate AS curr
														ON eotd.wCustCurrCode = curr.wCurrCode
												   WHERE eotd.wStatusPlace = 2
														AND eotd.wStatusOperate = 11
													   AND eotd.wAgentCodeIn =@pAgentCodeIn
														AND eotd.wRolling <> 0		
													GROUP BY eotd.wCustCurrCode								
											UNION ALL                        
													SELECT 'A' wShowType,								
														   SUM(mabrm.wRollingAPlayHKD_WithoutInstant) AS wRollingHKD,
														   mabrm.wCurrCode
													FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm		
														WHERE mabrm.wAgentCodeIn=@pAgentCodeIn
													GROUP BY mabrm.wCurrCode		
											UNION ALL                        
													SELECT 'B' wShowType,										
															  SUM(mabrm.wRollingBPlayHKD_WithoutInstant) AS wRollingHKD,
															  mabrm.wCurrCode
													FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm		
														WHERE mabrm.wAgentCodeIn=@pAgentCodeIn
													GROUP BY mabrm.wCurrCode										
											UNION ALL                       
													SELECT 'F' wShowType,								
														 SUM(mabrd.wForeignTranHKD) AS wRollingHKD,
														 mabrd.wCurrCode
													FROM RollsMary.dbo.mAgentBalRollingDay AS mabrd		
														WHERE mabrd.wAgentCodeIn=@pAgentCodeIn
													GROUP BY mabrd.wCurrCode
									),totalRollingByCurrency AS (
										 SELECT cters.wCurrCode,	
												 mll.wTitle,
												SUM(cters.wRollingHKD) wRollingHKD									
										 FROM cteRollingSummary cters 		
										 INNER JOIN RollsMary.dbo.mLookUpLang  mll ON mll.wCode=cters.wCurrCode AND mll.wType='TT_CURRENCY' AND mll.wLang='zh-TW'
										 WHERE cters.wRollingHKD>0
										 GROUP BY cters.wCurrCode,mll.wTitle
								),totalRolling AS (
									 SELECT 
													SUM(cters.wRollingHKD) tOtalRollingHKD									
											 FROM cteRollingSummary cters 		
											 INNER JOIN RollsMary.dbo.mLookUpLang  mll ON mll.wCode=cters.wCurrCode AND mll.wType='TT_CURRENCY' AND mll.wLang='zh-TW'
											 WHERE cters.wRollingHKD>0						
								)
									INSERT INTO #tmpSetAgentPreferenceDtl
										(
											RowID,
											RefRid,
											RefTable,
											RecStatus,
											RecSystemType,
											RecCode,
											RecDataType,
											RecString,
											RecTimestamp,
											RecNumeric,
											RecRemark,
											UpdDt,
											RecordState
										)
										SELECT 0 AS RowID,
											@pAgentCodeIn AS RefRID,
											'mAgent' AS RefTable,
											'A',
											'AgentInfo_CreditIncreaseRollingAmt' AS SystemType,
											trbc.wCurrCode RecCode,
											'RecNumeric' RecDataType,
											'' AS RecString,
											NULL AS RecTimestamp,
											ISNULL(trbc.wRollingHKD,0)  AS RecNumeric,
											'' AS RecRemark,
											@sNow AS UpdDt,
											'I' AS RecordState
										FROM totalRollingByCurrency trbc

																											
							DECLARE @sCreditIncreaseRollingAmt_HKD BIGINT =	(SELECT ps2.RowID FROM  sunerp.dbo.PreferenceSetting ps
							INNER JOIN sunerp.dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'港幣'
							WHERE ps.CName=N'開工貨幣 - 按轉碼比例' 	)
								
							DECLARE @sCreditIncreaseRollingAmt_CNY BIGINT =(SELECT ps2.RowID FROM  sunerp.dbo.PreferenceSetting ps
							INNER JOIN sunerp.dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'人民幣'
							WHERE ps.CName=N'開工貨幣 - 按轉碼比例' 	)

							DECLARE @sCreditIncreaseRollingAmt_PHP BIGINT =(SELECT ps2.RowID FROM  sunerp.dbo.PreferenceSetting ps
							INNER JOIN sunerp.dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'披索'
							WHERE ps.CName=N'開工貨幣 - 按轉碼比例' 	)

							DECLARE @sCreditIncreaseRollingAmt_USD BIGINT =(SELECT  ps2.RowID FROM  sunerp.dbo.PreferenceSetting ps
							INNER JOIN sunerp.dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'美金'
							WHERE ps.CName=N'開工貨幣 - 按轉碼比例' 	)
								
								
							;WITH cteTotal AS (
								SELECT SUM(RecNumeric) AS totalAmt FROM #tmpSetAgentPreferenceDtl 
								WHERE RecSystemType='AgentInfo_CreditIncreaseRollingAmt'
								AND RecCode IN('HKD','PHP','USD','CNY')
							),cteAgentInfo AS (
								SELECT  @sCreditIncreaseRollingAmt_HKD preferenceRID,CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta
								WHERE RecSystemType='AgentInfo_CreditIncreaseRollingAmt' AND RecCode='HKD'
								UNION ALL
                                SELECT  @sCreditIncreaseRollingAmt_USD preferenceRID,CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal  cteta
								WHERE RecSystemType='AgentInfo_CreditIncreaseRollingAmt' AND RecCode='USD'
								UNION ALL
                                SELECT @sCreditIncreaseRollingAmt_CNY preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta 
								WHERE RecSystemType='AgentInfo_CreditIncreaseRollingAmt' AND RecCode='CNY'						
								UNION ALL
                                SELECT @sCreditIncreaseRollingAmt_PHP preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta 
								WHERE RecSystemType='AgentInfo_CreditIncreaseRollingAmt' AND RecCode='PHP'	
							)
							INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											cte.preferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										FROM cteAgentInfo cte
						
						
						  END                          			

					BEGIN --開B操作
						IF @pProcessCode='eBPlayTran' BEGIN
							DECLARE @sPercentRatioPrferenceSettingRID BIGINT =0,
									@sFullRatioPrferenceSettingRID BIGINT =0
							SET @sPercentRatioPrferenceSettingRID =(SELECT ps2.RowID  PreferenceSettingRID FROM dbo.PreferenceSetting ps 
							INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'部分佔'
							 WHERE ps.CName= N'開B操作')

							SET @sFullRatioPrferenceSettingRID =
							(SELECT  ps2.RowID PreferenceSettingRID  FROM dbo.PreferenceSetting ps 
							INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'必須全佔'
							 WHERE ps.CName= N'開B操作'
							 )

							;WITH cteBplayTranRatio AS (
								SELECT  bpta.wBPlayTranRID-- ,bpta.wAgentCodeIn 						
										,SUM(bpta.wRatio) AS PlayTranSumRatio
								FROM RollsMary.dbo.eBPlayTran bpt
								INNER JOIN RollsMary.dbo.eBPlayTranAgent bpta ON wBPlayTranRID =bpt.RowID						
								WHERE bpt.wAgentCodeIn=@pAgentCodeIn--  AND bpt.wStatus='O'
								GROUP BY bpta.wBPlayTranRID-- ,bpta.wAgentCodeIn
							),cteBPlayAgentTranRatio AS (
							SELECT bpta.wBPlayTranRID
									,bpta.wAgentCodeIn 						
									,SUM(bpta.wRatio) AS wRatio 
							FROM  RollsMary.dbo.eBPlayTran bpt
							INNER JOIN RollsMary.dbo.eBPlayTranAgent bpta ON wBPlayTranRID =bpt.RowID
							WHERE bpta.wAgentCodeIn=@pAgentCodeIn AND bpt.wAgentCodeIn=@pAgentCodeIn
							GROUP BY bpta.wBPlayTranRID,bpta.wAgentCodeIn
							),cteFullRatioList AS (
								SELECT ctebpatr.wBPlayTranRID,
									   ctebpatr.wAgentCodeIn,
									   ctebpatr.wRatio
								FROM cteBPlayAgentTranRatio ctebpatr
								INNER JOIN cteBplayTranRatio ctebtr ON ctebtr.wBPlayTranRID = ctebpatr.wBPlayTranRID AND ctebtr.PlayTranSumRatio=ctebpatr.wRatio
							),cteResult AS (
								SELECT  bpt.wAgentCodeIn,
										SUM(CASE WHEN ISNULL(ctefrl.wBPlayTranRID,0)=0 THEN ertd.wRollingHKD ELSE 0 END ) wFullRatioRollingHKD,
										SUM(CASE WHEN ISNULL(ctefrl.wBPlayTranRID,0)!=0 THEN ertd.wRollingHKD ELSE 0 END ) wPercentRatioRollingHKD,
										SUM(ertd.wRollingHKD ) wTotalRatioRollingHKD
								FROM  RollsMary.dbo.eBPlayTran bpt
								INNER JOIN RollsMary.dbo.eRollTran ert ON ert.wRefNoBPlay=bpt.wRefNo
								INNER JOIN RollsMary.dbo.eRollTranDtl ertd ON ertd.wTranNo=ert.wTranNo AND ISNULL(ertd.wSettleInstantTranNo,'')=''
								LEFT JOIN cteFullRatioList ctefrl ON ctefrl.wBPlayTranRID =bpt.RowID
								WHERE bpt.wAgentCodeIn=@pAgentCodeIn 
								GROUP BY  bpt.wAgentCodeIn
							)
								INSERT INTO #DataSet_SetPreferenceTran
									(
										RowID,
										RefTable,
										RefRid,
										PreferenceRID,
										PreferenceType,
										IsLike,
										IsOther,
										RecValue,
										RecValueNum,
										Remark,
										RecStatus,
										SysPage,
										UpdBy,
										UpdDT,
										UUID,
										DeptCode,
										RecordState
									)			   
									SELECT  
											0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											@sPercentRatioPrferenceSettingRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther, 								
											CAST( ( CAST(  ctr.wPercentRatioRollingHKD /wTotalRatioRollingHKD AS NUMERIC(18,1) ) *100)AS NVARCHAR(10))+'%' AS RecValue,		
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState		
									FROM cteResult  ctr	
									UNION ALL
                            			SELECT
											0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											@sFullRatioPrferenceSettingRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther, 								
											CAST( ( CAST(  ctr.wFullRatioRollingHKD /wTotalRatioRollingHKD AS NUMERIC(18,1) ) *100)AS NVARCHAR(10))+'%' AS RecValue,		
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState		
									FROM cteResult  ctr	

						END
                        
					END

					BEGIN --開工類型 - 按轉碼比例
						IF @pProcessCode='eOPTranDtlSection' OR @pProcessCode='mAgentBalRollingDay' OR @pProcessCode='mAgentBalRollingMonth' BEGIN
								;WITH cteCNY AS (
									SELECT 'CNY' wShowType,
											SUM(wRollingAPlayHKD_WithoutInstant+wRollingBPlayHKD_WithoutInstant+wForeignTranHKD)  AS wRollingHKD,
											'Rolling' wAmountType 
											FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm		
											WHERE mabrm.wAgentCodeIn=@pAgentCodeIn							
											AND mabrm.wCurrCode='CNY'
								),cteCNY_Y AS (							
									SELECT 'CNY' wShowType,									 -
										   SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv))) AS wRollingHKD,
										   'Rolling' wAmountType
									FROM RollsMary.opt.eOPTranDtlSection AS eotd
									INNER JOIN RollsMary.dbo.mSettlePeriod AS msp
										ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn					
									LEFT JOIN #tmpCurrRate AS curr
										ON eotd.wCustCurrCode = curr.wCurrCode							
									WHERE
										--eotd.wStatusOperate NOT IN ('4', '9')
										eotd.wStatusPlace = 2
										AND eotd.wStatusOperate = 11
									   AND eotd.wAgentCodeIn =@pAgentCodeIn
									   AND eotd.wCustCurrCode='CNY'
										AND eotd.wRolling <> 0		
									),cteCNYAmt AS(
									SELECT ctey.wShowType,
										   ISNULL(cte.wRollingHKD,0)+ISNULL(ctey.wRollingHKD,0) AS wRollingHKD,
										   ctey.wAmountType									   
									FROM cteCNY cte
									INNER JOIN cteCNY_Y ctey ON ctey.wShowType=cte.wShowType								
									),cteResult AS (						
									SELECT 'Y' wShowType,									 -
										   SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv))) AS wRollingHKD,
										   'Rolling' wAmountType
									FROM RollsMary.opt.eOPTranDtlSection AS eotd
									INNER JOIN RollsMary.dbo.mSettlePeriod AS msp
										ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn					
									LEFT JOIN #tmpCurrRate AS curr
										ON eotd.wCustCurrCode = curr.wCurrCode							
									WHERE
										--eotd.wStatusOperate NOT IN ('4', '9')
										eotd.wStatusPlace = 2
										AND eotd.wStatusOperate = 11
									   AND eotd.wAgentCodeIn =@pAgentCodeIn
										AND eotd.wRolling <> 0		
									UNION ALL
									SELECT 'A',									
										   SUM(mabrm.wRollingAPlayHKD_WithoutInstant),
										   'Rolling' wAmountType
									FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm		
										WHERE mabrm.wAgentCodeIn=@pAgentCodeIn
						
								UNION ALL
									SELECT 'B',										
											  SUM(mabrm.wRollingBPlayHKD_WithoutInstant),
											 'Rolling' wAmountType
									FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm		
									WHERE mabrm.wAgentCodeIn=@pAgentCodeIn							
								UNION ALL
									SELECT 'F',
									   SUM(mabrd.wForeignTranHKD) AS wRollingHKD,
									   'Rolling' wAmountType
									FROM RollsMary.dbo.mAgentBalRollingDay AS mabrd		
									WHERE mabrd.wAgentCodeIn=@pAgentCodeIn					
							UNION ALL 
									SELECT cteCNYAmt.wShowType,
										   cteCNYAmt.wRollingHKD,
										   cteCNYAmt.wAmountType FROM cteCNYAmt
							)						
							INSERT INTO #tmpSetAgentPreferenceDtl
							(
								RowID,
								RefRid,
								RefTable,
								RecStatus,
								RecSystemType,
								RecCode,
								RecDataType,
								RecString,
								RecTimestamp,
								RecNumeric,
								RecRemark,
								UpdDt,
								RecordState
							)
							SELECT 0 AS RowID,
										@pAgentCodeIn AS RefRID,
										'mAgent' AS RefTable,
										'A',
										'AgentAcc_RollingAmtByCurr' AS RecSystemType,
										cteResult.wShowType RecCode,
										'RecNumeric' RecDataType,
										'' AS RecString,
										NULL AS RecTimestamp,
										 ISNULL(cteResult.wRollingHKD,0)  AS RecNumeric,
										'' AS RecRemark,
										@sNow AS UpdDt,
										'I' AS RecordState		
							FROM cteResult
							
							


							DECLARE @sRollingAmtByCurr_A BIGINT =(SELECT  ps2.RowID FROM  sunerp.dbo.PreferenceSetting ps
							INNER JOIN sunerp.dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'A數'
							WHERE ps.CName=N'開工類型 - 按轉碼比例' 	)

							DECLARE @sRollingAmtByCurr_B BIGINT =(SELECT  ps2.RowID FROM  sunerp.dbo.PreferenceSetting ps
							INNER JOIN sunerp.dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'B數'
							WHERE ps.CName=N'開工類型 - 按轉碼比例' 	)

							DECLARE @sRollingAmtByCurr_Y BIGINT =(SELECT  ps2.RowID FROM  sunerp.dbo.PreferenceSetting ps
							INNER JOIN sunerp.dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'營運'
							WHERE ps.CName=N'開工類型 - 按轉碼比例' 	)

							DECLARE @sRollingAmtByCurr_F BIGINT =(SELECT  ps2.RowID FROM  sunerp.dbo.PreferenceSetting ps
							INNER JOIN sunerp.dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'海外'
							WHERE ps.CName=N'開工類型 - 按轉碼比例' 	)

							DECLARE @sRollingAmtByCurr_CNY BIGINT =(SELECT  ps2.RowID FROM  sunerp.dbo.PreferenceSetting ps
							INNER JOIN sunerp.dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'人民幣'
							WHERE ps.CName=N'開工類型 - 按轉碼比例' 	)

							;WITH cteTotal AS (
								SELECT SUM(RecNumeric) AS totalAmt FROM #tmpSetAgentPreferenceDtl 
								WHERE RecSystemType='AgentAcc_RollingAmtByCurr'
							),cteAgentInfo AS (
								SELECT  @sRollingAmtByCurr_A preferenceRID,CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta
								WHERE RecSystemType='AgentAcc_RollingAmtByCurr' AND RecCode='A'
								UNION ALL
                                SELECT  @sRollingAmtByCurr_B preferenceRID,CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal  cteta
								WHERE RecSystemType='AgentAcc_RollingAmtByCurr' AND RecCode='B'
								UNION ALL
                                SELECT @sRollingAmtByCurr_F preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta 
								WHERE RecSystemType='AgentAcc_RollingAmtByCurr' AND RecCode='F'						
								UNION ALL
                                SELECT @sRollingAmtByCurr_Y preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta 
								WHERE RecSystemType='AgentAcc_RollingAmtByCurr' AND RecCode='Y'	
								UNION ALL
                                SELECT @sRollingAmtByCurr_CNY preferenceRID, CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta 
								WHERE RecSystemType='AgentAcc_RollingAmtByCurr' AND RecCode='CNY'	
							)
							INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											cte.preferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										FROM cteAgentInfo cte
						



						END
  						   
					END

					BEGIN --開工本金 - 按本金比例
						IF @pProcessCode='eRollTranDtl' BEGIN

							INSERT INTO #tmpSetAgentPreferenceDtl
							(
								RowID,
								RefRid,
								RefTable,
								RecStatus,
								RecSystemType,
								RecCode,
								RecDataType,
								RecString,
								RecTimestamp,
								RecNumeric,
								RecRemark,
								UpdDt,
								RecordState
							)
							SELECT 0 AS RowID,
										@pAgentCodeIn AS RefRID,
										'mAgent' AS RefTable,
										'A',
										'AgentAcc_totalRollingKey' AS RecSystemType,
										ertdr.wRollTypeCode RecCode,
										'RecNumeric' RecDataType,
										'' AS RecString,
										NULL AS RecTimestamp,
										SUM(ertdr.wRollInput)  AS RecNumeric,
										'' AS RecRemark,
										@sNow AS UpdDt,
										'I' AS RecordState	
								FROM RollsMary.dbo.eRollTranDtl ertd 
								LEFT JOIN RollsMary.dbo.eRollTranDtlRatio ertdr ON ertd.RowID = ertdr.wReferRID 
								WHERE  wAgentCodeIn=@pAgentCodeIn AND wSetType='KEY'  AND ertdr.RowID IS NOT NULL
								GROUP BY ertdr.wRollTypeCode
						
							
						
							DECLARE @stotalRollingKey_CASH BIGINT =(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
									INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'現金或存卡'
									WHERE ps.CName=N'開工本金 - 按本金比例' 	)
							DECLARE @stotalRollingKey_M BIGINT =(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
									INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'M'
									WHERE ps.CName=N'開工本金 - 按本金比例' 	)
							DECLARE @stotalRollingKey_CH BIGINT =(SELECT ps2.RowID FROM dbo.PreferenceSetting ps
									INNER JOIN dbo.PreferenceSetting ps2 ON ps2.ParentCd=ps.PreferenceCd AND ps2.CName=N'本票'
									WHERE ps.CName=N'開工本金 - 按本金比例' 	)



							;WITH cteTotal AS (
								SELECT SUM(RecNumeric) AS totalAmt FROM #tmpSetAgentPreferenceDtl 
								WHERE RecSystemType='AgentAcc_totalRollingKey'
							),cteAgentInfo AS (
								SELECT  @stotalRollingKey_CASH preferenceRID,CAST( CAST( tmpsapd.RecNumeric/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal cteta
								WHERE RecSystemType='AgentAcc_totalRollingKey' AND RecCode='C'
								UNION ALL
                                SELECT  @stotalRollingKey_M preferenceRID,CAST( CAST( SUM(tmpsapd.RecNumeric)/cteta.totalAmt *100 AS NUMERIC(18,2) ) AS nvarchar(30))+'%' RecValue 
								FROM #tmpSetAgentPreferenceDtl tmpsapd,cteTotal  cteta
								WHERE RecSystemType='AgentAcc_totalRollingKey' AND RecCode IN ('CI','I','MI','S')	
								GROUP BY cteta.totalAmt							
							)
							INSERT INTO #DataSet_SetPreferenceTran
										(
											RowID,
											RefTable,
											RefRid,
											PreferenceRID,
											PreferenceType,
											IsLike,
											IsOther,
											RecValue,
											RecValueNum,
											Remark,
											RecStatus,
											SysPage,
											UpdBy,
											UpdDT,
											UUID,
											DeptCode,
											RecordState
										)		
										 SELECT 	
				  							0  AS RowID,
											'mAgent' RefTable,
											@pAgentCodeIn RefRid,
											cte.preferenceRID AS PreferenceRID,
											'SYSTEM' PreferenceType,
											'' AS IsLike,
											'Y' IsOther,
											cte.RecValue  AS RecValue,
											0 AS RecValueNum,
											'' Remark,
											'A' RecStatus,
											'' SysPage,
											0 AS UpdBy,
											@sNow UpdDT,
											'' AS UUID,
											''DeptCode,
											'I' AS RecordState
										FROM cteAgentInfo cte
						
				
						END
                        						
					END		
				
					BEGIN --結算佣金
						
						IF @pProcessCode='mAgentBalRollingDay' BEGIN
							
							DECLARE @sInstantSttleRID BIGINT=0,
									 @sMthSttleRID BIGINT=0

							SELECT @sMthSttleRID=psg.RowID FROM dbo.PreferenceSetting ps
							INNER JOIN dbo.PreferenceSetting psg ON ps.PreferenceCd=psg.ParentCd AND psg.CName=N'月結'						
							WHERE ps.CName=N'結算佣金'

							SELECT @sInstantSttleRID=psg.RowID FROM dbo.PreferenceSetting ps
							INNER JOIN dbo.PreferenceSetting psg ON ps.PreferenceCd=psg.ParentCd AND psg.CName=N'即結'						
							WHERE ps.CName=N'結算佣金'



							;WITH cteAgentRolling AS (
								 SELECT  
										SUM(wRollingAPlayHKD) wRollingAPlayHKD, 
										SUM(wRollingAPlayHKD_WithoutInstant)  wRollingAPlayHKD_WithoutInstant,
										SUM(wRollingAPlayHKD-wRollingAPlayHKD_WithoutInstant) wRollingAPlayHKD_Instant
								FROM RollsMary.dbo.mAgentBalRollingDay
								 WHERE wAgentCodeIn=@pAgentCodeIn
							)
							INSERT INTO #DataSet_SetPreferenceTran
								(
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)				   
								SELECT
										0  AS RowID,
										'mAgent' RefTable,
										@pAgentCodeIn RefRid,
										@sMthSttleRID AS PreferenceRID,
										'SYSTEM' PreferenceType,
										'' AS IsLike,
										'N' IsOther, 
										CAST((  CAST(CASE WHEN (wRollingAPlayHKD_WithoutInstant/wRollingAPlayHKD) >1 THEN 1 ELSE CASE WHEN (wRollingAPlayHKD_WithoutInstant/wRollingAPlayHKD)<0 THEN 0 ELSE (wRollingAPlayHKD_WithoutInstant/wRollingAPlayHKD)  END END AS NUMERIC(18,1) ) *100) AS nvarchar(40))  +'%' AS RecValue,		
										0 AS RecValueNum,
										'' Remark,
										'A' RecStatus,
										'' SysPage,
										0 AS UpdBy,
										@sNow UpdDT,
										'' AS UUID,
										''DeptCode,
										'I' AS RecordState		
							FROM  cteAgentRolling 
							UNION ALL
							SELECT
										0  AS RowID,
										'mAgent' RefTable,
										@pAgentCodeIn RefRid,
										@sInstantSttleRID AS PreferenceRID,
										'SYSTEM' PreferenceType,
										'' AS IsLike,
										'N' IsOther, 
										CAST((  CAST(  CASE WHEN (wRollingAPlayHKD_Instant/wRollingAPlayHKD) >1 THEN 1 ELSE CASE WHEN (wRollingAPlayHKD_Instant/wRollingAPlayHKD)<0 THEN 0 ELSE  (wRollingAPlayHKD_Instant/wRollingAPlayHKD)   END END  AS NUMERIC(18,1) )	 *100) AS nvarchar(40))  +'%' AS RecValue,		
										0 AS RecValueNum,
										'' Remark,
										'A' RecStatus,
										'' SysPage,
										0 AS UpdBy,
										@sNow UpdDT,
										'' AS UUID,
										''DeptCode,
										'I' AS RecordState		
							FROM  cteAgentRolling 



							
						END
                        
					END

					BEGIN --即出佣金特性
						PRINT N'即出佣金特性'
					END
					
					BEGIN --出佣用途
						PRINT N'出佣用途'


					END
					
				END
		
			BEGIN--場館娛樂

			    	BEGIN --投訴次數及類型
						IF @pProcessCode='eComplaint' BEGIN
							SELECT @sPreferenceRID=RowID FROM dbo.PreferenceSetting WHERE CName=N'投訴次數及類型' AND RecStatus='A';
								
							INSERT INTO #DataSet_SetPreferenceTran
							(			
							    RowID,
							    RefTable,
							    RefRid,
							    PreferenceRID,
							    PreferenceType,
							    IsLike,
							    IsOther,
							    RecValue,
							    RecValueNum,
							    Remark,
							    RecStatus,
							    SysPage,
							    UpdBy,
							    UpdDT,
							    UUID,
							    DeptCode,
							    RecordState
							)						
								SELECT
									0  AS RowID,
									'mAgent' RefTable,
									@pAgentCodeIn RefRid,
									@sPreferenceRID AS PreferenceRID,
									'SYSTEM' PreferenceType,
									'' AS IsLike,
									'Y' IsOther, 
									CAST(COUNT(1) AS NVARCHAR(10))+N'次 | '+ml.wTitle AS RecValue,		
									0 AS RecValueNum,
									'' Remark,
									'A' RecStatus,
									'' SysPage,
									0 AS UpdBy,
									@sNow UpdDT,
									'' AS UUID,
									''DeptCode,
									'I' AS RecordState	
							  FROM crm.dbo.eComplaint ec
							INNER JOIN crm.dbo.mLookUp ml ON ml.wCode= ec.wType  AND ml.wLangCd='zh-tw'
							GROUP BY ml.wTitle

						END
                        
					END

					BEGIN --枱紅要求
						IF @pProcessCode='PitTranSeat' BEGIN
							SELECT @sPreferenceRID=RowID FROM dbo.PreferenceSetting WHERE CName=N'枱紅要求'
					
							;WITH cteTableUpAmt AS (
								SELECT pts.TableUpAmt,pts.UpdDT FROM dbo.PitTran  pt
								INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID 
								WHERE pt.AgentCodeIn=@pAgentCodeIn  AND pts.TableUpAmt>0
				      			UNION ALL 
								SELECT eft.wGambleTableUpAmt AS TableUpAmt,eft.wCurDateTime AS UpdDT FROM RollsMary.dbo.eForeignTranDtl eft
								WHERE eft.wAgentCodeIn=@pAgentCodeIn
									 AND eft.wGambleTableUpAmt>0 
							)
							INSERT INTO #DataSet_SetPreferenceTran
							(			
							    RowID,
							    RefTable,
							    RefRid,
							    PreferenceRID,
							    PreferenceType,
							    IsLike,
							    IsOther,
							    RecValue,
							    RecValueNum,
							    Remark,
							    RecStatus,
							    SysPage,
							    UpdBy,
							    UpdDT,
							    UUID,
							    DeptCode,
							    RecordState
							)						
								SELECT TOP 1 
									0  AS RowID,
									'mAgent' RefTable,
									@pAgentCodeIn RefRid,
									@sPreferenceRID AS PreferenceRID,
									'SYSTEM' PreferenceType,
									'' AS IsLike,
									'Y' IsOther, 
									CAST(CAST((cteTableUpAmt.TableUpAmt/10000) AS INT) AS NVARCHAR(20))+N'萬HKD' AS RecValue,
									0 AS RecValueNum,
									'' Remark,
									'A' RecStatus,
									'' SysPage,
									0 AS UpdBy,
									@sNow UpdDT,
									'' AS UUID,
									''DeptCode,
									'I' AS RecordState
									FROM cteTableUpAmt ORDER BY cteTableUpAmt.UpdDT DESC
						END
                        						
					END

					BEGIN --投注平均留枱時間
						IF @pProcessCode='PitTran' BEGIN
						      SELECT @sPreferenceRID=RowID FROM dbo.PreferenceSetting WHERE CName=N'投注平均留枱時間' AND RecStatus='A';

							;WITH cteStayMinute AS (
								SELECT PT.AgentCodeIn,DATEDIFF(MINUTE,PT.CheckInDT,PT.CheckOutDT) stayMinute,PT.CheckInDT,PT.CheckOutDT
								FROM SUNERP.dbo.PitTran AS pt WITH (nolock)			
								WHERE CheckOutDT IS NOT NULL																																
										AND PT.RecStatus = 'T'
										AND PT.AgentCodeIn=@pAgentCodeIn
							)INSERT INTO #DataSet_SetPreferenceTran
								(			
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)						
									SELECT
										0  AS RowID,
										'mAgent' RefTable,
										@pAgentCodeIn RefRid,
										@sPreferenceRID AS PreferenceRID,
										'SYSTEM' PreferenceType,
										'' AS IsLike,
										'Y' IsOther, 
										CAST (CAST( CAST (SUM (ctes.stayMinute)/COUNT(1) AS NUMERIC(18,1))  /60 AS NUMERIC(18,1)) AS NVARCHAR(20))+N'小時' AS RecValue,
										0 AS RecValueNum,
										'' Remark,
										'A' RecStatus,
										'' SysPage,
										0 AS UpdBy,
										@sNow UpdDT,
										'' AS UUID,
										''DeptCode,
										'I' AS RecordState
							FROM cteStayMinute ctes
							GROUP BY  CTES.AgentCodeIn                        

						 END

					END

					BEGIN --出碼
						PRINT N'出碼'
					END

					BEGIN --博彩類型
					IF @pProcessCode='eOPTranDtlSection' OR @pProcessCode='mAgentBalRollingDay' OR @pProcessCode='mAgentBalRollingMonth' BEGIN
					
						;WITH cteRollingSummary AS(

											   SELECT N'營運' wShowType,
													   SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv))) wRollingHKD,							   
													   eotd.wCustCurrCode  wCurrCode
											   FROM  RollsMary.opt.eOPTranDtlSection AS eotd
							   					LEFT JOIN #tmpCurrRate AS curr
													ON eotd.wCustCurrCode = curr.wCurrCode
											   WHERE eotd.wStatusPlace = 2
													AND eotd.wStatusOperate = 11
												   AND eotd.wAgentCodeIn =@pAgentCodeIn
													AND eotd.wRolling <> 0		
												GROUP BY eotd.wCustCurrCode								
										UNION ALL                        
												SELECT N'A數' wShowType,								
													   SUM(mabrm.wRollingAPlayHKD_WithoutInstant) AS wRollingHKD,
													   mabrm.wCurrCode
												FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm		
													WHERE mabrm.wAgentCodeIn=@pAgentCodeIn
												GROUP BY mabrm.wCurrCode		
										UNION ALL                        
												SELECT N'B數' wShowType,										
														  SUM(mabrm.wRollingBPlayHKD_WithoutInstant) AS wRollingHKD,
														  mabrm.wCurrCode
												FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm		
													WHERE mabrm.wAgentCodeIn=@pAgentCodeIn
												GROUP BY mabrm.wCurrCode										
										UNION ALL                       
												SELECT N'海外' wShowType,								
													 SUM(mabrd.wForeignTranHKD) AS wRollingHKD,
													 mabrd.wCurrCode
												FROM RollsMary.dbo.mAgentBalRollingDay AS mabrd		
													WHERE mabrd.wAgentCodeIn=@pAgentCodeIn
												GROUP BY mabrd.wCurrCode
								),cteGrpCurr AS (
										SELECT wShowType,SUM(wRollingHKD) AS wRollingHKD FROM cteRollingSummary 
										GROUP BY wShowType
										UNION ALL 
										SELECT N'人民幣' AS wShowType,SUM(wRollingHKD) AS wRollingHKD FROM cteRollingSummary 
										WHERE cteRollingSummary.wCurrCode='CNY'
										GROUP BY wCurrCode
									
								)
								INSERT INTO #DataSet_SetPreferenceTran
								(
							
							
									RowID,
									RefTable,
									RefRid,
									PreferenceRID,
									PreferenceType,
									IsLike,
									IsOther,
									RecValue,
									RecValueNum,
									Remark,
									RecStatus,
									SysPage,
									UpdBy,
									UpdDT,
									UUID,
									DeptCode,
									RecordState
								)				   
								SELECT
										0  AS RowID,
										'mAgent' RefTable,
										@pAgentCodeIn RefRid,
										ps.RowID AS PreferenceRID,
										'SYSTEM' PreferenceType,
										'Y' AS IsLike,
										'N' IsOther, 
										'' AS RecValue,		
										0 AS RecValueNum,
										'' Remark,
										'A' RecStatus,
										'' SysPage,
										0 AS UpdBy,
										@sNow UpdDT,
										'' AS UUID,
										''DeptCode,
										'I' AS RecordState		
								FROM cteGrpCurr ctegc
								INNER JOIN sunerp.dbo.PreferenceSetting ps ON  ps.CName=ctegc.wShowType
								INNER JOIN sunerp.dbo.PreferenceSetting parent ON ps.ParentCd=parent.PreferenceCd AND parent.CName=N'博彩類型'
								WHERE wRollingHKD >0
			
					END
                    
						
					END
			END
		
			
			SELECT 
							taa.RowID,
							taa.RefRid,
							taa.RefTable,
							taa.RecStatus,
							taa.RecSystemType,
							taa.RecCode,
							taa.RecDataType,
							taa.RecString,
							taa.RecTimestamp,
							taa.RecNumeric,
							taa.RecRemark,
							taa.UpdDt,
							taa.RecordState
						FROM #tmpSetAgentPreferenceDtl AS taa
						
			SELECT RowNum,
                               RowID,
                               RefTable,
                               RefRid,
                               PreferenceRID,
                               PreferenceType,
                               IsLike,
                               IsOther,
                               RecValue,
                               RecValueNum,
                               Remark,
                               RecStatus,
                               SysPage,
                               UpdBy,
                               UpdDT,
                               UUID,
                               DeptCode,
                               RecordState FROM #DataSet_SetPreferenceTran

			IF (SELECT COUNT(1) FROM #DataSet_SetPreferenceTran )>0
			BEGIN
			   		

		;WITH cteResult AS (
			
				SELECT 
                      pt.RowID,               
					  dspt.RefTable,
					  dspt.RefRid,
					  dspt.PreferenceRID,
					  dspt.PreferenceType,
					  dspt.IsLike,
					  dspt.IsOther,
					  dspt.RecValue,
					  dspt.RecValueNum,
					  dspt.Remark,
					  dspt.RecStatus,
					  dspt.SysPage,
					  dspt.UpdBy,
					  dspt.UpdDT,
					  dspt.UUID,
					  dspt.DeptCode,             
                      'D' AS RecordState	
			 FROM #DataSet_SetPreferenceTran dspt 
			 INNER JOIN dbo.PreferenceTran pt ON pt.RefTable=dspt.RefTable AND pt.RefRid=dspt.RefRid AND pt.PreferenceRID = dspt.PreferenceRID AND pt.RecStatus='A'
		  UNION ALL			
			SELECT 
                   RowID,
                   RefTable,
                   RefRid,
                   PreferenceRID,
                   PreferenceType,
                   IsLike,
                   IsOther,
                   RecValue,
                   RecValueNum,
                   Remark,
                   RecStatus,
                   SysPage,
                   UpdBy,
                   UpdDT,
                   UUID,
                   DeptCode,
                   RecordState	
			FROM #DataSet_SetPreferenceTran
			)
			INSERT INTO @sDataSet_SetPreferenceTran
			(
			    RowID,
			    RefTable,
			    RefRid,
			    PreferenceRID,
			    PreferenceType,
			    IsLike,
			    IsOther,
			    RecValue,
			    RecValueNum,
			    Remark,
			    RecStatus,
			    SysPage,
			    UpdBy,
			    UpdDT,
				DeptCode,
			    RecordState
			)	
			SELECT cteResult.RowID,
                   cteResult.RefTable,
                   cteResult.RefRid,
                   cteResult.PreferenceRID,
                   cteResult.PreferenceType,
                   cteResult.IsLike,
                   cteResult.IsOther,
                   cteResult.RecValue,
                   cteResult.RecValueNum,
                   cteResult.Remark,
                   cteResult.RecStatus,
                   cteResult.SysPage,
                   cteResult.UpdBy,
                   cteResult.UpdDT,            
                   cteResult.DeptCode,
                   cteResult.RecordState FROM cteResult


						SET @sPreferenceTranJson = (
								SELECT 
                                    taa.RowID,
                                    taa.RefTable,
                                    taa.RefRid,
                                    taa.PreferenceRID,
                                    taa.PreferenceType,
                                    taa.IsLike,
                                    taa.IsOther,
                                    taa.RecValue,
                                    taa.RecValueNum,
                                    taa.Remark,
                                    taa.RecStatus,
                                    taa.SysPage,
                                    taa.UpdBy,
                                    taa.UpdDT,
                                    '' AS UUID,
                                    taa.DeptCode,
                                    taa.RecordState
								FROM @sDataSet_SetPreferenceTran AS taa
								FOR JSON PATH
						)

							EXEC SUNERP.spa.SetPreferenceTran @pBaseJson = @sBaseJson,             -- nvarchar(max)
								                              @pJson = @sPreferenceTranJson,                 -- nvarchar(max)
															  @pMainCompNo = 99,             -- int
															  @pIsReturnRID = 'N',           -- char(1)
															  @pErrCode = @pErrCode OUTPUT, -- int
															  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
						
			END

			
			IF (SELECT COUNT(1) FROM #tmpSetAgentPreferenceDtl )>0
			BEGIN

			
				

			;WITH cteResult AS (
			
				SELECT 
                       apd.RowID,
                       apd.RefRid,
                       apd.RefTable,
                       apd.RecStatus,
                       apd.RecSystemType,
                       apd.RecCode,
                       apd.RecDataType,
                       apd.RecString,
                       apd.RecTimestamp,
                       apd.RecNumeric,
                       apd.RecRemark,
                       apd.UpdDt,             
                      'D' AS RecordState	
			 FROM #tmpSetAgentPreferenceDtl dspt 
			 INNER JOIN SUNERP_Warehouse.dbo.AgentPreferenceDtl apd ON apd.RefTable=dspt.RefTable AND apd.RefRid=dspt.RefRid AND apd.RecSystemType = dspt.RecSystemType AND apd.RecCode = dspt.RecCode AND apd.RecStatus='A'
			 UNION ALL			
			SELECT                    
                   RowID,
                   RefRid,
                   RefTable,
                   RecStatus,
                   RecSystemType,
                   RecCode,
                   RecDataType,
                   RecString,
                   RecTimestamp,
                   RecNumeric,
                   RecRemark,
                   UpdDt,
                   RecordState
			FROM #tmpSetAgentPreferenceDtl
			)
			INSERT INTO @sSetAgentPreferenceDtl
			(
			    RowID,
			    RefRid,
			    RefTable,
			    RecStatus,
			    RecSystemType,
			    RecCode,
			    RecDataType,
			    RecString,
			    RecTimestamp,
			    RecNumeric,
			    RecRemark,
			    UpdDt,
			    RecordState
			)
			SELECT cteResult.RowID,
                  cteResult.RefRid,
                  cteResult.RefTable,
                  cteResult.RecStatus,
                  cteResult.RecSystemType,
                  cteResult.RecCode,
                  cteResult.RecDataType,
                  cteResult.RecString,
                  cteResult.RecTimestamp,
                  cteResult.RecNumeric,
                  cteResult.RecRemark,
                  cteResult.UpdDt,
                  cteResult.RecordState FROM cteResult



						SET @sAgentPreferenceDtlJson = (
								SELECT 
									taa.RowID,
									taa.RefRid,
									taa.RefTable,
									taa.RecStatus,
									taa.RecSystemType,
									taa.RecCode,
									taa.RecDataType,
									taa.RecString,
									taa.RecTimestamp,
									taa.RecNumeric,
									taa.RecRemark,
									taa.UpdDt,
									taa.RecordState
								FROM @sSetAgentPreferenceDtl AS taa
								FOR JSON PATH
						)


						


					EXEC SUNERP_Warehouse.spa.setAgentPreferenceDtl @pBaseJson = @sBaseJson,            -- nvarchar(max)
																	   @pJson = @sAgentPreferenceDtlJson,                 -- nvarchar(max)
																	   @pMainCompNo = 99,             -- int
																	   @pIsReturnRID = 'N',           -- char(1)
																	   @pErrCode = @pErrCode OUTPUT, -- int
																	   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			    
				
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
		
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END

    END CATCH
	
	
		IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
			DROP TABLE #tmpCurrRate;

		IF OBJECT_ID('tempdb..#tmpSetAgentPreferenceDtl') IS NOT NULL
			DROP TABLE #tmpSetAgentPreferenceDtl;

		 
		IF OBJECT_ID('tempdb..#DataSet_SetPreferenceTran') IS NOT NULL
			DROP TABLE #DataSet_SetPreferenceTran;

		IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
			DROP TABLE #sAgentGrouping;

	   IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
			DROP TABLE #sCurrRate;
END
GO
