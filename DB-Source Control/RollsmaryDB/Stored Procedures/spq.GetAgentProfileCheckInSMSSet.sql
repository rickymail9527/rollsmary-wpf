SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentProfileCheckInSMSSet]
(
   /*
	  版面：sms 獲取下線接收現金開工信息設定
	  exec [spq].[GetAgentProfileCheckInSMSSet] '1000010180'
	  2019-06-28 更改取下線方式
	  2019-08-20 R#61525,OP#32952 股東下線設定 附屬功能 提示優化, 如股東沒有開啟股東下線功能，不提示股東下線相關提示
	  2019-08-27 R#61729,OP#33119 股東下線設定, 股東接收現金開工信息的下線獨立戶口logic的修改:如果股東設定了下線獨立戶口接收現金開工信息,就需要發給股東


	  Remark: 
	  如果AA1 是股東， AA10是股東的直接下線

      現在是AA10轉碼(即是下線轉碼)
	  (1).對於AA1來說,如果AA1在編輯戶口勾選了收下線訊息（轉碼及上下數） 或者 AA1在個人化設定了獨立戶口AA10接收現金開工信息，就需要發SMS給AA1
	  (2).對於AA10來說，本身已經一定會發，所以不需要做任何處理

	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	EXEC SUNERP.spq.GetAgentProfileCheckInSMSSet @pAgentCodeIn = @pAgentCodeIn 
	
END
GO
