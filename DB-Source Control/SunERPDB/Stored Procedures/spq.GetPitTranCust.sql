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


	DECLARE @sPitTranRID BIGINT = @pPitTranRID,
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
		IDType			VARCHAR(10),
		IDNo			VARCHAR(30),
		MemberClubJson	NVARCHAR(1000)
	)
	--*/


	DECLARE @sMemberClub NVARCHAR(MAX) = (
	
		SELECT  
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

	;WITH 
	--cteMemberClub AS (
	--	SELECT 
	--	ptc.ReferRID,
	--	cmc.MemberClubCode,
	--	cmc.MemberCodeID 
	--	FROM dbo.PitTranCust ptc
	--	INNER JOIN dbo.Customer c
	--		ON c.RowID = ptc.ReferRID
	--	INNER JOIN dbo.CustomerMemberClub cmc ON cmc.CustomerRID = ptc.ReferRID
	--	WHERE 
	--	(@sPitTranRID = 0 OR ptc.PitTranRID = @sPitTranRID)
	--		AND (@sReferRID = 0 OR ptc.ReferRID = @sReferRID)
	--		AND ptc.CustType = 'CUST'
	--		AND c.RecStatus = 'A'
	--	GROUP BY ptc.ReferRID
	--),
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
			'' AS IDType,
			'' AS IDNo,
			'' AS MemberClubJson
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
			cid.IDType,
			cid.IDNo,
			@sMemberClub AS MemberClubJson
		FROM dbo.PitTranCust ptc
		INNER JOIN dbo.Customer c
			ON c.RowID = ptc.ReferRID
		INNER JOIN dbo.CustomerID cid ON cid.CustomerRID = ptc.ReferRID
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
			'' AS IDType,
			'' AS IDNo,
			'' AS MemberCodeID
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
			'' AS IDType,
			'' AS IDNo,
			'' AS MemberClubJson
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
		   tResult.IDType,
		   tResult.IDNo,
		   ISNULL(tResult.MemberClubJson, N'') AS MemberClubJson,
		   RecordCount
		FROM tResult,tCount
		  ORDER BY tResult.RowID
		  OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY;
	
END








GO
