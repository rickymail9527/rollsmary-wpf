SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetAgentUpLvlAccountTypeByAgentCodeIn](
/*
   版面：查數易-手動編輯會籍功能- 獲取Agent自身和level3上線信息
   2019-10-25,OP#33639,手動編輯會籍功能優化

   exec spq.GetAgentUpLvlAccountTypeByAgentCodeIn '1600011876'
*/
  @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON
   
   DECLARE @sNow	 DATETIME2 = dbo.fnUTC8Now(),
           @sYearMth VARCHAR(6) ;
   SET @sYearMth = CONVERT(VARCHAR(6), @sNow, 112);


   ;WITH cteAgentBal AS (
		SELECT mab.wAgentCodeIn  
		FROM dbo.mAgentBal mab  
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mab.wAgentCodeIn
		WHERE  (ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0)) > 0 AND ma.wStatus IN ('A', 'I') 
		GROUP BY mab.wAgentCodeIn 
   ),cteLevel3Agent AS (
		SELECT mal.wAgentCodeIn, ma.wAgentCodeIn AS wAgentCodeInLvl, ma.wAgentType AS wAgentTypeLvl,ma.wAccountType  AS wAccountTypeLvl ,ma.wAgentLevel  AS wAgentLevelLvl
		FROM dbo.mAgentLevel mal
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
		WHERE ((mal.wExpireYearMth >= @sYearMth and mal.wEffectYearMth <= @sYearMth ) OR ISNULL(mal.wExpireYearMth,'') = '') AND mal.wAgentLevel = 3
   )
   SELECT ma.wAgentCodeIn,ma.wAccountType,ma.wAgentLevel,ma.wAgentType,wIsShareAgent= CASE WHEN ab.wAgentCodeIn IS NULL THEN 'N' ELSE 'Y' END,
          wAgentCodeInLvl =CASE WHEN ma.wAgentLevel <=3 THEN ma.wAgentCodeIn ELSE malvl.wAgentCodeInLvl END,
		  wAccountTypeLvl = CASE WHEN ma.wAgentLevel <=3 THEN ma.wAccountType ELSE malvl.wAccountTypeLvl END,
		  wAgentLevelLvl = CASE WHEN ma.wAgentLevel <=3 THEN ma.wAgentLevel ELSE malvl.wAgentLevelLvl END,
		  wAgentTypeLvl = CASE WHEN ma.wAgentLevel <=3 THEN ma.wAgentType ELSE malvl.wAgentTypeLvl END,
		  wIsShareAgentLvl= CASE WHEN ma.wAgentLevel <=3 THEN (CASE WHEN ablvl.wAgentCodeIn IS NULL THEN 'N' ELSE 'Y' END) ELSE (CASE WHEN ablvl.wAgentCodeIn IS NULL THEN 'N' ELSE 'Y' END) END
   FROM dbo.mAgent ma 
   LEFT JOIN cteAgentBal ab ON ab.wAgentCodeIn = ma.wAgentCodeIn
   LEFT JOIN cteLevel3Agent malvl ON malvl.wAgentCodeIn = ma.wAgentCodeIn
   LEFT JOIN cteAgentBal ablvl ON ablvl.wAgentCodeIn = malvl.wAgentCodeInLvl
   WHERE ma.wAgentCodeIn = @pAgentCodeIn 
END
GO
