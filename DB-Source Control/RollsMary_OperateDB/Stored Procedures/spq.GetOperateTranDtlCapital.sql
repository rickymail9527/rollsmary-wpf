SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranDtlCapital](
/*
	版面:	運營管理Dlt->SMS重發 ; 營運管理-> SMS重發
	Remark 
	exec spq.GetOperateTranDtlCapital 80354,''
*/
	@pOperateTranDtlRID		AS  BIGINT ,
	@pRefNo					AS  VARCHAR(20)
)
AS
BEGIN
		SET NOCOUNT ON;

		
		SELECT ca.wOperateTranDtlRID,ot.wRefNo,dtl.wAgentCodeIn,ca.wSeqNo,ca.wSectionNo,dtl.wLastSectionNo,ca.wType,ca.wStep,dtl.wStatusOperate AS wLastSectionStatusOperate,dtl.wStatusPlace AS wLastSectionStatusPlace,
				lastDtl.RowID AS wLastOperateTranDtlRID,lastDtl.wSeqNo AS wLastSeqNo,lastDtl.wLastSectionNo AS wLastSectionNoOfLastSeq,lastDtl.wStatusOperate AS wLastSeqStatusOperate,lastDtl.wStatusPlace AS wLastSeqStatusPlace
			FROM dbo.eOperateTranDtlCapital AS ca 
			LEFT JOIN dbo.eOperateTranDtl AS dtl ON ca.wOperateTranDtlRID = dtl.RowID 
			LEFT JOIN dbo.eOperateTran AS ot ON dtl.wOperateTranRID = ot.RowID 
			LEFT JOIN dbo.eOperateTranDtl AS lastDtl ON ot.RowID = lastDtl.wOperateTranRID AND ot.wLastSeqNo = lastDtl.wSeqNo
		WHERE  dtl.wStatusOperate <> 9	AND   lastdtl.wStatusOperate <> 9 AND			 
			  (ISNULL(@pRefNo,'') = '' OR  ot.wRefNo = @pRefNo) AND 
			  (ISNULL(@pOperateTranDtlRID,0) = 0 OR ca.wOperateTranDtlRID = @pOperateTranDtlRID)
		  

END


GO
