SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[GenMarkerRerurnDayToIOUPenaltySet](
/*
   版面: OP#32369 同步app設定回M數期至RollsMary
   2019-08-09 更改下線息率取值方式，個人(同地區同貨幣) > 股東(同地區同貨幣) > 個人(同地區)  > 股東(同地區)  > 默認
   2019-08-12 同步時要update同地區其他場館記錄 

   DECLARE   @pErrCode INT = 0 ,
					@pErrMsg NVARCHAR(200);
		EXEC  [spa].[GenMarkerRerurnDayToIOUPenaltySet] '1000010181',1,@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS ErrCode, @pErrMsg AS ErrMsg
*/
      @pUplvlAgentCodeIn VARCHAR(14) = '',  
	  @pTestMode INT = 0,  
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sThisTableName VARCHAR(50) = 'AgentProfileConditionSet' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sCompCount INT = 0,
			@sLoopIndex INT = 1,
			@sCompNo    INT;

    CREATE TABLE #sCompList (
			 RowNum INT IDENTITY(1,1),
			 CompNo INT,
			 CageCodeIn VARCHAR(15),
			 LocationGrp VARCHAR(15)
		 );
    CREATE TABLE #sCompCurrList  (
			 RowNum INT IDENTITY(1,1),
			 CompNo int,
			 CurrCode varchar(3)
		 );

    --暫時固定公司
    INSERT INTO #sCompList(CompNo,CageCodeIn,LocationGrp)
	SELECT 10,'1000000001','mac01'  UNION ALL
    SELECT 35,'3500000001','kor01'  UNION ALL
	SELECT 31,'3100000001','aust01'  UNION ALL
	SELECT 51,'5100000001','viet01'  UNION ALL
	SELECT 30,'3000000001','philip02'  UNION ALL		
	SELECT 52,'5200000001','camb01' 

	SELECT @sCompCount = COUNT(1) FROM #sCompList
	WHILE(@sLoopIndex < =@sCompCount)
	BEGIN
		SELECT @sCompNo = CompNo FROM #sCompList c where c.RowNum = @sLoopIndex
		INSERT INTO #sCompCurrList(CompNo,CurrCode)
		SELECT @sCompNo,CurrCode = item
					FROM dbo.fnSplit((--2019-08-06 00:35:53  韓國, 澳洲DEFAULT HKD
								SELECT ',' + wCurrCodeAvailable 
								FROM RollsMary.dbo.mCompany mc WITH(NoLock)
								WHERE mc.wCompNo = @sCompNo
								GROUP BY wLocationGrp,wCurrCodeAvailable
								FOR XML PATH('')
								), ',')
					WHERE item != ''
					GROUP BY item
		SELECT @sLoopIndex =  @sLoopIndex + 1, @sCompNo = NULL
	END

	BEGIN TRY
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		--declare @sNow	DATETIME2 = dbo.fnUTC8Now(),@sYearMth VARCHAR(6) = CONVERT(VARCHAR(6),dbo.fnUTC8Now(),112),@pUplvlAgentCodeIn VARCHAR(14) = '1000010181';

		;WITH cteRollSource AS (
			  SELECT 'CAPITAL' AS wRollSource UNION ALL
			  SELECT 'CAPITAL_M' AS wRollSource UNION ALL
			  SELECT 'MTHINT' AS wRollSource UNION ALL
			  SELECT 'MTHINT_M' AS wRollSource UNION ALL
			  SELECT 'CREDIT' AS wRollSource UNION ALL
			  SELECT 'CIO' AS wRollSource UNION ALL
			  SELECT 'IOU' AS wRollSource UNION ALL
			  SELECT 'HOLD_STORE' AS wRollSource UNION ALL
			  SELECT 'HOLD_COMM' AS wRollSource UNION ALL
			  SELECT wRollSource FROM (
				  SELECT 'MASTER' AS wRollSource UNION ALL
				  SELECT 'POKER' AS wRollSource
			  ) d WHERE NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'ON_TELB' AND wValue = 'Y')
		), cteAllDownAgent AS (
		  SELECT wAgentCodeIn  
		  FROM  RollsMary.dbo.mAgent
		  WHERE wUpLvlAgentCodeIn = @pUplvlAgentCodeIn AND wType = 'AGENT' AND wStatus IN ('A','I') AND wIsShareGrp = ''
		)
		,cteConditionSet AS (
		  SELECT RowID, AgentCodeIn, ProfileTranType, IsDefaultSetting, MarkerReturnDay
		  FROM SUNERP.dbo.AgentProfileConditionSet 
		  WHERE  RecStatus = 'A' 
		),cteIOUPenaltySet AS (
		  SELECT  RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn_Group, wAgentCodeIn_Share, wCreditDay_Share, wPenaltyRate_Share, 
				  wAgentCodeIn, wCreditDay, wPenaltyRate, wType, wStatus, wRemark, wUpdBy, wUpdDt, wCurrCode, wRollSource 
		  FROM RollsMary.dbo.eIOUPenaltySet 
		  WHERE wStatus = 'O'
		),cteShareGrp AS (
		   SELECT wAgentCodeIn, AgentCodeInShareGrp FROM (
				SELECT ROW_NUMBER() OVER(PARTITION BY al.wAgentCodeIn ORDER BY alGrp.wAgentLevel DESC) AS RowNum,al.wAgentCodeIn,a.wAgentCodeIn AS AgentCodeInShareGrp
				FROM RollsMary.dbo.mAgentLevel al 
				INNER JOIN RollsMary.dbo.mAgentLevel alGrp ON al.wShareLevel = alGrp.wShareLevel AND alGrp.wAgentCodeIn = al.wAgentCodeIn AND alGrp.wIsShareGrp = 'Y'
				INNER JOIN RollsMary.dbo.mAgent a ON alGrp.wLvlAgentCodeIn = a.wAgentCodeIn AND a.wShareGrp != ''
				WHERE al.wAgentCodeIn = al.wLvlAgentCodeIn 
				AND al.wExpireYearMth = ''
			AND alGrp.wExpireYearMth = '')  data WHERE RowNum = 1 AND wAgentCodeIn = @pUplvlAgentCodeIn
	   ),cteAllAgentPenaltySet AS (
	     SELECT d.* FROM (
	       SELECT ps.*  FROM cteAllDownAgent da
			INNER JOIN cteIOUPenaltySet ps ON ps.wAgentCodeIn = da.wAgentCodeIn AND ps.wType = 'I'
			UNION ALL
			SELECT ps.* 
			FROM cteIOUPenaltySet ps 
			WHERE ps.wAgentCodeIn_Share = @pUplvlAgentCodeIn AND ps.wType = 'D'
		   ) d 
		   INNER JOIN RollsMary.dbo.mCompany c ON c.wCompNo = d.wCompNo AND c.wStatus = 'A'
		   WHERE c.wLocationGrp IN (SELECT LocationGrp FROM #sCompList) AND d.wCompNo NOT IN (SELECT CompNo FROM #sCompList)
	   )
	   SELECT RowNum = ROW_NUMBER() OVER ( ORDER BY wCompNo),* INTO #sData_GenMarkerRerurnDayToIOUPenaltySet FROM (
	     --股東
		SELECT RowID= 0,wCompNo = cl.CompNo,wCageCodeIn = cl.CageCodeIn,wCurDateTime = @sNow,
			   wAgentCodeIn_Group = sg.AgentCodeInShareGrp ,
			   wAgentCodeIn_Share = ma.wAgentCodeIn,
			   wCreditDay_Share = ISNULL(ps.wCreditDay_Share,20),
			   wPenaltyRate_Share = ISNULL(ps.wPenaltyRate_Share,1),
			   wAgentCodeIn  =  '',
			   wCreditDay  = cs.MarkerReturnDay ,
			   wPenaltyRate  = ps.wPenaltyRate,
			   wType = cs.ProfileTranType,wStatus = 'O',wRemark = N'由股東下線APPS設定',wUpdBy = 1000000000 , wUpdDt = @sNow,
			   wCurrCode = cc.CurrCode,wRollSource = rs.wRollSource
		FROM cteConditionSet cs 
		INNER JOIN cteRollSource rs ON 1=1
		INNER JOIN #sCompList cl ON 1=1
		INNER JOIN #sCompCurrList cc ON cl.CompNo = cc.CompNo
		INNER JOIN RollsMary.dbo.mAgent ma ON cs.AgentCodeIn = ma.wAgentCodeIn 
		INNER JOIN cteShareGrp sg ON sg.wAgentCodeIn = cs.AgentCodeIn
		LEFT JOIN cteConditionSet cslvl  ON cslvl.AgentCodeIn = ma.wUpLvlAgentCodeIn AND cslvl.ProfileTranType = 'D'
		LEFT JOIN cteIOUPenaltySet ps ON cs.AgentCodeIn = ps.wAgentCodeIn_Share AND ps.wAgentCodeIn_Group = sg.AgentCodeInShareGrp  
					   AND cs.ProfileTranType = ps.wType AND ps.wCurrCode = cc.CurrCode AND ps.wRollSource = rs.wRollSource
					   AND ps.wCompNo = cl.CompNo AND ps.wCageCodeIn = cl.CageCodeIn
		WHERE  cs.AgentCodeIn = @pUplvlAgentCodeIn AND cs.ProfileTranType = 'D' AND cs.MarkerReturnDay <> ISNULL(ps.wCreditDay,0)
      UNION ALL
	    --下線
		SELECT RowID= 0,wCompNo = cl.CompNo,wCageCodeIn = cl.CageCodeIn,wCurDateTime = @sNow,
			   wAgentCodeIn_Group = sg.AgentCodeInShareGrp ,
			   wAgentCodeIn_Share ='' ,
			   wCreditDay_Share = 0 ,
			   wPenaltyRate_Share = 0,
			   wAgentCodeIn  = ma.wAgentCodeIn ,
			   wCreditDay  = CASE WHEN ISNULL(cs.IsDefaultSetting,'Y') = 'Y' THEN ISNULL(cslvl.MarkerReturnDay,0) ELSE cs.MarkerReturnDay END,
			   wPenaltyRate  = psd.wPenaltyRate, 
			   wType = cs.ProfileTranType,wStatus = 'O',wRemark = N'由股東下線APPS設定',wUpdBy = 1000000000 , wUpdDt = @sNow,
			   wCurrCode = cc.CurrCode,wRollSource = rs.wRollSource
		FROM cteAllDownAgent da
		LEFT JOIN cteConditionSet cs ON da.wAgentCodeIn = cs.AgentCodeIn
		INNER JOIN cteRollSource rs ON 1=1
		INNER JOIN #sCompList cl ON 1=1
		INNER JOIN #sCompCurrList cc ON cl.CompNo = cc.CompNo
		INNER JOIN RollsMary.dbo.mAgent ma ON cs.AgentCodeIn = ma.wAgentCodeIn 
		INNER JOIN cteShareGrp sg ON sg.wAgentCodeIn = ma.wUpLvlAgentCodeIn
		LEFT JOIN cteConditionSet cslvl  ON cslvl.AgentCodeIn = ma.wUpLvlAgentCodeIn AND cslvl.ProfileTranType = 'D'
		LEFT JOIN cteIOUPenaltySet psd ON cs.AgentCodeIn = psd.wAgentCodeIn AND psd.wAgentCodeIn_Group = sg.AgentCodeInShareGrp  
					   AND cs.ProfileTranType = psd.wType AND psd.wCurrCode = cc.CurrCode AND psd.wRollSource = rs.wRollSource
					   AND psd.wCompNo = cl.CompNo AND psd.wCageCodeIn = cl.CageCodeIn
		WHERE ISNULL(cs.ProfileTranType,'I') = 'I' 
		    AND ((ISNULL(cs.IsDefaultSetting,'Y') = 'Y' AND psd.RowID IS NOT NULL AND ISNULL(cslvl.MarkerReturnDay,0) <> ISNULL(psd.wCreditDay,0))
		         OR (ISNULL(cs.IsDefaultSetting,'Y') = 'N' AND cs.MarkerReturnDay <> ISNULL(psd.wCreditDay,0)))
	   UNION ALL
	     --其他地區記錄
	     SELECT  RowID= 0,wCompNo = ps.wCompNo,wCageCodeIn = ps.wCageCodeIn,wCurDateTime = @sNow,
			   wAgentCodeIn_Group = sg.AgentCodeInShareGrp ,
			   wAgentCodeIn_Share = ps.wAgentCodeIn_Share,
			   wCreditDay_Share = ps.wCreditDay_Share,
			   wPenaltyRate_Share = ps.wPenaltyRate_Share,
			   wAgentCodeIn  = ps.wAgentCodeIn ,
			   wCreditDay  = CASE WHEN ps.wType = 'D' THEN cssg.MarkerReturnDay ELSE CASE WHEN ISNULL(cs.IsDefaultSetting,'Y') = 'Y' THEN ISNULL(cslvl.MarkerReturnDay,0) ELSE cs.MarkerReturnDay END END,
			   wPenaltyRate  = ps.wPenaltyRate, 
			   wType = ps.wType,wStatus = 'O',wRemark = N'由股東下線APPS設定',wUpdBy = 1000000000, wUpdDt = @sNow,
			   wCurrCode = ps.wCurrCode,wRollSource = ps.wRollSource
		 FROM cteAllAgentPenaltySet ps
		 LEFT JOIN cteConditionSet cs ON ps.wAgentCodeIn = cs.AgentCodeIn AND ps.wType = 'I' AND cs.ProfileTranType = 'I'
		 LEFT JOIN cteConditionSet cssg ON ps.wAgentCodeIn_Share = cssg.AgentCodeIn AND ps.wType = 'D' AND cssg.ProfileTranType = 'D'
		 LEFT JOIN RollsMary.dbo.mAgent ma ON ps.wAgentCodeIn = ma.wAgentCodeIn 
		 LEFT JOIN cteConditionSet cslvl  ON cslvl.AgentCodeIn = ma.wUpLvlAgentCodeIn AND cslvl.ProfileTranType = 'D'
		 INNER JOIN cteShareGrp sg ON sg.wAgentCodeIn = CASE WHEN ps.wType = 'D' THEN ps.wAgentCodeIn_Share ELSE  ma.wUpLvlAgentCodeIn END
		 WHERE (ps.wType = 'D' AND cssg.RowID IS NOT NULL AND ps.wCreditDay <> cssg.MarkerReturnDay) 
		   OR  (ps.wType = 'I' AND IIF(ISNULL(cs.IsDefaultSetting,'Y') = 'Y',cslvl.MarkerReturnDay, cs.MarkerReturnDay) IS NOT NULL AND IIF(ISNULL(cs.IsDefaultSetting,'Y') = 'Y',cslvl.MarkerReturnDay, cs.MarkerReturnDay) <> ps.wCreditDay)
	    ) data

		IF EXISTS(SELECT 1 FROM #sData_GenMarkerRerurnDayToIOUPenaltySet) 
		BEGIN
		      --設置默認息率
			  ;WITH cteIOUPenaltySetShareGrpCurr AS (  
				  SELECT  mc.wLocationGrp, ps.wAgentCodeIn_Share, ps.wCurrCode,MIN(ps.wCreditDay_Share) AS wCreditDay_Share, MAX(ps.wPenaltyRate) AS wPenaltyRate
				  FROM RollsMary.dbo.eIOUPenaltySet ps 
				  INNER JOIN  [RollsMary].dbo.mCompany mc On ps.wCompNo = mc.wCompNo AND mc.wStatus = 'A'
				  WHERE ps.wStatus = 'O' AND ps.wType = 'D'
				  GROUP BY mc.wLocationGrp,ps.wAgentCodeIn_Share, ps.wCurrCode
				),cteIOUPenaltySetShareGrp AS (  
				  SELECT  mc.wLocationGrp, ps.wAgentCodeIn_Share, MIN(ps.wCreditDay_Share) AS wCreditDay_Share, MAX(ps.wPenaltyRate) AS wPenaltyRate
				  FROM RollsMary.dbo.eIOUPenaltySet ps 
				  INNER JOIN  [RollsMary].dbo.mCompany mc On ps.wCompNo = mc.wCompNo AND mc.wStatus = 'A'
				  WHERE ps.wStatus = 'O' AND ps.wType = 'D'
				  GROUP BY mc.wLocationGrp,ps.wAgentCodeIn_Share
				),cteIOUPenaltySetDown AS (  
				  SELECT  mc.wLocationGrp, ps.wAgentCodeIn, MIN(ps.wCreditDay) AS wCreditDay, MAX(ps.wPenaltyRate) AS wPenaltyRate
				  FROM RollsMary.dbo.eIOUPenaltySet ps 
				  INNER JOIN  [RollsMary].dbo.mCompany mc On ps.wCompNo = mc.wCompNo AND mc.wStatus = 'A'
				  WHERE ps.wStatus = 'O' AND ps.wType = 'I'
				  GROUP BY mc.wLocationGrp, ps.wAgentCodeIn
			   ),ctePenaltyRate AS (
			       SELECT ds.RowNum,wPenaltyRate = COALESCE(sgc.wPenaltyRate, sg.wPenaltyRate,1)
			       FROM #sData_GenMarkerRerurnDayToIOUPenaltySet ds 
				   INNER JOIN  [RollsMary].dbo.mCompany mc On ds.wCompNo = mc.wCompNo AND mc.wStatus = 'A'
				   LEFT JOIN cteIOUPenaltySetShareGrpCurr sgc ON mc.wLocationGrp = sgc.wLocationGrp AND  ds.wAgentCodeIn_Share = sgc.wAgentCodeIn_Share AND ds.wCurrCode  = sgc.wCurrCode
				   LEFT JOIN cteIOUPenaltySetShareGrp sg ON mc.wLocationGrp = sg.wLocationGrp AND ds.wAgentCodeIn_Share  = sg.wAgentCodeIn_Share 
				   WHERE ds.wType = 'D' AND ds.wPenaltyRate IS NULL 
			   UNION ALL
			       SELECT ds.RowNum,wPenaltyRate = COALESCE(sgc.wPenaltyRate,sd.wPenaltyRate,sg.wPenaltyRate,1)
			       FROM #sData_GenMarkerRerurnDayToIOUPenaltySet ds 
				   INNER JOIN  [RollsMary].dbo.mCompany mc On ds.wCompNo = mc.wCompNo AND mc.wStatus = 'A'
				   LEFT JOIN RollsMary.dbo.mAgent ma ON ds.wAgentCodeIn = ma.wAgentCodeIn 
				   LEFT JOIN cteIOUPenaltySetShareGrpCurr sgc ON mc.wLocationGrp = sgc.wLocationGrp AND ma.wUpLvlAgentCodeIn = sgc.wAgentCodeIn_Share AND ds.wCurrCode  = sgc.wCurrCode
				   LEFT JOIN cteIOUPenaltySetDown sd ON   mc.wLocationGrp = sd.wLocationGrp AND sd.wAgentCodeIn = ds.wAgentCodeIn 
				   LEFT JOIN cteIOUPenaltySetShareGrp sg ON mc.wLocationGrp = sg.wLocationGrp AND ma.wUpLvlAgentCodeIn = sg.wAgentCodeIn_Share 
				   WHERE ds.wType = 'I' AND ds.wPenaltyRate IS NULL 
			   )
			   UPDATE #sData_GenMarkerRerurnDayToIOUPenaltySet SET wPenaltyRate = pr.wPenaltyRate
			   FROM #sData_GenMarkerRerurnDayToIOUPenaltySet ds 
			   LEFT JOIN  ctePenaltyRate pr ON ds.RowNum = pr.RowNum
			   WHERE ds.wPenaltyRate IS NULL 

		      DECLARE @sXML XML = (SELECT *,wUpdateType = 'SYNC' FROM #sData_GenMarkerRerurnDayToIOUPenaltySet FOR XML RAW('Record'),ROOT('DataSet'))
              EXEC [RollsMary].[spa].[SetIOUPenaltySet] @pXML = @sXML, @pActionType = 'I', @pMainCompNo = 10, @pNonceToken = '', @pErrCode = @pErrCode OUTPUT, @pErrMsg = @pErrMsg OUTPUT

			  IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
		      END
		END
		
		IF @pTestMode = 1  BEGIN
		   SELECT * FROM #sData_GenMarkerRerurnDayToIOUPenaltySet
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
	    END
			   
      END TRY
      BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET @sErrorNum = ERROR_NUMBER();
			SET @pErrCode = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 70001;
                END;

            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log
				    EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
					
                END;
            ELSE
                THROW;             			
                              
      END CATCH;
      IF OBJECT_ID('tempdb..#sData_GenMarkerRerurnDayToIOUPenaltySet') IS NOT NULL
            DROP TABLE #sData_GenMarkerRerurnDayToIOUPenaltySet;
	  IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
            DROP TABLE #sCompList;
	  IF OBJECT_ID('tempdb..#sCompCurrList') IS NOT NULL
            DROP TABLE #sCompCurrList;
END

GO
