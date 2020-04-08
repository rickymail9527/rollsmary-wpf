SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[ProcessCustWinLossTranLog]
(
	/*
		版面： 場面管理->客人; 場面平面圖->客人
		備註 : Task #35630 場面客人 日誌log
			   exec [spa].[ProcessCustWinLossTranLog] N'<DataSet><Record wCustWinLossTranRID="10000000020884" wCustomerRid="10000000010652" wAgentStaffName="ABC" wSeatType="SIT" wSeatID="1" wOccupiedTable="N" wCapitalRemark="(??)&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;" wLeaveRemark="" wOperateType="OP" wPlayType="LIVE" wUpdBy="1000000124" wUpdDt="2017-08-18T16:28:29.3169922"/></DataSet>',
						N'<DataSet><Record wCustWinLossTranRID="10000000020884" wCustomerRid="10000000010006" wAgentStaffName="aa" wSeatType="SIT" wOccupiedTable="N" wCapitalRemark="(營運)&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&lt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;&gt;" wLeaveRemark="" wOperateType="OP" wPlayType="LIVE" wUpdDt="2017-08-18T16:28:29.3169922"/></DataSet>',
						'U',10,NULL,NULL,NULL,NULL
	*/
	@pXML		    XML ,
	@pOldXML		XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pRtnRowID		BIGINT		OUTPUT,
	@pErrCode		INT			OUTPUT,
	@pErrMsg		NVARCHAR(200)	OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eCustWinLossTranLog', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
	    @sOldDocHandle			INT,
		@sLogType				VARCHAR(100),
		@sLogXMLStr				XML,
		@sXML					XML,
		@sOldXML				XML

	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)


	--SELECT * FROM @sReturnRowID
	--RETURN

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eCustWinLossTranLog
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_CustWinLossTran
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint , wCustWinLossTranRID bigint , wOperationType varchar(400), wCustomerRid bigint , wAgentStaffName nvarchar(100), 
		wAgentNickName NVARCHAR(80), wTableCodeIn varchar(14), wSeatType varchar(5), wSeatID int , wOccupiedTable char(1), wCapitalRemark nvarchar(1000), 
		wLeaveRemark nvarchar(400), wCustRemark nvarchar(400), wLikeRemark nvarchar(400), wOperateType varchar(5), wStatus CHAR(1),
		wPlayType varchar(10), wFollowBy bigint , wPendingFollowBy bigint , wTableFollowBy bigint , wWinLoss_IPad numeric(18,4),wStatus_IPad nchar(1),	
		wEndTime_IPad datetime2,wRemark_IPad nvarchar(400),	wCapitalRemark_IPad nvarchar(1000),	wLeaveRemark_IPad nvarchar(200), wUpdBy bigint , wUpdDt DATETIME2, 
		wPlayRatio NUMERIC(18,4), wTopAmt NUMERIC(18,4), wRemark NVARCHAR(200), wStartTime DATETIME2, wEndTime DATETIME2, wCurrCode VARCHAR(3), wWinLoss NUMERIC(18,4), 
		wRollingAmt NUMERIC(18,4), wRefNoBPlay VARCHAR(200), wCustName NVARCHAR(50)
	)

	EXEC sp_xml_preparedocument @sOldDocHandle OUTPUT, @pOldXML
	    
	--  eCustWinLossTranLog
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #OrgCustWinLossTran
	FROM OPENXML (@sOldDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint , wCustWinLossTranRID bigint , wOperationType varchar(400), wCustomerRid bigint , wAgentStaffName nvarchar(100), 
		wAgentNickName NVARCHAR(80),wTableCodeIn varchar(14), wSeatType varchar(5), wSeatID int , wOccupiedTable char(1), wCapitalRemark nvarchar(1000), 
		wLeaveRemark nvarchar(400), wCustRemark nvarchar(400), wLikeRemark nvarchar(400), wOperateType varchar(5),  wStatus CHAR(1),
		wPlayType varchar(10), wFollowBy bigint , wPendingFollowBy bigint , wTableFollowBy bigint ,wWinLoss_IPad numeric(18,4),	wStatus_IPad nchar(1),	
		wEndTime_IPad datetime2,wRemark_IPad nvarchar(400),	wCapitalRemark_IPad nvarchar(1000),	wLeaveRemark_IPad nvarchar(200), wUpdBy bigint , wUpdDt DATETIME2, 
		wPlayRatio NUMERIC(18,4), wTopAmt NUMERIC(18,4), wRemark NVARCHAR(200), wStartTime DATETIME2, wEndTime DATETIME2, wCurrCode VARCHAR(3), wWinLoss NUMERIC(18,4), 
		wRollingAmt NUMERIC(18,4), wRefNoBPlay VARCHAR(200), wCustName NVARCHAR(50)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END


		/* eCustWinLossTranLog.wOperationType:
			0	賭枱 
			1	位置類型 
			2	位置 
			3	包枱 
			4	客人名稱 
			5	交易人名稱 
			6	客人特徵 
			7	客人喜好 
			8	本金備註 
			9	離枱備註 
			10	營運種類 
			11	投注方法 
			12	確認(枱號跟單員工)
			13	拒絕(枱號跟單員工)
			14	交更(枱號跟單員工)
			15	取消(枱號跟單員工)
			16  修改戶口暱稱
			17	刪除單號
			18  新入場
			19  離場
			20  IPAD輸贏數
			21  IPAD狀態
			22  IPAD結束日期
			23  IPAD內部備註
			24  IPAD本金備註
			25  IPAD離枱備註

		*/
	        
	    IF @pActionType = 'I' BEGIN											
			IF ( SELECT COUNT(0) FROM dbo.eCustWinLossTranLog WHERE wCustWinLossTranRID IN (SELECT wCustWinLossTranRID FROM #OrgCustWinLossTran)) > 0 
			BEGIN				
				SET @sLogXMLStr = (SELECT TOP 1 wCustomerRid,
						wAgentStaffName,
						wAgentNickName,
						wTableCodeIn,
						wSeatType,
						wSeatID,
						wOccupiedTable,
						wCapitalRemark,
						wLeaveRemark,
						wCustRemark,
						wLikeRemark,
						wOperateType,
						wPlayType,
						wStatus,
						wWinLoss_IPad,
						wStatus_IPad,
						wEndTime_IPad,
						wRemark_IPad,
						wCapitalRemark_IPad,
						wLeaveRemark_IPad,						
						wPlayRatio,
						wTopAmt,
						wRemark,
						wStartTime,
						wEndTime,
						wCurrCode,
						wWinLoss,
						wRollingAmt,
						wRefNoBPlay,
						wCustName
					FROM dbo.eCustWinLossTranLog 
					WHERE wCustWinLossTranRID IN (SELECT wCustWinLossTranRID FROM #OrgCustWinLossTran)
					ORDER BY RowID DESC
						FOR XML RAW('Record'),
							ROOT('DataSet')
				);

				--判斷#OrgCustWinLossTran 是否存在於eCustWinLossTranLog ,若不存在,則新增#OrgCustWinLossTran的log記錄;
				SET @sLogType =  dbo.fnGetCustWinLossTranLogType (@pOldXML,@sLogXMLStr,1,1,'eCustWinLossTran')
				IF ISNULL(@sLogType,'') <> '' BEGIN
					UPDATE #OrgCustWinLossTran SET wOperationType = @sLogType;				
					SET @pOldXML = (SELECT * FROM #OrgCustWinLossTran  FOR XML RAW('Record'),ROOT('DataSet'));
					EXEC spa.SetCustWinLossTranLog 
						@pXML = @pOldXML, -- xml
						@pActionType = 'I', -- char(1)
						@pMainCompNo = @pMainCompNo, -- int
						@pNonceToken = @pNonceToken, -- varchar(64)
						@pErrCode = @pErrCode OUTPUT, -- int
						@pErrMsg = @pErrMsg  OUTPUT-- nvarchar(200)

				    --PRINT '1';
				    --PRINT CAST(@pOldXML AS NVARCHAR(MAX));

					SET @sLogType =  dbo.fnGetCustWinLossTranLogType (@pXML,@pOldXML,1,1,'eCustWinLossTran')
					IF ISNULL(@sLogType,'') <> '' BEGIN
						UPDATE #sDataSet_CustWinLossTran SET wOperationType = @sLogType;
						SET @pXML = (SELECT * FROM #sDataSet_CustWinLossTran FOR XML RAW('Record'),ROOT('DataSet'));
						EXEC spa.SetCustWinLossTranLog 
							@pXML = @pXML, -- xml
							@pActionType = 'I', -- char(1)
							@pMainCompNo = @pMainCompNo, -- int
							@pNonceToken = @pNonceToken, -- varchar(64)
							@pErrCode = @pErrCode OUTPUT, -- int
							@pErrMsg = @pErrMsg  OUTPUT-- nvarchar(200)

						  --PRINT '2';
						  --PRINT CAST(@pXML AS NVARCHAR(MAX));
					 END
				END
				ELSE BEGIN
					SET @sLogType =  dbo.fnGetCustWinLossTranLogType (@pXML,@pOldXML,1,1,'eCustWinLossTran')
					IF ISNULL(@sLogType,'') <> '' BEGIN
						UPDATE #sDataSet_CustWinLossTran SET wOperationType = @sLogType;
						SET @pXML = (SELECT * FROM #sDataSet_CustWinLossTran FOR XML RAW('Record'),ROOT('DataSet'));
						EXEC spa.SetCustWinLossTranLog 
							@pXML = @pXML, -- xml
							@pActionType = 'I', -- char(1)
							@pMainCompNo = @pMainCompNo, -- int
							@pNonceToken = @pNonceToken, -- varchar(64)
							@pErrCode = @pErrCode , -- int
							@pErrMsg = @pErrMsg  -- nvarchar(200)

						  --PRINT '3';
						  --PRINT CAST(@pXML AS NVARCHAR(MAX));
					END
				END
			END
			ELSE BEGIN
				EXEC spa.SetCustWinLossTranLog 
						@pXML = @pOldXML, -- xml
						@pActionType = 'I', -- char(1)
						@pMainCompNo = @pMainCompNo, -- int
						@pNonceToken = @pNonceToken, -- varchar(64)
						@pErrCode = @pErrCode , -- int
						@pErrMsg = @pErrMsg  -- nvarchar(200)

				SET @sLogType =  dbo.fnGetCustWinLossTranLogType (@pXML,@pOldXML,1,1,'eCustWinLossTran')
				IF ISNULL(@sLogType,'') <> '' BEGIN
					UPDATE #sDataSet_CustWinLossTran SET wOperationType = @sLogType;
					SET @pXML = (SELECT * FROM #sDataSet_CustWinLossTran FOR XML RAW('Record'),ROOT('DataSet'));
					EXEC spa.SetCustWinLossTranLog 
						@pXML = @pXML, -- xml
						@pActionType = 'I', -- char(1)
						@pMainCompNo = @pMainCompNo, -- int
						@pNonceToken = @pNonceToken, -- varchar(64)
						@pErrCode = @pErrCode , -- int
						@pErrMsg = @pErrMsg  -- nvarchar(200)		
				END
						
			END
            
	    END
	    ELSE IF @pActionType = 'U' BEGIN	
			SET @pErrCode = 1;
			RAISERROR ('Update operation is not allowed', 16, 1);
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	       		
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		--output RowID
		SELECT TOP 1 @pRtnRowID = RowID FROM #sDataSet_CustWinLossTran;

	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END


		-- Return RowID affected
		--SELECT
	 --       RowID = RowID
	 --   FROM
	 --      #sDataSet_CustWinLossTran 
			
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
