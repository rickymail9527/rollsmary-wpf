SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[ProcessPitTranLog]
(
	/*
		版面： 場面管理->客人; 場面平面圖->客人
		備註 : Task #35630 場面客人 日誌log
			   exec [spa].[ProcessPitTranLog] N'<DataSet><Record RowID="0" PitTranRID="80000000010011" CompNo="80" CageCodeIn="8000000001" AgentCodeIn="" OperationType="9" UUID="20181129171441707_8000_PIT" PitAuthType="AUTH" AgentType="AGENT" TableRID="1000020030" SeatType="SIT" SeatID="6" SeatStatus="A" CapitalRemark="100C" LeaveRemark="" CurrCode="HKD" WinLoss="10.000" RollingAmt="0.000" TableAmt="0.000" TmpTableAmt="0.000" TableUpAmt="0.000" AuthName="" CustName="" FromFollowBy="0" ToFollowBy="0" OperateType=""  Remark="" SMSRemark="" UpdBy="" UpdDT="2019-02-12 10:00:00.0000000" StartDT="" EndDT=""/></DataSet>',
						N'<DataSet><Record RowID="0" PitTranRID="80000000010011" CompNo="80" CageCodeIn="8000000001"  AgentCodeIn="" OperationType="9" UUID="20181129171441707_8000_PIT" PitAuthType="AUTH" AgentType="AGENT" TableRID="1000020030" SeatType="SIT" SeatID="2" SeatStatus="A" CapitalRemark="100C" LeaveRemark="" CurrCode="HKD" WinLoss="0.000" RollingAmt="0.000" TableAmt="0.000" TmpTableAmt="0.000" TableUpAmt="0".000 AuthName="" CustName="" FromFollowBy="0" ToFollowBy="0"  OperateType=""  Remark="" SMSRemark="" UpdBy="" UpdDT="2019-02-12 00:00:00.0000000" StartDT="" EndDT=""/></DataSet>',
						'I',80,NULL,NULL,NULL,NULL
	*/

	    @pXML		XML ,
		@pOldXML		XML ,
		@pActionType	CHAR(1) = 'I', -- I/U/D
		@pMainCompNo	INT ,
		@pNonceToken	VARCHAR(64) = '', 
		@pRtnRowID		BIGINT	=0	OUTPUT,
		@pErrCode		INT	= 0	OUTPUT	,
		@pErrMsg		NVARCHAR(200) OUTPUT	
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'PitTranLog', -- For RowID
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
	    
	--  PitTranLog
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_PitTranLog
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT , PitTranRID BIGINT , CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14),OperationType varchar(400), UUID VARCHAR(30) , PitAuthType VARCHAR(10), 
		AgentType VARCHAR(15), TableRID BIGINT, SeatType varchar(5), SeatID int , SeatStatus char(1), CapitalRemark nvarchar(1000), 
		LeaveRemark nvarchar(400), CurrCode VARCHAR(3), WinLoss NUMERIC(18,4), RollingAmt NUMERIC(18,4), TableAmt NUMERIC(18,4),
		TmpTableAmt NUMERIC(18,4),TableUpAmt NUMERIC(18,4), AuthName NVARCHAR(50),CustName NVARCHAR(50), FromFollowBy BIGINT, ToFollowBy BIGINT, 
		OperateType VARCHAR(5), Remark NVARCHAR(500),  SMSRemark NVARCHAR(500), FollowBy BIGINT, UpdBy BIGINT, UpdDT DATETIME2, StartDT DATETIME2,
		EndDT DATETIME2, PitStatus CHAR(1), CustNickName NVARCHAR(50), CapitalAmt NUMERIC(18,4), ChangeSeatType CHAR(1), CustBirthDate DATE, CustType VARCHAR(10)
	)

	EXEC sp_xml_preparedocument @sOldDocHandle OUTPUT, @pOldXML
	    
	--  PitTranLog
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #OrgPitTran
	FROM OPENXML (@sOldDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT , PitTranRID BIGINT , CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14), OperationType varchar(400), UUID VARCHAR(30) , PitAuthType VARCHAR(10), 
		AgentType VARCHAR(15), TableRID BIGINT, SeatType varchar(5), SeatID int , SeatStatus char(1), CapitalRemark nvarchar(1000), 
		LeaveRemark nvarchar(400), CurrCode VARCHAR(3), WinLoss NUMERIC(18,4), RollingAmt NUMERIC(18,4), TableAmt NUMERIC(18,4),
		TmpTableAmt NUMERIC(18,4),TableUpAmt NUMERIC(18,4), AuthName NVARCHAR(50), CustName NVARCHAR(50), FromFollowBy BIGINT, ToFollowBy BIGINT, 
	    OperateType VARCHAR(5), Remark NVARCHAR(500),  SMSRemark NVARCHAR(500), FollowBy BIGINT, UpdBy BIGINT, UpdDT DATETIME2, StartDT DATETIME2,
		EndDT DATETIME2,PitStatus CHAR(1), CustNickName NVARCHAR(50), CapitalAmt NUMERIC(18,4), ChangeSeatType CHAR(1), CustBirthDate DATE, CustType VARCHAR(10)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

	/*  wOperationType:
		-- old list
		--1	位置類型  SeatType
		--2	位置  SeatID, tableRID
		--3	位置status  SeatStatus
		--4	升紅  TableUpAmt
		--5	本金 CapitalRemark
		--6	枱面數  TableAmt
		--7 	上下數  WinLoss
		--8	轉碼數  RollingAmt
		--9	新增客人  PitAuthType
		--10 	離場 PitStatus
		--11	交接  FromFollowBy  ToFollowBy
		--12	重新入場	PitStatus
		--13	離枱數  LeaveRemark
		--14  備註    Remark
		--15  SMS備註 SMSRemark

		-- added on 18/02/2020
		new list as of 29/06/2020
		1 更改座位 ChangeSeatType 
		2 確認更改座位 ChangeSeatType 
		3 拒絕/取消更改座位 ChangeSeatType 
		4 升紅 TableUpAmt
		5 加彩/更改本金 CapitalRemark
		6 枱面數  TableAmt
		7 上下數 WinLoss
		8 轉碼數  RollingAmt
		9 新數入場  PitAuthType
		10 離場  PitStatus
		11 交接  FromFollowBy  ToFollowBy
		12 重新入場  PitStatus
		13 離枱數 LeaveRemark 
		14 備註 Remark
		15 SMS備註 SMSRemark
		16 客人名稱 CustNickName
		17 實名客人出生日期 CustBirthDate
	*/
	   	
	    IF @pActionType = 'I' BEGIN											
			IF ( SELECT COUNT(0) FROM dbo.PitTranLog WHERE PitTranRID IN (SELECT PitTranRID FROM #OrgPitTran)) > 0 
			BEGIN			

				SET @sLogXMLStr = (SELECT TOP 1 RowID,
                                                PitTranRID,
												CompNo,
												CageCodeIn,
												AgentCodeIn,
                                                OperationType,
                                                UUID,
                                                PitAuthType,
                                                AgentType,
                                                TableRID,
                                                SeatType,
                                                SeatID,
                                                SeatStatus,
                                                CapitalRemark,
                                                LeaveRemark,
                                                CurrCode,
                                                WinLoss,
                                                RollingAmt,
                                                TableAmt,
                                                TmpTableAmt,
                                                TableUpAmt,
												AuthName,
                                                CustName,
                                                FromFollowBy,
                                                ToFollowBy,                                          
                                                OperateType,
												Remark,
												SMSRemark,
												FollowBy,
                                                UpdBy,
                                                UpdDT,
                                                StartDT,
                                                EndDT,
												PitStatus,
												CustNickName,
												CapitalAmt, -- added on 18/02/2020
												ChangeSeatType, -- added on 18/02/2020
												CustBirthDate, -- added on 29/06/2020
												CustType -- added on 29/06/2020
												FROM dbo.PitTranLog
					WHERE PitTranRID IN (SELECT PitTranRID FROM #OrgPitTran)
					ORDER BY RowID DESC
						FOR XML RAW('Record'),
							ROOT('DataSet')
				);
					
				--判斷#OrgPitTran 是否存在於PitTranLog ,若不存在,則新增#OrgPitTran的log記錄;
				SET @sLogType =  dbo.fnGetPitTranLogType(@pOldXML,@sLogXMLStr,1,1,'PitTranLog') 
				IF ISNULL(@sLogType,'') <> '' BEGIN
					
					UPDATE #OrgPitTran SET OperationType = @sLogType, UpdBy = 1000000000;				
					SET @pOldXML = (SELECT * FROM #OrgPitTran  FOR XML RAW('Record'),ROOT('DataSet'));
					EXEC spa.SetPitTranLog 
						@pXML = @pOldXML, -- xml
						@pActionType = 'I', -- char(1)
						@pMainCompNo = @pMainCompNo, -- int
						@pNonceToken = @pNonceToken, -- varchar(64)
						@pErrCode = @pErrCode OUTPUT, -- int
						@pErrMsg = @pErrMsg  OUTPUT-- nvarchar(200)
						IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
						END	

				

					SET @sLogType =  dbo.fnGetPitTranLogType (@pXML,@pOldXML,1,1,'PitTranLog')
					IF ISNULL(@sLogType,'') <> '' BEGIN
						UPDATE #sDataSet_PitTranLog SET OperationType = @sLogType;
						SET @pXML = (SELECT * FROM #sDataSet_PitTranLog FOR XML RAW('Record'),ROOT('DataSet'));
						EXEC spa.SetPitTranLog 
							@pXML = @pXML, -- xml
							@pActionType = 'I', -- char(1)
							@pMainCompNo = @pMainCompNo, -- int
							@pNonceToken = @pNonceToken, -- varchar(64)
							@pErrCode = @pErrCode OUTPUT, -- int
							@pErrMsg = @pErrMsg  OUTPUT-- nvarchar(200)
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END	
					 END
				END
				ELSE BEGIN
		
					SET @sLogType =  dbo.fnGetPitTranLogType (@pXML,@pOldXML,1,1,'PitTranLog')
					IF ISNULL(@sLogType,'') <> '' BEGIN
					
						UPDATE #sDataSet_PitTranLog SET OperationType = @sLogType;
						SET @pXML = (SELECT * FROM #sDataSet_PitTranLog FOR XML RAW('Record'),ROOT('DataSet'));
						EXEC spa.SetPitTranLog 
							@pXML = @pXML, -- xml
							@pActionType = 'I', -- char(1)
							@pMainCompNo = @pMainCompNo, -- int
							@pNonceToken = @pNonceToken, -- varchar(64)
							@pErrCode = @pErrCode , -- int
							@pErrMsg = @pErrMsg  -- nvarchar(200)
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END	
					END
				END
			END
			ELSE BEGIN	
				
				SET @sLogType =  dbo.fnGetPitTranLogType (@pXML,@pOldXML,1,1,'PitTranLog')
				--加返條新入場既Record
				UPDATE #OrgPitTran SET OperationType = '9', UpdBy = 1000000000;
				IF ISNULL(@sLogType,'') <> '' BEGIN	
				EXEC spa.SetPitTranLog 
						@pXML = @pOldXML, -- xml
						@pActionType = 'I', -- char(1)
						@pMainCompNo = @pMainCompNo, -- int
						@pNonceToken = @pNonceToken, -- varchar(64)
						@pErrCode = @pErrCode , -- int
						@pErrMsg = @pErrMsg  -- nvarchar(200)
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END	
					
					UPDATE #sDataSet_PitTranLog SET OperationType = @sLogType;
					SET @pXML = (SELECT * FROM #sDataSet_PitTranLog FOR XML RAW('Record'),ROOT('DataSet'));
					EXEC spa.SetPitTranLog 
						@pXML = @pXML, -- xml
						@pActionType = 'I', -- char(1)
						@pMainCompNo = @pMainCompNo, -- int
						@pNonceToken = @pNonceToken, -- varchar(64)
						@pErrCode = @pErrCode , -- int
						@pErrMsg = @pErrMsg  -- nvarchar(200)	
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END		
				END
				ELSE BEGIN	
				--新入場
				UPDATE #sDataSet_PitTranLog SET OperationType = '9';
				SET @pXML = (SELECT * FROM #sDataSet_PitTranLog FOR XML RAW('Record'),ROOT('DataSet'));
				EXEC spa.SetPitTranLog 
						@pXML = @pXML, -- xml
						@pActionType = 'I', -- char(1)
						@pMainCompNo = @pMainCompNo, -- int
						@pNonceToken = @pNonceToken, -- varchar(64)
						@pErrCode = @pErrCode , -- int
						@pErrMsg = @pErrMsg  -- nvarchar(200)	
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END	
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
		SELECT TOP 1 @pRtnRowID = RowID FROM #sDataSet_PitTranLog;

	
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
	        @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	
	END CATCH

	IF OBJECT_ID('tempdb..#sDataSet_PitTranLog') IS NOT NULL
	 DROP TABLE #sDataSet_PitTranLog

	 IF OBJECT_ID('tempdb..#OrgPitTran') IS NOT NULL
	 DROP TABLE #OrgPitTran

	EXEC sp_xml_removedocument @sDocHandle
END



















GO
