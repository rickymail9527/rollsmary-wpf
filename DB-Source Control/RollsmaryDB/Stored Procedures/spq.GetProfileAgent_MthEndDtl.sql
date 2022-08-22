SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_MthEndDtl]
(
/*
 版面: OP#23173 Agent 個人化設定Dtl 取是否有下線預設, Agent信息等

 exec  [spq].[GetProfileAgent_MthEndDtl]  '1000010180'


*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sIsIncludeDnSet VARCHAR(1) = 'N',--下線預設, 只有股東/市場部戶口先顯示
			@sIsMDAgent VARCHAR(1),--股東
			@sDiscountPoint DECIMAL(4,4),--
			@sShareDiscountPoint  DECIMAL(4,4),
			@sAgentDiscountPoint DECIMAL(4,4);

	SET @sIsMDAgent = [dbo].[fnIsMDAgent](@pAgentCodeIn);

	--股東
	 IF @sIsMDAgent = 'Y' OR EXISTS( SELECT e.wAgentCodeIn AS wAgentCodeInCapital
       FROM dbo.eCreditTran e
       INNER JOIN (
              SELECT wAgentCodeIn,
                     e.wCurrCode,
                     max(wCurDateTime) AS wInputDateTime
              FROM dbo.eCreditTran e
              WHERE convert(VARCHAR(8), wCurDateTime, 112) <= dbo.fnUTC8Now()
              GROUP BY wAgentCodeIn,
                     e.wCurrCode
              ) c
              ON e.wAgentCodeIn = c.wAgentCodeIn
                     AND e.wCurrCode = c.wCurrCode
                     AND e.wCurDateTime = c.wInputDateTime
       WHERE (
                     e.wCapitalAmt > 0
                     OR e.wForeignCapitalAmt > 0
                     )
              AND Convert(VARCHAR(8), e.wCurDateTime, 112) <= dbo.fnUTC8Now()
			  AND c.wAgentCodeIn = @pAgentCodeIn )
	BEGIN
		SET @sIsIncludeDnSet = 'Y';
	END



	SET @sDiscountPoint = 0.7;
	SET @sShareDiscountPoint = 0.7;
	SET @sAgentDiscountPoint = 0.7;
	SELECT ma.wAgentCodeIn, 
		ma.wAgentCode_Display,
		ma.wAgentCode,
		ma.wAgentCode_Old,
		@sIsIncludeDnSet AS wIsIncludeDnSet, --下線預設
		@sDiscountPoint AS wDiscountPoint, 
		@sShareDiscountPoint AS wShareDiscountPoint,
		@sAgentDiscountPoint AS wAgentDiscountPoint
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AGENT'


END
GO
