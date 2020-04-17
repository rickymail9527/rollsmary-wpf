SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetMDContactNotesByRowID] (
/*
	exec [apiGet].[SUNMD_GetMDContactNotesByRowID] 10000000010969,0
	
*/
	@pRollTranNo    VARCHAR(14),
	@pRowID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	IF (ISNULL(@pRowID, 0) <> 0)
	BEGIN 
		;WITH cteRollingSum
		AS (
			SELECT rd.wCompNo,
				rd.wTranNo,
				SUM(rd.wRollingHKD) AS wTotalRolling
			FROM dbo.eRollTranDtl rd
			WHERE wTranNo = @pRollTranNo
			GROUP BY rd.wCompNo,
				rd.wTranNo
			),
		cteWinLossSum
		AS (
			SELECT cwlt.wRollTranNo,
				SUM(cwlt.wWinLoss * wFxRate) AS wWinLoss
			FROM dbo.eCustWinLossTran cwlt
			GROUP BY wRollTranNo
			)
		SELECT 
			md.RowID,
			ert.wAgentCodeIn,
			md.wRollTranNo,
			ert.wInDateTime,
			ert.wOutDateTime,
			ert.wCompNo,
			c.wCName AS wCompCName,
			ert.wRollingKey,
			rd.wTotalRolling,
			ISNULL(wls.wWinLoss, 0) AS wWinLoss,

			md.wAgentType,
			md.wAuthIdentity,
			md.wContactRemark,
			md.wOnSiteContactBy,
			mu.wCName AS wOnSiteContactByCName,
			md.wFollowBy,
			mu2.wCName AS wFollowByCName,
			md.wUpdBy,
			mu3.wCName AS wUpdByCName,
			md.wUpdDt,
			md.wOnSiteRemark,
			md.wMDAgentType,
			ag.wNickName, 
			mdag.wAgentCodeIn AS wMDAgentCodeIn,
			mdag.wNickName AS wMDNickName

		FROM dbo.eMDContactNotes AS md
		INNER JOIN dbo.eRollTran ert
			ON ert.wTranNo = md.wRollTranNo
		LEFT JOIN cteRollingSum rd
			ON ert.wTranNo = rd.wTranNo
		LEFT JOIN cteWinLossSum wls
			ON wls.wRollTranNo = ert.wTranNo
		LEFT JOIN dbo.mCompany c
			ON c.wCompNo = ert.wCompNo
		LEFT OUTER JOIN dbo.mUsr mu
			ON mu.RowID = md.wOnSiteContactBy
		LEFT OUTER JOIN dbo.mUsr mu2
			ON mu2.RowID = md.wFollowBy
		LEFT OUTER JOIN dbo.mUsr mu3
			ON mu3.RowID = md.wUpdBy
		INNER JOIN mAgent ag
		ON ag.wAgentCodeIn = ert.wAgentCodeIn AND ag.wType = 'AGENT'
		LEFT JOIN mAgent mdag
		ON mdag.wUpLvlAgentCodeIn = ert.wAgentCodeIn AND mdag.wType = 'AUTH' AND mdag.wStatus = 'A' AND mdag.wAuthIdentity ='MDBOSS'
		WHERE md.RowID = @pRowID
		
	END
	ELSE
    BEGIN
		;WITH cteRollingSum
		AS (
			SELECT rd.wCompNo,
				rd.wTranNo,
				SUM(rd.wRollingHKD) AS wTotalRolling
			FROM dbo.eRollTranDtl rd
			GROUP BY rd.wCompNo,
				rd.wTranNo
			),
		cteWinLossSum
		AS (
			SELECT cwlt.wRollTranNo,
				SUM(cwlt.wWinLoss * wFxRate) AS wWinLoss
			FROM dbo.eCustWinLossTran cwlt
			GROUP BY wRollTranNo
			)
		SELECT 
			ISNULL(md.RowID,0) AS RowID,
			ert.wAgentCodeIn,
			ert.wTranNo as wRollTranNo,
			ert.wInDateTime,
			ert.wOutDateTime,
			ert.wCompNo,
			c.wCName AS wCompCName,
			ert.wRollingKey,
			rd.wTotalRolling,
			ISNULL(wls.wWinLoss, 0) AS wWinLoss,

			ISNULL(md.wAgentType,'') as wAgentType,
			ISNULL(md.wAuthIdentity,'') AS wAuthIdentity,
			ISNULL(md.wContactRemark,'') as wContactRemark,
			ISNULL(md.wOnSiteContactBy,0) as wOnSiteContactBy,
			ISNULL(mu.wCName,'') AS wOnSiteContactByCName,
			ISNULL(md.wFollowBy,0) as wFollowBy,
			ISNULL(mu2.wCName,'') AS wFollowByCName,
			ISNULL(md.wUpdBy,0) as wUpdBy,
			ISNULL(mu3.wCName,'') AS wUpdByCName,
			ISNULL(md.wUpdDt,'') as wUpdDt,
			ISNULL(md.wOnSiteRemark,'') as wOnSiteRemark,
			ISNULL(md.wMDAgentType,'') as wMDAgentType,
			ag.wNickName, 
			mdag.wAgentCodeIn AS wMDAgentCodeIn,
			mdag.wNickName AS wMDNickName

		FROM dbo.eRollTran ert
		LEFT JOIN dbo.eMDContactNotes AS md
			ON ert.wTranNo = md.wRollTranNo
		LEFT JOIN cteRollingSum rd
			ON ert.wTranNo = rd.wTranNo
		LEFT JOIN cteWinLossSum wls
			ON wls.wRollTranNo = ert.wTranNo
		LEFT JOIN dbo.mCompany c
			ON c.wCompNo = ert.wCompNo
		LEFT OUTER JOIN dbo.mUsr mu
			ON mu.RowID = md.wOnSiteContactBy
		LEFT OUTER JOIN dbo.mUsr mu2
			ON mu2.RowID = md.wFollowBy
		LEFT OUTER JOIN dbo.mUsr mu3
			ON mu3.RowID = md.wUpdBy
		INNER JOIN mAgent ag
		ON ag.wAgentCodeIn = ert.wAgentCodeIn AND ag.wType = 'AGENT'
		LEFT JOIN mAgent mdag
		ON mdag.wUpLvlAgentCodeIn = ert.wAgentCodeIn AND mdag.wType = 'AUTH' AND mdag.wStatus = 'A' AND mdag.wAuthIdentity ='MDBOSS'
		WHERE ert.wTranNo = @pRollTranNo
	END
END










GO
