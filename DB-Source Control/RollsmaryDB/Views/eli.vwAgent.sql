SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE View [eli].[vwAgent]
AS
SELECT        RowID, wCompNo, wCageCodeIn, wGroupNo, wAgentNo, wAgentCode, wAgentCode_Src, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, 
                         wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality, wEmail, wRemark, wGroupRemark, wAgentCode_Old, wShareGrp, 
                         wAgentCode_Display
FROM            dbo.mAgent


GO
