SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCenterSourceHistory]
	/*
		版面:一條龍管理 --> 一條龍管理修改
	*/
		@pBatchGuid AS VARCHAR(30),
		@pGuid AS VARCHAR(30) ='',
		@pRefNo AS VARCHAR(30)='',
		@pStatus AS char(1)='',
		@pType AS VARCHAR(10)=''
	
	--exec [spq].[GetRollingCenterSourceHistory] '20180517160341687_1000_CRL','','','',''
AS
	SET NOCOUNT ON;
	WITH cteRoll AS ( 
		SELECT rcd.*,
			a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentCName
		FROM  eRollingCentre rc
		INNER JOIN eRollingCentreDtl rcd
		ON rc.wBatchGuid = rcd.wBatchGuid
		LEFT JOIN mAgent a
		ON a.wAgentCodeIn = rc.wAgentCodeIn 
		WHERE 
		rcd.wType <> 'ROLLING' 
		AND (rcd.wStatus = @pStatus OR isnull(@pStatus, ' ') = ' ')
		AND (rcd.wType = @pType OR isnull(@pType,'') = '')
		AND (rcd.wGuid = @pGuid OR isnull(@pGuid,'') = '')
		AND (rcd.wRefNo = @pRefNo OR isnull(@pRefNo,'') = '')
		AND rcd.wBatchGuid = @pBatchGuid 
		),
		cteIOUR AS (
		SELECT iou.wRefNo, iou.wCurrCode, iou.wTotSetAmt, 
			CASE WHEN iou.wTotSetAmt = iou.wAmount THEN 'C'
			 WHEN iou.wTotSetAmt > 0 THEN 'Y'
			 ELSE 'N' END AS wIsReturn
		FROM cteRoll cr
		INNER JOIN eIOUTran iou
		ON cr.wRefNo = iou.wRefNo AND cr.wType = 'EIOU'
		where iou.wTranType in( 'IO','SO','CIO')
		)
		SELECT cr.* , ir.wIsReturn, ISNULL(ir.wTotSetAmt,0) AS wTotSetAmt
		FROM cteRoll cr
		LEFT JOIN cteIOUR ir
		ON cr.wRefNo = ir.wRefNo



		
		
		


		
		
		
		




	
GO
