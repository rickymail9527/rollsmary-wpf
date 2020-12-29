SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetAgentBenefits]
	@pAgentCodeIn	VARCHAR(14) = ''

	/*
	版面: FOR SUNPEOPLE API
	exec [spq].[GetAgentBenefits] '4000029818'

	2020-06-10 OP#38618,[新會籍] 禮遇清單新增兌換日期
	*/
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE 
    @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn	

	/*
	DECLARE @sResult TABLE (
			AgentCodeIn VARCHAR(14) ,
			ImportRid BIGINT ,
			ConditionValue VARCHAR(50) ,
			BenefitCategory VARCHAR(50) ,
			BenefitTypeName NVARCHAR(100) ,
			BenefitTypeIconUrl VARCHAR(500) ,
			CountTotal INT ,
			CountUnused INT ,
			CountExchanging INT ,
			CountExchanged INT ,
			RecStatus CHAR(1) ,
			UpdDT DATETIME2(7),
			UsedTime DATETIME2(7)
	)
	--*/

	SELECT 
           AgentCodeIn ,
           ImportRid ,
           ConditionValue ,
           BenefitCategory ,
           BenefitTypeName ,
           BenefitTypeIconUrl ,
           CountTotal ,
           CountUnused ,
           CountExchanging ,
           CountExchanged ,
           RecStatus ,
           UpdDT,
		   UsedTime
		   FROM  SUNERP_Warehouse.dbo.AgentBenefits
		   WHERE AgentCodeIn = @sAgentCodeIn
	
END


GO
