SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


--exec [spq].[GetRollingCentreAgentInfo] 0,'1000048719','','','','O'
CREATE PROCEDURE [spq].[GetRollingCentreAgentInfo] 
	/*
		版面:一條龍管理修改
	*/
	@pCompNo AS INT = 0,
	@pAgentCodeIn AS VARCHAR(14) ='',
	@pBatchGuid AS VARCHAR(30)='',
	@pRefNo AS VARCHAR(30)='',
	@pType AS VARCHAR(30)='',
	@pStatus AS CHAR(1)=''
	
AS
	BEGIN
	SET NOCOUNT ON;
	Declare @RefAgentCodeIn VARCHAR(14);

	SELECT TOP 1 @RefAgentCodeIn = wAgentCodeIn 
		FROM eRollingCentre rc
		INNER JOIN eRollingCentreDtl rcd
		ON rc.wBatchGuid = rcd.wBatchGuid
		WHERE rc.wRefNo = @pRefNo AND ISNULL(@pRefNo,'') <> '' 


	;WITH cteRollCent AS ( 
			SELECT  rc.RowID, rc.wAgentCodeIn, rc.wBatchGuid, rc.wChipCode, rc.wCurrCode, rc.wSettleCurrCode, rc.wIsSkipNation,
				rc.wRateType, rc.wStatus, rc.wSystage ,min(rcd.wCurDateTime) AS wCurDateTime 
			FROM eRollingCentre rc
			INNER JOIN eRollingCentreDtl rcd	
			ON rc.wBatchGuid = rcd.wBatchGuid	
			WHERE (wAgentCodeIn = @pAgentCodeIn OR wAgentCodeIn = @RefAgentCodeIn OR ((ISNULL(@pAgentCodeIn,'') = '' AND  (ISNULL(@pRefNo,'') = '' )))) 
			AND (rc.wBatchGuid = @pBatchGuid OR ISNULL(@pBatchGuid,'') = '')
			AND (rcd.wType = @pType OR ISNULL(@pType,'') ='')
			AND (rc.wStatus = @pStatus OR ISNULL(@pStatus,'') ='')
			AND (rcd.wCompNo = @pCompNo OR ISNULL(@pCompNo, 0) = 0)
			GROUP BY rc.RowID, rc.wAgentCodeIn, rc.wBatchGuid, rc.wChipCode, rc.wCurrCode, rc.wSettleCurrCode, rc.wIsSkipNation,
				rc.wRateType, rc.wStatus, rc.wSystage
		),
		cteRollCard AS (

			SELECT DISTINCT rc.wBatchGuid, et.wCardCode 
			FROM cteRollCent rc
			LEFT JOIN eRollingCentreDtl rcd
			ON rc.wBatchGuid = rcd.wBatchGuid AND wType = 'Rolling'
			LEFT JOIN eRollTran et 
			ON rcd.wRefNo = et.wTranNo

		)
		SELECT rc.*, ra.wCardCode FROM
		cteRollCent rc
		INNER JOIN cteRollCard ra
		ON rc.wBatchGuid = ra.wBatchGuid
	END
GO
