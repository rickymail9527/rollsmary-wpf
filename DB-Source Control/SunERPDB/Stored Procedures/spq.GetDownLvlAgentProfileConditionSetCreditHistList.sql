SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDownLvlAgentProfileConditionSetCreditHistList]
(
    /*
		股東下線設定 --> 貸款批額

		2019-06-26 創建sp
		2019-07-05 加上上線的column
		2019-07-26 改用新表
		2019-08-05 10:12:57  凍結金額顯示時要/10000(萬)  ***s***
		2019-08-05 23:06:57 來自APPS的申請才顯示IsUpdFromAPPS=Y  ***s***

		exec [spq].[GetDownLvlAgentProfileConditionSetCreditHistList] '1000012221','','','','',20,1
		exec [spq].[GetDownLvlAgentProfileConditionSetCreditHistList] '1000010180',N'AA1','',N'AA9','',20,1
	*/
    @pUplvlAgentCodeIn VARCHAR(14), 
	@pUplvlAgentCode NVARCHAR(20),
	@pCreditStatus VARCHAR(1),--狀態(O待處理/C已完成/R不批准)
	@pAgentCode NVARCHAR(20),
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
		SELECT  apcsch.RowID,
				mauplvl.wAgentCodeIn AS UplvlAgentCodeIn, --上線戶口
				mauplvl.wAgentCode AS UplvlAgentCode,
				mauplvl.wCName AS UplvlAgentCName,
				CONCAT(mauplvl.wAgentCode,'|',mauplvl.wCName) AS UplvlAgentCodeDisplayStr,
				apcsch.AgentCodeIn, --下線戶口
				apcsch.CreditStatus, --狀態(O待處理/C已完成/R不批准)
				ma.wAgentCode AS AgentCode,
				ma.wCName AS AgentCName,
				CONCAT(ma.wAgentCode,'|',ma.wCName) AS AgentCodeDisplayStr, --為了React顯示下線戶口， 例子：9999組 8888|李小吉
				apcsch.CrtTimestamp, --提交時間
				apcsch.CurrCode, --貨幣
				CreditAmt = apcsch.CreditAmt/10000, --凍結金額
				u.wCName AS UpdByCName, --審批人
				apcsch.UpdDT, --審批日期
				apcsch.Remark --備註
		FROM dbo.AgentProfileCreditSetHist apcsch WITH(NOLOCK)
		INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON apcsch.AgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mAgent mauplvl WITH(NOLOCK) ON mauplvl.wAgentCodeIn = ma.wUpLvlAgentCodeIn
		LEFT JOIN  RollsMary.dbo.mUsr u ON u.RowID = apcsch.UpdBy
		WHERE (ma.wUpLvlAgentCodeIn = @pUplvlAgentCodeIn OR ISNULL(@pUplvlAgentCodeIn,'') = '') AND
			  (mauplvl.wAgentCode = @pUplvlAgentCode OR mauplvl.wAgentCode_Old = @pUplvlAgentCode OR ISNULL(@pUplvlAgentCode,'') = '') AND
			  (apcsch.CreditStatus = @pCreditStatus OR ISNULL(@pCreditStatus,'') = '') AND
			  (ma.wAgentCode = @pAgentCode OR ma.wAgentCode_Old = @pAgentCode OR ISNULL(@pAgentCode,'') = '') AND
			  apcsch.RecStatus = 'A' AND
			  ma.wType = 'AGENT' AND 
			  ma.wStatus IN ('A','I') AND
			  ma.wIsShareGrp = '' AND
              apcsch.IsUpdFromAPPS = 'Y'
	),cteCnt AS ( 
		SELECT COUNT(cd.RowID) AS RecordCount
        FROM cteData cd
    )
	SELECT cd.*,
		   cc.RecordCount
	FROM cteData cd ,
		 cteCnt cc
	ORDER BY  -- Sort More than one, First Sort = 1, Next Sort > 1   
	CASE WHEN CHARINDEX('|UplvlAgentCodeDisplayStr|', @pSort) = 1
            THEN UplvlAgentCodeDisplayStr
    END ,
    CASE WHEN CHARINDEX('|UplvlAgentCodeDisplayStr_Desc|', @pSort) = 1
            THEN UplvlAgentCodeDisplayStr
    END DESC ,
    CASE WHEN CHARINDEX('|CreditStatus|', @pSort) = 1
            THEN CreditStatus
    END ,
    CASE WHEN CHARINDEX('|CreditStatus_Desc|', @pSort) = 1
            THEN CreditStatus
    END DESC ,
    CASE WHEN CHARINDEX('|AgentCodeDisplayStr|', @pSort) = 1
            THEN AgentCodeDisplayStr
    END ,
    CASE WHEN CHARINDEX('|AgentCodeDisplayStr_Desc|', @pSort) = 1
            THEN AgentCodeDisplayStr
    END DESC ,
	CASE WHEN CHARINDEX('|CrtTimestamp|', @pSort) = 1
            THEN CrtTimestamp
    END ,
    CASE WHEN CHARINDEX('|CrtTimestamp_Desc|', @pSort) = 1
            THEN CrtTimestamp
    END DESC ,
	CASE WHEN CHARINDEX('|CurrCode|', @pSort) = 1
            THEN CurrCode
    END ,
    CASE WHEN CHARINDEX('|CurrCode_Desc|', @pSort) = 1
            THEN CurrCode
    END DESC,
	CASE WHEN CHARINDEX('|CreditAmt|', @pSort) = 1
            THEN CreditAmt
    END ,
    CASE WHEN CHARINDEX('|CreditAmt_Desc|', @pSort) = 1
            THEN CreditAmt
    END DESC,
	CASE WHEN CHARINDEX('|UpdByCName|', @pSort) = 1
            THEN UpdByCName
    END ,
    CASE WHEN CHARINDEX('|UpdByCName_Desc|', @pSort) = 1
            THEN UpdByCName
    END DESC,
	CASE WHEN CHARINDEX('|UpdDT|', @pSort) = 1
            THEN UpdDT
    END ,
    CASE WHEN CHARINDEX('|UpdDT_Desc|', @pSort) = 1
            THEN UpdDT
    END DESC,
	CASE WHEN CHARINDEX('|Remark|', @pSort) = 1
            THEN Remark
    END ,
    CASE WHEN CHARINDEX('|Remark_Desc|', @pSort) = 1
            THEN Remark
    END DESC
	OFFSET ( @pPageNum - 1 ) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
    OPTION  ( RECOMPILE );
END;

GO
