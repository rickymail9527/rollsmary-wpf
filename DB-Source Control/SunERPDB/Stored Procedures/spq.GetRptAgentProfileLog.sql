SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE   PROCEDURE [spq].[GetRptAgentProfileLog](

/*
 EXEC  spq.GetRptAgentProfileLog '', '', '', ''

*/
@pFDate         DATETIME,        --起始時間
@pTDate         DATETIME,        --結束時間
@pLogGroup      VARCHAR(50),    --修改類型
@pAgentCodeIn   VARCHAR(14)      --戶口
)
AS
BEGIN
	SET NOCOUNT ON;
    --RowID AgentCodeIn股東 LogGroup修改類型 LogType類型  下線DownAgentCodeIn UpdDT修改日期 
	--RecOldDesc原設定 改為RecNewDesc  UpdPlatform  操作人
    SELECT  ROW_NUMBER() OVER ( ORDER BY apfd.UpdDT DESC ) AS RowID , ma.wCName AS AgentName,
	lu. RecDesc AS LogGroup,lut.RecDesc AS LogType ,
		  mad.wCName AS DownAgentName,apfd.UpdDT,apfd.RecOldDesc,apfd.RecNewDesc,apfd.UpdPlatform,ma.wCName AS Operator
	FROM SUNERP_Log.dbo.AgentProfileLogDtl  apfd
	LEFT JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = apfd.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent AS mad ON mad.wAgentCodeIn = apfd.DownAgentCodeIn
	LEFT JOIN Sunerp.dbo.LookUpItem AS lu ON lu.RecCode=apfd.LogGroup AND lu.Title='LOG_GROUP'
	LEFT JOIN Sunerp.dbo.LookUpItem AS lut ON lut.Title=apfd.LogType 
	WHERE    (ISNULL(@pAgentCodeIn,'') = '' OR apfd.AgentCodeIn = @pAgentCodeIn) AND
			 (ISNULL(@pFDate,'') = '' OR CONVERT(DATE,apfd.UpdDT) >= @pFDate) AND
			 (ISNULL(@pTDate,'') = ''   OR CONVERT(DATE,apfd.UpdDT) <= @pTDate) AND
			 (ISNULL(@pLogGroup,'') = ''  OR  apfd.LogGroup = @pLogGroup)
END

GO
