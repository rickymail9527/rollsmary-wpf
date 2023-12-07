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


	DECLARE @sIdentityLst AS TABLE (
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
		wRemark NVARCHAR(2000)  NULL,
		wAuthBy BIGINT ,
		wAuthByCName NVARCHAR(30) NOT NULL
		)

	INSERT INTO @sIdentityLst
    SELECT
	   mai.RowID,
	   mai.wAgentCodeIn,
	   mai.wDeptRid,
	   md.wCode AS wDept,
	   mai.wType,
	   mai.wValue,
	   mai.wCurDateTime,
	   mai.wUpdBy,
	   ISNULL(mu.wCName,'') AS wUpdByCName,
	   mai.wUpdDt,
	   mai.wRemark,
	   ISNULL(mai.wAuthBy,0) AS wAuthBy,
	   ISNULL(ma.wCName,'') AS wAuthByCName
    FROM dbo.mAgentIdentity AS mai
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = mai.wUpdBy
    LEFT JOIN dbo.mDepartment AS md ON md.RowID = mai.wDeptRid
	LEFT JOIN dbo.mUsr AS ma ON ma.RowID = mai.wAuthBy
    WHERE (ISNULL(@pDeptRid , 0) = 0 OR mai.wDeptRid = @pDeptRid OR mai.wType = 'HIGHLY_VALUED') AND mai.wAgentCodeIn = @pAgentCodeIn
    AND mai.wValue <> 'N'
	AND mai.wType <> 'HEAD'
	AND mai.wDeptRid <> 0

	SELECT * FROM @sIdentityLst;



END;





GO
