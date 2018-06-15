SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CRMspq].[GetAgentPerference]
	@pAgentCodeIn	VARCHAR(14),
	@pPreferenceCd	VARCHAR(50)
AS
BEGIN

SET NOCOUNT ON;

WITH cteAgentOptions
AS
(
    SELECT 
        po.wPreferenceCd, 
        po.wParentCd,
		po.wCName,
		CASE WHEN PO.wIsTextInput = 'N' AND PO.wIsOthers = 'N' THEN '' ELSE ap.wValue END AS wValue
    FROM 
        dbo.mAgentPreference ap
		INNER JOIN dbo.mPreferenceOptions po ON ap.wPreferenceCd = po.wPreferenceCd
	Where ap.wRefRid = @pAgentCodeIn AND ap.wValue != ''

    UNION ALL

    SELECT 
        po.wPreferenceCd, 
		po.wParentCd,
		po.wCName,
        CONVERT(nvarchar(1000),'') AS wValue         
    FROM 
        dbo.mPreferenceOptions po
    INNER JOIN 
        cteAgentOptions ppo
    ON 
        ppo.wParentCd = po.wPreferenceCd
),
cteFilter
AS
(
    SELECT 
        po.wPreferenceCd, 
        po.wParentCd
    FROM 
        dbo.mPreferenceOptions po
	Where (@pPreferenceCd = '' OR  po.wPreferenceCd = @pPreferenceCd)

    UNION ALL

    SELECT 
        po.wPreferenceCd, 
		po.wParentCd
    FROM 
        dbo.mPreferenceOptions po
    INNER JOIN 
        cteFilter ppo
    ON 
        ppo.wPreferenceCd = po.wParentCd
)
Select distinct * from cteAgentOptions cao
INNER JOIN cteFilter cf ON cao.wPreferenceCd = cf.wPreferenceCd
END

GO
