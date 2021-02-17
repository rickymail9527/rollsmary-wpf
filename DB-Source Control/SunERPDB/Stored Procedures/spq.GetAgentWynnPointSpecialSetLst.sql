SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentWynnPointSpecialSetLst]
(
/*
  版面： 戶口特批的通用設定
  OP#27709 2019-05-09 新會藉] 需要新加一個功能 (特批永利積分通用設定管理) 

  2019-05-27  Fix AgentAccTypeSnapshot沒有Filter核卡時的月份,導致List重複

  EXEC [spq].[GetAgentWynnPointSpecialSetLst] '1000010180',10,'',NULL,NULL,77,1,'|Remark|'
    EXEC [spq].[GetAgentWynnPointSpecialSetLst] '',10,'','','','|CrtTimestamp_DESC|'

*/
    @pAgentCodeIn VARCHAR(14) = '',
	@pCompNo     INT = 0,
	@pRecStatus  VARCHAR(10) = '',  -- 有效/失效/取消 ACTIVE/EXPIRED/CANCEL
	@pFDate  DATETIME2,--CrtTimestamp from 
	@pTDate  DATETIME2,--CrtTimestamp to 
    @pPageSize INT = 999,
	@pPageNum INT = 1,
	@pSort  VARCHAR(200)=''
)
AS
BEGIN
	SET NOCOUNT ON;
	IF ISNULL(@pSort,'')=''
	BEGIN
       SET @pSort = '|CrtTimestamp_DESC|EffectYearMth_DESC|ExpiredYearMth_DESC|' 
    END ;

	;WITH tResult AS(
	SELECT awp.RowID, awp.CompNo, mc.wCName AS CompCName, awp.CageCodeIn, awp.CrtTimestamp, 
	      awp.CrtBy,mu1.wCName AS CrtByCName,ISNULL(aats.AccountType,'') AS AccountType, awp.AgentCodeIn,ma.wAgentCode AS AgentCode,
		  ma.wAgentCode_Old AS AgentCodeOld, ma.wAgentCode_Display AS AgentCodeDisplay, 
		  ma.wCName AS AgentCName, awp.RecStatus, awp.EffectYearMth, 
		  awp.ExpiredYearMth, awp.Remark, awp.UpdBy, mu2.wCName AS UpdByCName, awp.UpdDT 
	FROM SUNERP.dbo.AgentWynnPointSpecialSet awp 
	INNER JOIN RollsMary.dbo.mAgent ma ON awp.AgentCodeIn = ma.wAgentCodeIn AND ma.wStatus = 'A'
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = awp.CompNo
	LEFT JOIN RollsMary.dbo.mUsr mu1 ON mu1.RowID = awp.CrtBy
	LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID = awp.UpdBy
	LEFT JOIN SUNERP.dbo.AgentAccTypeSnapshot aats on aats.AgentCodeIn = awp.AgentCodeIn AND awp.EffectYearMth =aats.YearMth -- OP#27709 2019-05-09 新會藉] 需要新加一個功能 (特批永利積分通用設定管理),返回批核時卡類
	WHERE (ISNULL(@pAgentCodeIn, '') = '' OR ma.wAgentCodeIn = @pAgentCodeIn)
	 -- AND (ISNULL(@pCompNo, 0) = 0 OR mc.wCompNo = @pCompNo)
	  AND (ISNULL(@pRecStatus, '') = '' OR awp.RecStatus = @pRecStatus) 	
	  AND (@pFDate IS NULL OR awp.CrtTimestamp >= @pFDate) AND
                    (@pTDate IS NULL OR awp.CrtTimestamp <= @pTDate) 
	),tCount AS(
		SELECT RecordCount = COUNT(*) FROM tResult
	)
	SELECT *
		FROM tResult,tCount
		  --ORDER BY tResult.RowID
		ORDER BY
        CASE WHEN CHARINDEX('|CrtTimestamp_DESC|',@pSort) = 1
		THEN tResult.CrtTimestamp
		END DESC,
		CASE WHEN CHARINDEX('|CrtTimestamp|',@pSort) = 1
		THEN tResult.CrtTimestamp  
		END ,    
		CASE WHEN CHARINDEX('|EffectYearMth_DESC|',@pSort) = 1
		THEN tResult.EffectYearMth
		END DESC,
		CASE WHEN CHARINDEX('|EffectYearMth|',@pSort) = 1
		THEN tResult.EffectYearMth  
		END ,
		CASE WHEN CHARINDEX('|ExpiredYearMth_DESC|',@pSort) = 1
		THEN tResult.ExpiredYearMth
		END DESC,
		CASE WHEN CHARINDEX('|ExpiredYearMth|',@pSort) = 1
		THEN tResult.ExpiredYearMth  
		END,
		CASE WHEN CHARINDEX('|CompCName_DESC|',@pSort) = 1
		THEN tResult.CompCName
		END DESC,
		CASE WHEN CHARINDEX('|CompCName|',@pSort) = 1
		THEN tResult.CompCName  
		END,
		CASE WHEN CHARINDEX('|RecStatus_DESC|',@pSort) = 1
		THEN tResult.RecStatus
		END DESC,
		CASE WHEN CHARINDEX('|RecStatus|',@pSort) = 1
		THEN tResult.RecStatus  
		END,
		CASE WHEN CHARINDEX('|CrtByCName_DESC|',@pSort) = 1
		THEN tResult.CrtByCName
		END DESC,
		CASE WHEN CHARINDEX('|CrtByCName|',@pSort) = 1
		THEN tResult.CrtByCName  
		END,
		CASE WHEN CHARINDEX('|UpdByCName_DESC|',@pSort) = 1
		THEN tResult.UpdByCName
		END DESC,
		CASE WHEN CHARINDEX('|UpdByCName|',@pSort) = 1
		THEN tResult.UpdByCName  
		END,
		CASE WHEN CHARINDEX('|Remark_DESC|',@pSort) = 1
		THEN tResult.Remark
		END DESC,
		CASE WHEN CHARINDEX('|Remark|',@pSort) = 1
		THEN tResult.Remark  
		END,
		CASE WHEN CHARINDEX('|AgentCodeDisplay_DESC|',@pSort) = 1
		THEN tResult.AgentCodeDisplay
		END DESC,
		CASE WHEN CHARINDEX('|AgentCodeDisplay|',@pSort) = 1
		THEN tResult.AgentCodeDisplay  
		END,
		------More than one
		CASE WHEN CHARINDEX('|CrtTimestamp_DESC|',@pSort) > 1
		THEN tResult.CrtTimestamp
		END DESC,
		CASE WHEN CHARINDEX('|CrtTimestamp|',@pSort) > 1
		THEN tResult.CrtTimestamp  
		END ,    
		CASE WHEN CHARINDEX('|EffectYearMth_DESC|',@pSort) > 1
		THEN tResult.EffectYearMth
		END DESC,
		CASE WHEN CHARINDEX('|EffectYearMth|',@pSort) > 1
		THEN tResult.EffectYearMth  
		END ,
		CASE WHEN CHARINDEX('|ExpiredYearMth_DESC|',@pSort) > 1
		THEN tResult.ExpiredYearMth
		END DESC,
		CASE WHEN CHARINDEX('|ExpiredYearMth|',@pSort) > 1
		THEN tResult.ExpiredYearMth  
		END,
		CASE WHEN CHARINDEX('|CompCName_DESC|',@pSort) > 1
		THEN tResult.CompCName
		END DESC,
		CASE WHEN CHARINDEX('|CompCName|',@pSort) > 1
		THEN tResult.CompCName  
		END,
		CASE WHEN CHARINDEX('|RecStatus_DESC|',@pSort) > 1
		THEN tResult.RecStatus
		END DESC,
		CASE WHEN CHARINDEX('|RecStatus|',@pSort) > 1
		THEN tResult.RecStatus  
		END,
		CASE WHEN CHARINDEX('|CrtByCName_DESC|',@pSort) > 1
		THEN tResult.CrtByCName
		END DESC,
		CASE WHEN CHARINDEX('|CrtByCName|',@pSort) > 1
		THEN tResult.CrtByCName  
		END,
		CASE WHEN CHARINDEX('|UpdByCName_DESC|',@pSort) > 1
		THEN tResult.UpdByCName
		END DESC,
		CASE WHEN CHARINDEX('|UpdByCName|',@pSort) > 1
		THEN tResult.UpdByCName  
		END,
		CASE WHEN CHARINDEX('|Remark_DESC|',@pSort) > 1
		THEN tResult.Remark
		END DESC,
		CASE WHEN CHARINDEX('|Remark|',@pSort) > 1
		THEN tResult.Remark  
		END,
		CASE WHEN CHARINDEX('|AgentCodeDisplay_DESC|',@pSort) > 1
		THEN tResult.AgentCodeDisplay
		END DESC,
		CASE WHEN CHARINDEX('|AgentCodeDisplay|',@pSort) > 1
		THEN tResult.AgentCodeDisplay  
		END
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END

GO
