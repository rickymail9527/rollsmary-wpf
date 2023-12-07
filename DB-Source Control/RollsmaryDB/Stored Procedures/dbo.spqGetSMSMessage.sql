SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetSMSMessage] 

(
	/*
		exec dbo.spqGetSMSMessage 1001535173
	*/
	@pRefRowID as bigint
	
)
WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL  Read Uncommitted
	
	create table #tmpTable
         (
		   RowID		bigint,
		   wRefRowID	bigint,
           wLang		varchar(5),
		   wMessage		nvarchar(4000) not null
		 )

	-- EDMX
	/*
	Select 
			cast(1 as bigint)			as RowID, 
			cast(1 as bigint)			as wRefRowID, 
			cast('' as varchar(5))		as wLang, 
			cast('' as nvarchar(4000))	as wMessage
	return 
	*/
	DECLARE @sIsUAT varchar(1)='Y'	
	insert into #tmpTable(RowID, wRefRowID, wLang, wMessage)
			
			SELECT  sm.RowID , sm.wRefRowID , sm.wLang , 			
			(case when @sIsUAT='N' And 
						sh.wType in ('SMS_TELB_NEWCUSTOMER','SMS_TELB_RESETPW','SMS_TELB_AGENT_WEBPW','SMS_TELB_OTBUYCHIP') then 
						'' else sm.wMessage end) as wMessage
			FROM eSMSMessage sm (NOLOCK)
			inner join eSMSDtl sd on sm.wLang =sd.wLang and sm.wRefRowID =sd.wRefRowID 
			inner join eSMS sh on sh.RowID =sd.wRefRowID 
			where sm.wRefRowID =@pRefRowID 

	-- Return 
	
	Select RowID, wRefRowID, wLang, wMessage 
	from #tmpTable 
	

IF OBJECT_ID('tempdb..#tmpTable') IS NOT NULL
		DROP TABLE  #tmpTable

END


GO
