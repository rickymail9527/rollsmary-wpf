SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[OldRecalAgentBal_Jacky]
(
	/*
		exec [util].[RecalAgentBal] 'Y'
	*/
	@pUpdate		VARCHAR = 'N'
)
AS
BEGIN
	SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	----------------------------------------------------------------------------------------
	-- Skip all trigger
	declare @sContext_info varbinary(128), @sNow datetime2
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info
	SET @sNow=getdate()

	--DECLARE @sRtn TABLE
	-- (
	--	wAgentCodeIn varchar(14),
	--	wCompNo int,
	--	wStoreCashChip numeric(18,6),
	--	wMthInterestAmt numeric(18,6), 
	--	wCapitalAmt numeric(18,6),
	--	wFreezeAmt numeric(18,6),
	--	wYellowAmt numeric(18,6),	
	--	wOperateAmt numeric(18,4),
	--	wHoldChipAmt numeric(18,4),
	--	wCurrCode varchar(3),
	--	wSep nvarchar(5),	
	--	wAgentCodeIn_Cal nvarchar(18),
	--	wCompNo_Cal int,
	--	wCurrCode_Cal nvarchar(5),
	--	wBal_Cal numeric(18,6),
	--	wMthInterestAmt_Cal numeric(18,6), 
	--	wFreezeAmt_Cal numeric(18,6),
	--	wYellowAmt_Cal numeric(18,6),
	--	wCapitalAmt_Cal numeric(18,6),
	--	wHoldChipAmt_Cal numeric(18,4)
	--);

	--SELECT * FROM @sRtn
	----------------------------------------------------------------------------------------
    CREATE TABLE #sCalAgentBal (
		wAgentCodeIn varchar(14) DEFAULT '' NOT NULL,
		wCompNo int NOT NULL,
		wCurrCode varchar(3) DEFAULT N'HKD' NOT NULL,
		wStoreCashChip numeric(18, 6) DEFAULT 0 NOT NULL,
		wMthInterestAmt numeric(18, 6) DEFAULT 0 NULL,
		wCapitalAmt numeric(18, 6) DEFAULT 0 NULL,
		wForeignCapitalAmt numeric(18, 4) DEFAULT 0 NOT NULL,
		wFreezeAmt numeric(18, 6) DEFAULT 0 NULL,
		wYellowAmt numeric(18, 6) DEFAULT 0 NULL,
		wOperateAmt numeric(18, 4) DEFAULT 0 NULL,
		wHoldChipAmt numeric(18, 4) DEFAULT 0 NULL,
		wStoreChip numeric(18, 4) DEFAULT 0 NOT NULL,
		wChip_Store numeric(18, 4) DEFAULT 0 NOT NULL,
		wChip_Win numeric(18, 4) DEFAULT 0 NOT NULL
    )
	ALTER TABLE #sCalAgentBal ADD PRIMARY KEY NONCLUSTERED (wAgentCodeIn, wCompNo, wCurrCode)
    
	PRINT CONCAT('Start Time : ',FORMAT(GETDATE(),'yyyy-MM-dd HH:mm:ss:ffffff'))

	;WITH cteChipB AS (
		SELECT
			ct.wAgentCodeIn
			,ct.wCompNo
			,ct.wCurrCode
			,SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip) AS wBal
			,SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip * CASE WHEN ISNULL(wStoreType,'STORE_C') = 'STORE_C' THEN 1 ELSE 0 END) AS wChip_Store
			,SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip * CASE WHEN ISNULL(wStoreType,'STORE_C') = 'WIN' THEN 1 ELSE 0 END) AS wChip_Win
		FROM
			eChipTran ct WITH (INDEX(PI_eChipTran08), NOLOCK)
		WHERE
			ct.wType = 'B'
		GROUP BY
			ct.wAgentCodeIn, ct.wCompNo,ct.wCurrCode
	), cteChipI AS (
		SELECT
			ct.wAgentCodeIn, ct.wCompNo,ct.wCurrCode, SUM(wCashChip) AS wBal
		FROM
			eChipTran ct WITH (INDEX(PI_eChipTran08), NOLOCK)
		WHERE
			ct.wType = 'I' AND ct.wStatus = 'O' AND ct.wTranType = 'CS'
		GROUP BY
			ct.wAgentCodeIn, ct.wCompNo,ct.wCurrCode
    ), cteCapital AS (
		SELECT
			cap.wAgentCodeIn, cap.wCompNo, cap.wCurrCode,
            wMthInterestAmt = SUM(CASE WHEN wType = 'M' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wFreezeAmt = SUM(CASE WHEN wType = 'F' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wYellowAmt = SUM(CASE WHEN wType = 'Y' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wCapitalAmt = SUM(CASE WHEN (wType = 'S') THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
			wForeignCapitalAmt = SUM(CASE WHEN (wType = 'C') THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wHoldChipAmt = SUM(CASE WHEN wType = 'H' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END)
		FROM
			eCapitalTran cap WITH (NOLOCK)
		GROUP BY
			cap.wAgentCodeIn, cap.wCompNo, cap.wCurrCode
	), cteFullAgent AS (
		SELECT wAgentCodeIn, wCompNo, wCurrCode 
		FROM(
			SELECT wAgentCodeIn, wCompNo, wCurrCode FROM cteChipB
			UNION
			SELECT wAgentCodeIn, wCompNo, wCurrCode FROM cteChipI      
			UNION
			SELECT wAgentCodeIn, wCompNo, wCurrCode FROM cteCapital      
		) AS FullLst
		GROUP BY wAgentCodeIn, wCompNo, wCurrCode
	)

	INSERT 
    	#sCalAgentBal (wAgentCodeIn, wCompNo, wCurrCode, wStoreCashChip, wMthInterestAmt, wCapitalAmt, wForeignCapitalAmt, wFreezeAmt, wYellowAmt, wHoldChipAmt, wStoreChip, wChip_Store, wChip_Win)
    SELECT
    	wAgentCodeIn = fa.wAgentCodeIn,
        wCompNo = fa.wCompNo,
		wCurrCode= fa.wCurrCode,
        wBal = ROUND(ISNULL(ct.wBal, 0), 4),
        wMthInterestAmt = ISNULL(cap.wMthInterestAmt,0),
        wCapitalAmt = ISNULL(cap.wCapitalAmt, 0),
		wForeignCapitalAmt = ISNULL(cap.wForeignCapitalAmt, 0),
        wFreezeAmt = ISNULL(cap.wFreezeAmt, 0),
        wYellowAmt = ISNULL(cap.wYellowAmt, 0),
        wHoldChipAmt = ISNULL(cap.wHoldChipAmt, 0),
        wStoreChip = ISNULL(cti.wBal, 0),
		wChip_Store = ISNULL(ct.wChip_Store,0),
		wChip_Win = ISNULL(ct.wChip_Win,0)
    FROM
		cteFullAgent fa
	FULL  OUTER JOIN 
    	cteChipB ct ON fa.wAgentCodeIn = ct.wAgentCodeIn AND fa.wCompNo = ct.wCompNo AND fa.wCurrCode = ct.wCurrCode
    FULL OUTER JOIN
    	cteChipI cti ON fa.wAgentCodeIn = cti.wAgentCodeIn AND fa.wCompNo = cti.wCompNo AND fa.wCurrCode = cti.wCurrCode
    FULL OUTER JOIN
    	cteCapital cap ON fa.wAgentCodeIn = cap.wAgentCodeIn AND fa.wCompNo = cap.wCompNo AND fa.wCurrCode = cap.wCurrCode
			
		
	SELECT 
    	ab.*, wSep = '||', 
		cab.wAgentCodeIn as wAgentCodeIn_Cal, 
		cab.wCompNo as wCompNo_Cal, 
		cab.wCurrCode as wCurrCode_Cal, 
		cab.wStoreCashChip as wStoreCashChip_Cal, 
		cab.wMthInterestAmt as wMthInterestAmt_Cal, 
		cab.wFreezeAmt as wFreezeAmt_Cal, 
		cab.wYellowAmt as wYellowAmt_Cal, 
		cab.wCapitalAmt as wCapitalAmt_Cal,
		cab.wForeignCapitalAmt as wForeignCapitalAmt_Cal, 
		cab.wHoldChipAmt as wHoldChipAmt_Cal,
        cab.wStoreChip AS wStoreChip_Cal,
		cab.wChip_Store AS wChip_Store_Cal,
		cab.wChip_Win AS wChip_Win_Cal
    FROM
    	mAgentBal ab WITH (NOLOCK)
    FULL OUTER JOIN 
    	#sCalAgentBal cab ON ab.wAgentCodeIn = cab.wAgentCodeIn AND ab.wCompNo = cab.wCompNo AND ab.wCurrCode = cab.wCurrCode
    WHERE
    	ISNULL(ab.wStoreCashChip, 0) != cab.wStoreCashChip
    OR
    	ISNULL(ab.wMthInterestAmt, 0) != cab.wMthInterestAmt
    OR
    	ISNULL(ab.wYellowAmt, 0) != cab.wYellowAmt
    OR
    	ISNULL(ab.wCapitalAmt, 0) != cab.wCapitalAmt
	OR
    	ISNULL(ab.wForeignCapitalAmt, 0) != cab.wForeignCapitalAmt
    OR
    	ISNULL(ab.wFreezeAmt, 0) != cab.wFreezeAmt
    OR
    	ISNULL(ab.wHoldChipAmt, 0) != cab.wHoldChipAmt
    OR
    	ISNULL(ab.wStoreChip, 0) != cab.wStoreChip
	OR
    	ISNULL(ab.wChip_Store, 0) != cab.wChip_Store
	OR
    	ISNULL(ab.wChip_Win, 0) != cab.wChip_Win
    OR
    	ab.wAgentCodeIn IS NULL
	ORDER BY 
    	ab.wAgentCodeIn, ab.wCompNo,ab.wCurrCode


	--- Keep Log
	IF (@pUpdate = 'N')BEGIN
		BEGIN TRY
			Insert into zRecalAgentBalLog
				(wCurDateTime, wIsUpdate, wAgentCodeIn, wCompNo, wCurrCode, wStoreCashChip, wMthInterestAmt, wCapitalAmt, wForeignCapitalAmt, wFreezeAmt, 
				 wYellowAmt, wOperateAmt, wHoldChipAmt, wStoreChip, wChip_Store, wChip_Win)
			Select 
				@sNow, @pUpdate, cab.wAgentCodeIn, cab.wCompNo, cab.wCurrCode, cab.wStoreCashChip, cab.wMthInterestAmt, cab.wCapitalAmt, cab.wForeignCapitalAmt, cab.wFreezeAmt, 
				 cab.wYellowAmt, cab.wOperateAmt, cab.wHoldChipAmt, cab.wStoreChip, cab.wChip_Store, cab.wChip_Win
    		FROM mAgentBal ab WITH (NOLOCK)
			FULL OUTER JOIN 
    			#sCalAgentBal cab ON ab.wAgentCodeIn = cab.wAgentCodeIn AND ab.wCompNo = cab.wCompNo AND ab.wCurrCode = cab.wCurrCode
			WHERE
    			ISNULL(ab.wStoreCashChip, 0) != cab.wStoreCashChip
			OR
    			ISNULL(ab.wMthInterestAmt, 0) != cab.wMthInterestAmt
			OR
    			ISNULL(ab.wYellowAmt, 0) != cab.wYellowAmt
			OR
    			ISNULL(ab.wCapitalAmt, 0) != cab.wCapitalAmt
			OR
    			ISNULL(ab.wForeignCapitalAmt, 0) != cab.wForeignCapitalAmt
			OR
    			ISNULL(ab.wFreezeAmt, 0) != cab.wFreezeAmt
			OR
    			ISNULL(ab.wHoldChipAmt, 0) != cab.wHoldChipAmt
			OR
    			ISNULL(ab.wStoreChip, 0) != cab.wStoreChip
			OR
    			ISNULL(ab.wChip_Store, 0) != cab.wChip_Store
			OR
    			ISNULL(ab.wChip_Win, 0) != cab.wChip_Win
			OR
    			ab.wAgentCodeIn IS NULL
			ORDER BY 
    			ab.wAgentCodeIn, ab.wCompNo,ab.wCurrCode
		END TRY
		BEGIN CATCH	
		END CATCH
	END  
		
	PRINT CONCAT('End Time : ',FORMAT(GETDATE(),'yyyy-MM-dd HH:mm:ss:ffffff'))

	--- Start Update
	IF (@pUpdate = 'Y') BEGIN
  
  		---------------------------------------------------------------------------------------------------------------------------
		--Keep Agent and Get data again
		SELECT 
    		ROW_NUMBER() OVER (order by ISNULL(ab.wAgentCodeIn,cab.wAgentCodeIn)) AS TmpID, ISNULL(ab.wAgentCodeIn,cab.wAgentCodeIn) AS wAgentCodeIn
		INTO
			#sCalAgent
		FROM
    		mAgentBal ab WITH (NOLOCK)
		FULL OUTER JOIN 
    		#sCalAgentBal cab ON ab.wAgentCodeIn = cab.wAgentCodeIn AND ab.wCompNo = cab.wCompNo AND ab.wCurrCode = cab.wCurrCode
		WHERE
    		ISNULL(ab.wStoreCashChip, 0) != cab.wStoreCashChip
		OR
    		ISNULL(ab.wMthInterestAmt, 0) != cab.wMthInterestAmt
		OR
    		ISNULL(ab.wYellowAmt, 0) != cab.wYellowAmt
		OR
    		ISNULL(ab.wCapitalAmt, 0) != cab.wCapitalAmt
		OR
    		ISNULL(ab.wForeignCapitalAmt, 0) != cab.wForeignCapitalAmt
		OR
    		ISNULL(ab.wFreezeAmt, 0) != cab.wFreezeAmt
		OR
    		ISNULL(ab.wHoldChipAmt, 0) != cab.wHoldChipAmt
		OR
    		ISNULL(ab.wStoreChip, 0) != cab.wStoreChip
		OR
    		ISNULL(ab.wChip_Store, 0) != cab.wChip_Store
		OR
    		ISNULL(ab.wChip_Win, 0) != cab.wChip_Win
		OR
    		ab.wAgentCodeIn IS NULL
		GROUP BY ISNULL(ab.wAgentCodeIn,cab.wAgentCodeIn)
	
		-------------------------------------------------------------------------------------------------------------------------------------  
		DECLARE @sLoopStart INT = 1, @sAgentCodeIn VARCHAR(14)

		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sCalAgent))        
		BEGIN

			SELECT @sAgentCodeIn = wAgentCodeIn FROM #sCalAgent WHERE TmpID = @sLoopStart
			PRINT CONCAT('Start Time (Update Agent): ',FORMAT(GETDATE(),'yyyy-MM-dd HH:mm:ss:ffffff'), '  ', @sAgentCodeIn)

			EXEC [util].[RecalAgentBal_Agent] @pUpdate,@sAgentCodeIn   

			SET @sLoopStart = @sLoopStart + 1;
		END
  
        
		/*
		BEGIN TRY
			BEGIN TRAN
        		SET NOCOUNT OFF;

				PRINT CONCAT('Start Update Time : ',FORMAT(GETDATE(),'yyyy-MM-dd HH:mm:ss:ffffff'))
				
                DELETE 
                	ab 
                FROM 
                	mAgentBal ab 
                LEFT JOIN 
                	#sCalAgentBal cal ON ab.wAgentCodeIn = cal.wAgentCodeIn AND ab.wCompNo = cal.wCompNo AND ab.wCurrCode = cal.wCurrCode
                WHERE
                	cal.wAgentCodeIn IS NULL
                    
                INSERT 
                	mAgentBal (wAgentCodeIn, wCompNo, wCurrCode, wStoreCashChip, wMthInterestAmt, wCapitalAmt, wForeignCapitalAmt, wFreezeAmt, wYellowAmt, wOperateAmt, wHoldChipAmt, wStoreChip, wChip_Store, wChip_Win)
				SELECT
                	cal.wAgentCodeIn, cal.wCompNo, cal.wCurrCode, cal.wStoreCashChip, cal.wMthInterestAmt, cal.wCapitalAmt, cal.wForeignCapitalAmt, cal.wFreezeAmt, cal.wYellowAmt, cal.wOperateAmt, cal.wHoldChipAmt, cal.wStoreChip, cal.wChip_Store, cal.wChip_Win
                FROM
                	#sCalAgentBal cal
                LEFT JOIN
                	mAgentBal ab ON ab.wAgentCodeIn = cal.wAgentCodeIn AND ab.wCompNo = cal.wCompNo AND ab.wCurrCode = cal.wCurrCode
                WHERE
                	ab.wAgentCodeIn IS NULL
                    
                UPDATE
                	ab
                SET
                	wStoreCashChip = cal.wStoreCashChip, wMthInterestAmt = cal.wMthInterestAmt, wCapitalAmt = cal.wCapitalAmt, wForeignCapitalAmt = cal.wForeignCapitalAmt, wFreezeAmt = cal.wFreezeAmt, wYellowAmt = cal.wYellowAmt, wOperateAmt = cal.wOperateAmt, wHoldChipAmt = cal.wHoldChipAmt, wStoreChip = cal.wStoreChip, wChip_Store = cal.wChip_Store, wChip_Win = cal.wChip_Win
                FROM 
                	mAgentBal ab 
                INNER JOIN 
                	#sCalAgentBal cal ON ab.wAgentCodeIn = cal.wAgentCodeIn AND ab.wCompNo = cal.wCompNo AND ab.wCurrCode = cal.wCurrCode
                WHERE
					ab.wStoreCashChip != cal.wStoreCashChip OR ab.wMthInterestAmt != cal.wMthInterestAmt OR ab.wCapitalAmt != cal.wCapitalAmt OR ab.wForeignCapitalAmt != cal.wForeignCapitalAmt OR ab.wFreezeAmt != cal.wFreezeAmt OR ab.wYellowAmt != cal.wYellowAmt OR ab.wOperateAmt != cal.wOperateAmt OR ab.wHoldChipAmt != cal.wHoldChipAmt OR ab.wStoreChip != cal.wStoreChip OR ab.wChip_Store != cal.wChip_Store OR ab.wChip_Win != cal.wChip_Win

				PRINT CONCAT('End Update Time : ',FORMAT(GETDATE(),'yyyy-MM-dd HH:mm:ss:ffffff'))

			COMMIT
		END TRY
		BEGIN CATCH			
			ROLLBACK
		END CATCH		
		*/  				
	END
    
	IF OBJECT_ID('tempdb..#sCalAgent') IS NOT NULL
	DROP TABLE #sCalAgent

	IF OBJECT_ID('tempdb..#sCalAgentBal') IS NOT NULL
    DROP TABLE #sCalAgentBal
END
GO
