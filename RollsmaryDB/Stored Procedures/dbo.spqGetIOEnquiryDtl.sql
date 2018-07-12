SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetIOEnquiryDtl]
(
--exec [dbo].[spqGetIOEnquiryDtl] 10,'1000000001','','1000010180','02/12/2014','02/12/2014','TOP10'
@pCompNo		INT,
@pCageCodeIn	VARCHAR(14) = null,
@pTranType		VARCHAR(4) = null,
@pAgentCodeIn	VARCHAR(14) = null,
@pFDate			DATETIME = null,
@pTDate			DATETIME = null,
@pType			VARCHAR(10)
)
AS
BEGIN
	DECLARE @sTranType1 VARCHAR(5)
	DECLARE @sTranType2 VARCHAR(5)
	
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
		
	IF @pType = 'SHIFT'
	BEGIN
		SELECT a.RowID,a.wDate AS rDate,a.wCompNo AS rCompNo,c.wCName AS rCompCName,c.wEName AS rCompEName,b.wCName AS rCName,b.wEName AS rEName,a.wCageCodeIn AS rCageCodeIn,
		wAgentCodeIn AS rAgentCodeIn,
		a.wCurrCode AS rCurrCode,
		(CASE WHEN wTranType = 'SO' THEN wRefNo ELSE CASE WHEN wTranType = 'IO' THEN wRefNo ELSE CASE WHEN wTranType = 'CIO' THEN wRefNo ELSE '' END END END) AS rRefNo,
		(CASE WHEN wTranType = 'SR' THEN wRefNo ELSE CASE WHEN wTranType = 'IR' THEN wRefNo ELSE CASE WHEN wTranType = 'CIR' THEN wRefNo ELSE '' END END END) AS rRtnRefNo,
		ISNULL((CASE WHEN wTranType = 'SR' THEN wAmount ELSE CASE WHEN wTranType = 'IR' THEN wAmount ELSE CASE WHEN wTranType = 'CIR' THEN wAmount ELSE 0 END END END),0)  AS rInAmt,
		ISNULL((CASE WHEN wTranType = 'SO' THEN wAmount ELSE CASE WHEN wTranType = 'IO' THEN wAmount ELSE CASE WHEN wTranType = 'CIO' THEN wAmount ELSE 0 END END END),0)  AS rOutAmt, 
		CONVERT(NUMERIC(18,4),0) AS rSumAmt 
		FROM eIOUTran a LEFT JOIN mCage b ON a.wCageCodeIn = b.wCageCodeIn 
		LEFT JOIN mCompany c ON a.wCompNo = c.wCompNo  WHERE wAgentCodeIn = @pAgentCodeIn AND a.wDate BETWEEN DATEADD(DAY,-1,@pFDate) AND @pTDate
		AND a.wCompNo =@pCompNo AND a.wCageCodeIn = @pCageCodeIn 
	END
	ELSE IF @pType = 'TOP10'
	BEGIN
		SELECT a.RowID,a.wDate AS rDate,a.wCompNo AS rCompNo,c.wCName AS rCompCName,c.wEName AS rCompEName,b.wCName AS rCName,b.wEName AS rEName,a.wCageCodeIn AS rCageCodeIn,
		wAgentCodeIn AS rAgentCodeIn,
		a.wCurrCode AS rCurrCode,
		(CASE WHEN wTranType = 'SO' THEN wRefNo ELSE CASE WHEN wTranType = 'IO' THEN wRefNo ELSE CASE WHEN wTranType = 'CIO' THEN wRefNo ELSE '' END END END) AS rRefNo,
		(CASE WHEN wTranType = 'SR' THEN wRefNo ELSE CASE WHEN wTranType = 'IR' THEN wRefNo ELSE CASE WHEN wTranType = 'CIR' THEN wRefNo ELSE '' END END END) AS rRtnRefNo,
		ISNULL((CASE WHEN wTranType = 'SR' THEN wAmount ELSE CASE WHEN wTranType = 'IR' THEN wAmount ELSE CASE WHEN wTranType = 'CIR' THEN wAmount ELSE 0 END END END),0)  AS rInAmt,
		ISNULL((CASE WHEN wTranType = 'SO' THEN wAmount ELSE CASE WHEN wTranType = 'IO' THEN wAmount ELSE CASE WHEN wTranType = 'CIO' THEN wAmount ELSE 0 END END END),0)  AS rOutAmt, 
		CONVERT(NUMERIC(18,4),0) AS rSumAmt 
		FROM eIOUTran a LEFT JOIN mCage b ON a.wCageCodeIn = b.wCageCodeIn 
		LEFT JOIN mCompany c ON a.wCompNo = c.wCompNo  WHERE wAgentCodeIn = @pAgentCodeIn  
		AND a.wCompNo =@pCompNo AND a.wCageCodeIn = @pCageCodeIn 
	END
	ELSE
	BEGIN
		SELECT a.RowID,a.wDate AS rDate,a.wCompNo AS rCompNo,c.wCName AS rCompCName,c.wEName AS rCompEName,b.wCName AS rCName,b.wEName AS rEName,a.wCageCodeIn AS rCageCodeIn,wAgentCodeIn AS rAgentCodeIn,
		a.wCurrCode AS rCurrCode,
		(CASE WHEN wTranType = 'SO' THEN wRefNo ELSE CASE WHEN wTranType = 'IO' THEN wRefNo ELSE CASE WHEN wTranType = 'CIO' THEN wRefNo ELSE '' END END END) AS rRefNo,
		(CASE WHEN wTranType = 'SR' THEN wRefNo ELSE CASE WHEN wTranType = 'IR' THEN wRefNo ELSE CASE WHEN wTranType = 'CIR' THEN wRefNo ELSE '' END END END) AS rRtnRefNo,
		ISNULL((CASE WHEN wTranType = 'SR' THEN wAmount ELSE CASE WHEN wTranType = 'IR' THEN wAmount ELSE CASE WHEN wTranType = 'CIR' THEN wAmount ELSE 0 END END END),0)  AS rInAmt,
		ISNULL((CASE WHEN wTranType = 'SO' THEN wAmount ELSE CASE WHEN wTranType = 'IO' THEN wAmount ELSE CASE WHEN wTranType = 'CIO' THEN wAmount ELSE 0 END END END),0)  AS rOutAmt, 
		CONVERT(NUMERIC(18,4),0) AS rSumAmt 
		FROM eIOUTran a LEFT JOIN mCage b ON a.wCageCodeIn = b.wCageCodeIn 
		LEFT JOIN mCompany c ON a.wCompNo = c.wCompNo  WHERE wAgentCodeIn = @pAgentCodeIn AND a.wDate BETWEEN @pFDate AND @pTDate
		AND (@pTranType = '' OR  (a.wTranType = @sTranType1 OR a.wTranType = @sTranType2))
		AND a.wCompNo =@pCompNo AND a.wCageCodeIn = @pCageCodeIn 
	END
END




GO
