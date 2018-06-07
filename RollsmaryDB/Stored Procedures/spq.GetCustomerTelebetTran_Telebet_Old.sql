SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerTelebetTran_Telebet_Old] (
    /*
EXEC spq.GetCustomerTelebetTran_Telebet 33, 'CAGE', ''
*/
    @pCompNo	   INT,
    @pOperateType VARCHAR(10),
    @pLineGrp	   NVARCHAR(10)
)
AS
BEGIN
    ;WITH cteAllBplayTran AS
	(
	    SELECT RowID, wTelebetSessionID, wCapLimit FROM dbo.eBPlayTran AS ebpt WITH (nolock)
	    UNION ALL
	    SELECT RowID, wTelebetSessionID, wCapLimit FROM arch.vwBPlayTran AS vbpt WITH (nolock)
	),
		cteAllBplayTranDtl AS
	(
	    SELECT RowID, wCapitalType, wSeqNo, wBPlayTranRID FROM dbo.eBPlayTranDtl AS ebptd WITH (nolock)
	    UNION ALL
	    SELECT RowID, wCapitalType, wSeqNo, wBPlayTranRID FROM arch.vwBPlayTranDtl AS vbptd WITH (nolock)
	),
		cteAllTelebetCustBal AS 
	(
		SELECT RowID, wAgentCodeIn, wCustomerRid, wAmount, wCurrCode FROM dbo.eTelebetCustBal AS etcb WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCustomerRid, wAmount, wCurrCode FROM arch.vwTelebetCustBal AS vtcb WITH (nolock)
	),
		cteActiveTelbCust AS
	(
	    SELECT mctl.wSessionID
	    FROM dbo.mCustomerTelebetLog mctl
	    WHERE mctl.wType = 'CUSTLOG'
			AND mctl.wRollTranID > 0
			AND mctl.wRollingStatus NOT IN ('2', '9')
	),
		cteTelbRolling AS
	(
	    SELECT
		   mctl.wAgentCodeIn,
		   mctl.wCustomerRid,
		   SUM(mctl.wRolling) AS wRollingAmt
	    FROM cteActiveTelbCust catc
	    INNER JOIN dbo.mCustomerTelebetLog mctl ON mctl.wSessionID = catc.wSessionID
	    WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
			AND mctl.wRequestStatus = 'S'
	    GROUP BY mctl.wAgentCodeIn,
			   mctl.wCustomerRid
	),
		ctePoint AS
	(
	    SELECT
		   etcb.wAgentCodeIn,
		   etcb.wCustomerRid,
		   SUM(wAmount * cl.wFxRate) AS wTotAmount
	    FROM cteAllTelebetCustBal etcb
	    LEFT JOIN dbo.mCustomer mc ON mc.RowID = etcb.wCustomerRid
	    LEFT JOIN (SELECT * FROM dbo.fnGetCurrListByDate('', '', NULL) ) cl ON etcb.wCurrCode = cl.wCurr
																AND mc.wTelbCurrCode = cl.wToCurr
	    GROUP BY etcb.wAgentCodeIn,
			   etcb.wCustomerRid
	),
		cteSessionCnt AS
	(
	    SELECT
		   mctl.wSessionID,
		   COUNT(1) AS wCnt
	    FROM dbo.mCustomerTelebetLog mctl
	    WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
			AND mctl.wRequestStatus <> 'F'
	    GROUP BY mctl.wSessionID
	),
		cteBPlay AS
	(
	    SELECT
		   ebpt.wTelebetSessionID,
		   ebptd.wCapitalType,
		   ebpt.wCapLimit
	    FROM mCustomerTelebetLog mctl
	    LEFT JOIN cteAllBplayTran ebpt ON ebpt.wTelebetSessionID = mctl.wSessionID
	    LEFT JOIN cteAllBplayTranDtl ebptd ON ebpt.RowID = ebptd.wBPlayTranRID
									 AND ebptd.wSeqNo = 1
	    WHERE mctl.wCompNo = @pCompNo
			AND mctl.wRequestStatus = 'I'
			AND mctl.wOperateType = @pOperateType
			AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
	)
    SELECT
	   mctl.RowID,
	   ma.wAgentCode_Display,
	   mctl.wAgentCodeIn,
	   CASE WHEN (csc.wCnt > 1 AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')) THEN 'ADDCAPITAL' ELSE mctl.wType END AS wType,
	   mctl.wCurDateTime,
	   mc.wTelbCustomerID,
	   mc.wCustCName,
	   mc.wTelbCurrCode,
	   mctl.wRolling,
	   ISNULL(cp.wTotAmount, 0) - ISNULL(ctr.wRollingAmt, 0) AS wTelbCreditAvaliable,
	   mc.wTelbCreditType,
	   CASE WHEN (mc.wTelbCreditType = 'CHIPB') THEN N'存卡' WHEN (mc.wTelbCreditType = 'CREDIT') THEN N'批額' ELSE N'' END AS wTelbCashTypeStr,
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
	   bp.wCapitalType,
	   bp.wCapLimit,
	   mc.wRemark
    FROM dbo.mCustomerTelebetLog mctl
    INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mctl.wAgentCodeIn
    INNER JOIN dbo.mCustomer mc ON mc.RowID = mctl.wCustomerRid
    LEFT JOIN cteSessionCnt csc ON csc.wSessionID = mctl.wSessionID
    LEFT JOIN ctePoint cp ON mctl.wAgentCodeIn = cp.wAgentCodeIn
					    AND mctl.wCustomerRid = cp.wCustomerRid
    LEFT JOIN cteTelbRolling ctr ON mctl.wAgentCodeIn = ctr.wAgentCodeIn
							 AND mctl.wCustomerRid = ctr.wCustomerRid
    LEFT JOIN cteBPlay bp ON mctl.wSessionID = bp.wTelebetSessionID
    WHERE mctl.wCompNo = @pCompNo
		AND mctl.wRequestStatus = 'I'
		AND mctl.wOperateType = @pOperateType
		AND mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
		AND (   ma.wLineGrp = @pLineGrp
			   OR @pLineGrp = ''
		    )
    ORDER BY mctl.wCurDateTime DESC;
END;
GO
