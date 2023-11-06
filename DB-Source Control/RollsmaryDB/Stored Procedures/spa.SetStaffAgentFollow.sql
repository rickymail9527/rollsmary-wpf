SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** mAgentFollow ****/
CREATE PROCEDURE [spa].[SetStaffAgentFollow] (
    /*
		版面: 代理跟進記錄
	*/
    @pXML		  XML,
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pUpdBy	  BIGINT,
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;



    DECLARE
	   @sHdrTableName	VARCHAR(50) = 'mAgentFollow', -- For RowID
	   @sDtlTableName	VARCHAR(50) = 'mAgentFollowDtl',
	   @sBeginTranCount INT		  = 0,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sHdrRowID		BIGINT	  = 0,
	   @sDtlRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sLoopStart		INT		  = 1,
	   @sUpdDt		DATETIME2	  = dbo.fnUTC8Now(),
	   @stmpCount INT = 0,
	   @sTmpDtlRowID BIGINT = 0 ,
	   @pIsSyncToSUNPBX BIT =0,
	   @pAgentCodeIn VARCHAR(14);
    DECLARE @sReturnRowID TABLE (RowID BIGINT);

	DECLARE @sAgentCodeInSyncToSUNPBX TABLE(
		wAgentCodeIn VARCHAR(14)
	)

	DECLARE
		@sSyncUrl nvarchar(3000),
		@sApiName varchar(50) = '',
        @sDataStr nvarchar(max) = '',
		@sSyncRefRowID BIGINT,
		@sUsrRid BIGINT = 0

    -- For dbml 
    /*
	SELECT RowID 
	FROM @sReturnRowID
	return
	--*/

    SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';

	/* Api info */
	SET @sApiName = 'RemoveAgentFollow'	
	SET @sSyncUrl = dbo.fnTrim(ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SunFinance_RemoveAgentFollow_URL'), ''));


    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    BEGIN TRY

	   --  Set_SetUsrSMSTel
	   SELECT
		  wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
		  *
	   INTO #sDataSet_SetStaffFollow
	   FROM
		  OPENXML(@sDocHandle, 'DataSet/Record', 1)
		  WITH (	 RowID BIGINT,
				 wAgentFollowRid BIGINT,
				 wAgentCodeIn VARCHAR(14),
				 wDeptRid BIGINT,
				 wTeamRid BIGINT,
				 wUsrRid BIGINT,
				 wStatus CHAR(1),
				 wUpdBy BIGINT,
				 wUpdDt DATETIME2(7),
				 wYearMth VARCHAR(6),
				 wIsMainInCharge CHAR(1),
				 wIsComm CHAR(1),
				 wIsNewComm CHAR(1),
				 RecordState CHAR
			  );

	   UPDATE tmp
	   SET wAgentFollowRid = maf.RowID
	   FROM #sDataSet_SetStaffFollow tmp
	   INNER JOIN dbo.mAgentFollow maf ON maf.wAgentCodeIn = tmp.wAgentCodeIn
								   AND maf.wDeptRid = tmp.wDeptRid
								   AND maf.wTeamRid = tmp.wTeamRid
								   AND maf.wStatus = 'A'
								   AND maf.wYearMth = '';

	   UPDATE tmp
	   SET RowID = mafd.RowID
	   FROM #sDataSet_SetStaffFollow tmp
	   INNER JOIN dbo.mAgentFollowDtl mafd ON tmp.wAgentFollowRid = mafd.wAgentFollowRid
									  AND mafd.wUsrRid = tmp.wUsrRid
									  AND mafd.wStatus = 'A'
									  AND mafd.wYearMth = '';

	   --SELECT * FROM #sDataSet_SetStaffFollow;

	   DECLARE @sActiveCount INT = 0;

	   DECLARE @tmpHdrRowID AS TABLE
       (
			RowID BIGINT
	   );

	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SET @sLoopStart = 1;
	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sDataSet_SetStaffFollow))
	   BEGIN
	   
	  --error checking
	  IF((SELECT TOP 1 wIsComm FROM #sDataSet_SetStaffFollow tmp) = 'Y')
	  BEGIN
		--  SELECT @stmpCount = COUNT(*) 
		--  FROM mAgentFollowdtl dtl INNER JOIN #sDataSet_SetStaffFollow sf 
		--  ON 
		--	 dtl.wStatus = sf.wStatus 
		--	AND dtl.wYearMth = sf.wYearMth
		--	AND dtl.wIsComm = sf.wIsComm
		--  INNER JOIN mAgentFollow maf ON dtl.wAgentFollowRid = maf.RowID
		--;

		SELECT @sTmpDtlRowID = Rowid FROM mAgentFollow WHERE rowid = (
			SELECT wAgentFollowRid FROM #sDataSet_SetStaffFollow  WHERE wRowNum = @sLoopStart
		);
        
		SELECT @stmpCount = COUNT(*)  FROM mAgentFollow maF INNER JOIN dbo.mAgentFollow maF1
		ON 
			maf.wStatus = maf1.wStatus AND
			maf.wAgentCodeIn = maf1.wAgentCodeIn AND
			maf.wDeptRid = maf1.wDeptRid AND
			maf.wTeamRid = maf1.wTeamRid AND
			maf.wStatus = maf1.wStatus AND
			maf.wYearMth = maf1.wYearMth
		WHERE maF1.RowID = @sTmpDtlRowID

			IF(@stmpCount > 1)
			BEGIN
				RAISERROR (N'已有多於一位業績歸屬', 16, 1);
			END;



	  END;
      

	  IF (SELECT RecordState FROM #sDataSet_SetStaffFollow WHERE wRowNum = @sLoopStart) = 'I'
		  BEGIN

			 IF ISNULL((SELECT wAgentFollowRid FROM #sDataSet_SetStaffFollow WHERE wRowNum = @sLoopStart), 0) = 0
			 BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sHdrTableName, @sHdrRowID OUTPUT;

				INSERT INTO dbo.mAgentFollow (   RowID,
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
				SELECT
				    @sHdrRowID,
				    @sUpdDt,
				    tmp.wAgentCodeIn,
				    tmp.wDeptRid,
				    tmp.wTeamRid,
				    'A',
				    @pUpdBy,
				    @sUpdDt,
				    '',
				    @sHdrRowID
				FROM #sDataSet_SetStaffFollow tmp
				WHERE wRowNum = @sLoopStart
					 AND ISNULL(wAgentFollowRid, 0) = 0;

				UPDATE tmp
				SET wAgentFollowRid = @sHdrRowID
				FROM #sDataSet_SetStaffFollow tmp
				WHERE wRowNum = @sLoopStart
					 AND ISNULL(wAgentFollowRid, 0) = 0;
			 END;
			 
			 SET @pIsSyncToSUNPBX=1;
			 INSERT INTO @sAgentCodeInSyncToSUNPBX
	     	 SELECT tmp.wAgentCodeIn FROM #sDataSet_SetStaffFollow tmp WHERE tmp.wRowNum = @sLoopStart;
			    
			 EXEC spa.GetRowID @pMainCompNo, @sDtlTableName, @sDtlRowID OUTPUT;
			 INSERT INTO dbo.mAgentFollowDtl (	  RowID,
										  wAgentFollowRid,
										  wUsrRid,
										  wStatus,
										  wUpdBy,
										  wUpdDt,
										  wYearMth,
										  wOrgRID,
										  wIsMainInCharge,
										  wCurDateTime,
										  wIsComm
									   )
			 SELECT
				@sDtlRowID,
				wAgentFollowRid,
				tmp.wUsrRid,
				tmp.wStatus,
				@pUpdBy,
				@sUpdDt,
				'',
				@sDtlRowID,
				tmp.wIsMainInCharge,
				GETDATE(),
				tmp.wIsComm
			 FROM #sDataSet_SetStaffFollow tmp
			 WHERE wRowNum = @sLoopStart
				  AND ISNULL(RowID, 0) = 0;


			-- Reset IsMainInCharge and wIsComm to 'N'
			 INSERT INTO @tmpHdrRowID 
			 SELECT DISTINCT maf.wOrgRID AS RowID 
			 FROM #sDataSet_SetStaffFollow ds INNER JOIN dbo.mAgentFollow maf ON ds.wAgentCodeIn = maf.wAgentCodeIn
			 WHERE wRowNum = @sLoopStart AND maf.wYearMth='';

			IF((SELECT TOP 1 wIsMainInCharge FROM #sDataSet_SetStaffFollow tmp WHERE tmp.wRowNum=@sLoopStart) = 'Y')
			 BEGIN
			 
				 UPDATE mafd
				 SET mafd.wIsMainInCharge = 'N'
				 FROM #sDataSet_SetStaffFollow tmpStaffFollow  
				 INNER JOIN dbo.mAgentFollowDtl AS mafd ON tmpStaffFollow.wAgentFollowRid = mafd.wAgentFollowRid 
				  WHERE mafd.wIsMainInCharge = 'Y'						
						 AND mafd.wStatus = 'A'
						 AND mafd.wYearMth = ''
					     AND tmpStaffFollow.wRowNum=@sLoopStart
						  AND mafd.RowID != @sDtlRowID;		
			END;

			IF((SELECT TOP 1 wIsComm FROM #sDataSet_SetStaffFollow tmp) = 'Y')
			BEGIN
				 UPDATE mafd
				 SET mafd.wIsComm = 'N'
				 FROM #sDataSet_SetStaffFollow AS tmpStaffFollow 		
				 INNER JOIN dbo.mAgentFollow maf ON maf.wDeptRid= tmpStaffFollow.wDeptRid  AND maf.wAgentCodeIn=tmpStaffFollow.wAgentCodeIn AND maf.wYearMth=''
				 INNER JOIN dbo.mAgentFollowDtl AS mafd ON maf.wOrgRID = mafd.wAgentFollowRid 
				 WHERE mafd.wIsComm = 'Y'							
						 AND mafd.RowID != @sDtlRowID;
			 END;

		  END;
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetStaffFollow WHERE wRowNum = @sLoopStart) = 'U'
		  BEGIN


		  --handle new commset
		  IF((SELECT TOP 1 wIsNewComm FROM #sDataSet_SetStaffFollow tmp WHERE wRowNum = @sLoopStart) = 'Y')
		  BEGIN
			 --DELETE FROM mAgentFollowdtl 
			 --WHERE RowID = (SELECT RowID FROM #sDataSet_SetStaffFollow tmp WHERE tmp.wRowNum = @sLoopStart);

			 
			 SET @pIsSyncToSUNPBX=1;
			 INSERT INTO @sAgentCodeInSyncToSUNPBX
	     	 SELECT tmp.wAgentCodeIn FROM #sDataSet_SetStaffFollow tmp WHERE tmp.wRowNum = @sLoopStart;

			 UPDATE mAgentFollowdtl SET wStatus = 'T', wIsComm = 'N' WHERE RowID = (SELECT RowID FROM #sDataSet_SetStaffFollow tmp WHERE tmp.wRowNum = @sLoopStart);

			 EXEC spa.GetRowID @pMainCompNo, @sDtlTableName, @sDtlRowID OUTPUT;
			 INSERT INTO dbo.mAgentFollowDtl (RowID,wAgentFollowRid,wUsrRid,wStatus,wUpdBy,wUpdDt,wYearMth,
										  wOrgRID,wIsMainInCharge,wCurDateTime,wIsComm)
			 SELECT
				@sDtlRowID,
				wAgentFollowRid,
				tmp.wUsrRid,
				tmp.wStatus,
				@pUpdBy,
				@sUpdDt,
				'',
				@sDtlRowID,
				tmp.wIsMainInCharge,
				GETDATE(),
				tmp.wIsComm
			 FROM #sDataSet_SetStaffFollow tmp
			 WHERE wRowNum = @sLoopStart AND ISNULL(RowID, 0) = 0;		
			END;

		    SELECT @sDtlRowID = tmp.RowID FROM #sDataSet_SetStaffFollow tmp;

			DECLARE @pIsMainInCharge_org CHAR(1)='',
					@pIsMainInCharge_new CHAR(1);

			SELECT @pIsMainInCharge_org=mafd.wIsMainInCharge,
					@pIsMainInCharge_new=tmp.wIsMainInCharge 
			FROM dbo.mAgentFollowDtl mafD INNER JOIN #sDataSet_SetStaffFollow tmp ON mafD.RowID = tmp.RowID
			 WHERE tmp.wRowNum = @sLoopStart;

			 IF @pIsMainInCharge_org<>@pIsMainInCharge_new
			 BEGIN
				  SET @pIsSyncToSUNPBX=1;
				 INSERT INTO @sAgentCodeInSyncToSUNPBX
	     		 SELECT tmp.wAgentCodeIn FROM #sDataSet_SetStaffFollow tmp WHERE tmp.wRowNum = @sLoopStart;
			 END

			UPDATE mafDtl
			 SET
				wAgentFollowRid = tmp.wAgentFollowRid,
				wUsrRid = tmp.wUsrRid,
				wStatus = tmp.wStatus,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = @sUpdDt,
				wYearMth = tmp.wYearMth,
				--wOrgRID = tmp.wOrgRID,
				wIsMainInCharge = tmp.wIsMainInCharge,
				--wCurDateTime = mafDtl.wCurDateTime,
				wIsComm = tmp.wIsComm
			 FROM dbo.mAgentFollowDtl mafDtl
			 INNER JOIN #sDataSet_SetStaffFollow tmp ON mafDtl.RowID = tmp.RowID
			 WHERE tmp.wRowNum = @sLoopStart;
			 

			 UPDATE maf
			 SET
				--wCurDateTime = tmp.wCurDateTime,
				wAgentCodeIn = tmp.wAgentCodeIn,
				wDeptRid = tmp.wDeptRid,
				wTeamRid = tmp.wTeamRid,
				wStatus = tmp.wStatus,
				wUpdBy = @pUpdBy,
				wUpdDt = @sUpdDt,
				wYearMth = tmp.wYearMth
			 --wOrgRID = tmp.wOrgRID
			 FROM dbo.mAgentFollow maf
			 INNER JOIN #sDataSet_SetStaffFollow tmp ON maf.RowID = tmp.wAgentFollowRid
			 WHERE tmp.wRowNum = @sLoopStart;

			 -- Reset Other IsMainInCharge to 'N'
			 INSERT INTO @tmpHdrRowID 
			 SELECT DISTINCT maf.wOrgRID AS RowID
			 FROM #sDataSet_SetStaffFollow ds INNER JOIN dbo.mAgentFollow maf ON ds.wAgentCodeIn = maf.wAgentCodeIn
			 WHERE ds.wRowNum = @sLoopStart AND maf.wYearMth='';

			IF((SELECT TOP 1 wIsMainInCharge FROM #sDataSet_SetStaffFollow tmp WHERE tmp.wRowNum=@sLoopStart) = 'Y')
			 BEGIN
			 
				 UPDATE mafd
				 SET mafd.wIsMainInCharge = 'N'
				 FROM #sDataSet_SetStaffFollow tmpStaffFollow  
				 INNER JOIN dbo.mAgentFollowDtl AS mafd ON tmpStaffFollow.wAgentFollowRid = mafd.wAgentFollowRid 
				    	  WHERE mafd.wIsMainInCharge = 'Y'						
						 AND mafd.wStatus = 'A'
						 AND mafd.wYearMth = ''
					     AND tmpStaffFollow.wRowNum=@sLoopStart
						  AND mafd.RowID != @sDtlRowID;		
			END;

			IF((SELECT TOP 1 wIsComm FROM #sDataSet_SetStaffFollow tmp  WHERE tmp.wRowNum=@sLoopStart) = 'Y')
			BEGIN
				 UPDATE mafd
				 SET mafd.wIsComm = 'N'
				 FROM #sDataSet_SetStaffFollow AS tmpStaffFollow 		
				 INNER JOIN dbo.mAgentFollow maf ON maf.wDeptRid= tmpStaffFollow.wDeptRid  AND maf.wAgentCodeIn=tmpStaffFollow.wAgentCodeIn AND maf.wYearMth=''
				 INNER JOIN dbo.mAgentFollowDtl AS mafd ON maf.wOrgRID = mafd.wAgentFollowRid 
				 WHERE mafd.wIsComm = 'Y'							
						 AND mafd.RowID != @sDtlRowID;
			 END;
                     

		  END;


		  -----------------------------------------------------------
		  -- #Delete
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetStaffFollow WHERE wRowNum = @sLoopStart) = 'D'
		  BEGIN

		  		
				 SET @pIsSyncToSUNPBX=1;
				 INSERT INTO @sAgentCodeInSyncToSUNPBX
	     		 SELECT tmp.wAgentCodeIn FROM #sDataSet_SetStaffFollow tmp WHERE tmp.wRowNum = @sLoopStart;
		
			--Delete mean update wExpireDate to now

			 UPDATE mafd
			 SET
				--wAgentFollowRid = tmp.wAgentFollowRid,
				--   wUsrRid = tmp.wUsrRid,
				wStatus = 'T',
				wIsMainInCharge = 'N',
				wUpdBy = @pUpdBy,
				wUpdDt = @sUpdDt
			 FROM dbo.mAgentFollowDtl mafd
			 INNER JOIN #sDataSet_SetStaffFollow tmp ON mafd.RowID = tmp.RowID
			 WHERE tmp.wRowNum = @sLoopStart;

			 SET @sActiveCount = 0;
			 SELECT @sActiveCount = COUNT(1)
			 FROM #sDataSet_SetStaffFollow sdds
			 INNER JOIN dbo.mAgentFollow maf ON maf.RowID = sdds.wAgentFollowRid
			 LEFT JOIN dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID
			 WHERE mafd.wStatus = 'A'
				  AND sdds.RecordState = 'D'
				  AND sdds.wRowNum = @sLoopStart
			 GROUP BY maf.RowID;

			 IF (@sActiveCount < 1)
			 BEGIN
				UPDATE maf
				SET maf.wStatus = 'T'
				FROM #sDataSet_SetStaffFollow sdds
				INNER JOIN dbo.mAgentFollow maf ON maf.RowID = sdds.wAgentFollowRid
				WHERE sdds.wRowNum = @sLoopStart;
			 END;


			SELECT @pAgentCodeIn = tmp.wAgentCodeIn, @sUsrRid = tmp.wUsrRid, @sSyncRefRowID = tmp.wAgentFollowRid FROM #sDataSet_SetStaffFollow tmp WHERE tmp.wRowNum = @sLoopStart;

		  END;

		  SET @sLoopStart = @sLoopStart + 1;

	   END;

	   -- Update AgentFollow To 'T' if there is no available Dtl record
	   BEGIN
	       UPDATE maf SET maf.wStatus = 'T'
		  FROM dbo.mAgentFollow AS maf
		  INNER JOIN #sDataSet_SetStaffFollow AS sdsssf ON sdsssf.wAgentFollowRid = maf.RowID
		  LEFT JOIN dbo.mAgentFollowDtl AS mafd ON mafd.wAgentFollowRid = maf.RowID
										   AND mafd.wStatus = 'A'
										   AND mafd.wYearMth = ''
		  WHERE maf.wStatus = 'A'
			   AND maf.wYearMth = ''
			   AND mafd.RowID IS NULL;
	   END


	    IF @pIsSyncToSUNPBX =1
		BEGIN							
				DECLARE MY_CURSOR CURSOR 
				LOCAL STATIC READ_ONLY FORWARD_ONLY
				FOR 
				SELECT DISTINCT wAgentCodeIn 
				FROM @sAgentCodeInSyncToSUNPBX

				OPEN MY_CURSOR
				FETCH NEXT FROM MY_CURSOR INTO @pAgentCodeIn
				WHILE @@FETCH_STATUS = 0
				BEGIN 					
					EXEC [spa].[SetSyncApiToSUNPBX] @pAgentCodeIn
					FETCH NEXT FROM MY_CURSOR INTO @pAgentCodeIn
				END
				CLOSE MY_CURSOR
				DEALLOCATE MY_CURSOR			
		END


			---------------------------------------------------------------------
			-- #ApiLog . Write
			DECLARE @cAgentCodeIn VARCHAR(14), @sUsrRidStr VARCHAR(MAX), @cSyncRefRowID BIGINT, @cDailCode VARCHAR(5), @cTel VARCHAR(20)
			
			DECLARE curDtlDataSet CURSOR FOR
			SELECT maf.wAgentCodeIn, ds.wAgentFollowRid
			FROM #sDataSet_SetStaffFollow ds
			INNER JOIN dbo.mAgentFollow maf ON ds.wAgentFollowRid = maf.RowID WHERE ds.RecordState = 'D'
			GROUP BY maf.wAgentCodeIn, ds.wAgentFollowRid

			OPEN curDtlDataSet
			FETCH NEXT FROM curDtlDataSet INTO @cAgentCodeIn, @cSyncRefRowID
			WHILE @@FETCH_STATUS = 0 BEGIN
				
				-- UsrRidStr
				SELECT @sUsrRidStr = CONCAT('"', STRING_AGG(ds.wUsrRid, '","') WITHIN GROUP (ORDER BY ds.wUsrRid) ,'"')
				FROM #sDataSet_SetStaffFollow ds INNER JOIN RollsMary.dbo.mAgentFollow maf ON ds.wAgentFollowRid = maf.RowID  
				WHERE maf.wAgentCodeIn = @cAgentCodeIn AND ds.wAgentFollowRid = @cSyncRefRowID AND ds.RecordState = 'D'
				GROUP BY maf.wAgentCodeIn, ds.wAgentFollowRid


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
						FROM #sDataSet_SetStaffFollow sd 
						LEFT JOIN cteOtherAgentFollow caf ON caf.wUsrRid = sd.wUsrRid
						WHERE sd.wAgentFollowRid = @cSyncRefRowID AND sd.RecordState = 'D' AND caf.wUsrRid IS NULL
						GROUP BY sd.wAgentFollowRid, sd.wUsrRid

					END ELSE BEGIN
						SELECT @sUsrRidStr = CONCAT('"', STRING_AGG(sd.wUsrRid, '","') WITHIN GROUP (ORDER BY sd.wUsrRid) ,'"')
						FROM #sDataSet_SetStaffFollow sd 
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
			-----------------------------------


	   -- Return RowID affected
	   SELECT RowID = RowID FROM #sDataSet_SetStaffFollow;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;
    END TRY
    BEGIN CATCH
	   DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage NVARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  NVARCHAR(4000);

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
		 AND (   @xstate = 1
			    OR @xstate = -1
			)
	   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;

	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;
END;



GO
