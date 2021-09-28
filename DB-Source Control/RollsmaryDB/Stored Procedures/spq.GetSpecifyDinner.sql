SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSpecifyDinner]
(
	@pAgentCodeIn AS varchar(14),
	@pPageNum INT = 1,
    @pPageSize INT = 999 
)
AS
BEGIN
/*
select * from musr
select * from eSpecifyDinner

  exec [spq].[GetSpecifyDinner] '1000010180'
  exec [spq].[GetSpecifyDinner] '1000049270'

*/
	SET NOCOUNT ON;
	IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	SET @pPageNum = ISNULL(@pPageNum,1);
	SET @pPageSize = ISNULL(@pPageSize,99);

	WITH cteData AS
    (
	SELECT TOP 1 d.RowID ,
       d.wAgentCodeIn ,
       d.wTheme ,
       d.wRemark ,
       d.wStatus ,
       d.wCurDateTime ,
       d.wUpdBy ,
       d.wUpdDt ,
	   u.wCName AS wUpdByCName
	   FROM dbo.eSpecifyDinner d LEFT JOIN musr u ON d.wUpdBy = u.RowID
	   WHERE d.wStatus = 'O' 
	   AND (ISNULL(@pAgentCodeIn,'') = '' OR d.wAgentCodeIn = @pAgentCodeIn)
	   ORDER by d.wUpdDt desc
	   ),
	cteCount AS
    (
	   SELECT wRecordCount = COUNT(*)FROM cteData
    )
	 SELECT
	   d.*,
	   c.wRecordCount
    FROM cteData d,
	    cteCount c
	ORDER BY
		d.wUpdDt DESC
   OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS FETCH NEXT @pPageSize ROWS ONLY
	OPTION  ( RECOMPILE );


END
GO
