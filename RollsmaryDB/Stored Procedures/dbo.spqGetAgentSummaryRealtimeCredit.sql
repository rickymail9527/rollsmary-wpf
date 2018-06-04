SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentSummaryRealtimeCredit] (
	@pAgentCodeIn					VARCHAR(14),
    @pRealTimeTotalIOUAmt			NUMERIC(18, 4) OUTPUT,
    @pRealTimeTotalIOULineAmt		NUMERIC(18, 4) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
    
    DECLARE 
    	@sAgentLevel	INT, 
        @sShareGrp		NVARCHAR(10)
    SELECT @sAgentLevel = wAgentLevel, @sShareGrp = wShareGrp FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn

	CREATE TABLE #sCal (
		wAgentCodeIn VARCHAR(14) PRIMARY KEY, 
        wAgentLevel INT,
	    wLvl1 VARCHAR(14), 
	    wLvl2 VARCHAR(14), 
	    wLvl3 VARCHAR(14), 
	    wLvl4 VARCHAR(14), 
	    wLvl5 VARCHAR(14), 
	    wLvl6 VARCHAR(14), 
	    wLvl7 VARCHAR(14), 
	    wLvl8 VARCHAR(14), 
	    wLvl9 VARCHAR(14), 
	    wM1 NUMERIC(18, 4) DEFAULT 0, -- Capital + MthInterest
	    wM2 NUMERIC(18, 4) DEFAULT 0,
	    wM3 NUMERIC(18, 4) DEFAULT 0,
	    wM4 NUMERIC(18, 4) DEFAULT 0,
	    wM5 NUMERIC(18, 4) DEFAULT 0,
	    wM6 NUMERIC(18, 4) DEFAULT 0,
	    wM7 NUMERIC(18, 4) DEFAULT 0,
	    wM8 NUMERIC(18, 4) DEFAULT 0,
	    wM9 NUMERIC(18, 4) DEFAULT 0,
	    wF1 NUMERIC(18, 4) DEFAULT 0, -- Freeze Amt
	    wF2 NUMERIC(18, 4) DEFAULT 0,
	    wF3 NUMERIC(18, 4) DEFAULT 0,
	    wF4 NUMERIC(18, 4) DEFAULT 0,
	    wF5 NUMERIC(18, 4) DEFAULT 0,
	    wF6 NUMERIC(18, 4) DEFAULT 0,
	    wF7 NUMERIC(18, 4) DEFAULT 0,
	    wF8 NUMERIC(18, 4) DEFAULT 0,
	    wF9 NUMERIC(18, 4) DEFAULT 0,
	    wC1 NUMERIC(18, 4) DEFAULT 0, -- credit to this level
	    wC2 NUMERIC(18, 4) DEFAULT 0,
	    wC3 NUMERIC(18, 4) DEFAULT 0,
	    wC4 NUMERIC(18, 4) DEFAULT 0,
	    wC5 NUMERIC(18, 4) DEFAULT 0,
	    wC6 NUMERIC(18, 4) DEFAULT 0,
	    wC7 NUMERIC(18, 4) DEFAULT 0,
	    wC8 NUMERIC(18, 4) DEFAULT 0,
	    wC9 NUMERIC(18, 4) DEFAULT 0,
	    wAC1 NUMERIC(18, 4) DEFAULT 0, -- accumulated credit to this level
	    wAC2 NUMERIC(18, 4) DEFAULT 0,
	    wAC3 NUMERIC(18, 4) DEFAULT 0,
	    wAC4 NUMERIC(18, 4) DEFAULT 0,
	    wAC5 NUMERIC(18, 4) DEFAULT 0,
	    wAC6 NUMERIC(18, 4) DEFAULT 0,
	    wAC7 NUMERIC(18, 4) DEFAULT 0,
	    wAC8 NUMERIC(18, 4) DEFAULT 0,
	    wAC9 NUMERIC(18, 4) DEFAULT 0,
	    wSG4 VARCHAR(1) DEFAULT 'N',
	    wSG5 VARCHAR(1) DEFAULT 'N',
	    wSG6 VARCHAR(1) DEFAULT 'N',
	    wSG7 VARCHAR(1) DEFAULT 'N',
	    wSG8 VARCHAR(1) DEFAULT 'N',
	    wSG9 VARCHAR(1) DEFAULT 'N',
       	wDoneCal BIT DEFAULT 0
	)

	;WITH cteAgentLevel AS (
		SELECT * FROM mAgentLevel al WITH (NOLOCK) WHERE wExpireYearMth = ''
	), cteAL AS (
		SELECT 
	    	al.wAgentCodeIn, al.wAgentLevel, al.wIsShareGrp, 
	        wAgentLevel2 = CAST(al.wAgentLevel AS VARCHAR(2))+'_',
	        wAgentLevel3 = CAST(al.wAgentLevel AS VARCHAR(2))+'@', 
            wAgentLevel4 = CAST(al.wAgentLevel AS VARCHAR(2))+'#',   	
	        al.wLvlAgentCodeIn, acuCapMth.wCapMthAmt, acuCapMth.wFreezeAmt
		FROM 
	    	cteAgentLevel al
	    INNER JOIN
	    	(SELECT wAgentCodeIn FROM cteAgentLevel WHERE wLvlAgentCodeIn = @pAgentCodeIn) alFilter ON al.wAgentCodeIn = alFilter.wAgentCodeIn
	    INNER JOIN
	    	vwAgentHasCreditOrIOU acu ON al.wAgentCOdeIn = acu.wAgentCodeIn
	    LEFT JOIN
	    	vwAgentHasCreditOrIOU acuCapMth ON al.wLvlAgentCodeIn = acuCapMth.wAgentCodeIn
	)

	INSERT INTO
		#sCal (wAgentCodeIn, 
        wLvl1, wLvl2, wLvl3, wLvl4, wLvl5, wLvl6, wLvl7, wLvl8, wLvl9, 
        wM1, wM2, wM3, wM4, wM5, wM6, wM7, wM8, wM9, 
        wF1, wF2, wF3, wF4, wF5, wF6, wF7, wF8, wF9, 
        wSG4, wSG5, wSG6, wSG7, wSG8, wSG9)
	SELECT 
		wAgentCodeIn,
	    wLvl1=MAX([1]), wLvl2=MAX([2]), wLvl3=MAX([3]), wLvl4=MAX([4]), wLvl5=MAX([5]), wLvl6=MAX([6]), wLvl7=MAX([7]), wLvl8=MAX([8]), wLvl9=MAX([9]),
	    wCapMth1=ISNULL(MAX([1_]), 0), wCapMth2=ISNULL(MAX([2_]), 0), wCapMth3=ISNULL(MAX([3_]), 0), wCapMth4=ISNULL(MAX([4_]), 0), wCapMth5=ISNULL(MAX([5_]), 0), 
	    wCapMth6=ISNULL(MAX([6_]), 0), wCapMth7=ISNULL(MAX([7_]), 0), wCapMth8=ISNULL(MAX([8_]), 0), wCapMth9=ISNULL(MAX([9_]), 0),
	    wF1=MAX([1#]), wF2=MAX([2#]), wF3=MAX([3#]), wF4=MAX([4#]), wF5=MAX([5#]), wF6=MAX([6#]), wF7=MAX([7#]), wF8=MAX([8#]), wF9=MAX([9#]),
        wSG4 = ISNULL(MAX([4@]), ''), wSG5 = ISNULL(MAX([5@]), ''), wSG6 = ISNULL(MAX([6@]), ''), wSG7 = ISNULL(MAX([7@]), ''), wSG8 = ISNULL(MAX([8@]), ''), wSG9 = ISNULL(MAX([9@]), '')
	FROM cteAL
	PIVOT (MAX(wLvlAgentCodeIn) FOR wAgentLevel IN ([1],[2],[3],[4],[5],[6],[7],[8],[9])) p
	PIVOT (MAX(wCapMthAmt) FOR wAgentLevel2 IN ([1_],[2_],[3_],[4_],[5_],[6_],[7_],[8_],[9_])) p1
	PIVOT (MAX(wFreezeAmt) FOR wAgentLevel4 IN ([1#],[2#],[3#],[4#], [5#], [6#], [7#], [8#], [9#])) p2
	PIVOT (MAX(wIsShareGrp) FOR wAgentLevel3 IN ([4@], [5@], [6@], [7@], [8@], [9@])) p3
	GROUP BY wAgentCodeIn

	UPDATE 
		c
    SET
    	wAgentLevel = a.wAgentLevel
    FROM
    	#sCal c
    LEFT JOIN
    	mAgent a WITH (NOLOCK) ON c.wAgentCodeIn = a.wAgentCodeIn

	DECLARE
		@wAgentCode_Display NVARCHAR(30), @wAgentLevel INT, @wShareGrp NVARCHAR(10), @wAgentCodeIn VARCHAR(14), @wCapMthAmt NUMERIC(18,4), @wCapitalAmt NUMERIC(18,4), @wMthInterestAmt NUMERIC(18,4), @wFreezeAmt NUMERIC(18,4), @wIOUMU NUMERIC(18,4), @wIOUM NUMERIC(18,4), @wIOUU NUMERIC(18,4)
	
    
	DECLARE curACU CURSOR FOR 
	     SELECT 
         	vwa.* 
         FROM 
         	vwAgentHasCreditOrIOU vwa 
         INNER JOIN 
         	#sCal filter ON vwa.wAgentCodeIn = filter.wAgentCodeIn
         WHERE 
         	wShareGrp LIKE @sShareGrp + '%'
         ORDER BY wAgentLevel DESC, wAgentCodeIn
	OPEN curACU
	FETCH NEXT FROM curACU INTO @wAgentCode_Display, @wAgentLevel, @wShareGrp, @wAgentCodeIn, @wCapMthAmt, @wCapitalAmt, @wMthInterestAmt, @wFreezeAmt, @wIOUMU, @wIOUM, @wIOUU

	WHILE @@FETCH_STATUS = 0 BEGIN
	    UPDATE
	    	#sCal
	    SET
	    	-- 股東組唔洗理, 係唔係都要加, 
            -- fnMinimum, 如果呢個借貸係下層無超過的, 就唔好供俾上線, 但係多出來既額, 又唔可以俾上線用, 所係最小係 0 ...
            
	    	wC9 = CASE WHEN wSG9 = 'Y' THEN @wIOUMU ELSE CASE WHEN wLvl9 IS NOT NULL THEN @wIOUMU ELSE 0 END END,
	        wC8 = CASE WHEN wSG8 = 'Y' THEN @wIOUMU ELSE CASE WHEN wLvl8 IS NOT NULL THEN 
            		-1 * 
                    dbo.fnMinimum(
                    	(CASE WHEN wAgentLevel > 8 THEN 1 ELSE 0 END * dbo.fnMaximum(wM9+wF9-wAC9, 0)) 
                    - @wIOUMU, 0) ELSE 0 END END,
	        wC7 = CASE WHEN wSG7 = 'Y' THEN @wIOUMU ELSE CASE WHEN wLvl7 IS NOT NULL THEN 
            		-1 * 
                    dbo.fnMinimum(
                    	(CASE WHEN wAgentLevel > 8 THEN 1 ELSE 0 END * dbo.fnMaximum(wM9+wF9-wAC9, 0)) 
                    	+ (CASE WHEN wAgentLevel > 7 THEN 1 ELSE 0 END * dbo.fnMaximum(wM8+wF8-wAC8, 0)) 
                    - @wIOUMU, 0) ELSE 0 END END,
	    	wC6 = CASE WHEN wSG6 = 'Y' THEN @wIOUMU ELSE CASE WHEN wLvl6 IS NOT NULL THEN 
            		-1 * 
                    dbo.fnMinimum(
                    	(CASE WHEN wAgentLevel > 8 THEN 1 ELSE 0 END * dbo.fnMaximum(wM9+wF9-wAC9, 0)) 
                    	+ (CASE WHEN wAgentLevel > 7 THEN 1 ELSE 0 END * dbo.fnMaximum(wM8+wF8-wAC8, 0)) 
                        + (CASE WHEN wAgentLevel > 6 THEN 1 ELSE 0 END * dbo.fnMaximum(wM7+wF7-wAC7, 0))
                    - @wIOUMU, 0) ELSE 0 END END,
	        wC5 = CASE WHEN wSG5 = 'Y' THEN @wIOUMU ELSE CASE WHEN wLvl5 IS NOT NULL THEN 
            		-1 * 
                    dbo.fnMinimum(
                    	(CASE WHEN wAgentLevel > 8 THEN 1 ELSE 0 END * dbo.fnMaximum(wM9+wF9-wAC9, 0)) 
                    	+ (CASE WHEN wAgentLevel > 7 THEN 1 ELSE 0 END * dbo.fnMaximum(wM8+wF8-wAC8, 0)) 
                        + (CASE WHEN wAgentLevel > 6 THEN 1 ELSE 0 END * dbo.fnMaximum(wM7+wF7-wAC7, 0))
                        + (CASE WHEN wAgentLevel > 5 THEN 1 ELSE 0 END * dbo.fnMaximum(wM6+wF6-wAC6, 0))
                    - @wIOUMU, 0) ELSE 0 END END,
	        wC4 = CASE WHEN wSG4 = 'Y' THEN @wIOUMU ELSE CASE WHEN wLvl4 IS NOT NULL THEN 
            		-1 * 
                    dbo.fnMinimum(
                    	  (CASE WHEN wAgentLevel > 8 THEN 1 ELSE 0 END * dbo.fnMaximum(wM9+wF9-wAC9, 0)) 
                    	+ (CASE WHEN wAgentLevel > 7 THEN 1 ELSE 0 END * dbo.fnMaximum(wM8+wF8-wAC8, 0)) 
                        + (CASE WHEN wAgentLevel > 6 THEN 1 ELSE 0 END * dbo.fnMaximum(wM7+wF7-wAC7, 0))
                        + (CASE WHEN wAgentLevel > 5 THEN 1 ELSE 0 END * dbo.fnMaximum(wM6+wF6-wAC6, 0))
                        + (CASE WHEN wAgentLevel > 4 THEN 1 ELSE 0 END * dbo.fnMaximum(wM5+wF5-wAC5, 0))
                    - @wIOUMU, 0) ELSE 0 END END, 
	    	wC3 = CASE WHEN wLvl3 IS NOT NULL THEN -1 * 
            		dbo.fnMinimum(
                    	(CASE WHEN wAgentLevel > 8 THEN 1 ELSE 0 END * dbo.fnMaximum(wM9+wF9-wAC9, 0)) 
                    	+ (CASE WHEN wAgentLevel > 7 THEN 1 ELSE 0 END * dbo.fnMaximum(wM8+wF8-wAC8, 0)) 
                        + (CASE WHEN wAgentLevel > 6 THEN 1 ELSE 0 END * dbo.fnMaximum(wM7+wF7-wAC7, 0))
                        + (CASE WHEN wAgentLevel > 5 THEN 1 ELSE 0 END * dbo.fnMaximum(wM6+wF6-wAC6, 0))
                        + (CASE WHEN wAgentLevel > 4 THEN 1 ELSE 0 END * dbo.fnMaximum(wM5+wF5-wAC5, 0))
                    	+ (CASE WHEN wAgentLevel > 3 THEN 1 ELSE 0 END * dbo.fnMaximum(wM4+wF4-wAC4, 0))
                    - @wIOUMU, 0) ELSE 0 END,
	        wC2 = @wIOUMU, --CASE WHEN wLvl2 IS NOT NULL THEN -1 * dbo.fnMinimum((wM9-wC9) + (wM8-wC8) + (wM7-wC7) + (wM6-wC6) + (wM5-wC5) + (wM4-wC4) + (wM3-wC3) - @wIOUMU, 0) ELSE 0 END,
	        wC1 = @wIOUMU, --CASE WHEN wLvl1 IS NOT NULL THEN -1 * dbo.fnMinimum((wM9-wC9) + (wM8-wC8) + (wM7-wC7) + (wM6-wC6) + (wM5-wC5) + (wM4-wC4) + (wM3-wC3) + (wM2-wC2) - @wIOUMU, 0) ELSE 0 END
            wDoneCal = 1
	    WHERE 
	    	wAgentCodeIn = @wAgentCodeIn

        UPDATE
        	upd
        SET
        	wAC1 += CASE WHEN upd.wLvl1 IS NOT NULL AND upd.wLvl1 = fm.wLvl1 THEN fm.wC1 ELSE 0 END,
			wAC2 += CASE WHEN upd.wLvl2 IS NOT NULL AND upd.wLvl2 = fm.wLvl2 THEN fm.wC2 ELSE 0 END,
            wAC3 += CASE WHEN upd.wLvl3 IS NOT NULL AND upd.wLvl3 = fm.wLvl3 THEN fm.wC3 ELSE 0 END,
            wAC4 += CASE WHEN upd.wLvl4 IS NOT NULL AND upd.wLvl4 = fm.wLvl4 THEN fm.wC4 ELSE 0 END,
            wAC5 += CASE WHEN upd.wLvl5 IS NOT NULL AND upd.wLvl5 = fm.wLvl5 THEN fm.wC5 ELSE 0 END,
            wAC6 += CASE WHEN upd.wLvl6 IS NOT NULL AND upd.wLvl6 = fm.wLvl6 THEN fm.wC6 ELSE 0 END,
            wAC7 += CASE WHEN upd.wLvl7 IS NOT NULL AND upd.wLvl7 = fm.wLvl7 THEN fm.wC7 ELSE 0 END,
            wAC8 += CASE WHEN upd.wLvl8 IS NOT NULL AND upd.wLvl8 = fm.wLvl8 THEN fm.wC8 ELSE 0 END,
            wAC9 += CASE WHEN upd.wLvl9 IS NOT NULL AND upd.wLvl9 = fm.wLvl9 THEN fm.wC9 ELSE 0 END
        FROM
        	#sCal upd
        FULL JOIN
        	(SELECT * FROM #sCal WHERE wAgentCodeIn = @wAgentCodeIn) AS fm ON 1=1
        WHERE
        	upd.wDoneCal = 0

		FETCH NEXT FROM curACU INTO @wAgentCode_Display, @wAgentLevel, @wShareGrp, @wAgentCodeIn, @wCapMthAmt, @wCapitalAmt, @wMthInterestAmt, @wFreezeAmt, @wIOUMU, @wIOUM, @wIOUU
	END

	CLOSE curACU
	DEALLOCATE curACU
	
	--SELECT * FROM #sCal ORDER BY wAgentLevel DESC; RETURN;
	
	SELECT
	    @pRealTimeTotalIOUAmt = SUM(CASE WHEN wAgentCOdeIn = @pAgentCodeIn THEN 
        								CASE @sAgentLevel 
        									WHEN 1 THEN wC1 WHEN 2 THEN wC2 WHEN 3 THEN wC3
	                                		WHEN 4 THEN wC4 WHEN 5 THEN wC5 WHEN 6 THEN wC6
    	                            		WHEN 7 THEN wC7 WHEN 8 THEN wC8 WHEN 9 THEN wC9
        								END
        							ELSE 0 END),
		@pRealTimeTotalIOULineAmt = SUM(CASE @sAgentLevel 
        								WHEN 1 THEN wC1 WHEN 2 THEN wC2 WHEN 3 THEN wC3
                                		WHEN 4 THEN wC4 WHEN 5 THEN wC5 WHEN 6 THEN wC6
	                                	WHEN 7 THEN wC7 WHEN 8 THEN wC8 WHEN 9 THEN wC9
    	    						END)
	FROM
    	#sCal
        
    SELECT @pRealTimeTotalIOULineAmt
    SET @pRealTimeTotalIOUAmt = ISNULL(@pRealTimeTotalIOUAmt, 0)
    SET @pRealTimeTotalIOULineAmt = ISNULL(@pRealTimeTotalIOULineAmt, 0)
	--SELECT a.wAgentCode_Old, a.wAgentCode, r.* FROM #sCal r inner join magent a on r.wagentcodein=a.wAgentcodein order by wAgentLevel DESC, wAgentCodeIn
	DROP TABLE #sCal
END




GO
