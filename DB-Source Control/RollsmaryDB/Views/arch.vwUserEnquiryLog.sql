SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwUserEnquiryLog]
AS
SELECT
	  uel.RowID,
      uel.wRecordType,
      uel.wComputerName,
      uel.wAgentCodeIn,
      uel.wPage,
      uel.wPageName,
      uel.wAction,
      uel.wImgType,
      uel.wCompNo,
      uel.wUserRID,
      uel.wDateTime,
      uel.wMacAddress,
      uel.wActionDesc
FROM [RollsMary].[dbo].[eUserEnquiryLog] AS uel
WHERE 1 = 0;









GO
