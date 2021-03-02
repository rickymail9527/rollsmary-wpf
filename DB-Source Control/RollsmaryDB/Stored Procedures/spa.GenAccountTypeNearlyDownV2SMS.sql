SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenAccountTypeNearlyDownV2SMS] ( 
	@pAgentAccountTypeTranV2Rid BIGINT 
	/* 
		-- Just for trigger queue to use SMS engine generate SMS. 
		-- 2018-04-10 R#45597,OP#16177,Feature 新開戶及新會籍SMS 代理升降級訊息 中的即將降級部分 
		-- sp: [spa].[GenSMS_AccountTypeNearlyDownV2] call [spa].[SetQueProcs] 后 eQueProcs 要一個觸發 
	*/ 
) 
AS 
BEGIN 
	SET NOCOUNT ON; 
 
	-- Just for trigger queue to use SMS engine generate SMS. 
 
END
GO
