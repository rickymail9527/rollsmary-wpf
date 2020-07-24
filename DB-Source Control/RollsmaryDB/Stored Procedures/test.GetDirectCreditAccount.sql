SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetDirectCreditAccount]
	-- exec test.GetDirectCreditAccount
AS
BEGIN
	SET NOCOUNT ON
	
	Create table #sTmpAgentList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20),
		wlevel nvarchar(20),
		wAgentLevel nvarchar(300),
		wAllLevelAgentCodeIn varchar(300)
		
	);
	----------------------------------------------------------------------------------------------------
		
	IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL 
		DROP TABLE #sTmpAgentList

END
GO
