SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
    查數易 > 客戶分類
*/
CREATE PROCEDURE [spq].[GetAgentIdentityLst] (
/*
	版面: 查數易 > 客戶分類
	Remark:
			exec [spq].[GetAgentIdentityLst] '1000010180' ,0
*/
    @pAgentCodeIn VARCHAR(14),
    @pDeptRid	   BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

	/*
    SELECT
	   mai.RowID,
	   mai.wAgentCodeIn,
	   mai.wDeptRid,
	   md.wCode AS wDept,
	   mai.wType,
	   mai.wValue,
	   mai.wCurDateTime,
	   mai.wUpdBy,
	   mu.wCName AS wUpdByCName,
	   mai.wUpdDt,
	   mai.wRemark
    FROM dbo.mAgentIdentity AS mai
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = mai.wUpdBy
    LEFT JOIN dbo.mDepartment AS md ON md.RowID = mai.wDeptRid
    WHERE (ISNULL(@pDeptRid , 0) = 0 OR mai.wDeptRid = @pDeptRid) AND mai.wAgentCodeIn = @pAgentCodeIn
    AND mai.wValue <> 'N';
	*/

	CREATE TABLE #sIdentityLst (
		RowID BIGINT NOT NULL ,
		wAgentCodeIn VARCHAR(14) NOT NULL,
		wDeptRid BIGINT NOT NULL,
		wDept VARCHAR(30) NOT NULL,
		wType VARCHAR(30) NOT NULL,
		wValue VARCHAR(50) NOT NULL,
		wCurDateTime DATETIME2 NOT NULL,
		wUpdBy BIGINT NOT NULL,
		wUpdByCName NVARCHAR(30) NOT NULL,
		wUpdDt DATETIME2 NOT NULL,
		wRemark NVARCHAR(2000)  NULL
		);

	INSERT INTO #sIdentityLst
    SELECT
	   mai.RowID,
	   mai.wAgentCodeIn,
	   mai.wDeptRid,
	   md.wCode AS wDept,
	   mai.wType,
	   mai.wValue,
	   mai.wCurDateTime,
	   mai.wUpdBy,
	   mu.wCName AS wUpdByCName,
	   mai.wUpdDt,
	   mai.wRemark
    FROM dbo.mAgentIdentity AS mai
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = mai.wUpdBy
    LEFT JOIN dbo.mDepartment AS md ON md.RowID = mai.wDeptRid
    WHERE (ISNULL(@pDeptRid , 0) = 0 OR mai.wDeptRid = @pDeptRid) AND mai.wAgentCodeIn = @pAgentCodeIn
    AND mai.wValue <> 'N'
	AND mai.wType <> 'STAR' 
	AND mai.wType <> 'HEAD'

	IF EXISTS(SELECT * FROM dbo.mAgentExt WHERE wAgentCodeIn = @pAgentCodeIn AND wIsPatron = 'Y')
	BEGIN
		INSERT INTO #sIdentityLst
		SELECT 1, @pAgentCodeIn, 22, 'DEVELOP', 'HEAD', 'Y', ae.wUpdDt, ae.wUpdBy, mu.wCName, ae.wUpdDt,''
		FROM dbo.mAgentExt ae
		INNER JOIN dbo.mUsr mu
		ON ae.wUpdBy = mu.RowID
		WHERE wAgentCodeIn = @pAgentCodeIn AND wIsPatron = 'Y' 
	END

	IF EXISTS(SELECT * FROM dbo.mAgentExt WHERE wAgentCodeIn = @pAgentCodeIn AND wMarketLevelType = 'STAR')
	BEGIN
		INSERT INTO #sIdentityLst
		SELECT 2, @pAgentCodeIn, 22, 'DEVELOP', 'STAR', 'Y', ae.wUpdDt, ae.wUpdBy, mu.wCName, ae.wUpdDt,''
		FROM dbo.mAgentExt ae
		INNER JOIN dbo.mUsr mu
		ON ae.wUpdBy = mu.RowID
		WHERE wAgentCodeIn = @pAgentCodeIn AND wMarketLevelType = 'STAR' 
	END

	SELECT * FROM #sIdentityLst;
		IF OBJECT_ID('tempdb..#sIdentityLst') IS NOT NULL
		DROP TABLE #sIdentityLst


END;



GO
