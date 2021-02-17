SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [vipRpt].[vwMLookup]
AS
    SELECT        wType ,
                  wCode ,
                  wLangCd ,
                  wTitle 
	FROM          dbo.mLookUp

GO
