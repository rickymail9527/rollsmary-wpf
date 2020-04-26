SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [arch].[vwUsrSMSTel]
AS
SELECT   RowID, wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn, 
                wSeq, wCountryCode
FROM      dbo.eUsrSMSTel AS ust
WHERE   (1 = 0)
GO
