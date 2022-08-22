SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOEnquiryDtl]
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
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(DATEADD(DAY, -1, @pFDate))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime =DATEADD(DAY, -1, @pFDate) ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	DECLARE @sTranType1 VARCHAR(3)
	DECLARE @sTranType2 VARCHAR(3)
	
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
		WITH cteAllIOUTran AS (
		  SELECT RowID, wDate, wCompNo, wAgentCodeIn, wCurrCode, wTranType, wRefNo, wAmount, wCageCodeIn FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wDate, wCompNo, wAgentCodeIn, wCurrCode, wTranType, wRefNo, wAmount, wCageCodeIn FROM arch.vwIOUTran AS vit WITH (nolock) WHERE @sUseArcheIOUTran = 'Y'
		)
		SELECT a.RowID,a.wDate AS rDate,a.wCompNo AS rCompNo,c.wCName AS rCompCName,c.wEName AS rCompEName,b.wCName AS rCName,b.wEName AS rEName,a.wCageCodeIn AS rCageCodeIn,
		a.wAgentCodeIn AS rAgentCodeIn,
		a.wCurrCode AS rCurrCode,
		(CASE WHEN a.wTranType = 'SO' THEN a.wRefNo ELSE CASE WHEN a.wTranType = 'IO' THEN a.wRefNo ELSE CASE WHEN a.wTranType = 'CIO' THEN a.wRefNo ELSE '' END END END) AS rRefNo,
		(CASE WHEN a.wTranType = 'SR' THEN a.wRefNo ELSE CASE WHEN a.wTranType = 'IR' THEN a.wRefNo ELSE CASE WHEN a.wTranType = 'CIR' THEN a.wRefNo ELSE '' END END END) AS rRtnRefNo,
		ISNULL((CASE WHEN a.wTranType = 'SR' THEN a.wAmount ELSE CASE WHEN a.wTranType = 'IR' THEN a.wAmount ELSE CASE WHEN a.wTranType = 'CIR' THEN a.wAmount ELSE 0 END END END),0)  AS rInAmt,
		ISNULL((CASE WHEN a.wTranType = 'SO' THEN a.wAmount ELSE CASE WHEN a.wTranType = 'IO' THEN a.wAmount ELSE CASE WHEN a.wTranType = 'CIO' THEN a.wAmount ELSE 0 END END END),0)  AS rOutAmt, 
		CONVERT(NUMERIC(18,4),0) AS rSumAmt 
		FROM cteAllIOUTran a LEFT JOIN dbo.mCage b ON a.wCageCodeIn = b.wCageCodeIn 
		LEFT JOIN dbo.mCompany c ON a.wCompNo = c.wCompNo  WHERE a.wAgentCodeIn = @pAgentCodeIn AND a.wDate BETWEEN DATEADD(DAY,-1,@pFDate) AND @pTDate
		AND a.wCompNo =@pCompNo AND a.wCageCodeIn = @pCageCodeIn 
	END
	ELSE IF @pType = 'TOP10'
	BEGIN
		WITH cteAllIOUTran AS (
		  SELECT RowID, wDate, wCompNo, wAgentCodeIn, wCurrCode, wTranType, wRefNo, wAmount, wCageCodeIn FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wDate, wCompNo, wAgentCodeIn, wCurrCode, wTranType, wRefNo, wAmount, wCageCodeIn FROM arch.vwIOUTran AS vit WITH (nolock)
		)
		SELECT a.RowID,a.wDate AS rDate,a.wCompNo AS rCompNo,c.wCName AS rCompCName,c.wEName AS rCompEName,b.wCName AS rCName,b.wEName AS rEName,a.wCageCodeIn AS rCageCodeIn,
		a.wAgentCodeIn AS rAgentCodeIn,
		a.wCurrCode AS rCurrCode,
		(CASE WHEN a.wTranType = 'SO' THEN a.wRefNo ELSE CASE WHEN a.wTranType = 'IO' THEN a.wRefNo ELSE CASE WHEN a.wTranType = 'CIO' THEN a.wRefNo ELSE '' END END END) AS rRefNo,
		(CASE WHEN a.wTranType = 'SR' THEN a.wRefNo ELSE CASE WHEN a.wTranType = 'IR' THEN a.wRefNo ELSE CASE WHEN a.wTranType = 'CIR' THEN a.wRefNo ELSE '' END END END) AS rRtnRefNo,
		ISNULL((CASE WHEN a.wTranType = 'SR' THEN a.wAmount ELSE CASE WHEN a.wTranType = 'IR' THEN a.wAmount ELSE CASE WHEN a.wTranType = 'CIR' THEN a.wAmount ELSE 0 END END END),0)  AS rInAmt,
		ISNULL((CASE WHEN a.wTranType = 'SO' THEN a.wAmount ELSE CASE WHEN a.wTranType = 'IO' THEN a.wAmount ELSE CASE WHEN a.wTranType = 'CIO' THEN a.wAmount ELSE 0 END END END),0)  AS rOutAmt, 
		CONVERT(NUMERIC(18,4),0) AS rSumAmt 
		FROM cteAllIOUTran a LEFT JOIN dbo.mCage b ON a.wCageCodeIn = b.wCageCodeIn 
		LEFT JOIN dbo.mCompany c ON a.wCompNo = c.wCompNo  WHERE a.wAgentCodeIn = @pAgentCodeIn  
		AND a.wCompNo =@pCompNo AND a.wCageCodeIn = @pCageCodeIn 
	END
	ELSE
	BEGIN
	     WITH cteAllIOUTran AS (
		  SELECT RowID, wDate, wCompNo, wAgentCodeIn, wCurrCode, wTranType, wRefNo, wAmount, wCageCodeIn FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wDate, wCompNo, wAgentCodeIn, wCurrCode, wTranType, wRefNo, wAmount, wCageCodeIn FROM arch.vwIOUTran AS vit WITH (nolock) WHERE @sUseArcheIOUTran = 'Y'
		)
		SELECT a.RowID,a.wDate AS rDate,a.wCompNo AS rCompNo,c.wCName AS rCompCName,c.wEName AS rCompEName,b.wCName AS rCName,b.wEName AS rEName,a.wCageCodeIn AS rCageCodeIn,a.wAgentCodeIn AS rAgentCodeIn,
		a.wCurrCode AS rCurrCode,
		(CASE WHEN a.wTranType = 'SO' THEN a.wRefNo ELSE CASE WHEN a.wTranType = 'IO' THEN a.wRefNo ELSE CASE WHEN a.wTranType = 'CIO' THEN a.wRefNo ELSE '' END END END) AS rRefNo,
		(CASE WHEN a.wTranType = 'SR' THEN a.wRefNo ELSE CASE WHEN a.wTranType = 'IR' THEN a.wRefNo ELSE CASE WHEN a.wTranType = 'CIR' THEN a.wRefNo ELSE '' END END END) AS rRtnRefNo,
		ISNULL((CASE WHEN a.wTranType = 'SR' THEN a.wAmount ELSE CASE WHEN a.wTranType = 'IR' THEN a.wAmount ELSE CASE WHEN a.wTranType = 'CIR' THEN a.wAmount ELSE 0 END END END),0)  AS rInAmt,
		ISNULL((CASE WHEN a.wTranType = 'SO' THEN a.wAmount ELSE CASE WHEN a.wTranType = 'IO' THEN a.wAmount ELSE CASE WHEN a.wTranType = 'CIO' THEN a.wAmount ELSE 0 END END END),0)  AS rOutAmt, 
		CONVERT(NUMERIC(18,4),0) AS rSumAmt 
		FROM cteAllIOUTran a LEFT JOIN dbo.mCage b ON a.wCageCodeIn = b.wCageCodeIn 
		LEFT JOIN dbo.mCompany c ON a.wCompNo = c.wCompNo  WHERE a.wAgentCodeIn = @pAgentCodeIn AND a.wDate BETWEEN @pFDate AND @pTDate
		AND (@pTranType = '' OR  (a.wTranType = @sTranType1 OR a.wTranType = @sTranType2))
		AND a.wCompNo =@pCompNo AND a.wCageCodeIn = @pCageCodeIn 
	END
END



GO
