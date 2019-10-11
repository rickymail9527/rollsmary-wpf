SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignGameSiteLst]
	@pCurrCode		AS varchar(3),
	@pGameSiteCode	AS varchar(5),
	@pPageNum		AS int,
	@pPageSize		AS int
AS
BEGIN
	;WITH tResult AS (
		SELECT fg.RowID,l2.wTitle AS wGameSiteCName,l2.wDescr AS wGameSiteEName, fg.wMinBet, fg.wMaxBet, l2.wSeqNo,l2.wParentCode,l2.wActive, 
		   fg.wGameSiteCode,fg.wRemark,fg.wStatus,fg.wCreateDateTime,fg.wTerminatedDateTime,fg.wCapitalFxRate,fg.wCapitalFxRateDiv,fg.wCustFxRate,fg.wCustFxRateDiv,
		   p.wCName, fg.wCurrCode, fg.wUpdBy,fg.wUpdDt
		FROM mForeignGameSite fg
			 LEFT JOIN mLookup l2 ON fg.wGameSiteCode = l2.wCode
			 LEFT JOIN mCurrency m ON fg.wCurrCode = m.wCurrCode
			 LEFT JOIN mUsr p ON p.RowId = fg.wUpdBy
		WHERE l2.wType = 'F_GAMESITE' 
			AND (ISNULL(@pCurrCode,'')='' OR fg.wCurrCode = @pCurrCode)
			AND (ISNULL(@pGameSiteCode,'')='' OR fg.wGameSiteCode = @pGameSiteCode)
	), tCount AS (
		SELECT wCnt = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wCnt
		FROM tResult,tCount
		  ORDER BY RowID
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
	
END
GO
