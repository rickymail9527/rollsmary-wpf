SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentPreferenceAndInterestV2_Master]
	/*
		EXEC [apiGet].[SUNCRM_GetAgentPreferenceAndInterestV2]
	*/
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@TRANCOUNT = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        SELECT  po.wPreferenceCd ,
                po.wParentCd ,
                CASE WHEN po.wPreferenceCd IN ('030201', '050201') THEN (SELECT pt.wCName FROM dbo.mPreferenceOptions AS pt WHERE pt.wPreferenceCd = po.wParentCd) ELSE po.wCName END AS wCName,
                po.wIsOthers ,
                po.wIsNegative
        FROM    dbo.mPreferenceOptions po
        ORDER BY po.wPreferenceCd;
    END;

GO
