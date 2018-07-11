SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [dbo].[vwIOUPenaltySet] 
AS

SELECT 
	s.RowID, s.wCompNo,mc.wLocationGrp AS wCompLocationGrp,mc.wLocation AS wCompLocation, s.wCageCodeIn, s.wCurDateTime, s.wAgentCodeIn_Group, s.wAgentCodeIn_Share, 
	(CASE WHEN s.wAgentCodeIn_Share is null or s.wAgentCodeIn_Share='' THEN null ELSE s.wCreditDay_Share END) as wCreditDay_Share, 
	(CASE WHEN s.wAgentCodeIn_Share is null or s.wAgentCodeIn_Share='' THEN null ELSE s.wPenaltyRate_Share END) as wPenaltyRate_Share, 
	s.wAgentCodeIn, s.wCreditDay, s.wPenaltyRate, s.wType, s.wStatus, s.wRemark, s.wUpdBy, s.wUpdDt,
    a1.wAgentCode as wShareGroup, a2.wAgentCode AS wShare, a2.wCName AS wShareCName, a2.wAgentCode AS wShareEName,
    a3.wAgentCode AS wAgentCode, a3.wCName AS wAgentCName, a3.wAgentCode AS wAgentEName, a3.wAgentCode_Display AS wAgentCode_Display,
    u.wCName AS wUserCName, a1.wLineGrp
FROM
	eIOUPenaltySet s
Left JOIN
	mAgent a1 ON a1.wAgentCodeIn = s.wAgentCodeIn_Group
Left JOIN
	mAgent a2 ON a2.wAgentCodeIn = s.wAgentCodeIn_Share
Left JOIN
	mAgent a3 ON a3.wAgentCodeIn = s.wAgentCodeIn
LEFT JOIN
	mUsr u ON u.RowID=s.wUpdBy 
LEFT JOIN dbo.mCompany mc ON s.wCompNo = mc.wCompNo











GO
