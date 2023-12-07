SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SetAgentLabel_Credit] 
	/*

		Gen Agent相關Label 

		LABEL List--
			Select * from LabelSet where SPName = 'SetAgentLabel_CREDIT'

			--批額到期：CREDITEXPIRE
			--減M：REDUCEM

		Trigger table--
			eCreditTran
			mAgent

		exec  [util].[SetAgentLabel_CREDIT] '', 'N', 0 ,''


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
		@sJson				NVARCHAR(MAX),
		@sBaseJson			NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}';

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

	CREATE TABLE #sAgentData (
		AgentCodeIn				VARCHAR(14),
		---- Agent Data -----
		IsDirectCreditAcc		CHAR(1),	-- 直接授信 for 批額到期
		CreditBlackList		CHAR(1) -- baddept for 減M 

	)

	-- Get相關Label
	INSERT INTO #ShowLabel
	(
	    LabelCode,
		RecType
	)
	SELECT ls.LabelCode, ls.RecType FROM dbo.LabelSet ls
	WHERE ls.SPName = 'SetAgentLabel_CREDIT'

	BEGIN 

	-- Get 相關Agent Data	
	INSERT INTO #sAgentData
	(
	    AgentCodeIn,
		-- mAgent
	    IsDirectCreditAcc,
		-- mAgentExt
		CreditBlackList -- BADDEBT flag for REDUCEM label
	)
	SELECT 
		ma.wAgentCodeIn AS AgentCodeIn,
		ISNULL(ma.wIsDirectCreditAcc, 'N') AS IsDirectCreditAcc,
		ISNULL(mae.wCreditBlackList, 'N') AS CreditBlackList
	FROM RollsMary.dbo.mAgent ma
	INNER JOIN RollsMary.dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	WHERE 
		ma.wType IN ('AGENT', 'STORE')
		AND ma.wStatus IN ('A', 'I')
		AND (ma.wAgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
		

	-----------------------------------------------
		-- Get現有Label

		-- 批額到期
		DECLARE @sCreditExpire VARCHAR(1) = '';
		DECLARE @sExpiryDay INT;
		SELECT  @sExpiryDay = CAST(wValue AS INT) FROM RollsMary.dbo.mSysTable WITH (nolock) WHERE wItemCode = 'DIRECTCREDITEXPIRYDAY' AND wType = 'SYS';
		
		;with cteCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCurDateTime, wStatus, wCreditExpiryDate FROM RollsMary.dbo.eCreditTran AS ect WITH (nolock)
			INNER JOIN #sAgentData sad ON ect.wAgentCodeIn = sad.AgentCodeIn
			WHERE sad.IsDirectCreditAcc = 'Y'
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurDateTime, wStatus, wCreditExpiryDate FROM RollsMary.arch.vwCreditTran AS vct WITH (nolock)
			INNER JOIN #sAgentData sad ON vct.wAgentCodeIn = sad.AgentCodeIn
			WHERE sad.IsDirectCreditAcc = 'Y'
		), cteLastCredit as (
			SELECT 
				(ROW_NUMBER() OVER(PARTITION BY ec.wAgentCodeIn ORDER BY ec.wAgentCodeIn ASC)) AS wRID,				
				ec.wAgentCodeIn,			
				max(ec.wCurDateTime) as wCurDateTime
			FROM 
				cteCreditTran ec with (nolock)
			WHERE 
				ec.wStatus = 'O'
			group by 
				ec.wAgentCodeIn
		),cteCredit as (
			SELECT 
				ec.wAgentCodeIn
				,wCreditExpire = CASE WHEN DATEDIFF(DAY, ISNULL(ec.wCreditExpiryDate, DATEADD(DAY, @sExpiryDay, ec.wCurDateTime)), CONVERT(DATE, dbo.fnUTC8Now())) > 0 THEN 'Y' ELSE 'N' END
			FROM 
				cteCreditTran ec with (nolock)
			INNER JOIN 
				cteLastCredit cr WITH (nolock) ON cr.wAgentCodeIn = ec.wAgentCodeIn and ec.wCurDateTime=cr.wCurDateTime and cr.wRID=1
		)
		INSERT INTO #CurrLabelList
		(
			AgentCodeIn,
			LabelCode
		)
		SELECT 
			DISTINCT
			cc.wAgentCodeIn AS AgentCodeIn,
			'CREDITEXPIRE' AS LabelCode
		FROM cteCredit cc
		WHERE cc.wCreditExpire = 'Y'


		-- 減M
		;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wStatus, wCreditAmtDiff, wCreditCapitalAmtDiff 
			FROM RollsMary.dbo.eCreditTran AS ect WITH (nolock)
			INNER JOIN #sAgentData sad ON ect.wAgentCodeIn = sad.AgentCodeIn
			WHERE
				sad.IsDirectCreditAcc = 'Y' 
				AND sad.CreditBlackList = 'N'
				AND ect.wStatus = 'O'
		)
		INSERT INTO #CurrLabelList
		(
			AgentCodeIn,
			LabelCode
		)
		SELECT DISTINCT
			acc.wAgentCodeIn AS AgentCodeIn,
			'REDUCEM' AS LabelCode
		FROM cteAllCreditTran acc
		WHERE
			acc.wCreditAmtDiff < 0 
			OR acc.wCreditCapitalAmtDiff < 0


	-----------------------------------------------
		-- 新增Label
		INSERT INTO #LabelList
		(
		    AgentCodeIn,
		    LabelCode,
			LabelCount,
		    RecordState
		)
		SELECT 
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
			sl.RecType = 'CREDIT'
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
			sl.RecType = 'CREDIT'
			AND (als.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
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

	IF object_id('tempdb..#sAgentData') IS NOT NULL
		DROP TABLE #sAgentData
END

GO
