SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSunppl_AuditLog]

	/*
	DECLARE 
		@pErrCode INT,
        @pErrMsg NVARCHAR(200);
	EXEC spa.SetSunppl_AuditLog 
				@pDateFrom		 = '2020-12-02',
				@pDateTo		 = '2021-01-02',
				@pPreview		 = 'Y',
				@pErrCode		 = @pErrCode OUTPUT,
				@pErrMsg		 = @pErrMsg	OUTPUT


	--*/
	@pDateFrom		DATE,
	@pDateTo		DATE,
    @pPreview		CHAR(1),
	@pErrCode		INT = 0			OUTPUT,
	@pErrMsg		NVARCHAR(200)	OUTPUT
AS
BEGIN
	
	SET NOCOUNT ON;
	--DECLARE
	--@pDateFrom	DATE  = '2021-01-05',
	--@pDateTo		DATE = '2021-01-07',
	--@pPreview		CHAR(1) = 'N',
	--@pErrCode		INT = 0			,
	--@pErrMsg		NVARCHAR(200)	

	DECLARE
	@sCount			INT,
	@sRowNum		INT 

	--  02/02/2021 : @sToday 轉做尋日
	DECLARE @sToday DATE = GETDATE();
	DECLARE 
	@sYesterday DATE = DATEADD(day, -1, @sToday),
	@sLoopStart INT = 0

	SELECT @pErrCode = 0, @pErrMsg = '';
	-- added on 02/02/2021 : 加日期 PARAM Checking
	IF (@pDateFrom >= @sToday OR @pDateTo >= @sToday )
	BEGIN
		SET @pErrCode = 1;
		SET @pErrMsg = N'日期欄位(@pDateFrom/@pDateTo) 不能填今天';
		
		RAISERROR (@pErrMsg, 16, 1);
	END

	

	SELECT @pDateFrom = @sYesterday
	WHERE @pDateFrom IS NULL

	SELECT @pDateTo = @sYesterday
	WHERE @pDateTo IS NULL

	IF (@pDateFrom > @pDateTo)
	BEGIN
		SET @pErrCode = 2;
		SET @pErrMsg = N'日期欄位 @pDateFrom('+ CAST(@pDateFrom AS NVARCHAR(10)) + N') 不能大於 @pDateTo (' + CAST(@pDateTo AS NVARCHAR(10)) + N')';
		
		RAISERROR (@pErrMsg, 16, 1);
	END

	-- add on 02/02/2021 : 3. @pPreview null/empty, 俾返N佢
	SELECT @pPreview = 'N'
	WHERE (@pPreview IS NULL OR @pPreview = '')

	SET @pDateTo = DATEADD(DAY, 1, @pDateTo)


	

	CREATE TABLE #sTmpEnquiryMapping (
		OperateName			VARCHAR(200), 
		FunctionCode		VARCHAR(40), 
		ActionType			VARCHAR(15), 
		JsonCol				NVARCHAR(MAX), 
		ColStr				NVARCHAR(MAX),
		InsertColStr		VARCHAR(MAX)
	)

	CREATE TABLE #sTmpSunpplUserEnquiryLog (
		RowNum				BIGINT IDENTITY(1,1) ,
		RefRowID			BIGINT, 
		UsrRid				BIGINT, 
		AgentCodeIn			VARCHAR(14), 
		OperateName			VARCHAR(200), 
		FunctionCode		VARCHAR(40), 
		FunctionCodeDisplay NVARCHAR(50), 
		ActionType			VARCHAR(15),
		CurDateTime			DATETIME2(7),
		FunctionCodeFmLog	VARCHAR(40)
	)

	CREATE TABLE #sTmpSunpplEnquiryLog (
		RowID				BIGINT, 
		UsrRid				BIGINT,
		CurDateTime			DATETIME2(7),
		OperateName			VARCHAR(200), 
		Params				NVARCHAR(MAX),
		FunctionCode		VARCHAR(40),
		ActionType			VARCHAR(15)
	)

	CREATE TABLE #sJsonData (
		RowNum				BIGINT IDENTITY(1,1),
		AgentCodeIn			VARCHAR(14),
		RowID				BIGINT,
		FunctionCodeFmLog	VARCHAR(40),
		RollTranNo			VARCHAR(14) -- for SetProcessMDContactNotesV2
	)




	INSERT INTO #sTmpEnquiryMapping
	(
	    OperateName,
	    FunctionCode,
	    ActionType,
	    JsonCol,
	    ColStr,
		InsertColStr
	)
	SELECT 
        sfem.OperateName,
        sfem.FunctionCode,
        sfem.ActionType,
        sfem.JsonCol,
        sfem.ColStr,
		sfem.InsertColStr
	FROM SUNERP.dbo.SunpplFuncEnquiryMapping sfem
	WHERE sfem.IsMain = 'Y' 
	
	INSERT INTO #sTmpSunpplEnquiryLog
	(
	    RowID,
	    UsrRid,
	    CurDateTime,
	    OperateName,
	    Params,
	    FunctionCode, 
	    ActionType
	)
	SELECT 
		sel.RowID,
		sel.UsrRid,
		sel.wCurDateTime,
		sel.wOperateName,
		sel.wParams,
		stem.FunctionCode,
		stem.ActionType
	FROM SUNERP_Log.dbo.SunpplEnquiryLog sel
	INNER JOIN #sTmpEnquiryMapping stem
		ON sel.wOperateName = stem.OperateName
		WHERE sel.wCurDateTime >= @pDateFrom
		AND sel.wCurDateTime < @pDateTo

	DECLARE 
		@SQL					NVARCHAR(MAX),
		@sOperateName			VARCHAR(200), 
		@sFunctionCode			VARCHAR(40), 
		@sActionType			VARCHAR(15), 
		@sJsonCol				NVARCHAR(MAX), 
		@sColStr				NVARCHAR(MAX),
		@sInsertColStr			VARCHAR(MAX),
		@sSeqNo					INT,-- for SetProcessMDContactNotesV2

		@fRowID					BIGINT, 
		@fUsrRid				BIGINT,
		@fCurDateTime			DATETIME2(7),
		@fOperateName			VARCHAR(200), 
		@fParams				NVARCHAR(MAX),
		@fFunctionCode			VARCHAR(40),
		@fFunctionCodeDisplay	NVARCHAR(50),
		@fActionType			VARCHAR(15),

		@jAgentCodeIn			VARCHAR(14) = '',
		@jRowID					BIGINT = 0,
		@jFunctionCodeFmLog		VARCHAR(40) = '',--for (SetProcessMDContactNotesV2, SetGrpAdviceAndReq)
		@jRollTranNo			VARCHAR(14) -- for SetProcessMDContactNotesV2

	DECLARE logdk_cursor CURSOR FOR
		SELECT
			stem.OperateName,
            stem.FunctionCode,
            stem.ActionType,
            stem.JsonCol,
            stem.ColStr,
			stem.InsertColStr
		FROM #sTmpEnquiryMapping stem		
	OPEN logdk_cursor;
	FETCH NEXT FROM logdk_cursor INTO @sOperateName, @sFunctionCode, @sActionType, @sJsonCol, @sColStr, @sInsertColStr
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE enqdk_cursor CURSOR FOR
			SELECT
				stsel.RowID,
                stsel.UsrRid,
				stsel.CurDateTime,
                stsel.OperateName,
                stsel.Params,
                stsel.FunctionCode,
                stsel.ActionType
			FROM #sTmpSunpplEnquiryLog stsel
			WHERE
				stsel.OperateName = @sOperateName
				AND stsel.FunctionCode = @sFunctionCode
				AND stsel.ActionType = @sActionType
			ORDER BY
				stsel.CurDateTime
		OPEN enqdk_cursor;
		FETCH NEXT FROM enqdk_cursor INTO @fRowID, @fUsrRid, @fCurDateTime, @fOperateName, @fParams, @fFunctionCode, @fActionType
		WHILE @@FETCH_STATUS = 0
		BEGIN
			TRUNCATE TABLE #sJsonData
			SET @jAgentCodeIn = ''
			SET @jRowID = 0
			SET @fFunctionCodeDisplay = ''
			SET @jFunctionCodeFmLog = ''
			SET @jRollTranNo = ''

			--SELECT @sInsertColStr, @sColStr, @sJsonCol, @fParams
			IF @sInsertColStr != '' BEGIN
			SET @SQL = 'Insert into #sJsonData(' + @sInsertColStr + ') SELECT ' + @sColStr + ' FROM OPENJSON(@pJsonOrg) with ' + @sJsonCol
			EXEC sp_executesql @SQL,N'@pJsonOrg NVARCHAR(MAX)', @fParams
			END
			
			
			SET @sCount = 0
			SET @sRowNum = 1
			SELECT @sCount = COUNT(1) FROM #sJsonData
			
			InsertDataAgain:
				SELECT @jAgentCodeIn = AgentCodeIn, @jRowID = ISNULL(RowID, 0),  @jFunctionCodeFmLog = FunctionCodeFmLog, @jRollTranNo = RollTranNo FROM #sJsonData
				WHERE RowNum = @sRowNum
	

				--update @jRowID
				IF @fOperateName = '/sunMD.sunMDService/SetProcessMDContactNotesV2' BEGIN
				SET @sSeqNo = 0
					SELECT TOP 1 @sSeqNo = emcnh.wSeqNo FROM Rollsmary.dbo.eMDContactNotesHist AS emcnh
					WHERE emcnh.wRollTranNo = @jRollTranNo
					AND emcnh.wUpdDt > @fCurDateTime
			
					SELECT @jRowID = CASE WHEN COUNT(1) < 1 THEN 0 ELSE emcnh.wMDContactNotesRid END FROM Rollsmary.dbo.eMDContactNotesHist AS emcnh
					WHERE emcnh.wRollTranNo = @jRollTranNo
					AND emcnh.wSeqNo < @sSeqNo
					AND ((@jFunctionCodeFmLog = 'SUNPPL_CONTACT' AND emcnh.wFollowBy != 0)
					OR (@jFunctionCodeFmLog = 'SUNPPL_MDCONTACT' AND emcnh.wOnSiteContactBy != 0)
					)
					GROUP BY emcnh.wMDContactNotesRid
					
				
				END
				
				IF (@jRowID = 0 AND @fActionType = 'UPDATE') OR (@jRowID > 0 AND @fActionType = 'INSERT') 
				BEGIN	
					FETCH NEXT FROM enqdk_cursor INTO @fRowID, @fUsrRid, @fCurDateTime, @fOperateName, @fParams, @fFunctionCode, @fActionType
					CONTINUE;		
				END
		
				SELECT @fFunctionCodeDisplay = mf.wDesc FROM RollsMary.dbo.mFunction mf
				WHERE mf.wFunctionCd = @fFunctionCode AND mf.wActionType = @fActionType
				AND mf.wStatus = 'A'
		
		
				INSERT INTO #sTmpSunpplUserEnquiryLog
				(
					RefRowID, UsrRid, AgentCodeIn, OperateName, FunctionCode, FunctionCodeDisplay, ActionType, CurDateTime, FunctionCodeFmLog
				)
				SELECT @fRowID, @fUsrRid, @jAgentCodeIn, @fOperateName, @fFunctionCode, @fFunctionCodeDisplay, @fActionType, @fCurDateTime, @jFunctionCodeFmLog

				IF @sCount > @sRowNum
				BEGIN
				SET @sRowNum = @sRowNum + 1
				GOTO InsertDataAgain;
				END
		

				FETCH NEXT FROM enqdk_cursor INTO @fRowID, @fUsrRid, @fCurDateTime, @fOperateName, @fParams, @fFunctionCode, @fActionType
			END
			CLOSE enqdk_cursor;		
			DEALLOCATE enqdk_cursor;

			--------
			FETCH NEXT FROM logdk_cursor INTO @sOperateName, @sFunctionCode, @sActionType, @sJsonCol, @sColStr, @sInsertColStr
		END
		CLOSE logdk_cursor;
		DEALLOCATE logdk_cursor;

	--delete unused functionCode	

	DELETE #sTmpSunpplUserEnquiryLog
	WHERE OperateName IN (
	'/sc.scService/SetGrpAdviceAndReq',
	'/sunMD.sunMDService/SetProcessMDContactNotesV2')
	AND FunctionCode != FunctionCodeFmLog

	IF @pPreview = 'N' BEGIN

	--SELECT sel.RowID FROM dbo.SunpplUserEnquiryLog sel
	--INNER JOIN #sTmpSunpplUserEnquiryLog AS stsuel
	--ON sel.RefRowID = stsuel.RefRowID

	DELETE sel 
	FROM dbo.SunpplUserEnquiryLog sel
	INNER JOIN #sTmpSunpplUserEnquiryLog AS stsuel
	ON sel.RefRowID = stsuel.RefRowID

	INSERT INTO dbo.SunpplUserEnquiryLog
	(
	    RefRowID,
	    UsrRid,
	    AgentCodeIn,
	    OperateName,
	    FunctionCode,
	    FunctionCodeDisplay,
	    ActionType,
	    CurDateTime
	)
	SELECT 
           RefRowID,
           ISNULL(UsrRid,0),
           ISNULL(AgentCodeIn, ''),
           OperateName,
           FunctionCode,
           FunctionCodeDisplay,
           ActionType,
           CurDateTime
           FROM #sTmpSunpplUserEnquiryLog
		   ORDER BY CurDateTime
	END
	
	
	SELECT 
           RefRowID,
           ISNULL(UsrRid,0) AS UsrRid,
           ISNULL(AgentCodeIn, '') AS AgentCodeIn,
           OperateName,
           FunctionCode,
           FunctionCodeDisplay,
           ActionType,
           CurDateTime
		   FROM #sTmpSunpplUserEnquiryLog
		   ORDER BY CurDateTime desc
	

	IF OBJECT_ID('tempdb..#sTmpEnquiryMapping') IS NOT NULL
		DROP TABLE #sTmpEnquiryMapping
	IF OBJECT_ID('tempdb..#sTmpSunpplEnquiryLog') IS NOT NULL
		DROP TABLE #sTmpSunpplEnquiryLog
	IF OBJECT_ID('tempdb..#sTmpSunpplUserEnquiryLog') IS NOT NULL
		DROP TABLE #sTmpSunpplUserEnquiryLog
	IF OBJECT_ID('tempdb..#sJsonData') IS NOT NULL
		DROP TABLE #sJsonData

		
END 
GO
