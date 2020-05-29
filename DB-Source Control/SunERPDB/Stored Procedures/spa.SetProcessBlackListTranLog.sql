SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessBlackListTranLog]
(
/*
    版面: 用於: 綜合理財,綜合借貸,場面 填寫客人時, 有Hit中黑名單(身份證/姓名+身份名)時, 要Save下來.
	2019-08-20 10:05:34 Create SP ***s***
	2019-08-23 18:40:32 更改參數
	2019-08-26 16:33:11 更新, 更改爲新Design的Table, 需要傳BlackListTypeList
	2019-08-27 14:31:23 不傳CustBlackList進來, 直接找
	2019-09-03 11:53:44  修改黑名單新Logic(mCustBlackList不用, 改爲用sunerp.dbo.BlackList)  [spa].[SetProcessCustBlackListTranLog] --> [spa].[SetProcessBlackListTranLog] ***s***
	2019-09-11 17:35:52 加多CustFromDB: PitTranCust  Logic
	2019-09-16 12:28:14 黑名單加多CustFromDB: PitTranCust  Logic ***h***
	2019-09-18 17:34:24 當CustFromDB='PitTranCust',CustType為null或不為OWNER/AUTH/BOSS/TELBCUST/CUST/WALKIN時，Cust匹配不上的不會寫入Log ***h***
	2020-03-31_10:22:22 GetBlackListInfoByMatchKey改爲Json
	2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100)
*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT,  爲了方便Debug, TestMode=999會select Input & 額外的信息
      @pJson NVARCHAR(MAX) , 
	  @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(2000) OUTPUT
	/*
	declare @pBaseJson nvarchar(max),
			@pJson nvarchar(max),
			@pErrCode int,
			@pErrMsg NVARCHAR(2000);
	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

		 SELECT  @pBaseJson  = N'{"TestMode": 0,
						"NonceToken": ""
						}';

		SELECT @pJson = N'[{"CompNo": "10",
		                 "CageCodeIn": "1000001",
						"AgentCodeIn": "1000050182",
						"CustFromDB": "Rollsmary",
						"CustomerRID": 1000094124,
						"LogTransferType": "FINANCIAL_CENTRE",
						"LogTranType": "CS",
						"LogFinancialTranType":"CHIPB",
						"LogActionType": "CASH",
						"UUID": "20190731124417527_1000_RCW",
						"TranNo": "D19000737",	
						"AuthBy": 1002,
						"UpdBy":1001
						}]';
	
		exec  [spa].[SetProcessBlackListTranLog] @pBaseJson, @pJson, @pErrCode output, @pErrMsg output;
		select @pErrMsg AS ErrMsg
		SELECT  * FROM dbo.BlackListTranLog WHERE CrtTimestamp >=@sNow ORDER BY CrtTimestamp DESC

	--2019-09-11 17:23:21 For PitTranCust
		declare @pBaseJson nvarchar(max),
			@pJson nvarchar(max),
			@pErrCode int,
			@pErrMsg NVARCHAR(2000);
	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();
		 SELECT  @pBaseJson  = N'{"TestMode": 0,
						"NonceToken": ""
						}';
   /*
    CustFromDB: Rollsmary/SUNERP/PitTranCust  
    PitTranCust Save到DB時,會Check是實名客人,還是街客, 實名客人會找對應是Rollsmary/SUNERP, 待客人才Save PitTranCust到DB->BlackListTranLog.CustFromDB

    */
		SELECT @pJson = N'[{"CompNo": "10",
		                 "CageCodeIn": "1000001",
						"AgentCodeIn": "1000050182",
						"CustFromDB": "PitTranCust",
						"CustomerRID": 1000094124,
						"LogTransferType": "PIT",
						"LogTranType": "CHECKIN",
						"LogFinancialTranType":"",
						"LogActionType": "CHECKIN",
						"UUID": "20190731124417527_1000_RCW",
						"TranNo": "1000001",	
						"AuthBy": 1002,
						"UpdBy":1001
						}]';
	
		exec  [spa].[SetProcessBlackListTranLog] @pBaseJson, @pJson, @pErrCode output, @pErrMsg output;
		select @pErrMsg AS ErrMsg
		SELECT  * FROM dbo.BlackListTranLog WHERE CrtTimestamp >=@sNow ORDER BY CrtTimestamp DESC



	*/
)
AS

BEGIN
	/*
		用sunerp.dbo.BlackList
		如果Hit中mCustomer/CustomerID,則是客人黑名單,
		如果Hit中mAgent, 則是戶口黑名單
		LogCondition: IDNO,  NAME, BIRTHDATE ,  
		1.姓名+證件號碼+出生日期 : NAME_IDNO_BIRTHDATE   
		2.證件號碼 IDNO 
		3.姓名+證件號碼 NAME_IDNO  
		4.姓名+出生日期: NAME_BIRTHDATE  
		5.姓名 NAME

		查找時還是分兩個黑名單
		一個是客人黑名單
		一個是戶口黑名單
		[spq].[GetBlackListInfoByMatchKey]

	2019-09-11 17:35:52 加多CustFromDB: PitTranCust  Logic
	先要睇PitTran的AgentType係咪GAMBLERS, 如果係GAMBLERS的話, PitTranCust入面的Owner / Boss就係客人
	如果AgentType係AGENT的話, 就會有CUST / WALKIN, WALKIN就係街客

	SELECT TOP 100 pt.AgentType,ptc.RowID AS CustomerRID,
	ptc.CustType,
	ptc.ReferRID,---mAgent.RowID/mCustomer.RowID/Customer.RowID/
	ptc.CustName,'PitTranCust' AS CustFromDB
	FROM SUNERP.dbo.PitTranCust ptc
	INNER JOIN SUNERP.dbo.PitTran pt ON ptc.PitTranRID = pt.RowID
	
		根據CustType不同,ReferRID引用到的不同
		OWNER - 戶主(mAgent)
		AUTH - 授權人(mAgent)
		BOSS - 幕老(mAgent)
		TELBCUST- (mCustomer)
		CUST - 實名客人(Customer)
		WALKIN  - 街客  ,街客只有名SUNERP.dbo.PitTranCust.CustName
	*/
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',
			@sUpdateJson NVARCHAR(MAX);

		---------用於取黑名單列表
		DECLARE @sCompNo INT, --用於Check賭場黑名單
				@sAgentCodeIn VARCHAR(14),--用於Check 客人黑名單
				@sCustFromDB VARCHAR(15) = 'RollsMary', --RollsMary/SUNERP
				@sCustomerRID BIGINT ;--因爲Save時已經知道了CustomerRid, 所以@pCustomerRID 一定會傳  

       --2019-09-16 12:28:14 黑名單加多CustFromDB: PitTranCust  Logic
       ---------用於取@sCustFromDB='PitTranCust' 客人的相關信息
       DECLARE  @sCustType  VARCHAR(15), -- 根據CustType不同,ReferRID引用到的不同
	            @sCustCName NVARCHAR(50) , 
			    @sCustEName NVARCHAR(50),
				@sCustIDType NVARCHAR(30),  
				@sCustIDNo VARCHAR(100), 
				@sCustBirthDate DATE;

	   DECLARE @sResultJson  NVARCHAR(max) = '';

		SELECT * 
		INTO #sBaseDataSet_SetProcessBlackListTranLog
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64)
		);
		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessBlackListTranLog )
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(bds.TestMode, 0),
				@sNonceToken = ISNULL(bds.NonceToken, '')
			FROM #sBaseDataSet_SetProcessBlackListTranLog bds
		END
		---------- END Base Param------------------------------------

		DECLARE @sThisTableName VARCHAR(50) = 'BlackListTranLog' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
			@sMainCompNo	    INT = 0,
			@sRowID				BIGINT = 0,
			@sRuningIndex		INT = 1,
			@sErrorInfo     NVARCHAR(150),--Error Info
			@sNow				DATETIME2 = dbo.fnUTC8Now();

       --------------------CREATE  TABLE  ------------------------------
        --從@pJson 取得信息(戶口, 客人, 交易信息)
		CREATE  TABLE #sDataSet_SetProcessBlackListTranLog(RowNum BIGINT,
			CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14), CustFromDB varchar (15), CustomerRID  bigint,
			LogTransferType VARCHAR(20), LogTranType VARCHAR(10), LogFinancialTranType VARCHAR(20), LogActionType VARCHAR(20), 
			UUID VARCHAR(30),TranNo VARCHAR(15), AuthBy BIGINT,
			UpdBy BIGINT, UpdDT DATETIME2(7))

		--黑名單直接取, 戶口或客人
		CREATE TABLE #sBlackList_SetProcessBlackListTranLog (
			CompNo INT, LogType VARCHAR(15), AgentCodeIn VARCHAR(14), CustFromDB VARCHAR(15),
			CustomerRID BIGINT, BlackListRID BIGINT, LogCondition VARCHAR(30),IsMatchName VARCHAR(1), IsMatchIDNo VARCHAR(1), IsMatchBirthDate VARCHAR(1),
			BlackListName NVARCHAR(50), BlackListTransliterate NVARCHAR(50), Nationality VARCHAR(3), 
			BirthDate DATE, IDTypeName NVARCHAR(30), IDNo VARCHAR(100), BlackListType VARCHAR(10), BlackListCompNo INT
		);

        --------------------CREATE  TABLE  END---------------------------
        --Insert @pJson
	    INSERT INTO   #sDataSet_SetProcessBlackListTranLog
			(RowNum, CompNo, CageCodeIn, AgentCodeIn, CustFromDB, CustomerRID, LogTransferType, LogTranType, 
			  LogFinancialTranType, LogActionType, UUID, TranNo, AuthBy, UpdBy, UpdDT)
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY AgentCodeIn ),
				CompNo, CageCodeIn, AgentCodeIn, CustFromDB, CustomerRID, LogTransferType, LogTranType, 
				LogFinancialTranType, LogActionType, UUID, TranNo, AuthBy, UpdBy, UpdDT
        FROM    
			OPENJSON(@pJson)		
		WITH (
		      	CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14), CustFromDB varchar (15), CustomerRID  bigint,LogTransferType VARCHAR(20), LogTranType VARCHAR(10), 
				LogFinancialTranType VARCHAR(20), LogActionType VARCHAR(20), UUID VARCHAR(30),TranNo VARCHAR(15), AuthBy BIGINT, UpdBy BIGINT, UpdDT DATETIME2(7));
			  

        BEGIN TRY	
		
			SELECT TOP 1 @sCompNo = CompNo, @sAgentCodeIn = AgentCodeIn, @sCustFromDB = CustFromDB, @sCustomerRID = CustomerRID
				FROM #sDataSet_SetProcessBlackListTranLog;

			 --2019-09-16 12:28:14 黑名單加多CustFromDB: PitTranCust  Logic
             IF @sCustFromDB='PitTranCust'
			 BEGIN 
			      	SELECT @sCustType= ptc.CustType  FROM #sDataSet_SetProcessBlackListTranLog dsc
															INNER JOIN SUNERP.dbo.PitTranCust ptc ON ptc.RowID = dsc.CustomerRID     
															INNER JOIN SUNERP.dbo.PitTran pt ON ptc.PitTranRID = pt.RowID 
                   IF @sCustType IN ('OWNER','AUTH','BOSS') 
				   BEGIN 
					  --客人的信息 -->mAgent (RollsMary)
					  SELECT @sCustomerRID = 0 , @sCustCName = ISNULL(ma.wCName,''), @sCustEName = ISNULL(ma.wEName,''), @sCustIDType = ISNULL(ma.wIDType,''), @sCustIDNo = ISNULL(ma.wIDNo,''), @sCustBirthDate = ma.wBirthDate
			  				 FROM #sDataSet_SetProcessBlackListTranLog dsc
								INNER JOIN SUNERP.dbo.PitTranCust ptc ON ptc.RowID = dsc.CustomerRID
								INNER JOIN SUNERP.dbo.PitTran pt ON ptc.PitTranRID = pt.RowID
								INNER JOIN  RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = ptc.ReferRID
				   END 
				   ELSE IF @sCustType = 'TELBCUST'
				   BEGIN 
					  --客人的信息 -->mCustomer (RollsMary)
					  SELECT @sCustomerRID = ptc.ReferRID , @sCustFromDB = 'RollsMary', @sCustCName = ISNULL(c.wCustCName,''), @sCustEName = ISNULL(c.wCustEName,''), @sCustIDType = ISNULL(c.wIDType,''), @sCustIDNo = ISNULL(c.wIDNo,''), @sCustBirthDate = c.wBirthDate
						FROM #sDataSet_SetProcessBlackListTranLog dsc
							INNER JOIN SUNERP.dbo.PitTranCust ptc ON ptc.RowID = dsc.CustomerRID
							INNER JOIN SUNERP.dbo.PitTran pt ON ptc.PitTranRID = pt.RowID
							INNER JOIN  RollsMary.dbo.mCustomer c ON c.RowID = ptc.ReferRID
				   END 
				   ELSE IF @sCustType = 'CUST'
				   BEGIN 
					  --客人的信息 -->Customer (SUNERP)
					  SELECT @sCustomerRID = ptc.ReferRID , @sCustFromDB = 'SUNERP', @sCustCName = ISNULL(c.CustName,''), @sCustEName = '', @sCustIDType = ISNULL(cid.IDType,''), @sCustIDNo = ISNULL(cid.IDNo,''), @sCustBirthDate = c.BirthDate 
						 FROM #sDataSet_SetProcessBlackListTranLog dsc
							INNER JOIN SUNERP.dbo.PitTranCust ptc ON ptc.RowID = dsc.CustomerRID
							INNER JOIN SUNERP.dbo.PitTran pt ON ptc.PitTranRID = pt.RowID
							INNER JOIN SUNERP.dbo.Customer c ON  c.RowID = ptc.ReferRID
							LEFT JOIN  SUNERP.dbo.CustomerID cid ON c.RowID = cid.CustomerRID
					END
				   ELSE IF @sCustType = 'WALKIN'
				   BEGIN 
					  --客人的信息 -->CustName (PitTranCust)
					  SELECT  @sCustomerRID = 0 ,@sCustCName = ISNULL(ptc.CustName,''), @sCustEName = '', @sCustIDType = '', @sCustIDNo = '', @sCustBirthDate = ''
						 FROM #sDataSet_SetProcessBlackListTranLog dsc
							INNER JOIN SUNERP.dbo.PitTranCust ptc ON ptc.RowID = dsc.CustomerRID
							INNER JOIN SUNERP.dbo.PitTran pt ON ptc.PitTranRID = pt.RowID
				   END
				   --2019-09-18 17:34:24 當CustFromDB='PitTranCust',CustType為null或不為OWNER/AUTH/BOSS/TELBCUST/CUST/WALKIN時，Cust匹配不上的不會寫入Log
				   ELSE 
				   BEGIN 
					  SELECT  @sCustomerRID = 0 ,@sCustCName = '', @sCustEName = '', @sCustIDType = '', @sCustIDNo = '', @sCustBirthDate = ''

				   END
			 END 
			--取得AGENT戶口黑名單
			SET @sResultJson = '';
			EXEC  [spq].[GetBlackListInfoByMatchKey] @sCompNo, 'AGENT', @sAgentCodeIn, NULL, NULL, NULL, NULL,NULL,'N', @sResultJson OUTPUT

			IF ISNULL(@sResultJson,'') <> ''
			BEGIN
				INSERT INTO #sBlackList_SetProcessBlackListTranLog(CompNo, LogType, AgentCodeIn, CustFromDB, CustomerRID, BlackListRID, LogCondition, 
					IsMatchName, IsMatchIDNo, IsMatchBirthDate, BlackListName, BlackListTransliterate, Nationality, BirthDate, IDTypeName, IDNo, BlackListType, BlackListCompNo)
				  SELECT CompNo, LogType, AgentCodeIn, CustFromDB, CustomerRID, BlackListRID, LogCondition, 
					IsMatchName, IsMatchIDNo, IsMatchBirthDate, BlackListName, BlackListTransliterate, Nationality, BirthDate, IDTypeName, IDNo, BlackListType, BlackListCompNo
					FROM OPENJSON(@sResultJson)
					WITH(
					CompNo INT, LogType VARCHAR(15), AgentCodeIn VARCHAR(14), CustFromDB VARCHAR(15),
					CustomerRID BIGINT, BlackListRID BIGINT, LogCondition VARCHAR(30),IsMatchName VARCHAR(1), IsMatchIDNo VARCHAR(1), IsMatchBirthDate VARCHAR(1),
					BlackListName NVARCHAR(50), BlackListTransliterate NVARCHAR(50), Nationality VARCHAR(3), 
					BirthDate DATE, IDTypeName NVARCHAR(30), IDNo VARCHAR(100), BlackListType VARCHAR(10), BlackListCompNo INT
					);
			END
			--取得CUST客人黑名單
			SET @sResultJson = ''; 
			EXEC  [spq].[GetBlackListInfoByMatchKey] @sCompNo, 'CUST', NULL, @sCustFromDB, @sCustomerRID, @sCustCName, @sCustIDNo,@sCustBirthDate, 'N', @sResultJson OUTPUT;
			IF ISNULL(@sResultJson,'') <> ''
			BEGIN
				INSERT INTO #sBlackList_SetProcessBlackListTranLog(CompNo, LogType, AgentCodeIn, CustFromDB, CustomerRID, BlackListRID, LogCondition, 
					IsMatchName, IsMatchIDNo, IsMatchBirthDate, BlackListName, BlackListTransliterate, Nationality, BirthDate, IDTypeName, IDNo, BlackListType, BlackListCompNo)
				SELECT CompNo, LogType, AgentCodeIn, CustFromDB, CustomerRID, BlackListRID, LogCondition, 
					IsMatchName, IsMatchIDNo, IsMatchBirthDate, BlackListName, BlackListTransliterate, Nationality, BirthDate, IDTypeName, IDNo, BlackListType, BlackListCompNo
					FROM OPENJSON(@sResultJson)
					WITH(
					CompNo INT, LogType VARCHAR(15), AgentCodeIn VARCHAR(14), CustFromDB VARCHAR(15),
					CustomerRID BIGINT, BlackListRID BIGINT, LogCondition VARCHAR(30),IsMatchName VARCHAR(1), IsMatchIDNo VARCHAR(1), IsMatchBirthDate VARCHAR(1),
					BlackListName NVARCHAR(50), BlackListTransliterate NVARCHAR(50), Nationality VARCHAR(3), 
					BirthDate DATE, IDTypeName NVARCHAR(30), IDNo VARCHAR(100), BlackListType VARCHAR(10), BlackListCompNo INT
					);
			END
				

			;WITH cteBlackListInfo AS (
				--黑名單的信息
				SELECT bl.CompNo, bl.LogType, bl.AgentCodeIn, bl.CustFromDB, bl.CustomerRID, bl.BlackListRID, bl.LogCondition, 
						bl.BlackListName, bl.BlackListTransliterate, BlackListNationality =  bl.Nationality, BlackListBirthDate = bl.BirthDate, BlackListIDTypeName =  bl.IDTypeName, BlackListIDNo = bl.IDNo, bl.BlackListType, bl.BlackListCompNo			  
					FROM #sBlackList_SetProcessBlackListTranLog bl
			),cteCustInfo AS (
				--客人的信息 -->RollsMary
				SELECT dsc.RowNum, dsc.CompNo, dsc.CageCodeIn, dsc.AgentCodeIn, dsc.CustFromDB, dsc.CustomerRID, LogTransferType = ISNULL(dsc.LogTransferType,''), LogTranType = ISNULL(dsc.LogTranType,''), 
					  LogFinancialTranType = ISNULL(dsc.LogFinancialTranType,''), LogActionType = ISNULL(dsc.LogActionType,''), dsc.UUID, TranNo = ISNULL(dsc.TranNo,''), 
					  CustCName = ISNULL(c.wCustCName,''), CustEName = ISNULL(c.wCustEName,''), CustIDType = ISNULL(c.wIDType,''), CustIDNo = ISNULL(c.wIDNo,''), CustBirthDate = c.wBirthDate,
						dsc.AuthBy, dsc.UpdBy, dsc.UpdDT  
					FROM #sDataSet_SetProcessBlackListTranLog dsc
						INNER JOIN  RollsMary.dbo.mCustomer c ON dsc.CustomerRID = c.RowID
					WHERE dsc.CustFromDB = 'RollsMary'
				UNION ALL
				--客人的信息 -->sunerp
				SELECT dsc.RowNum, dsc.CompNo, dsc.CageCodeIn, dsc.AgentCodeIn, dsc.CustFromDB, dsc.CustomerRID, LogTransferType = ISNULL(dsc.LogTransferType,''), LogTranType = ISNULL(dsc.LogTranType,''), 
					LogFinancialTranType = ISNULL(dsc.LogFinancialTranType,''), LogActionType = ISNULL(dsc.LogActionType,''), dsc.UUID, TranNo = ISNULL(dsc.TranNo,''), 
					  CustCName = ISNULL(c.CustName,''), CustEName = '', CustIDType = ISNULL(cid.IDType,''), CustIDNo = ISNULL(cid.IDNo,''), CustBirthDate = c.BirthDate,
						dsc.AuthBy, dsc.UpdBy, dsc.UpdDT  
					FROM #sDataSet_SetProcessBlackListTranLog dsc
						INNER JOIN SUNERP.dbo.Customer c ON dsc.CustomerRID = c.RowID
						LEFT JOIN  SUNERP.dbo.CustomerID cid ON c.RowID = cid.CustomerRID
					WHERE dsc.CustFromDB = 'SUNERP'
				--2019-09-16 12:04:16 黑名單加多CustFromDB: PitTranCust  Logic
                 UNION ALL
                 --客人的信息 
				 SELECT dsc.RowNum, dsc.CompNo, dsc.CageCodeIn, dsc.AgentCodeIn, dsc.CustFromDB, dsc.CustomerRID, LogTransferType = ISNULL(dsc.LogTransferType,''), LogTranType = ISNULL(dsc.LogTranType,''), 
					 LogFinancialTranType = ISNULL(dsc.LogFinancialTranType,''), LogActionType = ISNULL(dsc.LogActionType,''), dsc.UUID, TranNo = ISNULL(dsc.TranNo,''), 
					  CustCName = ISNULL(@sCustCName,''), CustEName = ISNULL(@sCustEName,''), CustIDType = ISNULL(@sCustIDType,''), CustIDNo = ISNULL(@sCustIDNo,''), CustBirthDate = @sCustBirthDate,
					   dsc.AuthBy, dsc.UpdBy, dsc.UpdDT  
					 FROM #sDataSet_SetProcessBlackListTranLog dsc
					 WHERE dsc.CustFromDB = 'PitTranCust' 
			),cteAgentCustInfo AS (
			--戶口信息
				SELECT c.RowNum, c.CompNo, c.CageCodeIn, c.AgentCodeIn, c.CustFromDB, c.CustomerRID, c.LogTransferType, c.LogTranType, 
						c.LogFinancialTranType, c.LogActionType, c.UUID, c.TranNo, 
						AgentCName = ISNULL(ma.wCName,''),  AgentEName = ISNULL(ma.wEName,''), AgentIDType = ISNULL(ma.wIDType,''), AgentIDNo = ISNULL(ma.wIDNo,''), AgentBirthDate = ma.wBirthDate,
						c.CustCName, c.CustEName, c.CustIDType, c.CustIDNo, c.CustBirthDate, c.AuthBy, c.UpdBy, c.UpdDT
					FROM cteCustInfo c
					INNER JOIN  RollsMary.dbo.mAgent ma ON c.AgentCodeIn = ma.wAgentCodeIn
					

			)
			-- Join了客人的信息 & 黑名單的信息
		    SELECT @sUpdateJson = (	SELECT RowID = 0, c.CompNo, c.CageCodeIn, c.AgentCodeIn, LogType = cb.LogType, c.CustFromDB, c.CustomerRID,cb.BlackListRID, cb.BlackListType, c.LogTransferType, 
					c.LogFinancialTranType, c.LogActionType, c.LogTranType, 
					c.UUID, c.TranNo, cb.LogCondition, 
					c.AgentCName, c.AgentEName, c.AgentIDType, c.AgentIDNo, c.AgentBirthDate,
					c.CustCName, c.CustEName, c.CustIDType, c.CustIDNo, c.CustBirthDate,  
					cb.BlackListName, cb.BlackListTransliterate,cb.BlackListNationality, cb.BlackListIDTypeName, cb.BlackListIDNo, cb.BlackListBirthDate, c.AuthBy, c.UpdBy, c.UpdDT,
					RecordState = 'I'
				 FROM cteAgentCustInfo AS c, cteBlackListInfo AS cb FOR JSON PATH);
			

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

       --寫入
		EXEC spa.SetBlackListTranLog @pBaseJson= @pBaseJson, -- nvarchar(max)
				@pJson = @sUpdateJson, -- nvarchar(max)
				@pMainCompNo = @sCompNo, -- int
				@pReturnResultSet =' N', -- char(1)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
					 

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	IF @sTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
	       END

    END TRY
	BEGIN CATCH
			DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	 END CATCH

	 		--------Log Json SP Param  ***s***---------
		DECLARE  @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
		EXEC spa.WriteJsonSpLog @pSpName = @sSpName,    -- varchar(100)
		                        @pBaseJson = @pBaseJson, -- nvarchar(max)
		                        @pJson = @pJson,     -- nvarchar(max)
		                        @pLogErrCode = @pErrCode, -- Only Log,不會OUTPUT
		                        @pLogErrMsg = @pErrMsg    -- Only Log,不會 OUTPUT
        ---------END Log Json Sp Param-------------------------------

	IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessBlackListTranLog') IS NOT NULL
        DROP TABLE #sBaseDataSet_SetProcessBlackListTranLog;
	IF OBJECT_ID('tempdb..#sDataSet_SetProcessBlackListTranLog') IS NOT NULL
        DROP TABLE #sDataSet_SetProcessBlackListTranLog;
	IF OBJECT_ID('tempdb..#sDataSet_SetProcessBlackListTranLog') IS NOT NULL
        DROP TABLE #sDataSet_SetProcessBlackListTranLog;
	IF OBJECT_ID('tempdb..#sBlackList_SetProcessBlackListTranLog') IS NOT NULL
		DROP TABLE #sBlackList_SetProcessBlackListTranLog;
END

GO
