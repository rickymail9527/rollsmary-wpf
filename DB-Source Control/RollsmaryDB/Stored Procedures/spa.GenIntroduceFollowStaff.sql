SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenIntroduceFollowStaff] ( 
	@pAgentCodeIn VARCHAR(14), 
	@pTemplateType VARCHAR(50) 
	/* 
		-- Just for trigger queue to use SMS engine generate SMS. 
		-- 2018-03-23 R#45990,R#16177,Feature 新開戶及新會籍SMS 介紹助理部分 
		-- sp: [spa].[GenIntroduceFollowStaffSMS] call [spa].[SetQueProcs] 后 eQueProcs 要一個觸發 
	*/ 
) 
AS 
BEGIN 
	SET NOCOUNT ON; 
 
	-- Just for trigger queue to use SMS engine generate SMS. 
 
END
GO
