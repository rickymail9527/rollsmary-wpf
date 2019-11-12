SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentPreferenceByAgent]
    @pAgentCodeIn VARCHAR(14)
AS /*Sample
EXEC	[spq].[GetAgentPreferenceByAgent]
		@pAgentCodeIn = 1000044076		
	*/
    BEGIN
        SET NOCOUNT ON;	

		DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn		

		--Find Owner ID
		DECLARE @sOwnerCodeIn VARCHAR(14)		
		SELECT TOP 1 @sOwnerCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wUpLvlAgentCodeIn = @sAgentCodeIn AND wType = 'AUTH' AND ma.wAuthIdentity = 'OWNER'

		IF(ISNULL(@sOwnerCodeIn,'')= '')
		BEGIN
			SET @sOwnerCodeIn = @pAgentCodeIn
		END

        DECLARE @sAgentRid BIGINT;
        SET @sAgentRid = CAST(ISNULL(@sOwnerCodeIn, '0') AS BIGINT);  

        WITH    cteAgentPreference
                  AS ( SELECT   po_parent.wPreferenceCd ,
                                CASE WHEN ap.wValue = 'Y' THEN po.wCName
                                     WHEN ap.wValue <> '' THEN ap.wValue
                                     ELSE ''
                                END AS wValue ,
                                ap.wUpdDt,
								mu.wCName as wUpdCName
                       FROM     dbo.mAgentPreference ap
                                INNER JOIN dbo.mPreferenceOptions po ON po.wPreferenceCd = ap.wPreferenceCd
                                INNER JOIN dbo.mPreferenceOptions po_parent ON po_parent.wPreferenceCd = po.wParentCd
								LEFT JOIN dbo.mUsr mu ON ap.wUpdBy = mu.RowID
                       WHERE    ap.wRefTable = 'mAgent'
                                AND ap.wRefRid = @sAgentRid
                                AND ap.wValue <> ''
                                AND po_parent.wPreferenceCd IN ( '020101', '020108', '020114', '020105', '020109', '020115', '020107', '020112', '030106', '030201', '030103', '040101', '040503', '040606', '040501', '040601', '040607', '040403', '040605', '040608', '050201', '050301', '050305', '050307', '060101', '060104', '060106', '060103', '060105', '060107', '060201', '060202', '060203' )
                                AND po.wStatus = 'A'
                                AND ap.wStatus = 'A'
                     ),
                cteLastUpdate
                  AS ( SELECT   MAX(cteAP.wUpdDt) AS wGroupLastUpdDt , Max(cteAp.wUpdCName) AS wUpdCName,
                                LEFT(cteAP.wPreferenceCd, 2) AS wGroupPreferenceCd
                       FROM     cteAgentPreference cteAP
                       GROUP BY LEFT(cteAP.wPreferenceCd, 2)
                     )
            SELECT  @sOwnerCodeIn AS wAgentCodeIn ,
					po_group.wCName AS wGroupName ,
                    po.wCName ,
                    po.wPreferenceCd ,
                    po.wAcceptMultiple ,
                    ISNULL(STUFF(( SELECT   CASE WHEN cteAP.wPreferenceCd = po.wPreferenceCd THEN ', ' + cteAP.wValue
                                                 ELSE ''
                                            END
                                   FROM     cteAgentPreference cteAP
                                 FOR
                                   XML PATH('')
                                 ), 1, 1, ''), '-') AS wValue ,
                    cteLU.wGroupLastUpdDt,
					cteLU.wUpdCName
            FROM    dbo.mPreferenceOptions po
                    INNER JOIN dbo.mPreferenceOptions po_group ON po_group.wPreferenceCd = LEFT(po.wPreferenceCd, 2)
                    INNER JOIN cteLastUpdate cteLU ON cteLU.wGroupPreferenceCd = po_group.wPreferenceCd
            WHERE   po.wPreferenceCd IN ( '020101', '020108', '020114', '020105', '020109', '020115', '020107', '020112', '030106', '030201', '030103', '040101', '040503', '040606', '040501', '040601', '040607', '040403', '040605', '040608', '050201', '050301', '050305', '050307', '060101', '060104', '060106', '060103', '060105', '060107', '060201', '060202', '060203' )
                    AND po.wStatus = 'A'
                    AND po_group.wStatus = 'A'
            ORDER BY po.wPreferenceCd;

			
    END;




	--SELECT * FROM dbo.mAgentPreference ORDER BY wUpdDt DESC
	
	
GO
