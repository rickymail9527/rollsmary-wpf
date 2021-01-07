SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetAgentProfileHoldChipTranList] (
	/*
		版面：RollsMary - 存儲 - 凍結下線存款
		2019-07-25 OP#31889, 修改狀態

		EXEC [spq].[GetAgentProfileHoldChipTranList] 0,'','',NULL,NULL,'',20,1
	*/
	@pCompNo INT = 0,
	@pAgentCodeIn VARCHAR(14) = '',
	@pRequestRefNo VARCHAR(15) = '',       --凍結單號
	@pStartDate DATETIME2 = NULL, 
	@pEndDate DATETIME2 = NULL,
	@pHoldStatus VARCHAR(1) = '',  --狀態 '' 全部/ O 已凍結/C 已解凍
	@pPageSize	INT = 20,
	@pPageNum	INT = 1
)
AS
BEGIN
SET NOCOUNT ON;
      ;WITH cteData AS (
		  SELECT aph.RowID, 10 AS CompNo,'' AS CompCName,aph.AgentCodeIn, ma.wCName AS AgentCName, aph.RequestRefNo ,aph.HoldType,aph.ExpiryType, 
				 CASE WHEN aph.ExpiryType = 'ONETIME' THEN aph.ExpiryDate ELSE null END AS ExpiryDate,
				 aph.CurrCode, aph.HoldChipAmt, aph.ConfirmBy, mu.wCName AS ConfirmUserCName, aph.ConfirmCompNo,
				 mc.wCName AS ConfirmCompCName, aph.HoldStatus, aph.CrtTimestamp, aph.UpdDT, 
				 CASE WHEN aph.ExpiryType = 'ONETIME' AND aph.ExpiryDate < dbo.fnUTC8Now() THEN 'Y' ELSE 'N' END AS IsExpire,
				 aph.FreezeUUID, aph.UnFreezeUUID, ctf.wRefNo AS FreezeRefNo, ctu.wRefNo AS UnFreezeRefNo, aph.RecStatus
		  FROM [SUNERP].[dbo].[AgentProfileHoldChipTran] aph
		  INNER JOIN [RollsMary].[dbo].[mAgent] ma ON aph.AgentCodeIn =  ma.wAgentCodeIn
		  LEFT JOIN [RollsMary].[dbo].[mUsr] mu ON aph.ConfirmBy =  mu.RowID
		  LEFT JOIN [RollsMary].[dbo].[mCompany] mc ON aph.ConfirmCompNo = mc.wCompNo
		  LEFT JOIN [RollsMary].[dbo].[eCapitalTran] ctf ON  ctf.wGuid = aph.FreezeUUID AND ctf.wTranType = 'CS'
		  LEFT JOIN [RollsMary].[dbo].[eCapitalTran] ctu ON  ctu.wGuid = aph.UnFreezeUUID AND ctu.wTranType = 'CR'
		  WHERE aph.RecStatus = 'A' 
			 AND (ISNULL(@pCompNo, 0) = 0 OR ISNULL(@pCompNo, 0) <> 0)    --公司參數沒確認
			 AND (ISNULL(@pAgentCodeIn, '') = '' OR aph.AgentCodeIn = @pAgentCodeIn)
			 AND (ISNULL(@pRequestRefNo, '') = '' OR aph.RequestRefNo = @pRequestRefNo)
			 AND (@pStartDate IS NULL OR aph.CrtTimestamp >= @pStartDate)
			 AND (@pEndDate IS NULL OR aph.CrtTimestamp <= @pEndDate)
			 AND (ISNULL(@pHoldStatus,'') = '' OR aph.HoldStatus = @pHoldStatus)
	  ),cteCnt AS 
	  (
	     SELECT COUNT(1) AS RecordCount
         FROM cteData cd
	   )
	   SELECT cd.*,
              cc.RecordCount
       FROM cteData cd, cteCnt cc
	   ORDER BY cd.CrtTimestamp DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	   FETCH NEXT @pPageSize ROWS ONLY

END

GO
