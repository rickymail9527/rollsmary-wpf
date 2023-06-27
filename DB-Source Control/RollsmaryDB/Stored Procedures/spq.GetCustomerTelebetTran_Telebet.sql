SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerTelebetTran_Telebet] (
    /*
EXEC spq.GetCustomerTelebetTran_Telebet 33, 'CAGE', ''
*/
    @pCompNo	   INT,
    @pOperateType VARCHAR(10),
    @pLineGrp	   NVARCHAR(10)
)
WITH RECOMPILE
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
		wIsReserved varchar(1),
		wIsBPlay CHAR(1),
		wIsExtGrp CHAR(1)
		

	)
	SELECT * FROM @sTmpTable
	RETURN;
	--*/

	SELECT
		mctl.RowID
	INTO
		#tmp
	FROM 
		mCustomerTelebetLog mctl
	INNER JOIN 
		dbo.mAgent ma ON ma.wAgentCodeIn = mctl.wAgentCodeIn
	WHERE 
		mctl.wCompNo = @pCompNo
	AND 
		mctl.wRequestStatus = 'I'
	AND 
		mctl.wOperateType = @pOperateType
	AND 
		mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
	AND 
		(@pLineGrp = '' OR ma.wLineGrp = @pLineGrp);

    WITH cteAllBplayTran
    AS (
	   SELECT RowID, wTelebetSessionID, wCapLimit, wRollSource FROM dbo.eBPlayTran AS ebpt WITH (nolock)
	   UNION ALL
	   SELECT RowID, wTelebetSessionID, wCapLimit, wRollSource FROM arch.vwBPlayTran AS vbpt WITH (nolock)
    ),
    cteAllBplayTranDtl
    AS (
	   SELECT RowID, wCapitalType, wBPlayTranRID, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd WITH (nolock) WHERE ebptd.wSeqNo = 1
	   UNION ALL
	   SELECT RowID, wCapitalType, wBPlayTranRID, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd WITH (nolock) WHERE vbptd.wSeqNo = 1
    )

    SELECT
	   mctl.RowID,
	   ma.wAgentCode_Display,
	   mctl.wAgentCodeIn,
	   CASE WHEN (mctl.wIsAddCapital = 'Y' AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')) THEN 'ADDCAPITAL' ELSE mctl.wType END AS wType,
	   --'ADDCAPITAL' AS wType,
	   mctl.wCurDateTime,
	   mc.wTelbCustomerID,
	   mctl.wCustomerID,
	   mc.wCustCName,
	   mc.wTelbCurrCode,
	   mctl.wRolling,
	   mctl.wTelbCreditAvaliable,
	   CASE WHEN (mctl.wTelbNotifyAgent = 'EVERY_TIME') THEN '' ELSE mctl.wTelbCreditType END AS wTelbCreditType,
	   CASE WHEN (mctl.wTelbCreditType = 'CHIPB') THEN N'存卡' WHEN (mctl.wTelbCreditType = 'CREDIT') THEN N'批額' ELSE N'' END AS wTelbCashTypeStr,
	   CASE WHEN (mctl.wTelbNotifyAgent = 'EVERY_TIME') THEN N'每次通知' ELSE N'不用通知' END AS wTelbNotifyAgentStr,
	   CASE WHEN (mctl.wTelbBPlayRatio = 100) THEN N'全佔' WHEN (mctl.wTelbBPlayRatio = 50) THEN N'半佔' ELSE N'零佔' END AS wTelbBPlayRatioStr,
	   mctl.wExtNo,
	   mctl.wSessionID,
	   mctl.wRollTranID,
	   mctl.wInProgress,
	   mctl.wUpdby,
	   mc.wStatus,
	   mctl.wTelSMS,
	   mctl.wReservationRid,
	   ebptd.wCapitalType,
	   ebpt.wCapLimit,
	   mctl.wRemark,
	   mctl.wTelbNotifyAgent,
	   ebpt.wRollSource,
	   mctl.wReservedBy,
	   wReservedByCName = ISNULL(mu.wCName, ''),
	   wIsReserved = IIF(ISNULL(mu.wCName, '') = '', 'N', 'Y'),
	   wIsBPlay = IIF(ISNULL(ebpt.wTelebetSessionID, 0) = 0, 'N', 'Y'),
	   wIsExtGrp = 'N',
	   mctl.wIsVoiceCall
    FROM dbo.mCustomerTelebetLog mctl
    INNER JOIN #tmp fil ON fil.RowID = mctl.RowID
	INNER JOIN dbo.mCustomer mc ON mc.RowID = mctl.wCustomerRid
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mctl.wAgentCodeIn
    INNER JOIN dbo.mAgentExt ae ON ae.wAgentCodeIn = mctl.wAgentCodeIn
    LEFT JOIN cteAllBplayTran ebpt ON ebpt.wTelebetSessionID = mctl.wSessionID
    LEFT JOIN cteAllBplayTranDtl ebptd ON ebpt.RowID = ebptd.wBPlayTranRID
    LEFT JOIN dbo.mUsr mu ON mctl.wReservedBy = mu.RowID
	ORDER BY 
		mctl.wCurDateTime DESC;
	
	IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
		DROP TABLE #tmp;

	/* Original Ver
    WITH cteAllBplayTran
    AS (
	   SELECT RowID, wTelebetSessionID, wCapLimit, wRollSource FROM dbo.eBPlayTran AS ebpt WITH (nolock)
	   UNION ALL
	   SELECT RowID, wTelebetSessionID, wCapLimit, wRollSource FROM arch.vwBPlayTran AS vbpt WITH (nolock)
    ),
    cteAllBplayTranDtl
    AS (
	   SELECT RowID, wCapitalType, wBPlayTranRID, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd WITH (nolock)
	   UNION ALL
	   SELECT RowID, wCapitalType, wBPlayTranRID, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd WITH (nolock)
    )
    SELECT
	   mctl.RowID,
	   mctl.wDate,
	   mctl.wShift,
	   mctl.wCurDateTime,
	   mctl.wAgentCodeIn,
	   mctl.wCustomerID,
	   mctl.wSessionID,
	   mctl.wRollTranID,
	   mctl.wType,
	   mctl.wRequestStatus,
	   mctl.wRollingStatus,
	   mctl.wResponse,
	   mctl.wUpdDt,
	   mctl.wRolling,
	   mctl.wExtNo,
	   mctl.wCompNo,
	   mctl.wOperateType,
	   mctl.wCallBackStatus,
	   mctl.wCreditType,
	   mctl.wCustomerRid,
	   mctl.wTelSMS,
	   mctl.wCurrCode,
	   mctl.wUpdby,
	   mctl.wInProgress,
	   mctl.wActivationDt,
	   mctl.wReservationRid,
	   mctl.wCageCodeIn,
	   mctl.wReservedBy,
	   mctl.wTelbCreditAvaliable,
	   mctl.wTelbCreditType,
	   mctl.wTelbCashType,
	   mctl.wTelbNotifyAgent,
	   mctl.wTelbBPlayRatio,
	   mctl.wRemark,
	   mctl.wIsAddCapital,
	   mctl.wIsVoiceCall,
	   ma.wAgentCode_Display,
	   ebpt.wTelebetSessionID,
	   ebptd.wCapitalType,
	   ebpt.wCapLimit,
	   ebpt.wRollSource,
	   mu.wCName AS wReservedByCName,
	   ae.wIsExtGrp
    INTO #sCustomerTelebetLog
    FROM mCustomerTelebetLog mctl WITH (NOLOCK)
    INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mctl.wAgentCodeIn
    LEFT JOIN dbo.mAgentExt ae ON ae.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN cteAllBplayTran ebpt ON ebpt.wTelebetSessionID = mctl.wSessionID
    LEFT JOIN cteAllBplayTranDtl ebptd ON ebpt.RowID = ebptd.wBPlayTranRID
								 AND ebptd.wSeqNo = 1
    LEFT JOIN dbo.mUsr mu ON mctl.wReservedBy = mu.RowID
    WHERE mctl.wCompNo = @pCompNo
		AND mctl.wRequestStatus = 'I'
		AND mctl.wOperateType = @pOperateType
		AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
		AND (   ma.wLineGrp = @pLineGrp
			   OR @pLineGrp = ''
		    );

    SELECT
	   mctl.RowID,
	   mctl.wAgentCode_Display,
	   mctl.wAgentCodeIn,
	   CASE WHEN (mctl.wIsAddCapital = 'Y' AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')) THEN 'ADDCAPITAL' ELSE mctl.wType END AS wType,
	   --'ADDCAPITAL' AS wType,
	   mctl.wCurDateTime,
	   mc.wTelbCustomerID,
	   mctl.wCustomerID,
	   mc.wCustCName,
	   mc.wTelbCurrCode,
	   mctl.wRolling,
	   mctl.wTelbCreditAvaliable,
	   CASE WHEN (mctl.wTelbNotifyAgent = 'EVERY_TIME') THEN '' ELSE mctl.wTelbCreditType END AS wTelbCreditType,
	   CASE WHEN (mctl.wTelbCashType = 'CHIPB') THEN N'存卡' WHEN (mctl.wTelbCashType = 'CREDIT') THEN N'批額' ELSE N'' END AS wTelbCashTypeStr,
	   CASE WHEN (mctl.wTelbNotifyAgent = 'EVERY_TIME') THEN N'每次通知' ELSE N'不用通知' END AS wTelbNotifyAgentStr,
	   CASE WHEN (mctl.wTelbBPlayRatio = 100) THEN N'全佔' WHEN (mctl.wTelbBPlayRatio = 50) THEN N'半佔' ELSE N'零佔' END AS wTelbBPlayRatioStr,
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
	   mctl.wRemark,
	   mctl.wTelbNotifyAgent,
	   mctl.wRollSource,
	   mctl.wReservedBy,
	   ISNULL(mctl.wReservedByCName, '') AS wReservedByCName,
	   CASE WHEN ISNULL(mctl.wReservedByCName, '') = '' THEN 'N' ELSE 'Y' END AS wIsReserved,
	   CASE WHEN ISNULL(mctl.wTelebetSessionID, 0) = 0 THEN 'N' ELSE 'Y' END AS wIsBPlay,
	   wIsExtGrp,
	   mctl.wIsVoiceCall

    FROM #sCustomerTelebetLog mctl
    INNER JOIN dbo.mCustomer mc ON mc.RowID = mctl.wCustomerRid
    ORDER BY mctl.wCurDateTime DESC;

    IF OBJECT_ID('tempdb..#sCustomerTelebetLog') IS NOT NULL
	   DROP TABLE #sCustomerTelebetLog;
	*/
END;
GO
