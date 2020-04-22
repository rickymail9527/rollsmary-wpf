SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTran_Return]
/*貸款管理-->還款記錄 */
	@pTranType	VARCHAR(5) = 'R', --default = 'R'
	@pRefNo		VARCHAR(15),
	@pLineGrp	NVARCHAR(10),
	@pMsg		NVARCHAR(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET @pMsg = 'OK';
	--wAmount , wCurDateTime, wRemark, wUserName
	SET @pLineGrp = ISNULL(@pLineGrp,'');

	WITH cteAllIOUTran AS (
		  SELECT wAmount, wCurDateTime, wRemark, wSysRemark, wAgentCodeIn, wUpdBy, wTranType, wRefNo FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAmount, wCurDateTime, wRemark, wSysRemark, wAgentCodeIn, wUpdBy, wTranType, wRefNo FROM arch.vwIOUTran AS vit
	)
	SELECT iou.wAmount, iou.wCurDateTime, iou.wRemark, u.wCName AS wUserName,iou.wSysRemark
		FROM cteAllIOUTran AS iou INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN		
			 dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID
		WHERE iou.wTranType LIKE  +'%'+@pTranType AND iou.wRefNo = @pRefNo AND
			 (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp);

END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH
GO
