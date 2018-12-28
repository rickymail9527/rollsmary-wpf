SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--exec [spq].[GetRollingCenterLst] null,10,'1000000001','20171123','20180417','','',20,1
CREATE PROCEDURE [spq].[GetRollingCenterLst]
	/*
		版面:一條龍管理 
	*/
	@pAgentCodeIn AS VARCHAR(14) = NULL,
	@pCompNo AS INT,
	@pCageCodeIn AS VARCHAR(14),
	@pStartDate AS DATETIME2,
	@pEndDate AS DATETIME2,
	@pRefNo AS VARCHAR(50),
	@pStatus AS CHAR(1),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	
	
AS
	SET NOCOUNT ON;
	WITH cteData
	AS (
		SELECT DISTINCT rc.RowId, rc.wBatchGuid, rc.wSystage, rc.wStatus,
			rcd.wCompNo, rcd.wCageCodeIn, rcd.wCurDateTime, --rcd.wRefNo, 
			rc.wAgentCodeIn, 
			a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentCName, cg.wCName AS wCageCName
		FROM eRollingCentre rc
		INNER JOIN eRollingCentreDtl rcd
		ON rc.wBatchGuid = rcd.wBatchGuid
		LEFT JOIN mAgent a
		ON a.wAgentCodeIn = rc.wAgentCodeIn
		LEFT JOIN mCage cg
		ON cg.wCageCodeIn = rcd.wCageCodeIn
		WHERE (rc.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') ='')
		AND (rcd.wCurDateTime >= @pStartDate OR @pStartDate IS NULL)
		AND (rcd.wCurDateTime  < DATEADD(DAY, 1, @pEndDate) OR @pStartDate IS NULL)
		AND (rcd.wCompNo = @pCompNo OR @pCompNo = 0)
		AND (rcd.wCageCodeIn = @pCageCodeIn OR ISNULL(@pCageCodeIn, '') ='')
		AND (rcd.wRefNo = @pRefNo OR ISNULL(@pRefNo, '') ='')
		AND (rc.wStatus = @pStatus OR ISNULL(@pStatus, ' ') =' ')
		)
		,cteCnt
		AS (
			SELECT count(1) AS wRecordCount
			FROM cteData cd
			)
			SELECT cd.*, wRecordCount
			FROM cteData cd
				,cteCnt cc
			ORDER BY wCurDateTime DESC

	

GO
