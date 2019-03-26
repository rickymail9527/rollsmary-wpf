CREATE PROCEDURE [spq].[GetRptRoleProgDtlList]
	/*
	  會計-->票單查詢匯出報表用到，統一加Rpt
	*/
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
	FROM [RollsMary].dbo.mRoleProgDtl
	AS mr
	WHERE mr.wRoleCd = @pRoleCd AND
		  mr.wProgCd = @pProgCd AND
		 (mr.wType = @pType	OR mr.wType = '')
END
