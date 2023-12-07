SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignGameSite]
(
	@pRowId		bigint
)
AS
BEGIN
	SET @pRowId = ISNULL(@pRowId, 0);

	SELECT fg.RowID,l2.wTitle AS wGameSiteCName,l2.wDescr AS wGameSiteEName, fg.wMinBet, fg.wMaxBet, fg.wGameSiteCode,fg.wRemark,fg.wStatus,fg.wCreateDateTime,fg.wTerminatedDateTime
		,fg.wCapitalFxRate,fg.wCapitalFxRateDiv,fg.wCustFxRate,fg.wCustFxRateDiv,fg.wCurrCode, fg.wUpdBy, fg.wUpdDt
	FROM mForeignGameSite AS fg
		 LEFT JOIN mLookup l2 ON fg.wGameSiteCode = l2.wCode
	WHERE l2.wType = 'F_GAMESITE' AND (fg.RowID = @pRowId OR @pRowId = 0)
	ORDER BY l2.wTitle;
END

GO
