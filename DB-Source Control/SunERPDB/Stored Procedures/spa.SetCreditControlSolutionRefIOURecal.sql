SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditControlSolutionRefIOURecal]
/*
	Description:
	************
	有錯數果時 , 人手 CALL
	RECAL返佢有咩M單, update返個table

	Remarks: 
	********
	可睇 一個AGENT /成個TABLE RECAL 
	
	Example Execution:
	******************
	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200);
	EXEC [spa].SetCreditControlSolutionRefIOURecal @pAgentCodeIn = '',            -- varchar(14)
													@pIsUpdate = 'N',
					                                @pErrCode = @pErrCode OUTPUT, -- int
					                                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	*/
    @pAgentCodeIn	VARCHAR(14) = '',
	@pIsUpdate		CHAR(1),
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
    SET NOCOUNT ON;

	/*
		0.1 Declare Variables
		0.2 Declare Tables

		1.1 拎現有的Solution 
		1.2 拎 mAgentIOU
		1.3 compare old records in dbo.CreditControlSolutionRefIOU
		1.4 call spa.SetCreditControlSolutionRefIOU

	*/

	/*
	DECLARE @sResult TABLE
	(
		RowID		BIGINT,
		SolutionRID BIGINT,
		IOURefNo	VARCHAR(15),
		RecordState	VARCHAR(1)
	)
	*/

	-- 0.1 Declare Variables
	DECLARE
	@sBeginTranCount			INT = 0,
	@sMainCompNo				INT = 99, -- set 死
	@sJson						NVARCHAR(MAX),
	@sBaseJson					NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}';


	-- 0.2 Declare Tables
	CREATE TABLE #sCurrentSolution(
		SolutionRID BIGINT,
		AgentCodeIn VARCHAR(14),
		StartDate DATE
	)


	CREATE TABLE #sAgent_IOU(
		RowID				BIGINT,	
		AgentCodeIn			VARCHAR(14),
		RefNo				VARCHAR(15)
	)

	CREATE TABLE #sCreditRefIOUUpdateList(
		RowID		BIGINT,
		SolutionRID BIGINT,
		IOURefNo	VARCHAR(15),
		RecordState	VARCHAR(1)				
	)



	-- 1.1 拎現有的Solution 
	INSERT INTO #sCurrentSolution
	(
	    SolutionRID,
	    AgentCodeIn,
		StartDate
	)
	SELECT
		ccs.RowID AS SolutionRID,
		ccs.AgentCodeIn,
		ccs.StartDate
	FROM dbo.CreditControlSolution ccs
	WHERE 
	( @pAgentCodeIn = '' OR ccs.AgentCodeIn = @pAgentCodeIn)
	AND 
	ccs.RecStatus = 'A'


	-- 1.2 拎 mAgentIOU 於方案成立前借的未還清MARKER

	INSERT INTO #sAgent_IOU
		(	
			RowID,
			AgentCodeIn,
			RefNo
			   
		)
		SELECT DISTINCT
		scs.SolutionRID AS RowID,
		scs.AgentCodeIn,	
		mai.wRefNo
			
	FROM RollsMary.dbo.mAgentIOU mai WITH (NOLOCK)
	INNER JOIN #sCurrentSolution scs
		ON scs.AgentCodeIn = mai.wAgentCodeIn
		AND DATEADD(DAY, mai.wCreditDay, mai.wCheckOutDateTime) <= scs.StartDate
	WHERE 
		mai.wMType IN ('IOU', 'Y', 'F')
		AND mai.wOutstanding - mai.wFreezeAmt > 0 


	
	-- 1.3 compare old records in dbo.CreditControlSolutionRefIOU

	;WITH cteOldRefIOU AS (
		SELECT 
		ROW_NUMBER() OVER (PARTITION BY ccsr.SolutionRID, ccsr.IOURefNo ORDER BY RowID DESC) AS RowNum,
 		ccsr.RowID,
		ccsr.IOURefNo, 
		ccsr.SolutionRID
		FROM dbo.CreditControlSolutionRefIOU ccsr
		INNER JOIN #sCurrentSolution scs
		ON scs.SolutionRID = ccsr.SolutionRID
	)
	
	INSERT INTO #sCreditRefIOUUpdateList
	(
		RowID,
		SolutionRID,
		IOURefNo,
		RecordState
	)
	-- delete any duplicate
	SELECT
		cor.RowID,
		cor.SolutionRID,
        cor.IOURefNo,                  
		'D'
	FROM cteOldRefIOU cor
	WHERE cor.RowNum <> 1
	UNION ALL
	SELECT
		cor.RowID,
		cor.SolutionRID,
        cor.IOURefNo,                  
		'D'
	FROM cteOldRefIOU cor
	LEFT JOIN #sAgent_IOU sa
		ON cor.IOURefNo = sa.RefNo AND cor.RowNum = 1
	WHERE 
	sa.RefNo IS NULL
	UNION ALL
	SELECT
		0,
		scs.SolutionRID AS RowID,
        sa.RefNo,
        'I'
	FROM #sAgent_IOU sa
	INNER JOIN #sCurrentSolution scs
		ON sa.AgentCodeIn = scs.AgentCodeIn
	LEFT JOIN cteOldRefIOU cor
		ON cor.IOURefNo = sa.RefNo AND cor.RowNum = 1
	WHERE 
	cor.IOURefNo IS NULL



	
	--  1.4 call spa.SetCreditControlSolutionRefIOU
	IF @pIsUpdate = 'Y'
	BEGIN

		SET @sBeginTranCount = @@trancount;
		SELECT @pErrCode = 0, @pErrMsg = '';
		BEGIN TRY
			-- Try to make the transaction scope as small as possible to reduce locking
			IF @sBeginTranCount = 0 BEGIN
        		BEGIN TRAN
			END

			SET @sJson = ''
				SELECT @sJson = (SELECT 
								RowID,
								SolutionRID ,
								IOURefNo,
								RecordState
								FROM #sCreditRefIOUUpdateList
								FOR JSON PATH, INCLUDE_NULL_VALUES)
		
			IF @sJson IS NOT NULL 
			BEGIN
				EXEC spa.SetCreditControlSolutionRefIOU @pBaseJson = @sBaseJson, -- nvarchar(max)
												@pJson = @sJson,                 -- nvarchar(max)
												@pMainCompNo = @sMainCompNo,             -- int
												@pIsReturnRID = 'N',           -- char(1)
												@pErrCode = @pErrCode OUTPUT, -- int
												@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
					IF @pErrCode > 0
					BEGIN
						RAISERROR(@pErrMsg, 16, 1);
					END;	

			END


		 IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				-- test Mode REMOVED
				--IF @sTestMode = 1
				--	ROLLBACK;
				--ELSE
				COMMIT;
				
			
			END
		END TRY
		BEGIN CATCH
			  DECLARE @sErrorNum INT ,
					@sCatchErrorMessage NVARCHAR(4000) ,
					@xstate INT ,
					@sProcedureName VARCHAR(100) ,
					@sRtnCodeLog INT ,
					@sErrMessageLog NVARCHAR(4000),
					@sErrorMessage		NVARCHAR(4000);
        
				SET @sErrorNum = ERROR_NUMBER();
				SET @sCatchErrorMessage = ERROR_MESSAGE();
				SET @xstate = XACT_STATE();
				SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
			IF ISNULL(@pErrCode, 0) = 0 BEGIN
        		SET @pErrCode = 999;
			END
			SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
			IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
			--SELECT @pErrMsg
			PRINT @pErrMsg
			IF @sBeginTranCount = 0 BEGIN
				IF @xstate <> 0
				ROLLBACK;
			        
			-- Write Log
  			EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
			END
			ELSE
					THROW
		END CATCH

	END	


	SELECT
	RowID,
    SolutionRID,
    IOURefNo,
    RecordState
	FROM #sCreditRefIOUUpdateList

	------
	IF OBJECT_ID('tempdb..#sCurrentSolution') IS NOT NULL
		DROP TABLE #sCurrentSolution;

	IF OBJECT_ID('tempdb..#sAgent_IOU') IS NOT NULL
        DROP TABLE #sAgent_IOU;
	

	IF OBJECT_ID('tempdb..#sCreditRefIOUUpdateList') IS NOT NULL
        DROP TABLE #sCreditRefIOUUpdateList;

END
GO
