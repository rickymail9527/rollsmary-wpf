SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPokerAgentRollLst]
(
    @pCompNo AS     INT,
    @pCageCodeIn AS VARCHAR(14) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteOutstandingResponse AS
    (
        SELECT DISTINCT
               pc.PokerAgentRollRID
        FROM dbo.PokerCentre                     AS pc
        INNER JOIN RollsMary.dbo.eTransferCentre AS etc
            ON etc.wGuid = pc.UUID
        WHERE pc.PokerCentreRID = 0
              AND pc.RecType IN ( 'ECHIP_B', 'EIOU' )
              AND ISNULL(etc.wRollBackGuid, '') = ''
    ),
         cteRelatedIOU AS
    (
        SELECT DISTINCT
               pc.PokerAgentRollRID,
               ISNULL(STUFF(
                      (
                          SELECT DISTINCT
                                 ',' + iou.TranRefNo
                          FROM dbo.PokerCentre AS iou
                          WHERE iou.PokerAgentRollRID = pc.PokerAgentRollRID
                                AND iou.RecType = 'EIOU'
                          FOR XML PATH('')
                      ),
                      1,
                      1,
                      ''
                           ),
                      ''
                     ) AS IOURefNoLst
        FROM dbo.PokerCentre AS pc
        GROUP BY pc.PokerAgentRollRID
    ), cteAgentCreditFilter AS (
		SELECT ect.wAgentCodeIn,MAX(ect.wPokerPropsUnlimit) AS wPokerPropsUnlimit
		FROM RollsMary.dbo.eCreditTran AS ect
		WHERE ect.wStatus = 'O'
		GROUP BY ect.wAgentCodeIn
	)
    SELECT DISTINCT
           par.RowID                                           AS PokerAgentRollRID,
           ma.wAgentCodeIn                                     AS AgentCodeIn,
		   par.CardCode,
           ma.wAgentCode_Display                               AS AgentCode_Display,
           ma.wAgentCode                                       AS AgentCode,
           ma.wCName                                           AS AgentCName,
           par.StartDT,
           par.CurrCode,
           par.ChipCode,
           IIF(ISNULL(pc.RowID, 0) = 0, 'N', 'Y')              AS HasFundOut,
           IIF(ISNULL(osr.PokerAgentRollRID, 0) = 0, 'N', 'Y') AS HasOSResponse,
           par.CageCodeIn,
           par.CompNo,
           par.RollingCentreBatchGuid,
           par.RollingCentreRefNo,
           ISNULL(erc.wPlayType, '')                           AS PlayType,
           par.RecStatus,
           ISNULL(iou.IOURefNoLst, '')                         AS IOURefNoLst,
		   ISNULL(ect.wPokerPropsUnlimit,'N')                  AS PokerPropsUnlimit
    FROM dbo.PokerAgentRoll                AS par
    INNER JOIN RollsMary.dbo.mAgent        AS ma
        ON ma.wAgentCodeIn = par.AgentCodeIn
    LEFT JOIN dbo.PokerCentre              AS pc
        ON pc.PokerAgentRollRID = par.RowID
           AND pc.RecType = 'FUND_OUT'
           AND pc.RecStatus = 'A'
    LEFT JOIN cteOutstandingResponse       AS osr
        ON osr.PokerAgentRollRID = par.RowID
    LEFT JOIN RollsMary.dbo.eRollingCentre AS erc
        ON erc.wBatchGuid = par.RollingCentreBatchGuid
    LEFT JOIN RollsMary.dbo.eCompShift     AS ecs
        ON ecs.wCompNo = par.CompNo
           AND ecs.wCageCodeIn = par.CageCodeIn
           AND ecs.wComplete = 0
    LEFT JOIN cteRelatedIOU                AS iou
        ON iou.PokerAgentRollRID = par.RowID
	LEFT JOIN cteAgentCreditFilter ect 
	    ON ect.wAgentCodeIn = par.AgentCodeIn
    WHERE par.RecStatus = 'A'
          AND
          (
              par.CompNo = @pCompNo
              OR ISNULL(@pCompNo, 0) = 0
          )
          AND
          (
              par.CageCodeIn = @pCageCodeIn
              OR ISNULL(@pCageCodeIn, '') = ''
          )
    ORDER BY par.StartDT;
END;











GO
