SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentEditDetail]
(
	@pAgentCodeIn		NVARCHAR(20)
)
 /*
   版面:戶口->戶口列表  OP#24381，曾轉線或停用或更改過戶主姓名
   2020-06-05 Create SP

   exec [spq].[GetAgentEditDetail] '1000010223'
 */
AS
BEGIN
	SET NOCOUNT ON;
	/*
		DECLARE @Result TABLE 
		(
			wAgentCodeIn VARCHAR(14),  
			wAgentCode_Old NVARCHAR(20),  --戶口編號
			wCName NVARCHAR(50),		  --中午名字
			wUpdt DATE,				      --更新日期
			wTime VARCHAR(20),		      --時間
			wEditContentStr NVARCHAR(500),--修改內容
			wUpdByCName NVARCHAR(50)	  --經手人
		) 
		Select * from @Result
	--*/
		;WITH cteAgentEditInfo AS(
		 SELECT ma.wAgentCodeIn, 
		 ma.wAgentCode_Old,
		 ma.wCName,
		 CONVERT(DATE,stl.UpdDT) AS wUpdt,
		 CONVERT(VARCHAR(5),stl.UpdDT,8) AS wTime,
		 CASE WHEN stl.SupportType ='CHANGE_AGENTLINE' THEN N'更改戶口編號(原戶口編號)'
		      WHEN  stl.SupportType ='DISABLE_AGENT'   THEN N'更改狀態(停用)' 
			  WHEN  stl.SupportType ='CHANGE_AGENTNO'  THEN N'更改戶口編號(原戶口編號)' 
			  END AS  wEditContentStr ,
		 mu.wCName AS wUpdByCName
		 FROM  [SUNERP_Log].[dbo].[SupportToolsLog]  stl 
		 INNER JOIN dbo.mAgent ma  ON  ma.wAgentCodeIn = stl.AgentCodeIn
		 LEFT JOIN dbo.mUsr mu ON mu.RowID = stl.UpdBy
		 WHERE  stl.AgentCodeIn = @pAgentCodeIn
		 UNION ALL
         SELECT ma.wAgentCodeIn, 
		 ma.wAgentCode_Old,
		 ma.wCName,
		 CONVERT(DATE,masl.wUpdDt) AS wUpdt,
		 CONVERT(VARCHAR(5),masl.wUpdDt,8) AS wTime,
		 N'更改狀態(停用)' AS  wEditContentStr,
		 mu.wCName AS wUpdByCName
		 FROM  dbo.mAgentStatusLog masl
		 INNER JOIN dbo.mAgent ma ON  ma.wAgentCodeIn =masl.wAgentCodeIn
		 LEFT JOIN dbo.mUsr mu ON mu.RowID = masl.wUpdBy
		  WHERE  masl.wAgentCodeIn = @pAgentCodeIn 
		        AND masl.wStatus = 'T'
		)
		SELECT 	aei.wAgentCodeIn,  
			aei.wAgentCode_Old ,
			aei.wCName,wUpdt,wTime,
			aei.wEditContentStr ,
			aei.wUpdByCName 
		FROM  cteAgentEditInfo aei 
		ORDER BY aei.wUpdt DESC ,aei.wTime DESC 
	
END
GO
