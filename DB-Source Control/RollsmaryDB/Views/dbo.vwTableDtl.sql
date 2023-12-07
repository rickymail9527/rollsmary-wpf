SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwTableDtl]
AS
(SELECT        'BOOK' AS wType, t .wRoomCName, t .wTableCName, tt.RowID, tt.wCompNo, tt.wCustName, tt.wBookDateTime, tt.wTableCodeIn, tt.wStatus, tt.wRemark, tt.wCurrCode, 
                         tt.wFxRate, a.wAgentCodeIn, a.wAgentCode, a.wCName AS wAgentCName, a.wAgentCode_Display, tt.wCurDateTime, tt.wUpdBy, tt.wUpdDt, a.wLineGrp, a.wViewGrp
FROM            eTableTran tt LEFT JOIN
                         mTable t ON tt.wTableCodeIn = t .wTableCodeIn LEFT JOIN
                         mAgent a ON tt.wAgentCodeIn = a.wAgentCodeIn
WHERE        tt.wStatus = 'O')
UNION
(SELECT        'WINLOSS' AS wType, t .wRoomCName, t .wTableCName, cwt.RowID, rt.wCompNo, ISNULL(mc.wCustCName, '') AS wCustName, cwt.wStartTime, cwt.wTableCodeIn, '', 
                          '', cwt.wCurrCode, cwt.wFxRate, a.wAgentCodeIn, a.wAgentCode, a.wCName AS wAgentCName, a.wAgentCode_Display, NULL, cwt.wUpdBy, cwt.wUpdDt, a.wLineGrp, a.wViewGrp
 FROM            eCustWinLossTran cwt LEFT JOIN
                          mTable t ON cwt.wTableCodeIn = t .wTableCodeIn LEFT JOIN
                          eRollTran rt ON cwt.wRollTranNo = rt.wTranNo LEFT JOIN
                          mAgent a ON rt.wAgentCodeIn = a.wAgentCodeIn LEFT JOIN
                          mCustomer mc ON cwt.wCustomerRid = mc.RowID
 WHERE        cwt.wTableCodeIn IS NOT NULL AND cwt.wStatus = 'O' AND ISNULL(rt.wShowType,'') IN ('','BX','E'))





GO
