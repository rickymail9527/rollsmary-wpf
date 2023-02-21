SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditTeamMember]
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
	@sThisTableName			VARCHAR(50) = 'CreditTeamMember', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64), -- added on 28/08/2019
	@sMatchedTeamName NVARCHAR(100) = N'';  -- added on 07/11/2019


	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetCreditTeamMember TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CrtTimestamp		DATETIME2(7),
		TeamRID				BIGINT,
		RecStatus			CHAR(1),
		UserRID				BIGINT,
		IsLeader			CHAR(1), -- added on 03/03/2020
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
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

	INSERT INTO @vDataSet_SetCreditTeamMember
	(
	    RowID,
		CrtTimestamp,
		TeamRID,
		RecStatus,
		UserRID,
		IsLeader,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID,
		CrtTimestamp,
		TeamRID,
		RecStatus,
		UserRID,
		IsLeader,
	    UpdBy,
	    UpdDT,
	    RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID		BIGINT '$.RowID', 
		CrtTimestamp DATETIME2(7) '$.CrtTimestamp',
		TeamRID		BIGINT	'$.TeamRID',
		RecStatus	CHAR(1) '$.RecStatus',
		UserRID		BIGINT	'$.UserRID',
		IsLeader	CHAR(1) '$.IsLeader',
		UpdBy		BIGINT	'$.UpdBy',
		UpdDT		DATETIME2(7)	'$.UpdDT',
		RecordState	VARCHAR(1)	'$.RecordState'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- Special Validation rule: 'CENTRALCREDIT' department 既user先俾落去 dbo.CreditTeamMember

	
		IF (
			SELECT 
			COUNT(mu.RowID) AS MatchCount
			FROM @vDataSet_SetCreditTeamMember vdssctm
			INNER JOIN RollsMary.dbo.mUsr mu ON vdssctm.UserRID = mu.RowID
			WHERE mu.wDept = 'CENTRALCREDIT' -- e個dept既user先俾落去CreditTeamMember
		) = 0 
		BEGIN
			SET @pErrCode = 1;
			RAISERROR ('中央信貸部的帳戶才可以新增為成員', 16, 1);
		END
		
		--  其他Team加左佢, 就唔俾加
		SELECT 
			@sMatchedTeamName = ct.TeamName
			FROM 
			@vDataSet_SetCreditTeamMember vdssctm
			INNER JOIN dbo.CreditTeamMember ctm ON ctm.UserRID = vdssctm.UserRID
			INNER JOIN dbo.CreditTeam ct ON ctm.TeamRID = ct.RowID
			WHERE 
			ctm.RecStatus = 'A'
			AND 
			ct.RecStatus = 'A'
			AND 
			vdssctm.RecordState = 'I' -- check only when it's insert action, else you can't delete
		IF  @sMatchedTeamName <> N'' 
		BEGIN 
			SET @pErrCode = 1;
			RAISERROR (N'此帳戶已在其他跟進組別( %s )新增為成員', 16, 1, @sMatchedTeamName);
		END

		-- 1 team得1個Leader
		IF (SELECT COUNT(*) FROM @vDataSet_SetCreditTeamMember vdsctm WHERE vdsctm.IsLeader = 'Y') > 0
		BEGIN
			SELECT 
			@sMatchedTeamName = ct.TeamName
			FROM 
			@vDataSet_SetCreditTeamMember vdssctm
			INNER JOIN dbo.CreditTeamMember ctm ON ctm.TeamRID = vdssctm.TeamRID AND ctm.IsLeader = vdssctm.IsLeader AND ctm.UserRID <> vdssctm.UserRID
			INNER JOIN dbo.CreditTeam ct ON ctm.TeamRID = ct.RowID
			WHERE 
			ctm.RecStatus = 'A'
			AND 
			ct.RecStatus = 'A'
			IF  @sMatchedTeamName <> N'' 
			BEGIN 
				SET @pErrCode = 1;
				RAISERROR (N'此組別( %s )已有組長, 此帳戶不能成為組長', 16, 1, @sMatchedTeamName);
			END

		END

		-- loop here
		SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCreditTeamMember))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetCreditTeamMember WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					
					INSERT INTO dbo.CreditTeamMember
					(
					    RowID,
						CrtTimestamp,
						TeamRID,
						RecStatus,
						UserRID,
						IsLeader,
						UpdBy,
						UpdDT
					)
					SELECT
						@sRowID,
						@sUpdDt AS CrtTimestamp,
						TeamRID,
						RecStatus,
						UserRID,
						IsLeader,
						UpdBy,
						@sUpdDt AS UpdDT

					FROM
						@vDataSet_SetCreditTeamMember
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetCreditTeamMember SET RowID = @sRowID WHERE wRowNum = @sLoopStart
					

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditTeamMember where wRowNum = @sLoopStart) = 'U' BEGIN						

					
					UPDATE 
						ctm
					SET
						TeamRID = tmp.TeamRID,
						UserRID = tmp.UserRID,
						IsLeader = tmp.IsLeader,
						UpdBy = tmp.UpdBy, 
						UpdDt = @sUpdDt
					FROM dbo.CreditTeamMember ctm
					INNER JOIN @vDataSet_SetCreditTeamMember tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ctm.RowID


				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditTeamMember where wRowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE 
						ctm
					SET
						RecStatus = 'T',
						UpdBy = tmp.UpdBy, 
						UpdDt = @sUpdDt
					FROM dbo.CreditTeamMember ctm
					INNER JOIN @vDataSet_SetCreditTeamMember tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ctm.RowID
				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCreditTeamMember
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
