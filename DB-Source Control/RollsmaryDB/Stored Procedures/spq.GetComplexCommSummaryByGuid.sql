SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetComplexCommSummaryByGuid] (
	/*
		exec spqGetComplexCommSummary '201504', '', '', '', 0, null, null, '', '', 'N'
		exec spqGetComplexCommSummary '201506', '', '', '', 0, null, null, '', '', 'Y'

		select wLocation, wLocationGrp,* from mcompany

	*/
	
	@pGuid VARCHAR(30)
	)
AS
BEGIN
	SET NOCOUNT ON;

		WITH cteAllSettleTran AS (
			SELECT wSettleTranNo, wAgentCodeIn, wCompNo, wStatus FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wSettleTranNo, wAgentCodeIn, wCompNo, wStatus FROM arch.vwSettleTran AS vst
		), cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wSettleCurrCode, wComm, wGuid, wTranType 
			FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			WHERE estds.wGuid = @pGuid
			UNION ALL
			SELECT RowID, wSettleTranNo, wAgentCodeIn, wSettleCurrCode, wComm, wGuid, wTranType 
			FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			WHERE vstds.wGuid = @pGuid
		)
		SELECT  
			Comm.wSettleTranNo,Comm.wAgentCodeIn,Comm.wCurrCode,wComm,wLocation,wTitle AS wLocationCName, Comm.wTranType
			FROM 
			(SELECT 
				wSettleTranNo,wAgentCodeIn,wSettleCurrCode AS wCurrCode,SUM(wComm) AS wComm, castds.wTranType
			 FROM cteAllSettleTranDtlSum castds WHERE wGuid =@pGuid
					AND (wTranType = 'H_Paid' OR wTranType = 'H_Paid_Rewards')
			GROUP BY wSettleTranNo,wAgentCodeIn,wSettleCurrCode, wTranType
			HAVING SUM(wComm) > 0
			) Comm
		INNER JOIN 
			cteAllSettleTran est ON est.wSettleTranNo = Comm.wSettleTranNo AND est.wAgentCodeIn = Comm.wAgentCodeIn
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = est.wCompNo
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		WHERE est.wStatus <> 'X'
		ORDER BY wTitle
END
GO
