SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetDirectCreditAccount]
	-- exec test.GetDirectCreditAccount '201604'
	@pYearMth VARCHAR(6)
AS
BEGIN
	SET NOCOUNT ON

	CREATE TABLE #sAgentLevel(
		[wAgentCodeIn] [VARCHAR](14) NOT NULL,
		[wAgentLevel] [INT] NOT NULL,
		[wLvlAgentCodeIn] [VARCHAR](14) NOT NULL,
		[wIsShareGrp] [CHAR](1) NULL,
		[wShareLevel] [INT] NULL,
		UNIQUE Clustered (wLvlAgentCodeIn, wAgentCodeIn)
	)	

	Create table #sTmpAgentList (	
		wRowID BIGINT IDENTITY(1,1),
		wType VARCHAR(10),
		wDirectCreditAgentCodeIn VARCHAR(14),
		wDirectCreditAgent NVARCHAR(20),
		wDirectLineGrp NVARCHAR(10),
		wDirectShareGrp NVARCHAR(10),
		wDirectAgentLevel INT,		
		wDirectSort1 NVARCHAR(20),
		wDirectSort2 NVARCHAR(20),
		wDirectSort3 NVARCHAR(20),
		------		
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wAgentLevel INT,				
		wUpperAgent NVARCHAR(20),
		wUpLvlAgentCodeIn VARCHAR(14),
		wShareLevel INT,		
		wShareAgent NVARCHAR(20),
		wShareAgentCodeIn VARCHAR(14),				
		wLineGrp NVARCHAR(10),
		wShareGrp NVARCHAR(10),
		wSort1 NVARCHAR(20),
		wSort2 NVARCHAR(20),
		wSort3 NVARCHAR(20),
	);
	CREATE NONCLUSTERED INDEX IDX_AGLIST ON #sTmpAgentList (wType, wAgentCodeIn)
	
	----------------------------------------------------------------------------------------------------
	--- Insert Direct Credit Agent to #sTmpAgentList
	INSERT INTO #sTmpAgentList
	        ( wType ,
			  wDirectCreditAgentCodeIn ,
	          wDirectCreditAgent ,
			  wDirectLineGrp ,
	          wDirectShareGrp ,
			  wDirectAgentLevel ,
	          wDirectSort1 ,
	          wDirectSort2 ,
	          wDirectSort3 ,
			  wAgentCodeIn ,
			  wAgentCode ,
	          wAgentCode_Display ,
	          wAgentCName ,
			  wAgentLevel ,
			  wUpperAgent ,
			  wUpLvlAgentCodeIn ,
			  wShareLevel ,
			  wShareAgent ,
			  wShareAgentCodeIn ,
			  wLineGrp ,
	          wShareGrp ,	          
	          wSort1 ,
	          wSort2 ,
	          wSort3
	        )
	SELECT 'DIRECT' , -- wType - varchar(10)
			  a.wAgentCodeIn , -- wDirectCreditAgentCodeIn - varchar(14)
			  a.wAgentCode , -- wDirectCreditAgent - nvarchar(20)
			  a.wLineGrp, -- wDirectLineGrp - nvarchar(10)
	          a.wShareGrp, -- wDirectShareGrp - nvarchar(10)
	          a.wAgentLevel, -- wDirectAgentLevel - int
			  a.wSort1, -- wDirectSort1 - nvarchar(20)
	          a.wSort2, -- wDirectSort2 - nvarchar(20)
	          a.wSort3, -- wDirectSort3 - nvarchar(20)
			  a.wAgentCodeIn, -- wAgentCodeIn - varchar(14)
			  a.wAgentCode, -- wAgentCode - nvarchar(20)
	          a.wAgentCode_Display, -- wAgentCode_Display - nvarchar(30)
			  a.wCName, -- wAgentCName - nvarchar(30)
	          a.wAgentLevel, -- wAgentLevel - int
			  N'' , -- wUpperAgent - nvarchar(20)
			  a.wUpLvlAgentCodeIn, -- wUpLvlAgentCodeIn - varchar(14)
	          a.wShareLevel , -- wShareLevel - int
			  N'' , -- wShareAgent - nvarchar(20)
			  '' , -- wShareAgentCodeIn - varchar(14)
			  N'' , -- wLineGrp - nvarchar(10)
	          N'' , -- wShareGrp - nvarchar(10)
			  N'' , -- wSort1 - nvarchar(20)
	          N'' , -- wSort2 - nvarchar(20)
	          N''  -- wSort3 - nvarchar(20)	   
	FROM dbo.mAgent a
	WHERE a.wType='AGENT' And a.wStatus='A' --And isnull(a.wIsDirectCreditAcc,'N')='Y' 
			AND a.wAgentCode_Old IN ('AA1','AA4')
--SELECT * FROM #sTmpAgentList

	-- Insert Related mAgentLevel
	INSERT INTO #sAgentLevel
	        ( wAgentCodeIn ,
	          wAgentLevel ,
	          wLvlAgentCodeIn ,
	          wIsShareGrp ,
	          wShareLevel
	        )
	SELECT v.wAgentCodeIn , -- wAgentCodeIn - varchar(14)
	          v.wAgentLevel , -- wAgentLevel - int
	          v.wLvlAgentCodeIn , -- wLvlAgentCodeIn - varchar(14)	          
	          v.wIsShareGrp , -- wIsShareGrp - char(1)
	          v.wShareLevel
	FROM #sTmpAgentList e
	INNER JOIN dbo.mAgentLevel v ON v.wLvlAgentCodeIn=e.wAgentCodeIn
	INNER JOIN dbo.mAgent a ON a.wAgentCodeIn=v.wAgentCodeIn AND a.wStatus In ('A', 'I')
	WHERE e.wType='DIRECT' 
		AND v.wEffectYearMth < @pYearMth And (v.wExpireYearMth='' Or v.wExpireYearMth >=@pYearMth)

--SELECT MAX(wAgentLevel) FROM #sTmpAgentList
--SELECT * FROM #sAgentLevel ORDER BY wAgentLevel
--GOTO EXITSP

	----------------------------------------------------------------------------------------------------
	-- Loop From Lowest Level to Highest, and remove the 下線tree if 下線 is 直接授信 Account
	DECLARE @sLoopLevelStart INT, @sLoopLevelCount INT

--SELECT wRowID, e.wAgentCodeIn From #sTmpAgentList e Where wType='DIRECT' 
	-----					
	SELECT @sLoopLevelCount = MAX(wAgentLevel) FROM #sTmpAgentList
	SET @sLoopLevelStart = @sLoopLevelCount
	WHILE @sLoopLevelStart > 0
	BEGIN				
		INSERT INTO #sTmpAgentList
				( wType ,
				  wDirectCreditAgentCodeIn ,
				  wDirectCreditAgent ,
				  wDirectLineGrp ,
				  wDirectShareGrp ,
				  wDirectAgentLevel ,
				  wDirectSort1 ,
				  wDirectSort2 ,
				  wDirectSort3 ,
				  wAgentCodeIn ,
				  wAgentCode ,
				  wAgentCode_Display ,
				  wAgentCName ,
				  wAgentLevel ,
				  wUpperAgent ,
				  wUpLvlAgentCodeIn ,
				  wShareLevel ,
				  wShareAgent ,
				  wShareAgentCodeIn ,
				  wLineGrp ,
				  wShareGrp ,
				  wSort1 ,
				  wSort2 ,
				  wSort3
				)
		SELECT '' , -- wType - varchar(10)
				  e.wDirectCreditAgentCodeIn, -- wDirectCreditAgentCodeIn - varchar(14)
				  e.wDirectCreditAgent , -- wDirectCreditAgent - nvarchar(20)
				  e.wDirectLineGrp, -- wDirectLineGrp - nvarchar(10)
				  e.wDirectShareGrp, -- wDirectShareGrp - nvarchar(10)
				  e.wDirectAgentLevel, -- wDirectAgentLevel - int
				  e.wDirectSort1, -- wDirectSort1 - nvarchar(20)
				  e.wDirectSort2, -- wDirectSort2 - nvarchar(20)
				  e.wDirectSort3, -- wDirectSort3 - nvarchar(20)
				  va.wAgentCodeIn, -- wAgentCodeIn - varchar(14)
				  va.wAgentCode, -- wAgentCode - nvarchar(20)
				  va.wAgentCode_Display, -- wAgentCode_Display - nvarchar(30)
				  va.wCName, -- wAgentCName - nvarchar(30)
				  va.wAgentLevel, -- wAgentLevel - int
				  vau.wAgentCode , -- wUpperAgent - nvarchar(20)
				  va.wUpLvlAgentCodeIn, -- wUpLvlAgentCodeIn - varchar(14)
				  va.wShareLevel , -- wShareLevel - int
				  N'' , -- wShareAgent - nvarchar(20)
				  '' , -- wShareAgentCodeIn - varchar(14)
				  va.wLineGrp , -- wLineGrp - nvarchar(10)
				  va.wShareGrp , -- wShareGrp - nvarchar(10)			  
				  va.wSort1 , -- wSort1 - nvarchar(20)
				  va.wSort2 , -- wSort2 - nvarchar(20)
				  va.wSort3  -- wSort3 - nvarchar(20)
		FROM #sTmpAgentList e			
			INNER JOIN #sAgentLevel v ON v.wLvlAgentCodeIn=e.wAgentCodeIn			
			LEFT JOIN #sTmpAgentList t ON t.wAgentCodeIn=v.wAgentCodeIn AND t.wType!='DIRECT'
			LEFT JOIN dbo.mAgent va ON va.wAgentCodeIn=v.wAgentCodeIn
			LEFT JOIN dbo.mAgent vau ON vau.wAgentCodeIn=va.wUpLvlAgentCodeIn
		WHERE e.wType='DIRECT' AND e.wAgentLevel=@sLoopLevelStart AND t.wRowID IS NULL

		SET  @sLoopLevelStart =  @sLoopLevelStart - 1;
	END;
	


	--;With cteAgentLevel as (
	--	Select * from mAgentLevel v		
	--	Where wEffectYearMth < @pYearMth And (wExpireYearMth='' Or wExpireYearMth >= @pYearMth)
	--)
	--,cteAgent as (
	--	Select * from mAgent Where wType='AGENT' And wStatus In ('A', 'I')
	--)
	----select * from cteAgent where wAgentCodeIn='1000059619'
	--Select a.wAgentCode as wDirectCreditAgent, a1.wShareGrp, 
	--	   ashare.wAgentCode as wShareAgent, au.wAgentCode as wUpperAgent, 
	--	   a1.wAgentCode, a1.wAgentCode_Display, a1.wCName AS wAgentCName, a1.wAgentLevel, a1.wShareLevel, a1.wAgentCodeIn, 
	--	   a.wUpLvlAgentCodeIn, vs.wLvlAgentCodeIn as wShareAgentCodeIn, a.wAgentCodeIn as wDirectCreditAgentCodeIn,
	--	   a.wLineGrp, a.wShareGrp, a.wSort1, a.wSort2, a.wSort3,
	--	   a1.wLineGrp, a1.wShareGrp, a1.wSort1, a1.wSort2, a1.wSort3
	--	   --, vsgrp.*,vsgrp.wAgentLevel + 1,vs.*
	--	From cteAgent a 
	--		inner join cteAgentLevel v on v.wLvlAgentCodeIn= a.wAgentCodeIn
	--		inner join cteAgentLevel vsgrp on vsgrp.wAgentCodeIn= v.wAgentCodeIn And vsgrp.wShareLevel= v.wShareLevel And vsgrp.wIsShareGrp= 'Y'
	--		inner join cteAgentLevel vs on vs.wAgentCodeIn= v.wAgentCodeIn And vs.wShareLevel= v.wShareLevel And vs.wAgentLevel= vsgrp.wAgentLevel + 1
	--		Left Join cteAgent a1 on a1.wAgentCodeIn= v.wAgentCodeIn
	--		Left Join cteAgent au on au.wAgentCodeIn= a1.wUpLvlAgentCodeIn
	--		Left Join cteAgent ashare on ashare.wAgentCodeIn= vs.wLvlAgentCodeIn
	--	Where a.wType='AGENT' And a.wStatus='A' And isnull(a.wIsDirectCreditAcc,'N')='Y' And a.wAgentLevel>2
	--			And a1.wStatus In ('A', 'I')
	--	Order by a.wLineGrp, a.wShareGrp, a.wSort1, a.wSort2, a.wSort3,
	--			 a1.wLineGrp, a1.wShareGrp, a1.wSort1, a1.wSort2, a1.wSort3	
	
	SELECT * FROM #sTmpAgentList v
		WHERE v.wType != 'DIRECT' --AND v.wAgentCodeIn='1000010224'
		Order by v.wDirectLineGrp, v.wDirectShareGrp, v.wDirectSort1, v.wDirectSort2, v.wDirectSort3,
				 v.wLineGrp, v.wShareGrp, v.wSort1, v.wSort2, v.wSort3	
	----------------------------------------------------------------------------------------------------			
EXITSP:

	IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL 
	DROP TABLE #sTmpAgentList

	IF OBJECT_ID('tempdb..#sAgentLevel') IS NOT NULL 
	DROP TABLE #sAgentLevel

END
GO
