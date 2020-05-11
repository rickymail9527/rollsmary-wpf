SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSPokerInOut]
(
    @pPokerAgentRollRID AS BIGINT = 0,
    @pPokerCentreRID AS    BIGINT = 0 -- 如果 <> 0, 一定 = CHECKIN/ADDCAPITAL
)
AS
--DECLARE @pRowID AS BIGINT = 10000000036133;
BEGIN
    SET NOCOUNT ON;

    /*
		RecStage:
				CHECKIN - 出碼
				ADDCAPITAL - 加彩
				CHECKOUT - 離檯
	*/

    DECLARE @sGameName NVARCHAR(30) = N'撲克VIP';

    WITH cteRecStage AS
    (
        SELECT ptc.PokerAgentRollRID,
               COUNT(1) AS Cnt
        FROM dbo.PokerCentre AS ptc
        WHERE ptc.RecType = 'FUND_IN'
              AND ptc.RecStatus = 'T'
              AND ptc.ChipAmt > 0
        GROUP BY ptc.PokerAgentRollRID
    ),
         ctePokerAgentRoll AS
    (
        SELECT par.RowID,
               par.AgentCodeIn,
               par.AuthAgentCodeIn,
               par.CompNo,
               par.CageCodeIn,
               par.CurrCode,
               par.ChipCode,
               par.FxRate,
               par.CapitalAmt,
               par.ChipAmt,
               par.TableChipAmt,
               par.WinLossAmt,
               par.StartDT,
               par.EndDT,
               par.SysRemark,
               par.SMSRemark,
               par.RecStatus,
               par.RecStage,
               par.UpdBy,
               par.UpdDT,
               par.CompCommRate,
               par.AgentCommRate,
               par.IsOwner,
               par.CrtBy,
               par.CrtTimestamp,
               par.RollingCentreBatchGuid,
               par.RollingCentreRefNo
        FROM dbo.PokerCentre          AS ptc
        INNER JOIN dbo.PokerAgentRoll AS par
            ON par.RowID = ptc.PokerAgentRollRID
        WHERE ptc.RowID = @pPokerCentreRID
        UNION
        SELECT par.RowID,
               par.AgentCodeIn,
               par.AuthAgentCodeIn,
               par.CompNo,
               par.CageCodeIn,
               par.CurrCode,
               par.ChipCode,
               par.FxRate,
               par.CapitalAmt,
               par.ChipAmt,
               par.TableChipAmt,
               par.WinLossAmt,
               par.StartDT,
               par.EndDT,
               par.SysRemark,
               par.SMSRemark,
               par.RecStatus,
               par.RecStage,
               par.UpdBy,
               par.UpdDT,
               par.CompCommRate,
               par.AgentCommRate,
               par.IsOwner,
               par.CrtBy,
               par.CrtTimestamp,
               par.RollingCentreBatchGuid,
               par.RollingCentreRefNo
        FROM dbo.PokerAgentRoll AS par
        WHERE par.RowID = @pPokerAgentRollRID
    ),
         cteAgentLine AS
    (
        SELECT TOP 1
               ISNULL(a.wAgentCode_Old, '') AS AgentLine
        FROM ctePokerAgentRoll               AS rt
        INNER JOIN RollsMary.dbo.mAgentLevel AS al
            ON rt.AgentCodeIn = al.wAgentCodeIn
               AND al.wAgentCodeIn = al.wLvlAgentCodeIn
               AND al.wExpireYearMth = ''
        INNER JOIN RollsMary.dbo.mAgentLevel AS alGrp
            ON al.wShareLevel = alGrp.wShareLevel
               AND alGrp.wAgentCodeIn = al.wAgentCodeIn
               AND alGrp.wIsShareGrp = 'Y'
        INNER JOIN RollsMary.dbo.mAgent      AS a
            ON alGrp.wLvlAgentCodeIn = a.wAgentCodeIn
               AND a.wGroupNo != ''
        WHERE al.wExpireYearMth = ''
              AND alGrp.wExpireYearMth = ''
        ORDER BY alGrp.wAgentLevel DESC
    )
    SELECT ISNULL(ptc.RowID, 0)                                                    AS PokerCentreRID,
           pta.RowID                                                               AS PokerAgentRollRID,
           pta.CompNo,
           pta.CageCodeIn,
           mclg.wLineGrpCompCName                                                  AS CageCName,
           cal.AgentLine,
           pta.AgentCodeIn,
           ma.wAgentCode_Display                                                   AS AgentCode_Display,
           ma.wCName                                                               AS AgentCName,
           ma.wNickName                                                            AS AgentNickName,
           ISNULL(pa.PokerNickName, '')                                            AS PokerNickName,
           ISNULL(ptc.Amount, 0)                                                   AS FundAmt,       -- 出碼/加彩金額
           ISNULL(ptc.ChipAmt, 0)                                                  AS ActualFundAmt, -- 實出金額
           pta.CapitalAmt,                                                                           -- 出碼本金
           pta.ChipAmt,                                                                              -- 本金 
           pta.TableChipAmt,                                                                         -- 離枱
           IIF(pta.WinLossAmt = 0, pta.TableChipAmt - pta.ChipAmt, pta.WinLossAmt) AS WinLossAmt,
           CASE
               WHEN pta.RecStatus = 'T'
                    AND ISNULL(@pPokerCentreRID, 0) = 0 THEN 'CHECKOUT'
               ELSE IIF(crs.Cnt > 1, 'ADDCAPITAL', 'CHECKIN')
           END                                                                     AS RecStage,
           pta.StartDT,
           pta.EndDT,
           ISNULL(ptc.UpdBy, pta.UpdBy)                                            AS UpdBy,
           mu.wCName                                                               AS UpdByCName,
           mu.wUsrId                                                               AS UsrId,
           ISNULL(ptc.UpdDT, pta.UpdDT)                                            AS UpdDT,
           @sGameName                                                              AS GameName
    FROM ctePokerAgentRoll          AS pta
    LEFT JOIN dbo.PokerCentre       AS ptc
        ON pta.RowID = ptc.PokerAgentRollRID
           AND ptc.RecType IN ( 'FUND_IN', 'FUND_OUT' )
           AND ptc.RecStatus = 'T'
           AND ptc.RowID = @pPokerCentreRID
    INNER JOIN RollsMary.dbo.mAgent AS ma
        ON ma.wAgentCodeIn = pta.AgentCodeIn
    LEFT JOIN dbo.PokerAgent        AS pa
        ON pa.AgentCodeIn = ma.wAgentCodeIn
    INNER JOIN cteAgentLine         AS cal
        ON 1 = 1
    LEFT JOIN RollsMary.dbo.mUsr    AS mu
        ON mu.RowID = ISNULL(ptc.UpdBy, pta.UpdBy)
    LEFT JOIN cteRecStage           AS crs
        ON crs.PokerAgentRollRID = ptc.PokerAgentRollRID
    LEFT JOIN RollsMary.dbo.mCage   AS mc
        ON mc.wCageCodeIn = pta.CageCodeIn
	LEFT JOIN RollsMary.dbo.mCompanyLineGrp AS mclg ON mclg.wCompNo = pta.CompNo AND mclg.wExpireYearMth = '' AND mclg.wLineGrp = ''
END;



GO
