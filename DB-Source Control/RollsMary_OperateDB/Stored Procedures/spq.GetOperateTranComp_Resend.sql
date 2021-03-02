SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranComp_Resend](
/*
	版面:	運營管理Dlt->SMS重發 ; 營運管理-> SMS重發
	Remark  獲取修改佔成有change的公司
	spq.GetOperateTranComp_Resend 'yta100588',1,1
*/

	@pRefNo			VARCHAR(20),
	@pSeqNo			INT ,
	@pSectionNo		INT 
)
AS
BEGIN

	SET NOCOUNT ON;

	DECLARE @sLastSectionNo INT ,
			@sCurSectionNo INT, 
			@sOperateTranDtlRID BIGINT;

	SET @sCurSectionNo = @pSectionNo; 
	SET @sLastSectionNo = @pSectionNo - 1; 

	SELECT @sOperateTranDtlRID = dtl.RowID 
		FROM dbo.eOperateTran AS ot 
		LEFT JOIN dbo.eOperateTranDtl  AS dtl ON ot.RowID =dtl.wOperateTranRID
	WHERE wRefNo = @pRefNo AND dtl.wSeqNo = @pSeqNo


	;WITH cteLastTranComp AS (
		SELECT wOperateCompRID,wSectionNo,wRatio,wCommRate 
		FROM dbo.eOperateTranComp 
		WHERE wOperateTranDtlRID = @sOperateTranDtlRID AND wSectionNo = @sLastSectionNo

	)
	, cteCurrTranComp AS (
		SELECT wOperateCompRID,wSectionNo,wRatio,wCommRate 
		FROM dbo.eOperateTranComp 
		WHERE wOperateTranDtlRID = @sOperateTranDtlRID AND wSectionNo = @sCurSectionNo
	)

	SELECT ctc.wOperateCompRID AS wOperateCompRID
		FROM cteLastTranComp AS ltc
		RIGHT OUTER JOIN cteCurrTranComp AS ctc ON ltc.wOperateCompRID = ctc.wOperateCompRID
	WHERE  ISNULL(ltc.wRatio,0) <> ISNULL(ctc.wRatio,0) 


END
GO
