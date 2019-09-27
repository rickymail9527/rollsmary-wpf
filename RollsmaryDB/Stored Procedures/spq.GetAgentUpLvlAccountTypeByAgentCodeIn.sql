SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetAgentUpLvlAccountTypeByAgentCodeIn](
/*
   版面：查數易-手動編輯會籍功能- 獲取Agent上線級別
   exec spq.GetAgentUpLvlAccountTypeByAgentCodeIn '1600011876'
*/
  @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON
   
   DECLARE @sNow	 DATETIME2 = dbo.fnUTC8Now(),
           @sYearMth VARCHAR(6) ;
   SET @sYearMth = CONVERT(VARCHAR(6),YEAR(@sNow) * 100 + MONTH(@sNow))

   SELECT wAgentCodeIn,wAgentCode,wCName, wEName, wAccountType
   FROM mAgent 
   where wAgentCodeIn  IN (
		SELECT TOP 1 wLvlAgentCodeIn 
		FROM dbo.mAgentLevel 
		WHERE wagentcodein = @pAgentCodeIn 
		  AND wlvlagentcodein <> @pAgentCodeIn
		  AND ((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ) OR ISNULL(wExpireYearMth,'') = '') 
		ORDER BY wAgentLevel DESC
	) and wStatus = 'A'
END
GO
