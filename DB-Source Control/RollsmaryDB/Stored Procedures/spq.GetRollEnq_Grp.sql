SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollEnq_Grp]
    (
	/*轉碼查詢*/
			--EXEC spq.GetRollEnq_Grp 
			--@pAgentCodeIn = '',                 -- varchar(14)
			--@pCompNo = '10,10,62,40,50,18,61,70,90,16,86,21,29,23,25,28,80,85,27,95,60,22,26,24,19,15',                      -- varchar(500)
			--@pCageCodeIn ='1000000001,1000000002,6200000001,4000000001,5000000001,1800000001,6100000001,7000000001,9000000001,1600000001,8600000001,2100000001,2900000001,2300000001,2500000001,2800000001,8000000001,8500000001,2700000001,9500000001,6000000001,2200000001,2600000001,2400000001,1900000001,1500000001',                 -- nvarchar(1000)
			--@pFromDate = NULL, -- datetime
			--@pToDate = NULL,   -- datetime
			--@pYearMth = '202008',                     -- varchar(6)
			--@pRollingAmt = 0,                -- numeric(22, 4)
			--@pShowLevel = '3',                   -- varchar(2)
			--@pLineGrp = N'',                    -- nvarchar(10)
			--@pRtnCur = '',                      -- varchar(3)
			--@pLocationGrp = '',                 -- varchar(15)
			--@pChipCode = '',                    -- varchar(10)
			--@pCurrCode = 'HKD',                    -- varchar(3)
			--@pPlayType = '',                    -- varchar(10)
			--@pCustType = '',                    -- varchar(1)
			--@pChipType = '',                    -- varchar(1)
			--@pAgentCodeIn_CompRelate = '',      -- varchar(14)
			--@pIncludeRollingInstant = 'N',       -- varchar(1)
			--@pIncludeLineGrpType = 'N',          -- varchar(1)
			--@pSettleCurrCode = '',              -- varchar(3)
			--@pExcludePropsChipAcct = 'N',        -- varchar(1)
			--@pIncludeDownAgent = 'N',            -- varchar(1)
			--@pIncludeProgramRolling = 'Y' , 						       -- varchar(1)
			--@pIncludeIsCheckOutSettle = 'Y' ,
			--@pWithHiddenPlay = 'Y',
			--@pIsNormalEnq = 'Y'
	/*
	    2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食,  
			1.A數 BE 包偷食, 判斷:開數 Agent wRatio =0, 有B數單
			2.B數 BE不包偷食, 判斷: 除了包偷食的
		2019-04-10 @pExcludePropsChipAcct 轉碼查詢 加上一個CHECKBOX 叫 "不包括柴戶口轉碼" Y : 不包括柴戶口,  N:包括柴戶口
	*/
      @pAgentCodeIn AS VARCHAR(14) = '' ,
      @pCompNo AS VARCHAR(500) = NULL ,
	  @pCageCodeIn AS VARCHAR(1000) = NULL ,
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
	  @pAgentCodeIn_CompRelate AS VARCHAR(14)='',
	  @pIncludeRollingInstant AS	VARCHAR(1) = 'N',
	  @pIncludeLineGrpType AS VARCHAR(1) = 'N',
	  @pSettleCurrCode AS VARCHAR(3) = '', --OP#25229，報表加入"結算貨幣"
	  @pExcludePropsChipAcct VARCHAR(1) = 'N', -- 2019-04-10 轉碼查詢 加上一個CHECKBOX 叫 "不包括柴戶口轉碼" Y : 不包括柴戶口,  N:包括柴戶口
	  @pIncludeDownAgent AS VARCHAR(1) = 'N',
	  @pIncludeProgramRolling AS VARCHAR(1) = 'N', --OP#36774,介面&報表加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
	  @pIncludeIsCheckOutSettle AS VARCHAR(1) = 'N', --OP#44579, 轉碼查詢加入現金客即出Filter  Y:包括現金客  N:不包括現金客  O:只顯示現金客
	  @pWithHiddenPlay  AS VARCHAR(1)='N' , --OP#44927, [Mary] 系統加入保密玩
	  @pIsNormalEnq AS VARCHAR(1)='N'--the name of option handling 保密玩, 現金客即出 and Program數 case

    )
AS
    BEGIN
        SET NOCOUNT ON;

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);



		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFromDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)


	--dbml
    --    DECLARE @sRollList TABLE
    --        (
    --          wRowID INT IDENTITY(1, 1)
    --                     NOT NULL ,
    --          wAgentCodeIn VARCHAR(14) ,
    --          wAgentCode NVARCHAR(20) ,
    --          wAgentCName NVARCHAR(50) ,
    --          wDnAgentCodeIn VARCHAR(14) ,
    --          wDnAgentCode NVARCHAR(20) ,
    --          wDnAgentCName NVARCHAR(50) ,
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
    --           wCashRollC ,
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
            wAgentCName NVARCHAR(50) ,
            wDnAgentCodeIn VARCHAR(14) ,
            wDnAgentCode NVARCHAR(20) ,
            wDnAgentCName NVARCHAR(50) ,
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
    -- handle for enquiry of 保密玩, 現金客即出 and Program數  (simplify checkbox)
		-- Y = Yes /no
		-- N = only no
		-- O = only yes
		IF @pIsNormalEnq = 'N'  
			BEGIN
				IF @pIncludeProgramRolling ='Y'
				SET @pIncludeProgramRolling ='O' 
		 
				IF @pIncludeIsCheckOutSettle ='Y'
				SET @pIncludeIsCheckOutSettle = 'O' 

				IF @pWithHiddenPlay ='Y'
				SET @pWithHiddenPlay = 'O'
			END

		IF @pIsNormalEnq = 'N' AND @pIncludeProgramRolling ='N' AND @pIncludeIsCheckOutSettle ='N' AND @pIncludeIsCheckOutSettle ='N'
			-- result display
			BEGIN
				GOTO Result
			END
		   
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
   
   		--------------------------------------------------------------
		--2019-04-10 "不包括柴戶口轉碼"  @pExcludePropsChipAcct Y : 不包括柴戶口,  N:包括柴戶口
		DECLARE @sPropsChipAcct VARCHAR(14), -- 柴戶口 
				@sPropsChipAcctSCMv3  VARCHAR(14);--柴戶口SCMv3 

		SELECT @sPropsChipAcct = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'PROPS_CHIP_ACCT'
		SELECT @sPropsChipAcctSCMv3 = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'PROPS_CHIP_ACCT_SCMV3'

		--2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
		SELECT tt.AdmissionID
		INTO #TelebetTranAPlayBEX --取得開數 Agent wRatio =0, 有B數單爲偷食
		FROM SUNERP.dbo.TelebetTran tt
		INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
		INNER JOIN dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
		INNER JOIN dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
		WHERE ebpta.wRatio = 0
		GROUP BY tt.AdmissionID;

 	
	---SHR MODE
	--IF (ISNULL(@pAgentCodeIn_CompRelate, '') = '') BEGIN
 --       INSERT INTO #sTmpLevelList
	--	SELECT 
	--		0, wAgentCodeIn, wLvlAgentCodeIn, wLevel AS wLevel
	--	FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,	@pShowLevel, 'Y');
	--END
	--ELSE
	--BEGIN 
	--	INSERT INTO #sTmpLevelList ( wCompNo, wAgentCodeIn, wLvlAgentCodeIn, wLevel )
	--	SELECT ma.wCompNo, mae.wAgentCodeIn, mae.wAgentCodeIn_CompRelate, 0
	--	FROM dbo.mAgent ma
	--	INNER JOIN dbo.mAgentExt mae
	--		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	--	WHERE
	--		ma.wAgentCodeIn = @pAgentCodeIn_CompRelate
	--		OR 
	--		(mae.wIsCompRelate = 'Y'
	--		AND mae.wAgentCodeIn_CompRelate = @pAgentCodeIn_CompRelate);
	--END

	IF (ISNULL(@pAgentCodeIn_CompRelate, '') = '') BEGIN
        INSERT INTO #sTmpLevelList
		SELECT 
			0, wAgentCodeIn, wLvlAgentCodeIn, wLevel AS wLevel
		FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @pAgentCodeIn,	@pShowLevel, 'Y');
	END
	ELSE IF @pIncludeDownAgent ='Y' BEGIN
		INSERT INTO #sTmpLevelList
		select ma.wCompNo, mal.wLvlAgentCodeIn,mae.wAgentCodeIn_CompRelate,0
		FROM dbo.mAgent ma
		INNER JOIN dbo.mAgentExt mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN dbo.mAgentLevel mal
			ON mal.wAgentCodeIn = ma.wAgentCodeIn
		WHERE
			ma.wAgentCodeIn = @pAgentCodeIn_CompRelate
			OR 
			(mae.wIsCompRelate = 'Y'
			AND mae.wAgentCodeIn_CompRelate = @pAgentCodeIn_CompRelate)
			AND ((@pAgentCodeIn = '' or mal.wLvlAgentCodeIn = @pAgentCodeIn) AND (@pAgentCodeIn = '' or mal.wAgentCodeIn = @pAgentCodeIn) AND mal.wExpireYearMth = '');
		END
	ELSE BEGIN
		INSERT INTO #sTmpLevelList ( wCompNo, wAgentCodeIn, wLvlAgentCodeIn, wLevel )
		SELECT ma.wCompNo, mae.wAgentCodeIn, mae.wAgentCodeIn_CompRelate, 0
		FROM dbo.mAgent ma
		INNER JOIN dbo.mAgentExt mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		WHERE
			ma.wAgentCodeIn = @pAgentCodeIn_CompRelate
			OR 
			(mae.wIsCompRelate = 'Y'
			AND mae.wAgentCodeIn_CompRelate = @pAgentCodeIn_CompRelate);
	END


	--IF @pIncludeDownAgent ='Y' BEGIN
	--	INSERT INTO #sTmpLevelList
	--	select ma.wCompNo, mal.wLvlAgentCodeIn,mae.wAgentCodeIn_CompRelate,0
	--	FROM dbo.mAgent ma
	--	INNER JOIN dbo.mAgentExt mae
	--		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	--	INNER JOIN dbo.mAgentLevel mal
	--		ON mal.wAgentCodeIn = ma.wAgentCodeIn
	--	WHERE
	--		ma.wAgentCodeIn = @pAgentCodeIn_CompRelate
	--		OR 
	--		(mae.wIsCompRelate = 'Y'
	--		AND mae.wAgentCodeIn_CompRelate = @pAgentCodeIn_CompRelate)
	--		AND ((@pAgentCodeIn = '' or mal.wLvlAgentCodeIn = @pAgentCodeIn) AND (@pAgentCodeIn = '' or mal.wAgentCodeIn = @pAgentCodeIn) AND mal.wExpireYearMth = '');
	--	END
	--ELSE BEGIN
	--	INSERT INTO #sTmpLevelList ( wCompNo, wAgentCodeIn, wLvlAgentCodeIn, wLevel )
	--	SELECT ma.wCompNo, mae.wAgentCodeIn, mae.wAgentCodeIn_CompRelate, 0
	--	FROM dbo.mAgent ma
	--	INNER JOIN dbo.mAgentExt mae
	--		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	--	WHERE
	--		ma.wAgentCodeIn = @pAgentCodeIn_CompRelate
	--		OR 
	--		(mae.wIsCompRelate = 'Y'
	--		AND mae.wAgentCodeIn_CompRelate = @pAgentCodeIn_CompRelate);
	--END

	--select * from #sTmpLevelList;
	--return;

	-- --------------------------------------------------------------------------------
	-- Create Detail Record
        IF @pYearMth <> '' BEGIN
			;WITH cteAllRollTran AS
			(
				  Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wChipCode, wCurrCode, wPlayType, wCustType, wTranNo, wShowType, wSettleCurrCode,wTelbSessionID
				  from arch.vwRollTran et WITH (nolock) WHERE @sUseArchRollTran = 'Y'
				  AND (
						(@pIncludeProgramRolling='Y') 
						OR (@pIncludeProgramRolling='N' AND ISNULL(et.wProgramCentreRID,0)=0) 
						OR (@pIncludeProgramRolling='O' AND ISNULL(et.wProgramCentreRID,0)<>0)
					)
				  AND (
					  (@pIncludeIsCheckOutSettle='Y')	
					  OR (@pIncludeIsCheckOutSettle='N' AND (et.wIsCheckOutSettle = 'N' OR ISNULL(et.wProgramCentreRID,0)<>0)) 
					  OR (@pIncludeIsCheckOutSettle='O' AND et.wIsCheckOutSettle = 'Y' AND ISNULL(et.wProgramCentreRID,0)=0)
				  )
				  AND (
					  (@pWithHiddenPlay='Y') 
					  OR (@pWithHiddenPlay='N' AND (et.wIsHiddenPlay = 'N'))
					  OR (@pWithHiddenPlay='O' AND (et.wIsHiddenPlay = 'Y'))
				  )


				  UNION ALL
				  Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wChipCode, wCurrCode, wPlayType, wCustType, wTranNo, wShowType, wSettleCurrCode,wTelbSessionID
				  from dbo.eRollTran et WITH (nolock)
				  WHERE (
					  (@pIncludeProgramRolling='Y') 
					  OR (@pIncludeProgramRolling='N' AND ISNULL(et.wProgramCentreRID,0)=0) 
					  OR (@pIncludeProgramRolling='O' AND ISNULL(et.wProgramCentreRID,0)<>0)
					  )
				  AND (
					  (@pIncludeIsCheckOutSettle='Y') 
					  OR (@pIncludeIsCheckOutSettle='N' AND (et.wIsCheckOutSettle = 'N' OR ISNULL(et.wProgramCentreRID,0)<>0)) 
					  OR (@pIncludeIsCheckOutSettle='O' AND et.wIsCheckOutSettle = 'Y' AND ISNULL(et.wProgramCentreRID,0)=0)
					  )
				  AND (
					  (@pWithHiddenPlay='Y') 
					  OR (@pWithHiddenPlay='N' AND (et.wIsHiddenPlay = 'N'))
					  OR (@pWithHiddenPlay='O' AND (et.wIsHiddenPlay = 'Y'))
					   )	
					),

			cteAllRollTranDtl AS
			(
				  Select  RowID, wCompNo, wCageCodeIn, wDate, wYear, wMonth, wFxRate, wFxRateChip, wTranNo, wAgentCodeIn, wSettleInstantTranNo, wSettleCurrCode
				  from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
				  UNION ALL
				  Select  RowID, wCompNo, wCageCodeIn, wDate, wYear, wMonth, wFxRate, wFxRateChip, wTranNo, wAgentCodeIn, wSettleInstantTranNo, wSettleCurrCode
				  from dbo.eRollTranDtl WITH (nolock)
			),
			cteAllRollTranDtlRatio AS (
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr WITH ( NOLOCK ) 
				UNION ALL
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WITH ( NOLOCK ) WHERE @sUseArchRollTran = 'Y'
		     ),
			cteAgentInLineGroup AS(
		        SELECT ma2.wAgentCodeIn
			    FROM dbo.mAgent AS ma
                   INNER JOIN dbo.mAgentLevel AS mal ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn AND mal.wExpireYearMth = ''
                   INNER JOIN dbo.mAgent AS ma2 ON mal.wAgentCodeIn = ma2.wAgentCodeIn
                WHERE ma.wAgentCode_Old IN (N'ZCD')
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
					( CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rd.wSettleCurrCode END ) AS wSettleCurrCode,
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
			LEFT JOIN cteAgentInLineGroup cailg WITH (NOLOCK) 
			    ON cailg.wAgentCodeIn = v.wAgentCodeIn 
			INNER JOIN mCompany mc 
				ON rd.wCompNo = mc.wCompNo		
			Left Join dbo.mAgentExt ae WITH (NOLOCK) on ae.wAgentCodeIn = m1.wAgentCodeIn
			LEFT JOIN #TelebetTranAPlayBEX ttab ON t.wTelbSessionID = ttab.AdmissionID --2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食	               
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
					AND (@pIncludeLineGrpType = 'N' Or (@pIncludeLineGrpType = 'Y' AND (cailg.wAgentCodeIn IS NOT NULL or m.wLineGrp IN (N'F',N'P',N'Q',N'V',N'R',N'外OW'))))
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
					--2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
				    AND ( @pChipType = '' OR
						--1.A數 BE 包偷食
						(@pChipType = 'A' AND (ISNULL(t.wShowType,'') in ('','BX','E') OR (t.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL) )) OR
						--2.B數 BE不包偷食
						(@pChipType = 'B' AND (ISNULL(t.wShowType,'') in ('B','BG') OR (t.wShowType = 'BE' AND ttab.AdmissionID IS  NULL) )))
					/*AND ( @pChipType = ''
							OR ( @pChipType = 'A' AND ISNULL(t.wShowType, '') IN ('', 'BX', 'E' ))
							OR ( @pChipType = 'B' AND ISNULL(t.wShowType, '') IN ('B','BG', 'BE' ))
						)*/
					AND (@pIncludeRollingInstant = 'N' 
								Or (@pIncludeRollingInstant = 'Y' 
									And ((ISNULL(rd.wSettleInstantTranNo, '') = '' And ISNULL(ae.wAgentCodeIn_CompRelate, '') <> '') OR
									ISNULL(ae.wAgentCodeIn_CompRelate, '') = '')
									))
					AND (@pAgentCodeIn_CompRelate = '' 
						OR v.wCompNo = t.wCompNo)
					AND ( @pSettleCurrCode = '' --OP#25229，報表加入"結算貨幣"
							OR ISNULL(rd.wSettleCurrCode, '') = @pSettleCurrCode
						)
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
					rd.wSettleCurrCode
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
				  Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wChipCode, wCurrCode, wPlayType, wCustType, wTranNo, wShowType, wSettleCurrCode, wTelbSessionID
				  from arch.vwRollTran et WITH (nolock) WHERE @sUseArchRollTran = 'Y'
				  AND (
					  (@pIncludeProgramRolling='Y') 
					  OR (@pIncludeProgramRolling='N' AND ISNULL(et.wProgramCentreRID,0)=0) 
					  OR (@pIncludeProgramRolling='O' AND ISNULL(et.wProgramCentreRID,0)<>0)
					)
				  AND (
					  (@pIncludeIsCheckOutSettle='Y')	
					  OR (@pIncludeIsCheckOutSettle='N' AND (et.wIsCheckOutSettle = 'N' OR ISNULL(et.wProgramCentreRID,0)<>0)) 
					  OR (@pIncludeIsCheckOutSettle='O' AND et.wIsCheckOutSettle = 'Y' AND ISNULL(et.wProgramCentreRID,0)=0)
				    )
				  AND (
					  (@pWithHiddenPlay='Y')	
					  OR (@pWithHiddenPlay='N' AND (et.wIsHiddenPlay = 'N'))
					  OR (@pWithHiddenPlay='O' AND (et.wIsHiddenPlay = 'Y'))
					  )
					  
				  UNION ALL
				  Select RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wChipCode, wCurrCode, wPlayType, wCustType, wTranNo, wShowType, wSettleCurrCode, wTelbSessionID
				  from dbo.eRollTran et WITH (nolock)
				  WHERE (
					  (@pIncludeProgramRolling='Y') 
					  OR (@pIncludeProgramRolling='N' AND ISNULL(et.wProgramCentreRID,0)=0) 
					  OR (@pIncludeProgramRolling='O' AND ISNULL(et.wProgramCentreRID,0)<>0)
					)
				  AND (
					  (@pIncludeIsCheckOutSettle='Y') 
					  OR (@pIncludeIsCheckOutSettle='N' AND (et.wIsCheckOutSettle = 'N' OR ISNULL(et.wProgramCentreRID,0)<>0)) 
					  OR (@pIncludeIsCheckOutSettle='O' AND et.wIsCheckOutSettle = 'Y' AND ISNULL(et.wProgramCentreRID,0)=0)
				  )
				  AND (
					  (@pWithHiddenPlay='Y')	
					  OR (@pWithHiddenPlay='N' AND (et.wIsHiddenPlay = 'N'))
					  OR (@pWithHiddenPlay='O' AND (et.wIsHiddenPlay = 'Y'))
					  )
					),
			cteAllRollTranDtlRatio AS (
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr WITH ( NOLOCK ) 
				UNION ALL
				SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WITH ( NOLOCK ) WHERE @sUseArchRollTran = 'Y'
		     ),
			cteAllRollTranDtl AS
			(
				  Select  RowID, wCompNo, wCageCodeIn, wDate, wYear, wMonth, wFxRate, wFxRateChip, wTranNo, wAgentCodeIn, wSettleInstantTranNo, wSettleCurrCode
				  from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
				  UNION ALL
				  Select  RowID, wCompNo, wCageCodeIn, wDate, wYear, wMonth, wFxRate, wFxRateChip, wTranNo, wAgentCodeIn, wSettleInstantTranNo, wSettleCurrCode
				  from dbo.eRollTranDtl WITH (nolock)
			),
			cteAgentInLineGroup AS(
		        SELECT ma2.wAgentCodeIn
			    FROM dbo.mAgent AS ma
                   INNER JOIN dbo.mAgentLevel AS mal ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn AND mal.wExpireYearMth = ''
                   INNER JOIN dbo.mAgent AS ma2 ON mal.wAgentCodeIn = ma2.wAgentCodeIn
                WHERE ma.wAgentCode_Old IN (N'ZCD')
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
				( CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rd.wSettleCurrCode END ) AS wSettleCurrCode,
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
			LEFT JOIN cteAgentInLineGroup cailg WITH (NOLOCK) 
			    ON cailg.wAgentCodeIn = v.wAgentCodeIn 
			INNER JOIN mCompany mc 
				ON rd.wCompNo = mc.wCompNo
			Left Join dbo.mAgentExt ae WITH (NOLOCK) on ae.wAgentCodeIn = rd.wAgentCodeIn
			LEFT JOIN #TelebetTranAPlayBEX ttab ON t.wTelbSessionID = ttab.AdmissionID --2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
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
				AND (@pIncludeLineGrpType = 'N' Or (@pIncludeLineGrpType = 'Y' AND (cailg.wAgentCodeIn IS NOT NULL or m.wLineGrp IN (N'F',N'P',N'Q',N'V',N'R',N'外OW'))))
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
			   --2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
				AND ( @pChipType = '' OR
					--1.A數 BE 包偷食
					(@pChipType = 'A' AND (ISNULL(t.wShowType,'') in ('','BX','E') OR (t.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL) )) OR
					--2.B數 BE不包偷食
					(@pChipType = 'B' AND (ISNULL(t.wShowType,'') in ('B','BG') OR (t.wShowType = 'BE' AND ttab.AdmissionID IS  NULL) )))
				/*AND ( @pChipType = ''
						OR ( @pChipType = 'A' AND ISNULL(t.wShowType, '') IN ('', 'BX', 'E'))
						OR ( @pChipType = 'B' AND ISNULL(t.wShowType, '') IN ('B','BG', 'BE'))
					)*/
				AND (@pIncludeRollingInstant = 'N' 
							Or (@pIncludeRollingInstant = 'Y' 
								And ((ISNULL(rd.wSettleInstantTranNo, '') = '' And ISNULL(ae.wAgentCodeIn_CompRelate, '') <> '') OR
								ISNULL(ae.wAgentCodeIn_CompRelate, '') = '')
								))
				AND (@pAgentCodeIn_CompRelate = '' 
						OR v.wCompNo = t.wCompNo)
				AND ( @pSettleCurrCode = '' --OP#25229，報表加入"結算貨幣"
						OR ISNULL(rd.wSettleCurrCode, '') = @pSettleCurrCode
					)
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
				rd.wSettleCurrCode,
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


Result:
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
	--2019-04-10 "不包括柴戶口轉碼"  @pExcludePropsChipAcct Y : 不包括柴戶口,  N:包括柴戶口
	IF @pExcludePropsChipAcct = 'Y'
	BEGIN
		DELETE r
		FROM #sRollList r
		WHERE r.wAgentCodeIn IN(@sPropsChipAcct, @sPropsChipAcctSCMv3);
	END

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
	IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #TelebetTranAPlayBEX;
    END;





GO
