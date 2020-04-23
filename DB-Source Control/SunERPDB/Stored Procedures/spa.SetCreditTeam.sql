SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditTeam]
/*
	Description:
	************
	This SP is used to insert or update dbo.CreditTeam

	Remarks: 
	********


	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE 
		@sBeginTranCount		INT = 0,
		@sThisTableName			VARCHAR(50) = 'CreditTeam', -- For RowID
		@sRowID					BIGINT = 0,
		@sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64), -- added on 28/08/2019
		@sMatchedTeamName		NVARCHAR(100) = N'',
		@sUsrSMSTel_XML			XML;

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetCreditTeam TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CrtTimestamp		DATETIME2(7),
		RecStatus			CHAR(1),
		TeamName			NVARCHAR(100),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
		GroupID				VARCHAR(20),
		RecordState			VARCHAR(1)
	);

	-- insert baseJson and Json into temp tables 

	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken
	)
	SELECT
		TestMode,
		NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END


	INSERT INTO @vDataSet_SetCreditTeam
	(
	    RowID,
		CrtTimestamp,
		RecStatus,
		TeamName,
	    UpdBy,
	    UpdDT,
		GroupID,
	    RecordState
	)
	SELECT
		RowID,
		CrtTimestamp,
		RecStatus,
		TeamName,
	    UpdBy,
	    UpdDT,
		GroupID,
	    RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID				BIGINT			'$.RowID',
		CrtTimestamp		DATETIME2(7)	'$.CrtTimestamp',
		RecStatus			CHAR(1)			'$.RecStatus',
		TeamName			NVARCHAR(100)	'$.TeamName',
		UpdBy				BIGINT			'$.UpdBy',
		UpdDT				DATETIME2(7)	'$.UpdDT',
		GroupID				VARCHAR(20)		'$.GroupID',
		RecordState			VARCHAR(1)		'$.RecordState'
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCreditTeam))
		BEGIN
			SET @sUsrSMSTel_XML = NULL

			IF (SELECT RecordState FROM @vDataSet_SetCreditTeam WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					
				INSERT INTO dbo.CreditTeam
				(
					RowID,
					CrtTimestamp,
					RecStatus,
					TeamName,
					UpdBy,
					UpdDT,
					GroupID
				)
				SELECT
					@sRowID,
					@sUpdDt AS CrtTimestamp,
					RecStatus,
					TeamName,
					UpdBy,
					@sUpdDt AS UpdDT,						
					ISNULL(GroupID, '')
				FROM
					@vDataSet_SetCreditTeam
				WHERE 
					wRowNum = @sLoopStart

				UPDATE @vDataSet_SetCreditTeam SET RowID = @sRowID WHERE wRowNum = @sLoopStart

			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditTeam where wRowNum = @sLoopStart) = 'U' BEGIN						

					
				UPDATE 
					ct
				SET
					TeamName = tmp.TeamName,
					UpdBy = tmp.UpdBy, 
					UpdDt = @sUpdDt,
					GroupID = ISNULL(tmp.GroupID, ct.GroupID)
				FROM dbo.CreditTeam ct
				INNER JOIN @vDataSet_SetCreditTeam tmp 
					ON tmp.wRowNum = @sLoopStart 
					AND tmp.RowID = ct.RowID


			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditTeam where wRowNum = @sLoopStart) = 'D' BEGIN
						
				-- checking: del team check佢重有無member, 有就唔俾 delete
				SELECT 
				@sMatchedTeamName = ct.TeamName
				FROM 
				@vDataSet_SetCreditTeam vdssct
				INNER JOIN dbo.CreditTeam ct ON vdssct.RowID = ct.RowID
				IF(
					SELECT 
					COUNT(ctm.RowID)
					FROM dbo.CreditTeamMember ctm
					INNER JOIN @vDataSet_SetCreditTeam tmp
					ON tmp.RowID = ctm.TeamRID
					WHERE
					ctm.RecStatus = 'A'
				) > 0 
				BEGIN
				SET @pErrCode = 1;
					RAISERROR (N'此跟進組別( %s )尚有成員, 因此不能被刪除', 16, 1, @sMatchedTeamName);
				END
															
				UPDATE 
					ct
				SET
					RecStatus = 'T',
					UpdBy = tmp.UpdBy, 
					UpdDt = @sUpdDt
				FROM dbo.CreditTeam ct
				INNER JOIN @vDataSet_SetCreditTeam tmp 
					ON tmp.wRowNum = @sLoopStart 
					AND tmp.RowID = ct.RowID
			END

			SET @sUsrSMSTel_XML = (
				SELECT 
					CASE WHEN vdssct.RecordState = 'I' THEN 0 ELSE ISNULL(ust.RowID, 0) END AS RowID,                
					'FOLLOW' AS FlowType,
					'' AS UserLineGrp,
					'' AS DialCode,
					vdssct.GroupID AS Tel,
					'' AS SMSGrp,                
					0 AS Seq,                
					'N' AS SunBinding,                
					'CreditTeam' AS RefTable,
					vdssct.RowID AS RefRID,
					5 AS RecipientType,
					CASE WHEN vdssct.RecordState = 'I' OR ISNULL(ust.RowID, 0) = 0 THEN 'I' ELSE 
						CASE WHEN vdssct.GroupID = '' THEN 'D' ELSE vdssct.RecordState END END RecordState,
					'N' AS IsHoldable 
				FROM @vDataSet_SetCreditTeam vdssct
				LEFT JOIN dbo.UsrSMSTel ust
					ON ust.RefRID = vdssct.RowID
					AND ust.RefTable = 'CreditTeam'
				WHERE 
					vdssct.wRowNum = @sLoopStart
					AND 
						(
							(vdssct.RecordState = 'I' AND vdssct.GroupID <> '')
							OR vdssct.RecordState IN ('U', 'D'))
				FOR XML RAW('Record'), ROOT('DataSet'))

			EXEC [spa].[SetUsrSMSTel] @pXML = @sUsrSMSTel_XML,                 -- xml
                          @pMainCompNo = 10,             -- int
                          @pNonceToken = '',            -- varchar(64)
                          @pErrCode = @pErrCode OUTPUT, -- int
                          @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
                          @pRtnTable = 'N'               -- char(1)
				
			IF @pErrCode > 0 BEGIN      
				RAISERROR (@pErrMsg, 16, 1);
			END

			Set @sLoopStart = @sLoopStart + 1

		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCreditTeam
		END

	   IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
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
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH



END
GO
