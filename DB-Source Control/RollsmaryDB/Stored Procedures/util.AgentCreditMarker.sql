SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[AgentCreditMarker]
AS
BEGIN
	SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	-- 唱M sp
	--EXEC [util].[AgentCreditMarker]
CREATE TABLE #Rtn
	(
		wAgentCodeIn		VARCHAR(14),
		wIsDirectCreditAcc	CHAR(1),
		wAgentLevel			INT,
		wDate				DATE,
		wCreditAmt			NUMERIC(18,4) DEFAULT 0,
		wMarkerAmt			NUMERIC(18,4) DEFAULT 0,
		wMarkerExpireAmt	NUMERIC(18,4) DEFAULT 0,
		wCheckedAmt			NUMERIC(18,4) DEFAULT 0
		UNIQUE Clustered (wAgentCodeIn)
	)
	--CREATE CLUSTERED INDEX idx_tmp_sRtn ON #Rtn(wAgentCodeIn,wIsDirectCreditAcc,wAgentLevel)

	CREATE TABLE #sLoop
	(	
		wRowID				BIGINT,
		wAgentCodeIn		VARCHAR(14),
		wIsDirectCreditAcc	CHAR(1),
		wAgentLevel			INT
		UNIQUE Clustered (wRowID)
	)
	--CREATE CLUSTERED INDEX idx_tmp_sLoop ON #sLoop(wRowID)
	CREATE TABLE #sAgentFilter (
    	wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL,
        wAgentLevel			INT
    )

    --CREATE CLUSTERED INDEX idx_tmp_sAgentFilter ON #sAgentFilter(wAgentCodeIn)


	CREATE TABLE #sDAgentFilter (
    	wAgentCodeIn		VARCHAR(14),
        wAgentLevel			INT
    )
	CREATE CLUSTERED INDEX idx_tmp_sDAgentFilter ON #sDAgentFilter (wAgentCodeIn)
    

	--CREATE TABLE #sAgentLevel (
 --   	wAgentCodeIn		VARCHAR(14) ,
	--	wLvlAgentCodeIn		VARCHAR(14) ,
 --       wAgentLevel			INT
 --   )
	--CREATE CLUSTERED INDEX idx_tmp_sAgentLevel ON #sAgentLevel(wAgentCodeIn,wLvlAgentCodeIn)

	CREATE TABLE #sAgentIOU (
    	wAgentCodeIn		VARCHAR(14) ,
		wRefNo				VARCHAR(15),
		wCurDateTime		DATETIME2 ,
        wCurrCode			VARCHAR(3),
		wFxRate				NUMERIC(12,6),
		wOutstanding		NUMERIC(18,4),
		wOverdue			CHAR(1),
		wRateType			CHAR(1)
    )
	CREATE CLUSTERED INDEX idx_tmp_sAgentIOU ON #sAgentIOU(wAgentCodeIn,wCurDateTime)
	
	CREATE TABLE #sAgentDeductIOU (
    	wAgentCodeIn		VARCHAR(14) ,
		wRefNo				VARCHAR(15),
		wCurDateTime		DATETIME2 ,
		wOutstanding		NUMERIC(18,4)
        UNIQUE Clustered (wRefNo)
    )
	--CREATE CLUSTERED INDEX idx_tmp_sAgentDeductIOU ON #sAgentDeductIOU(wAgentCodeIn,wCurDateTime)

	CREATE TABLE #sLoopDtl (
		wRowID				BIGINT,
		wRefNo				VARCHAR(15),
    	wAgentCodeIn		VARCHAR(14) ,
		wCurDateTime		DATETIME2 ,
		wOutstanding		NUMERIC(18,4)
       UNIQUE Clustered (wRowID)
    )
	
		

	CREATE TABLE #sIncludeAgent (
    	wAgentCodeIn		VARCHAR(14) 
		PRIMARY KEY (
			
			wAgentCodeIn
			)
    )


	CREATE TABLE #sAgent_UpLvl_AgentLevel (
			RowID				BIGINT,
			wAgentCodeIn		VARCHAR(18),
			wLvlAgentCodeIn		VARCHAR(18),
			wAgentLevel			INT,
			wCapitalAmt			NUMERIC(18,4) DEFAULT 0,
			wMonthlyAmt			NUMERIC(18,4) DEFAULT 0
			PRIMARY KEY (
			
			RowID
			)
	);
	--CREATE CLUSTERED INDEX idx_tmp_sIncludeAgent ON #sIncludeAgent(wAgentCodeIn)
	
	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	INSERT INTO #sAgentIOU(wAgentCodeIn,wRefNo,wCurDateTime,wCurrCode,wFxRate,wOutstanding,wOverdue,wRateType)
	SELECT wAgentCodeIn,wRefNo,wCurDateTime,wCurrCode,wFxRate,wAmount - wTotSetAmt - wFreezeAmt,wOverdue,wRateType 
	--FROM dbo.mAgentIOU
	FROM dbo.mAgentIOU WHERE wBadDebt = 'N'

	IF (SELECT COUNT(*) FROM  dbo.eCreditMarker WHERE wDate = CONVERT(DATE,dbo.fnUTC8Now())) > 0 BEGIN
		DELETE dbo.eCreditMarker WHERE wDate = CONVERT(DATE,dbo.fnUTC8Now())
	END 

	INSERT INTO #Rtn(wAgentCodeIn,wIsDirectCreditAcc,wAgentLevel,wDate)
	SELECT wAgentCodeIn,ISNULL(wIsDirectCreditAcc,'N'),wAgentLevel,dbo.fnUTC8Now() FROM dbo.mAgent WHERE wType = 'AGENT' AND wStatus != 'T'
	--AND 
	
	DECLARE @sOutStanding NUMERIC(18,4) ,@sExpireAmt NUMERIC(18,4),@sCapitalAmt NUMERIC(18,4),@sMonthlyAmt NUMERIC(18,4);

	WITH cteAllCreditTran AS (
	   SELECT wAgentCodeIn, wCapitalAmt, wCreditAmt, wMasterCasinoCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wForeignCapitalAmt, wCurrCode, wStatus FROM dbo.eCreditTran AS ect WITH (NOLOCK)
	--    UNION ALL
	--    SELECT wAgentCodeIn, wCapitalAmt, wCreditAmt, wMasterCasinoCreditAmt, wCreditCapitalAmt, wMthInterestAmt, wForeignCapitalAmt, wCurrCode, wStatus FROM arch.vwCreditTran AS vct WITH (NOLOCK)
	)
	UPDATE rt SET rt.wCreditAmt = ISNULL(ec.wCreditAmt,0) FROM #Rtn rt
	LEFT JOIN 
	 (
			SELECT ct.wAgentCodeIn,
				wCreditAmt = SUM((ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wMasterCasinoCreditAmt, 0)+ ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wMthInterestAmt, 0) + ISNULL(ct.wForeignCapitalAmt, 0)) * ISNULL(mcp.wFxRate, 1))
			FROM cteAllCreditTran ct
					
			LEFT JOIN 
				#sCurrRate mcp
			ON ct.wCurrCode = mcp.wCurrCode
			WHERE 
				 ct.wStatus = 'O'
			GROUP BY ct.wAgentCodeIn--,
				--wURemark
			) ec ON ec.wAgentCodeIn = rt.wAgentCodeIn
		
		INSERT INTO 
    			#sAgentFilter(wAgentCodeIn, wAgentLevel) 
			SELECT 
    			a.wAgentCodeIn, a.wAgentLevel
			FROM 
    			#Rtn a
	
		INSERT INTO 
    			#sDAgentFilter(wAgentCodeIn, wAgentLevel) 
			SELECT 
    			a.wAgentCodeIn, a.wAgentLevel
			FROM 
    			#Rtn a
			WHERE 
		    	(a.wIsDirectCreditAcc = 'Y')  

		DECLARE @sLoopStart INT ,@sLoopCount INT,@sAgentCodeIn VARCHAR(14),@sIsDirectCreditAcc	CHAR(1),@sAgentLevel INT,
				@sLoopHeaderStart INT ,@sLoopHeaderCount INT ,@sDAgentCodeIN VARCHAR(14),@sLoopDtlStart INT ,@sLoopDtlCount INT ,@sRealOutStanding NUMERIC(18,4) ,@sRefNo VARCHAR(15)

		
		--	DELETE FROM #Rtn WHERE (wAgentCodeIn != '1000010180' AND wAgentCodeIn != '1000010271' AND wAgentCodeIn != '1000010856')


		INSERT INTO #sLoop(wRowID,wAgentCodeIn,wIsDirectCreditAcc,wAgentLevel)
			SELECT ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), wAgentCodeIn, wIsDirectCreditAcc, wAgentLevel
			From #Rtn

		SET @sLoopStart = 1
		SELECT @sLoopCount = COUNT(*) FROM #sLoop
		WHILE @sLoopStart <= @sLoopCount 
		BEGIN				
			SELECT @sAgentCodeIn = wAgentCodeIn, @sIsDirectCreditAcc = wIsDirectCreditAcc, @sAgentLevel = wAgentLevel FROM #sLoop WHERE wRowID = @sLoopStart
		--	SELECT * FROM #sLoop WHERE wRowID = @sLoopStart
			--SELECT* FROM #sLoop WHERE wRowID = @sLoopStart
			TRUNCATE TABLE #sIncludeAgent
			TRUNCATE TABLE #sAgent_UpLvl_AgentLevel
			TRUNCATE TABLE #sAgentDeductIOU

			IF (@sIsDirectCreditAcc = 'Y') BEGIN 

				;WITH cteDirectAgent AS (
					SELECT
						wAgentCodeIn = al.wAgentCodeIn, wAgentLevel = MAX(filDirectCredit.wAgentLevel)
					FROM
						dbo.mAgentLevel al  WITH (NOLOCK) 
					INNER JOIN
						#sDAgentFilter filDirectCredit ON al.wAgentCodeIn = filDirectCredit.wAgentCodeIn 
					WHERE
            			al.wLvlAgentCodeIn = @sAgentCodeIn
						AND al.wExpireYearMth = ''
					GROUP BY
            			al.wAgentCodeIn
					), cteDirectCreditLevel AS (
						SELECT 
							al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
						FROM 
							dbo.mAgentLevel al  WITH (NOLOCK) 
						INNER JOIN
							cteDirectAgent dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
						WHERE al.wExpireYearMth = ''
						GROUP BY 
							al.wAgentCodeIn
					)
					INSERT INTO #sIncludeAgent (wAgentCodeIn)
					
								SELECT
									dcal.wAgentCodeIn
								FROM
									cteDirectCreditLevel dcal
								INNER JOIN
									dbo.mAgentLevel al WITH (NOLOCK)  ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
								WHERE al.wExpireYearMth = ''
								GROUP BY
									dcal.wAgentCodeIn, al.wLvlAgentCodeIn
						PRINT @sLoopStart
			END 
			ELSE BEGIN 
				
				PRINT @sLoopStart
								INSERT INTO #sIncludeAgent (wAgentCodeIn)
								SELECT
									al.wAgentCodeIn
								FROM
									dbo.mAgentLevel al WITH (NOLOCK) 
								INNER JOIN
									#sAgentFilter filDirectCredit ON al.wAgentCodeIn = filDirectCredit.wAgentCodeIn
								WHERE
                        			al.wLvlAgentCodeIn = @sAgentCodeIn
								AND	
									al.wExpireYearMth = ''
								GROUP BY
									al.wAgentCodeIn
							
				
					--SELECT * FROM #Rtn WHERE wAgentCodeIn = @sAgentCodeIn
			END 
			
			--INSERT INTO #sGetCreditControlAgent_UpLvl 
			--EXEC spq.GetCreditControlAgent_UpLvl @sAgentCodeIn

			INSERT INTO #sAgent_UpLvl_AgentLevel (RowID,wLvlAgentCodeIn,wAgentCodeIn,wAgentLevel)
			SELECT 
    			ROW_NUMBER() OVER(ORDER BY b.wAgentLevel DESC),a.wLvlAgentCodeIn, a.wAgentCodeIn,b.wAgentLevel
			FROM 
    			dbo.mAgentLevel a
			INNER JOIN 
				dbo.mAgentLevel b on a.wAgentCodeIn = b.wLvlAgentCodeIn and b.wAgentCodeIn = b.wLvlAgentCodeIn
			INNER JOIN #sIncludeAgent ia ON a.wAgentCodeIn = ia.wAgentCodeIn
			WHERE 
				a.wLvlAgentCodeIn = @sAgentCodeIn 
			AND
        		a.wType = 'AGENT' AND a.wExpireYearMth =''
			AND
        		b.wType = 'AGENT' AND b.wExpireYearMth =''
			

						SELECT 
							@sOutStanding = SUM((iou.wOutstanding) * CASE WHEN iou.wRateType = 'D' THEN mcp.wFxRate ELSE iou.wFxRate END ),
							@sExpireAmt = SUM(CASE WHEN iou.wOverdue = 'Y' THEN (iou.wOutstanding) * CASE WHEN iou.wRateType = 'D' THEN mcp.wFxRate ELSE iou.wFxRate END ELSE 0 END)
						FROM 
							#sAgent_UpLvl_AgentLevel ml 
						INNER JOIN 
							#sAgentIOU iou ON ml.wAgentCodeIn = iou.wAgentCodeIn
						LEFT JOIN 
								#sCurrRate mcp
						ON iou.wCurrCode = mcp.wCurrCode
					

			UPDATE #Rtn SET wMarkerAmt = ISNULL(@sOutStanding,0), wMarkerExpireAmt = ISNULL(@sExpireAmt,0) WHERE wAgentCodeIn = @sAgentCodeIn;


			WITH cteAllCreditTran AS (
				SELECT wAgentCodeIn, wCapitalAmt, wMthInterestAmt, wForeignCapitalAmt, wCurrCode, wStatus FROM dbo.eCreditTran AS ect WITH (NOLOCK)
				-- UNION ALL
				-- SELECT wAgentCodeIn, wCapitalAmt, wMthInterestAmt, wForeignCapitalAmt, wCurrCode, wStatus FROM arch.vwCreditTran AS vct WITH (NOLOCK)
			)
			UPDATE al SET al.wCapitalAmt = ec.wCapitalAmt,
						  al.wMonthlyAmt = ec.wMonthlyAmt
			FROM #sAgent_UpLvl_AgentLevel al INNER JOIN 

			(SELECT ct.wAgentCodeIn,
				wCapitalAmt = SUM((ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wForeignCapitalAmt, 0)) * ISNULL(mcp.wFxRate, 1)),
				wMonthlyAmt = SUM(( ISNULL(ct.wMthInterestAmt, 0)) * ISNULL(mcp.wFxRate, 1))
			FROM cteAllCreditTran ct
					
			LEFT JOIN 
				#sCurrRate mcp
			ON ct.wCurrCode = mcp.wCurrCode
			WHERE 
				 ct.wStatus = 'O'
			GROUP BY ct.wAgentCodeIn)
			ec
			
			 ON al.wAgentCodeIn = ec.wAgentCodeIn 

			IF (@sOutStanding ! = 0) BEGIN

				INSERT INTO #sAgentDeductIOU (wAgentCodeIn,wRefNo,	wCurDateTime,wOutstanding)
				SELECT iou.wAgentCodeIn,iou.wRefNo,iou.wCurDateTime,iou.wOutstanding FROM #sAgentIOU iou INNER JOIN 
				dbo.mAgentLevel ml  ON ml.wAgentCodeIn = iou.wAgentCodeIn
				INNER JOIN  #sIncludeAgent ia  ON iou.wAgentCodeIn = ia.wAgentCodeIn
				WHERE ml.wLvlAgentCodeIn = @sAgentCodeIn AND ml.wExpireYearMth = ''
				SET @sLoopHeaderStart = 1
				SELECT @sLoopHeaderCount = COUNT(*) FROM #sAgent_UpLvl_AgentLevel WHERE  wAgentLevel > @sAgentLevel
				WHILE @sLoopHeaderStart <= @sLoopHeaderCount 
				BEGIN	
				
					IF (SELECT COUNT(*) FROM #sAgent_UpLvl_AgentLevel WHERE (wCapitalAmt != 0 OR wMonthlyAmt != 0 )  AND RowID = @sLoopHeaderStart) > 0 BEGIN	
						SELECT @sCapitalAmt =wCapitalAmt,  @sMonthlyAmt= wMonthlyAmt,@sDAgentCodeIN = wAgentCodeIn FROM #sAgent_UpLvl_AgentLevel WHERE RowID = @sLoopHeaderStart
					--	SELECT * FROM #sAgent_UpLvl_AgentLevel WHERE RowID = @sLoopHeaderStart
						if (@sMonthlyAmt > 0) BEGIN
							--月息減MARKER
							TRUNCATE TABLE #sLoopDtl 
							INSERT INTO #sLoopDtl (wRowID,wRefNo,wAgentCodeIn,wCurDateTime,wOutstanding)
						SELECT 	ROW_NUMBER() OVER(ORDER BY iou.wCurDateTime ), iou.wRefNo,iou.wAgentCodeIn,iou.wCurDateTime,iou.wOutstanding FROM #sAgentDeductIOU iou 
							INNER JOIN dbo.mAgentLevel ml ON iou.wAgentCodeIn  = ml.wAgentCodeIn 
						WHERE ml.wLvlAgentCodeIn = @sDAgentCodeIN AND ml.wExpireYearMth = '' AND iou.wOutstanding > 0

							SET @sLoopDtlStart = 1
							SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
							WHILE @sLoopDtlStart <= @sLoopDtlCount 
							BEGIN	
							SELECT @sRefNo = wRefNo  FROM  #sLoopDtl  WHERE wRowID = @sLoopDtlStart
							SELECT @sRealOutStanding = wOutStanding FROM  #sAgentDeductIOU WHERE wRefNo =  @sRefNo
							if (@sMonthlyAmt > 0) BEGIN
								SET @sMonthlyAmt = @sMonthlyAmt  - @sRealOutStanding;
								if (@sMonthlyAmt > 0) BEGIN 
									--_CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
									--_CreditDetail.wRealOutStanding = 0;
									UPDATE #sAgentDeductIOU SET wOutStanding  = 0 WHERE wRefNo =  @sRefNo
								END
								ELSE IF (@sMonthlyAmt < 0)  BEGIN
									--_CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _tmpRealDLCapital;
									--SET_CreditDetail.wRealOutStanding = _CreditHeader.wRealDLCapital * -1;
									UPDATE #sAgentDeductIOU SET wOutStanding  = @sMonthlyAmt * -1 WHERE wRefNo =  @sRefNo
								   SET  @sMonthlyAmt = 0;
									 --ELSE IF (_CreditHeader.wRealDLCapital < 0)  BEGIN
				--                    _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _tmpRealDLCapital;
				--                    _CreditDetail.wRealOutStanding = _CreditHeader.wRealDLCapital * -1;
				--                    _CreditHeader.wRealDLCapital = 0;
								END 
								--ELSE IF  (_CreditHeader.wRealDLCapital == 0) {
								--    _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
								--    _CreditDetail.wRealOutStanding = 0;
								--}
								ELSE IF (@sMonthlyAmt = 0) BEGIN
									--_CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
									--_CreditDetail.wRealOutStanding = 0;
									UPDATE #sAgentDeductIOU SET wOutStanding  = 0 WHERE wRefNo =  @sRefNo
								END
								
							END
							SET @sLoopDtlStart  = @sLoopDtlStart + 1
						END 

						if (@sCapitalAmt > 0) BEGIN
									--股本減MARKER
									TRUNCATE TABLE #sLoopDtl 
									INSERT INTO #sLoopDtl (wRowID,wRefNo,wAgentCodeIn,wCurDateTime,wOutstanding)
									SELECT 	ROW_NUMBER() OVER(ORDER BY iou.wCurDateTime ), iou.wRefNo,iou.wAgentCodeIn,iou.wCurDateTime,iou.wOutstanding FROM #sAgentDeductIOU iou 
										INNER JOIN dbo.mAgentLevel ml ON iou.wAgentCodeIn  = ml.wAgentCodeIn 
									WHERE ml.wLvlAgentCodeIn = @sDAgentCodeIN AND ml.wExpireYearMth = '' AND iou.wOutstanding > 0

									SET @sLoopDtlStart = 1
									SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
									WHILE @sLoopDtlStart <= @sLoopDtlCount 
									BEGIN	
									SELECT @sRefNo = wRefNo  FROM  #sLoopDtl  WHERE wRowID = @sLoopDtlStart
									SELECT @sRealOutStanding = wOutStanding FROM  #sAgentDeductIOU WHERE wRefNo =  @sRefNo
									if (@sCapitalAmt > 0) BEGIN
										SET @sCapitalAmt = @sCapitalAmt  - @sRealOutStanding;
										if (@sCapitalAmt > 0) BEGIN 
											--_CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
											--_CreditDetail.wRealOutStanding = 0;
											UPDATE #sAgentDeductIOU SET wOutStanding  = 0 WHERE wRefNo =  @sRefNo
										END
										ELSE IF (@sCapitalAmt < 0)  BEGIN
											--_CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _tmpRealDLCapital;
											--SET_CreditDetail.wRealOutStanding = _CreditHeader.wRealDLCapital * -1;
											UPDATE #sAgentDeductIOU SET wOutStanding  = @sCapitalAmt * -1 WHERE wRefNo =  @sRefNo
										   SET  @sCapitalAmt = 0;
											 --ELSE IF (_CreditHeader.wRealDLCapital < 0)  BEGIN
						--                    _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _tmpRealDLCapital;
						--                    _CreditDetail.wRealOutStanding = _CreditHeader.wRealDLCapital * -1;
						--                    _CreditHeader.wRealDLCapital = 0;
										END 
										--ELSE IF  (_CreditHeader.wRealDLCapital == 0) {
										--    _CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
										--    _CreditDetail.wRealOutStanding = 0;
										--}
										ELSE IF (@sCapitalAmt = 0) BEGIN
											--_CreditDetail.wRealDeduction = _CreditDetail.wRealDeduction + _CreditDetail.wRealOutStanding;
											--_CreditDetail.wRealOutStanding = 0;
											UPDATE #sAgentDeductIOU SET wOutStanding  = 0 WHERE wRefNo =  @sRefNo
										END
										
									END 
									SET @sLoopDtlStart  = @sLoopDtlStart + 1
								END
							END 
						
				END 
						
					
					
					
			END 
					SET @sLoopHeaderStart = @sLoopHeaderStart + 1
				END

					DECLARE @sSum NUMERIC(18,4)
					SELECT @sSum =  SUM(wOutStanding) FROM #sAgentDeductIOU
					UPDATE #Rtn SET wCheckedAmt  = @sSum WHERE wAgentCodeIn = @sAgentCodeIn

			END
				
				SET  @sLoopStart =  @sLoopStart + 1;
			END

				
	INSERT INTO  dbo.eCreditMarker
	        ( wAgentCodeIn ,
	          wDate ,
	          wCreditAmt ,
	          wMarkerAmt ,
	          wMarkerExpireAmt ,
	          wCheckedAmt
	        )
	
	SELECT wAgentCodeIn ,
	          wDate ,
	          wCreditAmt ,
	          wMarkerAmt ,
	          wMarkerExpireAmt ,
	          wCheckedAmt
			 FROM #Rtn 

	
	
		IF OBJECT_ID('tempdb..#Rtn') IS NOT NULL
	DROP TABLE #Rtn

	IF OBJECT_ID('tempdb..#sLoop') IS NOT NULL
	DROP TABLE #sLoop

	IF OBJECT_ID('tempdb..#sAgentLevel') IS NOT NULL
	DROP TABLE #sAgentLevel

	IF OBJECT_ID('tempdb..#sAgentIOU') IS NOT NULL
	DROP TABLE #sAgentIOU

	IF OBJECT_ID('tempdb..#sAgentFilter') IS NOT NULL
	DROP TABLE #sAgentFilter
	
	IF OBJECT_ID('tempdb..#sDAgentFilter') IS NOT NULL
	DROP TABLE #sDAgentFilter
	
	IF OBJECT_ID('tempdb..#sAgentUpLv') IS NOT NULL
	DROP TABLE #sAgentUpLv
	
	IF OBJECT_ID('tempdb..#sIncludeAgent') IS NOT NULL
	DROP TABLE #sIncludeAgent

	IF OBJECT_ID('tempdb..#sAgent_UpLvl_AgentLevel') IS NOT NULL
	DROP TABLE #sAgent_UpLvl_AgentLevel
	 
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate
	
	IF OBJECT_ID('tempdb..#sAgentDeductIOU') IS NOT NULL
	DROP TABLE #sAgentDeductIOU
	
	IF OBJECT_ID('tempdb..#sLoopDtl') IS NOT NULL
	DROP TABLE #sLoopDtl


END
GO
