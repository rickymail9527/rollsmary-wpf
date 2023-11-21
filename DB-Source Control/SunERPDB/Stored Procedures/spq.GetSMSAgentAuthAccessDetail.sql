SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSAgentAuthAccessDetail]

	-- OP#530 新增授權人 取消費授權 
	@pAgentCodeIn AS VARCHAR(14)
	

AS
BEGIN
	
	SET NOCOUNT ON;

    SELECT maaa.wAgentCodeIn AS wAgentCodeIn,
			-- 帳房授權
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS AuComm,
            ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS AuIOU,              
            ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS AuStore,

			-- 消費授權
            ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_SHOPPING') THEN maaa.wValue END), 'N') AS AuShopping,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_ROOM') THEN maaa.wValue END), 'N') AS AuRoom,				   
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_FREE_CAR') THEN maaa.wValue END), 'N') AS AuFreeCar,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_CHARGED_CAR') THEN maaa.wValue END), 'N') AS AuChargedCar,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_PLACE_EXPENSE_CATE_F') THEN maaa.wValue END), 'N') AS AuPlaceExpenseCateF,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_SIGNTHE_BILL') THEN maaa.wValue END), 'N') AS AuSigntheBill,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_BOAT') THEN maaa.wValue END), 'N') AS AuBoat,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_SHOW_TICKET') THEN maaa.wValue END), 'N') AS AuShowTicket,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_TICKET') THEN maaa.wValue END), 'N') AS AuTicket,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_FLIGHT') THEN maaa.wValue END), 'N') AS AuFlight,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_PRIVATE_PLANE_BOOKING') THEN maaa.wValue END), 'N') AS AuPrivatePlaneBooking,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_CHECKIN_BOOKING') THEN maaa.wValue END), 'N') AS AuCheckinBooking,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_VISA') THEN maaa.wValue END), 'N') AS AuVisa,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_YACHT') THEN maaa.wValue END), 'N') AS AuYacht, --遊艇			
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_CHECK_POINT') THEN maaa.wValue END), 'N') AS AuCheckPoint,
			ISNULL(mae.wAuRemark,'N') AS wAuExpRemark, -- 備註是否被勾選
			mae.wAuRemarkValue AS wAuExpRemarkValue 
			--ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_WALLET') THEN maaa.wValue END), 'N') AS AuWallet, --錢包消費
			
			FROM RollsMary.dbo.mLookUp AS mlu		
			LEFT JOIN RollsMary.dbo.mAgentAuthAccess AS maaa ON maaa.wAuTypeCode = mlu.wCode
			LEFT JOIN RollsMary.dbo.mAgentExt AS mae ON mae.wAgentCodeIn = maaa.wAgentCodeIn
			WHERE mlu.wType = 'AG_AUTH_ACCESS'
			AND mlu.wCode IN ('AU_COMM','AU_IOU','AU_STORE','AU_ROOM', 'AU_SHOPPING', 'AU_FREE_CAR','AU_CHARGED_CAR',
							'AU_PLACE_EXPENSE_CATE_F','AU_SIGNTHE_BILL','AU_VISA',
							'AU_CHECK_POINT','AU_BOAT', 'AU_SHOW_TICKET','AU_TICKET',
							'AU_FLIGHT','AU_PRIVATE_PLANE_BOOKING','AU_CHECKIN_BOOKING','AU_VISA','AU_YACHT','AU_CHECK_POINT')
		AND
		(
			maaa.wAgentCodeIn = ISNULL(@pAgentCodeIn, maaa.wAgentCodeIn)
			OR @pAgentCodeIn = ''
		)
		GROUP BY maaa.wAgentCodeIn, mae.wAuRemark, mae.wAuRemarkValue;
END
GO
