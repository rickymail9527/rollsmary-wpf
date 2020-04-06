SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetUserFollowedAgentCodeIns] (@pUserID BIGINT)
RETURNS @sAllowedAgentList TABLE (
    wAgentCodeIn   VARCHAR(14)
)
AS
BEGIN
	INSERT INTO
		@sAllowedAgentList
	SELECT DISTINCT maf.wAgentCodeIn 
	   FROM [RollsMary].[dbo].[mAgentFollow] AS maf
	   
	   INNER JOIN [RollsMary].[dbo].[mAgentFollowDtl] AS mafd
	   ON mafd.wAgentFollowRid = maf.RowID
	   
	   LEFT JOIN [RollsMary].[dbo].[mUsr] AS mu ON mu.RowID = mafd.wUsrRid
	   WHERE maf.wStatus = 'A' AND ISNULL(maf.wYearMth, '') = ''
	   AND mafd.wStatus = 'A' AND ISNULL(mafd.wYearMth, '') = ''
	   AND mu.wUsrId = @pUserID

    RETURN;
END;




GO
