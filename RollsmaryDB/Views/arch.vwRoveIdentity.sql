SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwRoveIdentity]
AS
SELECT
	  ri.RowID,
      ri.wAgentCodeIn,
      ri.wCustomerRid,
      ri.wCurDateTime,
      ri.wUpdBy,
      ri.wUpdDt,
      ri.wStatus,
      ri.wType,
      ri.wMembershipNo,
      ri.wCName,
      ri.wEName,
      ri.wELastName,
      ri.wEFirstName,
      ri.wGender,
      ri.wIDType,
      ri.wOtherIDType,
      ri.wIDIssuePlace,
      ri.wIDExpiryDate,
      ri.wIDNo,
      ri.wNationality,
      ri.wOccupation,
      ri.wProfessionType,
      ri.wOtherProfessionType,
      ri.wCountry,
      ri.wProvince,
      ri.wCity,
      ri.wStreet,
      ri.wDoorNo,
      ri.wBuilding,
      ri.wFloor,
      ri.wFlat,
      ri.wBirthDate,
      ri.wBirthPlace,
      ri.wDocRowIdID,
      ri.wDocRowIdPassport,
      ri.wIsBlacklist,
      ri.wDate
FROM [RollsMary].[dbo].[eRoveIdentity] AS ri
WHERE 1 = 0;









GO
