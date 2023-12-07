SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSPitTranCheckOutByRollTran]
(
    /*SMS TABLEROLL
		EXEC spq.GetSMSPitTranCheckOutByRollTran '80000000010050'
		*/
    @pRollTranNo VARCHAR(14),
    @pSection    INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    WITH ctePitTranRoll AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY ptr.PitTranRID ORDER BY ptr.UUID DESC) AS RN,
               ptr.PitTranRID,
               ptr.WinLoss
        FROM dbo.PitTranRoll AS ptr WITH (NOLOCK)
        WHERE ptr.IsShiftSum = 'N'
    )
    SELECT pt.RowID                                                                                                                        AS RowID,
           IIF(pt.AgentType = 'GAMBLERS', ma.wCName, IIF(ptc.CustType = 'TELBCUST', mc.wTelbCustomerID, ISNULL(c.CustName, ptc.CustName))) AS CustName,
           CAST('' AS NVARCHAR(200))                                                                                                       AS CapitalRemark,
           CAST('' AS NVARCHAR(200))                                                                                                       AS LeaveRemark,
           pt.CurrCode,
           ISNULL(ptr.WinLoss, 0)                                                                                                          AS CustWinLoss,
           pt.OperateType,
           pt.SMSRemark,
           CAST('Y' AS CHAR(1))                                                                                                            AS ShowSMSRemark,
           IIF(ISNULL(ptc.CustType, '') = 'TELBCUST' AND pt.PlayType NOT LIKE '%TEL%', 'TEL', pt.PlayType)                                 AS PlayType,
           pts.UUID,
           pt.AgentType                                                                                                                    AS CustAgentType,
           pt.PitAuthType                                                                                                                  AS PitAuthType,
		   pt.IsAnonymous,
		   pt.AnonymousName,
		   ert.wIsHiddenPlay AS IsHiddenPlay
    FROM dbo.PitTran                  AS pt WITH (NOLOCK)
    LEFT JOIN dbo.PitTranSMS          AS pts
        ON pts.PitTranRID = pt.RowID
           AND pts.RecStatus = 'A'
    LEFT JOIN ctePitTranRoll          AS ptr
        ON ptr.PitTranRID = pt.RowID
           AND ptr.RN = 1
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
	LEFT JOIN RollsMary.dbo.eRollTran ert
		ON pt.RollTranNo = ert.wTranNo
    WHERE pt.RollTranNo = @pRollTranNo
          AND pt.RecStatus <> 'D'
          AND
          (
              @pSection IS NULL
              OR pt.RollTranSection = @pSection
          );


END;




GO
