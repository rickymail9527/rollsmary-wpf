SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetTranPlayTypeInfoByTelebetTranDtlRID]
(
/*

		版面: E城出碼確認-->B數管理 Save
		Remark: 
		exec [spq].[GetTelebetTranPlayTypeInfoByTelebetTranDtlRID] 33000000010002
*/
	@pTelebetTranDtlRID	BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

	;WITH cteBPlayRefNo AS(
		SELECT ttpti.AdmissionID, ttpti.RefNo AS BPlayRefNo, SUM(ebpta.wRatio) AS BPlayRatio
		FROM dbo.TelebetTranDtl ttd WITH(NOLOCK)
		INNER JOIN dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK) ON ttpti.AdmissionID = ttd.AdmissionID
		INNER JOIN RollsMary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
		INNER JOIN RollsMary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID --偷食的話，也需要update到TelebetTran
		WHERE ttd.RowID = @pTelebetTranDtlRID AND 
			  ttpti.PlayType = 'BPLAY' AND 
			  ttpti.RefNo <> '' 
		GROUP BY ttpti.AdmissionID, ttpti.RefNo
	)
	SELECT ttd.AdmissionID, ttpti.RowID, ttpti.PlayType, ttpti.RefNo, cbprn.BPlayRatio, tt.Ratio
	FROM dbo.TelebetTranDtl ttd WITH(NOLOCK)
	INNER JOIN dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = ttd.AdmissionID
	LEFT JOIN dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK) ON ttpti.AdmissionID = tt.AdmissionID
	LEFT JOIN cteBPlayRefNo cbprn ON cbprn.AdmissionID = ttpti.AdmissionID AND ttpti.PlayType = 'BPLAY' AND ttpti.RefNo = cbprn.BPlayRefNo
	WHERE ttd.RowID = @pTelebetTranDtlRID
END;
GO
