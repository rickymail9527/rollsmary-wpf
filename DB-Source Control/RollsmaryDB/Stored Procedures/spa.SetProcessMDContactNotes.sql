SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessMDContactNotes]
(
/*
		版面:	場面管理->客戶接待確認->MD駐場接觸;MD原跟進接觸
		Remark:
		declare @pErrMsg NVARCHAR(200) 
		exec  [spa].[SetProcessMDContactNotes] N'<DataSet><Record RowID="80000000010181" wPlaceNotifyTranRid="10000001110206" wRollTranRID="10000000010509" wCName="林柏晟" wEName="LIN PO-CHEN" wAgentCode_Display="(ZU) 208組 888D" wAgentType="AGENT" wFieldIdentity="AGENT" wCompNo="10" wType="P" wAgentCodeIn="1600031718" wInDateTime="2017-01-24 09:33:42.863000" wDescrption="" wAmount="240000.0000" wCurDateTime="2017-01-24 09:33:42.863000" wTravelPeriodFromDt="2017-01-24 09:33:42.863000" wTravelPeriodToDt="2017-02-24 09:33:42.863000" wCreateBy="100000010010" wCreateCName="lego" wMDUpdDt="2017-01-24 09:33:42.863000" wConfirmBy="0" wContactRemark="" wOnSiteContactBy="100000010010" wMDFollowBy="100000010010" wMDUpdBy="100000010010"/></DataSet>',
									N'<DataSet><Record wCategory="MD_VISFATOR" wTitle="預約進場(安排住宿)" wOption="BOOKIN_ACCOM" wSeqNo="1" wValue="Y" wMDContactNotesRid="10000000010010"/>
		<Record wCategory="MD_VISFATOR" wTitle="預約進場(安排交通)" wOption="BOOKIN_TRAFFIC" wSeqNo="2" wValue="Y" wMDContactNotesRid="10000000010010"/>
		<Record wCategory="MD_VISFATOR" wTitle="自行來澳" wOption="COMETO_AU_OWN" wSeqNo="3" wValue="Y" wMDContactNotesRid="10000000010010"/>
		<Record wCategory="MD_TRANFOLLOW" wTitle="跟進人未接電話" wOption="FOLLOW_MISSEDCALL" wSeqNo="2" wValue="Y" RecordState ="U" wMDContactNotesRid="10000000010010"/>
		<Record wCategory="MD_TRANFOLLOW" wTitle="見面交代" wOption="MEET_EXPLAIN" wSeqNo="3" wValue="N" RecordState ="U" wMDContactNotesRid="10000000010010"/>
		<Record wCategory="MD_SERCOUNTER" wTitle="服務簡介" wOption="SERVICE_BRIEF" wSeqNo="2" wValue="Y" RecordState ="U" wMDContactNotesRid="10000000010010"/>
		<Record wCategory="MD_SERCOUNTER" wTitle="活動配套簡介" wOption="ENVENT_BRIEF" wSeqNo="3" wValue="Y" RecordState ="U" wMDContactNotesRid="10000000010010"/>
		<Record wCategory="MD_SERCOUNTER" wTitle="送贈餐飲/煙酒果盤" wOption="PRESENT_GIFT" wSeqNo="4" wValue="Y" RecordState ="U" wMDContactNotesRid="10000000010010"/></DataSet>',
									'I',10,null,0,@pErrMsg output 
		select @pErrMsg

*/
	
	@pXML		    XML,
	@pDtlXML		XML,
	@pIsEditbyMDFollow CHAR(1), -- Y/N
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64) ,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eMDContactNotes', -- For RowID
		@sDtlTableName			VARCHAR(50) = 'eMDContactNotesDtl', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
	    @sDtlDocHandle			INT,
		@sMDContactRid			BIGINT,
		@sPlaceNotifyTranRid    BIGINT,
		@sRollTranRID           BIGINT,
		@sRollTranNo            VARCHAR(14),
		@sAgentCodeIn           VARCHAR(14),
		@sCompNo                INT,
		@sOrgContactRemark      NVARCHAR(200),
		@sNewContactRemark      NVARCHAR(200),
		@sOrgOnSiteRemark       NVARCHAR(200),
		@sNewOnSiteRemark       NVARCHAR(200),
		@sUpdBy					BIGINT,
		@sUpdDt                 DATETIME2(7),
		@sTripRid               BIGINT,
		@sTripStartDateTime     DATETIME2(7),
		@sTripEndDateTime       DATETIME2(7),
		@sTripDtlRid            BIGINT,
		@sLoactionGrp           VARCHAR(15),
		@sTravelPeriodFromDt    DATETIME2(7),
		@sTravelPeriodToDt      DATETIME2(7),
		@sMDContactNotesXMLStr	NVARCHAR(MAX),
		@sMDContactNotesDtlXMLStr NVARCHAR(MAX),
		@sActionType			CHAR(1),
		@sRtnRowID BIGINT,
	    @sRowIDHist BIGINT,
		@sIsSame CHAR(1),
		@sOrgwIsValidGPS CHAR(1);
		;

	DECLARE @sLimitedHrs INT = 2;
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	----dbml
	--SELECT * FROM @sReturnRowID
	--RETURN
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eMDContactNotes
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDS_ProcessMDContactNotes
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
			RowID bigint, wMDContactRID BIGINT, wAgentType varchar (15) ,wTranNo VARCHAR(14),wTripTitle NVARCHAR(30), wTripRemark NVARCHAR(200),wContactRemark nvarchar (3800) ,
			wOnSiteRemark NVARCHAR(3800),wFieldIdentity VARCHAR(15), wAuthIdentity VARCHAR(15), wOnSiteContactBy bigint, wMDFollowBy bigint, wMDFollowDt DATETIME2,
			wMDUpdBy bigint, wMDUpdDt DATETIME2, wIsValid CHAR(1), wMDAgentType varchar(15), wRefRID BIGINT, wRefTable VARCHAR(50), wIsAbsent CHAR(1), wAbsentRemark NVARCHAR(3800),
			RecordState VARCHAR(1)
	)

	--
	EXEC sp_xml_preparedocument @sDtlDocHandle OUTPUT, @pDtlXML
	    
	--  eMDContactNotesDtl
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDsDtl_ProcessMDContactNotes
	FROM OPENXML (@sDtlDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint, wMDContactNotesRid bigint, wCategory varchar (30) , wOption varchar (30) , wValue varchar (30) , RecordState VARCHAR(1)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	     
		SELECT @sPlaceNotifyTranRid = RowID,@sUpdBy = wMDUpdBy,@sUpdDt = wMDUpdDt ,@sRollTranNo = wTranNo
				--不需要wTravelPeriodFromDt,wTravelPeriodToDt,和wPlaceNotifyTranRid #38855 場面V2 - 客戶接觸版面 20171031
			   -- @sTravelPeriodFromDt = wTravelPeriodFromDt,  
			   -- @sTravelPeriodToDt = wTravelPeriodToDt
		FROM #sDS_ProcessMDContactNotes

		SELECT @sRollTranRID = ert.RowID,@sAgentCodeIn = ert.wAgentCodeIn,@sCompNo = ert.wCompNo --,@sRollTranNo = ert.wTranNo
		FROM dbo.eRollTran ert
		WHERE ert.wTranNo = @sRollTranNo
        
		--不需要連 ePlaceNotifyTran #38855 場面V2 - 客戶接觸版面 20171031
		--INNER JOIN dbo.ePlaceNotifyTran epnt ON epnt.wRollTranRID = ert.RowID
		--WHERE epnt.RowID = @sPlaceNotifyTranRid

		-- UPDATE #sDS_ProcessMDContactNotes SET wPlaceNotifyTranRid = RowID;  --不需要wTravelPeriodFromDt,wTravelPeriodToDt,和wPlaceNotifyTranRid #38855 場面V2 - 客戶接觸版面 20171031
	   
		-- 12-8...離場客..接觸時間由2hr 改為4
		SELECT @sLimitedHrs = IIF(DATEPART(HOUR, ert.wOutDateTime) BETWEEN 0 AND 7, 4, 2)
		FROM #sDS_ProcessMDContactNotes AS ds
		INNER JOIN dbo.eRollTran AS ert
			ON ds.wTranNo = ert.wTranNo;
		
		IF (
			SELECT COUNT(0) 
			FROM #sDS_ProcessMDContactNotes AS ds
			-- INNER JOIN dbo.ePlaceNotifyTran epnt ON  ds.wPlaceNotifyTranRid = epnt.RowID
			-- INNER JOIN dbo.eRollTran ert ON epnt.wRollTranRID = ert.RowID
			INNER JOIN dbo.eRollTran ert ON ds.wTranNo = ert.wTranNo
			WHERE DATEADD(HOUR,@sLimitedHrs,ert.wOutDateTime) < GETDATE()) >0 BEGIN

			set @pErrCode = 9999
			set @pErrMsg = N'離場已超過' + CAST(@sLimitedHrs AS NVARCHAR(2)) + N'小時,不能編輯'
			RAISERROR (@pErrMsg, 11, 1)

		END

		IF @pActionType = 'I' BEGIN 
			SELECT @sMDContactRid = emn.RowID  
				FROM #sDS_ProcessMDContactNotes ds
				LEFT JOIN dbo.eMDContactNotes emn ON ((ds.wTranNo = emn.wRollTranNo AND emn.wRollTranNo<>'') OR(ds.wRefRID = emn.wRefRID AND ds.wRefTable = emn.wRefTable AND ISNULL(ds.wRefRID,0)<>0))
			
			IF ISNULL(@sMDContactRid,0) > 0 BEGIN
				set @pErrCode = 9999
				set @pErrMsg = N'記錄已存在'
				RAISERROR (@pErrMsg, 11, 1)
			END
		END

        


		DECLARE @sContext_info varbinary(128)
		SET @sContext_info = cast('SetProcessMDContactNotes' as varbinary(128))
		SET Context_info @sContext_info;

	    IF @pActionType = 'I' BEGIN
					
			SET @sMDContactNotesXMLStr =(SELECT 							
							-- wPlaceNotifyTranRid ,
							ISNULL(@sRollTranNo,'') AS wRollTranNo,
							wAgentType ,
							-- wTravelPeriodFromDt , --不需要wTravelPeriodFromDt,wTravelPeriodToDt,和wPlaceNotifyTranRid #38855 場面V2 - 客戶接觸版面 20171031
							-- wTravelPeriodToDt ,
							wFieldIdentity ,
							wAuthIdentity,
							ISNULL(wContactRemark,'') AS wContactRemark,
							ISNULL(wOnSiteRemark,'') AS wOnSiteRemark,
							wOnSiteContactBy,
							wMDFollowBy AS wFollowBy,
							wMDFollowDt AS wFollowDt,
							wMDUpdBy AS wUpdBy,
							wMDUpdDt AS wUpdDt,
							wIsValid AS wIsValid,
							wMDAgentType,
							IIF((@pIsEditbyMDFollow='Y' AND ISNULL(wMDFollowBy,0)<>0),'RollsMary', '') AS wFollowInputType,
						    IIF((@pIsEditbyMDFollow='N' AND ISNULL(wOnSiteContactBy,0)<>0),'RollsMary','') AS wOnSiteContactInputType,
							'' AS wIsValidGPS,
							wRefRID,
							wRefTable,
							wIsAbsent,
							wAbsentRemark,
							'I' AS  RecordState
						FROM #sDS_ProcessMDContactNotes			
							ORDER BY RowID DESC
									FOR XML RAW('Record'),
										ROOT('DataSet'))

			DELETE @sReturnRowID 
			INSERT INTO @sReturnRowID
			        ( RowID )
			EXEC spa.SetMDContactNotes @pXML = @sMDContactNotesXMLStr, -- xml			 
			    @pMainCompNo = @pMainCompNo, -- int
			    @pTestMode = '0', -- varchar(64)
			    @pNonceToken = @pNonceToken,
				@pReturnResultSet = 'Y',
				@pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
			
			SELECT @sRtnRowID = RowID FROM @sReturnRowID
			SELECT @sRecCount = COUNT(0) FROM #sDsDtl_ProcessMDContactNotes;

		SET @sMDContactNotesDtlXMLStr=(SELECT RowID,@sRtnRowID AS wMDContactNotesRid,wCategory, wOption,ISNULL(wValue,'N') AS wValue, 'I' AS  RecordState FROM #sDsDtl_ProcessMDContactNotes  ORDER BY RowID DESC
									FOR XML RAW('Record'),
										ROOT('DataSet'));

			EXEC spa.SetMDContactNotesDtl @pXML = @sMDContactNotesDtlXMLStr, -- xml
			    @pMainCompNo = @pMainCompNo, -- int
			    @pTestMode = '0', -- varchar(64)
			    @pNonceToken = @pNonceToken,
				@pReturnResultSet = '',
				@pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

	    --OP#19742, Save To Hist
		SET @sMDContactNotesXMLStr =(SELECT 							
		    wMDContactNotesRid = @sRtnRowID,
			ISNULL(@sRollTranNo,'') AS wRollTranNo,
			wAgentType ,
			wFieldIdentity ,
			wAuthIdentity,
			ISNULL(wContactRemark,'') AS wContactRemark,
			ISNULL(wOnSiteRemark,'') AS wOnSiteRemark,
			wOnSiteContactBy,
			wMDFollowBy AS wFollowBy,
			wMDFollowDt AS wFollowDt,
			wMDUpdBy AS wUpdBy,
			wMDUpdDt AS wUpdDt,
			wIsValid AS wIsValid,
			wMDAgentType,
			IIF((@pIsEditbyMDFollow='Y' AND ISNULL(wMDFollowBy,0)<>0),'RollsMary', '') AS wFollowInputType,
			IIF((@pIsEditbyMDFollow='N' AND ISNULL(wOnSiteContactBy,0)<>0),'RollsMary', '') AS wOnSiteContactInputType,
			'' AS wIsValidGPS,
			wRefRID,
			wRefTable,
			wIsAbsent,
			wAbsentRemark,
			'I' AS  RecordState
		FROM #sDS_ProcessMDContactNotes			
		ORDER BY RowID DESC FOR XML RAW('Record'),ROOT('DataSet'));

		DELETE @sReturnRowID 
		INSERT INTO @sReturnRowID( RowID )
		EXEC spa.SetMDContactNotesHist @pXML = @sMDContactNotesXMLStr, -- xml			 
			    @pMainCompNo = @pMainCompNo, 
			    @pTestMode = '0', 
			    @pNonceToken = @pNonceToken,
				@pReturnResultSet = 'Y',
				@pErrCode = @pErrCode OUTPUT, 
			    @pErrMsg = @pErrMsg OUTPUT 
			
		SELECT @sRowIDHist = RowID FROM @sReturnRowID

		SET @sMDContactNotesDtlXMLStr=(SELECT RowID,@sRowIDHist AS wMDContactNotesHistRid,wCategory, wOption,ISNULL(wValue,'N') AS wValue, 'I' AS  RecordState FROM #sDsDtl_ProcessMDContactNotes  ORDER BY RowID DESC
									FOR XML RAW('Record'),
										ROOT('DataSet'));

	    EXEC spa.SetMDContactNotesDtlHist @pXML = @sMDContactNotesDtlXMLStr,
			    @pMainCompNo = @pMainCompNo, 
			    @pTestMode = '0',
			    @pNonceToken = @pNonceToken,
				@pReturnResultSet = '',
				@pErrCode = @pErrCode OUTPUT,
			    @pErrMsg = @pErrMsg OUTPUT

	    END
	    ELSE IF @pActionType = 'U' BEGIN
			
			--為了TripSMSTrace 2017-10-27
			SELECT @sOrgContactRemark = md.wContactRemark, @sOrgOnSiteRemark = md.wOnSiteRemark
			FROM dbo.eMDContactNotes AS md
			INNER JOIN #sDS_ProcessMDContactNotes AS ds ON ds.wMDContactRID = md.RowID

			--Not change wIsValidGPS 
		    SET @sOrgwIsValidGPS= (SELECT wIsValidGPS FROM dbo.eMDContactNotes WHERE RowID =(SELECT RowID FROM #sDS_ProcessMDContactNotes))
            

			--為了Hist表，先判斷和舊數據是否相同
			SELECT @sRtnRowID = RowID FROM #sDS_ProcessMDContactNotes;
			IF EXISTS (SELECT 1 FROM #sDS_ProcessMDContactNotes n 
			   INNER JOIN  [dbo].[eMDContactNotes] o 
			    ON o.RowID = n.wMDContactRID
			   AND o.wAgentType = n.wAgentType
			   AND o.wFieldIdentity = n.wFieldIdentity
			   AND o.wAuthIdentity = n.wAuthIdentity
			   AND ISNULL(o.wContactRemark,'') = ISNULL(n.wContactRemark,'')
			   AND ISNULL(o.wOnSiteRemark,'') = ISNULL(n.wOnSiteRemark,'')
               AND ISNULL(o.wOnSiteContactBy, 0) = ISNULL(n.wOnSiteContactBy, 0)
			   AND ISNULL(o.wFollowBy, 0) = ISNULL(n.wMDFollowBy, 0)
               AND ISNULL(o.wMDAgentType,'') =ISNULL( n.wMDAgentType,'') 
			   AND ISNULL(o.wIsAbsent,'N') =ISNULL( n.wIsAbsent,'N') 
			   AND ISNULL(o.wAbsentRemark,'') =ISNULL( n.wAbsentRemark,'')) 
			   AND NOT EXISTS ( SELECT 1 FROM #sDsDtl_ProcessMDContactNotes n 
			     INNER JOIN [dbo].[eMDContactNotesDtl] o 
				  ON n.RowID = o.RowID
				 AND n.wCategory = o.wCategory
				 AND n.wOption = o.wOption 
				 AND ISNULL(n.wValue,'N') <> ISNULL(o.wValue,'N') 
			   ) BEGIN
			       SET @sIsSame = 'Y';
			   END
			 ELSE BEGIN
			     SET @sIsSame = 'N';
			   END	

			SET @sMDContactNotesXMLStr =(SELECT 
					ds.wMDContactRID AS RowID,							
					-- wPlaceNotifyTranRid ,
					@sRollTranNo AS wRollTranNo,
					ds.wAgentType ,
					-- wTravelPeriodFromDt ,--不需要wTravelPeriodFromDt,wTravelPeriodToDt,和wPlaceNotifyTranRid #38855 場面V2 - 客戶接觸版面 20171031
					-- wTravelPeriodToDt ,
					ds.wFieldIdentity ,
					ds.wAuthIdentity,
					ISNULL(ds.wContactRemark,'') AS wContactRemark,
					ISNULL(ds.wOnSiteRemark,'') AS wOnSiteRemark,
					ds.wOnSiteContactBy,
					ds.wMDFollowBy AS wFollowBy,
					ds.wMDFollowDt AS wFollowDt,
					ds.wMDUpdBy AS wUpdBy ,
					ds.wMDUpdDt AS wUpdDt,
					ds.wIsValid AS wIsValid,
					ds.wMDAgentType,
					IIF((@pIsEditbyMDFollow='Y' AND ISNULL(ds.wMDFollowBy,0)<>0),'RollsMary', md.wFollowInputType) AS wFollowInputType,
		            IIF((@pIsEditbyMDFollow='N' AND ISNULL(ds.wOnSiteContactBy,0)<>0),'RollsMary',md.wOnSiteContactInputType) AS wOnSiteContactInputType,
					IIF((@pIsEditbyMDFollow='N' AND md.wFollowInputType='SunPeople'),@sOrgwIsValidGPS, '') AS wIsValidGPS,
					--@sOrgwIsValidGPS AS wIsValidGPS,
					ds.wRefRID,
					ds.wRefTable,
					ds.wIsAbsent,
					ds.wAbsentRemark,
					'U' AS  RecordState
				FROM #sDS_ProcessMDContactNotes AS ds
				    INNER JOIN eMDContactNotes AS md ON ds.wMDContactRID = md.RowID	
					ORDER BY RowID DESC
							FOR XML RAW('Record'),
								ROOT('DataSet'))
     
			EXEC spa.SetMDContactNotes @pXML = @sMDContactNotesXMLStr, -- xml			 
			    @pMainCompNo = @pMainCompNo, -- int
			    @pTestMode = '0', -- varchar(64)
			    @pNonceToken = @pNonceToken,
				@pReturnResultSet = '',
				@pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

       
             
			SET @sMDContactNotesDtlXMLStr=(SELECT RowID, wMDContactNotesRid,wCategory, wOption,ISNULL(wValue,'N') AS wValue, 'U' AS  RecordState FROM #sDsDtl_ProcessMDContactNotes  ORDER BY RowID DESC
						FOR XML RAW('Record'),
							ROOT('DataSet'));

			EXEC spa.SetMDContactNotesDtl @pXML = @sMDContactNotesDtlXMLStr, -- xml
			    @pMainCompNo = @pMainCompNo, -- int
			    @pTestMode = '0', -- varchar(64)
			    @pNonceToken = @pNonceToken,
				@pReturnResultSet = '',
				@pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

			--OP#19742, Save To Hist
			IF @sIsSame = 'N' BEGIN
				SET @sMDContactNotesXMLStr =(SELECT 
						ds.wMDContactRID AS RowID,	
						ds.RowID AS wMDContactNotesRid ,
						@sRollTranNo AS wRollTranNo,
						ds.wAgentType ,
						ds.wFieldIdentity ,
						ds.wAuthIdentity,
						ISNULL(ds.wContactRemark,'') AS wContactRemark,
						ISNULL(ds.wOnSiteRemark,'') AS wOnSiteRemark,
						ds.wOnSiteContactBy,
					    ds.wMDFollowBy AS wFollowBy,
						ds.wMDFollowDt AS wFollowDt,
						ds.wMDUpdBy AS wUpdBy ,
						ds.wMDUpdDt AS wUpdDt,
						ds.wIsValid AS wIsValid,
						ds.wMDAgentType,
						IIF((@pIsEditbyMDFollow='Y' AND ISNULL(ds.wMDFollowBy,0)<>0), 'RollsMary',md.wFollowInputType) AS wFollowInputType,
		                IIF((@pIsEditbyMDFollow='N' AND ISNULL(ds.wOnSiteContactBy,0)<>0),'RollsMary',md.wOnSiteContactInputType) AS wOnSiteContactInputType,
						IIF((@pIsEditbyMDFollow='N' AND md.wFollowInputType='SunPeople'),@sOrgwIsValidGPS, '') AS wIsValidGPS,
						--@sOrgwIsValidGPS AS wIsValidGPS,
						ds.wRefRID,
					    ds.wRefTable,
						ds.wIsAbsent,
						ds.wAbsentRemark,
						'I' AS  RecordState
				FROM #sDS_ProcessMDContactNotes ds
				INNER JOIN eMDContactNotes AS md ON ds.wMDContactRID = md.RowID	
				
				 ORDER BY RowID DESC
				FOR XML RAW('Record'),ROOT('DataSet'))

				DELETE @sReturnRowID 
				INSERT INTO @sReturnRowID( RowID )
				EXEC spa.SetMDContactNotesHist @pXML = @sMDContactNotesXMLStr, -- xml			 
						@pMainCompNo = @pMainCompNo, 
						@pTestMode = '0', 
						@pNonceToken = @pNonceToken,
						@pReturnResultSet = 'Y',
						@pErrCode = @pErrCode OUTPUT, 
						@pErrMsg = @pErrMsg OUTPUT 
			
				SELECT @sRowIDHist = RowID FROM @sReturnRowID

				SET @sMDContactNotesDtlXMLStr=(SELECT RowID,@sRowIDHist AS wMDContactNotesHistRid,wCategory, wOption,ISNULL(wValue,'N') AS wValue, 'I' AS  RecordState FROM #sDsDtl_ProcessMDContactNotes  ORDER BY RowID DESC
											FOR XML RAW('Record'),
												ROOT('DataSet'));

				EXEC spa.SetMDContactNotesDtlHist @pXML = @sMDContactNotesDtlXMLStr,
						@pMainCompNo = @pMainCompNo, 
						@pTestMode = '0',
						@pNonceToken = @pNonceToken,
						@pReturnResultSet = '',
						@pErrCode = @pErrCode OUTPUT,
						@pErrMsg = @pErrMsg OUTPUT
			END
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mTable] WHERE RowID IN (SELECT RowID FROM #sDS_ProcessMDContactNotes);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END


		-- begin update eTripSMSTrace
		-- 改變了接觸簡報,需要update eTripSMSTrace  #36728 2017-08-30
		-- OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉 2018-01-29
		--IF (SELECT COUNT(1) FROM dbo.fnGetMDAgentLst() WHERE wAgentCodeIn = @sAgentCodeIn) > 0
		--BEGIN
		SELECT @sMDContactRid = IIF(@pActionType = 'I',@sRtnRowID,ds.wMDContactRID),@sNewContactRemark = ds.wContactRemark,@sNewOnSiteRemark = ds.wOnSiteRemark 
		FROM #sDS_ProcessMDContactNotes ds

		IF(ISNULL(@sOrgContactRemark,'') <> ISNULL(@sNewContactRemark,'') OR ISNULL(@sOrgOnSiteRemark,'') <> ISNULL(@sNewOnSiteRemark,''))
		BEGIN
			DECLARE @sTripXMLStr NVARCHAR(MAX)

			SELECT @sTripXMLStr = (SELECT @sAgentCodeIn AS wAgentCodeIn,'eMDContactNotes' AS wTableName, @sMDContactRid AS wTableRid,'MARY' AS wFromType,  
										rt.wInDateTime AS wStartDateTime, rt.wOutDateTime AS wEndDateTime,--不需要wTravelPeriodFromDt,wTravelPeriodToDt,和wPlaceNotifyTranRid #38855 場面V2 - 客戶接觸版面 20171031 ,  接触的时候傳轉碼卡的入場和離場時間 20171102
									@pActionType AS RecordState,
									@sUpdBy AS wUpdBy, @sUpdDt AS wUpdDt, 'spa.SetProcessMDContactNotes' AS wCreateSrc,@sCompNo AS wCompNo,
									'A' AS wStatus --因為eAgentActivies的wStatus 和 eTripDtl的wStatus都不能為空，先默認為A
			FROM #sDS_ProcessMDContactNotes ds
			INNER JOIN dbo.eRollTran rt ON rt.wTranNo = ds.wTranNo
			FOR XML RAW('Record'),ROOT('DataSet'))

			EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr,0,0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
			IF ISNULL(@pErrMsg,'') <> ''
			BEGIN
				RAISERROR(@pErrMsg, 11, 1);
			END
		END
		--END
		-- end update eTripSMSTrace
	
		-- Return RowID affected
		--SELECT
	 --       RowID = RowID
	 --   FROM
	 --       #sDS_ProcessMDContactNotes

	    SELECT @sRtnRowID AS RowID;
	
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
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END





















GO
