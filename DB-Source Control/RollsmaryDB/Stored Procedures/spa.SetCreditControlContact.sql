SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****125- eCreditControlContact ****/
	 CREATE PROCEDURE [spa].[SetCreditControlContact]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eCreditControlContact', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
            @sNow					DATETIME2,
			@sCCRefNo				VARCHAR(15),
			@sXMLmAgentExt			NVARCHAR(MAX) = '',
			@sXMLmAgent				NVARCHAR(MAX) = '';

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	    
        --For VS DBML/EDMX
        --SELECT * FROM @sReturnRowID; RETURN;
        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '', @sNow = dbo.fnUTC8Now() 
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eCreditControlContact
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet_SetCreditControlContact
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wCurDateTime DATETIME2, wDate DATE, 
            wShift CHAR(1), wPeriodCodeIn VARCHAR(14), wAgentCodeIn VARCHAR(14), wContactPersonRID BIGINT, 
            wRefNo VARCHAR(15), wAppointmentDate DATE, wSolutionExpDate DATE,
            wType VARCHAR(10), wCallNo VARCHAR(20), wLocation VARCHAR(50), wContactDate DATE, wIOURefNo VARCHAR(8000), 
            wResponse NVARCHAR(1000), wSolution NVARCHAR(1000), wRemark NVARCHAR(1000), wFollowDateTime DATETIME2, wStatus CHAR(1), 
            wIOUOutstanding NUMERIC(18, 4), wIOUOverdue NUMERIC(18, 4), wPenalty NUMERIC(18, 4), wUpdBy BIGINT, wUpdDt DATETIME2,
			wIOUOutstandingY NUMERIC(18, 4),wIOUOutstandingF NUMERIC(18, 4), wAppointmentStatus VARCHAR(10), wSolutionExtDay INT
            ,wResponseStatus VARCHAR(15),wExpContactDate DATE, wCannotContactDate DATE,wAppointmentDay INT ,wIsNotice CHAR(1),
			wIsSolution CHAR(1),wIsFailSolution CHAR(1), wIsCreditContract  CHAR(1), wIsCashCheckNotice  CHAR(1), wIsCheckNotice  CHAR(1),
		  wIsPromissoryNote  CHAR(1), wIsCheck  CHAR(1)
	    )

		--  eCreditControlContactDtl
		SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wSeqNo), 
	        *
	    INTO
	    	#sDataSet_SetCreditControlContactDtl
	    FROM OPENXML (@sDocHandle, 'DataSet/DataSet/DtlRecord', 1)
		WITH (
			wContactRID BIGINT, wSeqNo INT, wLabel VARCHAR(20), wRefNo VARCHAR(15), wCount INT, wContCount INT, wUpdBy BIGINT, wUpdDt DATETIME2
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
		CREATE TABLE #tmpCurrRate
	    (
	    	wCurrCode VARCHAR(3)
	    	,wCName NVARCHAR(30)
	    	,wEName VARCHAR(30)
	    	,wFxRate DECIMAL(18,6)
	    	,wFxRateDivide DECIMAL(18,6)
	    	,wFxRate_Mth DECIMAL(18,6)
	    	,wFxRateDivide_Mth DECIMAL(18,6)
	    	,wToCurrCode VARCHAR(3)
	    	,wCurrCodeAvailable CHAR(1)
	    )
	    
	    INSERT INTO #tmpCurrRate        
	    --exec [spq].[GetCurrList] '', 'HKD', '', ''
	    SELECT * FROM [dbo].[fnGetCurrList_All]('HKD', '', '', '')

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            IF @pActionType = 'I' BEGIN
                DECLARE 
                	@sRefNo				VARCHAR(8000),
                	@sIOUOutstanding	NUMERIC(18, 4),
					@sIOUOutstandingF	NUMERIC(18, 4),
					@sIOUOutstandingY	NUMERIC(18, 4),
                    @sOverdue			NUMERIC(18, 4)
                    
                DECLARE @sIOURefNo TABLE (
                	wRefNo 				VARCHAR(50),
                    wOutstanding		NUMERIC(18, 4),
					wIOUOutstandingF	NUMERIC(18, 4),
					wIOUOutstandingY	NUMERIC(18, 4),
                    wOverdue			NUMERIC(18, 4)
                )
                
                INSERT @sIOURefNo (wRefNo, wOutstanding, wIOUOutstandingF, wIOUOutstandingY, wOverdue)
                SELECT
                	iou.wRefNo, 
					wOutstanding = (iou.wAmount - iou.wTotSetAmt) * (CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END),
					wIOUOutstandingF = 0,
					wIOUOutstandingY = 0,
                    wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay, CONVERT(date,iou.wCurDateTime)) < @sNow THEN (iou.wAmount - iou.wTotSetAmt) * (CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END) ELSE 0 END
                FROM
                	#sDataSet_SetCreditControlContact d
                INNER JOIN
                	eIOUTran iou ON iou.wStatus = 'O' AND iou.wTranType LIKE '%O' AND iou.wAgentCodeIn = d.wAgentCodeIn
				INNER JOIN #tmpCurrRate curr ON iou.wCurrCode = curr.wToCurrCode
                    
                INSERT @sIOURefNo (wRefNo, wOutstanding, wIOUOutstandingF, wIOUOutstandingY, wOverdue)
                SELECT
                	siou.wRefNo, 
					wOutstanding = 0,
					wIOUOutstandingF = CASE WHEN siou.wType = 'F' THEN (siou.wAmount - siou.wTotSetAmt) * (CASE WHEN siou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE siou.wFxRate END) ELSE 0 END,
					wIOUOutstandingY = CASE WHEN siou.wType = 'Y' THEN (siou.wAmount - siou.wTotSetAmt) * (CASE WHEN siou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE siou.wFxRate END) ELSE 0 END,
                    wOverdue = CASE WHEN DATEADD(DAY, siou.wCreditDay, CONVERT(date,siou.wCurDateTime)) < @sNow THEN (siou.wAmount - siou.wTotSetAmt) * (CASE WHEN siou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE siou.wFxRate END) ELSE 0 END
                FROM
                	#sDataSet_SetCreditControlContact d
                INNER JOIN
                	eSpecialIOUTran siou ON siou.wStatus = 'O' AND siou.wTranType LIKE '%O' AND siou.wCheckOutDateTime IS NOT NULL AND siou.wAgentCodeIn = d.wAgentCodeIn
				INNER JOIN #tmpCurrRate curr ON siou.wCurrCode = curr.wToCurrCode

            	SELECT @sRefNo = LEFT(COALESCE(@sRefNo + ',', '') + ISNULL(wRefNo, ''), 8000) FROM @sIOURefNo GROUP BY wRefNo

				IF ISNULL(@sRefNo,'') = '' BEGIN
					SET @sRefNo = ''
				END
                
				SELECT 
				@sIOUOutstanding = SUM(ISNULL(wOutstanding, 0)), 
				@sOverdue = SUM(wOverdue),  
				@sIOUOutstandingF = SUM(wIOUOutstandingF),
				@sIOUOutstandingY = SUM(wIOUOutstandingY)				
				FROM @sIOURefNo

				;WITH cteIOUPenalty AS (
					SELECT 
        				ip.wAgentCodeIn,
						wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
						wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))
					FROM 
        				eIOUPenalty ip
                    INNER JOIN
                    	#sDataSet_SetCreditControlContact d ON ip.wAgentCodeIn = d.wAgentCodeIn
					WHERE 
        				ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O'
			        GROUP BY
        				ip.wAgentCodeIn
				)
                
                UPDATE
                	d
                SET
                	wIOURefNo = @sRefNo,
                    wIOUOutstanding = @sIOUOutstanding,
					wIOUOutstandingF = @sIOUOutstandingF,
					wIOUOutstandingY = @sIOUOutstandingY,
                    wIOUOverdue = @sOverdue,
                    wPenalty = ISNULL(p.wIOUPenaltyHKD, 0),
                    wPeriodCodeIn = sp.wPeriodCodeIn
                FROM
                	#sDataSet_SetCreditControlContact d
                LEFT JOIN
                	cteIOUPenalty p ON d.wAgentCodeIn = p.wAgentCodeIn
                LEFT JOIN
                	mSettlePeriod sp ON @sNow BETWEEN sp.wStartDateTime AND sp.wEndDateTime AND sp.wCompNo = d.wCompNo AND sp.wCageCodeIn = d.wCageCodeIn
                --LEFT JOIN
                --	@sIOURefNo iou ON 1=1
                
            END
                
			UPDATE #sDataSet_SetCreditControlContact SET wUpdDt = @sNow;
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
                -- Get CreditControl RefNo
                DECLARE @sXMLCreditControlCase NVARCHAR(MAX) = ''
                UPDATE
                	ds
                SET
                	wRefNo = ccca.wRefNo
                FROM
                	#sDataSet_SetCreditControlContact ds
                INNER JOIN
                	eCreditControlCase ccca ON ds.wAgentCodeIn = ccca.wAgentCodeIn
                WHERE
                	ccca.wStatus = 'A'
                    
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCreditControlContact
				WHILE @sRuningIndex <= @sRecCount BEGIN
                	IF EXISTS(SELECT 1 FROM #sDataSet_SetCreditControlContact WHERE ISNULL(wRefNo, '') = '' AND wRowNum = @sRuningIndex) BEGIN
						EXEC spa.GetRowId @pMainCompNo, 'CreditControlCaseRefNo', @sCCRefNo OUTPUT
						UPDATE #sDataSet_SetCreditControlContact SET wRefNo = @sCCRefNo WHERE wRowNum = @sRuningIndex
                        
                        SET @sXMLCreditControlCase = 
                        	(SELECT 
                            	wAgentCodeIn, wCageCodeIn, wCurDateTime = @sNow, wRefNo = @sCCRefNo, wStatus = 'A'
                            FROM 
                            	#sDataSet_SetCreditControlContact
                            WHERE 
                            	wRowNum = @sRuningIndex FOR XML  RAW('Record'), ROOT('DataSet')
                            )

						IF	(ISNULL(@sXMLCreditControlCase,'')!='')
						BEGIN                           
						
							EXEC spa.SetCreditControlCase @sXMLCreditControlCase, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT						
  
							IF @pErrCode > 0 BEGIN
							RAISERROR ('UPDATE CreditControl Case ERROR', 16, 1);
							END
                    
						END
                            
                    END
	                SET @sRuningIndex = @sRuningIndex + 1;
				END
                
                UPDATE
                	dsd
                SET
                	wRefNo = ds.wRefNo
                FROM
                	#sDataSet_SetCreditControlContact ds
                INNER JOIN
                	#sDataSet_SetCreditControlContactDtl dsd ON 1 = 1
                
                -- Update wCount & wContCount
                ;WITH cteLatest AS (
                	SELECT 
                    	cccd.wRefNo, wUpdDt = MAX(cccd.wUpdDt) 
                    FROM 
                    	eCreditControlContactDtl cccd 
                    INNER JOIN 
                    	#sDataSet_SetCreditControlContact ds ON cccd.wRefNo = cccd.wRefNo 
                    GROUP BY 
                    	cccd.wRefNo
                ), ctwLastContact AS (
                	SELECT 
                    	cccd.*
                    FROM
                    	eCreditControlContactDtl cccd
                    INNER JOIN
                    	cteLatest l ON cccd.wRefNo = l.wRefNo AND cccd.wUpdDt = l.wUpdDt
                )
                
                UPDATE
                	dsd
                SET
                	wCount = (SELECT COUNT(*) FROM eCreditControlContactDtl WHERE wRefNo = dsd.wRefNo AND wLabel = dsd.wLabel) + 1,
                    wContCount = ISNULL(l.wContCount, 0) + 1
                FROM
                	#sDataSet_SetCreditControlContactDtl dsd
                LEFT JOIN
                	ctwLastContact l ON dsd.wRefNo = l.wRefNo AND dsd.wLabel = l.wLabel
            
            	---- Get IOU Infomation
             --   UPDATE #sDataSet_SetCreditControlContact SET wCurDateTime = @sNow;

				-- Set RowID by Sequence
				UPDATE #sDataSet_SetCreditControlContact SET RowID = 0;
                SET @sRuningIndex = 1;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCreditControlContact
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_SetCreditControlContact SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END
                
                UPDATE ds SET 
                	wPeriodCodeIn = sp.wPeriodCodeIn, 
                    wSolution = ISNULL(wSolution, ''), 
                    wResponse = ISNULL(wResponse, ''),
                    wRemark = ISNULL(wRemark, '')
                FROM #sDataSet_SetCreditControlContact ds INNER JOIN mSettlePeriod sp ON ds.wCompNo = sp.wCompNo AND ds.wCageCodeIn = sp.wCageCodeIn AND @sNow BETWEEN sp.wStartDateTime AND sp.wEndDateTime		        
				
				-- MAIN Logic here, example here is inserting dataset to eCreditControlContact
				INSERT INTO 
					[dbo].[eCreditControlContact](
						RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, 
                        wPeriodCodeIn, wAgentCodeIn, wContactPersonRID, wType, wCallNo, 
                        wLocation, wContactDate, wIOURefNo, wResponse, wSolution, 
                        wRemark, wFollowDateTime, wStatus, wIOUOutstanding, wIOUOverdue, 
                        wPenalty, wUpdBy, wUpdDt, wAppointmentDate, wRefNo,wSolutionExpDate,
						wIOUOutstandingF, wIOUOutstandingY, wSeq, wAppointmentStatus, wSolutionExtDay,
						wResponseStatus,wExpContactDate,wCannotContactDate,wAppointmentDay,wIsNotice,
						wIsSolution,wIsFailSolution, wIsCreditContract,  wIsCashCheckNotice,  wIsCheckNotice,
						wIsPromissoryNote,wIsCheck
                    )
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditControlContact','','N','N','N','') to get below string
						RowID, wCompNo, wCageCodeIn, @sNow, @sNow, wShift, 
                        wPeriodCodeIn, wAgentCodeIn, wContactPersonRID, wType, wCallNo, 
                        wLocation, wContactDate, ISNULL(wIOURefNo,''), wResponse, wSolution, 
                        wRemark, wFollowDateTime, wStatus, ISNULL(wIOUOutstanding,0), ISNULL(wIOUOverdue,0), 
                        ISNULL(wPenalty,0), wUpdBy, @sNow, wAppointmentDate, ISNULL(wRefNo,''), wSolutionExpDate,
						ISNULL(wIOUOutstandingF,0), ISNULL(wIOUOutstandingY,0), 
						CONCAT(format(wContactDate,'yyyyMMdd'), format(@sNow,'yyyyMMddHHmmssffff')), 
						ISNULL(wAppointmentStatus,'NONE'), ISNULL(wSolutionExtDay,0),
						ISNULL(wResponseStatus,''),wExpContactDate,wCannotContactDate,ISNULL(wAppointmentDay,0),ISNULL(wIsNotice,'0'),ISNULL(wIsSolution,'0'),ISNULL(wIsFailSolution,'0'),
						ISNULL(wIsCreditContract,'0'), ISNULL(wIsCashCheckNotice,'0'), ISNULL(wIsCheckNotice,'0'), ISNULL(wIsPromissoryNote,'0'),ISNULL(wIsCheck,'0')
				FROM
					#sDataSet_SetCreditControlContact

				-- Insert Into eCreditControlContactDtl
				UPDATE #sDataSet_SetCreditControlContactDtl SET wContactRID = @sRowID 

				INSERT INTO
					[dbo].[eCreditControlContactDtl](wContactRID, wSeqNo, wLabel, wRefNo, wCount, wContCount, wUpdBy, wUpdDt)
				SELECT
					wContactRID, wSeqNo, wLabel, wRefNo, wCount, wContCount, wUpdBy, @sNow
				FROM 
					#sDataSet_SetCreditControlContactDtl
				
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditControlContact','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn, wCurDateTime = tmp.wCurDateTime, wDate = tmp.wDate, wShift = tmp.wShift, 
                    wPeriodCodeIn = tmp.wPeriodCodeIn, wAgentCodeIn = tmp.wAgentCodeIn, wContactPersonRID = tmp.wContactPersonRID, wType = tmp.wType, 
                    wCallNo = tmp.wCallNo, wLocation = tmp.wLocation, wContactDate = tmp.wContactDate, wIOURefNo = tmp.wIOURefNo, wResponse = tmp.wResponse, 
                    wSolution = tmp.wSolution, wRemark = tmp.wRemark, wFollowDateTime = tmp.wFollowDateTime, 
                    wStatus = tmp.wStatus, wIOUOutstanding = tmp.wIOUOutstanding, wIOUOverdue = tmp.wIOUOverdue, 
                    wPenalty = tmp.wPenalty, wUpdBy = tmp.wUpdBy, wUpdDt = @sNow, wAppointmentDate = tmp.wAppointmentDate, wSolutionExpDate = tmp.wSolutionExpDate,
					wSeq = CONCAT(format(tmp.wContactDate,'yyyyMMdd'), format(tmp.wCurDateTime,'yyyyMMddHHmmssffff')),
					wAppointmentStatus = tmp.wAppointmentStatus, wSolutionExtDay = tmp.wSolutionExtDay,
					wResponseStatus = tmp.wResponseStatus ,wExpContactDate = tmp.wExpContactDate,wCannotContactDate= tmp.wCannotContactDate,
					wAppointmentDay = tmp.wAppointmentDay,wIsNotice = tmp.wIsNotice,
					wIsSolution = tmp.wIsSolution,wIsFailSolution = tmp.wIsFailSolution,
					wIsCreditContract = tmp.wIsCreditContract,wIsCashCheckNotice = tmp.wIsCashCheckNotice,
					wIsCheckNotice = tmp.wIsCheckNotice, wIsPromissoryNote = tmp. wIsPromissoryNote, wIsCheck = tmp.wIsCheck

	            FROM
	            	[dbo].[eCreditControlContact] ct 
	            INNER JOIN
	            	#sDataSet_SetCreditControlContact tmp ON ct.RowID = tmp.RowID


				-- Insert Into eCreditControlContactDtl
				UPDATE #sDataSet_SetCreditControlContactDtl SET wContactRID = (SELECT TOP 1 RowID FROM #sDataSet_SetCreditControlContact) , wRefNo = @sCCRefNo, @sCCRefNo = (SELECT TOP 1 wRefNo FROM #sDataSet_SetCreditControlContact)
				

				DELETE FROM eCreditControlContactDtl WHERE wContactRID = (SELECT TOP 1 RowID FROM #sDataSet_SetCreditControlContact) 

				INSERT INTO
					[dbo].[eCreditControlContactDtl](
					wContactRID, wSeqNo, wLabel, wRefNo, wUpdBy, wUpdDt)
				SELECT
					wContactRID, wSeqNo, wLabel, wRefNo, wUpdBy, @sNow
				FROM 
					#sDataSet_SetCreditControlContactDtl


				EXEC util.RecaleCreditControlContactDtl @sCCRefNo

	        END
	        ELSE IF @pActionType = 'D' BEGIN

				UPDATE 
					ct
				SET
					wStatus = 'T', wUpdBy = tmp.wUpdBy, wUpdDt = @sNow
				FROM 
					[dbo].[eCreditControlContact] ct 
				INNER JOIN
					#sDataSet_SetCreditControlContact tmp ON ct.RowID = tmp.RowID

	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            --SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
  
  			-------------------------------------------------------------------

			--Update mAgentExt
			DECLARE @sAgentLastContact AS TABLE (
    			wAgentCodeIn		VARCHAR(14) PRIMARY KEY,
				wSeq				VARCHAR(26)
			)
    
			INSERT INTO
    			@sAgentLastContact(wAgentCodeIn, wSeq)
			SELECT 
   				ds.wAgentCodeIn, wSeq = MAX(ccc.wSeq)
			FROM
   				#sDataSet_SetCreditControlContact ds
			INNER JOIN
   				eCreditControlContact ccc ON ds.wAgentCodeIn = ccc.wAgentCodeIn
			WHERE
   				ccc.wStatus = 'A'
			GROUP BY
   				ds.wAgentCodeIn
			

			DECLARE @sUpdBy BIGINT;

			SELECT TOP 1 @sUpdBy = ds.wUpdBy FROM #sDataSet_SetCreditControlContact ds
    
			----------- update mAgentExt Flag by latest contact -----------
			SET @sXMLmAgentExt = ''

			SET @sXMLmAgentExt = 
				(SELECT 					
					ae.wAgentCodeIn ,
					ae.wOutsideCreditRemark ,
					ae.wIntroducerCredit ,
					@sUpdBy AS wUpdBy ,
					@sNow AS wUpdDt,
					ae.wStopM ,
					ae.wStopMRecoverCount,
					wStopSettleTran = CASE WHEN stopC.wContactRID IS NULL THEN 'N' ELSE 'Y' END ,
					wCreditBlackList = CASE WHEN bl.wContactRID IS NULL THEN 'N' ELSE 'Y' END ,
					ae.wLastSettleDt ,
					ae.wLastOverdueSettleDt ,
					ae.wExpCreditAmt ,
					ae.wStopExp ,
					ae.wExpAutoPay ,
					ae.wMarketLevelType ,
					ae.wAccAppFormData ,
					ae.wAccAppFormSignRID ,
					ae.wSmallAmount ,
					ae.wRollSMSUnderAgent,
					ae.wDownloadSunCityApp,
					ae.wSubscribeSunCity,
					ae.wIntroSunChat,
					ae.wDoNotDistrubList,
					ae.wCardValidFrom,
					ae.wFirstChoiceMessage,
					ae.wMembershipClubRemark,
					ae.wInternalUse,
					ae.wPlaceOfIssue,
					ae.wBindingSunAppTel,
					ae.wIsSupremacy,
					ae.wStoreOutPeriodLimit,
					ae.wStoreOutPeriodLimitAmt,
					ae.wStoreOutOneTimeLimit,
					ae.wStoreOutOneTimeLimitAmt,
					ae.wIsManualAgentType,
					ae.wIsPatron,
					ae.wIsMDCount,
					ae.wMDAdjust,
					ae.wIsNewsSubscripted,
					ae.wIsIntroSunChat,
					ae.wIsOnDontDisturbList,
					ae.wAgentTypeRemark,
					ae.wExtGrpProfitRate,
					ae.wIsExtGrp,
					ae.wLabelCashSecretPlay,
					ae.wLabelCreditSecretPlay,
					ae.wLabelIsFreeMargin,
					ae.wIsFamous,
					ae.wSunAppTransferLimit,
					ae.wIsSunAppTransfer,
					ae.wIsSpecApprovedCredit,
					ae.wProvinceCode,
					ae.wCityCode,
					ae.wCountyCode,
					ae.wStreetCode,
					ae.wIsCompRelate,
					ae.wAgentCodeIn_CompRelate,
					ae.wIsCFTransfer
				FROM
    				@sAgentLastContact lc
				INNER JOIN
    				mAgentExt ae ON lc.wAgentCodeIn = ae.wAgentCodeIn
				INNER JOIN
    				eCreditControlContact ccc ON lc.wAgentCodeIn = ccc.wAgentCodeIn AND lc.wSeq = ccc.wSeq
				LEFT JOIN
    				eCreditControlContactDtl bl ON ccc.RowID = bl.wContactRID AND bl.wLabel = 'BLACKLIST'
				LEFT JOIN
    				eCreditControlContactDtl stopC ON ccc.RowID = stopC.wContactRID AND stopC.wLabel = 'HOLDCOMM'
			
					FOR XML  RAW('Record'), ROOT('DataSet')
				)
                           
			IF	(ISNULL(@sXMLmAgentExt,'')!='')
			BEGIN                           
				EXEC spa.SetAgentExt @sXMLmAgentExt, 'U', @pMainCompNo, 'Y', @pNonceToken, NULL, @pErrCode OUTPUT, @pErrMsg OUTPUT
	 
				IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE SetAgent Ext ERROR', 16, 1);
				END
                    
			END			   
						    
            -- Update Agent
			SET @sXMLmAgent = (
				SELECT ma.RowID, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCode, ma.wSubCode, ma.wAgentCodeIn, ma.wCName, ma.wEName,
						ma.wNickName, ma.wSex, ma.wBirthDate, ma.wAddress, ma.wTel, ma.wTelSMS, ma.wTelSMS_Roll, ma.wIDType, ma.wIDNo,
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
						ma.wLvl2CreditContractNo ,
						ma.wGroupID
				FROM dbo.mAgent ma
				INNER JOIN @sAgentLastContact lc
					ON lc.wAgentCodeIn = ma.wAgentCodeIn
			FOR XML RAW('Record'), ROOT('DataSet'));

			IF	(ISNULL(@sXMLmAgent,'')!='')
			BEGIN 
				EXEC spa.SetAgent @pXML = @sXMLmAgent, -- xml
					@pActionType = 'U', -- char(1)
					@pMainCompNo = @pMainCompNo, -- int
					@pNonceToken = @pNonceToken, -- varchar(64)
					@pErrCode = @pErrCode OUTPUT, -- int
					@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

				IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE SetAgent ERROR', 16, 1);
				END
			END	 
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetCreditControlContact
	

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
        
	IF OBJECT_ID('tempdb..#sDataSet_SetCreditControlContact') IS NOT NULL
		DROP TABLE #sDataSet_SetCreditControlContact
END
GO
