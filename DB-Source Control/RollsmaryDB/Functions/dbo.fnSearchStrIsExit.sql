SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnSearchStrIsExit](
	/*
		--参数：@inStr 待搜索字串，@fndStr 搜索字串，@doc 分隔符
		-- 例：select dbo.fSearch('1,2,3,4,5,6','3,6,5,8,2',',') 返回0-不匹配，返回1-匹配(@instr中有@fndStr内容)
		--可以用于表搜索，如：
		-- Select *,dbo.fSearch(str,'3,6,5,8,2',',') as 是否匹配 from 表名
		-- @fndStr和@doc两个参数就需要你自己提供了，@inStr可以是数据表里的某个待搜索字段名
	*/
	
	@sAllStr VARCHAR(500),
	@sPartStr VARCHAR(500),
	@doc VARCHAR(5)
)   
	RETURNS INT
AS   
BEGIN   
	

	DECLARE @i INT,@c VARCHAR(500),@fStr VARCHAR(500)
					
	SET @fStr = @sPartStr
					
	WHILE(LEN(@fStr) > 0)
	BEGIN  
		SET @i = Charindex(@doc, @fStr)
		IF(@i = 0)
		BEGIN
			IF(CHARINDEX(@fStr,@sAllStr) > 0)
				RETURN 1
			ELSE
				RETURN 0
		END
		ELSE
		BEGIN
			SET @c = SUBSTRING(@fStr,1,@i-1)
			IF(CHARINDEX(@c,@sAllStr) > 0)
				RETURN 1
			ELSE
				SET @fStr = SUBSTRING(@fStr,@i+LEN(@doc),LEN(@fStr))
		END
	END
					
	RETURN 0
END
GO
