SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [util].[SetAgentLabel_ROLLING] 
	/*
		Gen Agent相關Label 

		LABEL List--
			Select * from LabelSet where SPName = 'SetAgentLabel_ROLLING'

			--欠M+有轉碼且30天有回數：有欠M戶口, 30天內 有轉碼 而且 有現碼回M 30NORETURNNOROLLING
			--欠M+有轉碼且30天無回數：有欠M戶口, 30天內 有轉碼 而且 無現碼回M 30NORETURNROLLING
			--欠M+無轉碼且30天無回數：有欠M戶口, 30天內 無轉碼 而且 無現碼回M 30RETURNNOROLLING 
			--欠M+無轉碼且30天有回數：有欠M戶口, 30天內 無轉碼 而且 有現碼回M 30RETURNROLLING 
			
			--60 日無回數 60NORETURN
			--欠M 100天或以上 IOU_OVER100DAYS

		條件--
			--****只有直接受信先要

			--OP#4730 
			--補充定義: 欠M為30天或以上,過期期間沒有轉碼,及無安排回數。睇最長天期 (數據需扣除本戶及連下線的凍結)
			--OP#34768
			--所指的 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後，戶口數及天數作分析 去顯示°。
		
			欠M 30 天或以上 (直接授信Agent的下線,排除其他直接授信或其下線)
			+ 其間有冇回數 (直接授信Agent的下線,排除其他直接授信或其下線)
			+ 其間有冇轉碼 (直接授信-本戶)


		Trigger table--
			eRolltrandtl - 只要睇自己
			mAgentIOU - 需要睇全線

		exec [util].[SetAgentLabel_Rolling] '', 'N', 0 ,''
	*/

	@pAgentCodeIn	VARCHAR(14) = '',
	@pIsUpdate		CHAR(1) = 'N',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) = '' OUTPUT
	
AS

--DECLARE
--	@pAgentCodeIn	VARCHAR(14) = '',
--	@pIsUpdate		CHAR(1) = 'N',
--	@pErrCode		INT = 0 ,
--	@pErrMsg		NVARCHAR(200) = '' 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
		@sAgentCodeIn_Org	VARCHAR(14) = '',
		@sAgentCodeIn		VARCHAR(14) = @pAgentCodeIn,
		@sBeginTranCount	INT = 0,
		@sNow				datetime2(7) = dbo.fnUTC8Now(),
		@sXML_Log			XML,
		@sIsUpdate			CHAR(1) = @pIsUpdate

	SET @sAgentCodeIn_Org = @sAgentCodeIn 

	CREATE TABLE #LabelList (
		AgentCodeIn		VARCHAR(14),
		LabelCode		VARCHAR(30),
		LabelCount		INT,
		RecordState		VARCHAR(1)
	)

	CREATE TABLE #CurrLabelList (
		AgentCodeIn		VARCHAR(14),
		LabelCode		VARCHAR(30)
	)

	CREATE TABLE #ShowLabel (
		LabelCode		VARCHAR(30),
		RecType			VARCHAR(20)
	)
	
	CREATE TABLE #sMaxDayPassed (
		wAgentCodeIn		VARCHAR(14),
		wDayPassed			int
	)

	CREATE TABLE #sMinDateReturn (
		wAgentCodeIn		VARCHAR(14),
		wDateReturn			int
	)

	CREATE TABLE #sAgentHaveRollingLst (
		wAgentCodeIn		VARCHAR(14),
		wHaveRolling		CHAR(1)
	)

	CREATE TABLE #tmpDownLineAgent (
		wAgentCodeIn		VARCHAR(14),
		wLvlAgentCodeIn		VARCHAR(14),
		wAgentLevel			INT 
	);



	-- Get相關Label
	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	WHERE ls.SPName = 'SetAgentLabel_ROLLING'

	BEGIN
	
	
		--直接授信Agent的下線,排除其他直接授信或其下線...
		IF	(ISNULL(@sAgentCodeIn_Org,'') = '')
		BEGIN
			
			INSERT INTO #tmpDownLineAgent ( wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel )		
			EXEC Rollsmary.spq.GetDirectCreditAccAgentList @pAgentCodeIn = '',  -- varchar(14)
		                                     @pGetUpperAgent = 'Y' -- char(1)
		END
		ELSE
		BEGIN
			--如果@sAgentCodeIn 唔係直接授信...要搵返直接授信出黎UPDATE
			IF NOT EXISTS(SELECT 1 FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn_Org AND ma.wIsDirectCreditAcc = 'Y')
			BEGIN
				SELECT TOP 1 @sAgentCodeIn = mal.wLvlAgentCodeIn
				FROM Rollsmary.dbo.mAgentLevel mal
				INNER JOIN Rollsmary.dbo.mAgent ma
				ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
				WHERE mal.wAgentCodeIn = @sAgentCodeIn_Org
				AND mal.wExpireYearMth = ''
				AND ma.wIsDirectCreditAcc = 'Y'
				ORDER BY ma.wAgentLevel DESC
                
				IF (@sAgentCodeIn = '') BEGIN
					SET @sAgentCodeIn = @sAgentCodeIn_Org
				END
			END
			ELSE
			BEGIN
				SET @sAgentCodeIn = @sAgentCodeIn_Org
			END
			
			INSERT INTO #tmpDownLineAgent ( wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel )		
			EXEC Rollsmary.spq.GetDirectCreditAccAgentList @pAgentCodeIn = @sAgentCodeIn,  -- varchar(14)
		                                     @pGetUpperAgent = 'N' -- char(1)
		END
		
		INSERT INTO #sMaxDayPassed	( wAgentCodeIn, wDayPassed )
		SELECT 
			dla.wLvlAgentCodeIn,
			MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
		FROM RollsMary.dbo.mAgentIOU iou	
		INNER JOIN #tmpDownLineAgent dla
			ON iou.wAgentCodeIn = dla.wAgentCodeIn
		WHERE iou.wOutstanding - iou.wFreezeAmt > 0
			AND ISNULL(iou.wMType,'') <> 'CH'
		GROUP BY 
			dla.wLvlAgentCodeIn

		------------------------------------------------------------------------------------------------------
		--IOU_OVER100DAYS	欠M 100天或以上
		INSERT INTO #CurrLabelList 
		( 
			AgentCodeIn ,
			LabelCode
		)		
		SELECT wAgentCodeIn,
			'IOU_OVER100DAYS'		
		FROM #sMaxDayPassed
		WHERE wDayPassed >= 100			


		--最後回M 時間----------------------------------------------------------------------------------------------------

		;WITH cteDateDiffList AS (
			SELECT 
				dla.wLvlAgentCodeIn AS wAgentCodeIn,
				MIN(DATEDIFF(DAY, esit.wCurDateTime, @sNow)) AS wDateReturn
			FROM RollsMary.dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
			INNER JOIN #tmpDownLineAgent dla
				ON esit.wAgentCodeIn = dla.wAgentCodeIn
			WHERE RIGHT(esit.wTranType, 1) = 'R'
				AND esit.wLastSettleDate IS NOT NULL
				AND ISNULL(esit.wIsVoid, 'N') = 'N'
				AND esit.wReturnType IN ('C', 'S', 'T')
			GROUP BY dla.wLvlAgentCodeIn

			UNION ALL
				
			SELECT 
				dla.wLvlAgentCodeIn AS wAgentCodeIn,
				MIN(DATEDIFF(DAY, eit.wCurDateTime, @sNow)) AS wDateReturn
			FROM RollsMary.dbo.eIOUTran AS eit WITH (INDEX(eIOUTran_idx))
			INNER JOIN #tmpDownLineAgent dla
				ON eit.wAgentCodeIn = dla.wAgentCodeIn
			WHERE RIGHT(eit.wTranType, 1) = 'R'
				AND eit.wLastSettleDate IS NOT NULL
				AND ISNULL(eit.wIsVoid, 'N') = 'N'
				AND eit.wReturnType IN ('C', 'S', 'T')
			GROUP BY dla.wLvlAgentCodeIn				
		)
		INSERT INTO #sMinDateReturn ( wAgentCodeIn, wDateReturn )					
		SELECT 
			cdl.wAgentCodeIn, 
			MIN(cdl.wDateReturn) AS wDateReturn
		FROM cteDateDiffList cdl
		INNER JOIN #sMaxDayPassed saol
				ON saol.wAgentCodeIn = cdl.wAgentCodeIn
		GROUP BY
			cdl.wAgentCodeIn

		------------------------------------------------------------------------------------------------------
		-- 欠M60天無回數：有欠M戶口, 超過60天無現碼回M戶口		
		INSERT INTO #CurrLabelList 
		( 
			AgentCodeIn ,
		    LabelCode
		)		
		SELECT sdp.wAgentCodeIn,
			'60NORETURN'		
			FROM #sMaxDayPassed sdp
		LEFT JOIN #sMinDateReturn sm
			ON sm.wAgentCodeIn = sdp.wAgentCodeIn
		WHERE 
			ISNULL(sm.wDateReturn, 9999) > 60
			AND ISNULL(sdp.wDayPassed, 0) >= 60

		
		------------------------------------------------------------------------------------------------------
		--30RETURNROLLING, 30RETURNNOROLLING, 30NORETURNROLLING, 30NORETURNNOROLLING

		;WITH  cteAllRollTranDtl AS (
			-- 拎30日內既轉碼數
			Select r.wAgentCodeIn, wRolling, wDate 
			FROM RollsMary.dbo.eRollTranDtl r WITH (nolock)
			INNER JOIN #sMaxDayPassed sdp
				ON sdp.wAgentCodeIn = r.wAgentCodeIn
			WHERE 
				--DATEDIFF(DAY, r.wDate, @sNow) <= sdp.wDayPassed
				DATEDIFF(DAY, r.wDate, @sNow) <= 30
		)
		INSERT INTO #sAgentHaveRollingLst ( wAgentCodeIn, wHaveRolling )					
		SELECT 
			ertd.wAgentCodeIn,
			CASE WHEN SUM(ertd.wRolling) > 0 THEN 'Y' ELSE 'N' END AS wHaveRolling
		FROM cteAllRollTranDtl ertd	
		GROUP BY
			ertd.wAgentCodeIn

		--OP#4283
		--3) 欠M+有轉碼且30天有回數：有欠M戶口, 30天內有轉碼而且有現碼回M
		--4) 欠M+有轉碼且30天無回數：有欠M戶口, 30天內有轉碼而且無現碼回M
		--5) 欠M+無轉碼且30天無回數：有欠M戶口, 30天內無轉碼而且無現碼回M
		--6) 欠M+無轉碼且30天有回數：有欠M戶口, 30天內無轉碼而且有現碼回M

		--OP#4730 
		--補充定義: 欠M為30天或以上,過期期間沒有轉碼,及無安排回數。睇最長天期 (數據需扣除本戶及連下線的凍結)
		--OP#34768
		--所指的 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後，戶口數及天數作分析 去顯示°。

		-- 2020-05-19 OP#38607
		-- 欠M, 有轉碼且30天有回數：欠M戶口, 30天內有轉碼且30天內有安排回數 (數據需扣除本戶及連下線的凍結)
		-- 欠M, 有轉碼且30天無回數：欠M戶口, 30天內有轉碼且30天內無安排回數 (數據需扣除本戶及連下線的凍結)
		-- 欠M, 無轉碼且30天無回數：欠M戶口, 30天內無轉碼且30天內無安排回數 (數據需扣除本戶及連下線的凍結)
		-- 欠M, 無轉碼且30天有回數：欠M戶口, 30天內無轉碼且30天內有安排回數 (數據需扣除本戶及連下線的凍結)
		INSERT INTO #CurrLabelList 
		( 
			AgentCodeIn ,
			LabelCode
		)
		SELECT 
			sdp.wAgentCodeIn,
			CASE WHEN ISNULL(smdd.wDateReturn, 9999) > 30 THEN 
				IIF(ISNULL(sahrl.wHaveRolling, 'N') = 'Y', '30NORETURNROLLING', --有轉碼
					'30NORETURNNOROLLING') --冇轉碼
			ELSE 
				IIF(ISNULL(sahrl.wHaveRolling, 'N') = 'Y', '30RETURNROLLING', --有轉碼
					'30RETURNNOROLLING') --冇轉碼
			END
		FROM #sMaxDayPassed sdp
		LEFT JOIN #sAgentHaveRollingLst sahrl
			ON sahrl.wAgentCodeIn = sdp.wAgentCodeIn
		LEFT JOIN #sMinDateReturn smdd
			ON smdd.wAgentCodeIn = sdp.wAgentCodeIn
		WHERE 
			ISNULL(sdp.wDayPassed, 0) >= 30		

		------------------------------------------------------------------------------------------------------	
	
		-- 新增Label
		INSERT INTO #LabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount,
		    RecordState
		)
		SELECT DISTINCT
			cll.AgentCodeIn,
            cll.LabelCode,
			-1,
			'I' 
		FROM #ShowLabel sl
		INNER JOIN #CurrLabelList cll
			ON cll.LabelCode = sl.LabelCode
		LEFT JOIN dbo.AgentLabelSnapshot als
			ON als.LabelCode = cll.LabelCode
			AND als.AgentCodeIn = cll.AgentCodeIn
		WHERE 
			sl.RecType = 'IOU'
			AND als.AgentCodeIn IS NULL

		-- Del舊Label
		INSERT INTO #LabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount,
			RecordState
		)
		SELECT 
			als.AgentCodeIn,
            als.LabelCode,
			als.LabelCount,
			'D' 
		FROM #ShowLabel sl
		INNER JOIN dbo.AgentLabelSnapshot als
			ON als.LabelCode = sl.LabelCode
		LEFT JOIN #CurrLabelList cll
			ON cll.LabelCode = als.LabelCode 
			AND cll.AgentCodeIn = als.AgentCodeIn
		WHERE 
			sl.RecType = 'IOU'
			AND (als.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
			AND cll.AgentCodeIn IS NULL
	END
	
	IF @sIsUpdate = 'N'
	BEGIN
		SELECT * FROM #LabelList 
	END
	ELSE IF (SELECT COUNT(ll.AgentCodeIn) FROM #LabelList ll) > 0
	BEGIN
		BEGIN TRY
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			IF (SELECT COUNT(*) FROM #LabelList ll WHERE ll.RecordState = 'D') > 10
			BEGIN
				EXEC spa.WriteErrorLog  99, 99, 'DB', 'ERROR', 'SetAgentLabel_ROLLING',  @pAgentCodeIn,  0, ''
			END

			DECLARE	@sBaseJson		NVARCHAR(MAX),
				@sJson			NVARCHAR(MAX)

			SELECT @sJson = (SELECT * FROM #LabelList FOR JSON AUTO)

			EXEC spa.SetAgentLabelSnapshot 
				@pJson = @sJson,      
                @pBaseJson = @sBaseJson,                 -- nvarchar(max)
                @pMainCompNo = 10,             -- int
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
			--LabelCode係欠M100天, 就call SetAgentLabelSnapshot_Log-------------------------------
			IF (SELECT COUNT(1) FROM #LabelList WHERE LabelCode = 'IOU_OVER100DAYS') > 0 AND @sIsUpdate = 'Y'
			BEGIN
				SET @sXML_Log = '';
				SELECT
					@sXML_Log = (
						SELECT
							AgentCodeIn ,
							LabelCode ,
							@sNow AS CrtTimestamp,
							1000000000 AS UpdBy,
							@sNow AS UpdDT,
							RecordState AS RecStatus FROM #LabelList
							WHERE LabelCode = 'IOU_OVER100DAYS'
						FOR XML RAW('Record'), ROOT('DataSet')
					);


				EXEC spa.SetAgentLabelSnapshot_Log @pXML = @sXML_Log ,                 -- xml
												   @pActionType = 'I' ,            -- char(1)
												   @pMainCompNo = 10 ,             -- int
												   @pTestMode = 0 ,               -- int
												   @pNonceToken = '' ,            -- varchar(64)
												   @pErrCode = @pErrCode OUTPUT , -- int
												   @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;
			END

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN            
                COMMIT;
			END

		END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  10, 10, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
		END CATCH;
	END

	IF object_id('tempdb..#LabelList') IS NOT NULL
		DROP TABLE #LabelList

	IF object_id('tempdb..#CurrLabelList') IS NOT NULL
		DROP TABLE #CurrLabelList

	IF object_id('tempdb..#ShowLabel') IS NOT NULL
		DROP TABLE #ShowLabel

	IF object_id('tempdb..#sAgentHaveRollingLst') IS NOT NULL
		DROP TABLE #sAgentHaveRollingLst

	IF object_id('tempdb..#sMaxDayPassed') IS NOT NULL
		DROP TABLE #sMaxDayPassed

	IF object_id('tempdb..#sMinDateReturn') IS NOT NULL
		DROP TABLE #sMinDateReturn

	IF object_id('tempdb..#tmpDownLineAgent') IS NOT NULL
		DROP TABLE #tmpDownLineAgent	

		
END
GO
