/*
	EXEC [spq].[GetIOEnquiry] 'macau', 10, '1000000001', 'IO', '', '2014/02/12', '201/02/12', '',null,1,20
*/

CREATE PROCEDURE [spq].[GetIOEnquiry]
(
	@pLocation		VARCHAR(5),
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14) = null,
	@pTranType		VARCHAR(4) = null,
	@pAgentCodeIn	VARCHAR(14) = null,
	@pFDate			DATETIME = null,
	@pTDate			DATETIME = null,
	@pLineGrp		NVARCHAR(10),

	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int
)
AS
BEGIN
    SET NOCOUNT ON;
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pLocation = ISNULL(@pLocation, '');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
		SET @pPageSize = 0;
    
	--default sorting
	IF ISNULL(@pSort, '') = ''
            BEGIN
                SET @pSort = ( SELECT TOP 1
                                        wDefaultSort
                               FROM     mFunctionSort
                               WHERE    wFunctionCd = 'IOU_IOENQUIRY' AND wDataType = 'GetIOEnquiry'
                             )
            END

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

	;WITH cteData
	AS (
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
		WHERE (@pAgentCodeIn = '' OR a.wAgentCodeIn = @pAgentCodeIn) AND
		((@pLineGrp = '' AND a.wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @pCageCodeIn))) OR wLineGrp = @pLineGrp or b.wViewGrp = @pLineGrp)  AND a.wDate < @pTDate 
		AND (@pTranType = '' OR  (a.wTranType = @sTranType1 OR a.wTranType = @sTranType2))
		AND a.wCompNo =@pCompNo AND a.wCageCodeIn = @pCageCodeIn 
		AND (@pLocation='' OR mc.wLocation = @pLocation)
		GROUP BY a.wAgentCodeIn,wAgentCode,a.wCompNo
		)
		,cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount 
		FROM cteData cd
	)
	SELECT *
		FROM cteData cd
			    ,cteCnt cc
		--ORDER BY rAgentCode OFFSET @pPageSize * (@pPageNum - 1) ROWS
		ORDER BY -- Sort More than one, First Sort = 1, Next Sort > 1 
		CASE WHEN CHARINDEX('|rAgentCode_DESC|',@pSort) = 1
		THEN rAgentCode
		END DESC,
		CASE WHEN CHARINDEX('|rAgentCode|',@pSort) = 1
		THEN rAgentCode
		END,
		CASE WHEN CHARINDEX('|rCName_DESC|',@pSort) = 1
		THEN rCName
		END DESC,
		CASE WHEN CHARINDEX('|rCName|',@pSort) = 1
		THEN rCName		
		END,
		CASE WHEN CHARINDEX('|rEName_DESC|',@pSort) = 1
		THEN rEName
		END DESC,
		CASE WHEN CHARINDEX('|rEName|',@pSort) = 1
		THEN rEName		
		END,
		CASE WHEN CHARINDEX('|rOutBefAmt_DESC|',@pSort) = 1
		THEN rOutBefAmt
		END DESC,
		CASE WHEN CHARINDEX('|rOutBefAmt|',@pSort) = 1
		THEN rOutBefAmt
		END,
		CASE WHEN CHARINDEX('|rInBefAmt_DESC|',@pSort) = 1
		THEN rInBefAmt
		END DESC,
		CASE WHEN CHARINDEX('|rInBefAmt|',@pSort) = 1
		THEN rInBefAmt
		END,
		CASE WHEN CHARINDEX('|rSumAmt_DESC|',@pSort) = 1
		THEN rSumAmt
		END DESC,
		CASE WHEN CHARINDEX('|rSumAmt|',@pSort) = 1
		THEN rSumAmt
		END,
		CASE WHEN CHARINDEX('|rAgentCode_DESC|',@pSort) > 1
		THEN rAgentCode
		END DESC,
		CASE WHEN CHARINDEX('|rAgentCode|',@pSort) > 1
		THEN rAgentCode
		END,
		CASE WHEN CHARINDEX('|rCName_DESC|',@pSort) > 1
		THEN rCName
		END DESC,
		CASE WHEN CHARINDEX('|rCName|',@pSort) > 1
		THEN rCName		
		END,
		CASE WHEN CHARINDEX('|rEName_DESC|',@pSort) > 1
		THEN rEName
		END DESC,
		CASE WHEN CHARINDEX('|rEName|',@pSort) > 1
		THEN rEName		
		END,
		CASE WHEN CHARINDEX('|rOutBefAmt_DESC|',@pSort) > 1
		THEN rOutBefAmt
		END DESC,
		CASE WHEN CHARINDEX('|rOutBefAmt|',@pSort) > 1
		THEN rOutBefAmt
		END,
		CASE WHEN CHARINDEX('|rInBefAmt_DESC|',@pSort) > 1
		THEN rInBefAmt
		END DESC,
		CASE WHEN CHARINDEX('|rInBefAmt|',@pSort) > 1
		THEN rInBefAmt
		END,
		CASE WHEN CHARINDEX('|rSumAmt_DESC|',@pSort) > 1
		THEN rSumAmt
		END DESC,
		CASE WHEN CHARINDEX('|rSumAmt|',@pSort) > 1
		THEN rSumAmt
		END

	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	
END
