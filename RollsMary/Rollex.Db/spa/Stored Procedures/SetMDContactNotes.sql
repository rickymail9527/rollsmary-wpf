CREATE PROCEDURE [spa].[SetMDContactNotes]
(
/*
		版面:	場面管理->客戶接待確認->MD駐場接觸;MD原跟進接觸
		Remark:
		exec  [spa].[SetMDContactNotes] N'<DataSet><Record RowID="10000000010181" wRollTranRID="10000000010509" wCName="林柏晟" wEName="LIN PO-CHEN" wAgentCode_Display="(ZU) 208組 888D" wAgentType="AGENT" wFieldIdentity="AGENT" wCompNo="10" wType="P" wAgentCodeIn="1600031718" wInDateTime="2017-01-24 09:33:42.863000" wDescrption="" wAmount="240000.0000" wCurDateTime="2017-01-24 09:33:42.863000" wTravelPeriodFromDt="2017-01-24 09:33:42.863000" wTravelPeriodToDt="2017-02-24 09:33:42.863000" wCreateBy="100000010010" wCreateCName="lego" wUpdDt="2017-01-24 09:33:42.863000" wConfirmBy="0" wContactRemark="" wOnSiteContactBy="100000010010" wFollowBy="100000010010" wUpdBy="100000010010"/></DataSet>',
										<DataSet><Record wType="MD_VISFATOR" wTitle="預約進場(安排住宿)" wCode="BOOKIN_ACCOM" wSeqNo="1" wValue="Y"/><Record wType="MD_VISFATOR" wTitle="預約進場(安排交通)" wCode="BOOKIN_TRAFFIC" wSeqNo="2" wValue="Y"/><Record wType="MD_VISFATOR" wTitle="自行來澳" wCode="COMETO_AU_OWN" wSeqNo="3" wValue="Y"/><Record wType="MD_VISFATOR" wTitle="獲邀優惠推廣" wCode="TOPROMOTE_PREF" wSeqNo="4"/><Record wType="MD_TRANFOLLOW" wTitle="致電通知" wCode="CALL_NOTICE" wSeqNo="1"/><Record wType="MD_TRANFOLLOW" wTitle="跟進人未接電話" wCode="FOLLOW_MISSEDCALL" wSeqNo="2" wValue="Y"/><Record wType="MD_TRANFOLLOW" wTitle="見面交代" wCode="MEET_EXPLAIN" wSeqNo="3" wValue="N"/><Record wType="MD_SERCOUNTER" wTitle="行程安排" wCode="ROUTING" wSeqNo="1"/><Record wType="MD_SERCOUNTER" wTitle="服務簡介" wCode="SERVICE_BRIEF" wSeqNo="2" wValue="Y"/><Record wType="MD_SERCOUNTER" wTitle="活動配套簡介" wCode="ENVENT_BRIEF" wSeqNo="3" wValue="Y"/><Record wType="MD_SERCOUNTER" wTitle="送贈餐飲/煙酒果盤" wCode="PRESENT_GIFT" wSeqNo="4" wValue="Y"/><Record wType="MD_SERCOUNTER" wTitle="小禮品" wCode="SMALL_GIFT" wSeqNo="5"/><Record wType="MD_SERCOUNTER" wTitle="約見" wCode="MARK_MEET" wSeqNo="6"/><Record wType="MD_IDENTITY" wTitle="戶主" wCode="AGENT" wSeqNo="1"/><Record wType="MD_IDENTITY" wTitle="伙記" wCode="PARTNER" wSeqNo="2"/><Record wType="MD_IDENTITY" wTitle="客自賭" wCode="CUST" wSeqNo="3"/><Record wType="MD_SWITCHEDCOMM" wTitle="微信WeCHAT" wCode="WECHAT" wSeqNo="1"/><Record wType="MD_SWITCHEDCOMM" wTitle="派卡片" wCode="SEND_CARDS" wSeqNo="2"/><Record wType="MD_SWITCHEDCOMM" wTitle="微信+派卡片" wCode="WECHAT_AND_SENDCARDS" wSeqNo="3"/><Record wType="MD_SWITCHEDCOMM" wTitle="未成功交換通訊" wCode="FAILED_COMM" wSeqNo="4"/></DataSet>',
										'U',10,NULL

*/
	@pXML		    XML,
	@pDtlXML		XML,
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
	    @sDtlDocHandle				INT,
		@sMDContactRid			BIGINT
	        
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
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
			RowID bigint, wPlaceNotifyTranRid bigint,wMDContactRID BIGINT, wAgentType varchar (15) ,	wTravelPeriodFromDt datetime2, wTravelPeriodToDt datetime2, 
			wContactRemark nvarchar (100) ,wFieldIdentity VARCHAR(15),	wOnSiteContactBy bigint, wMDFollowBy bigint, wMDUpdBy bigint, wMDUpdDt datetime2
	)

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
		RowID bigint, wMDContactNotesRid bigint,wType VARCHAR(15),wTitle NVARCHAR(100),wCode VARCHAR(30),wSeqNo SMALLINT, wCategory varchar (30) , wOption varchar (31) , wValue varchar (32) 
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	     
		UPDATE #sDataSet SET wPlaceNotifyTranRid = RowID;
		   
		IF (SELECT COUNT(0) 
			FROM #sDataSet AS ds
			INNER JOIN dbo.ePlaceNotifyTran epnt ON  ds.wPlaceNotifyTranRid = epnt.RowID
			INNER JOIN dbo.eRollTran ert ON epnt.wRollTranRID = ert.RowID
			WHERE DATEADD(HOUR,2,ert.wOutDateTime) < GETDATE()) >0 BEGIN

			set @pErrCode = 9999
			set @pErrMsg = N'離塲已超過2小時,不能編輯'
			RAISERROR (@pErrMsg, 11, 1)

		END

		IF @pActionType = 'I' BEGIN 
			SELECT @sMDContactRid = RowID  FROM dbo.eMDContactNotes WHERE wPlaceNotifyTranRid IN (
					SELECT wPlaceNotifyTranRid FROM #sDataSet)
			IF ISNULL(@sMDContactRid,0) > 0 BEGIN
				SET  @pActionType = 'U'			--新增前需判斷是否已存在單號,若存在則 SET @pActionType = 'U'
			END
		END

	    IF @pActionType = 'I' BEGIN
			
			EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sMDContactRid OUTPUT

			INSERT INTO dbo.eMDContactNotes
				    ( RowID ,
				        wPlaceNotifyTranRid ,
				        wAgentType ,
				        wTravelPeriodFromDt ,
				        wTravelPeriodToDt ,
				        wFieldIdentity ,
				        wContactRemark ,
				        wOnSiteContactBy ,
				        wFollowBy ,
				        wUpdBy ,
				        wUpdDt
				    )
			SELECT 
						@sMDContactRid,
						wPlaceNotifyTranRid ,
				        wAgentType ,
				        wTravelPeriodFromDt ,
				        wTravelPeriodToDt ,
				        wFieldIdentity ,
				        ISNULL(wContactRemark,'') ,
				        wOnSiteContactBy ,
				        wMDFollowBy ,
				        wMDUpdBy ,
				        wMDUpdDt
			FROM #sDataSet

			SELECT @sRecCount = COUNT(0) FROM #sDtlDataSet;
			
			WHILE @sRuningIndex <= @sRecCount BEGIN

				EXEC spa.GetRowId @pMainCompNo, @sDtlTableName, @sRowID OUTPUT

				UPDATE #sDtlDataSet SET RowID = @sRowID,wMDContactNotesRid = @sMDContactRid WHERE wRowNum = @sRuningIndex

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			INSERT INTO dbo.eMDContactNotesDtl
				        ( RowID ,
				          wMDContactNotesRid ,
				          wCategory ,
				          wOption ,
				          wValue
				        )
			SELECT RowID,wMDContactNotesRid,wType, wCode,ISNULL(wValue,'N') FROM #sDtlDataSet 
			
					
	    END
	    ELSE IF @pActionType = 'U' BEGIN			
				UPDATE md SET
					md.wPlaceNotifyTranRid = ds.wPlaceNotifyTranRid ,
					md.wAgentType = ds.wAgentType ,
					md.wTravelPeriodFromDt = ds.wTravelPeriodFromDt ,
					md.wTravelPeriodToDt = ds.wTravelPeriodToDt ,
					md.wFieldIdentity = ds.wFieldIdentity,
					md.wContactRemark = ds.wContactRemark ,
					md.wOnSiteContactBy = ds.wOnSiteContactBy ,
					md.wFollowBy = ds.wMDFollowBy ,
					md.wUpdBy = ds.wMDUpdBy ,
					md.wUpdDt = ds.wMDUpdDt 
				FROM dbo.eMDContactNotes AS md
				INNER JOIN #sDataSet AS ds ON ds.wMDContactRID = md.RowID
			
			UPDATE edtl SET edtl.wValue = dtl.wValue		
			FROM #sDtlDataSet AS dtl 
			INNER JOIN dbo.eMDContactNotesDtl AS edtl ON dtl.wMDContactNotesRid = edtl.wMDContactNotesRid AND dtl.wCategory = edtl.wCategory AND  dtl.wOption = edtl.wOption

	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mTable] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSet
	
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


