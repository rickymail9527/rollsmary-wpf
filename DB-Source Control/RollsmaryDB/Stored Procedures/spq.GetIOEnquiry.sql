SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	EXEC [spq].[GetIOEnquiry] 'macau', 10, '1000000001', 'IO', '', '2014/02/12', '201/02/12', '',null,1,20
*/
CREATE PROCEDURE [spq].[GetIOEnquiry]
(
	@pLocation		VARCHAR(50),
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
                               FROM     dbo.mFunctionSort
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
	ELSE IF @pTranType = 'PO'
	BEGIN
		SET @sTranType1 = 'PR'
		SET @sTranType2 = 'PO'		
	END

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wCompNo, wAgentCodeIn, wTranType, wAmount, wCageCodeIn, wDate FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wCompNo, wAgentCodeIn, wTranType, wAmount, wCageCodeIn, wDate FROM arch.vwIOUTran AS vit WITH (nolock)
	),
	cteData
	AS (
		SELECT MAX(a.RowID) AS RowID,a.wCompNo AS rCompNo,b.wAgentCode AS rAgentCode,
		a.wAgentCodeIn AS rAgentCodeIn,
		MAX(b.wCName) AS rCName,MAX(b.wEName) AS rEName,
		
		CONVERT(NUMERIC(18,4),0) AS rIOUCrLimit,
		ISNULL(SUM((CASE WHEN a.wTranType='SR' THEN 
							a.wAmount 
							ELSE 
								CASE WHEN a.wTranType='IR' THEN 
									a.wAmount 
								ELSE
									CASE WHEN a.wTranType='CIR' THEN 
										a.wAmount 
									ELSE	
										CASE WHEN a.wTranType='PR' THEN 
											a.wAmount 
										ELSE	
										0 
									END
								END
							END
						END)),0)   AS rInBefAmt,
		ISNULL(SUM((CASE WHEN a.wTranType='SO' THEN 
							a.wAmount 
							ELSE 
								CASE WHEN a.wTranType='IO' THEN 
									a.wAmount 
								ELSE
									CASE WHEN a.wTranType='CIO' THEN 
										a.wAmount 
									ELSE
										CASE WHEN a.wTranType='PO' THEN 
											a.wAmount 
										ELSE
										0 
									END
								END
							END
						END)),0)   AS rOutBefAmt,
		ISNULL(SUM((CASE WHEN a.wTranType='SR' THEN 
							a.wAmount * -1
							ELSE 
								CASE WHEN a.wTranType='IR' THEN 
									a.wAmount  * -1
								ELSE
									CASE WHEN a.wTranType='CIR' THEN 
										a.wAmount  * -1
									ELSE	
									CASE WHEN a.wTranType='PO' THEN 
										a.wAmount  * -1
									ELSE	
										CASE WHEN a.wTranType='SO' THEN 
											a.wAmount
										ELSE 
											CASE WHEN a.wTranType='IO' THEN 
												a.wAmount 
											ELSE
												CASE WHEN a.wTranType='CIO' THEN 
													a.wAmount 
												ELSE
												CASE WHEN a.wTranType='PO' THEN 
													a.wAmount 
												ELSE
													0 
												END
											END
										END  
									END
								END
							END
						END
					END)),0)  

		 AS rSumAmt
		,CONVERT(NUMERIC(18,4),0) AS rDeAmt FROM 
		cteAllIOUTran a LEFT JOIN dbo.mAgent b ON a.wAgentCodeIn = b.wAgentCodeIn 
		LEFT JOIN dbo.mCompany mc on a.wCompNo = mc.wCompNo
		WHERE (@pAgentCodeIn = '' OR a.wAgentCodeIn = @pAgentCodeIn) AND
		((@pLineGrp = '' AND a.wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @pCageCodeIn))) OR b.wLineGrp = @pLineGrp or b.wViewGrp = @pLineGrp)  AND a.wDate < @pTDate 
		AND (@pTranType = '' OR  (a.wTranType = @sTranType1 OR a.wTranType = @sTranType2))
		AND a.wCompNo =@pCompNo AND a.wCageCodeIn = @pCageCodeIn 
		AND (@pLocation='' OR mc.wLocation = @pLocation)
		GROUP BY a.wAgentCodeIn,b.wAgentCode,a.wCompNo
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
		THEN cd.rAgentCode
		END DESC,
		CASE WHEN CHARINDEX('|rAgentCode|',@pSort) = 1
		THEN cd.rAgentCode
		END,
		CASE WHEN CHARINDEX('|rCName_DESC|',@pSort) = 1
		THEN cd.rCName
		END DESC,
		CASE WHEN CHARINDEX('|rCName|',@pSort) = 1
		THEN cd.rCName		
		END,
		CASE WHEN CHARINDEX('|rEName_DESC|',@pSort) = 1
		THEN cd.rEName
		END DESC,
		CASE WHEN CHARINDEX('|rEName|',@pSort) = 1
		THEN cd.rEName		
		END,
		CASE WHEN CHARINDEX('|rOutBefAmt_DESC|',@pSort) = 1
		THEN cd.rOutBefAmt
		END DESC,
		CASE WHEN CHARINDEX('|rOutBefAmt|',@pSort) = 1
		THEN cd.rOutBefAmt
		END,
		CASE WHEN CHARINDEX('|rInBefAmt_DESC|',@pSort) = 1
		THEN cd.rInBefAmt
		END DESC,
		CASE WHEN CHARINDEX('|rInBefAmt|',@pSort) = 1
		THEN cd.rInBefAmt
		END,
		CASE WHEN CHARINDEX('|rSumAmt_DESC|',@pSort) = 1
		THEN cd.rSumAmt
		END DESC,
		CASE WHEN CHARINDEX('|rSumAmt|',@pSort) = 1
		THEN cd.rSumAmt
		END,
		CASE WHEN CHARINDEX('|rAgentCode_DESC|',@pSort) > 1
		THEN cd.rAgentCode
		END DESC,
		CASE WHEN CHARINDEX('|rAgentCode|',@pSort) > 1
		THEN cd.rAgentCode
		END,
		CASE WHEN CHARINDEX('|rCName_DESC|',@pSort) > 1
		THEN cd.rCName
		END DESC,
		CASE WHEN CHARINDEX('|rCName|',@pSort) > 1
		THEN cd.rCName		
		END,
		CASE WHEN CHARINDEX('|rEName_DESC|',@pSort) > 1
		THEN cd.rEName
		END DESC,
		CASE WHEN CHARINDEX('|rEName|',@pSort) > 1
		THEN cd.rEName		
		END,
		CASE WHEN CHARINDEX('|rOutBefAmt_DESC|',@pSort) > 1
		THEN cd.rOutBefAmt
		END DESC,
		CASE WHEN CHARINDEX('|rOutBefAmt|',@pSort) > 1
		THEN cd.rOutBefAmt
		END,
		CASE WHEN CHARINDEX('|rInBefAmt_DESC|',@pSort) > 1
		THEN cd.rInBefAmt
		END DESC,
		CASE WHEN CHARINDEX('|rInBefAmt|',@pSort) > 1
		THEN cd.rInBefAmt
		END,
		CASE WHEN CHARINDEX('|rSumAmt_DESC|',@pSort) > 1
		THEN cd.rSumAmt
		END DESC,
		CASE WHEN CHARINDEX('|rSumAmt|',@pSort) > 1
		THEN cd.rSumAmt
		END

	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	
END


GO
