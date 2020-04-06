SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetAgentSummary_Exist] (
	/*
		exec test.GetAgentSummary_Exist N'AA1',N'','','',''
		exec test.GetAgentSummary_Exist N'華哥',N'華哥','華哥','',''
	*/
	@pAgentCode AS NVARCHAR(20),
	@pAgentCName AS NVARCHAR(60),
	@pAgentEName AS NVARCHAR(80),
	@pAgentCodeIn VARCHAR(14),
	@pUserLineGrp AS NVARCHAR(80)
	)
AS
BEGIN
	SET NOCOUNT ON

	-- 如果AgentCode 一樣唔需要CHECK CNAME / ENAME

	SET @pAgentCode = ISNULL(@pAgentCode, '')
	SET @pAgentCName = ISNULL(@pAgentCName, '')
	SET @pAgentEName = ISNULL(@pAGentEName, '')
	SET @pUserLineGrp = ISNULL(@pUserLineGrp, '')

	/*
	-- 2016-04-21:  remark by Lego (due to change the requestment)
	declare @sIsEnableGroupNo_V varchar(1)
	Select @sIsEnableGroupNo_V =wValue from mSysTable with (nolock) where wItemCode='IS_ENABLE_AGENT_GROUPNO_V' and wValue='Y' 

	if  (isnull(@sIsEnableGroupNo_V,'N') ='Y' and 
		 isnull(@pAgentCode,'')<>'' and 
		 PATINDEX('%[^a-zA-Z0-9]%', isnull(@pAgentCode,''))=0     -- Accept Only case ===> 0-9/A-Z/a-z
		 )
	begin
		declare @sLength int
		declare @sCnt int
		declare @sIsExistDigit bit
		declare @sNewSearchText nvarchar(20)	
		set @sIsExistDigit=0
		set @sCnt =1
		set @sLength =len(@pAgentCode)
		while @sCnt<=@sLength
		begin
			if (isnumeric(SUBSTRING(@pAgentCode, @sCnt, 1)) = 1)
			begin
				set @sIsExistDigit = 1
				set @sCnt =@sCnt + 1
			end
			else
				break
		end
		if (@sIsExistDigit=1) and @sCnt < 4
		begin		
			set @pAgentCode = Replicate('0', 4 - @sCnt) + @pAgentCode
		end	
	end
	--------------------------------------------------------------------
	*/

	IF ISNULL(@pAgentCodeIn, '') = ''
		AND NOT ISNULL(@pAgentCode, '') = ''
	BEGIN
		SELECT '1'
		DECLARE @sAgentCodeIn VARCHAR(14) = ''
    
		SELECT @sAgentCodeIn = wAgentCodeIn
		FROM mAgent
		WHERE wStatus IN ('A', 'I')
			AND (
				wAgentCode = @pAgentCode
				OR wAgentCode_Old = @pAgentCode
				OR wAgentCode_Src = @pAgentCode
				--OR wCName = @pAgentCName
				--OR wEName = @pAgentEName
				)
			AND (wType NOT IN ('AUTH'))
			AND (@pUserLineGrp = '' OR @pUserLineGrp IN (wLineGrp, wViewGrp))

		SELECT @sAgentCodeIn

		IF ISNULL(@sAgentCodeIn ,'') != ''
		BEGIN
			SELECT @sAgentCodeIn AS wAgentCodeIn
		END      
		ELSE
		BEGIN
			SELECT CASE WHEN wType = 'AUTH' THEN wUpLvlAgentCodeIn ELSE wAgentCodeIn END AS wAgentCodeIn 
			FROM mAgent
			WHERE wStatus IN ('A', 'I')
				AND (
					wCName LIKE '%' + @pAgentCName + '%'
					OR wEName Like '%' + @pAgentEName + '%'
					)
				AND ((wType NOT IN ('AUTH')) OR (wType = 'AUTH' AND wAuthIdentity IN ('AUTH', 'MDBOSS')))      
				AND (@pUserLineGrp = '' OR wLineGrp=@pUserLineGrp)
		END      
	END
END
GO
