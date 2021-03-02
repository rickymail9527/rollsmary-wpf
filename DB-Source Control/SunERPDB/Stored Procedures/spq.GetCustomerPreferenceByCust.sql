SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerPreferenceByCust]
	@pCustomerRID	BIGINT,
	@pCustomerID	VARCHAR(14) = ''

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


DECLARE @sCustomerRowID BIGINT = @pCustomerRID,
@sCustomerID VARCHAR(14) = @pCustomerID

	/*
	DECLARE @sResult TABLE (
		CustomerRID			BIGINT, 
		GroupName			NVARCHAR(100), 
		PreferenceCName		NVARCHAR(100), 
		PreferenceCode		VARCHAR(50), 
		AcceptMultiple		CHAR(1), 
		PreferenceValue		VARCHAR(200), 
		GroupLastUpdDt		DATETIME2(7), 
		UpdCName			NVARCHAR(30)
	)
	--*/

	DECLARE @sCustomerRid BIGINT = 0
	
	IF ISNULL(@sCustomerRowID, 0) > 0 BEGIN
		SET @sCustomerRid = @sCustomerRowID
	END

	IF ISNULL(@sCustomerID, '') <> '' BEGIN
		SELECT @sCustomerRid = c.RowID FROM dbo.Customer c WHERE c.CustomerID = @sCustomerID
	END

	;WITH ctePreference AS ( 
		SELECT   
			po_parent.wPreferenceCd AS PreferenceCode,
            CASE WHEN cp.PreferenceValue = 'Y' THEN po.wCName
                    WHEN cp.PreferenceValue <> '' THEN cp.PreferenceValue
                    ELSE ''
            END AS PreferenceValue ,
            cp.UpdDT,
			ISNULL(mu.wCName, '') as UpdCName
        FROM dbo.CustomerPreference cp
        INNER JOIN RollsMary.dbo.mPreferenceOptions po 
			ON po.wPreferenceCd = cp.PreferenceCode
        INNER JOIN RollsMary.dbo.mPreferenceOptions po_parent 
			ON po_parent.wPreferenceCd = po.wParentCd
		LEFT JOIN RollsMary.dbo.mUsr mu 
			ON cp.UpdBy = mu.RowID
        WHERE    
			cp.CustomerRID = @sCustomerRid
            AND cp.PreferenceValue <> ''
            AND po_parent.wPreferenceCd IN ( '020101', '020108', '020114', '020105', '020109', '020115', '020107', '020112', '030106', '030201', '030103', '040101', '040503', '040606', '040501', '040601', '040607', '040403', '040605', '040608', '050201', '050301', '050305', '050307', '060101', '060104', '060106', '060103', '060105', '060107', '060201', '060202', '060203' )
            AND po.wStatus = 'A'
            AND cp.RecStatus = 'A'
    ),
    cteLastUpdate AS ( 
		SELECT   
			MAX(cteAP.UpdDT) AS GroupLastUpdDt, 
			MAX(cteAp.UpdCName) AS UpdCName,
            LEFT(cteAP.PreferenceCode, 2) AS GroupPreferenceCd
        FROM ctePreference cteAP
        GROUP BY 
			LEFT(cteAP.PreferenceCode, 2)
	)
    SELECT  
		@sCustomerRid AS CustomerRID,
		po_group.wCName AS GroupName,
        po.wCName AS PreferenceCName,
        po.wPreferenceCd AS PreferenceCode,
        po.wAcceptMultiple AS AcceptMultiple,
        ISNULL(STUFF(( SELECT   CASE WHEN cteAP.PreferenceCode = po.wPreferenceCd THEN ', ' + cteAP.PreferenceValue
                                        ELSE ''
                                END
                        FROM     ctePreference cteAP
                        FOR
                        XML PATH('')
                        ), 1, 1, ''), '-') AS PreferenceValue ,
        cteLU.GroupLastUpdDt,
		cteLU.UpdCName
    FROM RollsMary.dbo.mPreferenceOptions po
    INNER JOIN RollsMary.dbo.mPreferenceOptions po_group 
		ON po_group.wPreferenceCd = LEFT(po.wPreferenceCd, 2)
    INNER JOIN cteLastUpdate cteLU 
		ON cteLU.GroupPreferenceCd = po_group.wPreferenceCd
    WHERE   
		po.wPreferenceCd IN ( '020101', '020108', '020114', '020105', '020109', '020115', '020107', '020112', '030106', '030201', '030103', '040101', '040503', '040606', '040501', '040601', '040607', '040403', '040605', '040608', '050201', '050301', '050305', '050307', '060101', '060104', '060106', '060103', '060105', '060107', '060201', '060202', '060203' )
        AND po.wStatus = 'A'
        AND po_group.wStatus = 'A'
    ORDER BY po.wPreferenceCd;
	
END

GO
