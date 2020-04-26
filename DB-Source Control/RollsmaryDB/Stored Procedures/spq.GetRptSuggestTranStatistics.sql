SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	客人特徵及部門備註統計報表
*/
CREATE PROCEDURE [spq].[GetRptSuggestTranStatistics]
(
	/*
		exec spqGetRptSuggestTranStatistics  '2014', '02', '2014', '02','DEPT',''
		exec spqGetRptSuggestTranStatistics  '2014', '02', '2014', '02','USER',''
		exec spqGetRptSuggestTranStatistics  '2014', '02', '2014', '02','COMP',''
		
	*/
	@pFromYear varchar(4), 
	@pFromMonth varchar(2),	
	@pToYear varchar(4), 
	@pToMonth varchar(2),	
	@pType			varchar(10),
	@pLineGrp nvarchar(10)
)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sSuggestTranStatistics TABLE
 --   (	
 --       wCName		nvarchar(20),
 --       wYearMth varchar(6),        
 --       wCount		bigint 

 --   );	
 --SELECT * FROM @sSuggestTranStatistics

 IF (@pType='DEPT')  BEGIN 
	;WITH cteAllSuggestTran AS (
		SELECT RowID, wUpdDt, wLocation, wUserLineGrp FROM dbo.eSuggestTran AS etm WITH (nolock)
		--UNION ALL
		--SELECT RowID, wUpdDt, wLocation, wUserLineGrp FROM arch.vwSuggestTran AS vtm WITH (nolock)
	)
	SELECT 
		md.wCName as wCName,CAST(YEAR(est.wUpdDt) as VARCHAR(4)) +  RIGHT ('0'+convert(VARCHAR(2), DATEPART(mm, est.wUpdDt)),2 ) as wYearMth, COUNT(*) as wCount 
	FROM 
		cteAllSuggestTran est 
	--left join 
	--	mLookUp ml on 
	--		est.wLocation = ml.wCode
	--	and
	--		ml.wType = 'DEPT'
	--	and
	--		ml.wActive ='Y'
	--	and
	--		ml.wUserLineGrp = @pLineGrp
	left join 
		dbo.mDepartment md on 
			est.wLocation = md.wCode
		and
			md.wActive ='A'
		and
			md.wUserLineGrp = @pLineGrp

	WHERE 
		est.wUpdDt between 
						CONVERT(VARCHAR(25),@pFromYear+ '-' + @pFromMonth + '-01') 
					and	
						CONVERT(VARCHAR(25),DATEADD(dd,-(DAY(DATEADD(mm,1,(@pToYear+ '-' + @pToMonth + '-01')))),DATEADD(mm,1,(@pToYear+ '-' + @pToMonth + '-01'))),101)
	and
		est.wUserLineGrp = @pLineGrp
	GROUP BY 
		md.wCName,CAST(YEAR(est.wUpdDt) as VARCHAR(4)) + RIGHT ('0'+convert(VARCHAR(2), DATEPART(mm, est.wUpdDt)),2 )

 END 

 ELSE  IF (@pType='COMP')  BEGIN 
	;WITH cteAllSuggestTran AS (
		SELECT RowID, wUpdDt, wLocation, wCompNo, wUserLineGrp FROM dbo.eSuggestTran AS etm WITH (nolock)
		--UNION ALL
		--SELECT RowID, wUpdDt, wLocation, wCompNo, wUserLineGrp FROM arch.vwSuggestTran AS vtm WITH (nolock)
	)
	SELECT 
		mc.wCName as wCName,CAST(YEAR(est.wUpdDt) as VARCHAR(4)) +RIGHT ('0'+convert(VARCHAR(2), DATEPART(mm, est.wUpdDt)),2 ) as wYearMth, COUNT(*) as wCount 
	FROM 
		cteAllSuggestTran est 
	left join 
		mCompany as mc on est.wCompNo = mc.wCompNo 
		
	WHERE 
		est.wUpdDt between 
						CONVERT(VARCHAR(25),@pFromYear+ '-' + @pFromMonth + '-01') 
					and	
						CONVERT(VARCHAR(25),DATEADD(dd,-(DAY(DATEADD(mm,1,(@pToYear+ '-' + @pToMonth + '-01')))),DATEADD(mm,1,(@pToYear+ '-' + @pToMonth + '-01'))),101)
	and
		est.wUserLineGrp = @pLineGrp

	GROUP BY 
		mc.wCName,CAST(YEAR(est.wUpdDt) as VARCHAR(4)) + RIGHT ('0'+convert(VARCHAR(2), DATEPART(mm, est.wUpdDt)),2 )

 END 

  ELSE  IF (@pType='USER')  BEGIN 
	;WITH cteAllSuggestTran AS (
		SELECT RowID, wUpdDt, wUpdBy, wUserLineGrp FROM dbo.eSuggestTran AS etm WITH (nolock)
		--UNION ALL
		--SELECT RowID, wUpdDt, wUpdBy, wUserLineGrp FROM arch.vwSuggestTran AS vtm WITH (nolock)
	)
	SELECT 
		mu.wCName as wCName,CAST(YEAR(est.wUpdDt) as VARCHAR(4)) + RIGHT ('0'+convert(VARCHAR(2), DATEPART(mm, est.wUpdDt)),2 ) as wYearMth, COUNT(*) as wCount 
	FROM 
		cteAllSuggestTran est 
	left join 
		mUsr as mu on est.wUpdBy = mu.RowID
		
	WHERE 
		est.wUpdDt between 
						CONVERT(VARCHAR(25),@pFromYear+ '-' + @pFromMonth + '-01') 
					and	
						CONVERT(VARCHAR(25),DATEADD(dd,-(DAY(DATEADD(mm,1,(@pToYear+ '-' + @pToMonth + '-01')))),DATEADD(mm,1,(@pToYear+ '-' + @pToMonth + '-01'))),101)
	and
		est.wUserLineGrp = @pLineGrp

	GROUP BY 
		mu.wCName,CAST(YEAR(est.wUpdDt) as VARCHAR(4)) +RIGHT ('0'+convert(VARCHAR(2), DATEPART(mm, est.wUpdDt)),2 )

 END 
 
END


GO
