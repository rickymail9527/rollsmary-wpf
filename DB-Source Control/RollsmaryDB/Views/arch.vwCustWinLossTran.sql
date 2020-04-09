SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [arch].[vwCustWinLossTran]
AS
SELECT   RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCustName, wCapitalRemark, wLeaveRemark, wCustRemark, 
                wLikeRemark, wStartTime, wEndTime, wWinLoss, wTableCodeIn, wRealStartTime, wRealEndTime, wStatus, wRemark, 
                wUpdBy, wUpdDt, wCapitalAmt, wCustomerRid, wRollingAmt, wBatchNo, wCurrCode, wFxRate, wOperateType, 
                wPlayType, wRouteUsrID, wRouteSessionID, wAgentType, wRelateCustWLTranRID, wIsShareGame, wIsGambleTableUp, 
                wGambleTableUpAmt, wPotentialSMS, wSeatType, wOccupiedTable, wGunterLogin, wGunterPassword, wSMSRemark, 
                wShowSMSRemark, wMDAgentType, wOpenSMSStatus, wAdmissionID
FROM      dbo.eCustWinLossTran AS ecwlt
WHERE   (1 = 0)
GO
