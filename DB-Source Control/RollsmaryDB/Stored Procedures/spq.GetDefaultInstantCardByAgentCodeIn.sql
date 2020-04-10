SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
create PROCEDURE [spq].[GetDefaultInstantCardByAgentCodeIn] 
	@pAgentCodeIn varchar(14)
AS
BEGIN
	SET NOCOUNT ON;	

	DECLARE @sLineGrp nvarchar(10), @sLvlAgentCodeIn varchar(14);
	select @sLineGrp = wLineGrp, @sLvlAgentCodeIn= wUpLvlAgentCodeIn from mAgent where wAgentCodeIn = @pAgentCodeIn

	select top 1 wValue from mSettleInstantSet 
	where 
	wType = 'INST_CARD'
	and (wLvlAgentCodeIn = @sLvlAgentCodeIn or wLvlAgentCodeIn = '')
	and (wOption = @sLineGrp or wOption = '')
	ORDER BY CASE wItemCode
		WHEN 'SYS' THEN 1
		WHEN 'D' THEN 2
		ELSE 3 END desc;

END
GO
