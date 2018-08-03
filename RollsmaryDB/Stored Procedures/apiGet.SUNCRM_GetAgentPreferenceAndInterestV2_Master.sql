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
                po.wCName ,
                po.wIsOthers ,
                po.wIsNegative
        FROM    dbo.mPreferenceOptions po
        ORDER BY po.wPreferenceCd;
    END;
GO
