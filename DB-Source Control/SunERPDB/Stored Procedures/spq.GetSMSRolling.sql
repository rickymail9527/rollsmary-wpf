SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--EXEC [spq].[GetSMSRolling] 10000000010712
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSRolling]
(
    @pRollTranID AS BIGINT,
    @pSection AS    INT    = NULL,
    @pUpdBy AS      BIGINT = 0
)
AS
--DECLARE
--	@pRollTranID AS BIGINT = 23000000050270, 
-- @pSection AS INT = NULL
BEGIN
    --SET FMTONLY OFF;
    SET NOCOUNT ON;
	--DECLARE @sRtnTable TABLE(
	--	RowID BIGINT,
	--	AgentCodeIn VARCHAR(14),
	--	CustWinLoss NUMERIC(22, 4),
	--	Rolling NUMERIC(38,6),
	--	OutDateTime DATETIME2,
	--	CapitalCash NUMERIC(38,4),
	--	CapitalShare NUMERIC(38,4),
	--	CapitalIOU NUMERIC(38,4),
	--	CapitalCIOU NUMERIC(38,4),
	--	CapitalMIOU NUMERIC(38,4),
	--	CurrCode VARCHAR(3),
	--	CustWinLossCnt INT,
	--	CapitalAmt NUMERIC(18,4),
	--	CapitalRemark NVARCHAR(200),
	--	LeaveRemark NVARCHAR(200),
	--	CageCName NVARCHAR(30),
	--	AgentCode NVARCHAR(20),
	--	AgentCName NVARCHAR(50),
	--	AgentEName NVARCHAR(40),
	--	AgentNo NVARCHAR(20),
	--	UpLvlAgentCode VARCHAR(14),
	--	Capital NUMERIC(38,4),
	--	IOUCnt INT,
	--	UsrId VARCHAR(15),
	--	UpdByCName NVARCHAR(30),
	--	TelbCName NVARCHAR(61),
	--	AgentLine NVARCHAR(100),
	--	OperateType VARCHAR(5),
	--	PitTel VARCHAR(30)
	--)
	--SELECT * FROM @sRtnTable; RETURN

    DECLARE @sCNT           AS INT            = 1,
            @sCapitalAmt    AS NUMERIC(18, 4) = 0,
            @sCapitalRemark AS NVARCHAR(200)  = N'',
            @sLeaveRemark   AS NVARCHAR(200)  = N'',
            @sAgentLine     AS NVARCHAR(100)  = N'',
            @sOperateType   AS VARCHAR(5)     = '',
            @sRollTranNo    AS VARCHAR(14)    = @pRollTranID, -- Convert To Varchar
            @sUpdBy         AS BIGINT         = @pUpdBy; -- OP#36285, 轉碼及上下數跟進人改為跟進主管

    SET @sCapitalAmt = NULL;
    SET @sCapitalRemark = N'';
    SET @sLeaveRemark = N'';

	-- 跟單員工要顯示場面員工ID, PS: 等Preview有 pass UpdBy 入黎後會 del
	--SELECT TOP 1 @sUpdBy = pt.UpdBy FROM dbo.PitTran AS pt WHERE pt.RollTranNo = @sRollTranNo ORDER BY pt.UpdDT DESC;

    --SELECT @sCNT = COUNT(DISTINCT wBatchNo)
    --FROM eCustWinLossTran cwt
    --WHERE wRollTranNo = @sRollTranNo
    --GROUP BY cwt.wBatchNo;

    -- All RollTran
    ;
    WITH cteAllRollTran AS
    (
        SELECT RowID,
               wTranNo,
               wCompNo,
               wCageCodeIn,
               wDate,
               wShift,
               wInDateTime,
               wOutDateTime,
               wCounter,
               wRollCount,
               wChipCode,
               wAgentCodeIn,
               wCurrCode,
               wCardCode,
               wRolling,
               wCustWinLoss,
               wStatus,
               wStatus_Place,
               wStatus_SMS,
               wPeriodCodeIn,
               wUpdBy,
               wUpdDt,
               wTelbSessionID,
               wPlayType
        FROM RollsMary.arch.vwRollTran WITH (NOLOCK)
        UNION ALL
        SELECT RowID,
               wTranNo,
               wCompNo,
               wCageCodeIn,
               wDate,
               wShift,
               wInDateTime,
               wOutDateTime,
               wCounter,
               wRollCount,
               wChipCode,
               wAgentCodeIn,
               wCurrCode,
               wCardCode,
               wRolling,
               wCustWinLoss,
               wStatus,
               wStatus_Place,
               wStatus_SMS,
               wPeriodCodeIn,
               wUpdBy,
               wUpdDt,
               wTelbSessionID,
               wPlayType
        FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
    )
    SELECT rt.*
    INTO #sAllRollTran
    FROM cteAllRollTran AS rt
    WHERE rt.RowID = @pRollTranID;

    WITH cteAllRollTranDtl AS
    (
        SELECT vrtd.RowID,
               vrtd.wTranNo,
               vrtd.wRolling,
               STRING_AGG(ertdi.wIOURefNo, ',') AS wIOURefNo,
               vrtd.wSetType
        FROM RollsMary.arch.vwRollTranDtl       AS vrtd WITH (NOLOCK)
        LEFT JOIN RollsMary.dbo.eRollTranDtlIOU AS ertdi
            ON ertdi.wReferRID = vrtd.RowID
        WHERE @pSection IS NULL
              OR vrtd.wSection = @pSection
        GROUP BY vrtd.RowID,
                 vrtd.wTranNo,
                 vrtd.wRolling,
                 vrtd.wSetType
        UNION ALL
        SELECT ertd.RowID,
               ertd.wTranNo,
               ertd.wRolling,
               STRING_AGG(ertdi.wIOURefNo, ',') AS wIOURefNo,
               ertd.wSetType
        FROM RollsMary.dbo.eRollTranDtl         AS ertd WITH (NOLOCK)
        LEFT JOIN RollsMary.dbo.eRollTranDtlIOU AS ertdi
            ON ertdi.wReferRID = ertd.RowID
        WHERE @pSection IS NULL
              OR ertd.wSection = @pSection
        GROUP BY ertd.RowID,
                 ertd.wTranNo,
                 ertd.wRolling,
                 ertd.wSetType
    )
    SELECT rtd.RowID,
           rtd.wTranNo,
           rtd.wRolling,
           rtd.wIOURefNo,
           rtd.wSetType
    INTO #sAllRollTranDtl
    FROM cteAllRollTranDtl   AS rtd WITH (NOLOCK)
    INNER JOIN #sAllRollTran AS rt
        ON rt.wTranNo = rtd.wTranNo;

    SELECT TOP 1
           @sAgentLine = ISNULL(a.wAgentCode_Old, '')
    FROM #sAllRollTran                   AS rt
    INNER JOIN RollsMary.dbo.mAgentLevel AS al
        ON rt.wAgentCodeIn = al.wAgentCodeIn
           AND al.wAgentCodeIn = al.wLvlAgentCodeIn
           AND al.wExpireYearMth = ''
    INNER JOIN RollsMary.dbo.mAgentLevel AS alGrp
        ON al.wShareLevel = alGrp.wShareLevel
           AND alGrp.wAgentCodeIn = al.wAgentCodeIn
           AND alGrp.wIsShareGrp = 'Y'
    INNER JOIN RollsMary.dbo.mAgent      AS a
        ON alGrp.wLvlAgentCodeIn = a.wAgentCodeIn
           AND a.wGroupNo != ''
    WHERE rt.RowID = @pRollTranID
          AND al.wExpireYearMth = ''
          AND alGrp.wExpireYearMth = ''
    ORDER BY alGrp.wAgentLevel DESC;

    --IF @sCNT = 1
    --BEGIN
    --	SELECT @sCapitalAmt = wCapitalAmt,
    --		@sCapitalRemark = wCapitalRemark,
    --		@sLeaveRemark = wLeaveRemark
    --	FROM eCustWinLossTran cwt
    --	WHERE wRollTranNo = @sRollTranNo
    --	ORDER BY cwt.wStartTime
    --END
    --ELSE
    --BEGIN
    --	-- 臨時用
    --	SELECT @sCapitalRemark = CASE wOperateType WHEN 'OP' THEN N'營運' WHEN 'EXOP' THEN N'私營' ELSE '' END
    --	FROM eCustWinLossTran
    --	WHERE wRollTranNo = @sRollTranNo
    --END

    --SELECT @sOperateType = wOperateType FROM eCustWinLossTran
    --	WHERE wRollTranNo = @sRollTranNo

    SELECT rt.RowID,
           rt.wAgentCodeIn                                                                      AS AgentCodeIn,
           rt.wCustWinLoss                                                                      AS CustWinLoss,
           CASE
               WHEN rtd.wRolling IS NULL
                    OR rtd.wRolling = 0 THEN 0
               ELSE rtd.wRolling * ISNULL(ccp.wFxRate, 1)
           END                                                                                  AS Rolling,
           rt.wOutDateTime                                                                      AS OutDateTime,
           rt.wCapitalCash                                                                      AS CapitalCash,
           rt.wCapitalShare                                                                     AS CapitalShare,
           rt.wCapitalIOU                                                                       AS CapitalIOU,
           rt.wCapitalCIOU                                                                      AS CapitalCIOU,
           rt.wCapitalMIOU                                                                      AS CapitalMIOU,
           rt.wCurrCode                                                                         AS CurrCode,
           @sCNT                                                                                AS CustWinLossCnt,
           @sCapitalAmt                                                                         AS CapitalAmt,
           @sCapitalRemark                                                                      AS CapitalRemark,
           @sLeaveRemark                                                                        AS LeaveRemark,
           --cwt.wCapitalAmt, cwt.wLeaveRemark,
           c.wCName                                                                             AS CageCName,
           a.wAgentCode                                                                         AS AgentCode,
           a.wCName                                                                             AS AgentCName,
           a.wEName                                                                             AS AgentEName,
           a.wAgentNo                                                                           AS AgentNo,
           aUp.wAgentCode                                                                       AS UpLvlAgentCode,
           ISNULL(rtd.wCapital, 0)                                                              AS Capital,
           ISNULL(rtd.wIOUCnt, 0)                                                               AS IOUCnt,
           u.wUsrId                                                                             AS UsrId,
           u.wCName                                                                             AS UpdByCName,
           CASE WHEN mc.RowID IS NULL THEN '' ELSE mc.wTelbCustomerID + ' ' + mc.wCustCName END AS TelbCName,
           @sAgentLine                                                                          AS AgentLine,
           @sOperateType                                                                        AS OperateType,
		   cp.wPitTel AS PitTel
    FROM
    (
        SELECT rt.RowID,
               rt.wCompNo,
               rt.wCageCodeIn,
               rt.wTranNo,
               rt.wDate,
               rt.wShift,
               rt.wInDateTime,
               rt.wOutDateTime,
               rt.wCounter,
               rt.wRollCount,
               rt.wChipCode,
               rt.wAgentCodeIn,
               rt.wCurrCode,
               rt.wCardCode,
               rt.wRolling,
               rt.wCustWinLoss,
               rt.wStatus,
               rt.wStatus_Place,
               rt.wStatus_SMS,
               rt.wPeriodCodeIn,
               rt.wUpdBy,
               rt.wUpdDt,
               rt.wTelbSessionID,
               SUM(CASE WHEN rtdr.wRollTypeCode = 'C' AND rtd.wSetType = 'KEY' THEN rtdr.wRollInput ELSE 0 END)  AS wCapitalCash,
               SUM(CASE WHEN rtdr.wRollTypeCode = 'S' AND rtd.wSetType = 'KEY' THEN rtdr.wRollInput ELSE 0 END)  AS wCapitalShare,
               SUM(CASE WHEN rtdr.wRollTypeCode = 'I' AND rtd.wSetType = 'KEY' THEN rtdr.wRollInput ELSE 0 END)  AS wCapitalIOU,
               SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' AND rtd.wSetType = 'KEY' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalCIOU,
               SUM(CASE WHEN rtdr.wRollTypeCode = 'MI' AND rtd.wSetType = 'KEY' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalMIOU
        FROM #sAllRollTran                              AS rt
        LEFT OUTER JOIN #sAllRollTranDtl                AS rtd
            ON rt.wTranNo = rtd.wTranNo
        LEFT OUTER JOIN RollsMary.dbo.eRollTranDtlRatio AS rtdr
            ON rtd.RowID = rtdr.wReferRID
        WHERE (
                  rtd.wSetType = 'KEY'
                  OR rtd.wSetType IS NULL
                  OR rtd.wSetType = 'NORM'
              )
              OR
              (
                  (rt.wRollCount = 0)
                  OR
                  (
                      ISNULL(rt.wTelbSessionID, 0) > 0
                      AND rt.wPlayType = 'TEL'
                  )
              )
        GROUP BY rt.RowID,
                 rt.wCompNo,
                 rt.wCageCodeIn,
                 rt.wTranNo,
                 rt.wDate,
                 rt.wShift,
                 rt.wInDateTime,
                 rt.wOutDateTime,
                 rt.wCounter,
                 rt.wRollCount,
                 rt.wChipCode,
                 rt.wAgentCodeIn,
                 rt.wCurrCode,
                 rt.wCardCode,
                 rt.wRolling,
                 rt.wCustWinLoss,
                 rt.wStatus,
                 rt.wStatus_Place,
                 rt.wStatus_SMS,
                 rt.wPeriodCodeIn,
                 rt.wUpdBy,
                 rt.wUpdDt,
                 rt.wTelbSessionID
    )                                           AS rt
    LEFT JOIN RollsMary.dbo.mCage               AS c
        ON c.wCageCodeIn = rt.wCageCodeIn
    LEFT JOIN RollsMary.dbo.mAgent              AS a
        ON a.wAgentCodeIn = rt.wAgentCodeIn
    LEFT JOIN RollsMary.dbo.mAgent              AS aUp
        ON aUp.wAgentCodeIn = a.wUpLvlAgentCodeIn
    LEFT JOIN RollsMary.dbo.mUsr                AS u
        ON u.RowID = @sUpdBy
    LEFT JOIN
    (
        SELECT rtd.wTranNo,
               SUM(rtd.wRolling)                                                                   AS wRolling,
               SUM(CASE WHEN rtd.wSetType = 'KEY' THEN rtd.wRolling ELSE 0 END)                    AS wCapital,
               SUM(CASE WHEN rtd.wSetType = 'KEY' AND rtd.wIOURefNo IS NOT NULL THEN 1 ELSE 0 END) AS wIOUCnt
        FROM #sAllRollTranDtl AS rtd
        GROUP BY rtd.wTranNo
    )                                           AS rtd
        ON rt.wTranNo = rtd.wTranNo
    LEFT JOIN RollsMary.dbo.mCustomerTelebetLog AS mctl
        ON mctl.wType = 'CUSTLOG'
           AND rt.wTelbSessionID = mctl.wSessionID
    LEFT JOIN RollsMary.dbo.mCustomer           AS mc
        ON mc.RowID = mctl.wCustomerRid
    LEFT JOIN RollsMary.dbo.mChipCurrencyPeriod AS ccp
        ON rt.wCurrCode = ccp.wToCurrCode
           AND rt.wChipCode = ccp.wChipCode
	LEFT JOIN RollsMary.dbo.mCompany AS cp WITH(NOLOCK)
			ON rt.wCompNo = cp.wCompNo
    --LEFT JOIN dbo.eCustWinLossTran ecwlt 
    --	ON ecwlt.RowID = rt.RowID
    WHERE rt.RowID = @pRollTranID;

    IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
        DROP TABLE #sAllRollTran;
    IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
        DROP TABLE #sAllRollTranDtl;

END;









GO
