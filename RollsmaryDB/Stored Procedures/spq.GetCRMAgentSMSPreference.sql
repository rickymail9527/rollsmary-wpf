SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMAgentSMSPreference]
    (
      /*
		EXEC [spq].[GetCRMAgentSMSPreference] '1000031235'	
	  */
      @pAgentCodeIn VARCHAR(14)
    )
AS
    BEGIN
        SET NOCOUNT ON;
        IF @@TRANCOUNT = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
		
        SELECT  @pAgentCodeIn AS wAgentCodeIn ,
                m.wTemplateType ,
                CASE WHEN s.wIsIgnore IS NULL THEN 'A'
                     WHEN s.wIsIgnore = 'Y' THEN 'T'
                     ELSE 'A'
                END AS wStatus ,
                s.wUpdDt ,
                CASE WHEN s.wUpdBy IS NULL THEN 0
                     ELSE s.wUpdBy
                END AS wUpdBy ,
                CASE WHEN s.wIsIgnore IS NULL THEN 'I'
                     ELSE 'N'
                END AS RecordState
        FROM    RollsMary.dbo.mSMSLexL1 m
                LEFT JOIN CRM.dbo.mAgentSMSPreference s ON s.wSmsType = m.wTemplateType
                                                           AND s.wAgentCodeIn = @pAgentCodeIn
        WHERE   m.wLang = 'zh-TW'
                AND m.wTemplateType LIKE 'SMS_CRM_%'
                /*AND EXISTS ( SELECT 1
                             FROM   RollsMary.dbo.mAgent
                             WHERE  wAgentCodeIn = @pAgentCodeIn
                                    AND wType = 'AGENT' )*/
        ORDER BY m.wTemplateType;
    END;


	
GO
