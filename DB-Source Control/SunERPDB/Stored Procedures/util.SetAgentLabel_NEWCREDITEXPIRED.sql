SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetAgentLabel_NEWCREDITEXPIRED] 
	/*
		Gen Agent相關Label 

		LABEL List--
			Select * from LabelSet where SPName = 'SetAgentLabel_NEWCREDITEXPIRED'

			--NEWCREDITEXPIRED

		條件--
			-- 只有第一次批額先會出現

		Trigger table--
			eCreditTran
			mAgentIOU 

		exec [util].[SetAgentLabel_NEWCREDITEXPIRED] '', 'N', 0 ,''


	*/

	@pAgentCodeIn	VARCHAR(14) = '',
	@pIsUpdate		CHAR(1) = 'N',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) = '' OUTPUT
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	DECLARE
		@sAgentCodeIn		VARCHAR(14),
		@sBeginTranCount	INT = 0,		
		@sNow				datetime2(7) = dbo.fnUTC8Now()

	SET @sAgentCodeIn = @pAgentCodeIn 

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

	CREATE TABLE #sFirstCredit (
		wAgentCodeIn	VARCHAR(14),
		wIsNewCredit	CHAR(1)
	)
		
	------------------------------------------------------------------------------------------------------------------------------------
	-- Get相關Label
	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	where SPName = 'SetAgentLabel_NEWCREDITEXPIRED'


	BEGIN
		------------------------------------------------------------------------------------------------------		
		--NEWCREDITEXPIRED

		;WITH cteFirstCredit
		AS (
			SELECT 
				ect.wAgentCodeIn,
				ect.wCreditAmt,
				ect.wCreateDate
			FROM RollsMary.dbo.eCreditTran ect
			INNER JOIN RollsMary.dbo.mAgentExt mae
			ON ect.wAgentCodeIn = mae.wAgentCodeIn
			WHERE 
				mae.wCreditBlackList = 'N'
				AND ect.wCreditAmt > 0
				AND (ect.wAgentCodeIn = @sAgentCodeIn or @sAgentCodeIn = '')
			GROUP BY 
				ect.wAgentCodeIn,
				ect.wCreditAmt,
				ect.wCreateDate
		)

		INSERT INTO #sFirstCredit ( wAgentCodeIn, wIsNewCredit )
		SELECT 
			wAgentCodeIn, 
			CASE WHEN COUNT(*) = 1 THEN 'Y' ELSE 'N' END
		FROM cteFirstCredit
		GROUP BY wAgentCodeIn

		;WITH cteIOUExpired AS (
			SELECT 
				eit.wAgentCodeIn,
				eit.wCurDateTime AS wFirstIOU,
				eit.wStatus AS wFirstIOUStatus,
				CASE WHEN eit.wStatus = 'O'
						AND (DATEDIFF(DAY, ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime), @sNow) - ISNULL(eit.wCreditDay, 0) + 1
							) > 0 THEN 'Y' ELSE 'N' END AS wFirstIOUOverDue
			FROM Rollsmary.dbo.eIOUTran eit WITH (nolock) 
			INNER JOIN #sFirstCredit sfc
				ON sfc.wAgentCodeIn = eit.wAgentCodeIn
			WHERE sfc.wIsNewCredit = 'Y'
				
			UNION ALL 

			SELECT 
				eit.wAgentCodeIn,
				eit.wCurDateTime AS wFirstIOU,
				eit.wStatus AS wFirstIOUStatus,
				CASE WHEN eit.wStatus = 'O'
						AND (DATEDIFF(DAY, ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime), @sNow) - ISNULL(eit.wCreditDay, 0) + 1
							) > 0 THEN 'Y' ELSE 'N' END AS wFirstIOUOverDue
			FROM Rollsmary.dbo.eSpecialIOUTran eit WITH (nolock) 
			INNER JOIN #sFirstCredit sfc
				ON sfc.wAgentCodeIn = eit.wAgentCodeIn
			WHERE sfc.wIsNewCredit = 'Y'
		),
		cteFirstIOULst AS (
			SELECT 
				ci.wAgentCodeIn,
				MIN(ci.wFirstIOU) AS wFirstIOU
			FROM cteIOUExpired ci
			GROUP BY
				ci.wAgentCodeIn
		)	
		INSERT INTO #CurrLabelList 
		( 
			AgentCodeIn ,
			LabelCode
		)
		SELECT 
			DISTINCT
			cie.wAgentCodeIn, 
			'NEWCREDITEXPIRED'
		FROM cteIOUExpired cie
		INNER JOIN cteFirstIOULst cf
			ON cf.wAgentCodeIn = cie.wAgentCodeIn
			AND cf.wFirstIOU = cie.wFirstIOU
		WHERE 				
			cie.wFirstIOUStatus = 'O' 
			AND cie.wFirstIOUOverDue = 'Y'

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
			als.AgentCodeIn IS NULL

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
			(als.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
			AND cll.AgentCodeIn IS NULL
	END
	

	IF @pIsUpdate = 'N'
	BEGIN
		SELECT * FROM #LabelList 
	END
	ELSE IF (SELECT COUNT(ll.AgentCodeIn) FROM #LabelList ll) > 0
	BEGIN
		BEGIN TRY
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			DECLARE @sJson				NVARCHAR(MAX),
					@sBaseJson			NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}'

			SELECT @sJson = (SELECT * FROM #LabelList FOR JSON AUTO)

			EXEC spa.SetAgentLabelSnapshot 
				@pJson = @sJson,      
                @pBaseJson = @sBaseJson,                 -- nvarchar(max)
                @pMainCompNo = 10,             -- int
                @pErrCode = @pErrCode OUTPUT, -- int
                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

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

	IF object_id('tempdb..#sFirstCredit') IS NOT NULL
		DROP TABLE #sFirstCredit


END







GO
