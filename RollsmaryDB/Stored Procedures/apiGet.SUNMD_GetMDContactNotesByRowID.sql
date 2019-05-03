SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetMDContactNotesByRowID] (
/*
	exec [apiGet].[SUNMD_GetMDContactNotesByRowID] 10000000010000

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
			md.wContactRemark,
			md.wOnSiteContactBy,
			mu.wCName AS wOnSiteContactByCName,
			md.wFollowBy,
			mu2.wCName AS wFollowByCName,
			md.wUpdBy,
			mu3.wCName AS wUpdByCName,
			md.wUpdDt,
			md.wOnSiteRemark
		FROM dbo.eMDContactNotes AS md
		INNER JOIN dbo.eRollTran ert
			ON ert.wTranNo = md.wRollTranNo
		INNER JOIN cteRollingSum rd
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
			md.wContactRemark,
			md.wOnSiteContactBy,
			mu.wCName AS wOnSiteContactByCName,
			md.wFollowBy,
			mu2.wCName AS wFollowByCName,
			md.wUpdBy,
			mu3.wCName AS wUpdByCName,
			md.wUpdDt,
			md.wOnSiteRemark
		FROM dbo.eMDContactNotes AS md
		INNER JOIN dbo.eRollTran ert
			ON ert.wTranNo = md.wRollTranNo
		INNER JOIN cteRollingSum rd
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
		WHERE md.wRollTranNo = @pRollTranNo
	END
END










GO
