SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** mAgentFollow ****/
CREATE PROCEDURE [spa].[SetAgentFollowInfo] (
	/*
		版面: 代理跟進記錄
	*/
	@pXML XML,
	@pXMLDtl XML,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pUpdBy BIGINT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'mAgentFollow', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT,
		@sUpdDt DATETIME2 = dbo.fnUTC8Now(), 
		@sUsrRid BIGINT = 0,
	    @pAgentCodeIn VARCHAR(14)='',
		@pStatus_org CHAR(1)='',
		@pStatus_new CHAR(1)='',
		@pIsNewComm_org CHAR(1)='',
		@pIsNewComm_new CHAR(1)='',
		@pIsSyncToSUNPBX BIT =0;
	
	DECLARE @sReturnRowID TABLE (RowID BIGINT)

	DECLARE
		@sSyncUrl nvarchar(3000),
		@sApiName varchar(50) = '',
        @sDataStr nvarchar(max) = '',
		@sSyncRefRowID BIGINT 

	-- For dbml 
	/*
	SELECT RowID 
	FROM @sReturnRowID
	--*/

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  mAgentFollow
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		wTempRowID = RowID,
		*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wAgentCodeIn VARCHAR(14),
			wDeptRid BIGINT,
			wDepartmentCode VARCHAR(30),
			wTeamRid BIGINT,
            wUserLineGrp NVARCHAR(10),
			wStatus CHAR(1),
			wUpdBy BIGINT,
			RecordState CHAR
			)
	
	EXEC sys.sp_xml_removedocument @sDocHandle  

	EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXMLDtl
	--  mAgentFollowDtl
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDtlDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wAgentFollowRid VARCHAR(14),
			wUsrRid BIGINT,
			wStatus VARCHAR(30),
			wUpdBy BIGINT,
			wIsMainInCharge CHAR(1),
			wIsComm CHAR(1),
			wIsNewComm CHAR(1),
			RecordState CHAR
			)
			
	EXEC sys.sp_xml_removedocument @sDocHandle  

	 DECLARE @tmpHdrRowID AS TABLE
       (
			RowID BIGINT
	   );

    -- 2019-04-11: OP#25968，當跟進人更改後，操作上會做成多少人需要更新投訴/需求Summary到SunPeople
    -- 戶口舊跟進人
    -------------------------------------------------------------------------------------------
    DECLARE @vOldAgentFollowUsrXML XML;
    SET @vOldAgentFollowUsrXML = (
        SELECT tmp.wAgentCodeIn, wUsrRid = ISNULL(afd.wUsrRid, 0) 
        FROM (SELECT DISTINCT t.wAgentCodeIn FROM (
            SELECT wAgentCodeIn FROM #sDataSet
		    UNION
		    SELECT af.wAgentCodeIn	FROM #sDtlDataSet tmp
		    INNER JOIN dbo.mAgentFollow af ON af.RowID = tmp.wAgentFollowRid
        ) t ) tmp
        LEFT JOIN dbo.mAgentFollow af ON af.wAgentCodeIn = tmp.wAgentCodeIn AND (af.wStatus = 'A' AND NULLIF(af.wYearMth, '') IS NULL)
        LEFT JOIN dbo.mAgentFollowDtl afd ON afd.wAgentFollowRid = af.RowID AND (afd.wStatus = 'A' AND NULLIF(afd.wYearMth, '') IS NULL)
        FOR XML RAW('User'), ROOT('AgentFollowUsers')
    );
    -------------------------------------------------------------------------------------------

	/* Api info */
	SET @sApiName = 'RemoveAgentFollow'	
	SET @sSyncUrl = dbo.fnTrim(ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SunFinance_RemoveAgentFollow_URL'), ''));


	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		IF @pActionType = 'I'
		BEGIN
			---------------------------------------------------------
			-- Set RowID by Sequence
			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet
			WHERE RecordState = 'I'

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowID @pMainCompNo, 'mAgentFollow', @sRowID OUTPUT
				
				UPDATE #sDataSet
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex 

				SET @sRuningIndex = @sRuningIndex + 1;
			END
			--Insert into mAgentFollow
			INSERT INTO dbo.mAgentFollow
			        ( [RowID] ,
			          [wCurDateTime] ,
			          [wAgentCodeIn] ,
			          [wDeptRid] ,
			          [wTeamRid] ,
					  [wStatus],
			          [wUpdBy] ,
			          [wUpdDt],
					  [wYearMth],
					  [wOrgRID]
			        )
			SELECT s.RowID,
				@sUpdDt,
				s.wAgentCodeIn,
				s.wDeptRid,
				s.wTeamRid,
				s.wStatus,
				@pUpdBy,
				@sUpdDt,
				'',
				s.RowID
			FROM #sDataSet s
			WHERE s.RecordState = 'I'
				AND s.wTempRowID NOT IN ( -- Exclude duplicate record
					SELECT a.wTempRowID
					FROM (
						SELECT wTempRowID, ROW_NUMBER() OVER ( PARTITION BY wAgentCodeIn, wTeamRid ORDER BY wTempRowID ) AS [ItemNumber]
						FROM #sDataSet
						) a
					WHERE a.ItemNumber > 1
				)

			---------------------------------------------------------
			-- Set RowID by Sequence
			SELECT @sRecCount = COUNT(*)
			FROM #sDtlDataSet
			WHERE RecordState = 'I'

			SET @sRuningIndex = 1

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowID @pMainCompNo, 'mAgentFollowDtl', @sRowID OUTPUT

				UPDATE #sDtlDataSet
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex 

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			SET @sRuningIndex=1
			SELECT @sRecCount = COUNT(*) FROM #sDtlDataSet
			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				IF (SELECT sd.RecordState FROM #sDtlDataSet sd WHERE sd.wRowNum = @sRuningIndex)='I' BEGIN

					SELECT @pAgentCodeIn=maf.wAgentCodeIn FROM dbo.mAgentFollow maf 
					INNER JOIN #sDtlDataSet sd ON maf.RowID = sd.wAgentFollowRid 
					WHERE sd.wRowNum=@sRuningIndex

					SET @pIsSyncToSUNPBX=1;
				
				END
				IF (SELECT sd.RecordState FROM #sDtlDataSet sd WHERE sd.wRowNum = @sRuningIndex)='U' BEGIN

					 SELECT @pStatus_org=mafd.wStatus,@pIsNewComm_org=mafd.wIsMainInCharge
					 FROM dbo.mAgentFollowDtl mafd INNER JOIN #sDtlDataSet sd ON sd.RowID=mafd.RowID
					 WHERE sd.wRowNum=@sRuningIndex
					
					SELECT @pStatus_new=sd.wStatus,@pIsNewComm_new=sd.wIsMainInCharge 
					FROM #sDtlDataSet sd WHERE sd.wRowNum=@sRuningIndex
					IF @pStatus_new<>@pStatus_org OR @pIsNewComm_new<>@pIsNewComm_org
					BEGIN
						SELECT @pAgentCodeIn= maf.wAgentCodeIn
						FROM dbo.mAgentFollow maf INNER JOIN #sDtlDataSet sd ON sd.wAgentFollowRid= maf.RowID 
						WHERE sd.wRowNum=@sRuningIndex
							SET @pIsSyncToSUNPBX=1;
         
					END					                  
				END
				IF (SELECT sd.RecordState FROM #sDtlDataSet sd WHERE sd.wRowNum = @sRuningIndex)='D' BEGIN

				 SELECT @pStatus_org=mafd.wStatus,@pIsNewComm_org=mafd.wIsMainInCharge, @sUsrRid=mafd.wUsrRid
					 FROM dbo.mAgentFollowDtl mafd INNER JOIN #sDtlDataSet sd ON sd.RowID=mafd.RowID
					 WHERE sd.wRowNum=@sRuningIndex
			
					IF @pStatus_org<>'T' OR @pIsNewComm_org<>'N'
					BEGIN
						SELECT @pAgentCodeIn= maf.wAgentCodeIn, @sSyncRefRowID=maf.RowID
						FROM dbo.mAgentFollow maf INNER JOIN #sDtlDataSet sd ON sd.wAgentFollowRid= maf.RowID 
						WHERE sd.wRowNum=@sRuningIndex

						SET @pIsSyncToSUNPBX=1;
					END					                  
				
				END
				

				SET @sRuningIndex = @sRuningIndex + 1;
			END


			-- New record
			UPDATE sd
			SET sd.wAgentFollowRid = s.RowID
			FROM #sDtlDataSet sd
			INNER JOIN #sDataSet s
				ON sd.wAgentFollowRid = s.wTempRowID;


			WITH cteAgentFollowRid AS(
				SELECT distinct tempdt.wAgentFollowRid AS wAgentFollowRid FROM #sDtlDataSet tempdt
			)			
			UPDATE mafd SET 
			mafd.wIsComm='N'
			FROM cteAgentFollowRid cteAfRid
			INNER JOIN dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = cteAfRid.wAgentFollowRid



			--Insert into mAgentFollowDtl
			INSERT INTO dbo.mAgentFollowDtl
					( [RowID],
					  [wAgentFollowRid],
					  [wUsrRid],
					  [wStatus],
					  [wUpdBy],
					  [wUpdDt],
					  [wYearMth],
					  [wOrgRID],
					  [wIsMainInCharge],
					  [wCurDateTime],
					  wIsComm )			
			SELECT [RowID] ,
			       [wAgentFollowRid] ,
			       [wUsrRid] ,
			       [wStatus] ,
			       @pUpdBy,
				   @sUpdDt,
				   '',
				   [RowID],
				   wIsMainInCharge,
				   GETDATE(),
				   wIsComm
			FROM #sDtlDataSet
			WHERE RecordState = 'I'
				AND wAgentFollowRid NOT IN ( -- Exclude duplicate record
					SELECT a.wTempRowID
					FROM (
						SELECT wTempRowID, ROW_NUMBER() OVER ( PARTITION BY wAgentCodeIn, wTeamRid ORDER BY wTempRowID ) AS [ItemNumber]
						FROM #sDataSet
						) a
					WHERE a.ItemNumber > 1
				)
								   
			

			--handle wIsNewComm
			--UPDATE mAgentFollowdtl SET wStatus = 'T', wIsComm = 'N' WHERE RowID = (SELECT RowID FROM #sDtlDataSet tmp WHERE wIsNewComm = 'Y');

			--SELECT @sRecCount = COUNT(*) FROM #sDtlDataSet WHERE wIsNewComm = 'Y'
			--SET @sRuningIndex = 1
			--WHILE @sRuningIndex <= @sRecCount
			--BEGIN
			--	EXEC spa.GetRowID @pMainCompNo, 'mAgentFollowDtl', @sRowID OUTPUT
			--	UPDATE #sDtlDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex 
			--	SET @sRuningIndex = @sRuningIndex + 1;
			--END

			-- INSERT INTO dbo.mAgentFollowDtl (RowID,wAgentFollowRid,wUsrRid,wStatus,wUpdBy,wUpdDt,wYearMth,
			--							  wOrgRID,wIsMainInCharge,wCurDateTime,wIsComm)
			--SELECT [RowID] ,
			--       [wAgentFollowRid] ,
			--       [wUsrRid] ,
			--       [wStatus] ,
			--       @pUpdBy,
			--	   @sUpdDt,
			--	   '',
			--	   [RowID],
			--	   wIsMainInCharge,
			--	   GETDATE(),
			--	   wIsComm
			--FROM #sDtlDataSet
			-- WHERE wIsNewComm = 'Y';

			-- Reset IsMainInCharge and wIsComm to 'N'
			-- INSERT INTO @tmpHdrRowID 
			-- SELECT maf.RowID 
			-- FROM #sDataSet ds INNER JOIN dbo.mAgentFollow maf ON ds.wAgentCodeIn = maf.wAgentCodeIn;

			--IF((SELECT TOP 1 wIsMainInCharge FROM #sDtlDataSet tmp) = 'Y')
			-- BEGIN
			--	 UPDATE mafd
			--	 SET mafd.wIsMainInCharge = 'N'
			--	 FROM @tmpHdrRowID AS tmp 
			--	 INNER JOIN dbo.mAgentFollowDtl AS mafd ON tmp.RowID = mafd.wAgentFollowRid 
			--	 WHERE mafd.wIsMainInCharge = 'Y'
			--			 AND mafd.wIsMainInCharge = 'Y'
			--			 AND mafd.wStatus = 'A'
			--			 AND mafd.wYearMth = ''
			--			 AND mafd.RowID != @sRowID;
			--END;

			--IF((SELECT TOP 1 wIsComm FROM #sDtlDataSet tmp) = 'Y')
			--BEGIN
			--	 UPDATE mafd
			--	 SET mafd.wIsComm = 'N'
			--	 FROM @tmpHdrRowID AS tmp 
			--	 INNER JOIN dbo.mAgentFollowDtl AS mafd ON tmp.RowID = mafd.wAgentFollowRid 
			--	 WHERE mafd.wIsComm = 'Y'
			--			 AND mafd.RowID != @sRowID;
			-- END;

			---- UPDATE record
			
			
			UPDATE mafd
			SET mafd.wAgentFollowRid = tmp.wAgentFollowRid,
				mafd.wUsrRid = tmp.wUsrRid,
				mafd.wStatus = tmp.wStatus,
				mafd.wIsMainInCharge = tmp.wIsMainInCharge,
				mafd.wUpdBy = @pUpdBy,
				mafd.wUpdDt = @sUpdDt,
				mafd.wIsComm = tmp.wIsComm
			FROM dbo.mAgentFollowDtl mafd
			INNER JOIN #sDtlDataSet tmp
				ON tmp.RowID = mafd.RowID
			WHERE tmp.RecordState = 'U';
					
			
			---------------------------------------------------------
			-- UPDATE Status . #Delete
			UPDATE maf
			SET maf.wStatus = 'T',				
				maf.wUpdBy = @pUpdBy,
				maf.wUpdDt = @sUpdDt
			--SELECT * 
			FROM dbo.mAgentFollow maf
			INNER JOIN #sDataSet s
				ON maf.RowID = s.RowID
			WHERE s.RecordState = 'D'

			UPDATE mafd
			SET mafd.wStatus = 'T', 
				mafd.wIsMainInCharge = 'N',		
				mafd.wIsComm =sd.wIsComm,
				mafd.wUpdBy = @pUpdBy,
				mafd.wUpdDt = @sUpdDt
			--SELECT * 
			FROM dbo.mAgentFollowDtl mafd
			INNER JOIN #sDtlDataSet sd
				ON mafd.RowID = sd.RowID
			WHERE sd.RecordState = 'D'

			SELECT maf.RowID, count(mafd.RowID) AS wActiveCount
			INTO #tmpCountLst
			FROM #sDtlDataSet sdds
			INNER JOIN dbo.mAgentFollow maf ON maf.RowID = sdds.wAgentFollowRid
			LEFT JOIN dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
			WHERE sdds.RecordState = 'D'
			GROUP BY maf.RowID

			UPDATE maf SET 
				maf.wStatus = 'T',
				maf.wUpdBy = @pUpdBy,
				maf.wUpdDt = @sUpdDt
			FROM #tmpCountLst tcl
			INNER JOIN dbo.mAgentFollow maf ON maf.RowID = tcl.RowID
			WHERE tcl.wActiveCount < 1


			---------------------------------------------------------------------
			-- #ApiLog . Write
			DECLARE @cAgentCodeIn VARCHAR(14), @sUsrRidStr VARCHAR(MAX), @cSyncRefRowID BIGINT, @cDailCode VARCHAR(5), @cTel VARCHAR(20)
			
			DECLARE curDtlDataSet CURSOR FOR
			SELECT maf.wAgentCodeIn, sd.wAgentFollowRid
			FROM #sDtlDataSet sd
			INNER JOIN dbo.mAgentFollow maf ON sd.wAgentFollowRid = maf.RowID WHERE sd.RecordState = 'D'
			GROUP BY maf.wAgentCodeIn, sd.wAgentFollowRid

			OPEN curDtlDataSet
			FETCH NEXT FROM curDtlDataSet INTO @cAgentCodeIn, @cSyncRefRowID
			WHILE @@FETCH_STATUS = 0 BEGIN
				
				-- UsrRidStr
				--SELECT @sUsrRidStr = CONCAT('"', STRING_AGG(sd.wUsrRid, '","') WITHIN GROUP (ORDER BY sd.wUsrRid) ,'"')
				--FROM #sDtlDataSet sd INNER JOIN RollsMary.dbo.mAgentFollow maf ON sd.wAgentFollowRid = maf.RowID  
				--WHERE maf.wAgentCodeIn = @cAgentCodeIn AND sd.wAgentFollowRid = @cSyncRefRowID AND sd.RecordState = 'D'
				--GROUP BY maf.wAgentCodeIn, sd.wAgentFollowRid

				-- Tel, DialCode
				DECLARE curUsrSMSTel CURSOR	FOR
				SELECT ust.wDialCode, ust.wTel
				FROM dbo.mAgent AS ma 
				INNER JOIN dbo.mAgent AS mauth ON ((mauth.wAgentCodeIn = ma.wAgentCodeIn AND mauth.wType = 'AGENT') OR (mauth.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND mauth.wType = 'AUTH'))
				INNER JOIN dbo.eUsrSMSTel ust ON ust.wAgentCodeIn = mauth.wAgentCodeIn AND ust.wSMSGrp = 'TEL_GRP_APP' AND ust.wStatus='A'
				WHERE ma.wAgentCodeIn = @cAgentCodeIn
				ORDER BY ust.wDialCode, ust.wTel

				OPEN curUsrSMSTel
				FETCH NEXT FROM curUsrSMSTel INTO @cDailCode, @cTel
				
				WHILE @@FETCH_STATUS = 0 BEGIN			
					SET @sUsrRidStr = ''
					--Check Tel not in other agent with this Follow User
					IF (SELECT COUNT(1) 
						FROM dbo.eUsrSMSTel AS eust 
						INNER JOIN dbo.mAgent AS mauth ON eust.wAgentCodeIn = mauth.wAgentCodeIn AND ((mauth.wType = 'AGENT' AND mauth.wAgentCodeIn <> @cAgentCodeIn) OR (mauth.wType = 'AUTH' AND mauth.wUpLvlAgentCodeIn <> @cAgentCodeIn))
						--INNER JOIN dbo.mAgent AS ma ON ((mauth.wAgentCodeIn = ma.wAgentCodeIn AND mauth.wType = 'AGENT') OR (mauth.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND mauth.wType = 'AUTH'))
						WHERE eust.wTel = @cTel AND eust.wDialCode = @cDailCode 
						AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus = 'A' AND eust.wType IN ('AGENT','AUTH')) > 0 BEGIN
						
						-- UsrRidStr
						;WITH cteOtherAgentFollow AS (
							SELECT mafd.wUsrRid
							FROM dbo.eUsrSMSTel AS eust 
							INNER JOIN dbo.mAgent AS mauth ON eust.wAgentCodeIn = mauth.wAgentCodeIn AND mauth.wType IN ('AGENT','AUTH') AND ((mauth.wType = 'AGENT' AND mauth.wAgentCodeIn <> @cAgentCodeIn) OR (mauth.wType = 'AUTH' AND mauth.wUpLvlAgentCodeIn <> @cAgentCodeIn))
							INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = IIF(mauth.wType = 'AGENT', mauth.wAgentCodeIn, mauth.wUpLvlAgentCodeIn)
							INNER JOIN dbo.mAgentFollow AS maf ON ma.wAgentCodeIn = maf.wAgentCodeIn AND maf.wYearMth = '' AND maf.wStatus = 'A'
							INNER JOIN dbo.mAgentFollowDtl AS mafd ON mafd.wAgentFollowRid = maf.wOrgRID AND mafd.wYearMth = maf.wYearMth AND mafd.wStatus = maf.wStatus
							WHERE eust.wTel = @cTel AND eust.wDialCode = @cDailCode 
							AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus = 'A' AND eust.wType IN ('AGENT','AUTH')
							GROUP BY mafd.wUsrRid
						)
						SELECT @sUsrRidStr = CONCAT('"', STRING_AGG(sd.wUsrRid, '","') WITHIN GROUP (ORDER BY sd.wUsrRid) ,'"')
						FROM #sDtlDataSet sd 
						LEFT JOIN cteOtherAgentFollow caf ON caf.wUsrRid = sd.wUsrRid
						WHERE sd.wAgentFollowRid = @cSyncRefRowID AND sd.RecordState = 'D' AND caf.wUsrRid IS NULL
						GROUP BY sd.wAgentFollowRid, sd.wUsrRid

					END ELSE BEGIN
						SELECT @sUsrRidStr = CONCAT('"', STRING_AGG(sd.wUsrRid, '","') WITHIN GROUP (ORDER BY sd.wUsrRid) ,'"')
						FROM #sDtlDataSet sd 
						WHERE sd.wAgentFollowRid = @cSyncRefRowID AND sd.RecordState = 'D'
						GROUP BY sd.wAgentFollowRid, sd.wUsrRid
					END
						
					IF ISNULL(@sUsrRidStr, '') <> '' BEGIN
						SET @sDataStr = '{"countryDialingCd": "' + ISNULL(@cDailCode,'') + '","phoneNo": "' + ISNULL(@cTel,'') + '","agentFollows": [' + ISNULL(@sUsrRidStr,'') + ']}';
						--SET @sDataStr = '{"agentExternalId": "'+ ISNULL(@cAgentCodeIn,'') + '","agentFollows": [' + ISNULL(@sUsrRidStr,'') + ']}';

						EXEC [spa].[WriteApiLog] 
							@pCompNo = @pMainCompNo,
							@pApiName = @sApiName,
							@pQueryStr = @sSyncUrl,
							@pPostData = @sDataStr,
							@pTranType = 'O',
							@pSrc = 'RollsMary',
							@pResponse = '',
							@pFailCnt = 0,
							@pReferRID = @cSyncRefRowID,
							@pStatus = 'O',
							@pActionDt = NULL,
							@pType = '',
							@pRtnCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT   
					END       
							
					FETCH NEXT FROM curUsrSMSTel INTO @cDailCode, @cTel
				END 
				CLOSE curUsrSMSTel
				DEALLOCATE curUsrSMSTel

				FETCH NEXT FROM curDtlDataSet INTO @cAgentCodeIn, @cSyncRefRowID
			END
			CLOSE curDtlDataSet
			DEALLOCATE curDtlDataSet

		END

		-- Return RowID affected
		SELECT RowID = RowID
		FROM #sDataSet

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END
		 
		--2018.8.17 R#58071 生日系統需要拎mary 最新數據，Mary update 資料時要call 下 CRM SP
		-----------------------------------------------------------------------------------
	
        DECLARE @sAgentCodeIn VARCHAR(14);
		DECLARE @vAgent TABLE(wRowNum BIGINT IDENTITY(1, 1), wAgentCodeIn VARCHAR(14));

        -- 去重複戶口，同一個戶口不需要重複Call
		WITH cteAgentList AS(
		  SELECT wAgentCodeIn FROM #sDataSet
		  UNION
		  SELECT maf.wAgentCodeIn	FROM #sDtlDataSet sdds
			INNER JOIN dbo.mAgentFollow maf ON maf.RowID = sdds.wAgentFollowRid
		)
        INSERT INTO @vAgent(wAgentCodeIn)
        SELECT DISTINCT wAgentCodeIn FROM cteAgentList;

        SET @sRecCount = (SELECT COUNT(1) FROM @vAgent);
		SET @sRuningIndex = 1;
        
		WHILE @sRuningIndex <= @sRecCount
		BEGIN		
			SELECT @sAgentCodeIn= wAgentCodeIn 
			FROM  @vAgent 			    				
			WHERE wRowNum = @sRuningIndex 			
            
			EXEC [CRM].[spa].[SetVIPPersonForAgent] @sAgentCodeIn	
			SET @sRuningIndex =  @sRuningIndex + 1;					
		END

        -- 2019-04-11: OP#25968，當跟進人更改後，操作上會做成多少人需要更新投訴/需求Summary到SunPeople
        EXEC spa.SUNMD_SetAgentFollowAssistantMonitorSummary @pOldAgentFollowUsrXML = @vOldAgentFollowUsrXML;

		IF @pIsSyncToSUNPBX =1
		BEGIN
			EXEC [spa].[SetSyncApiToSUNPBX] @pAgentCodeIn
		END
        
        -----------------------------------------------------------------------------------
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#tmpCountLst') IS NOT NULL
	DROP TABLE #tmpCountLst
END


GO
