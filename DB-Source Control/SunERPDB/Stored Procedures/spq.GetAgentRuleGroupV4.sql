SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentRuleGroupV4]
(
/*OP#32175, OP#34846, OP#35596, OP#3667 取得戶口當前的RuleGroup  */
	@pAgentList NVARCHAR(MAX), ----單個Agent 或者 多個Agent Json  
	@pIsManual	CHAR(1) = 'N', -- --手動的不skip, --最近3日先有轉碼既尊華會, 先skip唔睇(手動的除外)
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = '' OUTPUT
/*
	2020-06-04_12:02:16 OJ組的人，進了太陽城， 即不再是外線(wLineGrp = 'O' AND wShareGrp = 'OJ'), 而O是外線， 所以要特別Handle
 	2020-02-05_11:48:56 OP#36675 會籍計算eRollTran, mAgentBalRollingDay, mAgentBalRollingMonth, Exclude Program Rolling(Rolling/本金/輸嬴數)
	2020-01-17_12:02:06 OP#35596.P3.  他是什麼線的下線, 不需要理會 "新開戶3日" 的條件, 直接把他們的會籍更新為 "尊悅 / 尊盈" 
	2019-12-16_10:15:31 Order by 

*/
)
AS
/* 
RuleGroup: GAMBLER 玩家/AGENT 代理/SHARE 股東/N01_NEWROLLING 新轉碼/N01_OTHER 外線/N01_COMP_ACC 公司戶口/UN_STATUS_T 停用戶口/UN_GROUP 未分組/UN_GROUP_AUTH 授權人
exec sunerp.spq.GetAgentRuleGroupV4 '2100043860','N'
exec sunerp.spq.GetAgentRuleGroupV4 N'[{"AgentCodeIn":"2100043860"},{"AgentCodeIn":"10000000010002"},{"AgentCodeIn":"10000000010090"}]'
*/
BEGIN
/*
OP#35596.P3.  他是什麼線的下線, 不需要理會 "新開戶3日" 的條件, 直接把他們的會籍更新為 "尊悅 / 尊盈" 
*/
	SET @pIsManual = ISNULL(@pIsManual,'N');

	CREATE TABLE #sParamInList_GetAgentRuleGroupV4
	(		
		wAgentCodeIn VARCHAR(14)
	)
	
	CREATE TABLE #sRtnList_GetAgentRuleGroupV4
	(		
		wAgentCodeIn	VARCHAR(14),
		wRuleGroup		VARCHAR(14),
		wRuleGroupDesc	NVARCHAR(300),
		wAgentLevel	    INT,
		wHasFind		CHAR(1) DEFAULT 'N'
	)

	--玩家AgentList
	CREATE TABLE #sGamblersList_GetAgentRuleGroupV4 (		
		wAgentCodeIn	VARCHAR(14)
	);
	
	--Agent(戶口)AgentList
	CREATE TABLE #sAgentList_GetAgentRuleGroupV4 (		
		wAgentCodeIn	VARCHAR(14),
		wSysRemark      NVARCHAR(500)
	)
	--股東
	CREATE TABLE #sShareAgentList_GetAgentRuleGroupV4 (	
		wAgentCodeIn	VARCHAR(14)
	);
	--外線戶口, 玩家/Agent都不看外線
	CREATE TABLE #sOtherLineGrpList_GetAgentRuleGroupV4 (		
		wAgentCodeIn	VARCHAR(14)
	)

	--用於最近3日先有轉碼既尊華會, 先skip唔睇
	CREATE TABLE #sNewAgentList_GetAgentRuleGroupV4 (		
		wAgentCodeIn	VARCHAR(14)
	)

	--OP#35589 COMP_ACC 公司戶口不應該有會籍
	CREATE TABLE #sCompAccList_GetAgentRuleGroupV4 (
		wAgentCodeIn	VARCHAR(14)
	);

	--外線Line
	CREATE TABLE #sOtherLine_GetAgentRuleGroupV4 (
		wLineGrp	NVARCHAR(10)
	)

	CREATE TABLE #sOtherLineList_GetAgentRuleGroupV4 (
		wAgentCodeIn	VARCHAR(14)
	)

	--所有股東(因爲要算股東的下線, 也算代理)
	CREATE TABLE #sAll_ShareAgentList_GetAgentRuleGroupV4 (	
		wAgentCodeIn	VARCHAR(14),
		wAgentLevel	    INT
	);
		

	IF LEFT(LTRIM(@pAgentList),1) = '{' OR LEFT(LTRIM(@pAgentList),1) =  '[' BEGIN
		INSERT #sParamInList_GetAgentRuleGroupV4(wAgentCodeIn)
		SELECT AgentCodeIn
		FROM OPENJSON(@pAgentList)
		WITH(AgentCodeIn varchar(14));
	END 
	ELSE BEGIN
			INSERT #sParamInList_GetAgentRuleGroupV4(wAgentCodeIn)
			SELECT @pAgentList
	END

	INSERT INTO #sRtnList_GetAgentRuleGroupV4(wAgentCodeIn, wRuleGroup, wHasFind)
		SELECT wAgentCodeIn,NULL,'N' FROM #sParamInList_GetAgentRuleGroupV4


	--所有股東
	INSERT INTO #sAll_ShareAgentList_GetAgentRuleGroupV4(wAgentCodeIn, wAgentLevel)
	    SELECT  DISTINCT
					mab.wAgentCodeIn, ma.wAgentLevel
			FROM Rollsmary.dbo.mAgentBal mab WITH(NOLOCK)
			INNER JOIN Rollsmary.dbo.mAgent ma WITH(NOLOCK)
				ON ma.wAgentCodeIn = mab.wAgentCodeIn
				--2020-06-04_12:02:16 OJ組的人，進了太陽城， 即不再是外線(wLineGrp = 'O' AND wShareGrp = 'OJ'), 而O是外線， 所以要特別Handle
				LEFT JOIN #sOtherLine_GetAgentRuleGroupV4  AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) AND ma.wShareGrp NOT IN('OJ')
			WHERE (ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0)) > 0
				AND ma.wStatus IN ('A', 'I')
				AND sol.wLineGrp IS NULL


--RuleGroup: GAMBLER 玩家/AGENT 代理/SHARE 股東/N01_NEWROLLING 新轉碼/N01_OTHER 外線/N01_COMP_ACC 公司戶口/UN_STATUS_T 停用戶口/UN_GROUP 未分組
	
	--N01_COMP_ACC 公司戶口
	BEGIN
		IF EXISTS(SELECT 1 FROM #sRtnList_GetAgentRuleGroupV4 WHERE wHasFind = 'N')
		BEGIN
			 INSERT INTO #sCompAccList_GetAgentRuleGroupV4(wAgentCodeIn)
			    SELECT mac.wValue
				   FROM #sRtnList_GetAgentRuleGroupV4 AS r
					INNER JOIN Rollsmary.dbo.mAgentCategory mac ON r.wAgentCodeIn = mac.wValue
					WHERE r.wHasFind = 'N' AND  mac.wType = 'COMP_ACC'
					GROUP BY mac.wValue;


			  UPDATE r
					SET r.wHasFind = 'Y',
					    r.wRuleGroup = 'N01_COMP_ACC',
						r.wRuleGroupDesc = N'#CC101E N01_COMP_ACC 公司戶口'
				FROM #sRtnList_GetAgentRuleGroupV4 r
				INNER JOIN #sCompAccList_GetAgentRuleGroupV4 sca ON r.wAgentCodeIn = sca.wAgentCodeIn
				WHERE r.wHasFind = 'N'
		END

	END


	--N01_OTHER 外線
	BEGIN				
		--先取得外線戶口
		INSERT INTO  #sOtherLine_GetAgentRuleGroupV4 (wLineGrp)
			SELECT wLineGrp FROM Rollsmary.[dbo].[fnAgentAccountTypeUpDownV4OtherLine]();
 
		UPDATE r
			SET r.wHasFind = 'Y',
				r.wRuleGroup = 'N01_OTHER',
				r.wRuleGroupDesc = N'#CC101A N01_OTHER 外線'			
				FROM  #sRtnList_GetAgentRuleGroupV4 r
				INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = r.wAgentCodeIn
				INNER JOIN #sOtherLine_GetAgentRuleGroupV4  AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) AND ma.wShareGrp NOT IN('OJ') -- 股東 & Agent也要Filter外線
				WHERE ma.wType = 'AGENT' AND  ma.wStatus IN ('A', 'I');	

		--特別指定的外線
		UPDATE r
			SET r.wHasFind = 'Y',
				r.wRuleGroup = 'N01_OTHER',
				r.wRuleGroupDesc = N'#CC101A2 N01_OTHER 特別指定的外線5000013343 & 9500026158'			
				FROM  #sRtnList_GetAgentRuleGroupV4 r
				WHERE r.wHasFind = 'N' AND r.wAgentCodeIn IN('5000013343','9500026158')
	END
	--N01_NEWROLLING 新轉碼
	BEGIN
		IF EXISTS(SELECT 1 FROM #sRtnList_GetAgentRuleGroupV4 WHERE wHasFind = 'N')
		BEGIN
			IF @pIsManual <> 'Y'
			BEGIN
				-- 最近3日先有轉碼既尊華會, 先skip唔睇
				-- OP#35596.P3. 他是什麼線的下線, 不需要理會 "新開戶3日" 的條件, 直接把他們的會籍更新為 "尊悅 / 尊盈" 

				;WITH cteNewRolling AS (
					SELECT ma.wAgentCodeIn			
						FROM #sRtnList_GetAgentRuleGroupV4 r
							INNER JOIN Rollsmary.dbo.mAgent ma ON r.wAgentCodeIn = ma.wAgentCodeIn
						INNER JOIN Rollsmary.dbo.eRollTran ert WITH (NOLOCK)
							ON ert.wAgentCodeIn = ma.wAgentCodeIn
						WHERE 
							r.wHasFind = 'N'
							AND ma.wType = 'AGENT'
							AND ma.wStatus IN('A','I')
							AND ma.wAccountType = 'N01'		
							AND ert.wProgramCentreRID IS NULL--OP#36675 Exclude Program Rolling(/本金/輸嬴數)
						GROUP BY ma.wAgentCodeIn
						HAVING DATEDIFF(DAY, MIN(ert.wInDateTime), dbo.fnUTC8Now()) < 3
				)
				INSERT INTO #sNewAgentList_GetAgentRuleGroupV4(wAgentCodeIn)
					SELECT cnr.wAgentCodeIn
						FROM cteNewRolling cnr;
					
				--他是什麼線的下線, 不需要理會 "新開戶3日" 的條件, 直接把他們的會籍更新為 "尊悅 / 尊盈" 
				;WITH cteLvlIsNotN01 AS (
					--找Level 3上線(即自己不是Level 3 &Level 3的上線不是N01)
					SELECT nal.wAgentCodeIn, mal.wLvlAgentCodeIn
						FROM #sNewAgentList_GetAgentRuleGroupV4 nal
						INNER JOIN Rollsmary.dbo.mAgentLevel AS mal ON mal.wAgentCodeIn = nal.wAgentCodeIn
						INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = nal.wAgentCodeIn
						INNER JOIN Rollsmary.dbo.mAgent AS lvlMa on lvlMa.wAgentCodeIn = mal.wLvlAgentCodeIn
						WHERE ma.wAgentLevel <> 3 AND  mal.wAgentLevel = 3 AND  mal.wExpireYearMth = '' AND  ISNULL(lvlMa.wAccountType,'') <> 'N01'
				)
				UPDATE r
					SET   r.wHasFind = 'Y',
						  r.wRuleGroup = 'N01_NEWROLLING',
						  r.wRuleGroupDesc = N'#CC101B 非手動計算, 最近3日先有轉碼既尊華會, 先skip唔睇'		
					 FROM #sRtnList_GetAgentRuleGroupV4 AS r
					 INNER JOIN #sNewAgentList_GetAgentRuleGroupV4 nal ON r.wAgentCodeIn = nal.wAgentCodeIn
					 LEFT JOIN  cteLvlIsNotN01 clin ON clin.wAgentCodeIn = nal.wAgentCodeIn
					 WHERE clin.wAgentCodeIn IS NULL --上線已經判斷了身份, 便不是新開戶
			END
		END
	END

	--SHARE 股東
	BEGIN
		IF EXISTS(SELECT 1 FROM #sRtnList_GetAgentRuleGroupV4 WHERE wHasFind = 'N')
		BEGIN
			 INSERT INTO #sShareAgentList_GetAgentRuleGroupV4(wAgentCodeIn)
				SELECT 
					DISTINCT
					sasa.wAgentCodeIn
				FROM #sAll_ShareAgentList_GetAgentRuleGroupV4 sasa
				INNER JOIN #sRtnList_GetAgentRuleGroupV4 AS r ON sasa.wAgentCodeIn = r.wAgentCodeIn	
				WHERE 
					r.wHasFind = 'N'

	
			UPDATE r
				 SET r.wHasFind = 'Y',
					 r.wRuleGroup = 'SHARE',
					 r.wRuleGroupDesc = N'#CS#101 SHARE 股東'
				FROM #sRtnList_GetAgentRuleGroupV4 AS r
				INNER JOIN #sShareAgentList_GetAgentRuleGroupV4 AS ssal ON r.wAgentCodeIn = ssal.wAgentCodeIn
				WHERE r.wHasFind = 'N'

		END
	END
	

	--AGENT 代理 第3層的
	BEGIN
		IF EXISTS(SELECT 1 FROM #sRtnList_GetAgentRuleGroupV4 WHERE wHasFind = 'N')
		BEGIN	
			 UPDATE r
					SET  r.wHasFind = 'Y',
						r.wRuleGroup = 'AGENT',
						r.wRuleGroupDesc = N'#CA101A AGENT 代理 第3層的'						
					FROM #sRtnList_GetAgentRuleGroupV4 r
						INNER JOIN Rollsmary.dbo.mAgent ma
						ON r.wAgentCodeIn = ma.wAgentCodeIn
					WHERE 
						r.wHasFind = 'N'
						AND ma.wStatus IN ('A', 'I')
						AND ma.wAgentType = 'AGENT'
						AND ma.wType = 'AGENT'
						AND ma.wAgentLevel = 3
		END
	END

	 --GAMBLER 玩家 Level 3
	BEGIN
		IF EXISTS(SELECT 1 FROM #sRtnList_GetAgentRuleGroupV4 WHERE wHasFind = 'N')
		BEGIN	
			 UPDATE r
					SET  r.wHasFind = 'Y',
						r.wRuleGroup = 'GAMBLER',
						r.wRuleGroupDesc = N'#CG101A GAMBLER玩家 第3層的'						
					FROM #sRtnList_GetAgentRuleGroupV4 r
						INNER JOIN Rollsmary.dbo.mAgent ma
						ON r.wAgentCodeIn = ma.wAgentCodeIn
					WHERE 
						r.wHasFind = 'N'
						AND ma.wStatus IN ('A', 'I')
						AND ma.wAgentType = 'GAMBLERS'
						AND ma.wType = 'AGENT'
						AND ma.wAgentLevel = 3
		END
	END

	--AGENT 代理 第3層的wAgentType = 'AGENT'或股東的下線都是 AGENT
	BEGIN
		IF EXISTS(SELECT 1 FROM #sRtnList_GetAgentRuleGroupV4 WHERE wHasFind = 'N')	
		BEGIN
				;WITH ctetmpAgentList AS (
					SELECT ma.wAgentCodeIn, --第3層代理
					      wSysRemark = CONCAT(N'#CA101B 上層代理來自:wAgentCodeIn=',ma.wAgentCodeIn, ' Level=',ma.wAgentLevel)
						FROM Rollsmary.dbo.mAgent ma
						LEFT JOIN #sOtherLine_GetAgentRuleGroupV4  AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp)  AND ma.wShareGrp NOT IN('OJ') 
						WHERE 
							ma.wAgentType = 'AGENT'
							AND ma.wType = 'AGENT'
							AND ma.wAgentLevel = 3
							AND ma.wStatus IN ('A', 'I')
							AND sol.wLineGrp IS NULL --不是外線
					UNION             
					SELECT wAgentCodeIn,
							wSysRemark = CONCAT(N'#CA101C 上層代理來自股東:wAgentCodeIn=',wAgentCodeIn, ' Level=',sasalgargv.wAgentLevel)					
					FROM #sAll_ShareAgentList_GetAgentRuleGroupV4 AS sasalgargv  --股東
					WHERE sasalgargv.wAgentLevel >=3   --只睇大於等於第3層的股東
				)
				INSERT INTO #sAgentList_GetAgentRuleGroupV4(wAgentCodeIn, wSysRemark)
					SELECT 
						mal.wAgentCodeIn,MAX(ctal.wSysRemark)
					FROM ctetmpAgentList ctal
					INNER JOIN Rollsmary.dbo.mAgentLevel mal
						ON ctal.wAgentCodeIn = mal.wLvlAgentCodeIn
					INNER JOIN Rollsmary.dbo.mAgent ma
						ON ma.wAgentCodeIn = mal.wAgentCodeIn
					INNER JOIN #sRtnList_GetAgentRuleGroupV4 AS r ON r.wAgentCodeIn = mal.wAgentCodeIn
					WHERE 
						r.wHasFind = 'N'
						AND ma.wAgentLevel >= 3
						AND mal.wExpireYearMth = ''
						AND ma.wStatus IN ('A', 'I')
					GROUP BY
						mal.wAgentCodeIn;

			  UPDATE r
					SET  r.wHasFind = 'Y',
						r.wRuleGroup = 'AGENT',
						r.wRuleGroupDesc =  CONCAT(N'AGENT 代理',sal.wSysRemark)
				FROM #sRtnList_GetAgentRuleGroupV4 r
				INNER JOIN #sAgentList_GetAgentRuleGroupV4 sal ON r.wAgentCodeIn = sal.wAgentCodeIn
				WHERE r.wHasFind = 'N'
			    

		END

	END


  --GAMBLER 玩家 
	BEGIN
		IF EXISTS(SELECT 1 FROM #sRtnList_GetAgentRuleGroupV4 WHERE wHasFind = 'N')
		BEGIN	
			;WITH ctetmpAgentList AS (			
					SELECT ma.wAgentCodeIn 
					FROM Rollsmary.dbo.mAgent ma
					LEFT JOIN #sAll_ShareAgentList_GetAgentRuleGroupV4 sasl ON sasl.wAgentCodeIn = ma.wAgentCodeIn
					LEFT JOIN #sOtherLine_GetAgentRuleGroupV4  AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) AND ma.wShareGrp NOT IN('OJ') 
					WHERE 
						ma.wAgentType = 'GAMBLERS'
						AND ma.wType = 'AGENT'
						AND sasl.wAgentCodeIn IS NULL
						AND sol.wLineGrp IS NULL
						AND ma.wAgentLevel = 3
				)
				INSERT INTO #sGamblersList_GetAgentRuleGroupV4 ( wAgentCodeIn) --玩家
					SELECT 
						mal.wAgentCodeIn
					FROM ctetmpAgentList ctal
					INNER JOIN Rollsmary.dbo.mAgentLevel mal
						ON ctal.wAgentCodeIn = mal.wLvlAgentCodeIn
					INNER JOIN Rollsmary.dbo.mAgent ma
						ON ma.wAgentCodeIn = mal.wAgentCodeIn		
					INNER JOIN #sRtnList_GetAgentRuleGroupV4 AS r ON r.wAgentCodeIn = mal.wAgentCodeIn	
					WHERE 
						r.wHasFind = 'N'
						AND ma.wAgentLevel >= 3
						AND mal.wExpireYearMth = ''
						AND ma.wStatus IN ('A', 'I')
					GROUP BY
						mal.wAgentCodeIn;


				UPDATE r
					  SET r.wHasFind = 'Y',
						 r.wRuleGroup = 'GAMBLER',
						 r.wRuleGroupDesc = N'#CG101B GAMBLER玩家'
					FROM #sRtnList_GetAgentRuleGroupV4 AS r
					INNER JOIN #sGamblersList_GetAgentRuleGroupV4 AS sgl ON r.wAgentCodeIn = sgl.wAgentCodeIn
					WHERE r.wHasFind = 'N'
		END
	END




	--UN_STATUS_T 停用戶口
	BEGIN
		IF EXISTS(SELECT 1 FROM #sRtnList_GetAgentRuleGroupV4 WHERE wHasFind = 'N')
		BEGIN
			UPDATE r
				 SET r.wHasFind = 'Y',
					 r.wRuleGroup = 'UN_STATUS_T',
					 r.wRuleGroupDesc = N'#CC101F UN_STATUS_T 停用戶口'
				FROM #sRtnList_GetAgentRuleGroupV4 AS r
				INNER JOIN Rollsmary.dbo.mAgent AS ma ON r.wAgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT'
				WHERE r.wHasFind = 'N' AND ma.wStatus = 'T'
		END

	END
	
	
	--UN_GROUP 未分組
	BEGIN
		IF EXISTS(SELECT 1 FROM #sRtnList_GetAgentRuleGroupV4 WHERE wHasFind = 'N')
		BEGIN

			UPDATE r
				 SET r.wHasFind = 'Y',
					 r.wRuleGroup = CONCAT('UN_GROUP_',ma.wType),
					  r.wRuleGroupDesc = N'#CC101G UN_GROUP 不是Agent'
				FROM #sRtnList_GetAgentRuleGroupV4 r
				INNER JOIN Rollsmary.dbo.mAgent AS ma ON r.wAgentCodeIn = ma.wAgentCodeIn
				WHERE r.wHasFind = 'N'  AND ma.wType <> 'AGENT'


			--外線的下線,都是外線
		     IF EXISTS(SELECT 1 FROM #sRtnList_GetAgentRuleGroupV4 WHERE wHasFind = 'N')
			 BEGIN
				;WITH ctetmpAgentList AS (			
					SELECT ma.wAgentCodeIn 
					FROM Rollsmary.dbo.mAgent ma
					INNER JOIN #sOtherLine_GetAgentRuleGroupV4  AS sol ON (ma.wLineGrp  = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) AND ma.wShareGrp NOT IN('OJ') 		
					WHERE 
						 ma.wType = 'AGENT'
						AND ma.wAgentLevel = 3
				)
				INSERT INTO #sOtherLineList_GetAgentRuleGroupV4 (wAgentCodeIn) --外線的下線, 也是外線
					SELECT 
						mal.wAgentCodeIn
					FROM ctetmpAgentList ctal
					INNER JOIN Rollsmary.dbo.mAgentLevel mal
						ON ctal.wAgentCodeIn = mal.wLvlAgentCodeIn
					INNER JOIN Rollsmary.dbo.mAgent ma
						ON ma.wAgentCodeIn = mal.wAgentCodeIn		
					INNER JOIN #sRtnList_GetAgentRuleGroupV4 AS r ON r.wAgentCodeIn = mal.wAgentCodeIn	
					WHERE 
						r.wHasFind = 'N'
						AND ma.wAgentLevel >= 3
						AND mal.wExpireYearMth = ''
						AND ma.wStatus IN ('A', 'I')
					GROUP BY
						mal.wAgentCodeIn;

				 UPDATE r
					SET r.wHasFind = 'Y',
					   	r.wRuleGroup = 'N01_OTHER',
						r.wRuleGroupDesc = N'#CC101N N01_OTHER 外線的下線, 也是外線'	
					FROM #sRtnList_GetAgentRuleGroupV4 r
					INNER JOIN #sOtherLineList_GetAgentRuleGroupV4 sca ON r.wAgentCodeIn = sca.wAgentCodeIn
					WHERE r.wHasFind = 'N'

			 END


			UPDATE r
				 SET r.wRuleGroup = 'UN_GROUP',
					  r.wRuleGroupDesc = N'#CC101N2 UN_GROUP 未分組'
				FROM #sRtnList_GetAgentRuleGroupV4 r
				WHERE r.wHasFind = 'N'  
		END

	END



	IF @pRtnResult = 'Y'
	BEGIN
		SELECT AgentCodeIn = r.wAgentCodeIn, RuleGroup = r.wRuleGroup, RuleGroupDesc = CONCAT(r.wRuleGroupDesc,' AgentLevel=',ma.wAgentLevel), 
				AgentLevel = ma.wAgentLevel, HasFind = r.wHasFind
			FROM #sRtnList_GetAgentRuleGroupV4 r
			INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = r.wAgentCodeIn
			ORDER BY r.wRuleGroupDesc
	END
	ELSE
    BEGIN
		SELECT @pResultJson = (
			SELECT AgentCodeIn = r.wAgentCodeIn, RuleGroup = r.wRuleGroup, RuleGroupDesc = CONCAT(r.wRuleGroupDesc,' AgentLevel=',ma.wAgentLevel),  AgentLevel = ma.wAgentLevel, HasFind = r.wHasFind
				FROM #sRtnList_GetAgentRuleGroupV4 r
			INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = r.wAgentCodeIn
			FOR JSON PATH
		);
	END


   IF OBJECT_ID('tempdb..#sParamInList_GetAgentRuleGroupV4')  IS NOT NULL
		DROP TABLE #sParamInList_GetAgentRuleGroupV4;
	IF OBJECT_ID('tempdb..#sRtnList_GetAgentRuleGroupV4') IS NOT NULL
		DROP TABLE #sRtnList_GetAgentRuleGroupV4;
	IF OBJECT_ID('tempdb..#sGamblersList_GetAgentRuleGroupV4') IS NOT NULL
		DROP TABLE #sGamblersList_GetAgentRuleGroupV4;
	IF OBJECT_ID('tempdb..#sAgentList_GetAgentRuleGroupV4') IS NOT NULL
		DROP TABLE #sAgentList_GetAgentRuleGroupV4;
	IF OBJECT_ID('tempdb..#sShareAgentList_GetAgentRuleGroupV4') IS NOT NULL
		DROP TABLE #sShareAgentList_GetAgentRuleGroupV4;
	IF OBJECT_ID('tempdb..#sOtherLineGrpList_GetAgentRuleGroupV4') IS NOT NULL
		DROP TABLE #sOtherLineGrpList_GetAgentRuleGroupV4;
	IF OBJECT_ID('tempdb..#sNewAgentList_GetAgentRuleGroupV4') IS NOT NULL
		DROP TABLE #sNewAgentList_GetAgentRuleGroupV4;
	IF OBJECT_ID('tempdb..#sCompAccList_GetAgentRuleGroupV4') IS NOT NULL 
		DROP TABLE #sCompAccList_GetAgentRuleGroupV4;
	IF OBJECT_ID('tempdb..#sOtherLine_GetAgentRuleGroupV4') IS NOT NULL
		DROP TABLE #sOtherLine_GetAgentRuleGroupV4;
	IF OBJECT_ID('tempdb..#sAll_ShareAgentList_GetAgentRuleGroupV4') IS NOT NULL
		DROP TABLE #sAll_ShareAgentList_GetAgentRuleGroupV4;
	IF OBJECT_ID('tempdb..#sOtherLineList_GetAgentRuleGroupV4') IS NOT NULL
		DROP TABLE #sOtherLineList_GetAgentRuleGroupV4;
END

GO
