SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec  [spq].[GetRoveIdentity] 70000000010000,0
CREATE PROCEDURE [spq].[GetRoveIdentity]
    @pRowID		BIGINT,
    @pUpdateUserRid BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    WITH cteAllRoveIdentity AS (
	   SELECT RowID, wNationality, wCountry, wBirthPlace, wDocRowIdID, wDocRowIdPassport FROM dbo.eRoveIdentity AS eri
	--    UNION ALL
	--    SELECT RowID, wNationality, wCountry, wBirthPlace, wDocRowIdID, wDocRowIdPassport FROM arch.vwRoveIdentity AS vri
    ), cteAllRoveTran AS (
	   SELECT RowID, wStaffNo, wCompNo, wRoveAgentRowId, wRovePlayerRowId, wUpdBy FROM dbo.eRoveTran AS ert
	--    UNION ALL
	--    SELECT RowID, wStaffNo, wCompNo, wRoveAgentRowId, wRovePlayerRowId, wUpdBy FROM arch.vwRoveTran AS vrt
    )
    SELECT
	   ri.*,
	   nat.wCName AS wNationalityCName,
	   cty.wCName AS wCountryCName,
	   bth.wCName AS wBirthPlaceCName,
	   --u.wCName + CASE WHEN ISNULL(rt.wStaffNo, '') <> '' THEN ' (' + rt.wStaffNo + ')' ELSE '' END AS wUserCName,
	   u.wCName  AS wUserCName,
	   u.wTitle AS wUserTitle,
	   ISNULL(rt.wStaffNo, '') AS wStaffNo,
	   CASE WHEN rt.wCompNo = 70 THEN '8891 1968' ELSE '8891 1682' END AS wUserTel,
	   ath1.wFileData AS wDoc1,
	   ath2.wFileData AS wDoc2
    FROM cteAllRoveTran rt
    INNER JOIN cteAllRoveIdentity ri ON (   rt.wRoveAgentRowId = ri.RowID
								   OR rt.wRovePlayerRowId = ri.RowID
							    )
    LEFT JOIN dbo.mCountry nat ON nat.wCountryCode = ri.wNationality
    LEFT JOIN dbo.mCountry cty ON cty.wCountryCode = ri.wCountry
    LEFT JOIN dbo.mCountry bth ON bth.wCountryCode = ri.wBirthPlace
    LEFT JOIN dbo.mUsr u ON u.RowID = rt.wUpdBy
    LEFT JOIN RollsMary_Doc.dbo.eDocument ath1 ON ath1.RowID = ri.wDocRowIdID
    LEFT JOIN RollsMary_Doc.dbo.eDocument ath2 ON ath2.RowID = ri.wDocRowIdPassport
    WHERE rt.RowID = @pRowID;
END;

GO
