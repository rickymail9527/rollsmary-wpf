SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [cel].[spqGetCardRecInfo]
	/*
		exec cel.spqGetCardRecInfo 'Y'
		exec cel.spqGetCardRecInfo 'N'
	*/
	@pIsReceive varchar(1)
AS
BEGIN
	SET NOCOUNT ON

	;With TmpCard as (
		select *, (CASE WHEN 
            		(wCardNo LIKE '1680268800______' AND wCardNo > '1680268800150000') OR 
            		(wCardNo LIKE '1680268803______' AND wCardNo > '1680268803020000')
				THEN N'新卡' ELSE N'舊卡' END) as wCardType 
		From mAgentCard Where wIsReceive =@pIsReceive And wStatus = 'A')
	select c.wCardType, c.wCardNo, c.wCName_First, c.wCName_Last, m.wAgentCode_Display as wAgent, m.wTelSMS as wTelSMS
		from TmpCard c left join magent m on m.wAgentCodeIn=c.wAgentCodeIn
		order by c.wCardType, m.wSort1, m.wSort2, m.wSort3		
END


GO
GRANT EXECUTE ON  [cel].[spqGetCardRecInfo] TO [ITUserSU]
GO
