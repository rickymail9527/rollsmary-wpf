SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiSet].[SUNMD_SetProcessMDContactNotesV2] (
    /*
		SUN MD 2.4 Set MDContactNotes

		EXEC [apiSet].[SUNMD_SetProcessMDContactNotes] N'<DataSet>
  <Record RowID="0" wTranNo="10000000010041" wContactRemark="AABq" wOnSiteRemark="Test_1" wOnSiteContactBy="70000000010000" wMDFollowBy="0" wMDUpdBy="1000000124"
  wPublicIP = "2.2.2.3" wOnSitePublicIP="2.2.2.2"
   />
</DataSet>', N'<DataSet>
  <Record RowID="222" wMDContactNotesRid="0" wCategory="MD_SERCOUNTER" wOption="PRESENT_GIFT" wValue="N" />
</DataSet>', 0, ''
	*/
    @pXML AS  XML,
	@pDtlXML AS XML,
    @pErrCode INT		   = 0 OUTPUT,
    @pErrMsg  NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    DECLARE
	   @sDocHandle	  INT,
	   @sDtlDocHandle			INT,
	   @sBeginTranCount INT   = 0,
	   @sRecCount	  INT	  = 0,
	   @sRuningIndex INT	  = 1,
	   @sRowID	  BIGINT	  = 0,
	   @sMDContactRid BIGINT = 0,
	   @sActionType	CHAR(1),
	   @sNow		  DATETIME2 = dbo.fnUTC8Now(),
	   @sCompNo_FromXML INT,
	   @sIsSaveHist CHAR(1) = 'Y',
	   @sIsEditbyMDFollow CHAR(1) ='Y'  --Y/N
	   ;

	DECLARE @sLimitedHrs INT = 2;

    DECLARE @sRtn TABLE (RowID BIGINT);

    --SELECT RowID FROM @sRtn AS sr; RETURN;

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	Create table #sAgentSet
	(
		wAgentCodeIn varchar(14)
	);

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eMDContactNotes
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sContactDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
			RowID bigint, 
			wCompNo INT,
			wAgentType varchar (15) ,
			wTranNo VARCHAR(14),
			wContactRemark nvarchar (3800) ,
			wOnSiteRemark NVARCHAR(3800),wFieldIdentity VARCHAR(15),wOnSiteContactBy bigint, 
			wMDFollowBy bigint, wMDUpdBy bigint, wMDUpdDt DATETIME2,
			 wPublicIP VARCHAR(50), wOnSitePublicIP VARCHAR(50), 
			 wFollowLatitude numeric(11, 6), wFollowLongitude numeric(11, 6), 
			 wOnSiteLatitude numeric(11, 6), wOnSiteLongitude numeric(11, 6),
			 wAuthIdentity VARCHAR(15), wAuthNickname NVARCHAR(50),
			 wMDAgentType VARCHAR(15),
			 wIsAbsent CHAR(1),  -- added on 20/10/2020
			 wAbsentRemark NVARCHAR(3800) -- added on 20/10/2020
	)

	SELECT @sActionType = CASE WHEN ISNULL(emn.RowID, 0) = 0 THEN 'I' ELSE 'U' END
	FROM #sContactDataSet ds
	LEFT JOIN dbo.eMDContactNotes emn
		ON ds.wTranNo = emn.wRollTranNo;

	Declare @sAuthIdentity VARCHAR(15), @sAuthNickname NVARCHAR(50);
	SELECT @sAuthIdentity = wAuthIdentity,  @sAuthNickname = wAuthNickname FROM #sContactDataSet;

	SELECT TOP 1 @sCompNo_FromXML = wCompNo FROM #sContactDataSet;

	--
	EXEC sp_xml_preparedocument @sDtlDocHandle OUTPUT, @pDtlXML

	--  eMDContactNotesDtl
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDtlDataSet
	FROM OPENXML (@sDtlDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint, wMDContactNotesRid bigint, wCategory varchar (30) , 
		wOption varchar (30) , wValue varchar (30) , RecordState VARCHAR(1)
	)

	--SELECT * FROM #sDtlDataSet

	BEGIN TRY

		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		-- 12-8...離場客..接觸時間由2hr 改為4
		SELECT @sLimitedHrs = IIF(DATEPART(HOUR, ert.wOutDateTime) BETWEEN 0 AND 7, 4, 2)
		FROM #sContactDataSet AS ds
		INNER JOIN dbo.eRollTran AS ert
			ON ds.wTranNo = ert.wTranNo;

		IF (
			 SELECT COUNT(0) 
			 FROM #sContactDataSet AS ds
			 INNER JOIN dbo.eRollTran ert ON ds.wTranNo = ert.wTranNo
			 WHERE DATEADD(HOUR, @sLimitedHrs, ert.wOutDateTime) <= @sNow) > 0 BEGIN

			 set @pErrCode = 9999
			 set @pErrMsg = N'離場已超過' + CAST(@sLimitedHrs AS NVARCHAR(2)) + N'小時,不能編輯'
			 RAISERROR (@pErrMsg, 11, 1)

		END

		IF (SELECT COUNT(0) 
			 FROM   #sContactDataSet AS ds LEFT JOIN
				    dbo.eRollTran AS eRT ON eRT.wTranNo = ds.wTranNo  LEFT JOIN
				    dbo.mCompanyPublicIP AS mCPIP ON eRT.wCompNo = mCPIP.wCompNo AND mCPIP.wStatus = 'A'  LEFT JOIN 
					dbo.mCompanyCoverage AS cc ON eRT.wCompNo = cc.wCompNo AND cc.wStatus = 'A' 	 
			   ) = 0
	    BEGIN

			 set @pErrCode = 9999
			 set @pErrMsg = N'TranNo記錄有問題,不能編輯'
			 RAISERROR (@pErrMsg, 11, 1)

	    END

		IF @sActionType = 'I' BEGIN 
			SELECT @sMDContactRid = emn.RowID  
				FROM #sContactDataSet ds
				LEFT JOIN dbo.eMDContactNotes emn ON ds.wTranNo = emn.wRollTranNo

			IF ISNULL(@sMDContactRid,0) > 0 BEGIN
				set @pErrCode = 9999
				set @pErrMsg = N'記錄已存在'
				RAISERROR (@pErrMsg, 11, 1)
			END
		END

		IF ISNULL(@sAuthIdentity , '') <> '' AND ISNULL(@sAuthNickname , '') <> ''AND ISNULL(@sAuthIdentity , '') <> 'AGENT'
		BEGIN

			IF (SELECT COUNT(0) 
				 FROM   #sContactDataSet AS ds INNER JOIN
						dbo.eRollTran AS eRT ON eRT.wTranNo = ds.wTranNo INNER JOIN
						dbo.mAgent AS ma ON ma.wUpLvlAgentCodeIn = eRT.wAgentCodeIn AND ma.wStatus ='A'  AND ma.wAuthIdentity = ds.wAuthIdentity
				   ) = 0
			BEGIN

				 set @pErrCode = 9999
				 set @pErrMsg = N'授權人不存在,不能編輯Nickname欄位'
				 RAISERROR (@pErrMsg, 11, 1)

			END

		END

		IF EXISTS (SELECT * FROM #sContactDataSet WHERE wMDFollowBy IS NOT NULL AND (ISNULL(wFollowLatitude,0) = 0  OR ISNULL(wFollowLongitude, 0) = 0))
		BEGIN
				 set @pErrCode = 9999
				 set @pErrMsg = N'輸入坐標有問題'
				 RAISERROR (@pErrMsg, 11, 1)
		END 

		IF EXISTS (SELECT * FROM #sContactDataSet scds WHERE scds.wIsAbsent = 'N' AND  scds.wMDAgentType = '')
		BEGIN
			SET @pErrCode = 1006
			SET @pErrMsg = N'未勾選不能在場接觸時,本場身份為必填'
			RAISERROR (@pErrMsg, 11, 1)
		END


		IF EXISTS (SELECT * FROM #sContactDataSet scds WHERE scds.wIsAbsent = 'Y' AND scds.wAbsentRemark = '')
		BEGIN
			SET @pErrCode = 1007
			SET @pErrMsg = N'勾選不能在場接觸時,不在場接觸原因為必填'
			RAISERROR (@pErrMsg, 11, 1)
		END

		--IF EXISTS (SELECT * FROM #sContactDataSet WHERE wOnSiteContactBy IS NOT NULL AND (ISNULL(wOnSiteLatitude,0) = 0  OR ISNULL(wOnSiteLongitude, 0) = 0)) 
		--BEGIN
		--		 set @pErrCode = 9999
		--		 set @pErrMsg = N'輸入坐標有問題'
		--		 RAISERROR (@pErrMsg, 11, 1)
		--END 

		DECLARE @sContext_info varbinary(128)
		SET @sContext_info = cast('SUNMD_SetProcessMDContactNotesV2' as varbinary(128))
		SET Context_info @sContext_info;



		DECLARE @pIsValid AS CHAR(1) = 'N';
		DECLARE @pIsValidGPS AS CHAR(1) = '';

		IF (EXISTS(SELECT * FROM #sContactDataSet WHERE wMDFollowBy IS NOT NULL))
		BEGIN
		SET @sIsEditbyMDFollow = 'Y'
		END
        ELSE
		BEGIN
        SET @sIsEditbyMDFollow = 'N'
		END

		IF (@sActionType='U' AND @sIsEditbyMDFollow='N')
		Begin
		   SET @pIsValidGPS= (SELECT wIsValidGPS FROM dbo.eMDContactNotes WHERE RowID =(SELECT RowID FROM #sContactDataSet))
        END
		ELSE
		BEGIN
		   SET @pIsValidGPS =''
		END

	    --IF @pIsEditbyMDFollow='Y'
	    --BEGIN

		IF (EXISTS(SELECT * FROM #sContactDataSet WHERE wMDFollowBy IS NOT NULL))
		BEGIN 


			IF (
				(SELECT COUNT(0) FROM #sContactDataSet ds
				INNER JOIN dbo.eRollTran AS eRT ON eRT.wTranNo = ds.wTranNo
				INNER JOIN dbo.mCompanyCoverage cc
				ON eRT.wCompNo = cc.wCompNo AND cc.wStatus = 'A'
				WHERE cc.wRadius > geography::Point(cc.wLatitude, cc.wLongitude, 4326).STDistance(geography::Point(ds.wFollowLatitude, ds.wFollowLongitude, 4326))
				) > 0 

				OR

				(SELECT COUNT(0) FROM #sContactDataSet ds
				INNER JOIN dbo.eRollTran AS eRT ON eRT.wTranNo = ds.wTranNo
				 INNER JOIN mCompanyPublicIP AS mCPIP 
				 ON mCPIP.wCompNo = eRT.wCompNo AND mCPIP.wStatus = 'A' AND mCPIP.wSitePublicIP = ds.wPublicIP
				) > 0

			 )
			BEGIN
				SET @pIsValid = 'Y'
				SET @pIsValidGPS = 'Y'
			END;
			ELSE
			BEGIN
			    SET @pIsValidGPS = 'N'

				IF 
					( SELECT IIF((@sIsEditbyMDFollow='Y' AND ISNULL(ds.wMDFollowBy,0)<>0),'SunPeople',CASE WHEN ISNULL(et.RowID ,-1) = -1 THEN '' ELSE et.wFollowInputType END) 
					FROM #sContactDataSet ds 
					LEFT JOIN eMDContactNotes AS et ON ds.wTranNo = et.wRollTranNo
					WHERE ds.wIsAbsent = 'N')= 'SunPeople' 
				BEGIN
					SET @pErrCode = 1008
					SET @pErrMsg = N'現時位置不在客人所在場館內，無法提交。'
					RAISERROR (@pErrMsg, 11, 1)
				END
			END
		END 
		ELSE
		BEGIN
			SET @pIsValid = 'N'
			SET @pIsValidGPS = ''
		END

		-- add on 20/10/2020
		--IF (
		--(
		--	( SELECT IIF((@sIsEditbyMDFollow='Y' AND ISNULL(ds.wMDFollowBy,0)<>0),'SunPeople',CASE WHEN ISNULL(et.RowID ,-1) = -1 THEN '' ELSE et.wFollowInputType END) 
		--	FROM #sContactDataSet ds 
		--	LEFT JOIN eMDContactNotes AS et ON ds.wTranNo = et.wRollTranNo
		--	WHERE ds.wIsAbsent = 'N')= 'SunPeople' 
			
		--)
		--AND 
		--	((SELECT COUNT(0) FROM #sContactDataSet ds
		--	INNER JOIN dbo.eRollTran AS eRT ON eRT.wTranNo = ds.wTranNo
		--	INNER JOIN dbo.mCompanyCoverage cc
		--	ON eRT.wCompNo = cc.wCompNo AND cc.wStatus = 'A'
		--	WHERE cc.wRadius < geography::Point(cc.wLatitude, cc.wLongitude, 4326).STDistance(geography::Point(ds.wFollowLatitude, ds.wFollowLongitude, 4326))
		--	) > 0 

		--	OR

		--	(SELECT COUNT(0) FROM #sContactDataSet ds
		--	INNER JOIN dbo.eRollTran AS eRT ON eRT.wTranNo = ds.wTranNo
		--	INNER JOIN mCompanyPublicIP AS mCPIP 
		--	ON mCPIP.wCompNo = eRT.wCompNo AND mCPIP.wStatus = 'A' AND mCPIP.wSitePublicIP = ds.wPublicIP
		--	) = 0)
		--)
		--BEGIN
		--		 SET @pErrCode = 1008
		--		 SET @pErrMsg = N'現時位置不在客人所在場館內，無法提交。'
		--		 RAISERROR (@pErrMsg, 11, 1)
		--END 

		--END

		--OP#19742, 為了Save Hist表，先判斷和舊數據是否相同
		 IF (@sActionType = 'U') BEGIN
	       IF EXISTS (SELECT 1 FROM #sContactDataSet n 
			   INNER JOIN  [dbo].[eMDContactNotes] o 
			    ON o.wRollTranNo = n.wTranNo
			   AND ISNULL(o.wAuthIdentity,'') = ISNULL(n.wAuthIdentity,'')
			   AND ISNULL(o.wContactRemark,'') = ISNULL(n.wContactRemark,'')
			   AND ISNULL(o.wOnSiteRemark,'') = ISNULL(n.wOnSiteRemark,'')
               AND ISNULL(o.wOnSiteContactBy, 0) = ISNULL(n.wOnSiteContactBy, 0) 
			   AND ISNULL(o.wFollowBy, 0) = ISNULL(n.wMDFollowBy, 0) 
			   AND ISNULL(o.wMDAgentType,'') =ISNULL( n.wMDAgentType,'')
			   AND ISNULL(o.wIsAbsent, 'N') = ISNULL(n.wIsAbsent, 'N') 
			   AND ISNULL(o.wAbsentRemark,'') =ISNULL( n.wAbsentRemark,'')) 
			   AND NOT EXISTS (SELECT 1 FROM #sDtlDataSet n 
			     INNER JOIN [dbo].[eMDContactNotesDtl] o 
							  ON  n.wCategory = o.wCategory
							 AND n.wOption = o.wOption 
							 AND ISNULL(n.wValue,'N') <> ISNULL(o.wValue,'N') 
				 INNER JOIN [dbo].[eMDContactNotes] md ON md.RowID = o.wMDContactNotesRid
				 INNER JOIN #sContactDataSet ds ON ds.wTranNo = md.wRollTranNo
			   ) BEGIN
			       SET @sIsSaveHist = 'N';
			   END
		 END 


		SET @pXML = (SELECT TOP 1
						et.RowID,
						ds.wTranNo AS wRollTranNo,
						'' AS wAgentType,
						'' AS wFieldIdentity,
						ds.wContactRemark AS wContactRemark,
						ds.wOnSiteRemark AS wOnSiteRemark,
						mou.RowID AS wOnSiteContactBy,
						mfu.RowID  AS wFollowBy,
						muu.RowID AS wUpdBy ,
						wUpdDt = @sNow,
						ISNULL(ds.wAuthIdentity, '') AS wAuthIdentity,
						--(CASE WHEN mCPIP.wSitePublicIP = ds.wPublicIP THEN 'Y' else @pIsValid END) AS wIsValid,
						CASE WHEN ISNULL(et.wIsValid,'N') = 'Y' THEN 'Y' ELSE @pIsValid END AS wIsValid,
						ds.wMDAgentType,
						IIF((@sIsEditbyMDFollow='Y' AND ISNULL(ds.wMDFollowBy,0)<>0),'SunPeople',CASE WHEN ISNULL(et.RowID ,-1) = -1 THEN '' ELSE et.wFollowInputType END) AS wFollowInputType,
		                IIF((@sIsEditbyMDFollow='N' AND ISNULL(ds.wOnSiteContactBy,0)<>0),'SunPeople',CASE WHEN ISNULL(et.RowID ,-1) = -1 THEN '' ELSE et.wOnSiteContactInputType END) AS wOnSiteContactInputType,
						--@pIsValidGPS AS wIsValidGPS,
						IIF((@sIsEditbyMDFollow='N' AND ISNULL(ds.wMDFollowBy,0)=0) AND ISNULL(et.wFollowInputType,'')='SunPeople',et.wIsValidGPS,@pIsValidGPS) AS wIsValidGPS,
						CASE WHEN ISNULL(et.RowID ,-1) = -1 THEN '' ELSE et.wRefTable END AS wRefTable,
						CASE WHEN ISNULL(et.RowID ,-1) = -1 THEN 0 ELSE et.wRefTable END AS wRefRID,
						ISNULL(ds.wIsAbsent, 'N') AS wIsAbsent, -- added on 20/10/2020
						ISNULL(ds.wAbsentRemark, '') AS wAbsentRemark, -- added on 20/10/2020
						RecordState = CASE WHEN ISNULL(et.RowID, -1) = -1 THEN 'I' ELSE 'U' END
					FROM #sContactDataSet AS ds
					LEFT JOIN eMDContactNotes AS et ON ds.wTranNo = et.wRollTranNo
					LEFT JOIN mUsr AS mou ON mou.RowID = ds.wOnSiteContactBy
					LEFT JOIN mUsr AS mfu ON mfu.RowID = ds.wMDFollowBy
					LEFT JOIN mUsr as muu ON muu.RowID = ds.wMDUpdBy
					LEFT JOIN eRollTran AS eRT ON eRT.wTranNo = ds.wTranNo --Fix Bug 2018-04-16 12:02 OP#17027  API : ApiSUNMD/v1/SetProcessMDContactNotes  result 是success 但是沒有生成記錄
					--LEFT JOIN eRollTran AS eRT ON eRT.wTranNo = et.wRollTranNo  --因為eMDContactNotes AS et新增時沒有數據, 再Join mCompanyPublicIP后 WHERE mCPIP.wStatus = 'A' @pXML就沒有數據
					--LEFT JOIN mCompanyPublicIP AS mCPIP ON eRT.wCompNo = mCPIP.wCompNo WHERE mCPIP.wStatus = 'A'
					FOR XML RAW('Record'), ROOT('DataSet')
				 );


		--INSERT INTO @sRtn
		INSERT INTO @sRtn
			        ( RowID )
		EXEC spa.SetMDContactNotes 
				@pXML = @pXML, -- xml			 
			    @pMainCompNo = @sCompNo_FromXML, -- int
			    @pTestMode = '0', -- varchar(64)
			    @pNonceToken = '',
				@pReturnResultSet = 'Y',
				@pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

		SELECT @sRowID = RowID FROM @sRtn

		--SELECT * FROM @sRtn AS sr;

		IF (@sActionType = 'I') BEGIN
			SET @pDtlXML=(SELECT dds.RowID,
								 @sRowID AS wMDContactNotesRid,
								 dds.wCategory, 
								 dds.wOption,
								 ISNULL(dds.wValue,'N') AS wValue, 
								 RecordState = 'I'
								 FROM #sDtlDataSet dds
								 ORDER BY RowID DESC
							FOR XML RAW('Record'),
								ROOT('DataSet'));
		END
		ELSE IF (@sActionType = 'U') BEGIN
			SET @pDtlXML=(SELECT dds.RowID,
								 @sRowID AS wMDContactNotesRid,
								 dds.wCategory, 
								 dds.wOption,
								 ISNULL(dds.wValue,'N') AS wValue, 
								 RecordState = CASE WHEN ISNULL(mcnd.RowID, -1) = -1 THEN 'I' ELSE 'U' END
								 FROM #sDtlDataSet dds
								 LEFT JOIN dbo.eMDContactNotesDtl mcnd ON mcnd.wCategory = dds.wCategory AND mcnd.wMDContactNotesRid = @sRowID
								 ORDER BY RowID DESC
							FOR XML RAW('Record'),
								ROOT('DataSet'));
		END

		EXEC spa.SetMDContactNotesDtl @pXML = @pDtlXML, -- xml
			@pMainCompNo = NULL, -- int
			@pTestMode = '0', -- varchar(64)
			@pNonceToken = '',
			@pReturnResultSet = 'N',
			@pErrCode = @pErrCode OUTPUT, -- int
			@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

 
       --OP#19742, Save To Hist
       IF @sIsSaveHist = 'Y' BEGIN
	      DECLARE @sRowIDHist BIGINT;
		  DECLARE @sReturnRowID TABLE (RowID BIGINT);

	      SET @pXML =(SELECT 
						0 AS RowID,	
						RowID AS wMDContactNotesRid,
						wRollTranNo,
						wAgentType ,
						wFieldIdentity ,
						wAuthIdentity,
						wContactRemark,
						wOnSiteRemark,
						wOnSiteContactBy ,
						wFollowBy,
						wFollowDt,
						wUpdBy ,
						wUpdDt,
						wIsValid,
						wMDAgentType,
						wFollowInputType,
		                wOnSiteContactInputType,
						wIsValidGPS,
						wRefRID,
						wRefTable,
						wIsAbsent,
						wAbsentRemark,
						'I' AS  RecordState
				FROM [dbo].[eMDContactNotes] WHERE RowID = @sRowID  ORDER BY RowID DESC
				FOR XML RAW('Record'),ROOT('DataSet'))

				INSERT INTO @sReturnRowID( RowID )
				EXEC spa.SetMDContactNotesHist @pXML = @pXML, -- xml			 
						@pMainCompNo = @sCompNo_FromXML, 
						@pTestMode = '0', 
						@pNonceToken = '',
						@pReturnResultSet = 'Y',
						@pErrCode = @pErrCode OUTPUT, 
						@pErrMsg = @pErrMsg OUTPUT 
			
				SELECT @sRowIDHist = RowID FROM @sReturnRowID

				SET @pDtlXML=(SELECT  0 AS RowID,
				        @sRowIDHist AS wMDContactNotesHistRid,
						wCategory, 
						wOption,
						wValue, 
						'I' AS  RecordState 
				FROM [dbo].[eMDContactNotesDtl]
				WHERE [wMDContactNotesRid] = @sRowID
				ORDER BY RowID DESC
				FOR XML RAW('Record'),
					ROOT('DataSet'));

				EXEC spa.SetMDContactNotesDtlHist @pXML = @pDtlXML,
						@pMainCompNo = @sCompNo_FromXML, 
						@pTestMode = '0',
						@pNonceToken = '',
						@pReturnResultSet = '',
						@pErrCode = @pErrCode OUTPUT,
						@pErrMsg = @pErrMsg OUTPUT
	   END

--BEGIN
	declare 
	@sAgentCodeIn VARCHAR(14),
	@sUpdBy BIGINT,
	--@sUpdDt DATETIME2(7),
	@sCompNo INT,
	@sRollTranNo VARCHAR(14);

    SELECT @sRowID = RowID FROM @sRtn

	SELECT @sUpdBy = wMDUpdBy, @sRollTranNo = wTranNo FROM #sContactDataSet

	SELECT @sAgentCodeIn = ert.wAgentCodeIn,@sCompNo = ert.wCompNo 
	FROM dbo.eRollTran ert
	WHERE ert.wTranNo = @sRollTranNo


	SELECT @sMDContactRid = @sRowID 

	DECLARE @sTripXMLStr NVARCHAR(MAX)

	SELECT @sTripXMLStr = (SELECT @sAgentCodeIn AS wAgentCodeIn,'eMDContactNotes' AS wTableName, @sMDContactRid AS wTableRid,'MARY' AS wFromType,  
								rt.wInDateTime AS wStartDateTime, rt.wOutDateTime AS wEndDateTime, @sNow AS wCreateDateTime,
							@sActionType AS RecordState,
							@sUpdBy AS wUpdBy, @sNow AS wUpdDt, 'apiSet.SUNMD_SetProcessMDContactNotes' AS wCreateSrc,@sCompNo AS wCompNo,'A' AS wStatus 
	FROM #sContactDataSet ds
	INNER JOIN dbo.eRollTran rt ON rt.wTranNo = ds.wTranNo
	FOR XML RAW('Record'),ROOT('DataSet'))
	EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr,0,0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT


   --------------SET NICKNAME
	IF ISNULL(@sAuthIdentity , '') <> '' AND ISNULL(@sAuthNickname , '') <> ''
				BEGIN

					DECLARE @dAuthDataXml NVARCHAR(MAX) = '';
					-- Update Agent
					SET @dAuthDataXml = (
						SELECT ma.RowID, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCode, ma.wSubCode, ma.wAgentCodeIn, ma.wCName, ma.wEName,
								wNickName = @sAuthNickname,
								ma.wSex, ma.wBirthDate, ma.wAddress, ma.wTel, ma.wTelSMS, ma.wTelSMS_Roll, ma.wIDType, ma.wIDNo,
								ma.wNationality, ma.wProvince, ma.wLang1, ma.wLang2, ma.wEmail, ma.wRemark, ma.wGroupRemark, ma.wWebPassword,
								ma.wAgentLevel, ma.wUpLvlAgentCodeIn, ma.wIntroducerCodeIn, ma.wIntroducerCodeIn2, ma.wIntroducerRemark,
								ma.wAllLevelAgentCodeIn, ma.wMemberCardNo, ma.wAuComm, ma.wAuStore, ma.wAuIOU, ma.wAuRoom, ma.wAuTicket,
								ma.wAuExp, ma.wAuStoreBook, ma.wAuOther, ma.wAuOtherRemark, ma.wRelateAgentCodeIn, ma.wAccountType,
								ma.wAccountType1, ma.wCreateDate, ma.wTerminateDate, ma.wLineGrp, ma.wStatus, ma.wCurAgentCodeIn,
								ma.wCurAgentCode, ma.wType, 
								wUpdBy = @sUpdBy, 
								wUpdDt = @sNow, 
								ma.wTelSMS_IOU, ma.wStoreLock, ma.wStoreNegative, ma.wSort1,
								ma.wSort2, ma.wSort3, ma.wShareJoinDate, ma.wIsShareGrp, ma.wShareLevel, ma.wStoreAmt, ma.wStoreNoInt,
								ma.wTelSMS_Exp, ma.wSmsSingleRoom, ma.wTelOther, ma.wIntroducerStaff, ma.wAuthIdentity, ma.wCity, ma.wAuthBy,
								ma.wInternalRemark, ma.wGroupNo, ma.wAgentNo, ma.wAgentCode_Src, ma.wAgentCode_Old, ma.wShareGrp,
								ma.wAgentCode_Display, ma.wInternalUse, ma.wAcctType, ma.wAppliedBy, ma.wTitle, ma.wTitleOther, ma.wLastName,
								ma.wFirstName, ma.wPinyin, ma.wPhoneOthers, ma.wPhoneSameAsSms, ma.wSmsTested, ma.wWeibo, ma.wQQ, ma.wFacebook,
								ma.wOtherSocialMedia, ma.wPostalCode, ma.wStaffReferral, ma.wSpokenLang, ma.wSpokenOther, ma.wWrittenLang,
								ma.wContactMethod, ma.wHasNameCard, ma.wDtCrt, ma.wDtApproved, ma.wCountry, ma.wTempAppId, ma.wPassptExpiry,
								ma.wApprovedby, ma.wCrtby, ma.wCanBeElite, ma.wIsInterestedInGoft, ma.wIsBindingMobileSunApps,
								ma.wIsNameCardProvided, ma.wOverseasVIPExp, ma.wOverseasVIPExpDtl, ma.wAgentType, ma.wLevelType,
								ma.wHoldStoreCashChip, ma.wOperateAppsPwd, ma.wFailCnt, ma.wOperateAppsDeviceID, ma.wTelSMS_OpIntroducer,
								ma.wStoreNegativeAmt, ma.wIVRPwd, ma.wOccupation, ma.wAssetsReport, ma.wOverseasTimes, ma.wOverseasArea,
								ma.wOverseasFrequency, ma.wOtherCageCredit, ma.wOtherCage, ma.wOtherCageType, ma.wPost, ma.wAuShopping,
								ma.wTelSMS_Foreign, ma.wCounty, ma.wIOUContractNo, ma.wCashIOUContractNo, ma.wRelation, ma.wRelativeName,
								ma.wRelativeDepartment, ma.wAgentCreateAmt, ma.wOperateBidPwd, ma.wPercentAgent, ma.wPercentPlayer,
								ma.wIsDirectCreditAcc, ma.wNoIVR, ma.wImportRid, ma.wFormNumber, ma.wViewGrp, ma.wWeChat, ma.wIDExpireDate,
								ma.wExpTerminate, ma.wExpAutoTransfer, ma.wSMS_Remark, ma.wWhatsapp, ma.wLine, ma.wExpireDatetime,
								ma.wEliteMember, ma.wOthersIDType, ma.wTelebetCurrCode, ma.wIsSysTelbPw, ma.wTelbCashType,
								ma.wLvl2CreditContractNo,
								ma.wGroupID
						FROM dbo.mAgent ma
						WHERE (@sAuthIdentity = 'AGENT' AND ma.wAgentCodeIn = @sAgentCodeIn)
						OR (@sAuthIdentity = 'MDBOSS' AND ma.wUpLvlAgentCodeIn = @sAgentCodeIn AND ma.wStatus ='A'  AND ma.wAuthIdentity = @sAuthIdentity)

					FOR XML RAW('Record'), ROOT('DataSet'));

					IF	(ISNULL(@dAuthDataXml,'')!='')
					BEGIN

						INSERT INTO #sAgentSet 
						EXEC spa.SetAgent @pXML = @dAuthDataXml, -- xml
							@pActionType = 'U', -- char(1)
							@pMainCompNo = 0, -- int
							@pNonceToken = '', -- varchar(64)
							@pErrCode = @pErrCode OUT, -- int
							@pErrMsg = @pErrMsg OUT -- nvarchar(200)

						IF (@pErrCode != 0)
						begin

							RAISERROR (@pErrMsg, 11, 1)
						END
					END	 
				END

	IF ISNULL(@pErrMsg,'') <> ''
	BEGIN
		RAISERROR(@pErrMsg, 11, 1);
	END

--end

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)

		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    -- SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	END CATCH

	SELECT RowID FROM @sRtn AS sr;  

    EXEC sp_xml_removedocument @sDocHandle;

	IF OBJECT_ID('tempdb..#sAgentSet') IS NOT NULL
		DROP TABLE #sAgentSet 

END;





GO
