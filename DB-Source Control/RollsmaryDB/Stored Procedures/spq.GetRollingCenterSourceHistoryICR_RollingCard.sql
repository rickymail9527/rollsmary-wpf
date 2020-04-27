SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCenterSourceHistoryICR_RollingCard]
    /*
		版面:一條龍管理 --> 一條龍管理修改 --> PopupRollingCenterICRViewModel
	*/
    @pBatchGuid AS VARCHAR(30),
    @pRefNo AS VARCHAR(30),
    @pSourceType AS VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH cteChipI
    AS (SELECT rc.wAgentCodeIn,
               rcd_i.wBatchGuid,
               rcd_i.wRefRid,
               rcd_i.wRefNo,
               rcd_i.wGuid,
               rcd_i.wAmount,
               rcd_i.wCurrCode,
               rcd_i.wStatus,
               rcd_i.wType,
               rcd.wRefNo AS wTranNo,
               rcd.wType AS wICRType
        FROM dbo.eRollingCentre rc
            INNER JOIN dbo.eRollingCentreDtl rcd_i
                ON rc.wBatchGuid = rcd_i.wBatchGuid
            INNER JOIN dbo.eRollingCentreDtl rcd
                ON rcd.wGuid = rcd_i.wGuid
        WHERE rc.wBatchGuid = @pBatchGuid
              AND rcd_i.wType = 'ECHIP_I'
              AND rcd.wType IN ( 'R_CHIPI', 'R_SUSPEND' )),
          cteICR
    AS (SELECT ch.wBatchGuid,
               ch.wAgentCodeIn,
               ch.wTranNo,
               ch.wRefRid AS wICRRefRid,
               ch.wRefNo AS wICRRefNo,
               ch.wType AS wICRType,
               ch.wCurrCode,
               ch.wAmount AS wICRAmount,
               ch.wGuid AS wICRGuid,
               ch.wCurrCode AS wICRCurrCode,
               ch.wStatus AS wICRStatus
        FROM cteChipI ch
        WHERE (
                  @pSourceType = 'ROLLING'
                  AND ch.wTranNo = @pRefNo
                  AND ch.wICRType = 'R_SUSPEND'
                  AND ch.wStatus = 'O'
              )
              OR @pRefNo = ''
                 AND @pSourceType = ''),
          cteRoll
    AS (SELECT wTranNo,
               wCardCode
        FROM dbo.eRollTran
        UNION ALL
        SELECT wTranNo,
               wCardCode
        FROM arch.vwRollTran)




    SELECT icr.wBatchGuid,
           icr.wTranNo,
           icr.wICRRefRid,
           icr.wICRRefNo,
           icr.wICRType,
           icr.wICRAmount,
           icr.wICRGuid,
           icr.wICRCurrCode,
           icr.wICRStatus,
           icr.wCurrCode,
		   r.wCardCode,
		   a.wAgentCodeIn,
           a.wAgentCode,
           a.wAgentCode_Display,
           a.wCName AS wAgentCName
    FROM cteICR icr
        INNER JOIN mAgent a
            ON a.wAgentCodeIn = icr.wAgentCodeIn
		INNER JOIN cteRoll r
		ON icr.wTranNo = r.wTranNo;



END;














GO
