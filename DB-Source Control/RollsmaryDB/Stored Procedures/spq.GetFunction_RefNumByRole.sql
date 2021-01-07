SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFunction_RefNumByRole]
(
/*取得權限Action引用的數量，因為要動態判斷數量，要Exclude當前正在修改的權限，頁面再根據是否Checked來增加數量1*/
	@pCompNo int = 10,
	@pCageCodeIn VARCHAR(14) = '',
	@pLineGrp nvarchar(10) = '',
	@pFunctionCd  VARCHAR(40) = '',
	@pExcludeRoleRid  BIGINT = NULL
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dUserGrp varchar(50);

	SELECT TOP 1
		@dUserGrp = wUserGrp
	FROM
		[dbo].[mCompany]
		INNER JOIN dbo.mCage AS mc ON mc.wCompNo = mCompany.wCompNo
	WHERE
		mc.wCompNo = @pCompNo
		AND mc.wCageCodeIn = @pCageCodeIn;

	SET @pFunctionCd = ISNULL(@pFunctionCd,'');
	IF ISNULL(@pExcludeRoleRid,-1) <= 0 
	BEGIN
		SET @pExcludeRoleRid = -1;
	END

	;WITH tResult AS(
		SELECT f.wFunctionCd, r.RowID, f.wParentCd
			FROM [dbo].[mRoleFunction] AS rf INNER JOIN 
					[dbo].[mFunction] AS f ON f.wFunctionCd = rf.wFunctionCd AND f.wActionType = rf.wActionType  LEFT JOIN 				
					[dbo].[mCompany] c ON c.wCompNo = rf.wCompNo INNER JOIN
					[dbo].[mRole] AS r ON r.RowID = rf.wRoleRid
			WHERE wUserGrp = @dUserGrp AND ISNULL(wLineGrp,'') = @pLineGrp AND 
				rf.wStatus = 'A' AND f.wStatus = 'A' AND (rf.wFunctionCd = @pFunctionCd OR @pFunctionCd = '') 	AND
				(@pExcludeRoleRid = -1 OR rf.wRoleRid <> @pExcludeRoleRid)
			GROUP BY f.wFunctionCd,r.RowID, f.wParentCd
		)
	SELECT wFunctionCd, wParentCd, COUNT(*) AS wRefNum FROM tResult
		GROUP BY wFunctionCd,wParentCd;			

END
GO
