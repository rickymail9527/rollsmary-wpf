SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[CRMDB_GetAgentHSCredit]
(	
	-- CRM Dashboard
	-- 8. GetAgentHSCredit
	-- exec apiGet.CRMDB_GetAgentHSCredit '1000010180'	
	@pAgentCodeIn	VARCHAR(14)		-- AgentCodeIn
	
)
AS
BEGIN
	SET NOCOUNT ON
	-- dhml
	
	--declare @sRtnLst as TABLE
	--(	
	--	wLabel	NVARCHAR(20),
	--	wLabelDescription nvarchar(100)	NOT NULL,
	--	wTextColor VARCHAR(20),
	--	wBGColor VARCHAR(20)
	--);	
	--select * from @sRtnLst
	--return	
	


	CREATE TABLE #AgentCreditLabel_Rtn (
		wAgentCodeIn VARCHAR(14),
		wLabel NVARCHAR(20),
		wSeq INT,
		wTextColor VARCHAR(20),
		wBGColor VARCHAR(20),
		wTitle NVARCHAR(100)
	);

	
	insert into #AgentCreditLabel_Rtn (wAgentCodeIn, wLabel,	wSeq, wTextColor, wBGColor,	wTitle)
		EXEC [spq].[GetAgentCreditLabel] @pAgentCodeIn
		
	/*
		01. [復M+次數]					REOWEM
		02. [欠M+有轉碼且30天有回數]		30NORETURNROLLING
		03. [欠M+無轉碼且30天有回數]		30RETURNNOROLLING
		04. [減M]						REDUCEM
		05. [新批額過期]					REOWEM
		06. [欠M+有轉碼且30天無回數]		30RETURNROLLING
		07. [欠M+無轉碼且30天無回數]		30NORETURNNOROLLING
	  **08. [停M]						STOPM
		09. [壞賬]						BADDEBT
		10. [欠M60天無回數]				60NORETURN
		11. [欠M100天或以上]				IOU_OVER100DAYS
	*/
	
	--Return		
	Select 
		wLabel, wTitle as wLabelDescription, wTextColor, wBGColor
	from 
		#AgentCreditLabel_Rtn 
	where 
		wLabel in ('REOWEM', '30NORETURNROLLING',   '30RETURNNOROLLING', 'REDUCEM', 'REOWEM', 
				   '30RETURNROLLING', '30NORETURNNOROLLING', 'BADDEBT', '60NORETURN', 'IOU_OVER100DAYS')
	
	union all	
	-- Special Case to handle
	select 
		'STOPM' as wLabel, l.wTitle as wLabelDescription, 'White' as wTextColor, cast('Black' as varchar(20)) as wBGColor
	from 
		dbo.mAgentExt ext with (nolock)
	inner join 
		(select @pAgentCodeIn as wAgentCodeIn, wTitle
			from 
				dbo.mLookUp with (nolock) 
			where wType='CCCONTACTLABEL' and wCode='STOPM' and wActive='Y') as l on l.wAgentCodeIn=ext.wAgentCodeIn
	where ext.wAgentCodeIn = @pAgentCodeIn and
		ISNULL(ext.wStopM, 'N') = 'Y' AND ISNULL(ext.wCreditBlackList, 'N') = 'N'
	
	
	IF OBJECT_ID('tempdb..#AgentCreditLabel_Rtn') IS NOT NULL
		DROP TABLE #AgentCreditLabel_Rtn
END
GO
