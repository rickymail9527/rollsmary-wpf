SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/****71- mUsr ****/
CREATE PROCEDURE [spa].[SetUsr]
	(
	  @pJSON NVARCHAR(MAX),
	  @pActionType CHAR(1), -- I/U/D
	  @pMainCompNo INT,
	  @pNonceToken VARCHAR(64),
	  @pErrCode INT = 0 OUTPUT,
	  @pErrMsg NVARCHAR(200) OUTPUT,
	  @pReturnRID BIGINT OUTPUT
	)
AS
	BEGIN
		SET NOCOUNT ON;
        --SET FMTONLY OFF;

		CREATE TABLE #sUserEdit 
		(	
			wRowNum BIGINT,
			RowID BIGINT,
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wUsrId VARCHAR(15),
			wPass VARCHAR(64),
			wRoleCd VARCHAR(15),
			wTitle NVARCHAR(50),
			wCName NVARCHAR(30),
			wName NVARCHAR(40),
			wEmail NVARCHAR(100),
			wLineGrp NVARCHAR(10),
			wStatus VARCHAR(10),
			wLstLogin DATETIME2(7),
			wLstFailed DATETIME2(7),
			wFailCnt SMALLINT,
			wCrtBy BIGINT,
			wCrtDt DATETIME2(7),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			wTerminationDate DATE,
			wActionCode VARCHAR(64),
			wDept VARCHAR(15),
			wSysLang VARCHAR(20),
			wACExpiryDate DATE,
			wPwdExpiryDate DATE,
			wStaffSMS VARCHAR(15),
			wDomain VARCHAR(50),
			wUserDefActionCode VARCHAR(64),
			wStaffCardActionCode VARCHAR(64),
			wCardActCodeCrtDt DATETIME2(7),
			wCheckActionMode CHAR(1),
			wTelExt VARCHAR(10),
			wIDNo VARCHAR(50),
			wBTMCardNo VARCHAR(50),
            wSex CHAR(1),
            wPrivateTel VARCHAR(20),
            --wSMSTelCountryCode VARCHAR(10),
            wPrivateTelCountryCode VARCHAR(10),
			wADAccount varchar(40),
			wNickName NVARCHAR(40)
		)

		DECLARE
			@sThisTableName VARCHAR(50) = 'mUsr', -- For RowID
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sRowID BIGINT = 0,
			@sCompNo INT = 0,
			@sDept VARCHAR(15),
			@sLineGrp NVARCHAR(10),
			@sRowID2 BIGINT = 0,
			@vNow DATETIME2,
			@sDocHandle INT;

		DECLARE	@sReturnRowID TABLE ( RowID BIGINT );

	--	SELECT * FROM @sReturnRowID RETURN;

		-- Customer gunner group set no expire action code
		DECLARE	@sCustGunnerRoleCD NVARCHAR(3000);

		SELECT
			@sCustGunnerRoleCD = mst.wValue
		FROM
			RollsMary.dbo.mSysTable mst
		WHERE
			mst.wItemCode = 'CUST_GUNNER_GROUP';

		SET @sBeginTranCount = @@trancount;

		SELECT
			@pErrCode = 0,
			@pErrMsg = '',
			@vNow = dbo.fnUTC8Now();

		INSERT INTO #sUserEdit
		SELECT wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ), * 
		--INTO
		--	#sUserEdit
		FROM OPENJSON(@pJSON) 
		WITH (RowID BIGINT,
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wUsrId VARCHAR(15),
			wPass VARCHAR(64),
			wRoleCd VARCHAR(15),
			wTitle NVARCHAR(50),
			wCName NVARCHAR(30),
			wName NVARCHAR(40),
			wEmail NVARCHAR(100),
			wLineGrp NVARCHAR(10),
			wStatus VARCHAR(10),
			wLstLogin DATETIME2(7),
			wLstFailed DATETIME2(7),
			wFailCnt SMALLINT,
			wCrtBy BIGINT,
			wCrtDt DATETIME2(7),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			wTerminationDate DATE,
			wActionCode VARCHAR(64),
			wDept VARCHAR(15),
			wSysLang VARCHAR(20),
			wACExpiryDate DATE,
			wPwdExpiryDate DATE,
			wStaffSMS VARCHAR(15),
			wDomain VARCHAR(50),
			wUserDefActionCode VARCHAR(64),
			wStaffCardActionCode VARCHAR(64),
			wCardActCodeCrtDt DATETIME2(7),
			wCheckActionMode CHAR(1),
			wTelExt VARCHAR(10),
			wIDNo VARCHAR(50),
			wBTMCardNo VARCHAR(50),
            wSex CHAR(1),
            wPrivateTel VARCHAR(20),
            --wSMSTelCountryCode VARCHAR(10),
            wPrivateTelCountryCode VARCHAR(10),
			wADAccount varchar(40),
			wNickName NVARCHAR(40)
		);

		SELECT TOP 1
			@sRowID = RowID,
			@sCompNo = wCompNo,
			@sDept = wDept,
			@sLineGrp = wLineGrp
		FROM
			--#sDataSet;
			#sUserEdit sue;

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
		BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;

			IF @pActionType = 'I'
				BEGIN
					IF (
						 SELECT
							COUNT(m.RowID)
						 FROM
							RollsMary.dbo.mUsr m
							--INNER JOIN #sDataSet s
							INNER JOIN #sUserEdit sue
							ON m.wUsrId = sue.wUsrId
						 WHERE
							m.wStatus = 'ACTIVE'
					   ) > 0
						BEGIN
							SET @pErrCode = 500;
							RAISERROR (N'檔案已存在', 16, 1);
						END;
			-- Set RowID by Sequence
					UPDATE
						#sUserEdit
						--#sDataSet
					SET	
						RowID = 0;

					SELECT
						@sRecCount = COUNT(*)
					FROM
						#sUserEdit sue;
						--#sDataSet;

					WHILE @sRuningIndex <= @sRecCount
						BEGIN
							EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

							UPDATE
								#sUserEdit
								--#sDataSet
							SET	
								RowID = @sRowID
							WHERE
								wRowNum = @sRuningIndex;

							SET @sRuningIndex = @sRuningIndex + 1;
						END;

					--SELECT
					--	*
					--FROM
					--	#sDataSet;
					UPDATE
						sue
						--sds
					SET	
						sue.wACExpiryDate = '9999-01-01'
					FROM
						#sUserEdit sue
						--#sDataSet sds
					WHERE
						sue.wRoleCd IN ( SELECT
											item
										 FROM
											dbo.fnSplit(@sCustGunnerRoleCD, ',') );


			-- MAIN Logic here, example here is inserting dataset to mUsr
					INSERT INTO RollsMary.[dbo].[mUsr]
							( RowID,
							  wCompNo,
							  wCageCodeIn,
							  wUsrId,
							  wPass,
							  wRoleCd,
							  wTitle,
							  wCName,
							  wName,
							  wEmail,
							  wLineGrp,
							  wStatus,
							  wLstLogin,
							  wLstFailed,
							  wFailCnt,
							  wCrtBy,
							  wCrtDt,
							  wUpdBy,
							  wUpdDt,
							  wTerminationDate,
							  wActionCode,
							  wDept,
							  wSysLang,
							  wACExpiryDate,
							  wPwdExpiryDate,
							  wStaffSMS,
							  wDomain,
							  wUserDefActionCode,
							  wStaffCardActionCode,
							  wCardActCodeCrtDt,
							  wCheckActionMode, --wSMSOption, wSMSTel, wAutoCheck,
							  wTelExt,
							  wIDNo,
							  wSex,
							  wPrivateTel,
							  --wSMSTelCountryCode,
							  wPrivateTelCountryCode,
							  wADAccount,
							  wNickname )
							SELECT
				-- Can use dbo.fnGetAllFieldNameInTable('mUsr','','N','N','N','') to get below string
								RowID,
								wCompNo ,
								wCageCodeIn,
								wUsrId,
								wPass,
								wRoleCd,
								wTitle,
								wCName,
								wName,
								wEmail,
								wLineGrp,
								wStatus,
								wLstLogin,
								wLstFailed,
								wFailCnt,
								wCrtBy,
								wCrtDt = @vNow,
								wUpdBy,
								wUpdDt = @vNow,
								wTerminationDate,
								wActionCode,
								wDept,
								wSysLang,
								wACExpiryDate,
								wPwdExpiryDate,
								wStaffSMS,
								wDomain,
								wUserDefActionCode,
								wStaffCardActionCode,
								wCardActCodeCrtDt,
								wCheckActionMode,
								wTelExt,
								wIDNo,
								ISNULL(wSex, ''),
								wPrivateTel,
								--wSMSTelCountryCode,
								ISNULL(wPrivateTelCountryCode, ''),
								ISNULL(wADAccount,''),
								ISNULL(wNickname,'')
							FROM
								#sUserEdit sue
								--#sDataSet;

					/******* SET mUsrCard ******/
					SELECT
						wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
						RowID = CAST(0 AS BIGINT),
						RowID AS wUsrRid,
						wBTMCardNo,
						wStatus = 'A',
						wUpdBy,
						wUpdDt
					INTO
						#sDataSet_mUsrCard
					FROM
						--#sDataSet;
						#sUserEdit sue;

					SET @sRuningIndex = 1;

					WHILE @sRuningIndex <= @sRecCount
						BEGIN
							EXEC spa.GetRowID @pMainCompNo, 'mUsrCard', @sRowID2 OUTPUT;

							UPDATE
								#sDataSet_mUsrCard
							SET	
								RowID = @sRowID2
							WHERE
								wRowNum = @sRuningIndex;

							SET @sRuningIndex = @sRuningIndex + 1;
						END;

					INSERT	INTO RollsMary.dbo.mUsrCard
							( RowID,
							  wUsrRid,
							  wBTMCardNo,
							  wStatus,
							  wUpdBy,
							  wUpdDt )
							SELECT
								sdsmuc.RowID,
								sdsmuc.wUsrRid,
								sdsmuc.wBTMCardNo,
								sdsmuc.wStatus,
								sdsmuc.wUpdBy,
								sdsmuc.wUpdDt
							FROM
								#sDataSet_mUsrCard AS sdsmuc;
				END;
			ELSE
				IF @pActionType = 'U'
					BEGIN
						INSERT	INTO RollsMary.[dbo].[mUsrLog]
								( [wUserRID],
								  [wPass],
								  [wActionCode],
								  [wUpdDt],
								  [wUpdBy],
								  [wStaffCardActionCode] )
								SELECT
									u.RowID AS wUserRID,
									tmp.wPass,
									tmp.wActionCode,
									tmp.wUpdDt,
									tmp.wUpdBy,
									tmp.wStaffCardActionCode
								FROM
									RollsMary.[dbo].[mUsr] u
									--INNER JOIN #sDataSet tmp
									INNER JOIN #sUserEdit tmp
									ON u.RowID = tmp.RowID
								WHERE
									u.wActionCode <> ISNULL(tmp.wActionCode, u.wActionCode)
									OR u.wPass <> ISNULL(tmp.wPass, u.wPass)
									OR u.wStaffCardActionCode <> ISNULL(tmp.wStaffCardActionCode, u.wStaffCardActionCode);

						UPDATE
							u
						SET	
							wCompNo = tmp.wCompNo,
							wCageCodeIn = tmp.wCageCodeIn,
							wUsrId = tmp.wUsrId,
							wPass = ISNULL(tmp.wPass, u.wPass),
							wRoleCd = tmp.wRoleCd,
							wTitle = tmp.wTitle,
							wCName = tmp.wCName,
							wName = tmp.wName,
							wEmail = tmp.wEmail,
							wLineGrp = tmp.wLineGrp,
							wStatus = tmp.wStatus,
							wLstLogin = tmp.wLstLogin,
							wLstFailed = tmp.wLstFailed,
							wFailCnt = tmp.wFailCnt,
							wUpdBy = tmp.wUpdBy,
							wUpdDt = @vNow,
							wTerminationDate = tmp.wTerminationDate,
							wActionCode = ISNULL(tmp.wActionCode, u.wActionCode),
							wDept = tmp.wDept,
							wSysLang = tmp.wSysLang,
							wACExpiryDate = tmp.wACExpiryDate,
							wPwdExpiryDate = tmp.wPwdExpiryDate,
							wStaffSMS = tmp.wStaffSMS,
							wDomain = tmp.wDomain,
							wUserDefActionCode = tmp.wUserDefActionCode,
							wStaffCardActionCode = ISNULL(tmp.wStaffCardActionCode, u.wStaffCardActionCode),
							wCardActCodeCrtDt = tmp.wCardActCodeCrtDt,
							wCheckActionMode = tmp.wCheckActionMode,
							wTelExt = tmp.wTelExt,
							u.wIDNo = tmp.wIDNo,
							u.wSex = ISNULL(tmp.wSex, ''),
							u.wPrivateTel = ISNULL(tmp.wPrivateTel,u.wPrivateTel),
							--wSMSTelCountryCode = tmp.wSMSTelCountryCode,
							wPrivateTelCountryCode = ISNULL(tmp.wPrivateTelCountryCode, u.wPrivateTelCountryCode),

							wADAccount = ISNULL(tmp.wADAccount,u.wADAccount),
							u.wNickname  =	ISNULL(tmp.wNickname,'')
						FROM
							RollsMary.[dbo].[mUsr] u
							--INNER JOIN #sDataSet tmp
							INNER JOIN #sUserEdit tmp
							ON u.RowID = tmp.RowID;

						/***** Update mUsrCard *****/
						UPDATE
							muc
						SET	
							muc.wBTMCardNo = ISNULL(tmp.wBTMCardNo, ''),
							muc.wUpdBy = tmp.wUpdBy,
							muc.wUpdDt = tmp.wUpdDt
						FROM
							RollsMary.dbo.mUsrCard AS muc
							--INNER JOIN #sDataSet tmp
							INNER JOIN #sUserEdit tmp
							ON muc.wUsrRid = tmp.RowID;

						IF (
							 SELECT
								COUNT(*)
							 FROM
								RollsMary.dbo.mUsrCard AS muc
								--INNER JOIN #sDataSet tmp
								INNER JOIN #sUserEdit tmp
								ON muc.wUsrRid = tmp.RowID
						   ) = 0
							BEGIN

							-- FOR OLD RECORD UPDATE
								SELECT
									wRowNum = ROW_NUMBER() OVER ( ORDER BY tmp.wUpdDt ),
									RowID = CAST(0 AS BIGINT),
									tmp.RowID AS wUsrRid,
									wBTMCardNo = ISNULL(tmp.wBTMCardNo, ''),
									wStatus = 'A',
									tmp.wUpdBy,
									tmp.wUpdDt
								INTO
									#sDataSet_UpdatemUsrCard
								FROM
									--#sDataSet tmp
									#sUserEdit tmp
									LEFT JOIN RollsMary.dbo.mUsrCard AS muc
									ON muc.wUsrRid = tmp.RowID
								WHERE
									muc.RowID IS NULL;

								SELECT
									@sRecCount = COUNT(*)
								FROM
									#sDataSet_UpdatemUsrCard;
    
								SET @sRuningIndex = 1;

								WHILE @sRuningIndex <= @sRecCount
									BEGIN
										EXEC spa.GetRowID @pMainCompNo, 'mUsrCard', @sRowID2 OUTPUT;

										UPDATE
											#sDataSet_UpdatemUsrCard
										SET	
											RowID = @sRowID2
										WHERE
											wRowNum = @sRuningIndex;

										SET @sRuningIndex = @sRuningIndex + 1;
									END;

								INSERT	INTO RollsMary.dbo.mUsrCard
										( RowID,
										  wUsrRid,
										  wBTMCardNo,
										  wStatus,
										  wUpdBy,
										  wUpdDt )
										SELECT
											sdsmuc.RowID,
											sdsmuc.wUsrRid,
											sdsmuc.wBTMCardNo,
											sdsmuc.wStatus,
											sdsmuc.wUpdBy,
											sdsmuc.wUpdDt
										FROM
											#sDataSet_UpdatemUsrCard AS sdsmuc;
							END;							
						
					END;
				ELSE
					IF @pActionType = 'D'
						BEGIN
							--UPDATE
							--	[dbo].[mUsr]
							--SET	
							--	wStatus = 'SUSPEND'
							--WHERE
							--	RowID IN ( SELECT
							--				RowID
							--			   FROM
							--				#sDataSet );
							SET @pErrCode = 1;
							RAISERROR ('Deleted operation is not allowed', 16, 1);

						END;

		------------------------------------------------------------------------------------------------
		/* Move to Move to [spa].[SynRecToOtherParties]
			IF ( @sLineGrp = ''
				 AND @sDept IN ( 'ROOM', 'MEMBER', 'FRONT', 'CAGE' )
				 AND @pActionType IN ( 'I', 'U' ) )
				BEGIN
					DECLARE	@zSyncUOUrl NVARCHAR(3000);
					DECLARE	@zSyncRefRowID BIGINT;
					DECLARE	@zErrCode INT;
					DECLARE	@zErrMsg NVARCHAR(200);
					DECLARE
						@zApiName AS VARCHAR(50) = 'UOAppInsUsr',
						@zDataXml AS XML,
						@zDataStr AS NVARCHAR(MAX) = '';

			--set @zSyncUOUrl = N'http://10.200.63.11/account.php?r=UserAuth/UserInformation'
					SET @zSyncUOUrl = ISNULL((
											   SELECT
												wValue
											   FROM
												dbo.mSysTable
											   WHERE
												wItemCode = 'SYNC_UOAPP_URL'
											 ), '') + 'UserAuth/UserInformation';
					SET @zErrCode = 0;
					SET @zErrMsg = '';
					SET @zSyncRefRowID = @sRowID;

			-- Sync To UOApp
					SET @zDataXml = (
									  SELECT
										m.RowID AS acsid,
										m.wUsrId AS usrId,
										m.wDept AS groupCd,
										m.wCName AS Name,
										@pActionType AS ActionType,
										CASE WHEN m.wStatus = 'ACTIVE' THEN 'A'
											 ELSE 'D'
										END AS Status
									  FROM
										dbo.mUsr m
									  WHERE
										m.RowID = @zSyncRefRowID
									FOR
									  XML PATH('user')
									);
					SET @zDataStr = dbo.fn_XmlToJson(@zDataXml);
					EXEC [spa].[WriteApiLog] @pCompNo = @sCompNo, @pApiName = @zApiName, @pQueryStr = @zSyncUOUrl, @pPostData = @zDataStr, @pTranType = 'O',
						@pSrc = 'RollsMary', @pResponse = '', @pFailCnt = 0, @pReferRID = @zSyncRefRowID, @pStatus = 'O', @pActionDt = NULL, @pType = '',
						@pRtnCode = @zErrCode OUTPUT, @pErrMsg = @zErrMsg OUTPUT;
				END;
		*/

		-- Return RowID affected
			SELECT TOP 1
				@pReturnRID = RowID
			FROM
				--#sDataSet;
				#sUserEdit sue

			SELECT
				RowID = RowID
			FROM
				--#sDataSet;
				#sUserEdit sue

			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					COMMIT;
				END;

			-- Sync to Other Parties
			IF ( @sLineGrp = ''
				 AND @sDept IN ( 'ROOM', 'MEMBER', 'FRONT', 'CAGE' )
				 AND @pActionType IN ( 'I', 'U' ) )
			BEGIN
				DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)	
				EXEC [RollsMary].[spa].[SynRecToOtherParties]
						@pCompMainNo = @sCompNo,
						@pActionName = N'USER',
						@pSyncRefRowID = @sRowID,
						@pSyncData = NULL,
						@pActionType = @pActionType,
						@pErrCode = @vSync_ErrCode OUTPUT,
						@pErrMsg = @vSync_ErrMsg OUTPUT
			END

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

			IF @sBeginTranCount = 0
				AND ( @xstate = 1
					  OR @xstate = -1 )
				BEGIN
			-- transaction created within this sp
					ROLLBACK;
				END;

		-- Write Log
			--EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;

		--EXEC sp_xml_removedocument @sDocHandle;

		spExit:
		IF OBJECT_ID('tempdb..#sUserEdit') IS NOT NULL
		DROP TABLE #sUserEdit
	END;




GO
