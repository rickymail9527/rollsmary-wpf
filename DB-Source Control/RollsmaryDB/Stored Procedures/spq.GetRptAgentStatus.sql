SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptAgentStatus] (
	/*
		版面: 
	*/
	@pAgentCodeIn VARCHAR(14),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pFromDate datetime2(7),
	@pToDate datetime2(7),
	@pIncludeInactiveAccount AS			VARCHAR(1)
	)	
AS
BEGIN;

	SELECT masl.RowID AS RowID, 
		   masl.wAgentCodeIn AS wAgentCodeIn,
		   mt.wCName AS wAgentName,
		   mt.wAgentCode_Display AS wAgentCode_Display,	
		   masl.wCageCodeIn AS wCageCodeIn,
		   mc.wCName AS wCageName,
		   masl.wStatus AS wStatus,
		   masl.wStatus_org AS wStatus_org,
		   masl.wUpdBy AS wUpdBy,
		   mu.wCName AS wUpdByName,
		   masl.wUpdDt AS wUpdDt,
		   masl.wAuthBy		  
	FROM dbo.mAgentStatusLog masl 
	INNER JOIN dbo.mCage mc ON mc.RowID=masl.wCageCodeIn
	INNER JOIN dbo.mUsr mu ON mu.RowID = masl.wUpdBy
	INNER JOIN dbo.mAgent mt ON mt.RowID = masl.wAgentCodeIn
	WHERE (masl.wAgentCodeIn=@pAgentCodeIn OR @pAgentCodeIn='') AND (masl.wCompNo=@pCompNo OR @pCompNo=0) 
	AND (masl.wCageCodeIn=@pCageCodeIn OR @pCageCodeIn='') AND (masl.wUpdDt>@pFromDate OR @pFromDate IS NULL) AND (masl.wUpdDt<@pToDate OR @pToDate IS null)
	AND (mt.wStatus='A' OR @pIncludeInactiveAccount='Y')

	

END
GO
