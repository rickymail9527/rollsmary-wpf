SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- 1.16 GetAgentPreferenceAndInterest
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentPreferenceAndInterest]
    @pAgentCodeIn VARCHAR(14)
-- Test Call
-- EXEC [apiGet].[SUNCRM_GetAgentPreferenceAndInterest] @pAgentCodeIn = '1000010180'
AS
    BEGIN
        SET NOCOUNT ON;
	
        IF @@TRANCOUNT = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        DECLARE @sAgentCodeIn AS BIGINT;

        IF EXISTS ( SELECT  1
                    FROM    dbo.mAgent ma
                    WHERE   ma.wUpLvlAgentCodeIn = @pAgentCodeIn
                            AND wType = 'AUTH'
                            AND ma.wAuthIdentity = 'OWNER' )
            BEGIN
                SET @pAgentCodeIn = ( SELECT    wAgentCodeIn
                                      FROM      dbo.mAgent ma
                                      WHERE     ma.wUpLvlAgentCodeIn = @pAgentCodeIn
                                                AND wType = 'AUTH'
                                                AND ma.wAuthIdentity = 'OWNER'
                                    );
            END;
			        
        SET @sAgentCodeIn = CAST(ISNULL(@pAgentCodeIn, '0') AS BIGINT);		

        --PRINT ( @sAgentCodeIn );

        SELECT  ap.wValue ,
                wCategory = po_group.wPreferenceCd ,
                wCategoryName = po_group.wCName ,
                po.wIsNegative ,
                CASE WHEN ap.wValue = 'Y' THEN po.wCName
                     WHEN ap.wValue <> '' THEN ap.wValue
                     ELSE ''
                END AS wItemName ,
				wSubCategoryName = po_subgroup.wCName,
                wItemType = po.wPreferenceCd ,
                po.wSeqNo
        FROM    -- BEEF
                mAgentPreference ap
                INNER JOIN dbo.mPreferenceOptions po ON po.wPreferenceCd = ap.wPreferenceCd
                                                        AND po.wStatus = 'A'
                INNER JOIN dbo.mPreferenceOptions po_group ON po_group.wPreferenceCd = LEFT(ap.wPreferenceCd, 2)
                                                              AND po_group.wStatus = 'A'
                LEFT JOIN dbo.mPreferenceOptions po_subgroup ON po_subgroup.wPreferenceCd = LEFT(po.wPreferenceCd, 4)
                                                              AND po_subgroup.wStatus = 'A'
        WHERE   ap.wRefRid = @sAgentCodeIn
                AND ap.wValue <> ''
                AND ap.wRefTable = 'mAgent'
        ORDER BY po.wSeqNo ,
                wItemName;		
    END;		
GO
