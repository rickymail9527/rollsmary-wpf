SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentRemarkHisForAgentSummay] (
	@pUserRid BIGINT,
	@pAgentCodeIn VARCHAR(14),
	@pCompNo INT,
	@pForFunc VARCHAR(200),
	@pLocation NVARCHAR(200)
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sLineGrp NVARCHAR(10),
		@sDept VARCHAR(15)

	SELECT TOP 1 @sLineGrp = wLineGrp,
		@sDept = ISNULL(wDept, '')
	FROM dbo.mUsr mu
	WHERE RowID = @pUserRid;;

	WITH vwView
	AS (
		SELECT arh.RowID,
			arh.wCompNo,
			arh.wCageCodeIn,
			arh.wAgentCodeIn,
			arh.wCurDateTime,
			arh.wForCompNo,
			arh.wRemark,
			arh.wLocation,
			arh.wImportance,
			arh.wExpireDatetime,
			arh.wCrtBy,
			arh.wUserLineGrp,
			arh.wType,
			arh.wUpdBy,
			arh.wUpdDt,
			arh.wCrtDept,
			arh.wForFunction,
			c.wCName AS wForCompCName,
			a.wAgentCode,
			a.wCName AS wAgentCName,
			uc.wCName AS wCrtByCName,
			uu.wCName AS wUpdByCName,
			uc.wUsrId,
			md.wCName AS wDeptDesc,
			a.wLineGrp,
			a.wAgentCode_Display
		FROM dbo.mAgentRemarkHis AS arh
		LEFT JOIN mCompany AS c
			ON arh.wForCompNo = c.wCompNo
		LEFT JOIN mAgent AS a
			ON arh.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN dbo.mUsr AS uc
			ON arh.wCrtBy = uc.RowID
		LEFT JOIN dbo.mUsr AS uu
			ON arh.wUpdBy = uu.RowID
		--LEFT JOIN mLookUp lu
		--	ON lu.wCode = uu.wDept
		--		AND lu.wUserLineGrp = uu.wLineGrp
		--		AND lu.wType = 'DEPT'
		LEFT JOIN dbo.mDepartment md
			ON md.wCode = uu.wDept
				AND md.wUserLineGrp = uu.wLineGrp
		)
	SELECT COUNT(RowID) OVER () AS wCnt,
		RowID,
		wCompNo,
		wCageCodeIn,
		wAgentCodeIn,
		wCurDateTime,
		wForCompNo,
		wRemark,
		wLocation,
		wImportance,
		wExpireDatetime,
		wCrtBy,
		wUserLineGrp,
		wType,
		wUpdBy,
		wUpdDt,
		wCrtDept,
		wForCompCName,
		wAgentCode,
		wAgentCName,
		wCrtByCName,
		wUpdByCName,
		wUsrId,
		wLineGrp,
		wAgentCode_Display,
		wForFunction,
		wDeptDesc,
		ISNULL(wForCompCName, N'集團') AS wForCompCNameForDG
	FROM vwView
	WHERE (
			wExpireDatetime IS NULL
			OR wExpireDatetime >= GETDATE()
			)
		AND (
			wLocation = ''
			OR (
				wLocation LIKE '%' + @sDept + '%'
				AND (
					ISNULL(@pLocation, '') = ''
					OR [dbo].[fnIsForLocationExist](@pLocation, wLocation) > 0
					)
				)
			)
		--AND (
		--	wForCompNo IS NULL
		--	OR wForCompNo = @pCompNo
		--	)
		AND (wAgentCodeIn = @pAgentCodeIn)
		AND (
			ISNULL(@pForFunc, '') = ''
			OR [dbo].[fnIsForFuncExist](@pForFunc, wForFunction) > 0
			)
	ORDER BY wImportance DESC,
		wCurDateTime DESC
END
GO
