SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetRptOutstandingComm] (

	/*SELECT * from mAgent where wAgentCode_Old ='AA3' and wType = 'AGENT'
		exec [dbo].[spqGetRptOutstandingComm] '201504', '201505', '', '', 'mac01'
		exec [dbo].[spqGetRptOutstandingComm] '201504', '201505', '', '', 'philip02'
		exec [dbo].[spqGetRptOutstandingComm] '201504', '201505', ''
	*/

	@pFmYearMth		VARCHAR(6),
	@pToYearMth		VARCHAR(6),
	@pAgentCodeIn	VARCHAR(14),
	@pLineGrp		NVARCHAR(10)  = '',
	@pLocationGrp	VARCHAR(15) = ''
	)
AS

BEGIN
	SET NOCOUNT ON

	;
	;With cteSettleTranDtlSum AS (
		SELECT 
			isnull(ROW_NUMBER() OVER (
			ORDER BY est.wAgentCodeIn
			),0) AS RowID,
			est.wLocationGrp,
			estds.wSettleTranNo,
			estds.wAgentCodeIn,
			estds.wTranType,
			estds.wSettleCompNo,
			estds.wSettleCurrCode AS wCurrCode,
			estds.wRolling,
			estds.wComm,
			estds.wRemark,
			estds.wPoint
		FROM eSettleTran est
		INNER JOIN eSettleTranDtlSum estds
			ON est.wSettleTranNo = estds.wSettleTranNo
				AND est.wAgentCodeIn = estds.wAgentCodeIn
		WHERE (
				est.wYearMth >= @pFmYearMth
				AND est.wYearMth <= @pToYearMth
				)
			AND (
				@pAgentCodeIn = ''
				OR est.wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				@pLocationGrp = ''
				OR est.wLocationGrp = @pLocationGrp
				)
			AND (
				 est.wSettleLineGrp = @pLineGrp
				)
			AND (
				estds.wTranType = 'H_Paid'
				)
			AND est.wStatus ='O'
			--無comm 唔出
			AND ISNULL(estds.wComm, 0) > 0
	)

	--,cteVwSettleTran AS (
	--SELECT 
	--	wAgentCodeIn, 
	--	wAgentCode_Display,
	--	wAgentCName,
	--	wYearMth,
	--	wLocationGrp,
	--	wLocationName,
	--	wLocationEName,
	--	wCurrCode, 
	--	ISNULL(wCommissionCutoff,0) AS wCommissionCutoff,
	--	ISNULL(wCommissionCutoffHKD, 0) AS wCommissionCutoffHKD,
	--	ISNULL(wIOUAmt, 0) AS wIOUAmt,
	--	ISNULL(wBFExpAmt, 0) AS wBFExpAmt,
	--	wSettleTranNo
	--FROM
	--	vwSettleTran WITH (NOLOCK)
	--WHERE
	--	wYearMth >= @pFmYearMth AND wYearMth <= @pToYearMth
	--	AND wStatus = 'O' 
	--	--AND wCommissionCutoff > 0
	--)
	--SELECT * FROM cteSettleTranDtlSum where wAgent
	
	SELECT st.wAgentCodeIn, a.wAgentCode_Display, a.wCName AS wAgentCName, a.wEName AS wAgentEName,
		   st.wYearMth, ml.wTitle AS wLocationName, ml.wCode AS wLocationEName, st.wLocationGrp,
		   stds.wCurrCode, stds.wComm AS wCommissionCutoff, 
		   (CASE WHEN st.wLocationGrp != 'mac01' THEN st.wCommissionCutoffHKD ELSE 0 END) AS wCommissionCutoffHKD,
		   iou.wIOUAmt, bfexp.wBFExpAmt from 
		   cteSettleTranDtlSum AS stds
			LEFT JOIN (
				SELECT * FROM eSettleTran 
				WHERE 
					wYearMth >= @pFmYearMth 
					AND wYearMth <= @pToYearMth 
					AND wStatus ='O'
					AND (
						@pAgentCodeIn = ''
						OR wAgentCodeIn = @pAgentCodeIn)
				) st
				ON st.wAgentCodeIn = stds.wAgentCodeIn AND st.wSettleTranNo = stds.wSettleTranNo 
			LEFT JOIN mAgent a 
				ON st.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN 
				mCompany mc ON st.wCompNo = mc.wCompNo
			LEFT JOIN 
				mLookup ml ON mc.wLocation = ml.wCode AND ml.wType ='COUNTRY'
			LEFT JOIN
				(
				SELECT
					wAgentCodeIn ,
					SUM(wAmountHKD - wTotSetAmtHKD) AS wIOUAmt
				FROM  
					eIOUTran 
				WHERE wTranType IN ('IO','SO','CIO','PO') AND wStatus ='O'
				GROUP BY
					wAgentCodeIn
				) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
			LEFT JOIN
				(SELECT 
					wAgentCodeIn,
					SUM(wInAmtHKD - wTotSetAmtHKD) AS wBFExpAmt
				FROM eBFTran 
				WHERE
					wItemGrp='BFEXP' AND wStatus='O'
				GROUP BY
					wAgentCodeIn
				) AS bfexp ON bfexp.wAgentCodeIn =st.wAgentCodeIn
	
END



GO
