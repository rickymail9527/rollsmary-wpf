SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [dbo].[vwAgentRove]
AS
SELECT        a.RowID, a.wCompNo, co.wCName AS wCompCName, co.wEName AS wCompEName, a.wType, a.wAgentCodeIn, a.wAgentCode_Old, a.wAgentCode,
						wAgentCode_Display = wAgentCode_Display,
						a.wCFirstName, a.wCLastName, wCName = a.wCLastName + a.wCFirstName,
						a.wEFirstName, a.wELastName, wEName = a.wEFirstName + ' ' + a.wELastName,
						a.wCageCodeIn, ca.wCName AS wCageCName, ca.wEName AS wCageEName,
                        a.wSex, a.wBirthDate, a.wBirthPlace,
						wBirthPlaceCName = CASE WHEN ISNULL(bp.wCName, '') = '' THEN a.wBirthPlace ELSE bp.wCName END,  
						a.wIDType, a.wIDTypeRemark, a.wIDNo, a.wIDIssuedCountry, a.wIDExpiryDate, a.wAddress, a.wTel, 
						a.wOccupation, a.wOccupationRemark, a.wProfessional, a.wNationality, 
						 wNationalityCName = CASE WHEN ISNULL(nat.wCName, '') = '' THEN a.wNationality ELSE nat.wCName END,
						 a.wCreateDate, a.wStatus, 
                        a.wUpdBy, u.wCName AS wUpdByCName, a.wUpdDt
FROM            dbo.mAgentRove AS a LEFT OUTER JOIN
                         dbo.mCage AS ca WITH (NOLOCK) ON a.wCageCodeIn = ca.wCageCodeIn LEFT OUTER JOIN
                         dbo.mCompany AS co WITH (NOLOCK) ON a.wCompNo = co.wCompNo LEFT OUTER JOIN
                         dbo.mUsr AS u WITH (NOLOCK) ON a.wUpdBy = u.RowID LEFT OUTER JOIN
						 dbo.mCountry AS bp WITH (NOLOCK) ON a.wBirthPlace = bp.wCountryCode LEFT OUTER JOIN
						 dbo.mCountry AS nat WITH (NOLOCK) ON a.wNationality = nat.wCountryCode






GO
