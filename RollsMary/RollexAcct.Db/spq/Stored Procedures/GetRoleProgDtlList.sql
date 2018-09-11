CREATE PROCEDURE [spq].[GetRoleProgDtlList]
	@pRoleCd VARCHAR(15),
	@pProgCd  VARCHAR(15),
	@pType VARCHAR(20) 
AS
BEGIN	
	/*
	DECLARE  @rtn TABLE(
		RowID	BIGINT,
		wRoleCd	varchar(15),
		wProgCd	varchar(15),
		wType	varchar(20),
		wValue	nvarchar(2000),
		wUpdBy	bigint,
		wUpdDt	datetime2
	)
	SELECT * FROM @rtn 
	*/
	SELECT RowID ,
			wRoleCd ,
			wProgCd ,
			wType ,
			wValue ,
			wUpdBy ,
			wUpdDt
	FROM dbo.RollsMary_RoleProgDtl
	AS mr
	WHERE mr.wRoleCd = @pRoleCd AND
		  mr.wProgCd = @pProgCd AND
		 (mr.wType = @pType	OR mr.wType = '')
END