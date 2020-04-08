SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [testmdRpt].[vwAgent] AS 

  SELECT wAgentCodeIn, wAgentCode_Display, wCName,wAgentCode, wAgentCode_Old FROM dbo.mAgent


GO
