SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [uoa].[GetUoAgentInterest]
(	
	/*
	Uo Apps 2015, 
	4.3  Get Agent Credit Interest Calc  
	貸款批額-計算利息小工具
	*/

	-- exec uoa.GetUoAgentInterest '1000010180', '2014-05-28', '2014-05-30', 'HKD', 10000000
	
	@pAgentCodeIn	VARCHAR(14),	-- AgentCodeIn		
	@pFromDate		DATE,			-- 借入日期
	@pToDate		DATE,			-- 歸還日期
	@pCurrCode		VARCHAR(3),		-- 貨幣碼
	@pIOUAmt		NUMERIC(18,4)	-- 借貸金額
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sInterest NUMERIC(18,4) = 0

	SELECT @sInterest AS wInterest
	return


END
GO
