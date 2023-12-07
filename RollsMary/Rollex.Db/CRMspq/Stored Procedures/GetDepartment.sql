CREATE PROCEDURE [CRMspq].[GetDepartment]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT RowID, wCode, wCName, wEName, wDescr, wCreateDate, wUserLineGrp, wSeqNo 
	FROM dbo.mDepartment md WHERE md.wActive = 'A'
END