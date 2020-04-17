SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHaveStoreChipNotRollingByHour]
 /*
	EXEC [dbo].[spqGetHaveStoreChipNotRollingByHour] 10, '''1000000001', '', '', 0, ''
 */

 (
 	@pCompNo	INT,
	@pCageCodeIn 	VARCHAR(14),
 	@pFAgentCode	NVARCHAR(20),
	@pTAgentCode	NVARCHAR(20),
	@pHour			INT,
	@pLineGrp		NVARCHAR(10)
 )
 AS
 BEGIN
		DECLARE @sDateTime DATETIME
		
		IF @pFAgentCode = ''
		BEGIN
			SET @pFAgentCode = (SELECT MIN(wAgentCode) FROM mAgent)
		END
		IF @pTAgentCode = ''
		BEGIN
			SET @pTAgentCode = (SELECT MAX(wAgentCode) FROM mAgent)
		END
		
		SET @sDateTime = DATEADD(HOUR,@pHour * -1 ,GETDATE())

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@sDateTime)
		DECLARE @sTable VARCHAR(50),
				@sUseArcheRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheRollTran OUTPUT;			
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wCompNo, wRollDateTime from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wCompNo, wRollDateTime from dbo.eRollTranDtl WITH (nolock)
		)
		SELECT 
		a.RowID,(c.wCName + c.wEName) AS rCompName,
		(d.wCName + d.wEName) AS rCageName,
		(b.wCName + b.wEName) AS rName, 
		b.wAgentCode AS rAgentCode,a.wTranType AS rTranType,
		wDate AS rDate,wCurDateTime AS rCurDateTime,isnull(mc.wCustCName,'') AS rDepositor,wRefNo AS rRefNo,wChipCode AS rChipCode,
		wCashChip AS rCashChip,wNNChip AS rNNChip,wCashChip_ToNew AS rCashChip_ToNew,wNNChip_ToNew AS rNNChip_ToNew,wStoreType AS StoreType
		,a.wType AS rType ,a.wRemark AS rRemark, a.wStatus As rStatus,wLastSettleDate AS rLastSettleDate ,wTotSetAmt_Cash AS rTotSetAmt_Cash,
		wTotSetAmt_NN AS rTotSetAmt_NN, b.wAgentCode_Display AS rAgentCode_Display
		FROM eChipTran a 
		LEFT JOIN mAgent b ON a.wAgentCodeIn = b.wAgentCodeIn
		LEFT JOIN mCompany c ON a.wCompNo = c.wCompNo
		LEFT JOIN mCage	d ON a.wCageCodeIn = d.wCageCodeIn 
		LEFT JOIN mCustomer mc on a.wCustomerRid=mc.RowID
		WHERE wCurDateTime > @sDateTime
		AND b.wAgentCodeIn NOT IN 
		(SELECT e.wAgentCodeIn FROM cteAllRollTran e WITH (NOLOCK) WHERE e.wCompNo=@pCompNo AND e.wTranNo IN 
			(SELECT f.wTranNo FROM cteAllRollTranDtl f WHERE f.wCompNo=@pCompNo AND f.wRollDateTime  > @sDateTime))
		AND a.wCompNo =@pCompNo AND a.wCageCodeIn = @pCageCodeIn 
		AND b.wAgentCode BETWEEN @pFAgentCode AND @pTAgentCode
		AND (((@pLineGrp = '' OR @pLineGrp IS NULL) AND a.wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo,@pCageCodeIn))) 
		OR (b.wLineGrp = @pLineGrp OR b.wViewGrp = @pLineGrp)) 
 END



GO
