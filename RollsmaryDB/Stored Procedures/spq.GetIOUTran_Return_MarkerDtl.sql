SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTran_Return_MarkerDtl]
/*貸款管理-->MarkerDtl-->還款記錄 */
	@pTranType	VARCHAR(5) = 'R', --default = 'R'
	@pRefNo		VARCHAR(15),
	@pLineGrp	NVARCHAR(10),
	@pMsg		NVARCHAR(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET @pMsg = 'OK';
	--wAmount , wCurDateTime, wRemark, wUserName
	WITH cteAllIOUTran AS (
		  SELECT RowID,wAmount,wPenaltyRtnAmount,wReturnType, wCurDateTime,wBorrower, wRemark, wCompNo, wCurrCode, 
		  wIsVoid, wGuid, wAgentCodeIn, wUpdBy, wRefNo, wTranType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID,wAmount,wPenaltyRtnAmount,wReturnType, wCurDateTime,wBorrower, wRemark, wCompNo, wCurrCode, 
		  wIsVoid, wGuid, wAgentCodeIn, wUpdBy, wRefNo, wTranType FROM arch.vwIOUTran AS vit
	)
	SELECT iou.RowID,iou.wAmount,iou.wPenaltyRtnAmount,iou.wReturnType, iou.wCurDateTime,iou.wBorrower, iou.wRemark, m.wCName AS wCompCName,  u.wCName AS wUserName, 
		m.wCName AS wCompCName,  iou.wCompNo, iou.wCurrCode, ISNULL(iou.wIsVoid, 'N') AS wIsVoid, iou.wGuid
		FROM cteAllIOUTran AS iou INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN		
			dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID   LEFT OUTER JOIN
			dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo
		WHERE iou.wTranType LIKE  +'%'+@pTranType AND iou.wRefNo = @pRefNo AND
			 (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) ;

END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH



GO
