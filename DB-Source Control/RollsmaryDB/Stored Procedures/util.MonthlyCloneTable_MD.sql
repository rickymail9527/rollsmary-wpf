SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[MonthlyCloneTable_MD]
(
	--EXEC util.MonthlyCloneTable_MD '201709'

	@pCloneYearMth VARCHAR(6) = '201701',
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sBeginTranCount INT = 0
	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

		IF (SELECT COUNT(*) FROM mTeam WHERE wYearMth = @pCloneYearMth) > 0
		BEGIN
			SET @pErrCode = 999
			SET @pErrMsg = 'Already Gen'
			SELECT @pErrMsg
			RETURN
		END

		CREATE TABLE #stmpTeam ( 
			[tmpid] BIGINT IDENTITY,  
			[RowID] bigint, 
			[wName] nvarchar(40), 
			[wDeptRID] bigint, 
			[wCreateDt] datetime2(7), 
			[wStatus] char(1), 
			[wUpdBy] bigint, 
			[wUpdDt] datetime2(7), 
			[wYearMth] varchar(6), 
			[wOrgRID] BIGINT, 
			[wNewRowID] BIGINT, 
			[wGroupID] NVARCHAR(50), 
			[wSunPeopleID] VARCHAR(50), 
			[wLocation] VARCHAR(50),
			[wExcludeMDKPI] char(1), 
			[wKPIDevelopmentRateType] varchar(10)
		)
		CREATE TABLE #stmpTeamMembers ( 
			[tmpid] BIGINT IDENTITY, 
			[RowID] bigint, 
			[wTeamRID] bigint, 
			[wUsrRID] bigint, 
			[wCreateDt] datetime2(7), 
			[wStatus] char(1), 
			[wYearMth] varchar(6), 
			[wOrgRID] BIGINT, 
			[wNewRowID] BIGINT, 
			[wNewTeamRID] BIGINT, 
			[wRole] VARCHAR(30)
		)
		CREATE TABLE #stmpAgentFollow ( 
			[tmpid] BIGINT IDENTITY, 
			[RowID] bigint, 
			[wCurDateTime] datetime2(7), 
			[wAgentCodeIn] varchar(14), 
			[wDeptRid] bigint, 
			[wTeamRid] bigint, 
			[wStatus] char(1), 
			[wUpdBy] bigint, 
			[wUpdDt] datetime2(7), 
			[wYearMth] varchar(6), 
			[wOrgRID] BIGINT, 
			[wNewRowID] BIGINT, 
			[wNewTeamRID] BIGINT
		)
		CREATE TABLE #stmpAgentFollowDtl ( 
			[tmpid] BIGINT IDENTITY, 
			[RowID] bigint, 
			[wAgentFollowRid] bigint, 
			[wUsrRid] bigint, 
			[wStatus] char(1), 
			[wUpdBy] bigint, 
			[wUpdDt] datetime2(7), 
			[wYearMth] varchar(6), 
			[wOrgRID] BIGINT, 
			[wIsMainInCharge] CHAR(1), 
			[wNewRowID] BIGINT, 
			[wNewAgentFollowRid] bigint,
			[wIsComm] CHAR(1)
		)

		INSERT INTO #stmpTeam (
			RowID,
			wName,
			wDeptRID,
			wCreateDt,
			wStatus,
			wUpdBy,
			wUpdDt,
			wYearMth,
			wOrgRID,
            wGroupID,
			wSunPeopleID,
			wLocation,
			wExcludeMDKPI,
			wKPIDevelopmentRateType
			)
		SELECT mt.RowID,
			mt.wName,
			mt.wDeptRID,
			mt.wCreateDt,
			mt.wStatus,
			mt.wUpdBy,
			mt.wUpdDt,
			@pCloneYearMth AS wYearMth,
			wOrgRID,
            mt.wGroupID,
			mt.wSunPeopleID,
			mt.wLocation,
			mt.wExcludeMDKPI,
			mt.wKPIDevelopmentRateType
		FROM dbo.mTeam mt
		WHERE mt.wYearMth = ''


		INSERT INTO #stmpTeamMembers (
			RowID,
			wTeamRID,
			wUsrRID,
			wCreateDt,
			wStatus,
			wYearMth,
			wOrgRID,
			wRole
			)
		SELECT etm.RowID,
			etm.wTeamRID,
			etm.wUsrRID,
			etm.wCreateDt,
			etm.wStatus,
			@pCloneYearMth AS wYearMth,
			etm.wOrgRID,
			etm.wRole
		FROM dbo.eTeamMembers etm
		WHERE etm.wYearMth = ''


		INSERT INTO #stmpAgentFollow (
			RowID,
			wCurDateTime,
			wAgentCodeIn,
			wDeptRid,
			wTeamRid,
			wStatus,
			wUpdBy,
			wUpdDt,
			wYearMth,
			wOrgRID
			)
		SELECT RowID,
			maf.wCurDateTime,
			maf.wAgentCodeIn,
			maf.wDeptRid,
			maf.wTeamRid,
			maf.wStatus,
			maf.wUpdBy,
			maf.wUpdDt,
			@pCloneYearMth AS wYearMth,
			maf.wOrgRID
		FROM dbo.mAgentFollow maf
		WHERE maf.wYearMth = ''


		INSERT INTO #stmpAgentFollowDtl (
			RowID,
			wAgentFollowRid,
			wUsrRid,
			wStatus,
			wUpdBy,
			wUpdDt,
			wYearMth,
			wOrgRID,
			wIsMainInCharge,
			wIsComm
			)
		SELECT RowID,
			mafd.wAgentFollowRid,
			mafd.wUsrRid,
			mafd.wStatus,
			mafd.wUpdBy,
			mafd.wUpdDt,
			@pCloneYearMth AS wYearMth,
			mafd.wOrgRID,
			mafd.wIsMainInCharge,
			mafd.wIsComm
		FROM dbo.mAgentFollowDtl mafd
		WHERE mafd.wYearMth = ''

		--Create New ID-----------------------------------------------

		DECLARE 
		@sRecordCount INT = 0,
		@sReturnRID BIGINT = 0,
		@sStartRID bigint = 0

		--------------------------------------------------
		--mTeam
		SELECT @sRecordCount = COUNT(*) FROM #stmpTeam

		EXEC spa.GetRowID_Mut
			@pCompNo = 99, -- int
			@pTableName = 'mTeam', -- varchar(50)
			@pRecNum = @sRecordCount, -- bigint
			@pReturnRID = @sReturnRID OUTPUT -- bigint
	
		SET @sStartRID = @sReturnRID - (@sRecordCount)

		--SELECT @sReturnRID
		UPDATE tt SET tt.wNewRowID = @sStartRID + tmpid FROM #stmpTeam tt

		----------------------------------------------------------------------------------------------------
		--eTeamMembers
		SET @sRecordCount = 0
		SET @sReturnRID = 0
		SET @sStartRID = 0

		SELECT @sRecordCount = COUNT(*) FROM #stmpTeamMembers

		EXEC spa.GetRowID_Mut
			@pCompNo = 99, -- int
			@pTableName = 'eTeamMembers', -- varchar(50)
			@pRecNum = @sRecordCount, -- bigint
			@pReturnRID = @sReturnRID OUTPUT -- bigint
	
		SET @sStartRID = @sReturnRID - (@sRecordCount)

		--SELECT @sReturnRID
		UPDATE tt SET tt.wNewRowID = @sStartRID + tmpid FROM #stmpTeamMembers tt

		----------------------------------------------------------------------------------------------------
		--mAgentFollow
		SET @sRecordCount = 0
		SET @sReturnRID = 0
		SET @sStartRID = 0

		SELECT @sRecordCount = COUNT(*) FROM #stmpAgentFollow

		EXEC spa.GetRowID_Mut
			@pCompNo = 99, -- int
			@pTableName = 'mAgentFollow', -- varchar(50)
			@pRecNum = @sRecordCount, -- bigint
			@pReturnRID = @sReturnRID OUTPUT -- bigint
	
		SET @sStartRID = @sReturnRID - (@sRecordCount)

		--SELECT @sReturnRID
		UPDATE tt SET tt.wNewRowID = @sStartRID + tmpid FROM #stmpAgentFollow tt

		----------------------------------------------------------------------------------------------------
		--mAgentFollowDtl
		SET @sRecordCount = 0
		SET @sReturnRID = 0
		SET @sStartRID = 0

		SELECT @sRecordCount = COUNT(*) FROM #stmpAgentFollowDtl

		EXEC spa.GetRowID_Mut
			@pCompNo = 99, -- int
			@pTableName = 'mAgentFollowDtl', -- varchar(50)
			@pRecNum = @sRecordCount, -- bigint
			@pReturnRID = @sReturnRID OUTPUT -- bigint
	
		SET @sStartRID = @sReturnRID - (@sRecordCount)

		--SELECT @sReturnRID
		UPDATE tt SET tt.wNewRowID = @sStartRID + tmpid FROM #stmpAgentFollowDtl tt

		----------------------------------------------------------------------------------------------------
		--Update Old ID

		--UPDATE ttm 
		--SET ttm.wNewTeamRID = tt.wNewRowID
		--FROM #stmpTeamMembers ttm
		--INNER JOIN #stmpTeam tt
		--ON tt.RowID = ttm.wTeamRID

		--UPDATE taf 
		--SET taf.wNewTeamRID = tt.wNewRowID
		--FROM #stmpAgentFollow taf
		--INNER JOIN #stmpTeam tt
		--ON tt.RowID = taf.wTeamRid

		--UPDATE tafd
		--SET tafd.wNewAgentFollowRid = taf.wNewRowID
		--FROM #stmpAgentFollowDtl tafd
		--INNER JOIN #stmpAgentFollow taf
		--ON taf.RowID = tafd.wAgentFollowRid

		----------------------------------------------------------------------------------------------------
		--Insert Table

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

			INSERT INTO dbo.mTeam
					( RowID ,
					  wName ,
					  wDeptRID ,
					  wCreateDt ,
					  wStatus ,
					  wUpdBy ,
					  wUpdDt ,
					  wYearMth,
					  wOrgRID,
                      wGroupID,
					  wSunPeopleID,
					  wLocation,
					  wExcludeMDKPI,
					  wKPIDevelopmentRateType
					)
			SELECT wNewRowID ,
				   wName ,
				   wDeptRID ,
				   wCreateDt ,
				   wStatus ,
				   wUpdBy ,
				   wUpdDt ,
				   wYearMth,
				   wOrgRID,
                   wGroupID,
				   wSunPeopleID,
				   wLocation,
				   wExcludeMDKPI,
				   wKPIDevelopmentRateType
			FROM #stmpTeam


			INSERT INTO dbo.eTeamMembers
					( RowID ,
					  wTeamRID ,
					  wUsrRID ,
					  wCreateDt ,
					  wStatus ,
					  wYearMth,
					  wOrgRID,
					  wRole
					)
			SELECT wNewRowID ,
				   wTeamRID ,--wNewTeamRID ,
				   wUsrRID ,
				   wCreateDt ,
				   wStatus ,
				   wYearMth,
				   wOrgRID,
				   wRole
			FROM #stmpTeamMembers


			INSERT INTO dbo.mAgentFollow
					( RowID ,
					  wCurDateTime ,
					  wAgentCodeIn ,
					  wDeptRid ,
					  wTeamRid ,
					  wStatus ,
					  wUpdBy ,
					  wUpdDt ,
					  wYearMth,
					  wOrgRID
					)
			SELECT wNewRowID ,
				   wCurDateTime ,
				   wAgentCodeIn ,
				   wDeptRid ,
				   wTeamRid ,--wNewTeamRid ,
				   wStatus ,
				   wUpdBy ,
				   wUpdDt ,
				   wYearMth,
				   wOrgRID
			FROM #stmpAgentFollow


			INSERT INTO dbo.mAgentFollowDtl
					( RowID,
					  wAgentFollowRid,
					  wUsrRid,
					  wStatus,
					  wUpdBy,
					  wUpdDt,
					  wYearMth,
					  wOrgRID,
					  wIsMainInCharge,
					  wIsComm )
			SELECT wNewRowID ,
				   wAgentFollowRid ,--wNewAgentFollowRid ,
				   wUsrRid ,
				   wStatus ,
				   wUpdBy ,
				   wUpdDt ,
				   wYearMth,
				   wOrgRID,
				   wIsMainInCharge,
				   wIsComm
			FROM #stmpAgentFollowDtl

			UPDATE mafd SET mafd.wIsComm = 'N'
			FROM dbo.mAgentFollow maf 
			INNER JOIN dbo.mAgentFollowDtl mafd ON maf.RowID = mafd.wAgentFollowRid AND mafd.wYearMth = maf.wYearMth
			INNER JOIN dbo.mDepartment md ON md.wCode = 'DEVELOP' AND md.RowID = maf.wDeptRid
			WHERE maf.wStatus = 'A' AND maf.wYearMth = '' AND mafd.wStatus = 'T' AND mafd.wIsComm = 'Y'

			;WITH cteAgentFollow AS (
				SELECT maf.wAgentCodeIn, ma.wAgentCode_Display,ma.wCName, count(1) AS wCount
				FROM dbo.mAgentFollow maf 
				INNER JOIN dbo.mAgentFollowDtl mafd ON maf.RowID = mafd.wAgentFollowRid AND mafd.wStatus = maf.wStatus AND mafd.wYearMth = maf.wYearMth
				INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = maf.wAgentCodeIn
				INNER JOIN dbo.mTeam mt ON mt.RowId = maf.wTeamRid AND mt.wStatus = 'A' AND mt.wYearMth = ''
				INNER JOIN dbo.mUsr mu ON mu.RowID = mafd.wUsrRid AND mu.wStatus = 'ACTIVE'
				INNER JOIN dbo.mDepartment md ON md.wCode = 'DEVELOP' AND md.RowID = maf.wDeptRid
				WHERE maf.wStatus = 'A' AND maf.wYearMth = ''
				GROUP BY maf.wAgentCodeIn, ma.wAgentCode_Display,ma.wCName
				HAVING count(1) > 1
			)
			UPDATE mafd SET mafd.wIsComm = 'Y'
			FROM dbo.mAgentFollow maf 
			INNER JOIN dbo.mAgentFollowDtl mafd ON maf.RowID = mafd.wAgentFollowRid AND mafd.wStatus = maf.wStatus AND mafd.wYearMth = maf.wYearMth AND mafd.wIsComm = 'N'
			INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = maf.wAgentCodeIn 
			INNER JOIN dbo.mDepartment md ON md.wCode = 'DEVELOP' AND md.RowID = maf.wDeptRid
			LEFT JOIN cteAgentFollow caf ON maf.wAgentCodeIn = caf.wAgentCodeIn
			WHERE maf.wStatus = 'A' AND maf.wYearMth = '' AND caf.wAgentCodeIn IS NULL

			---OP#40963 下線戶口(第3層以下既戶口)copy去下個月既時候 唔會將業績歸屬變成Y
			UPDATE mafd SET mafd.wIsComm = 'N'
			FROM dbo.mAgentFollow maf 
			INNER JOIN dbo.mAgentFollowDtl mafd ON maf.RowID = mafd.wAgentFollowRid AND mafd.wStatus = maf.wStatus AND mafd.wYearMth = maf.wYearMth 
			INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = maf.wAgentCodeIn  AND ma.wAgentLevel>3
			INNER JOIN dbo.mDepartment md ON md.wCode = 'DEVELOP' AND md.RowID = maf.wDeptRid
			WHERE maf.wStatus = 'A' AND maf.wYearMth = ''


		--SELECT * FROM #stmpTeam st
		--SELECT * FROM #stmpTeamMembers stm
		--SELECT * FROM #stmpAgentFollow saf
		--SELECT * FROM #stmpAgentFollowDtl safd

		IF @sBeginTranCount = 0
				AND @@trancount > 0
		BEGIN
			COMMIT;
		END;

	END TRY

	BEGIN CATCH
		DECLARE
			@sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000);

		SELECT
			@sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID);

		IF ISNULL(@pErrCode, 0) = 0
			BEGIN
				SET @pErrCode = 999;
			END;

		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

		PRINT @pErrMsg;

		IF @sBeginTranCount = 0
			AND ( @xstate = 1
					OR @xstate = -1 )
			BEGIN
				-- transaction created within this sp
				ROLLBACK;
			END;

		PRINT @pErrMsg;
	END CATCH;


	IF OBJECT_ID('tempdb..#stmpTeam') IS NOT NULL
		DROP TABLE #stmpTeam
	IF OBJECT_ID('tempdb..#stmpTeamMembers') IS NOT NULL
		DROP TABLE #stmpTeamMembers
	IF OBJECT_ID('tempdb..#stmpAgentFollow') IS NOT NULL
		DROP TABLE #stmpAgentFollow
	IF OBJECT_ID('tempdb..#stmpAgentFollowDtl') IS NOT NULL
		DROP TABLE #stmpAgentFollowDtl

END
GO
