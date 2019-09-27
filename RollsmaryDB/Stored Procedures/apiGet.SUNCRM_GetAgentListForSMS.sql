SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentListForSMS]
(
	/*
		SUN CRM 1.23 GetAgentListForSMS
	*/

	@pSearchKeyword AS		NVARCHAR(20),
	@pUsrId AS VARCHAR(15),
	@pIsAllowWildcardSearch  VARCHAR(1) = 'Y'   --OP#15851 GetAgentListForSMS isAllowWildcardSearch : "Y" /"N"  這個值是用來判斷這次search 時, 是否允使用 "*" 作為 widecard 符號來做search.
)
AS
BEGIN

	DECLARE @sAgentLst TABLE ( [wAgentCodeIn] varchar(14), [wAgentCode_Display] nvarchar(30), [wCName] nvarchar(50), [wMDBOSS_CName] nvarchar(30) , [wIsResponsibleAgent] CHAR(1))

	INSERT INTO @sAgentLst
	EXEC apiGet.SUNCRM_GetAgentCodeIn @pSearchParam = @pSearchKeyword ,@pUsrId = @pUsrId, @pIsAllowWildcardSearch = @pIsAllowWildcardSearch-- nvarchar(20)
		
	-- Exclude V line Agent by Luis 2018-07-05
	DELETE sal
	--SELECT * 
	FROM @sAgentLst sal
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = sal.wAgentCodeIn
	WHERE ma.wLineGrp = 'V'
	/*
	
	3. return 要comment 部份的 data 位置/解說如下 : 
	"comment" : "帳戶編號 : [{mAgent.wAgentCode_Display}] + (rollsmary://{mAgent.wAgentcodein})   /*[(AA)001組 1](rollsmary://1000010180) 在sms上會變成可以click 的hyperlink*/
	戶口姓名 : {mAgent.wCName} + ' ' + ({mAgent.wNickName})
	幕後老闆 : {mAgent.wCName (MDBoss記錄上的)} + ' ' +  ({mAgent.wNickName (MDBoss記錄上的)})  /*有MD幕老的情況下才show*/
	級別 : {mAgent.wAgentType}
	身份 : {玩家/代理/股東/二線玩家/二線代理} /*這個跟目前進/離場SMS使用的身份表示方式*/
	類型 : {[大額]/[直接授信]/[新開戶]} + {mAgentCategory.wType}   /*會多於一個label, 而 {mAgentCategory.wType} 是部門為戶口定義的類型, {[大額]/[直接授信]/[新開戶]} 附加目前要另包含的類型, 目前有3個*/
	性別 : {mAgent.wSex}
	語言 : {mAgent.wLang1}
	上線編號 : [{mAgent.wAgentCode_Display}] + (rollsmary://{mAgent.wAgentcodein})
	上線姓名 : {mAgent.wCName} + ' ' + ({mAgent.wNickName})
	上線幕後老闆 : {mAgent.wCName (MDBoss記錄上的)} + ' ' +  ({mAgent.wNickName (MDBoss記錄上的)})  /*有MD幕老的情況下才show*/
	跟進人員/組別 : 
	{mAgentFollow.wDeptRid} + '-' + [mAgentFollow.wTeamRid]  /*by team > member 的display方式, 只需要show wIsMainInChange = 'Y' 的記錄, 跟進人可以多於一個*/
	'-' {mUsr.wCName} + ' ' +  {mUsr.wName} + '(主)'"
	
	*/
	
	SELECT al.wAgentCodeIn
	,ma.wAgentCode_Display
	,ma.wCName
	,ma.wNickName
	,ISNULL(maMD.wCName,'') AS wMDBOSS_CName
	,ISNULL(maMD.wNickName,'') AS wMDBOSS_NickName 
	,ma.wAccountType
	,(SELECT ai.wAgentIdentity FROM dbo.fnGetAgentIdentity(al.wAgentCodeIn)ai ) AS wAgentIdentity
	,ma.wSex
	,ma.wLang1
	,maUp.wAgentCodeIn AS wLvlAgentCodeIn
	,maUp.wAgentCode_Display AS wLvlAgentCode_Display
	,maUp.wCName AS wLvlCName
	,maUp.wNickName AS wLvlNickName
	,ISNULL(maUpMD.wCName,'') AS wLvlMDBOSS_CName
	,ISNULL(maUpMD.wNickName,'') AS wLvlMDBOSS_NickName 
	FROM @sAgentLst al
	INNER JOIN dbo.mAgent ma WITH (NOLOCK)
	ON al.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mAgent maMD WITH (NOLOCK)
	ON maMD.wType = 'AUTH'
	AND maMD.wAuthIdentity = 'MDBOSS'
	AND ma.wAgentCodeIn = maMD.wUpLvlAgentCodeIn
	AND maMD.wStatus = 'A'
	INNER JOIN mAgent maUp WITH (NOLOCK)
	ON ma.wUpLvlAgentCodeIn = maUp.wAgentCodeIn
	LEFT JOIN dbo.mAgent maUpMD WITH (NOLOCK)
	ON maUpMD.wType = 'AUTH'
	AND maUpMD.wAuthIdentity = 'MDBOSS'
	AND maUp.wAgentCodeIn = maUpMD.wUpLvlAgentCodeIn
	AND maUpMD.wStatus = 'A'
END
GO
