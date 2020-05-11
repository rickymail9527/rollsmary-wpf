SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRoleList_ByCompNo]
/*
EXEC [spq].[GetRoleList_ByCompNo] 10,'','1000000001'
EXEC [spq].[GetRoleList_ByCompNo] 24,'Q','2400000001'
*/
	@pCompNo int = 0,
	@pLineGrp nvarchar(10),
	@pCageCodeIn VARCHAR(14) = ''
AS
	SET NOCOUNT ON;
	DECLARE @dUserGrp varchar(50);

	SELECT TOP 1
		@dUserGrp = wUserGrp
	FROM
		RollsMary.[dbo].[mCompany]
		INNER JOIN RollsMary.dbo.mCage AS mc ON mc.wCompNo = mCompany.wCompNo
	WHERE
		mc.wCompNo = @pCompNo
		AND (mc.wCageCodeIn = @pCageCodeIn);

	Select  r.RowID as wRoleRid, r.wCompNo, r.wCageCodeIn, r.wRoleCd, r.wTitle, r.wLineGrp, r.wCrtBy, r.wCrtDt, r.wUpdBy, r.wUpdDt,
			c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq, c.wUserGrp,
			p.wCName as wUpdCName, p.wName as wUpdEName 
	From RollsMary.dbo.mRole r
	Left Join RollsMary.dbo.mCompany c on c.wCompNo = r.wCompNo
	Left Join RollsMary.dbo.mUsr p on p.RowId = r.wUpdBy
	WHERE  c.wUserGrp = @dUserGrp AND ISNULL(r.wLineGrp,'') = @pLineGrp;

RETURN 0
GO
