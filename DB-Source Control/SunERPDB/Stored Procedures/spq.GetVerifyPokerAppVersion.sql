SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


Create PROCEDURE [spq].[GetVerifyPokerAppVersion]
    (
		@pAppName VARCHAR(20),
		@pVersion VARCHAR(20)
    )
AS 
    BEGIN	  

	
		;WITH cteLastVersion AS(
				SELECT AppName,
					   MAX(Version) AS lastestVersion,      
					   DownloadPath					       
               FROM dbo.PokerAppVersion pav
			   WHERE pav.AppName=@pAppName  AND pav.RecStatus='A'
			   GROUP BY AppName,DownloadPath
		)
		SELECT pav.AppName,
               Version,             
               pav.RecStatus,
			   clv.AppName AS LastestAppName,
			   clv.LastestVersion,
			   clv.DownloadPath
               FROM dbo.PokerAppVersion pav
			   INNER JOIN cteLastVersion clv ON pav.AppName=clv.AppName
			   WHERE pav.AppName=@pAppName AND pav.Version=@pVersion AND pav.RecStatus='A'
			   		

    END;
	
GO
