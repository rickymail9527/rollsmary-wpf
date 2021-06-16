SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSLang_ByAgentCodeIn]
    @pAgentCodeIn VARCHAR(14) 
AS
    BEGIN	
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        
        SELECT  
                ( CASE WHEN wWrittenLang = 'ENG' THEN 'en-US'
                       WHEN wWrittenLang = 'CHN' THEN 'zh-CN'
                       WHEN wWrittenLang = 'HKG' THEN 'zh-TW'
                       WHEN wWrittenLang = 'JPN' THEN 'jp-JP'
		               WHEN wWrittenLang = 'KOR' THEN 'ko-KO'
		               WHEN wWrittenLang = 'TH'  THEN 'th-TH'
                       ELSE ''
                  END ) AS wLangCd
        FROM     RollsMary.dbo.mAgent a 
        WHERE  a.wAgentCodeIn= @pAgentCodeIn;


    END;
GO
