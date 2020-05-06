SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetUpdByforGenOperateDailySMS]
/*
	版面:	營運每日訊息表
	Remark:  生成提示短訊,		@OnGenSMSData  function
*/
@pAgentCodeIn	    as			varchar(14) = NULL,
@pDate				AS			DATETIME = NULL	
AS
BEGIN
	
	SET NOCOUNT ON;

   
		Select t.wUpdBy as wUpdateBy,t.wAgentCodeIn
			FROM eOperateTran t		
				inner join mOperateCompDtl compd on compd.wAgentCodeIn = t.wAgentCodeIn
			Where	(@pAgentCodeIn = '' or t.wAgentCodeIn = @pAgentCodeIn)
				AND @pDate >= DATEADD(dd, DATEDIFF(dd, 0, t.wDate), 0)
			Group BY t.wUpdBy,t.wAgentCodeIn








END


GO
