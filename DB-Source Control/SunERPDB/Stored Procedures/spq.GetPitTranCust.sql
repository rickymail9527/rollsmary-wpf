SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranCust]
	@pPitTranRID	BIGINT = 0,
	@pCustType		VARCHAR(10),
	@pReferRID		BIGINT = 0,	
	@pPageSize		INT = 999,
	@pPageNum		INT = 1

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	DECLARE 
		@sPitTranRID BIGINT = @pPitTranRID,
		@sCustType VARCHAR(10) = @pCustType,
		@sReferRID BIGINT = @pReferRID,
		@sPageSize INT = @pPageSize,
		@sPageNum INT = @pPageNum;
	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		CustType		VARCHAR(10),
		ReferRID		BIGINT, 
		CustName		NVARCHAR(50), 
		NickName		NVARCHAR(50), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		HaveIVR			CHAR(1),
		Photo			VARBINARY(MAX),
		CustRemark		NVARCHAR(500), -- added on 14/05/2019
		BirthDate		DATE,
		ProvinceCode	varchar(14),
		CityCode		varchar(14),
		CountyCode		varchar(14),
		Nationality		varchar(3),	
		Province		nvarchar(100),
		City			nvarchar(100),
		County			nvarchar(100),
		NationalityTitle nvarchar(100),	
		Remark			NVARCHAR(500),
		MemberClubJson	NVARCHAR(MAX),
		CustomerIDJson	NVARCHAR(MAX),
		IsCust			CHAR(1),
		IsFullAuth		CHAR(1)

	)
	--*/

	CREATE TABLE #sAuthAccess (
		AgentCodeIn		VARCHAR(14),
		wAuComm			CHAR(1), -- 取佣
		wAuStore		CHAR(1), -- 取存碼
		wAuIOU			CHAR(1) -- 簽貸款
	)



	DECLARE
	@sMemberClub NVARCHAR(MAX) ,
	@sCustomerID NVARCHAR(MAX);


	SET @sMemberClub = (
	
		SELECT DISTINCT
		cmc.MemberClubCode AS memberClubCode,
		cmc.MemberCodeID AS memberCodeID
		FROM dbo.PitTranCust ptc
		INNER JOIN dbo.Customer c
			ON c.RowID = ptc.ReferRID
		INNER JOIN dbo.CustomerMemberClub cmc ON cmc.CustomerRID = ptc.ReferRID
		WHERE 
		(@sPitTranRID = 0 OR ptc.PitTranRID = @sPitTranRID)
			AND (@sReferRID = 0 OR ptc.ReferRID = @sReferRID)
			AND ptc.CustType = 'CUST'
			AND c.RecStatus = 'A'
		  FOR JSON AUTO, INCLUDE_NULL_VALUES
	
	);

	SET @sCustomerID = (
		SELECT DISTINCT
		ci.RowID AS rowID,
		ci.IDType AS iDType,
		ci.IDNo AS iDNo
		FROM  dbo.PitTranCust ptc
		INNER JOIN dbo.Customer c
			ON c.RowID = ptc.ReferRID
		INNER JOIN dbo.CustomerID ci
			ON ci.CustomerRID = c.RowID
		WHERE 
		(@sPitTranRID = 0 OR ptc.PitTranRID = @sPitTranRID)
			AND (@sReferRID = 0 OR ptc.ReferRID = @sReferRID)
			AND ptc.CustType = 'CUST'
			AND c.RecStatus = 'A'
			AND ci.RecStatus = 'A'
		FOR JSON AUTO, INCLUDE_NULL_VALUES
	);
	


	-- OP#44318 added on 10/11/2021
	INSERT INTO #sAuthAccess
	(
	    AgentCodeIn,
	    wAuComm,
	    wAuStore,
	    wAuIOU
	)
	SELECT
	maaa.wAgentCodeIn AS AgentCodeIn,
	ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS wAuComm,
	ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS wAuStore,
	ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS wAuIOU
	FROM RollsMary.dbo.mLookUp mlu
	LEFT JOIN RollsMary.dbo.mAgentAuthAccess maaa
		ON maaa.wAuTypeCode = mlu.wCode
	LEFT JOIN dbo.PitTranCust AS ptc
		ON CAST(ptc.ReferRID AS VARCHAR(14)) = maaa.wAgentCodeIn
	WHERE 
	mlu.wType = 'AG_AUTH_ACCESS'
	AND mlu.wCode IN ('AU_COMM', 'AU_IOU', 'AU_STORE')
	AND ptc.CustType = 'AUTH'
	AND (@sPitTranRID = 0 OR ptc.PitTranRID = @sPitTranRID)
	AND (@sReferRID = 0 OR ptc.ReferRID = @sReferRID)
	GROUP BY maaa.wAgentCodeIn
	-- SELECT * FROM #sAuthAccess AS saa
	;WITH 
	tResult AS (
		SELECT 
			ptc.RowID,
			ptc.PitTranRID,
			ptc.CustType,
			ptc.ReferRID,
			ptc.CustName,
			ptc.NickName,
			ptc.UpdBy,
			ptc.UpdDT,
			'N' AS HaveIVR,
			NULL AS Photo,
			ptc.CustRemark, -- added on 14/05/2019
			NULL AS BirthDate,
			'' AS ProvinceCode,
			'' AS CityCode,
			'' AS CountyCode,
			'' AS Nationality,
			'' AS Province,
			'' AS City,
			'' AS County,
			'' AS NationalityTitle,
			'' AS Remark,
			'' AS MemberClubJson,
			'' AS CustomerIDJson,
			ptc.IsCust,
			'N' AS IsFullAuth
		FROM dbo.PitTranCust ptc
		WHERE 
			(@sPitTranRID = 0 OR ptc.PitTranRID = @sPitTranRID)
			AND (@sReferRID = 0 OR ptc.ReferRID = @sReferRID)
			AND ptc.CustType = 'WALKIN'

		UNION ALL
        
		SELECT 
			ptc.RowID,
			ptc.PitTranRID,
			ptc.CustType,
			ptc.ReferRID,
			c.CustName,
			c.NickName,
			ptc.UpdBy,
			ptc.UpdDT,
			'N' AS HaveIVR,
			NULL AS Photo,
			c.CustRemark, -- added on 14/05/2019
			c.BirthDate,
			c.ProvinceCode,
			c.CityCode,
			c.CountyCode,
			c.Nationality,
			ISNULL(mcd.wCName, '') AS Province,
			ISNULL(mcd2.wCName, '') AS City,
			ISNULL(mcd3.wCName, '') AS County,
			ISNULL(mc.wCName, '') AS NationalityTitle,
			c.Remark,
			@sMemberClub AS MemberClubJson,
			@sCustomerID AS CustomerIDJson,
			ptc.IsCust,
			'N' AS IsFullAuth
		FROM dbo.PitTranCust ptc
		INNER JOIN dbo.Customer c
			ON c.RowID = ptc.ReferRID
		LEFT JOIN RollsMary.dbo.mCountry AS mc
		ON mc.wCountryCode = c.Nationality
		LEFT JOIN RollsMary.dbo.mCountryDtl AS mcd 
		ON c.ProvinceCode = mcd.wCountryDtlCode
		LEFT JOIN RollsMary.dbo.mCountryDtl AS mcd2 
		ON c.CityCode = mcd2.wCountryDtlCode
		LEFT JOIN RollsMary.dbo.mCountryDtl AS mcd3 
		ON c.CountyCode = mcd3.wCountryDtlCode
		WHERE 
			(@sPitTranRID = 0 OR ptc.PitTranRID = @sPitTranRID)
			AND (@sReferRID = 0 OR ptc.ReferRID = @sReferRID)
			AND ptc.CustType = 'CUST'
			AND c.RecStatus = 'A'

		UNION ALL
        
		SELECT 
			ptc.RowID,
			ptc.PitTranRID,
			ptc.CustType,
			ptc.ReferRID,
			mc.wTelbCustomerID AS CustName,
			'' AS NickName,
			ptc.UpdBy,
			ptc.UpdDT,
			'N' AS HaveIVR,
			NULL AS Photo,
			'' AS CustRemark, -- added on 14/05/2019
			NULL AS BirthDate,
			'' AS ProvinceCode,
			'' AS CityCode,
			'' AS CountyCode,
			'' AS Nationality,
			'' AS Province,
			'' AS City,
			'' AS County,
			'' AS NationalityTitle,
			'' AS Remark,
			'' AS MemberClubJson,
			'' AS CustomerIDJson,
			ptc.IsCust,
			'N' AS IsFullAuth
		FROM dbo.PitTranCust ptc
		INNER JOIN RollsMary.dbo.mCustomer mc
			ON mc.RowID = ptc.ReferRID
		WHERE 
			(@sPitTranRID = 0 OR ptc.PitTranRID = @sPitTranRID)
			AND (@sReferRID = 0 OR ptc.ReferRID = @sReferRID)
			AND ptc.CustType = 'TELBCUST'

		UNION ALL
		SELECT 
			ptc.RowID,
			ptc.PitTranRID,
			ptc.CustType,
			ptc.ReferRID,
			ma.wCName AS CustName,
			ma.wNickName AS NickName,
			ptc.UpdBy,
			ptc.UpdDT,
			CASE WHEN ISNULL(ma.wIVRPwd, '') = '' THEN 'N' ELSE 'Y' END AS HaveIVR,
			ed.wFileData AS Photo,
			'' AS CustRemark, -- added on 14/05/2019
			NULL AS BirthDate,
			'' AS ProvinceCode,
			'' AS CityCode,
			'' AS CountyCode,
			'' AS Nationality,
			'' AS Province,
			'' AS City,
			'' AS County,
			'' AS NationalityTitle,
			'' AS Remark,
			'' AS MemberClubJson,
			'' AS CustomerIDJson,
			ptc.IsCust,
			-- OP#44318 added on 10/11/2021
			CASE 
				WHEN ISNULL(saa.wAuComm, 'N') = 'Y' AND  ISNULL(saa.wAuStore, 'N') = 'Y' AND ISNULL(saa.wAuIOU, 'N') = 'Y'
				THEN 'Y'
				ELSE 'N'
			END AS IsFullAuth 
		FROM dbo.PitTranCust ptc
		INNER JOIN Rollsmary.dbo.mAgent ma
			ON ma.RowID = ptc.ReferRID
		LEFT JOIN RollsMary_Doc.dbo.eDocument ed
			ON ma.RowID = ed.wRefRID
			AND ed.wRefTable = 'mAgent'
			AND ed.wType = 'PHOTO'
			AND ed.wCategory = 'AGENT'
			AND ed.wStatus = 'A'
			AND ed.wSizeType = 'S'
		LEFT JOIN #sAuthAccess AS saa
			ON CAST(ptc.ReferRID AS VARCHAR(14)) = saa.AgentCodeIn
			AND ptc.CustType = 'AUTH'
		WHERE 
			(@sPitTranRID = 0 OR ptc.PitTranRID = @sPitTranRID)
			AND (@sReferRID = 0 OR ptc.ReferRID = @sReferRID)
			AND ptc.CustType IN ('OWNER', 'AUTH', 'BOSS')
			AND ma.wType = 'AUTH'
			AND ma.wStatus = 'A'
			AND 
			(
				ma.wAuthIdentity = @sCustType OR 
				(@sCustType = '' AND ma.wAuthIdentity IN ('OWNER', 'BOSS', 'AUTH'))) 
	),tCount AS (
		SELECT RecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.RowID,
           tResult.PitTranRID,
           tResult.CustType,
           tResult.ReferRID,
           tResult.CustName,
		   tResult.NickName,
           tResult.UpdBy,
           tResult.UpdDT,
		   tResult.HaveIVR,
           tResult.Photo,
		   tResult.CustRemark, -- added on 14/05/2019
		   tResult.BirthDate,
		   tResult.ProvinceCode,
		   tResult.CityCode,
		   tResult.CountyCode,
		   tResult.Nationality,
		   tResult.Province,
		   tResult.City,
		   tResult.County,
		   tResult.NationalityTitle,
		   tResult.Remark,
		   ISNULL(tResult.MemberClubJson, N'') AS MemberClubJson,
		   ISNULL(tResult.CustomerIDJson, N'') AS CustomerIDJson,
		   tResult.IsCust,
		   tResult.IsFullAuth,
		   RecordCount
		FROM tResult,tCount
		  ORDER BY tResult.RowID
		  OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY;
	



	IF OBJECT_ID('tempdb..#sAuthAccess') IS NOT NULL 
		DROP TABLE #sAuthAccess
END








GO
