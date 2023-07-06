SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleItemSetOther]
/*
	版面：月結-->月結其他設定記錄Lst

	exec [spq].[GetSettleItemSetOther] N'','',null,'',null,1,20
*/
	@pLineGrp nvarchar(10),
	@pYearMth       AS char(6),
	@pAgentCodeIn varchar(14),
	@pSetCode       AS varchar(15),
	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int
AS
	SET NOCOUNT ON;
	
	SET @pYearMth = ISNULL(@pYearMth, '');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pSetCode = ISNULL(@pSetCode, '');
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
	SET @pPageSize = 0;

	WITH cteAllSettleItemSetOther AS (
	   SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wYearMth, wSetCode, 
	   wValue, wRemark, wUpdBy, wUpdDt, wCurrCode,wFxRate FROM dbo.eSettleItemSetOther AS esiso
	   --UNION ALL
	   --SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wYearMth, wSetCode, 
	   --wValue, wRemark, wUpdBy, wUpdDt, wCurrCode,wFxRate FROM arch.vwSettleItemSetOther AS vsiso
	),
	cteVw 
	AS(	
		Select s.RowID, s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn, s.wYearMth, s.wSetCode, lk.wTitle as wSetName, lk.wDescr as wSetDesc, s.wValue, s.wRemark, s.wUpdBy, s.wUpdDt,
		c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
		p.wCName as wUpdCName, p.wName as wUpdEName,s.wCurrCode,s.wFxRate,		
		a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wAgentCode_Display, a.wLineGrp, a.wSort1, a.wSort2, a.wSort3,
		a.wViewGrp --2017-05-15 R#30577 加上wLineGrp處理
		From cteAllSettleItemSetOther s
		Left Join mCompany c on c.wCompNo = s.wCompNo	
		Left Join mUsr p on p.RowId = s.wUpdBy	
		Left Join mAgent a on a.wAgentCodeIn = s.wAgentCodeIn
		Left Join mLookUp lk on lk.wType ='SETTLE_OTHERSET' and lk.wCode=s.wSetCode
	),cteData
	AS (
		SELECT  [RowID]
		  ,[wCompNo]
		  ,[wCageCodeIn]
		  ,[wAgentCodeIn]
		  ,[wYearMth]
		  ,[wSetCode]
		  ,[wSetName]
		  ,[wSetDesc]
		  ,[wValue]
		  ,[wRemark]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wCompCName]
		  ,[wCompEName]
		  ,[wCompSeq]
		  ,[wUpdCName]
		  ,[wUpdEName]
		  ,[wCurrCode]
		  ,[wFxRate]
		  ,[wAgentCode]
		  ,[wAgentCName]
		  ,[wAgentEName]
		  ,[wAgentCode_Display]
		  ,[wLineGrp]
		  ,[wSort1]
		  ,[wSort2]
		  ,[wSort3]
	  FROM cteVw WHERE (@pLineGrp='' OR wLineGrp=@pLineGrp OR wViewGrp=@pLineGrp) AND --2017-05-15 R#30577 加上wViewGrp處理
	                   (@pYearMth='' OR wYearMth=@pYearMth) AND
					   (@pAgentCodeIn='' OR wAgentCodeIn=@pAgentCodeIn) AND
					   (@pSetCode='' OR wSetCode=@pSetCode)
	  ) ,cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount 
		FROM cteData cd
	)
	SELECT *
		FROM cteData cd
				,cteCnt cc
		ORDER BY wYearMth,wSort1 desc,wSort2 desc,wSort3 desc OFFSET @pPageSize * (@pPageNum - 1) ROWS

		FETCH NEXT @pPageSize ROWS ONLY;
RETURN 0


GO
