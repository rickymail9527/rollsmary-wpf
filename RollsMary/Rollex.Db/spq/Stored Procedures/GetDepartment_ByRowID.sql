CREATE PROCEDURE [spq].[GetDepartment_ByRowID](
	@pRowID BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT md.RowID, md.wCode, md.wCName, md.wEName, md.wDescr, md.wCreateDate, md.wActive, md.wUpdBy, md.wUpdDt, md.wUserLineGrp, md.wSeqNo
	FROM 
		dbo.mDepartment md
	WHERE 
		md.RowID = @pRowID 
END