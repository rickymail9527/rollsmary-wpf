--spqGetVwVouDtl
CREATE PROCEDURE [spq].[GetRptVouDtl]
(
  @_accCode AS varchar(25),
  @pCompNo AS int,
  @pDeptCode  AS varchar(25),	
  @pYearMth AS nvarchar(6),
  @pLocationGrp AS nvarchar(15),
  @_vouId AS int,
  @pPageNum AS INT = 1,
  @pPageSize AS INT = 20	
)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData AS(
	SELECT *
	FROM vwVouDtl AS w
	WHERE(@_accCode = '' OR w.wAcctCode = @_accCode) AND 
			(w.wCompNo = @pCompNo OR @pCompNo = -1) AND
			(w.wDeptCode = @pDeptCode OR @pDeptCode = 'Empty')AND
			(w.wVouId = @_vouId OR @_vouId=-1)AND
			(w.wVouYearMth	= @pYearMth OR @pYearMth = '')AND
			( w.wLocationGrp = @pLocationGrp OR @pLocationGrp = '') 
	),cteCnt AS(
		SELECT COUNT(*) AS wCnt FROM cteData
	)
	SELECT cteData.*,
		   cteData.*
	FROM cteData,cteCnt
	ORDER BY cteData.RowID
	OFFSET @pPageSize * (@pPageNum-1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY;			 
END