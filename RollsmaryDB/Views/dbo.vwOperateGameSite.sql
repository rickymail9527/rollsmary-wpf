SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwOperateGameSite]
AS


SELECT
	lu.RowID, lu.wType, lu.wCode, lu.wSeqNo, lu.wTitle, lu.wDescr, lu.wActive, lu.wUpdBy, lu.wUpdDt, lu.wUserLineGrp, wParentCode,
	wHaveStaff = ISNULL(c.wHavePlaceStaff, 0)
FROM
	mLookUp lu WITH (NOLOCK)
LEFT JOIN
	mCompany c WITH (NOLOCK) ON lu.wCode = c.wCompNo AND c.wStatus = 'A'
WHERE
	wType = 'OPERATESITE'
AND
	lu.wActive = 'Y'





GO
