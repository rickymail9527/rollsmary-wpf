SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqSearchAgent]
(
	/*
		exec spqSearchAgent '', 'ZXA'
		exec spqSearchAgent '', '001138'
		exec spqSearchAgent '', '001組 138'
		exec spqSearchAgent '', 'A'
		exec spqSearchAgent '', '1v123456'
		exec spqSearchAgent 'CS_GRP', 'KK222'
	*/
	@pLineGrp 			nvarchar(10),
    @pSearchText		NVARCHAR(50),
	@pIncludeInActive	VARCHAR(1)='N'
)
AS
BEGIN
SET NOCOUNT ON

-----
--IF (SELECT CHARINDEX(@pLineGrp +'|', (Select wValue from mSysTable Where wItemCode = 'VIEWGRP_HAVE_SCRIGHT'))) >0 BEGIN
--	SET @pLineGrp = '';
--END
-----

-- Search for V Line (New Format: 2016-04)
-- Search for V Line (New Format: 2016-04)
/* 
-- 2016-04-21:  remark by Lego (due to change the requestment)
declare @sIsEnableGroupNo_V varchar(1)
Select @sIsEnableGroupNo_V =wValue from mSysTable with (nolock) where wItemCode='IS_ENABLE_AGENT_GROUPNO_V' and wValue='Y' 

if  (isnull(@sIsEnableGroupNo_V,'N') ='Y' and 
	isnull(@pSearchText,'')<>'' and PATINDEX('%[^a-zA-Z0-9]%', isnull(@pSearchText,''))=0     -- Accept Only case ===> 0-9/A-Z/a-z
	)
begin
	declare @sLength int
	declare @sCnt int
	declare @sIsExistDigit bit
	declare @sNewSearchText nvarchar(50)	
	set @sIsExistDigit=0
	set @sCnt =1
	set @sLength =len(@pSearchText)
	while @sCnt<=@sLength
	begin
		if (isnumeric(SUBSTRING(@pSearchText, @sCnt, 1)) = 1)
		begin
			set @sIsExistDigit = 1
			set @sCnt =@sCnt + 1
		end
		else
			break
	end
	if (@sIsExistDigit=1) and @sCnt < 4
	begin		
		set @pSearchText = Replicate('0', 4 - @sCnt) + @pSearchText
	end	
end
--------------------------------------------------------------------
*/


DECLARE	@sMatchCnt AS INT
SELECT @sMatchCnt = COUNT(*) FROM mAgent WITH (NOLOCK) 
	WHERE ((@pIncludeInActive='Y' AND wStatus ='I') OR wStatus='A')
		AND wType IN ('AGENT','STORE','STOREC') 
		AND (wAgentCode=@pSearchText or wAgentCode_Old=@pSearchText or wAgentCode_Src=@pSearchText OR wCName = @pSearchText)
		AND (@pLineGrp = '' OR wLineGrp = @pLineGrp OR wViewGrp = @pLineGrp)	
--PRINT @sMatchCnt
IF (@sMatchCnt = 1)
	BEGIN
		SELECT 
    		wAgentCodeIn, wRelateAgentCodeIn, wAgentLevel 
		FROM 
    		mAgent WITH (NOLOCK)
		WHERE 
    		((@pIncludeInActive='Y' AND wStatus ='I') OR wStatus='A')
		AND 
    		wType IN ('AGENT','STORE','STOREC') 
		AND
    		(wAgentCode=@pSearchText or wAgentCode_Old=@pSearchText or wAgentCode_Src=@pSearchText OR wCName = @pSearchText)
		AND 
    		(@pLineGrp = '' OR wLineGrp = @pLineGrp OR wViewGrp = @pLineGrp)
		GROUP BY 
    		wAgentCodeIn, wRelateAgentCodeIn, wAgentLevel
	END
ELSE
	BEGIN
		WITH cteRelatedAuth AS
		(
    		SELECT wAgentCode FROM mAgent WITH (NOLOCK) WHERE wCName LIKE @pSearchText + '%' AND wStatus='A' AND wType='AUTH'
		)

		SELECT 
    		wAgentCodeIn, wRelateAgentCodeIn, wAgentLevel
		FROM 
    		mAgent WITH (NOLOCK)
		WHERE 
    		((@pIncludeInActive='Y' AND wStatus ='I') OR wStatus='A')
		AND 
    		(@pLineGrp = '' OR wLineGrp = @pLineGrp OR wViewGrp = @pLineGrp)
		AND 
    		wType IN ('AGENT','STORE','STOREC')
		AND
    		(        
			wAgentCode LIKE @pSearchText + '%'
			OR
			wAgentCode_Old LIKE @pSearchText + '%'
			OR
			wAgentCode_Src LIKE @pSearchText + '%'
			OR
			wAgentCode IN (SELECT wAgentCode FROM cteRelatedAuth)
			OR
			wTel LIKE @pSearchText + '%'
			OR
			wCName LIKE @pSearchText + '%'
			OR
			wEName LIKE @pSearchText + '%'
			OR
			wIDNo LIKE @pSearchText + '%'
			)
		 GROUP BY 
     		wAgentCodeIn, wRelateAgentCodeIn, wAgentLevel
	END
END
GO
