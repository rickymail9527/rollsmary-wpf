SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




/*ON ces.wCompNo = c.wCompNo*/
CREATE VIEW [dbo].[vwLicense]
AS
SELECT l.RowID
      ,l.wCompNo
      ,l.wLineGrp
      ,l.wIP
      ,l.wMacAddr
      ,l.wExpiryDt
      ,l.wStatus
      ,l.wUpdBy
      ,l.wUpdDt
      ,l.wMachineName
      ,l.wMachineCode
	  , c.wCName AS wCompName
  FROM [dbo].[mLicense] AS l
	LEFT OUTER JOIN
                         mCompany AS c ON l.wCompNo = c.wCompNo





GO
