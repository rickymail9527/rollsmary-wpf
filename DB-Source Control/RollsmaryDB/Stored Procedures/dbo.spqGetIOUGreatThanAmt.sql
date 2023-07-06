SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
 CREATE PROCEDURE [dbo].[spqGetIOUGreatThanAmt]
 (
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14) = null,
	@pFAgentCode	NVARCHAR(20) = NULL,
	@pTAgentCode	NVARCHAR(20) = NULL,
	@pAmt			NUMERIC(18,4) = NULL,
 	@pLineGrp		NVARCHAR(10) = NULL
 )
 AS
 BEGIN
	CREATE TABLE #TmpIOUSumList  (
		rCompNo	INT,
		rAgentCodeIn varchar(14),
		rRefNo 	 VARCHAR(15),
		rOutAmt	 NUMERIC(18,4),
		rInAmt	 NUMERIC(18,4),
		rSumAmt	 NUMERIC(18,4)
	)
	
	SET @pAmt = @pAmt * 10000
 
	INSERT INTO #TmpIOUSumList(rCompNo,rAgentCodeIn,rRefNo,rOutAmt,rInAmt)
	SELECT 
	wCompNo,wAgentCodeIn,wRefNo,
	SUM((CASE WHEN wTranType ='SO' THEN wAmount ELSE (CASE WHEN wTranType ='IO' THEN wAmount ELSE (CASE WHEN wTranType ='CIO' THEN wAmount ELSE (CASE WHEN wTranType ='PO' THEN wAmount ELSE 0 END) END) END) END)) AS rOutAmt,
	SUM((CASE WHEN wTranType ='SR' THEN wAmount ELSE (CASE WHEN wTranType ='IR' THEN wAmount ELSE (CASE WHEN wTranType ='CIR' THEN wAmount ELSE (CASE WHEN wTranType ='PR' THEN wAmount ELSE 0 END) END) END) END)) AS rInAmt  
	FROM eIOUTran GROUP BY wCompNo,wAgentCodeIn,wRefNo

	UPDATE #TmpIOUSumList SET
	rSumAmt = rOutAmt - rInAmt 
 
	SELECT RowID,wAgentCode AS rAgentCode,wAgentCodeIn AS rAgentCodeIn,wCName AS rCName,wEName AS rEName,wSex AS rSex FROM mAgent 
	WHERE wAgentCodeIn IN (SELECT b.rAgentCodeIn FROM #TmpIOUSumList b WHERE rOutAmt >= @pAmt AND rCompNo =@pCompNo )
	AND ((@pLineGrp = '' AND wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @pCageCodeIn))) OR (wLineGrp = @pLineGrp OR wViewGrp = @pLineGrp)) 

	IF OBJECT_ID('tempdb..#TmpIOUSumList') IS NOT NULL
		DROP TABLE #TmpIOUSumList
 END




GO
