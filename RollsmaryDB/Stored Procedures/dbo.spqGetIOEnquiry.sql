SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	EXEC [dbo].[spqGetIOEnquiry] 'macau', 10, '1000000001', 'IO', '', '', '2014/02/12', '2014/02/12', ''
*/

CREATE PROCEDURE [dbo].[spqGetIOEnquiry]
(
@pLocation		VARCHAR(50),
@pCompNo		INT,
@pCageCodeIn	VARCHAR(14) = null,
@pTranType		VARCHAR(4) = null,
@pFAgentCode	NVARCHAR(20) = null,
@pTAgentCode	NVARCHAR(20) = null,
@pFDate			DATETIME = null,
@pTDate			DATETIME = null,
@pLineGrp		NVARCHAR(10)
)
AS
BEGIN
	DECLARE @sTranType1 VARCHAR(5)
	DECLARE @sTranType2 VARCHAR(5)
	
	IF @pFAgentCode = ''
	BEGIN
		SET @pFAgentCode = (SELECT MIN(wAgentCode) FROM mAgent)
	END
	IF @pTAgentCode = ''
	BEGIN
		SET @pTAgentCode = (SELECT MAX(wAgentCode) FROM mAgent)
	END
	
	SET @pTranType = ISNULL(@pTranType,'');

	IF @pTranType = 'SO'
	BEGIN
		SET @sTranType1 = 'SR'
		SET @sTranType2 = 'SO'
	END
	ELSE IF @pTranType = 'IO'
	BEGIN
		SET @sTranType1 = 'IR'
		SET @sTranType2 = 'IO'	
	END
	ELSE IF @pTranType = 'CIO'
	BEGIN
		SET @sTranType1 = 'CIR'
		SET @sTranType2 = 'CIO'		
	END


		SELECT MAX(a.RowID) AS RowID,a.wCompNo AS rCompNo,wAgentCode AS rAgentCode,
		a.wAgentCodeIn AS rAgentCodeIn,
		MAX(b.wCName) AS rCName,MAX(b.wEName) AS rEName,
		
		CONVERT(NUMERIC(18,4),0) AS rIOUCrLimit,
		ISNULL(SUM((CASE WHEN wTranType='SR' THEN 
							wAmount 
							ELSE 
								CASE WHEN wTranType='IR' THEN 
									wAmount 
								ELSE
									CASE WHEN wTranType='CIR' THEN 
										wAmount 
									ELSE	
										0 
									END
								END
							END)),0)   AS rInBefAmt,
		ISNULL(SUM((CASE WHEN wTranType='SO' THEN 
							wAmount 
							ELSE 
								CASE WHEN wTranType='IO' THEN 
									wAmount 
								ELSE
									CASE WHEN wTranType='CIO' THEN 
										wAmount 
									ELSE
										0 
									END
								END
							END)),0)   AS rOutBefAmt,
		ISNULL(SUM((CASE WHEN wTranType='SR' THEN 
							wAmount * -1
							ELSE 
								CASE WHEN wTranType='IR' THEN 
									wAmount  * -1
								ELSE
									CASE WHEN wTranType='CIR' THEN 
										wAmount  * -1
									ELSE	
										CASE WHEN wTranType='SO' THEN 
											wAmount
										ELSE 
											CASE WHEN wTranType='IO' THEN 
												wAmount 
											ELSE
												CASE WHEN wTranType='CIO' THEN 
													wAmount 
												ELSE
													0 
												END
											END
										END  
									END
								END
							END)),0)  

		 AS rSumAmt
		,CONVERT(NUMERIC(18,4),0) AS rDeAmt FROM 
		eIOUTran a LEFT JOIN mAgent b ON a.wAgentCodeIn = b.wAgentCodeIn 
		LEFT JOIN mCompany mc on a.wCompNo = mc.wCompNo
		WHERE wAgentCode BETWEEN @pFAgentCode AND @pTAgentCode AND
		((@pLineGrp = '' AND a.wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @pCageCodeIn))) OR wLineGrp = @pLineGrp or b.wViewGrp = @pLineGrp)  AND a.wDate < @pTDate 
		AND (@pTranType = '' OR  (a.wTranType = @sTranType1 OR a.wTranType = @sTranType2))
		AND a.wCompNo =@pCompNo AND a.wCageCodeIn = @pCageCodeIn 
		AND mc.wLocation = @pLocation
		GROUP BY a.wAgentCodeIn,wAgentCode,a.wCompNo 
	
END




GO
