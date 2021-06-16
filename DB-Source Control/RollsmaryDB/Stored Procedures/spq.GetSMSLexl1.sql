SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	CREATE PROCEDURE [spq].[GetSMSLexl1]
		@pRowID BIGINT
	AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        SELECT smsl_t.RowID, smsl_t.wSMSLex1Id, smsl_t.wTemplateType, smsl_t.wLang, smsl_t.wRecipientType, smsl_t.wTemplateDesc, smsl_t.wTemplateValue, 'N' AS RecordState  FROM dbo.mSMSLexl1 smsl_t
		WHERE @pRowID = smsl_t.RowID                                                 
    END;
GO
