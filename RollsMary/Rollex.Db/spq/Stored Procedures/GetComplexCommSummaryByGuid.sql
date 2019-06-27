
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

	
		SELECT  
			Comm.wSettleTranNo,Comm.wAgentCodeIn,Comm.wCurrCode,wComm,wLocation,wTitle AS wLocationCName
			FROM 
			(SELECT 
				wSettleTranNo,wAgentCodeIn,wCurrCode,SUM(wComm) AS wComm 
			 FROM dbo.eSettleTranDtlSum WHERE wGuid =@pGuid
					AND wTranType = 'H_Paid'
			GROUP BY wSettleTranNo,wAgentCodeIn,wCurrCode
			HAVING SUM(wComm) >0
			) Comm
		INNER JOIN 
			eSettleTran est ON est.wSettleTranNo = Comm.wSettleTranNo AND est.wAgentCodeIn = Comm.wAgentCodeIn
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = est.wCompNo
		
		LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		WHERE est.wStatus <> 'X'
		ORDER BY wTitle
END