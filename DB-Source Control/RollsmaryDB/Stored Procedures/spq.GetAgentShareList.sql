SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentShareList] (
	@pShowDirectDownLine VARCHAR(14) = 'N',
	@pShowAllDownLine VARCHAR(14) = 'N'

	/*
		exec [spq].[GetAgentShareList] 'N', 'N'
	*/
)
AS
BEGIN
	DECLARE @sShareHolderList TABLE (
		wAgentCodeIn VARCHAR(14)
	)

	INSERT INTO @sShareHolderList(
	    wAgentCodeIn
	)
	SELECT mab.wAgentCodeIn
	FROM dbo.mAgentBal mab
	WHERE (mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0 )
	GROUP BY mab.wAgentCodeIn

	IF (@pShowDirectDownLine = 'N' AND @pShowAllDownLine = 'N')
	BEGIN
		SELECT sshl.wAgentCodeIn FROM @sShareHolderList sshl
	END

	IF (@pShowDirectDownLine = 'Y' AND @pShowAllDownLine = 'N')
	BEGIN
		SELECT ma.wAgentCodeIn 
		FROM @sShareHolderList sshl
		INNER JOIN dbo.mAgent ma
			ON ma.wUpLvlAgentCodeIn = sshl.wAgentCodeIn
		WHERE ma.wStatus != 'T'
			AND ma.wType = 'AGENT'
		GROUP BY ma.wAgentCodeIn
	END

	IF (@pShowAllDownLine = 'Y')
	BEGIN
		SELECT mal.wAgentCodeIn 
		FROM @sShareHolderList sshl
		INNER JOIN dbo.mAgentLevel mal
			ON mal.wLvlAgentCodeIn = sshl.wAgentCodeIn
			AND mal.wExpireYearMth = ''
		GROUP BY mal.wAgentCodeIn 
	END
END

GO
