SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwUserEnquiryLog]
AS
SELECT     ERL.RowID, ERL.wRecordType, ERL.wComputerName, ERL.wAgentCodeIn, ERL.wPageName, ERL.wAction, ERL.wImgType, ERL.wDateTime, MA.wAgentCode, MA.wAgentCode_Display,
                      MA.wCName AS wAgentName, MU.wCName AS wUsrName, MC.wCName AS wCompName,MU.wDept,MU.wUsrId,ML.wTitle as wDeptName,MU.wLineGrp,ERL.wMacAddress,
					  ERL.wActionDesc
FROM         dbo.eUserEnquiryLog AS ERL LEFT OUTER JOIN
                      dbo.mAgent AS MA ON ERL.wAgentCodeIn = MA.wAgentCodeIn LEFT OUTER JOIN
                      dbo.mUsr AS MU ON ERL.wUserRID = MU.RowID LEFT OUTER JOIN
                      dbo.mCompany AS MC ON ERL.wCompNo = MC.wCompNo
					  LEFT JOIN mLookUp as ML on MU.wDept=ML.wCode and ML.wUserLineGrp=MU.wLineGrp





GO
