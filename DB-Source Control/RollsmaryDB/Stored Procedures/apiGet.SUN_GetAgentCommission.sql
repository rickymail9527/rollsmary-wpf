SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE  [apiGet].[SUN_GetAgentCommission]
(	
	/*
	SUN Apps 2016, 
	1.12   Get Agent Commission
	列出戶口個人佣金
	 exec [apiGet].[SUN_GetAgentCommission] '1000010180'
	 exec [apiGet].[SUN_GetAgentCommission] '1000010180','201510'
	*/
	@pAgentCodeIn varchar(14),
	@pYearMth varchar(6)=''
)
AS
BEGIN

	SET NOCOUNT ON

	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(
 --   	wAgentCodeIn			VARCHAR(14),						-- 戶口
	--	wCurrCode				VARCHAR(3),							-- 貨幣
	--	wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate Type
	--	wComm					NUMERIC(18,4) default 0				-- 佣金
	--);
	--select * from @sRtnLst
	--return
	

    DECLARE
    	@sAgentCodeIn varchar(14)

	DECLARE @sCurrLst AS TABLE
	(
		wCurrCode VARCHAR(3)
	)

	declare @sRtnList as TABLE
	(
		wAgentCodeIn		varchar(14),
		wCurrCode			varchar(3),
		wCurrCode_TT		varchar(50),
		wComm				numeric(18,4)
	)

	Create TABLE #sAgentCommAndPoint (		
		wCurrCodeCName	nvarchar(40),
		wCurrCode		varchar(3),
		wTotCommOrg		numeric(18,4) default(0),
		wTotDrinkShareOrg	numeric(18,4) default(0), 
		wTotDrinkNonShareOrg	numeric(18,4) default(0),
		wPaidComm numeric(18,4) default(0)
	)
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime
	
    SET @sAgentCodeIn = @pAgentCodeIn

	INSERT INTO @sCurrLst VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')

	-- User Assigned YYYYMM
	--If @pYearMth !=''
	If @pYearMth !='' and @pYearMth!=CONVERT(varchar(6),Getdate(), 112)
	begin
		Set @sCutOffDate= dateadd(day, -1, dateadd(month, 1, convert(datetime, @pYearMth+'01', 112)))
	end
	else
	begin
		-- Get Current Date of Shift
		Set @sCutOffDate = CONVERT(date, Getdate())
	end

	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	
	--
	-- Get Comm and Point
	insert into #sAgentCommAndPoint (wCurrCodeCName, wCurrCode,	wTotCommOrg, wTotDrinkShareOrg, wTotDrinkNonShareOrg, wPaidComm)
		exec spq.GetAgentPointAndCommByYearMth @pAgentCodeIn, @sYearMth		
	--------------------------------------------------------------------------------------------------------------------------------
	;WITH cteCommNet AS (
		Select 
			@pAgentCodeIn as wAgentCodeIn,
			wCurrCode,	
			wTotCommOrg as wComm
		from 
			#sAgentCommAndPoint
    )	
	
	SELECT  @pAgentCodeIn AS wAgentCodeIn,
			cl.wCurrCode,
			'TT_CURRENCY' AS wCurrCode_TT,
			ISNULL(wComm, 0) AS wComm
	FROM 
			@sCurrLst cl 
			LEFT JOIN cteCommNet AS commNet on commNet.wCurrCode =cl.wCurrCode 
	
	

	IF OBJECT_ID('tempdb..#sDrinkList') IS NOT NULL
		DROP TABLE #sDrinkList
	IF OBJECT_ID('tempdb..#sAgentCommAndPoint') IS NOT NULL
		DROP TABLE #sAgentCommAndPoint		
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling		
	
	
END



GO
