SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFundInBPlayInfo] (
	/*
		Remark: R#56133,OP#25532,[UI] E城出碼電投部分 整個流程完成之後如果有B數單，需要 call api fundInBPlayInfo
		exec [spq].[GetFundInBPlayInfo]  10010303
	*/
	@pAdmissionID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT tt.AdmissionID, 
		   tt.Ratio AS BPlayRatio, 
		   ISNULL(MAX(IIF(ttpti.PlayType = 'BPLAY',ttpti.RefNo,'')),'') AS BPlayRefNo,
		   ISNULL(MAX(IIF(ttpti.PlayType = 'OPERATE',ttpti.RefNo,'')),'') AS OperateRefNo
	FROM dbo.TelebetTran tt
	LEFT JOIN dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID
	WHERE tt.AdmissionID = @pAdmissionID
	GROUP BY tt.AdmissionID, tt.Ratio
END
GO
