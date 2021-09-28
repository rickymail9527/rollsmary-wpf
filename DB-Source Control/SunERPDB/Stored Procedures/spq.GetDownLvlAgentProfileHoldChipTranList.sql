SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDownLvlAgentProfileHoldChipTranList]
(
    /*
		股東下線設定 --> 凍結下線存款

		2019-06-28 創建sp
		2019-07-05 HoldChipAmt界面以萬為單位，所以返回时除以10000

		exec [spq].[GetDownLvlAgentProfileHoldChipTranList] '1000010209','AA202','','','',0,'','',20,1
		exec [spq].[GetDownLvlAgentProfileHoldChipTranList] '1000010180',N'','HKD','','',0,'','',20,1
	*/
    @pUplvlAgentCodeIn VARCHAR(14),
	@pAgentCode NVARCHAR(20),
	@pCurrCode VARCHAR(3),
	@pExpiryType VARCHAR(14),
	@pHoldType VARCHAR(10),
	@pHoldChipAmt NUMERIC(18,4),
	@pExpiryDate DATE = '2099-12-31',
	@pSort AS VARCHAR(200),
	@pPageSize AS INT = 999,
	@pPageNum AS INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

    SET @pPageSize = ISNULL(@pPageSize, 0);
    SET @pPageNum = ISNULL(@pPageNum, 1);

	IF ISNULL(@pSort,'') = ''
	BEGIN
		SET @pSort = '|CrtTimestamp_DESC|'
	END

	;WITH cteData AS(
		SELECT  aphc.RowID,
				aphc.AgentCodeIn,
				aphc.HoldStatus, --狀態(O待處理/C已完成/T已取消)
				ma.wAgentCode AS AgentCode,
				ma.wCName AS AgentCName,
				CONCAT(ma.wAgentCode,'|',ma.wCName) AS AgentCodeDisplayStr, --為了React顯示戶口， 例子：9999組 8888|李小吉
				aphc.RequestRefNo, --單號
				aphc.CrtTimestamp, --日期時間
				aphc.HoldType, --類型(NORETURNM 欠M凍結/CREDIT 批額)
				aphc.ExpiryType, --期限(ONETIME 一次性/LONGTERM 長期)
				aphc.ExpiryDate, --到期日期
				aphc.CurrCode, --貨幣
				aphc.HoldChipAmt/10000 AS HoldChipAmt, --凍結金額
				aphc.ConfirmCompNo, 
				mc.wCName AS ConfirmCompCName, --公司
				aphc.ConfirmBy, 
				u.wCName AS ConfirmByCName, --經手人
				aphc.UpdDT
		FROM dbo.AgentProfileHoldChipTran aphc WITH(NOLOCK)
		INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON aphc.AgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mCompany mc WITH(NOLOCK) ON aphc.ConfirmCompNo = mc.wCompNo
		LEFT JOIN  RollsMary.dbo.mUsr u ON u.RowID = aphc.ConfirmBy
		WHERE (ma.wUpLvlAgentCodeIn = @pUplvlAgentCodeIn OR ISNULL(@pUplvlAgentCodeIn,'') = '') AND
			  (ma.wAgentCode = @pAgentCode OR ma.wAgentCode_Old = @pAgentCode OR ISNULL(@pAgentCode,'') = '') AND
			  (aphc.CurrCode = @pCurrCode OR ISNULL(@pCurrCode,'') = '') AND
			  (aphc.ExpiryType = @pExpiryType OR ISNULL(@pExpiryType,'') = '') AND
			  (aphc.HoldType = @pHoldType OR ISNULL(@pHoldType,'') = '') AND
			  (aphc.HoldChipAmt = @pHoldChipAmt OR ISNULL(@pHoldChipAmt,0) = 0) AND
			  (aphc.ExpiryDate = @pExpiryDate OR @pExpiryDate IS NULL OR @pExpiryDate = '2099-12-31') AND
			  aphc.RecStatus = 'A' AND
			  ma.wType = 'AGENT' AND 
			  ma.wStatus IN ('A','I') AND
			  ma.wIsShareGrp = ''
	),cteCnt AS ( 
		SELECT COUNT(cd.RowID) AS RecordCount
        FROM cteData cd
    )

	SELECT cd.*,
		   cc.RecordCount
	FROM cteData cd ,
		 cteCnt cc
	ORDER BY  -- Sort More than one, First Sort = 1, Next Sort > 1   
    CASE WHEN CHARINDEX('|HoldStatus|', @pSort) = 1
            THEN HoldStatus
    END ,
    CASE WHEN CHARINDEX('|HoldStatus_Desc|', @pSort) = 1
            THEN HoldStatus
    END DESC ,
    CASE WHEN CHARINDEX('|AgentCodeDisplayStr|', @pSort) = 1
            THEN AgentCodeDisplayStr
    END ,
    CASE WHEN CHARINDEX('|AgentCodeDisplayStr_Desc|', @pSort) = 1
            THEN AgentCodeDisplayStr
    END DESC ,
	CASE WHEN CHARINDEX('|RequestRefNo|', @pSort) = 1
            THEN RequestRefNo
    END ,
    CASE WHEN CHARINDEX('|RequestRefNo_Desc|', @pSort) = 1
            THEN RequestRefNo
    END DESC ,
	CASE WHEN CHARINDEX('|CrtTimestamp|', @pSort) = 1
            THEN CrtTimestamp
    END ,
    CASE WHEN CHARINDEX('|CrtTimestamp_Desc|', @pSort) = 1
            THEN CrtTimestamp
    END DESC ,
	CASE WHEN CHARINDEX('|HoldType|', @pSort) = 1
            THEN HoldType
    END ,
    CASE WHEN CHARINDEX('|HoldType_Desc|', @pSort) = 1
            THEN HoldType
    END DESC ,
	CASE WHEN CHARINDEX('|ExpiryType|', @pSort) = 1
            THEN ExpiryType
    END ,
    CASE WHEN CHARINDEX('|ExpiryType_Desc|', @pSort) = 1
            THEN ExpiryType
    END DESC,
	CASE WHEN CHARINDEX('|ExpiryDate|', @pSort) = 1
            THEN ExpiryDate
    END ,
    CASE WHEN CHARINDEX('|ExpiryDate_Desc|', @pSort) = 1
            THEN ExpiryDate
    END DESC,
	CASE WHEN CHARINDEX('|CurrCode|', @pSort) = 1
            THEN CurrCode
    END ,
    CASE WHEN CHARINDEX('|CurrCode_Desc|', @pSort) = 1
            THEN CurrCode
    END DESC,
	CASE WHEN CHARINDEX('|HoldChipAmt|', @pSort) = 1
            THEN HoldChipAmt
    END ,
    CASE WHEN CHARINDEX('|HoldChipAmt_Desc|', @pSort) = 1
            THEN HoldChipAmt
    END DESC,
	CASE WHEN CHARINDEX('|ConfirmCompCName|', @pSort) = 1
            THEN ConfirmCompCName
    END ,
    CASE WHEN CHARINDEX('|ConfirmCompCName_Desc|', @pSort) = 1
            THEN ConfirmCompCName
    END DESC,
	CASE WHEN CHARINDEX('|ConfirmByCName|', @pSort) = 1
            THEN ConfirmByCName
    END ,
    CASE WHEN CHARINDEX('|ConfirmByCName_Desc|', @pSort) = 1
            THEN ConfirmByCName
    END DESC,
	CASE WHEN CHARINDEX('|UpdDT|', @pSort) = 1
            THEN UpdDT
    END ,
    CASE WHEN CHARINDEX('|UpdDT_Desc|', @pSort) = 1
            THEN UpdDT
    END DESC
	OFFSET ( @pPageNum - 1 ) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
    OPTION  ( RECOMPILE );

	
END;

GO
