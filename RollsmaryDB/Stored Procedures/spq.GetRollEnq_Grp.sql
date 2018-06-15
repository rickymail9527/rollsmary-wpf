SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollEnq_Grp]
    (
	/*轉碼查詢*/
    --  exec spq.GetRollEnq_Grp '1000010180', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '08/31/2012', '09/29/2012', '201209', 0, 3, '','','N'
	-- 	exec spq.GetRollEnq_Grp '', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', null, null, '201510', 0, 0, '','','','','','','','',''
	-- 	exec spq.GetRollEnq_Grp '', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '01/25/2013', '01/30/2013', '201301', 0, 1, ''
      @pAgentCodeIn AS VARCHAR(14) = '' ,
      @pCompNo AS VARCHAR(200) = NULL ,
	  @pCageCodeIn AS VARCHAR(200) = NULL ,
      @pFromDate AS DATETIME = NULL ,
      @pToDate AS DATETIME = NULL ,
      @pYearMth AS VARCHAR(6) ,
      @pRollingAmt AS NUMERIC(22, 4) ,
      @pShowLevel AS VARCHAR(2) ,	-- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
      @pLineGrp AS NVARCHAR(10) ,
      @pRtnCur AS VARCHAR(3) = 'HKD' ,
      @pLocationGrp AS VARCHAR(15) = 'mac01' ,
      @pChipCode AS VARCHAR(10) = '' ,
      @pCurrCode AS VARCHAR(3) = '' ,
      @pPlayType AS VARCHAR(10) = '' ,
      @pCustType AS VARCHAR(1) = '' ,
      @pChipType AS VARCHAR(1) = '',
	  @pAgentCodeIn_CompRelate AS VARCHAR(14),
	  @pIncludeRollingInstant AS	VARCHAR(1) = 'N'
    )
AS
    BEGIN
        SET NOCOUNT ON;

		DECLARE @sUseArch VARCHAR(1)
		SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)

	--dbml
    --    DECLARE @sRollList TABLE
    --        (
    --          wRowID INT IDENTITY(1, 1)
    --                     NOT NULL ,
    --          wAgentCodeIn VARCHAR(14) ,
    --          wAgentCode NVARCHAR(20) ,
    --          wAgentCName NVARCHAR(30) ,
    --          wDnAgentCodeIn VARCHAR(14) ,
    --          wDnAgentCode NVARCHAR(20) ,
    --          wDnAgentCName NVARCHAR(30) ,
    --          wLineGrp NVARCHAR(10) ,
    --          wYearMth VARCHAR(6) ,
    --          wDate DATETIME ,
    --          wChipCode VARCHAR(10) ,
    --          wCurCode VARCHAR(3) ,
			 -- wSettleCurrCode VARCHAR(3),
    --          wPlayType VARCHAR(10) ,
    --          wCustType VARCHAR(1) ,
    --          wTotRollAmt NUMERIC(22, 4) DEFAULT 0 ,
    --          wCashRollS NUMERIC(22, 4) DEFAULT 0 ,
    --          wCashRollC NUMERIC(22, 4) DEFAULT 0 ,
    --          wIOURoll NUMERIC(22, 4) DEFAULT 0 ,
    --          wCIOURoll NUMERIC(22, 4) DEFAULT 0 ,
    --          wMIOURoll NUMERIC(22, 4) DEFAULT 0 ,
    --          wRecType VARCHAR(2),
			 -- wAgentCode_Display nvarchar(30)
    --        );
    --    SELECT  wAgentCodeIn ,
    --            wAgentCode ,
    --            wAgentCName ,
    --            wDnAgentCodeIn ,
    --            wDnAgentCode ,
    --            wDnAgentCName ,
    --            wLineGrp ,
    --            wYearMth ,
    --            wDate ,
    --            wChipCode ,
    --            wCurCode ,
				--wSettleCurrCode,
    --            wPlayType ,
    --            wCustType ,
    --            wTotRollAmt ,
    --            wCashRollS ,
    --            wCashRollC ,
    --            wIOURoll ,
    --            wCIOURoll ,
    --            wMIOURoll ,
    --            wRecType,
				--wAgentCode_Display
    --    FROM    @sRollList r;
    --    RETURN;

        CREATE TABLE #sCompList ( wCompNo INT );
        CREATE CLUSTERED INDEX idx_tmp_sCompList ON #sCompList (wCompNo); 
		CREATE TABLE #sCageList ( wCageCodeIn varchar(20) );
        CREATE CLUSTERED INDEX idx_tmp_sCageList ON #sCageList (wCageCodeIn); 

        CREATE TABLE #sRollList
        (
            wRowID INT IDENTITY(1, 1) NOT NULL ,
            wAgentCodeIn VARCHAR(14) ,
            wAgentCode NVARCHAR(20) ,
            wAgentCName NVARCHAR(30) ,
            wDnAgentCodeIn VARCHAR(14) ,
            wDnAgentCode NVARCHAR(20) ,
            wDnAgentCName NVARCHAR(30) ,
            wLineGrp NVARCHAR(10) ,
            wYearMth VARCHAR(6) ,
            wDate DATETIME ,
            wChipCode VARCHAR(10) ,
            wCurCode VARCHAR(3) ,
			wSettleCurrCode VARCHAR(3),
            wPlayType VARCHAR(10) ,
            wCustType VARCHAR(1) ,
            wTotRollAmt NUMERIC(22, 4) DEFAULT 0 ,
            wCashRollS NUMERIC(22, 4) DEFAULT 0 ,
            wCashRollC NUMERIC(22, 4) DEFAULT 0 ,
            wIOURoll NUMERIC(22, 4) DEFAULT 0 ,
            wCIOURoll NUMERIC(22, 4) DEFAULT 0 ,
            wMIOURoll NUMERIC(22, 4) DEFAULT 0 ,
            wRecType VARCHAR(2)
        );
        CREATE CLUSTERED INDEX idx_tmp_sRollList ON #sRollList (wAgentCodeIn,wYearMth,wDate,wCurCode); 

        CREATE TABLE #sTmpLevelList
        (
			wCompNo INT,
            wAgentCodeIn VARCHAR(14) ,
            wLvlAgentCodeIn VARCHAR(14) ,
            wLevel INT
        ); 
        CREATE CLUSTERED INDEX idx_tmp_sTmpLevelList ON #sTmpLevelList (wAgentCodeIn,wLvlAgentCodeIn); 
    ---------------------------------------------------------------------
        DECLARE @sYear VARCHAR(4), @sMonth VARCHAR(2);
        DECLARE @sYearMth VARCHAR(6),
				@sDefaultMainCompNo INT,	
				@sDefaultMainCageCodeIn VARCHAR(14);	
        DECLARE @sLocationGrp VARCHAR(15)
        SET @sYear = LEFT(@pYearMth, 4);
        SET @sMonth = SUBSTRING(@pYearMth, 5, 2);
        SET @sLocationGrp = ( SELECT TOP 1 wLocationGrp FROM mCompany WHERE wCompNo IN ( SELECT wCompNo FROM #sCompList ));
        SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp);

		SELECT @sDefaultMainCageCodeIn = wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo AND mc.wCageCode = '001'
	--------------------------------------------------------------------------------------------------------------------------------
        IF ( @pYearMth <> '' )
            BEGIN
                SET @sYearMth = @pYearMth;
            END;
        ELSE
            BEGIN
                SELECT 
					@sYearMth = wYear + wMonth
                FROM mSettlePeriod
                WHERE   
					wCompNo = @sDefaultMainCompNo
					AND wCageCodeIn = @sDefaultMainCageCodeIn
                    AND @pToDate BETWEEN wStartDate AND wEndDate;
            END;
        IF ( @pFromDate IS NULL )
            BEGIN
                SET @pFromDate = CONVERT(DATE, '01/01/1900');
            END;
        IF ( @pToDate IS NULL )
            BEGIN
                SET @pToDate = CONVERT(DATE, '01/01/2099');
            END; 
	---
        INSERT INTO #sCompList
        SELECT DISTINCT item
        FROM dbo.fnSplit(@pCompNo, ',');
        DELETE FROM #sCompList
        WHERE wCompNo IS NULL;

		INSERT INTO #sCageList
        SELECT DISTINCT item
        FROM dbo.fnSplit(@pCageCodeIn, ',');
        DELETE FROM #sCageList
        WHERE wCageCodeIn IS NULL;
    	
	---SHR MODE
	IF (ISNULL(@pAgentCodeIn_CompRelate, '') = '') BEGIN
        INSERT INTO #sTmpLevelList
		SELECT 
			0, wAgentCodeIn, wLvlAgentCodeIn, wLevel AS wLevel
		FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,	@pShowLevel, 'Y');
	END
	ELSE
	BEGIN 
		INSERT INTO #sTmpLevelList ( wCompNo, wAgentCodeIn, wLvlAgentCodeIn, wLevel )
		SELECT ma.wCompNo, mae.wAgentCodeIn, mae.wAgentCodeIn_CompRelate, 0 
		FROM dbo.mAgent ma
		INNER JOIN dbo.mAgentExt mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		WHERE
			ma.wAgentCodeIn = @pAgentCodeIn_CompRelate
			OR 
			(mae.wIsCompRelate = 'Y'
			AND mae.wAgentCodeIn_CompRelate = @pAgentCodeIn_CompRelate)
	END
	-- --------------------------------------------------------------------------------
	-- Create Detail Record
        IF @pYearMth <> '' BEGIN
			;WITH cteAllRollTran AS
			(
				  Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wChipCode, wCurrCode, wPlayType, wCustType, wTranNo, wShowType, wSettleCurrCode
				  from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
				  UNION ALL
				  Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wChipCode, wCurrCode, wPlayType, wCustType, wTranNo, wShowType, wSettleCurrCode
				  from dbo.eRollTran WITH (nolock)
			),
			cteAllRollTranDtl AS
			(
				  Select  RowID, wCompNo, wCageCodeIn, wDate, wYear, wMonth, wFxRate, wFxRateChip, wTranNo, wAgentCodeIn, wSettleInstantTranNo
				  from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
				  UNION ALL
				  Select  RowID, wCompNo, wCageCodeIn, wDate, wYear, wMonth, wFxRate, wFxRateChip, wTranNo, wAgentCodeIn, wSettleInstantTranNo
				  from dbo.eRollTranDtl WITH (nolock)
			),
			cteAllRollTranDtlRatio AS (
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr WITH ( NOLOCK ) 
				UNION ALL
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WITH ( NOLOCK ) WHERE @sUseArch = 'Y'
		     ),
			cteRoll AS ( 
				SELECT   
					m1.wAgentCodeIn ,
					m1.wAgentCode ,
					m1.wCName ,
					m.wAgentCodeIn AS wDnAgentCodeIn ,
					m.wAgentCode AS wDnAgentCode ,
					m.wCName AS wDnCName ,
					m1.wLineGrp ,
					@pYearMth AS wYearMth ,
					NULL AS wDate ,
					( CASE WHEN @pChipCode = '' THEN '' ELSE t.wChipCode END ) AS wChipCode ,
					( CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE t.wCurrCode END ) AS wCurrCode ,
					t.wSettleCurrCode,
					( CASE WHEN @pPlayType = '' THEN '' ELSE ISNULL(t.wPlayType, '') END ) AS wPlayType ,
					( CASE WHEN @pCustType = '' THEN '' ELSE ISNULL(t.wCustType, 'N') END ) AS wCustType ,
					SUM(( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END )) AS wTotRollAmt ,
					SUM(( CASE WHEN rr.wRollTypeCode IN ('S') THEN ( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END ) ELSE 0 END )) AS wCashRollS ,
					SUM(( CASE WHEN rr.wRollTypeCode IN ('C') THEN ( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END ) ELSE 0 END )) AS wCashRollC ,
					SUM(( CASE WHEN rr.wRollTypeCode IN ('I') THEN ( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END ) ELSE 0 END )) AS wIOURoll ,
					SUM(( CASE WHEN rr.wRollTypeCode IN ('CI') THEN ( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END ) ELSE 0 END )) AS wCIOURoll ,
					SUM(( CASE WHEN rr.wRollTypeCode IN ('MI' ) THEN ( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END ) ELSE 0 END )) AS wMIOURoll
			FROM #sCompList c
			INNER JOIN cteAllRollTranDtl rd WITH ( NOLOCK ) 
				ON rd.wCompNo = c.wCompNo
				AND rd.wYear = @sYear
				AND rd.wMonth = @sMonth
			INNER JOIN #sCageList cg
				ON rd.wCageCodeIn = cg.wCageCodeIn
			INNER JOIN cteAllRollTran t WITH ( NOLOCK ) 
				ON t.wTranNo = rd.wTranNo
			INNER JOIN #sTmpLevelList v 
				ON v.wAgentCodeIn = t.wAgentCodeIn
			INNER JOIN cteAllRollTranDtlRatio rr
				ON rr.wReferRID = rd.RowID
			LEFT JOIN mAgent m WITH ( NOLOCK ) 
				ON m.wAgentCodeIn = v.wAgentCodeIn
			LEFT JOIN mAgent m1 WITH ( NOLOCK ) 
				ON m1.wAgentCodeIn = v.wLvlAgentCodeIn
			INNER JOIN mCompany mc 
				ON rd.wCompNo = mc.wCompNo		
			Left Join dbo.mAgentExt ae WITH (NOLOCK) on ae.wAgentCodeIn = m1.wAgentCodeIn
				               
			--inner join #sCurrList cl on cl.wCurr = rd.wCurrCode 
			--	AND cl.wToCurr = @pRtnCur
			--	AND cl.wYearMth = rd.wYear + rd.wMonth	
			WHERE    rr.wRollRatio != 0
					AND ( rd.wDate >= @pFromDate )
					AND ( rd.wDate <= @pToDate )
					AND ( @pLineGrp = ''
							OR m.wLineGrp = @pLineGrp
							OR m.wViewGrp = @pLineGrp
						)
					AND ( @pChipCode = ''
							OR ISNULL(t.wChipCode, '') = @pChipCode
						)
					AND ( @pCurrCode = ''
							OR ISNULL(t.wCurrCode, '') = @pCurrCode
						)
					AND ( @pPlayType = ''
							OR CASE WHEN ISNULL(t.wPlayType, '') = '' THEN 'LIVE' ELSE ISNULL(t.wPlayType, '') END = @pPlayType
						)
					AND ( @pCustType = ''
							OR ISNULL(t.wCustType, 'N') = @pCustType
						)
					AND ( @pChipType = ''
							OR ( @pChipType = 'A' AND ISNULL(t.wShowType, '') IN ('', 'BX', 'E' ))
							OR ( @pChipType = 'B' AND ISNULL(t.wShowType, '') IN ('B','BG', 'BE' ))
						)
					AND (@pIncludeRollingInstant = 'N' 
								Or (@pIncludeRollingInstant = 'Y' 
									And ((ISNULL(rd.wSettleInstantTranNo, '') = '' And ISNULL(ae.wAgentCodeIn_CompRelate, '') <> '') OR
									ISNULL(ae.wAgentCodeIn_CompRelate, '') = '')
									))
					AND (@pAgentCodeIn_CompRelate = '' 
						OR v.wCompNo = t.wCompNo)
			GROUP BY mc.wLocationGrp ,
					m1.wAgentCodeIn ,
					m1.wAgentCode ,
					m1.wCName ,
					m.wAgentCodeIn ,
					m.wAgentCode ,
					m.wCName ,
					m1.wLineGrp ,
					t.wChipCode ,
					t.wCurrCode ,
					t.wPlayType ,
					t.wCustType ,
					t.wSettleCurrCode
			)
			INSERT INTO #sRollList
			SELECT  
				wAgentCodeIn ,
				wAgentCode ,
				wCName ,
				wDnAgentCodeIn ,
				wDnAgentCode ,
				wDnCName ,
				wLineGrp ,
				wYearMth ,
				NULL ,
				wChipCode ,
				wCurrCode ,
				wSettleCurrCode,
				wPlayType ,
				wCustType ,
				SUM(wTotRollAmt) AS wTotRollAmt ,
				SUM(wCashRollS) AS wCashRollS ,
				SUM(wCashRollC) AS wCashRollC ,
				SUM(wIOURoll) AS wIOURoll ,
				SUM(wCIOURoll) AS wCIOURoll ,
				SUM(wMIOURoll) AS wMIOURoll ,
				'D'
			FROM cteRoll t
			GROUP BY 
				wAgentCodeIn ,
				wAgentCode ,
				wCName ,
				wDnAgentCodeIn ,
				wDnAgentCode ,
				wDnCName ,
				wLineGrp ,
				wYearMth ,
				wChipCode ,
				wCurrCode ,
				wSettleCurrCode,
				wPlayType ,
				wCustType;
        END;
		ELSE
		BEGIN
			;WITH cteAllRollTran AS
			(
				  Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wChipCode, wCurrCode, wPlayType, wCustType, wTranNo, wShowType, wSettleCurrCode
				  from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
				  UNION ALL
				  Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wChipCode, wCurrCode, wPlayType, wCustType, wTranNo, wShowType, wSettleCurrCode
				  from dbo.eRollTran WITH (nolock)
			),
			cteAllRollTranDtlRatio AS (
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr WITH ( NOLOCK ) 
				UNION ALL
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WITH ( NOLOCK ) WHERE @sUseArch = 'Y'
		     ),
			cteAllRollTranDtl AS
			(
				  Select  RowID, wCompNo, wCageCodeIn, wDate, wYear, wMonth, wFxRate, wFxRateChip, wTranNo, wAgentCodeIn, wSettleInstantTranNo
				  from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
				  UNION ALL
				  Select  RowID, wCompNo, wCageCodeIn, wDate, wYear, wMonth, wFxRate, wFxRateChip, wTranNo, wAgentCodeIn, wSettleInstantTranNo
				  from dbo.eRollTranDtl WITH (nolock)
			),
			cteRoll AS ( 
			SELECT   
				m1.wAgentCodeIn ,
				m1.wAgentCode ,
				m1.wCName ,
				m.wAgentCodeIn AS wDnAgentCodeIn ,
				m.wAgentCode AS wDnAgentCode ,
				m.wCName AS wDNCName ,
				m1.wLineGrp ,
				@pYearMth AS wYearMth ,
				NULL AS wDate,
				( CASE WHEN @pChipCode = '' THEN '' ELSE t.wChipCode END ) AS wChipCode ,
				( CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE t.wCurrCode END ) AS wCurrCode ,
				t.wSettleCurrCode,
				( CASE WHEN @pPlayType = '' THEN '' ELSE ISNULL(t.wPlayType, '') END ) AS wPlayType ,
				( CASE WHEN @pCustType = '' THEN '' ELSE ISNULL(t.wCustType, 'N') END ) AS wCustType ,
				SUM(( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END )) AS wTotRollAmt ,
				SUM(( CASE WHEN rr.wRollTypeCode IN ('S') THEN ( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END ) ELSE 0 END )) AS wCashRollS ,
				SUM(( CASE WHEN rr.wRollTypeCode IN ('C') THEN ( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END ) ELSE 0 END )) AS wCashRollC ,
				SUM(( CASE WHEN rr.wRollTypeCode IN ('I') THEN ( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END ) ELSE 0 END )) AS wIOURoll ,
				SUM(( CASE WHEN rr.wRollTypeCode IN ('CI') THEN ( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END ) ELSE 0 END )) AS wCIOURoll ,
				SUM(( CASE WHEN rr.wRollTypeCode IN ('MI') THEN ( CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE rr.wRollRatio END ) ELSE 0 END )) AS wMIOURoll
			FROM #sCompList c --inner join TmpRollTranDtl rd on rd.wCompNo=c.wCompNo
			INNER JOIN cteAllRollTranDtl rd WITH ( NOLOCK ) 
				ON rd.wCompNo = c.wCompNo
			INNER JOIN #sCageList cg
				ON rd.wCageCodeIn = cg.wCageCodeIn
			INNER JOIN cteAllRollTran t WITH ( NOLOCK ) 
				ON t.wTranNo = rd.wTranNo
			INNER JOIN #sTmpLevelList v 
				ON v.wAgentCodeIn = t.wAgentCodeIn
			INNER JOIN cteAllRollTranDtlRatio rr
				ON rr.wReferRID = rd.RowID
			LEFT JOIN mAgent m WITH ( NOLOCK ) 
				ON m.wAgentCodeIn = t.wAgentCodeIn
			LEFT JOIN mAgent m1 WITH ( NOLOCK ) 
				ON m1.wAgentCodeIn = v.wLvlAgentCodeIn
			INNER JOIN mCompany mc 
				ON rd.wCompNo = mc.wCompNo
			Left Join dbo.mAgentExt ae WITH (NOLOCK) on ae.wAgentCodeIn = rd.wAgentCodeIn
			
			--inner join #sCurrList cl on cl.wCurr = rd.wCurrCode 
			--	AND cl.wToCurr = @pRtnCur
			--	AND cl.wYearMth = rd.wYear + rd.wMonth		
			WHERE    
				rr.wRollRatio != 0
				AND ( rd.wDate >= @pFromDate )
				AND ( rd.wDate <= @pToDate )
				AND ( @pLineGrp = ''
						OR m.wLineGrp = @pLineGrp
						OR m.wViewGrp = @pLineGrp
					)
				AND ( @pChipCode = ''
						OR ISNULL(t.wChipCode, '') = @pChipCode
					)
				AND ( @pCurrCode = ''
						OR ISNULL(t.wCurrCode, '') = @pCurrCode
					)
				AND ( @pPlayType = ''
						OR CASE WHEN ISNULL(t.wPlayType, '') = '' THEN 'LIVE' ELSE ISNULL(t.wPlayType, '') END = @pPlayType
					)
				AND ( @pCustType = ''
						OR ISNULL(t.wCustType, 'N') = @pCustType
					)
				AND ( @pChipType = ''
						OR ( @pChipType = 'A' AND ISNULL(t.wShowType, '') IN ('', 'BX', 'E'))
						OR ( @pChipType = 'B' AND ISNULL(t.wShowType, '') IN ('B','BG', 'BE'))
					)
				AND (@pIncludeRollingInstant = 'N' 
							Or (@pIncludeRollingInstant = 'Y' 
								And ((ISNULL(rd.wSettleInstantTranNo, '') = '' And ISNULL(ae.wAgentCodeIn_CompRelate, '') <> '') OR
								ISNULL(ae.wAgentCodeIn_CompRelate, '') = '')
								))
				AND (@pAgentCodeIn_CompRelate = '' 
						OR v.wCompNo = t.wCompNo)
			GROUP BY 
				mc.wLocationGrp ,
				m1.wAgentCodeIn ,
				m1.wAgentCode ,
				m1.wCName ,
				m.wAgentCodeIn ,
				m.wAgentCode ,
				m.wCName ,
				m1.wLineGrp ,
				t.wChipCode ,
				t.wCurrCode ,
				t.wSettleCurrCode,
				t.wPlayType ,
				t.wCustType
			)
			INSERT INTO #sRollList
			SELECT  
				wAgentCodeIn ,
				wAgentCode ,
				wCName ,
				wDnAgentCodeIn ,
				wDnAgentCode ,
				wDNCName ,
				wLineGrp ,
				wYearMth ,
				NULL ,
				wChipCode ,
				wCurrCode ,
				wSettleCurrCode,
				wPlayType ,
				wCustType ,
				SUM(wTotRollAmt) AS wTotRollAmt ,
				SUM(wCashRollS) AS wCashRollS ,
				SUM(wCashRollC) AS wCashRollC ,
				SUM(wIOURoll) AS wIOURoll ,
				SUM(wCIOURoll) AS wCIOURoll ,
				SUM(wMIOURoll) AS wMIOURoll ,
				'D'
			FROM cteRoll t
			GROUP BY 
				wAgentCodeIn ,
				wAgentCode ,
				wCName ,
				wDnAgentCodeIn ,
				wDnAgentCode ,
				wDNCName ,
				wLineGrp ,
				wYearMth ,
				wChipCode ,
				wCurrCode ,
				wSettleCurrCode,
				wPlayType ,
				wCustType;
		END;

	-- Create Header Record
    INSERT INTO #sRollList
    SELECT  
		wAgentCodeIn ,
        wAgentCode ,
        wAgentCName ,
        '' ,
        '' ,
        '' ,
        wLineGrp ,
        '' ,
        NULL ,
        wChipCode ,
        wCurCode ,
		wSettleCurrCode,
        wPlayType ,
        wCustType ,
        SUM(wTotRollAmt) ,
        SUM(wCashRollS) ,
        SUM(wCashRollC) ,
        SUM(wIOURoll) ,
        SUM(wCIOURoll) ,
        SUM(wMIOURoll) ,
        'H'
    FROM #sRollList
    GROUP BY 
		wAgentCodeIn ,
        wAgentCode ,
        wAgentCName ,
        wLineGrp ,
        wChipCode ,
        wCurCode ,
		wSettleCurrCode,
        wPlayType ,
        wCustType;

	---------------------------------------------------------------------
    SELECT  r.*, m.wAgentCode_Display
    FROM    #sRollList r
            LEFT JOIN mAgent m WITH ( NOLOCK ) ON m.wAgentCodeIn = r.wAgentCodeIn
            LEFT JOIN mAgent m1 WITH ( NOLOCK ) ON m1.wAgentCodeIn = r.wDnAgentCodeIn
    WHERE   wRecType = 'D'
            OR ( wRecType = 'H' AND ( @pRollingAmt = 0 OR wTotRollAmt >= @pRollingAmt))
    ORDER BY m.wSort1 ,
            m.wSort2 ,
            m.wSort3 ,
            ( CASE WHEN wRecType = 'H' THEN 0 ELSE 1 END ) ,
            m1.wSort1 ,
            m1.wSort2 ,
            m1.wSort3;
	
	
    IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
        DROP TABLE #sCurrListTemp;
    IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
        DROP TABLE #sCurrList;
    IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
        DROP TABLE #sCompList;
	IF OBJECT_ID('tempdb..#sCageList') IS NOT NULL
        DROP TABLE #sCageList		
    IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
        DROP TABLE #sRollList;
    IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
        DROP TABLE #sTmpLevelList;
    END;



GO
