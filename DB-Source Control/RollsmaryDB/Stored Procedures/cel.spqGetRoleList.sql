SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [cel].[spqGetRoleList]
(
    --2019-12-12,OP#35774,權限加停用,加wStatus字段
	-- exec cel.spqGetRoleList ''
	@pLineGrp		as nvarchar(10)
)
AS
BEGIN
	SET NOCOUNT ON
	Select r.wTitle as wRole, p.wCTitle as wPage, 
	  (CASE WHEN p.wAdd ='Y' or p.wUpd='Y' or p.wDel='Y' THEN 'Entry' ELSE '' END) as wType,
	   rp.wAdd as wAdd, rp.wUpd as wUpdate, rp.wDel as wDelete --p.wAdd, p.wUpd, p.wDel
	From mRole r
	inner join mRoleProg rp on rp.wRoleRid=r.RowID
	inner join mProg p on p.wProgCd=rp.wProgCd
	Where r.wLineGrp ='' And p.wInRoleDef='Y' AND r.wStatus = 'A'
	Order by r.wLineGrp, r.wRoleCd, p.wSort

END



GO
