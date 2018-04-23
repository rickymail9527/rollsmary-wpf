
CREATE PROCEDURE [spq].[GetCustomerTelebetTran_Telebet] (
	/*
EXEC spq.GetCustomerTelebetTran_Telebet 41, 'CAGE', ''
*/
	@pCompNo INT,
	@pOperateType VARCHAR(10),
	@pLineGrp NVARCHAR(10)
	)
AS
BEGIN
	/*
	DECLARE @sTmpTable TABLE (
		RowID BIGINT,
		wAgentCode_Display NVARCHAR(40),
		wAgentCodeIn VARCHAR(14),
		wType VARCHAR(20),
		wCurDateTime DATETIME2,
		wTelbCustomerID VARCHAR(30),
		wCustomerID VARCHAR(30),
		wCustCName NVARCHAR(30),
		wTelbCurrCode VARCHAR(3),
		wRolling NUMERIC(18, 4),
		wTelbCreditAvaliable NUMERIC(18, 4),
		wTelbCreditType VARCHAR(10),
		wTelbCashTypeStr NVARCHAR(20),
		wTelbNotifyAgentStr NVARCHAR(20),
		wTelbBPlayRatioStr NVARCHAR(20),
		wExtNo VARCHAR(15),
		wSessionID BIGINT,
		wRollTranID BIGINT,
		wInProgress CHAR(1),
		wUpdby BIGINT,
		wStatus CHAR(1),
		wTelSMS VARCHAR(200),
		wReservationRid BIGINT,
		wCapitalType VARCHAR(15),
		wCapLimit CHAR(1),
		wRemark NVARCHAR(200),
		wTelbNotifyAgent VARCHAR(10),
		wRollSource VARCHAR(15),
		wReservedBy BIGINT,
		wReservedByCName nvarchar(30),
		wIsReserved varchar(1)

	)
	SELECT * FROM @sTmpTable
	RETURN;
	--*/
	SELECT 
		mctl.RowID,
		mctl.wAgentCodeIn,
		mctl.wType,
		mctl.wCurDateTime,
		mctl.wRolling,
		mctl.wExtNo,
		mctl.wSessionID,
		mctl.wRollTranID,
		mctl.wInProgress,
		mctl.wUpdby,
		mctl.wTelSMS,
		mctl.wReservationRid,	
		mctl.wCustomerRid,
		mctl.wCustomerID,
		ma.wAgentCode_Display,
		ebpt.wTelebetSessionID, 
		ebptd.wCapitalType, 
		ebpt.wCapLimit,
		ebpt.wRollSource,
		mctl.wReservedBy,
		mu.wCName AS wReservedByCName
	INTO #sCustomerTelebetLog
	FROM mCustomerTelebetLog mctl WITH (NOLOCK)
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mctl.wAgentCodeIn
		LEFT JOIN dbo.eBPlayTran ebpt
			ON ebpt.wTelebetSessionID = mctl.wSessionID
		LEFT JOIN dbo.eBPlayTranDtl ebptd
			ON ebpt.RowID = ebptd.wBPlayTranRID
			AND ebptd.wSeqNo = 1
		LEFT JOIN dbo.mUsr mu
			ON mctl.wReservedBy = mu.RowID
	WHERE mctl.wCompNo = @pCompNo
		AND mctl.wRequestStatus = 'I'
		AND mctl.wOperateType = @pOperateType
		AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
		AND (
			ma.wLineGrp = @pLineGrp
			OR @pLineGrp = ''
		)

	;WITH cteActiveTelbCust
	AS (
		SELECT mctl.wSessionID
		FROM dbo.mCustomerTelebetLog mctl
		WHERE 
			mctl.wCompNo=@pCompNo
			AND mctl.wType = 'CUSTLOG'			
			AND mctl.wRollingStatus NOT IN ('2', '9')
			AND mctl.wRollTranID > 0
		),
	cteTelbRolling
	AS (
		SELECT mctl.wAgentCodeIn,
			mctl.wCustomerRid,
			SUM(mctl.wRolling) AS wRollingAmt
		FROM cteActiveTelbCust catc
		INNER JOIN dbo.mCustomerTelebetLog mctl
			ON mctl.wSessionID = catc.wSessionID
		WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
			AND mctl.wRequestStatus = 'S'
		GROUP BY mctl.wAgentCodeIn,
			mctl.wCustomerRid
		),
	ctePoint
	AS (
		SELECT etcb.wAgentCodeIn,
			etcb.wCustomerRid,
			SUM(wAmount * cl.wFxRate) AS wTotAmount
		FROM eTelebetCustBal etcb
		LEFT JOIN dbo.mCustomer mc
			ON mc.RowID = etcb.wCustomerRid
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrListByDate('', '', NULL)
			) cl
			ON etcb.wCurrCode = cl.wCurr
				AND mc.wTelbCurrCode = cl.wToCurr
		GROUP BY etcb.wAgentCodeIn,
			etcb.wCustomerRid
		),
	cteSessionCnt
	AS (
		SELECT mctl.wSessionID,
			count(1) AS wCnt
		FROM dbo.mCustomerTelebetLog mctl
		WHERE 
			mctl.wCompNo=@pCompNo
			AND	mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
			AND mctl.wRequestStatus <> 'F'
		GROUP BY mctl.wSessionID
		)

	SELECT 
		mctl.RowID,
		mctl.wAgentCode_Display,
		mctl.wAgentCodeIn,
		CASE WHEN (
					csc.wCnt > 1
					AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
					) THEN 'ADDCAPITAL' ELSE mctl.wType END AS wType,
		mctl.wCurDateTime,
		mc.wTelbCustomerID,
	    mctl.wCustomerID,
		mc.wCustCName,
		mc.wTelbCurrCode,
		mctl.wRolling,
		isnull(cp.wTotAmount, 0) - ISNULL(ctr.wRollingAmt, 0) AS wTelbCreditAvaliable,
		CASE WHEN (mc.wTelbNotifyAgent = 'EVERY_TIME') THEN '' ELSE mc.wTelbCreditType END AS wTelbCreditType,
		CASE WHEN (mc.wTelbNotifyAgent != 'EVERY_TIME') AND (mc.wTelbCreditType = 'CHIPB') THEN N'存卡' 
			 WHEN (mc.wTelbNotifyAgent != 'EVERY_TIME') AND (mc.wTelbCreditType = 'CREDIT') THEN N'批額'
			 ELSE N'' END AS wTelbCashTypeStr,
		CASE WHEN (mc.wTelbNotifyAgent = 'EVERY_TIME') THEN N'每次通知' ELSE N'不用通知' END AS wTelbNotifyAgentStr,
		CASE WHEN (mc.wTelbBPlayRatio = 100) THEN N'全佔' WHEN (mc.wTelbBPlayRatio = 50) THEN N'半佔' ELSE N'零佔' END AS wTelbBPlayRatioStr,
		mctl.wExtNo,
		mctl.wSessionID,
		mctl.wRollTranID,
		mctl.wInProgress,
		mctl.wUpdby,
		mc.wStatus,
		mctl.wTelSMS,
		mctl.wReservationRid,
		mctl.wCapitalType,
		mctl.wCapLimit,
		mc.wRemark,
		mc.wTelbNotifyAgent,
		mctl.wRollSource,
		mctl.wReservedBy,
		ISNULL(mctl.wReservedByCName, '') AS wReservedByCName,
		Case When ISNULL(mctl.wReservedByCName, '') = 'N' Then 'Y' Else '
		' END As  wIsReserved
	FROM #sCustomerTelebetLog mctl
	INNER JOIN dbo.mCustomer mc
		ON mc.RowID = mctl.wCustomerRid
	LEFT JOIN cteSessionCnt csc
		ON csc.wSessionID = mctl.wSessionID
	LEFT JOIN ctePoint cp
		ON mctl.wAgentCodeIn = cp.wAgentCodeIn
			AND mctl.wCustomerRid = cp.wCustomerRid
	LEFT JOIN cteTelbRolling ctr
		ON mctl.wAgentCodeIn = ctr.wAgentCodeIn
			AND mctl.wCustomerRid = ctr.wCustomerRid
	ORDER BY mctl.wCurDateTime DESC

	
	IF OBJECT_ID('tempdb..#sCustomerTelebetLog') IS NOT NULL
	DROP TABLE #sCustomerTelebetLog
END