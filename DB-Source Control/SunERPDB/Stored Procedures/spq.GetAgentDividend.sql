SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetAgentDividend]
    (
		@pYearMth VARCHAR(6)
    )
AS 

    BEGIN	  
	
		
		WITH cteGroupYearMth AS (
			SELECT YearMth ,
					count(1) AS RecCount
			FROM dbo.AgentDividend 
			WHERE RecStatus='A'
			GROUP BY YearMth		
		),
		cteLastUpdateBy AS (
		
		SELECT ROW_NUMBER() OVER (PARTITION BY YearMth ORDER BY UpdDT desc) RowNum,
                                                                              YearMth,                                                                                  
                                                                               UpdBy,
                                                                               UpdDT
                                                                               FROM dbo.AgentDividend 
		 )
		SELECT ctegy.YearMth,
               ctegy.RecCount AS RecordCount,
               ctelub.UpdBy, 
			    ISNULL(mu.wCName,'') AS UpdByName, 
               ctelub.UpdDT FROM cteGroupYearMth ctegy
			   INNER JOIN cteLastUpdateBy ctelub ON ctegy.YearMth=ctelub.YearMth AND ctelub.RowNum=1		 
			   LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ctelub.UpdBy
			   WHERE ctegy.YearMth=@pYearMth OR ISNULL(@pYearMth,'')=''
	 
		
    END;



GO
