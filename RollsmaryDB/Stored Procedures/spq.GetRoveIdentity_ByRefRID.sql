SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRoveIdentity_ByRefRID] (
    @pRefRID VARCHAR(14) = '', -- wAgentCodeIn / wCustomerRid
    @pIDNo   VARCHAR(30) = '',
    @pDate   DATE		= NULL,
    @pType   VARCHAR(10) -- PLAYER / AGENT
)
AS
BEGIN
    /*
		版面：戶口 > 巨額報表管理
	*/
    --SET NOCOUNT ON added to prevent extra result sets from
    --interfering with SELECT statements.
    SET NOCOUNT ON;

    WITH cteAllRoveIdentity AS (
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
    SELECT TOP 1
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
	   eri.wDate
    FROM cteAllRoveIdentity AS eri
    WHERE (((	 @pRefRID = eri.wAgentCodeIn
			 OR (   ISNULL(@pIDNo, '') <> ''
				   AND @pIDNo = eri.wIDNo
		   )
		  )
		  AND @pType = eri.wType
		 )
		 OR ((   @pRefRID = eri.wCustomerRid
			    OR (	 ISNULL(@pIDNo, '') <> ''
					 AND @pIDNo = eri.wIDNo
			 )
			)
			AND @pType = eri.wType
		 )
		)
		AND (   ISNULL(@pDate, '') = ''
			   OR @pDate = eri.wDate
		    )
    ORDER BY eri.wUpdDt DESC;

END;



GO
