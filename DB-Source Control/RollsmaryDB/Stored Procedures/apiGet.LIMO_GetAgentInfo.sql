SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[LIMO_GetAgentInfo]
(	
	-- exec apiGet.LIMO_GetAgentInfo '','AA1'
	-- exec apiGet.LIMO_GetAgentInfo '1000010180',''
	-- exec apiGet.LIMO_GetAgentInfo '',N'001組 1'
	

	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pAgentCode		NVARCHAR(50)		-- 戶口 (必填)
)
AS
BEGIN
	SET NOCOUNT ON
	
	declare @sRtnLst as TABLE
	(
		wAgentCodeIn		VARCHAR(14)		NOT NULL,	-- AgentCodeIn
		wAgentCode			NVARCHAR(20)	NOT NULL,	-- AgentCode
		wAgentCode_Old		NVARCHAR(20)	NOT NULL,	-- AgentCodeOld
		wAgentCode_Src		NVARCHAR(20)	NOT NULL,	-- AgentCode_Src
		wAgentCName			NVARCHAR(50)	NOT NULL,	-- Agent中文名稱
		wAgentEName			NVARCHAR(40)	NOT NULL,	-- Agent English Name
		wAgentCode_Display	NVARCHAR(30)	NOT NULL,	-- Agent Display
		wTel				NVARCHAR(150)	NOT NULL,	-- Telephones
		wAccountType		VARCHAR(10)		NOT NULL,	-- 級別, 1 - 7 see below
		wAccountTypeName	NVARCHAR(30)	NOT NULL,	-- 級別Title
		wCreateDate			DATE			,			-- 開戶日期
		wUpdDt				DATETIME2(7)	,			-- Last update Datetime		
		wStatus				VARCHAR(1)		NOT NULL	-- 狀態 A/T		
	);
	
	
	-- dhml
	--select * from @sRtnLst
	--return	
		
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--Find AgentCodeIn if use key to search

	IF ISNULL(@pAgentCodeIn, '') = ''
		AND NOT ISNULL(@pAgentCode, '') = ''
	BEGIN
		SELECT Top 1 @sAgentCodeIn = wAgentCodeIn 
		FROM mAgent a with (nolock)
		WHERE
			wType in ('AGENT') 	
			and (wAgentCode_Old=@pAgentCode
				  or wAgentCode=@pAgentCode
				 )
		ORDER BY wType
	END

	-------------------------------------------------------------------------------------
	-- Checking
	-- 如果LIMO 射 TYPE = AUTH 的 AgentCodeIn 給Rollsmary 時, Rollsmary 直接 return error
	declare
		@sChkType varchar(50)

	Select @sChkType=wType from mAgent with (nolock) where wAgentCodeIn=@sAgentCodeIn
	if @sChkType='AUTH' or @sChkType is null
	begin
		select * from @sRtnLst
		return	
	end
	SELECT 
		a.wAgentCodeIn,
		a.wAgentCode,		
		isnull(a.wAgentCode_Old, '') as wAgentCode_Old,		
		a.wCName as wAgentCName,
		a.wEName as wAgentEName,
		a.wAgentCode_Display,
		isnull(a.wTel,'') as wTel,
		a.wAccountType,
		l.wTitle as wAccountTypeName,		
		a.wStatus	
	FROM 
		mAgent a with (nolock)
	inner join 
		mLookUp l on l.wCode = LEFT(a.wAccountType , 1)
	where 
		a.wType='AGENT' 
		and l.wType ='AGENT_ACCT_CADE'
		and a.wAgentCodeIn = @sAgentCodeIn			
END




GO
