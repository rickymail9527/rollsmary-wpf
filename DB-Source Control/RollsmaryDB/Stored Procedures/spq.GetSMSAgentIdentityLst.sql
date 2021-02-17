SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
    查數易 > 客戶分類
*/
CREATE PROCEDURE [spq].[GetSMSAgentIdentityLst] (
/*
	版面: 查數易 > 客戶分類
	Remark:
			exec [spq].[GetAgentIdentityLst] '1000010180' ,0
*/
    @pAgentCodeIn VARCHAR(14),
    @pDeptRid	   BIGINT
)
AS
--DECLARE @pAgentCodeIn VARCHAR(14) = '8000002208',
--    @pDeptRid	   BIGINT = 0
BEGIN
    SET NOCOUNT ON;

	/*
    SELECT
	   mai.wType,
	   mai.wValue,
	   mlu.wTitle
    FROM dbo.mAgentIdentity AS mai
    INNER JOIN dbo.mLookUp mlu ON 1 <> 1
	return
	--*/

	CREATE TABLE #sIdentityLst (
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wDeptRid BIGINT,
		wDept VARCHAR(30),
		wType VARCHAR(30),
		wValue VARCHAR(50),
		wCurDateTime DATETIME2(7),
		wUpdBy BIGINT,
		wUpdByCName NVARCHAR(30),
		wUpdDt DATETIME2(7),
		wRemark NVARCHAR(2000) 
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
	--AND mai.wType <> 'STAR' 
	AND mai.wType <> 'HEAD'

	IF EXISTS(SELECT * FROM dbo.mAgentExt WHERE wAgentCodeIn = @pAgentCodeIn AND wIsPatron = 'Y')
	BEGIN
		INSERT INTO #sIdentityLst
		SELECT 1, @pAgentCodeIn, md.RowID, 'DEVELOP', 'HEAD', 'Y', ae.wUpdDt, ae.wUpdBy, mu.wCName, ae.wUpdDt,''
		FROM dbo.mAgentExt ae
		INNER JOIN dbo.mUsr mu
		INNER JOIN dbo.mDepartment AS md ON md.wCode = 'DEVELOP'
		ON ae.wUpdBy = mu.RowID
		WHERE wAgentCodeIn = @pAgentCodeIn AND wIsPatron = 'Y' 
	END

	--IF EXISTS(SELECT * FROM dbo.mAgentExt WHERE wAgentCodeIn = @pAgentCodeIn AND wMarketLevelType = 'STAR')
	--BEGIN
	--	INSERT INTO #sIdentityLst
	--	SELECT 2, @pAgentCodeIn, md.RowID, 'DEVELOP', 'STAR', 'Y', ae.wUpdDt, ae.wUpdBy, mu.wCName, ae.wUpdDt,''
	--	FROM dbo.mAgentExt ae
	--	INNER JOIN dbo.mUsr mu
	--	INNER JOIN dbo.mDepartment AS md ON md.wCode = 'DEVELOP'
	--	ON ae.wUpdBy = mu.RowID
	--	WHERE wAgentCodeIn = @pAgentCodeIn AND wMarketLevelType = 'STAR' 
	--END

	;WITH cteIdentityLst AS (
		SELECT sil.wType, sil.wValue, mlu.wTitle
		FROM #sIdentityLst sil
		INNER JOIN dbo.mDepartment md ON md.RowID = sil.wDeptRid
		INNER JOIN dbo.mLookUp mlu ON mlu.wType = 'AG_ID_' + md.wCode AND mlu.wCode = sil.wType
		GROUP BY sil.wType, sil.wValue, mlu.wTitle
	)
	SELECT * FROM cteIdentityLst cil
	

	IF OBJECT_ID('tempdb..#sIdentityLst') IS NOT NULL
	DROP TABLE #sIdentityLst


END;





GO
