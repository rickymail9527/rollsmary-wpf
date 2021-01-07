SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceDataList]
	/*
		exec [spq].[GetPreferenceDataList] 28000000064573, 'CUST'
	*/

	@pReferRID		BIGINT ,
	@pType			VARCHAR(10) --  'CUST' / 'AUTH'
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
	@sReferRID		BIGINT = @pReferRID,
	@sType			VARCHAR(10) = @pType --  'CUST' / 'AUTH'

	/*
	DECLARE @sResult TABLE (
		RowID				BIGINT, 
		ReferRID			BIGINT, 		
		PreferenceCode		VARCHAR(50), 
		ParentCd			VARCHAR(50),
		IsTextInput			CHAR(1),
		AcceptMultiple		CHAR(1),
		IsOthers			CHAR(1),
		IsNegative			CHAR(1),
		PreferenceEName		VARCHAR(100),
		PreferenceCName		NVARCHAR(100),
		PreferenceValue		NVARCHAR(1000), 
		RecStatus			CHAR(1), 
		CrtBy				BIGINT, 
		CrtDT				DATETIME2(7),			-- NULL
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)			-- NULL
	)
	--*/

	CREATE TABLE #sPreferenceData (
		RowID				BIGINT, 
		ReferRID			BIGINT,  
		PreferenceCode		VARCHAR(50), 
		PreferenceValue		NVARCHAR(1000), 
		RecStatus			CHAR(1), 
		CrtBy				BIGINT, 
		CrtDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)
	)

	IF (@sType = 'CUST') BEGIN
		INSERT INTO #sPreferenceData
		(
		    RowID,
		    ReferRID,
		    PreferenceCode,
		    PreferenceValue,
		    RecStatus,
		    CrtBy,
		    CrtDT,
		    UpdBy,
		    UpdDT
		)
		SELECT 
			cp.RowID,
			cp.CustomerRID,
			cp.PreferenceCode,
			cp.PreferenceValue,
			cp.RecStatus,
			cp.CrtBy,
			cp.CrtDT,
			cp.UpdBy,
			cp.UpdDT
		FROM dbo.CustomerPreference cp
		WHERE 
			cp.CustomerRID = @sReferRID
			AND cp.RecStatus = 'A'
	END
	ELSE IF (@sType = 'AUTH') BEGIN
		INSERT INTO #sPreferenceData
		(
		    RowID,
		    ReferRID,
		    PreferenceCode,
		    PreferenceValue,
		    RecStatus,
		    CrtBy,
		    CrtDT,
		    UpdBy,
		    UpdDT
		)
		SELECT 
			map.RowID,           
            map.wRefRid,
            map.wPreferenceCd,
            map.wValue,
            map.wStatus,
            map.wCrtBy,
			map.wCrtDt,
            map.wUpdBy,
            map.wUpdDt            
		FROM RollsMary.dbo.mAgentPreference map
		WHERE 
			map.wRefTable = 'mAgent'
			AND map.wRefRid = @sReferRID
			AND map.wStatus = 'A'
	END


	SELECT   
		ISNULL(spd.RowID, 0) AS RowID,
        ISNULL(spd.ReferRID, 0) AS ReferRID,
		po_t.wPreferenceCd AS PreferenceCode,
        po_t.wParentCd AS ParentCd,
        po_t.wIsTextInput AS IsTextInput,
        po_t.wAcceptMultiple AS AcceptMultiple,
        po_t.wIsOthers AS IsOthers,
        po_t.wIsNegative AS IsNegative,
        po_t.wEName AS PreferenceEName,
        po_t.wCName AS PreferenceCName,
        ISNULL(spd.PreferenceValue, '') AS PreferenceValue,
        ISNULL(spd.RecStatus, '') AS RecStatus,
        ISNULL(spd.CrtBy, 0) AS CrtBy,
        spd.CrtDT,
        ISNULL(spd.UpdBy, 0) AS UpdBy,
        spd.UpdDT
	FROM RollsMary.dbo.mPreferenceOptions po_t
	LEFT JOIN #sPreferenceData spd
		ON spd.PreferenceCode = po_t.wPreferenceCd
	WHERE 
		po_t.wStatus = 'A'
	ORDER BY
		PreferenceCode, ParentCd
	


	IF OBJECT_ID('tempdb..#sPreferenceData') IS NOT NULL 
		DROP TABLE #sPreferenceData
END

GO
