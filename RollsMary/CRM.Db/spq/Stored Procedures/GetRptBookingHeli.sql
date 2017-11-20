
CREATE PROCEDURE [spq].[GetRptBookingHeli]
(    
	@pAgentCodeIn VARCHAR(14),
	@pDebitCounter NVARCHAR(MAX),
	@pRequestCounter NVARCHAR(MAX),
	@pFDate DATETIME2(7),
	@pTDate DATETIME2(7),
	@pSupplier VARCHAR(50),
	@pRouteRid BIGINT,
	@pLangCd VARCHAR(10) = 'en-gb',
	@pErrMsg NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
	DECLARE @DebitCounter TABLE(
		wRowId BIGINT
	);

	DECLARE @RequestCounter TABLE(
		wRowId BIGINT
	);

	SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));
	SET @pAgentCodeIn = REPLACE(ISNULL(@pAgentCodeIn, ''), ' ', '');
	SET @pDebitCounter = REPLACE(ISNULL(@pDebitCounter, ''), ' ', '');
	SET @pRequestCounter = REPLACE(ISNULL(@pRequestCounter, ''), ' ', '');
	SET @pSupplier = REPLACE(ISNULL(@pSupplier, ''), ' ', '');
	
	IF(@pDebitCounter != '')
		INSERT INTO @DebitCounter SELECT item  from RollsMary.dbo.fnSplit(@pDebitCounter, ',');
	IF(@pRequestCounter != '')
		INSERT INTO @RequestCounter SELECT item from RollsMary.dbo.fnSplit(@pRequestCounter, ',');

	IF @@trancount = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	SET NOCOUNT ON;

	DECLARE @mAgent TABLE(
		 wAgentCode varchar(100),
		 wAgentCode_Display nvarchar(100),
		 wAgentCodeIn varchar(100),
		 wAgentName nvarchar(100)
	);

	INSERT INTO @mAgent SELECT 
			wAgentCode AS wAgentCode,
			wAgentCode_Display As wAgentCode_Display,
			wAgentCodeIn AS wAgentCodeIn,
			CASE WHEN @pLangCd = 'en-gb' THEN wEName ELSE wCName END AS wAgentName
		FROM [RollsMary].[dbo].[mAgent]
		WHERE @pAgentCodeIn = '' OR wAgentCodeIn = @pAgentCodeIn;

	WITH
	--mAgent AS (
	--	SELECT 
	--		wAgentCode AS wAgentCode,
	--		wAgentCode_Display As wAgentCode_Display,
	--		wAgentCodeIn AS wAgentCodeIn,
	--		CASE WHEN @pLangCd = 'en-gb' THEN wEName ELSE wCName END AS wAgentName
	--	FROM [RollsMary].[dbo].[mAgent]
	--	WHERE @pAgentCodeIn = '' OR wAgentCodeIn = @pAgentCodeIn
	--),
	mDept AS (
		SELECT 
			wCode AS wDeptCode,
			wTitle AS wDeptName
		FROM dbo.mLookUp 
		WHERE wType = 'DEPARTMENT' AND wLangCd = @pLangCd
	),
	mPay AS (
		SELECT
			wCode AS wPayCode,
			wTitle AS wPayName
		FROM dbo.mLookUp
		WHERE wType = 'PAYMENT_TYPE' AND wLangCd = @pLangCd
	),
	mEvent AS (
		SELECT 
			RowID, 
			wEventCode,
			CASE WHEN @pLangCd = 'en-gb' THEN wEName ELSE wCName END AS wEventName
		FROM dbo.mEventCode
	),
	mUsr AS (
		SELECT
			RowID,
			wUsrId,
			CASE WHEN @pLangCd = 'en-gb' THEN wName ELSE wCName END AS wUsrName
		FROM [RollsMary].[dbo].[mUsr]
	),
	mServiceCounter AS (
		SELECT 
			RowID,
			wCode,
			wName
		FROM dbo.mServiceCounter
	),
	mSupplier AS (
		SELECT
			wCode AS wCode,
			wTitle AS wName
		FROM mLookUp
		WHERE wType = 'HELICOPTER_BOOKING_LOCATION' AND wLangCd = @pLangCd AND (@pSupplier = '' OR wCode = @pSupplier)
		UNION
		SELECT
			wCode AS wCode,
			wName As wName
		FROM mTravelAgency WHERE wIsHelicopter = 'Y'
	),
	mTravelPackage AS (
		SELECT 
			ebtp.RowID AS RowId, 
			eb.wRefNo AS wRefNo
		FROM eBookingTravelPackage ebtp
		INNER JOIN eBooking eb ON eb.RowID = ebtp.wBookingRid
		WHERE eb.wBookingType = 'TRAVEL_PACKAGE' AND ebtp.wBookingStatus IN('P','C')
	),
	mRoute AS (
		SELECT  
			mr.RowID,
			mr.wRouteFrom AS wRouteFromCode,
			lpFrom.wTitle AS wRouteFrom,
			mr.wRouteTo AS wRouteToCode,
			lpTo.wTitle AS wRouteTo,
			wIsTwoWay,
			CASE WHEN wIsTwoWay='Y' THEN lpFrom.wTitle + '<->' + lpTo.wTitle ELSE lpFrom.wTitle + '->' + lpTo.wTitle END AS wRouteTitle
		FROM [CRM].[dbo].mRoute mr
		INNER JOIN mLookUp lpFrom on lpFrom.wCode = mr.wRouteFrom AND lpFrom.wLangCd= @pLangCd AND ((mr.wVehicle = 'HELI' AND lpFrom.wType = 'HELICOPTER_ROUTE_LOCATION'))
		INNER JOIN mLookUp lpTo on lpTo.wCode = mr.wRouteTo AND lpTo.wLangCd= @pLangCd AND ((mr.wVehicle = 'HELI' AND lpTo.wType = 'HELICOPTER_ROUTE_LOCATION'))
		WHERE @pRouteRid IS NULL OR @pRouteRid = 0 OR RowID = @pRouteRid
	)	
	SELECT
		ebh.RowID AS RowId,
		eb.wRefNo AS BookingRefNo,					--訂單編號
		eExp.wDate AS DebitDate,					--扣數日期
		dsc.wCode AS DebitCounterCode,				--扣數櫃檯
		dsc.wName AS DebitCounterName,
		rsc.wCode AS ReqCounterCode,				--要求櫃檯
		rsc.wName AS ReqCounterName,
		daAgent.wAgentCode AS DebitAgentCode,		--扣數戶口
		daAgent.wAgentName AS DebitAgentName,
		dcAgent.wAgentCode AS CustomAgentCode,		--使用戶口
		dcAgent.wAgentName AS CustomAgentName,
		reqDept.wDeptCode AS ReqDeptCode,			--要求部門
		reqDept.wDeptName AS ReqDeptName,
		reqUsr.RowID AS ReqUsrRid,					--要求同事
		reqUsr.wUsrName AS ReqUsrName,
		folDept.wDeptCode AS FollowDeptCode,		--跟進部門
		folDept.wDeptName AS FollowDeptName,
		folUsr.RowID AS FollowUsrRid,				--跟進同事
		folUsr.wUsrName AS FollowUsrName,
		eb.wAsstBooker AS AssistantBooker,			--代訂人
		eb.wAssBookerTel AS AssistantBookerPhone,	--代訂人電話
		me.wEventCode AS EventCode,					--活動代碼
		me.wEventName AS EventName,
		ms.wCode AS SupplierCode,					--供應商
		ms.wName AS SupplierName,
		ebh.wOrderNo AS OrderNo,					--單號/確認號
		r.wRouteTitle AS RouteFromTo,				--航線
		ebh.wDepartDt AS HeliDateTime,				--航班時間
		ebh.wUnitAmt AS TicketPrice,				--票價
		ebh.wQuantity AS TicketQuantity,			--票數
		eExp.wAmountActual_CRM AS TotalAmount,		--總值
		eExp.wAmount AS ExpAmount,					--消费额
		mPay.wPayCode AS PayCode,					--付款方式
		mPay.wPayName AS PayName,
		ebh.wReceiptNo AS ReceiptNo,				--現金單號
		ebh.wRemark AS Remark,						--備註
		mtp.wRefNo AS TravePkgRefNo,				--相關套票編號
		ebh.wBookingStatus AS BookingStatus			--訂單狀態
	FROM [dbo].eBookingHeli  ebh  
	INNER JOIN dbo.eBooking AS eb ON eb.RowID = ebh.wBookingRid
	LEFT JOIN [RollsMary].[dbo].[eExpTran] AS eExp ON eExp.wReferId = CAST(eb.RowID AS VARCHAR(40)) AND eExp.wExpGroup IN ('CRM', 'RCRM')  --对数表
	INNER JOIN mServiceCounter AS dsc ON dsc.RowID = eb.wDebitCounterRid --扣數櫃檯
	INNER JOIN mServiceCounter AS rsc ON rsc.RowID = eb.wReqCounterRid  --要求櫃檯
	LEFT JOIN mUsr AS usr ON usr.RowID = ebh.wUpdBy
	LEFT JOIN mUsr AS crusr ON crusr.RowID = ebh.wCrtBy
	LEFT JOIN mUsr AS reqUsr ON reqUsr.RowID = eb.wReqUserRid
	LEFT JOIN mUsr AS folUsr ON folUsr.RowID = eb.wStaffFollwedRid
	LEFT JOIN mPay AS mPay ON mPay.wPayCode = ebh.wPaymentMethod
	LEFT JOIN mEvent AS me ON me.RowID = eb.wEventCodeRid
	LEFT JOIN mTravelPackage AS mtp ON mtp.RowID = eb.wTravePkgRid
	INNER JOIN @mAgent AS daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
	LEFT JOIN @mAgent AS dcAgent ON dcAgent.wAgentCodeIn = eb.wReqAgentCodeIn
	LEFT JOIN mDept AS reqDept ON eb.wReqDepartment = reqDept.wDeptCode --要求部門
	LEFT JOIN mDept AS folDept ON eb.wDeptFollwedCd = folDept.wDeptCode  --跟進部門
	LEFT JOIN mSupplier ms ON ms.wCode = ebh.wBookingLocation
	INNER JOIN mRoute r ON r.RowID = ebh.wRouteRid
	INNER JOIN @DebitCounter AS dc ON dc.wRowId = dsc.RowID
	INNER JOIN @RequestCounter AS rc ON rc.wRowId = rsc.RowID	            
	WHERE (@pSupplier = '' OR @pSupplier = ms.wCode) AND (eExp.wDate BETWEEN @pFDate AND @pTDate)  --扣数日期要用eExpTran的日期
	ORDER BY eb.wRefNo DESC, eExp.wDate DESC
END