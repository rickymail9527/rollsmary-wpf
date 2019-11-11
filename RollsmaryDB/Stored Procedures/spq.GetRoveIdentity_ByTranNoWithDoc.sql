SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRoveIdentity_ByTranNoWithDoc] (@pTranNo VARCHAR(14))
AS
BEGIN
    /*
		版面：戶口 > 巨額報表管理

		EXEC spq.GetRoveIdentity_ByTranNo @pTranNo = '99000000010020' -- varchar(14)

	*/
    --SET NOCOUNT ON added to prevent extra result sets from
    --interfering with SELECT statements.
    SET NOCOUNT ON;

    WITH cteAllRoveTran AS (
	   SELECT wTranNo, wRoveAgentRowId, wRovePlayerRowId FROM dbo.eRoveTran AS ert
	--    UNION ALL
	--    SELECT wTranNo, wRoveAgentRowId, wRovePlayerRowId FROM arch.vwRoveTran AS vrt
    ), 
    cteIdentityRID AS
    (
	   SELECT ert.wRoveAgentRowId AS wIdentityRID FROM cteAllRoveTran AS ert WHERE ert.wTranNo = @pTranNo
	   UNION
	   SELECT ert.wRovePlayerRowId AS wIdentityRID FROM cteAllRoveTran AS ert WHERE ert.wTranNo = @pTranNo
    ),
    cteAllRoveIdentity AS (
	   SELECT eri.RowID,
			eri.wAgentCodeIn,
			eri.wCustomerRid,
			eri.wCurDateTime,
			eri.wUpdBy,
			eri.wUpdDt,
			eri.wStatus,
			eri.wType,
			eri.wMembershipNo,
			eri.wCName,
			eri.wEName,
			eri.wELastName,
			eri.wEFirstName,
			eri.wGender,
			eri.wIDType,
			eri.wOtherIDType,
			eri.wIDIssuePlace,
			eri.wIDExpiryDate,
			eri.wIDNo,
			eri.wNationality,
			eri.wOccupation,
			eri.wProfessionType,
			eri.wOtherProfessionType,
			eri.wCountry,
			eri.wProvince,
			eri.wCity,
			eri.wStreet,
			eri.wDoorNo,
			eri.wBuilding,
			eri.wFloor,
			eri.wFlat,
			eri.wBirthDate,
			eri.wBirthPlace,
			eri.wDocRowIdID,
			eri.wDocRowIdPassport,
			eri.wIsBlacklist,
			eri.wDate FROM dbo.eRoveIdentity AS eri
	--    UNION ALL
	--    SELECT vri.RowID,
	-- 		vri.wAgentCodeIn,
	-- 		vri.wCustomerRid,
	-- 		vri.wCurDateTime,
	-- 		vri.wUpdBy,
	-- 		vri.wUpdDt,
	-- 		vri.wStatus,
	-- 		vri.wType,
	-- 		vri.wMembershipNo,
	-- 		vri.wCName,
	-- 		vri.wEName,
	-- 		vri.wELastName,
	-- 		vri.wEFirstName,
	-- 		vri.wGender,
	-- 		vri.wIDType,
	-- 		vri.wOtherIDType,
	-- 		vri.wIDIssuePlace,
	-- 		vri.wIDExpiryDate,
	-- 		vri.wIDNo,
	-- 		vri.wNationality,
	-- 		vri.wOccupation,
	-- 		vri.wProfessionType,
	-- 		vri.wOtherProfessionType,
	-- 		vri.wCountry,
	-- 		vri.wProvince,
	-- 		vri.wCity,
	-- 		vri.wStreet,
	-- 		vri.wDoorNo,
	-- 		vri.wBuilding,
	-- 		vri.wFloor,
	-- 		vri.wFlat,
	-- 		vri.wBirthDate,
	-- 		vri.wBirthPlace,
	-- 		vri.wDocRowIdID,
	-- 		vri.wDocRowIdPassport,
	-- 		vri.wIsBlacklist,
	-- 		vri.wDate FROM arch.vwRoveIdentity AS vri
    )
    SELECT
	   eri.RowID,
	   eri.wAgentCodeIn,
	   eri.wCustomerRid,
	   eri.wCurDateTime,
	   eri.wUpdBy,
	   eri.wUpdDt,
	   eri.wStatus,
	   eri.wType,
	   eri.wMembershipNo,
	   eri.wCName,
	   eri.wEName,
	   eri.wELastName,
	   eri.wEFirstName,
	   eri.wGender,
	   eri.wIDType,
	   eri.wOtherIDType,
	   eri.wIDIssuePlace,
	   eri.wIDExpiryDate,
	   eri.wIDNo,
	   eri.wNationality,
	   eri.wOccupation,
	   eri.wProfessionType,
	   eri.wOtherProfessionType,
	   eri.wCountry,
	   eri.wProvince,
	   eri.wCity,
	   eri.wStreet,
	   eri.wDoorNo,
	   eri.wBuilding,
	   eri.wFloor,
	   eri.wFlat,
	   eri.wBirthDate,
	   eri.wBirthPlace,
	   eri.wDocRowIdID,
	   eri.wDocRowIdPassport,
	   eri.wIsBlacklist,
	   eri.wDate,
	   id.wFileData AS wIDDoc,
	   pp.wFileData AS wPPDoc
    FROM cteAllRoveIdentity AS eri
    INNER JOIN cteIdentityRID ON cteIdentityRID.wIdentityRID = eri.RowID
    LEFT JOIN RollsMary_Doc.dbo.eDocument AS id ON eri.wDocRowIdID = id.RowID
    LEFT JOIN RollsMary_Doc.dbo.eDocument AS pp ON eri.wDocRowIdPassport = pp.RowID;

END;



GO
