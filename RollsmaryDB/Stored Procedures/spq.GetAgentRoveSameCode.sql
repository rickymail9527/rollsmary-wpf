SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentRoveSameCode]
	@pAgentCodeOld nvarchar(20)
AS
BEGIN
	SELECT 
	   [RowID]
      ,[wCompNo]
      ,[wCageCodeIn]
      ,[wAgentCodeIn]
      ,[wAgentCode]
      ,[wAgentCode_Old]
      ,[wAgentCode_Display]
      ,[wType]
      ,[wCFirstName]
      ,[wCLastName]
      ,[wEFirstName]
      ,[wELastName]
      ,[wSex]
      ,[wBirthDate]
      ,[wBirthPlace]
      ,[wIDType]
      ,[wIDTypeRemark]
      ,[wIDNo]
      ,[wIDExpiryDate]
      ,[wAddress]
      ,[wTel]
      ,[wOccupation]
      ,[wOccupationRemark]
      ,[wProfessional]
      ,[wNationality]
      ,[wCreateDate]
      ,[wStatus]
      ,[wUpdBy]
      ,[wUpdDt]
      ,[wIDIssuedCountry]
	FROM [dbo].[mAgentRove]
	WHERE wAgentCode_Old = @pAgentCodeOld;
END


GO
