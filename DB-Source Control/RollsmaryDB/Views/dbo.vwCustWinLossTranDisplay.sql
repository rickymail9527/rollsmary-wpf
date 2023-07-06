SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwCustWinLossTranDisplay]
AS
WITH cteAgentBal
AS (
   SELECT mab.wAgentCodeIn,
          mab.wCurrCode,
          SUM(mab.wStoreCashChip) AS wStoreCashChip,
          SUM(mab.wMthInterestAmt) AS wMthInterestAmt
   FROM dbo.mAgentBal AS mab
       INNER JOIN dbo.mCompany AS mc
           ON mab.wCompNo = mc.wCompNo
   GROUP BY mab.wAgentCodeIn,
            mab.wCurrCode)
SELECT cwt.RowID,
       c.wLocation AS wCompLocation,
       c.wLocationGrp AS wCompLocationGrp,
       cwt.wCompNo,
       cwt.wCageCodeIn,
       cwt.wRollTranNo,
       cwt.wDate,
       ISNULL(mc.wCustCName, N'') AS wCustName,
       cwt.wCapitalAmt,
       cwt.wCapitalRemark,
       cwt.wLeaveRemark,
       cwt.wCustRemark,
       cwt.wLikeRemark,
       cwt.wStartTime,
       cwt.wEndTime,
       cwt.wWinLoss,
       cwt.wWinLoss * ISNULL(cwt.wFxRate, 1) AS wWinLossHKD,
       cwt.wTableCodeIn,
       cwt.wRealStartTime,
       cwt.wCurrCode,
       cwt.wFxRate,
       cwt.wOperateType,
       cwt.wPlayType,
       cwt.wRealEndTime,
       cwt.wStatus,
       cwt.wRemark,
       cwt.wUpdBy,
       cwt.wUpdDt,
       a.wAgentCodeIn,
       a.wAgentCode,
       a.wAgentCode_Old,
       rt.wCardCode,
       a.wLineGrp,
       a.wViewGrp,
       a.wCName AS wAgentCName,
       a.wEName AS wAgentEName,
       a.wCreateDate,
       a.wAccountType,
       a.wSort1,
       a.wSort2,
       a.wSort3,
       ISNULL(ab.wMthInterestAmt, 0) AS wMthInterestAmt,
       ISNULL(ct.wCapitalAmt, 0) AS wShareAmt,
       ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip,
       cwt.wCustomerRid,
       rt.wAgentStaffName,
       u.wCName AS wUpdByCName,
       c.wCName AS wCompCName,
       cwt.wRollingAmt,
       cwt.wBatchNo,
       a.wAgentCode_Display,
       d.wTableCName AS wTableName,
       d.wRoomCName,
       mc.wEliteCodeIn,
       rt.wIsOperateTran,
       otd.RowID AS wOperateTranDtlRID,
       otd.wStatusOperate AS wOpStatusOperate,
       otd.wStatusPlace AS wOpStatusPlace,
       otd.wAmount AS wOpAmount,
       otd.wRolling AS wOpRolling,
       otd.wWinLoss AS wOpWinLoss,
       cwt.wRouteUsrID,
       CASE
           WHEN ISNULL(rt.wTelbSessionID, -1) != -1 THEN
               CAST(rt.wTelbSessionID AS VARCHAR(35))
           ELSE
               cwt.wRouteSessionID
       END AS wRouteSessionID,
       rt.wRefNoBPlay,
       bpd.wSeqNo AS wBPlaySeqNo,
       bpa.wRatio AS wBPlayRatio,
       bp.wCapLimitAmt AS wBPlayCapLimitAmt,
       cwt.wAgentType,
       rt.wChipCode,
       cwt.wIsShareGame,
       cwt.wIsGambleTableUp,
       cwt.wGambleTableUpAmt,
       cwt.wPotentialSMS,
       cwt.wSMSRemark,
       cwt.wShowSMSRemark,
       mcg.wCName AS wCageCName
FROM dbo.eCustWinLossTran AS cwt
    LEFT OUTER JOIN dbo.eRollTran AS rt
        ON cwt.wRollTranNo = rt.wTranNo
    LEFT OUTER JOIN dbo.mAgent AS a
        ON rt.wAgentCodeIn = a.wAgentCodeIn
    LEFT OUTER JOIN
    (
        SELECT wAgentCodeIn,
               SUM(   CASE
                          WHEN wCurrCode = 'HKD' THEN
                              wCapitalAmt
                          ELSE
                              0
                      END
                  ) + SUM(   CASE
                                 WHEN wCurrCode <> 'HKD' THEN
                                     wForeignCapitalAmt * wFxRate
                                 ELSE
                                     0
                             END
                         ) AS wCapitalAmt
        FROM dbo.eCreditTran WITH (NOLOCK)
        WHERE (wStatus = 'O')
        GROUP BY wAgentCodeIn
    ) AS ct
        ON rt.wAgentCodeIn = ct.wAgentCodeIn
    LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
        ON u.RowID = cwt.wUpdBy
    LEFT OUTER JOIN dbo.mCompany AS c WITH (NOLOCK)
        ON c.wCompNo = cwt.wCompNo
    LEFT OUTER JOIN dbo.mCustomer AS mc
        ON cwt.wCustomerRid = mc.RowID
    LEFT OUTER JOIN dbo.mTable AS d WITH (NOLOCK)
        ON d.wTableCodeIn = cwt.wTableCodeIn
    LEFT OUTER JOIN cteAgentBal AS ab
        ON rt.wAgentCodeIn = ab.wAgentCodeIn
           AND rt.wCurrCode = ab.wCurrCode
    LEFT OUTER JOIN dbo.eOperateTranDtl AS otd
        ON otd.wRollTranNo = rt.wTranNo
    LEFT OUTER JOIN dbo.eRollTranDtlBPlay AS rbp
        ON rbp.wTranNo = rt.wTranNo
    LEFT OUTER JOIN dbo.eBPlayTranDtl AS bpd
        ON bpd.RowID = rbp.wBPlayTranDtlRID
    LEFT OUTER JOIN dbo.eBPlayTran AS bp
        ON bp.wRefNo = rt.wRefNoBPlay
    LEFT OUTER JOIN dbo.eBPlayTranAgent AS bpa
        ON bpa.wBPlayTranRID = bp.RowID
           AND bpa.wAgentCodeIn = bp.wAgentCodeIn
    LEFT OUTER JOIN dbo.mCage AS mcg WITH (NOLOCK)
        ON mcg.wCageCodeIn = cwt.wCageCodeIn;
GO
