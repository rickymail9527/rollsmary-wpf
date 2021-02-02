SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [spq].[GetExcludeUser]
(						  
	@pExcludeUserRID BIGINT,
	@pUsrId VARCHAR(15),
	@pPageSize INT = 999,
	@pPageNum INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

	WITH tResult AS (
		SELECT eu.RowID,
			   eu.UserRID,
			   mu.wUsrId,
			   mu.wCName,
			   md.wCode AS wDeptCd,
			   md.wCName AS wDeptDesc,
			   eu.RecType,
			   eu.RecStatus,
			   eu.EffectiveDate,
			   eu.ExpiryDate,
			   eu.UpdBy,
			   mu2.wCName AS UpdByName,
			   eu.UpdDT,
			   eu.CrtBy,
			   eu.CrtTimestamp	
		FROM SUNERP.dbo.ExcludeUser eu INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID=eu.UserRID 
		LEFT JOIN RollsMary.dbo.mDepartment md ON md.wCode = mu.wDept AND md.wUserLineGrp = mu.wLineGrp 
		LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=eu.UpdBy 
		WHERE eu.RecStatus = 'A'
		AND (eu.UserRID=@pExcludeUserRID OR ISNULL(@pExcludeUserRID, 0) = 0)
		AND (mu.wUsrId=@pUsrId OR ISNULL(@pUsrId, '') = '')
	),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult, tCount
		  ORDER BY wUsrId
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;

END
GO
