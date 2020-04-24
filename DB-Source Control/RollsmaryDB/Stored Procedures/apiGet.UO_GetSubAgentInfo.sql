SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetSubAgentInfo]
(	
	/*
	Uo Apps 2015, 
	8.1   Get Sub Agent By Create Date (下線管理列表-依開戶日期)
	*/
	/*
		exec [apiGet].[UO_GetSubAgentInfo] '1000010959',''
		exec [test].[UO_GetSubAgentInfo] '1000010959', ''
		exec [apiGet].[UO_GetSubAgentInfo] '1000010180', N'001組 1608'
		exec [apiGet].[UO_GetSubAgentInfo] '1000010180', N'陳'
	*/
	@pAgentCodeIn			VARCHAR(14),
	@pSearchKey				NVARCHAR(100)						
)
AS
BEGIN
	SET NOCOUNT ON;
	/*
    declare @pAgentCodeIn VARCHAR(14)
	declare @sYearMth varchar(6)
	set @sYearMth ='206404'
	set  @pAgentCodeIn ='1000010180'
	SELECT
    		--DISTINCT
			--@sAgentCode as wAgentCode_up, 
			--@pAgentCodeIn as wAgentCodeIn_up, 
			--@sAgentCName as wAgentCName_up,
			--@sAgentLevel as wAgentLevel_up,
			a.wUpLvlAgentCodeIn, 
    		a.wAgentCode, a.wAgentCodeIn, a.wCName AS wAgentCName,
			a.wCreateDate,
			a.wAgentLevel 
		FROM
    		mAgent a
		INNER JOIN
	  
    		dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N') al ON a.wAgentCodeIn = al.wAgentCodeIn
		WHERE
    	--	al.wAgentCodeIn != @pAgentCodeIn
		--AND
    		al.wLevel > 0
		AND
			a.wStatus = 'A' 
		AND
			(@pSearchKey = '' Or replace(a.wAgentCode,' ','') = @pSearchKey Or replace(a.wAgentCode_Old,' ','') = @pSearchKey Or replace(a.wAgentCode_Src,' ','') = @pSearchKey Or
			 replace(a.wCName,' ','') like '%'+@pSearchKey+'%')
		--AND
    	--	ISNULL(a.wSort3,'') = ''

	;with cteLst as (
		select * from dbo.fnGetLevelListWithFilter(NULL, '201604', 'N', 'N', '','1000010180', 0, 'N') al
		WHERE
    			al.wAgentCodeIn != '1000010180'
			AND
    			al.wLevel > 0
	)
	Select m.* from cteLst s
	left join mAgent m on m.wAgentCodeIn=s.wAgentCodeIn
	where m.wStatus in('A')
	*/		

    -- FOR DBML
    
	/*
    SELECT
		wAgentCode_up	= CAST('' AS NVARCHAR(20)), 
        wAgentCodeIn_up	= CAST('' AS VARCHAR(14)), 
        wAgentCName_up	= CAST('' AS NVARCHAR(50)),
		wAgentLevel_up	= CAST(0 AS INT),
		
		-- 直屬上線
		wUpLvlAgentCode   =CAST('' AS NVARCHAR(20)), 
		wUpLvlAgentCodeIn =CAST('' AS VARCHAR(14)), 
		wUpLvlAgentCName  =CAST('' AS NVARCHAR(50)),
		wUpLvlAgentLevel  =CAST(0 AS INT),

    	wAgentCode		= CAST('' AS NVARCHAR(20)), 
        wAgentCodeIn	= CAST('' AS VARCHAR(14)), 
        wAgentCName		= CAST('' AS NVARCHAR(50)),
        wCreateDate		= GETDATE(),
		wAgentLevel		= CAST(0 AS INT)
	RETURN;
    --*/

	DECLARE @sAgentCode		NVARCHAR(20) ,
			@sType			VARCHAR(10),
			@sAgentLevel	INT,
			@sAgentCName	NVARCHAR(50)

	 SELECT @sAgentCode =  ma.wAgentCode, @sType = ma.wType, @sAgentLevel=ma.wAgentLevel, @sAgentCName=ma.wCName FROM mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	DECLARE 
    	@sYearMth varchar(6),
        @sYear varchar(4),
        @sMonth varchar(2)
	SELECT @sYear = MAX(wYear), @sMonth = MAX(wMonth) FROM mSettlePeriod sp WHERE GETDATE() BETWEEN sp.wStartDateTime AND sp.wEndDateTime
	
	--######Testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sYear = '2014' 
		SET @sMonth = '10'
	END
	--######

	SET @sYearMth = @sYear + @sMonth;
	SET @pSearchKey = replace(@pSearchKey, ' ', '')

    -- Result -------------------------------------------------------------------------------------
    ;with cteResult as (
		SELECT
    		DISTINCT
			@sAgentCode as wAgentCode_up, 
			@pAgentCodeIn as wAgentCodeIn_up, 
			@sAgentCName as wAgentCName_up,
			@sAgentLevel as wAgentLevel_up,
			a.wUpLvlAgentCodeIn, 
    		a.wAgentCode, a.wAgentCodeIn, a.wCName AS wAgentCName,
			a.wCreateDate,
			a.wAgentLevel 
		FROM
    		mAgent a
		INNER JOIN
    		dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N') al ON a.wAgentCodeIn = al.wAgentCodeIn
		WHERE
    		al.wAgentCodeIn != @pAgentCodeIn
		AND
    		al.wLevel > 0
		AND
			a.wStatus = 'A' 
		AND
			(@pSearchKey = '' Or replace(a.wAgentCode,' ','') = @pSearchKey Or replace(a.wAgentCode_Old,' ','') = @pSearchKey Or replace(a.wAgentCode_Src,' ','') = @pSearchKey Or
			 replace(a.wCName,' ','') like '%'+@pSearchKey+'%')
	--	AND
    --		ISNULL(a.wSort3,'') = ''
	)
	Select  wAgentCode_up, 
			wAgentCodeIn_up, 
			wAgentCName_up,
			wAgentLevel_up,
			m.wAgentCodeIn as wUpLvlAgentCodeIn,
			m.wAgentCode   as wUpLvlAgentCode,
			m.wCName       as wUpLvlAgentCName,
			m.wAgentLevel  as wUpLvlAgentLevel,
    		c.wAgentCode, 
			c.wAgentCodeIn, 
			c.wAgentCName,
			c.wCreateDate,
			c.wAgentLevel 
	from 
		cteResult c
	inner join 
		mAgent m on m.wAgentCodeIn= c.wUpLvlAgentCodeIn 


    			
	--SELECT @sYearMth, @pAgentCodeIn
    --SELECT * FROM #sResult
    --RETURN;
END



GO
GRANT EXECUTE ON  [apiGet].[UO_GetSubAgentInfo] TO [ITUserSU]
GO
