SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSPitTranTableRoll]
(
    /*SMS TABLEROLL
		EXEC spq.GetSMSPitTranTableRoll 80000000011059, '20190916165807887_8000_PIT'
		*/
    @pRowID BIGINT,
    @pUUID  VARCHAR(30)
)
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteRollingInfo AS
    (
        SELECT pt.RowID       AS PitTranRID,
               pt.RollTranNo,
               rt.wRefNoBPlay AS wRefNoBPlay,
			   rt.wIsHiddenPlay AS wIsHiddenPlay,
               SUM(   CASE
                          WHEN rtdr.wRollTypeCode = 'C'
                               AND rtd.wSetType = 'KEY' THEN
                              rtdr.wRollInput
                          ELSE
                              0
                      END
                  )           AS wCapitalCash,
               SUM(   CASE
                          WHEN rtdr.wRollTypeCode = 'S'
                               AND rtd.wSetType = 'KEY' THEN
                              rtdr.wRollInput
                          ELSE
                              0
                      END
                  )           AS wCapitalShare,
               SUM(   CASE
                          WHEN rtdr.wRollTypeCode = 'I'
                               AND rtd.wSetType = 'KEY' THEN
                              rtdr.wRollInput
                          ELSE
                              0
                      END
                  )           AS wCapitalIOU,
               SUM(   CASE
                          WHEN rtdr.wRollTypeCode = 'CI'
                               AND rtd.wSetType = 'KEY' THEN
                              rtdr.wRollInput
                          ELSE
                              0
                      END
                  )           AS wCapitalCIOU,
               SUM(   CASE
                          WHEN rtdr.wRollTypeCode = 'MI'
                               AND rtd.wSetType = 'KEY' THEN
                              rtdr.wRollInput
                          ELSE
                              0
                      END
                  )           AS wCapitalMIOU
        FROM dbo.PitTran                                AS pt
        LEFT JOIN RollsMary.dbo.eRollTran               AS rt
            ON pt.RollTranNo = rt.wTranNo
        LEFT OUTER JOIN RollsMary.dbo.eRollTranDtl      AS rtd
            ON rt.wTranNo = rtd.wTranNo
        LEFT OUTER JOIN RollsMary.dbo.eRollTranDtlRatio AS rtdr
            ON rtd.RowID = rtdr.wReferRID
        WHERE (
                  (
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
              )
              AND pt.RowID = @pRowID
        GROUP BY pt.RowID,
                 pt.RollTranNo,
                 rt.wRefNoBPlay,
				 rt.wIsHiddenPlay
    )
    SELECT pt.RowID                                                                                                                             AS RowID,
           IIF(pt.IsAnonymous = 'Y',
               (CASE pt.AnonymousName
                    WHEN 'M' THEN
                        N'先生'
                    WHEN 'F' THEN
                        N'小姐'
                END
               ),
               IIF(pt.AgentType = 'GAMBLERS', ma.wCName, IIF(ptc.CustType = 'TELBCUST', mc.wTelbCustomerID, ISNULL(c.CustName, ptc.CustName)))) AS CustName,
           CAST('' AS NVARCHAR(200))                                                                                                            AS CapitalRemark,
           CAST('' AS NVARCHAR(200))                                                                                                            AS LeaveRemark,
           pt.CurrCode,
           pt.OperateType,
           ISNULL(ert.wRefNoBPlay, '')                                                                                                          AS RefNoBPlay,
		   ISNULL(ert.wIsHiddenPlay,'N')																										AS IsHiddenPlay,
           ISNULL(ert.wCapitalCash, 0)                                                                                                          AS CapitalCash,
           ISNULL(ert.wCapitalShare, 0)                                                                                                         AS CapitalShare,
           ISNULL(ert.wCapitalIOU, 0)                                                                                                           AS CapitalIOU,
           ISNULL(ert.wCapitalCIOU, 0)                                                                                                          AS CapitalCIOU,
           ISNULL(ert.wCapitalMIOU, 0)                                                                                                          AS CapitalMIOU,
           pt.SMSRemark,
           CAST('Y' AS CHAR(1))                                                                                                                 AS ShowSMSRemark,
           IIF(ISNULL(ptc.CustType, '') = 'TELBCUST' AND pt.PlayType NOT LIKE '%TEL%', 'TEL', pt.PlayType)                                      AS PlayType,
           pts.UUID,
           pts.CheckInSMS,
           pts.CheckOutSMS,
           pts.EditSMS,
           pts.AddCapitalSMS,
           pts.PotentialSMS,
           pts.FollowSMS,
           pts.UpdDT,
           pts.UpdBy,
           mu.wUsrId                                                                                                                            AS UsrId,
           mu.wCName                                                                                                                            AS UpdByCName
    FROM dbo.PitTran                  AS pt WITH (NOLOCK)
    LEFT JOIN cteRollingInfo          AS ert
        ON ert.PitTranRID = pt.RowID
    INNER JOIN dbo.PitTranSMS         AS pts WITH (NOLOCK)
        ON pts.PitTranRID = pt.RowID
    LEFT JOIN RollsMary.dbo.mUsr      AS mu
        ON mu.RowID = pts.UpdBy
    LEFT JOIN dbo.PitTranCust         AS ptc WITH (NOLOCK)
        ON (
               ptc.CustType IN ( 'CUST', 'WALKIN' )
               AND ptc.PitTranRID = pt.RowID
               AND pt.AgentType <> 'GAMBLERS'
           )
           OR
           (
               ptc.PitTranRID = pt.RowID
               AND pt.AgentType = 'GAMBLERS'
               AND ptc.IsCust = 'Y'
           )
           OR
           (
               ptc.CustType IN ( 'TELBCUST' )
               AND ptc.PitTranRID = pt.RowID
               AND pt.AgentType = 'AGENT'
           )
    LEFT JOIN dbo.Customer            AS c WITH (NOLOCK)
        ON c.RowID = ptc.ReferRID
    LEFT JOIN RollsMary.dbo.mAgent    AS ma
        ON ma.RowID = ptc.ReferRID
    LEFT JOIN RollsMary.dbo.mCustomer AS mc WITH (NOLOCK)
        ON mc.RowID = ptc.ReferRID
    WHERE pt.RowID = @pRowID
          AND pts.UUID = @pUUID
          AND pts.CheckOutSMS = 'N'
          AND pt.RecStatus <> 'D';


END;




GO
