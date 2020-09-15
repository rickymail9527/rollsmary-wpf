SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetAgentDividendDtl]
    (
		@pYearMth VARCHAR(6)
    )
AS 

    BEGIN	  
	
	SELECT ad.RowID AS AgentDividendRID,
           AgentCodeIn,
		   ma.wAgentCode_Display  AS AgentCode_Display,
		   ma.wAgentCode_Old AS AgentCode_Old,
		   ma.wAgentCode AS AgentCode,
		   ma.wCName AS AgentCName,
           YearMth,
           CurrCode,
           Amount,
           RecStatus,
           UpdBy,
		   ISNULL(mu.wCName,'') AS UpdByName, 
           UpdDT,
           CrtBy,
		   ISNULL(crtby.wCName,'') AS CrtByName, 
           CrtTimestamp FROM dbo.AgentDividend  ad
		   INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=ad.AgentCodeIn
		   LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ad.UpdBy
		   LEFT JOIN RollsMary.dbo.mUsr crtby ON crtby.RowID=ad.CrtBy
		   WHERE RecStatus='A' AND 
		  (ad.YearMth=@pYearMth OR ISNULL(@pYearMth,'')='')
	 
		
    END;



GO
