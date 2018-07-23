SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwCreditControl]
AS
SELECT     eCC.RowID, eCC.wCompNo, eCC.wCageCodeIn, eCC.wCurDateTime, eCC.wAgentCodeIn, eCC.wLocation, eCC.wTaskName, eCC.wTaskDesc, eCC.wUserLineGrp, 
                      ecc.wPaymentMethod,eCC.wRemark, eCC.wResponse,ecc.wIOUHistory, eCC.wStatus, eCC.wCrtBy, eCC.wUpdBy, eCC.wUpdDt, c.wCName AS wForCompCName, a.wAgentCode, a.wCName AS wAgentCName, 
                      uc.wCName AS wCrtByCName, uu.wCName AS wUpdByCName, uc.wUsrId, MLP.wCName AS wTitle, a.wLineGrp, a.wAgentCode_Display,  eCC.wType
FROM         dbo.eCreditControl AS eCC LEFT OUTER JOIN
                      dbo.mCompany AS c ON eCC.wCompNo = c.wCompNo LEFT OUTER JOIN
                      dbo.mAgent AS a ON eCC.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                      dbo.mUsr AS uc ON eCC.wCrtBy = uc.RowID LEFT OUTER JOIN
                      dbo.mUsr AS uu ON eCC.wUpdBy = uu.RowID LEFT OUTER JOIN
                      dbo.mDepartment AS MLP ON eCC.wLocation = MLP.wCode AND eCC.wUserLineGrp = MLP.wUserLineGrp





GO
