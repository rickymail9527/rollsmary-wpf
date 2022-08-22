SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBlackListInfoByMatchKeyV2](
/*
  版面: 綜合理財/ 綜合借貸/查數易/存卡 時選戶口或查看單據,Check黑名單
  OP#37040: [Cage] 黑名單提示優化  
  條件: 1.姓名+證件號碼+出生日期 : NAME_IDNO_BIRTHDATE   2.證件號碼 IDNO  3.姓名+證件號碼 NAME_IDNO  4.姓名+出生日期: NAME_BIRTHDATE  5.姓名 NAME	
  開戶時條件：1.姓名+證件號碼 2.姓名+出生日期

  OP#40521, [黑名單] 黑名單優化
  -Fix No CompCname issue

*/
	@pJson NVARCHAR(MAX),   -- 需要check的lst，支持多個
	@pCompNo INT, --用於Check賭場黑名單
	@pRtnResult CHAR(1) = 'Y', -- Y返回查詢結果， N只返回@pResultJson
	@pResultJson NVARCHAR(max)  = '' OUTPUT   --@pRtnResult = 'N'時返回json
/*  
  2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100)
  2020-07-22 16:30 OP#39426 黑名單增加提示條件  AG_SUMMARY_AUTH  查數易 戶口/授權 
  2020-08-07  10:57 Fix ProhibitEndDate爲NULL/@pCompNo = 0時 查數易 戶口/客人黑名單查不出來

   參數說明:
   LogType VARCHAR(15),--AGENT/CUST/CREATE_ACCOUNT/AGENT_SUMMARY/AG_SUMMARY_AUTH/CUST_TRAVEL,  AGENT:後面的Param只需要傳AgentCodeIn, CUST:後面的參數不用傳AgentCodeIn,CREATE_ACCOUNT:開戶, AGENT_SUMMARY:查數易只傳AgentCodeIn，要check所有相關客人
						AG_SUMMARY_AUTH  查數易 戶口/授權   CUST_TRAVEL 戶口/客人/推廣 > 戶口/客人
   CustFromDB VARCHAR(15) = '', --RollsMary/SUNERP
   CustomerRID BIGINT = NULL ,--傳了CustomerRID > 0, 只會看CustomerRID,  另外兩個 CustName,CustIDNo & BirthDate 可以不傳,傳了也會忽略

  EXEC sunerp.spq.GetBlackListInfoByMatchKeyV2
  N'[{"LogType":"AGENT_SUMMARY",
      "AgentCodeIn":"1000010180",
	  "CustFromDB":"",
      "CustomerRID":0,
      "CustName":"",
	  "CustIDNo":"",
	  "CustBirthDate":""}]'
    ,0,'Y',''

	
 EXEC sunerp.spq.GetBlackListInfoByMatchKeyV2 
  N'[{"LogType":"AG_SUMMARY_AUTH",
      "AgentCodeIn":"1000010180",
	  "CustFromDB":"",
      "CustomerRID":0,
      "CustName":"",
	  "CustIDNo":"",
	  "CustBirthDate":""}]'
    ,0,'Y',''

	 EXEC SUNERP.spq.GetBlackListInfoByMatchKeyV2 
	  N'[{"LogType":"CUST_TRAVEL",
		  "AgentCodeIn":"10000000010148",
		  "CustFromDB":"CRM",
		  "CustomerRID":0,
		  "CustName":"Test02", "CustBirthDate":"1987-08-02"},
		  {"LogType":"CUST_TRAVEL_ID",
		  "AgentCodeIn":"10000000010148",
		  "CustFromDB":"CRM",
		  "CustIDNo":"E83223279"},{"LogType":"CUST_TRAVEL_ID",
		  "AgentCodeIn":"10000000010148",
		  "CustFromDB":"CRM",
		  "CustIDNo":"E83223279"]'
		,0,'Y',''*/
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow DATE = dbo.fnUTC8Now();


	--For dbml Return
	IF 1 = 0
	BEGIN
		DECLARE @sRtnTable AS TABLE(
			CompNo INT,
			LogType VARCHAR(15),
			AgentCodeIn VARCHAR(14),
			CustFromDB VARCHAR(15),
			CustomerRID BIGINT,
			BlackListRID BIGINT,
			LogCondition VARCHAR(30),
			IsMatchName VARCHAR(1),
			IsMatchIDNo VARCHAR(1),
			IsMatchBirthDate VARCHAR(1),
			BlackListName NVARCHAR(50), BlackListTransliterate NVARCHAR(50), Nationality VARCHAR(3), 
			BirthDate DATE, IDTypeName NVARCHAR(30), IDNo VARCHAR(100), BlackListType VARCHAR(10), BlackListCompNo INT, BlackListCompName NVARCHAR(30)
			,PhotoData VARBINARY(MAX),PhotoUUID VARCHAR(30),ProhibitEndDate DATE,CheckName NVARCHAR(30),
			Remark NVARCHAR(200)
		);
		SELECT * FROM @sRtnTable; return;
	END

	CREATE TABLE #sDataSet_InputCheckLst(
		RowNum BIGINT,LogType VARCHAR(15),AgentCodeIn VARCHAR(14),CustFromDB VARCHAR(15),CustomerRID BIGINT,CustName NVARCHAR(30),CustIDNo VARCHAR(100),CustBirthDate DATE
	);

	INSERT INTO #sDataSet_InputCheckLst	(
	    RowNum,
	    LogType,
	    AgentCodeIn,
	    CustFromDB,
	    CustomerRID,
	    CustName,
	    CustIDNo,
	    CustBirthDate
	)

	SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY LogType) ,
                LogType,
                AgentCodeIn,
                CustFromDB,
                CustomerRID,
                CustName,
                CustIDNo,
                CustBirthDate 
    FROM    
		OPENJSON(@pJson)		
	WITH (LogType VARCHAR(15),AgentCodeIn VARCHAR(14),CustFromDB VARCHAR(15),CustomerRID BIGINT,CustName NVARCHAR(30),CustIDNo VARCHAR(100),CustBirthDate DATE);   

	CREATE TABLE #sRtnTable (
		CompNo INT,
		LogType VARCHAR(15),
		AgentCodeIn VARCHAR(14),
		CustFromDB VARCHAR(15),
		CustomerRID BIGINT,
		BlackListRID BIGINT,
		LogCondition VARCHAR(30),
		IsMatchName VARCHAR(1),
		IsMatchIDNo VARCHAR(1),
		IsMatchBirthDate VARCHAR(1),
		BlackListName NVARCHAR(50), BlackListTransliterate NVARCHAR(50), Nationality VARCHAR(3), 
		BirthDate DATE, IDTypeName NVARCHAR(30), IDNo VARCHAR(100), BlackListType VARCHAR(10), BlackListCompNo INT, BlackListCompName NVARCHAR(30)
		,PhotoData VARBINARY(MAX),PhotoUUID VARCHAR(30),ProhibitEndDate DATE,CheckName NVARCHAR(30),Remark NVARCHAR(200)
	);

	DECLARE @sName  NVARCHAR(30),--AGENT/CUST  Name
			@sBirthDate  DATE,-- BirthDate
			@sIDType VARCHAR(10),
			@sIDNo VARCHAR(100),
			@sLogType VARCHAR(15),
			@sAgentCodeIn VARCHAR(14),
			@sCustomerRID BIGINT,
			@sCustFromDB VARCHAR(15),
			@sCurIndex INT = 1,
			@sInputCount INT;

	CREATE TABLE #sIDNoList(
	  IDType VARCHAR(10),
	  IDNo VARCHAR(100) --IDNo List
	);

	SELECT @sInputCount = COUNT(*) FROM #sDataSet_InputCheckLst
	WHILE(@sCurIndex <= @sInputCount)  BEGIN
	   SELECT @sLogType = LogType, @sAgentCodeIn = AgentCodeIn,@sCustomerRID = CustomerRID, @sCustFromDB = CustFromDB  FROM #sDataSet_InputCheckLst WHERE RowNum = @sCurIndex;

		 IF @sLogType = 'CUST_TRAVEL_ID'
		 BEGIN
			 SET @sCurIndex = @sCurIndex + 1;
			 CONTINUE;
		 END


	    IF @sLogType = 'AGENT' OR  @sLogType = 'AGENT_SUMMARY' OR @sLogType = 'AG_SUMMARY_AUTH'
		BEGIN
			SELECT  @sName = ma.wCName, @sBirthDate =  ma.wBirthDate, @sIDType = ma.wIDType, @sIDNo = ma.wIDNo		
				FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn;
			IF ISNULL(@sIDNo, '') <>  ''
			BEGIN
				INSERT INTO #sIDNoList(IDType, IDNo)
					VALUES(@sIDType, @sIDNo);
			END
		
		END
		ELSE IF @sLogType = 'CUST'
		BEGIN
			IF ISNULL(@sCustomerRID,0) = 0 
			BEGIN
				SELECT @sName = CustName, @sIDNo = CustIDNo, @sBirthDate = CustBirthDate FROM #sDataSet_InputCheckLst WHERE RowNum = @sCurIndex;	
				IF ISNULL(@sIDNo, '') <>  ''
				BEGIN
					INSERT INTO #sIDNoList(IDType, IDNo)
						VALUES('', @sIDNo);
				END
			END
			ELSE 
			BEGIN
				--sunerp會有多個證件
				IF @sCustFromDB = 'SUNERP'
				BEGIN
					SELECT @sName = CustName, @sBirthDate = BirthDate 
						FROM  dbo.Customer c 
						WHERE c.RecStatus = 'A' AND c.RowID = @sCustomerRID

					;WITH cteIdList AS (
						SELECT cid.IDType, cid.IDNo
							FROM dbo.CustomerID cid
							INNER JOIN dbo.Customer c ON cid.CustomerRID = c.RowID
							WHERE c.RowID = @sCustomerRID AND ISNULL(cid.IDNo, '') <> ''
					)
					INSERT INTO #sIDNoList(IDType, IDNo)
					 SELECT cid.IDType, cid.IDNo
						FROM cteIdList cid;
				END
				ELSE
				BEGIN
					SELECT  @sName = c.wCustCName, @sBirthDate =  c.wBirthDate, @sIDType = c.wIDType, @sIDNo = c.wIDNo
						FROM RollsMary.dbo.mCustomer c WHERE c.RowID = @sCustomerRID;
					IF ISNULL(@sIDNo, '') <>  ''
					BEGIN
						INSERT INTO #sIDNoList(IDType, IDNo)
							VALUES(@sIDType, @sIDNo);
					END
				END

			END
		END
		ELSE IF @sLogType = 'CREATE_ACCOUNT'  --2020-03-09 18:00:00 OP#37134, 新增員工黑名單
		BEGIN
			IF(ISNULL(@sAgentCodeIn,'') <> '') BEGIN
				 SELECT @sName = wCName, @sIDNo = wIDNo, @sBirthDate = wBirthDate FROM RollsMary.dbo.mAgent WHERE wAgentCodeIn = @sAgentCodeIn
			END ELSE BEGIN
				 SELECT @sName = CustName, @sIDNo = CustIDNo, @sBirthDate = CustBirthDate FROM #sDataSet_InputCheckLst WHERE RowNum = @sCurIndex;	
			END
	        
			IF ISNULL(@sIDNo, '') <>  ''
			BEGIN
				INSERT INTO #sIDNoList(IDType, IDNo)
					VALUES('', @sIDNo);
			END
		END
		ELSE IF @sLogType = 'CUST_TRAVEL' --OP#39426 戶口/客人/推廣 > 戶口/客人  > 客戶內的資料加入黑名單checking
		BEGIN
			SELECT @sName = CustName, @sIDNo = CustIDNo, @sBirthDate = CustBirthDate FROM #sDataSet_InputCheckLst WHERE RowNum = @sCurIndex;	

			--IDNo
			INSERT INTO #sIDNoList(
			    IDType, IDNo
			)
			SELECT '', CustIDNo
				FROM #sDataSet_InputCheckLst ds
				WHERE ds.LogType = 'CUST_TRAVEL_ID' AND  ds.AgentCodeIn = @sAgentCodeIn;


		END

	   	;WITH  cteBlackListResult AS(
			SELECT 
			        CompNo = @pCompNo,
					LogType =  @sLogType,
					AgentCodeIn = @sAgentCodeIn,
					CustFromDB = @sCustFromDB,
					CustomerRID = 	@sCustomerRID,
					BlackListRID = bl.RowID,
					IsMatchName =  CASE WHEN  (ISNULL(@sName,'') <> '' AND @sName IN(bl.BlackListName, bl.BlackListTransliterate)) THEN 'Y' ELSE 'N' END,
					IsMatchIDNo = CASE WHEN  (EXISTS(SELECT 1 FROM #sIDNoList) AND bl.IDNo IN(SELECT IDNo FROM #sIDNoList)) THEN 'Y' ELSE 'N' END,
					IsMatchBirthDate = CASE WHEN (@sBirthDate IS NOT NULL AND bl.BirthDate IS NOT NULL AND @sBirthDate = bl.BirthDate) THEN 'Y' ELSE 'N' END,		      
					bl.BlackListName, bl.BlackListTransliterate, bl.Nationality, bl.BirthDate, bl.IDTypeName,  bl.IDNo, bl.BlackListType, bl.BlackListCompNo,
					bl.ProhibitEndDate,bl.Remark
			FROM dbo.BlackList bl 
			WHERE bl.RecStatus = 'A' 
				AND (bl.ProhibitEndDate >= @sNow OR bl.ProhibitEndDate IS NULL) --2020-08-07 禁止期限爲NULL時也要出
				AND ( (ISNULL(@sName,'') <> '' AND @sName IN(bl.BlackListName, bl.BlackListTransliterate))  --5.姓名 NAME	
						OR (EXISTS(SELECT 1 FROM #sIDNoList) AND bl.IDNo IN(SELECT IDNo FROM #sIDNoList))--	2.證件號碼 IDNO 
					)
				AND (bl.BlackListType <> 'COMP' 
						OR (ISNULL(@pCompNo, 0) <> 0 AND bl.BlackListType = 'COMP' AND  bl.BlackListCompNo = @pCompNo) OR (@pCompNo = 0 AND bl.BlackListType = 'COMP') --2020-08-07 @pCompNo爲0時也要出公司黑名單
						)
				AND (@sLogType <> 'CREATE_ACCOUNT'  -- 2020-03-31_09:40:59 開戶只要出集團黑名單同員工黑名單就可以了
				     OR (@sLogType = 'CREATE_ACCOUNT' AND bl.BlackListType IN('GROUP','EMPLOYEE') AND @sName IN(bl.BlackListName, bl.BlackListTransliterate) 
					     AND (bl.IDNo IN(SELECT IDNo FROM #sIDNoList) OR  @sBirthDate = bl.BirthDate)
						)
					 ) 
		)
		INSERT INTO #sRtnTable(CompNo, LogType, AgentCodeIn, CustFromDB, CustomerRID, BlackListRID, LogCondition, IsMatchName, IsMatchIDNo, IsMatchBirthDate, 
				BlackListName, BlackListTransliterate, Nationality, BirthDate, IDTypeName, IDNo, BlackListType, BlackListCompNo, BlackListCompName, PhotoData, PhotoUUID, ProhibitEndDate, CheckName, Remark)
		SELECT cbl.CompNo, cbl.LogType, cbl.AgentCodeIn, cbl.CustFromDB, cbl.CustomerRID, cbl.BlackListRID, 
			   LogCondition =  CASE WHEN  cbl.IsMatchName = 'Y' AND cbl.IsMatchIDNo = 'Y' AND cbl.IsMatchBirthDate = 'Y'	
								THEN 'NAME_IDNO_BIRTHDATE' 
								WHEN  cbl.IsMatchName = 'Y' AND cbl.IsMatchIDNo = 'Y' 	
								THEN 'NAME_IDNO'
								WHEN  cbl.IsMatchName = 'Y'  AND cbl.IsMatchBirthDate = 'Y'
								THEN 'NAME_BIRTHDATE'
								WHEN  cbl.IsMatchName = 'Y' 
								THEN 'NAME'
								WHEN  cbl.IsMatchIDNo = 'Y' 
								THEN 'IDNO'
								ELSE '' END,  
				cbl.IsMatchName, cbl.IsMatchIDNo, cbl.IsMatchBirthDate, 
				cbl.BlackListName, cbl.BlackListTransliterate, cbl.Nationality, cbl.BirthDate, cbl.IDTypeName, cbl.IDNo, cbl.BlackListType, cbl.BlackListCompNo, mp.wCName AS BlackListCompName, 
				NULL AS PhotoData, NULL AS PhotoUUID,cbl.ProhibitEndDate, '' AS CheckName, cbl.Remark
		FROM cteBlackListResult cbl
		LEFT JOIN #sRtnTable rt ON cbl.BlackListRID = rt.BlackListRID
		LEFT JOIN RollsMary.dbo.mCompany mp ON mp.wCompNo = cbl.BlackListCompNo
		WHERE rt.BlackListRID IS NULL

		--查數易要check所有相關戶口
		IF @sLogType = 'AGENT_SUMMARY' BEGIN
		  ;WITH  cteBlackListResult AS(
		  SELECT DISTINCT  CompNo = @pCompNo,
					LogType =  @sLogType,
					AgentCodeIn = @sAgentCodeIn,
					CustFromDB = @sCustFromDB,
					CustomerRID = 	@sCustomerRID,
					BlackListRID = bl.RowID,
					IsMatchName =  CASE WHEN (ISNULL(mc2.wCustCName,'') <> '' AND mc2.wCustCName IN(bl.BlackListName, bl.BlackListTransliterate)) THEN 'Y' ELSE 'N' END,
					IsMatchIDNo = CASE WHEN  (mc.wIDNo = bl.IDNo) THEN 'Y' ELSE 'N' END,
					IsMatchBirthDate = CASE WHEN (IIF(mc.RowID IS NULL,mc2.wBirthDate, mc.wBirthDate) IS NOT NULL AND bl.BirthDate IS NOT NULL AND IIF(mc.RowID IS NULL,mc2.wBirthDate, mc.wBirthDate) = bl.BirthDate) THEN 'Y' ELSE 'N' END,		      
					bl.BlackListName, bl.BlackListTransliterate, bl.Nationality, bl.BirthDate, bl.IDTypeName,  bl.IDNo, bl.BlackListType, bl.BlackListCompNo,
					bl.ProhibitEndDate,ISNULL(mc.wCustCName,mc2.wCustCName) AS CheckName,bl.Remark 
			FROM dbo.BlackList bl 
			LEFT JOIN RollsMary.dbo.mCustomer mc ON mc.wAgentCodeIn = @sAgentCodeIn AND mc.wStatus = 'A' AND bl.IDNo <> '' AND mc.wCustCName IS NOT NULL AND bl.IDNo = mc.wIDNo
			LEFT JOIN RollsMary.dbo.mCustomer mc2 ON mc2.wAgentCodeIn = @sAgentCodeIn AND mc2.wStatus = 'A' AND mc2.wCustCName IS NOT NULL AND (bl.BlackListName = mc2.wCustCName OR bl.BlackListTransliterate = mc2.wCustCName)
			WHERE bl.RecStatus = 'A' AND (bl.ProhibitEndDate >= @sNow OR bl.ProhibitEndDate IS NULL)
			AND (mc.RowID IS NOT NULL OR mc2.RowID IS NOT NULL)
			  AND (bl.BlackListType <> 'COMP' 
					 OR (ISNULL(@pCompNo, 0) <> 0 AND bl.BlackListType = 'COMP' AND  bl.BlackListCompNo = @pCompNo) OR (@pCompNo = 0 AND bl.BlackListType = 'COMP') --2020-08-07 @pCompNo爲0時也要出公司黑名單
				  )
		  )
		  INSERT INTO #sRtnTable(CompNo, LogType, AgentCodeIn, CustFromDB, CustomerRID, BlackListRID, LogCondition, IsMatchName, IsMatchIDNo, IsMatchBirthDate, 
				BlackListName, BlackListTransliterate, Nationality, BirthDate, IDTypeName, IDNo, BlackListType, BlackListCompNo, BlackListCompName, PhotoData, PhotoUUID, ProhibitEndDate, CheckName, Remark)
			SELECT cbl.CompNo, cbl.LogType, cbl.AgentCodeIn, cbl.CustFromDB, cbl.CustomerRID, cbl.BlackListRID, 
				   LogCondition =  CASE WHEN  cbl.IsMatchName = 'Y' AND cbl.IsMatchIDNo = 'Y' AND cbl.IsMatchBirthDate = 'Y'	
									THEN 'NAME_IDNO_BIRTHDATE' 
									WHEN  cbl.IsMatchName = 'Y' AND cbl.IsMatchIDNo = 'Y' 	
									THEN 'NAME_IDNO'
									WHEN  cbl.IsMatchName = 'Y'  AND cbl.IsMatchBirthDate = 'Y'
									THEN 'NAME_BIRTHDATE'
									WHEN  cbl.IsMatchName = 'Y' 
									THEN 'NAME'
									WHEN  cbl.IsMatchIDNo = 'Y' 
									THEN 'IDNO'
									ELSE '' END,  
					cbl.IsMatchName, cbl.IsMatchIDNo, cbl.IsMatchBirthDate, 
					cbl.BlackListName, cbl.BlackListTransliterate, cbl.Nationality, cbl.BirthDate, cbl.IDTypeName, cbl.IDNo, cbl.BlackListType, cbl.BlackListCompNo, mp.wCName AS BlackListCompName, 
					NULL AS PhotoData, NULL AS PhotoUUID,cbl.ProhibitEndDate, cbl.CheckName, cbl.Remark
			FROM cteBlackListResult cbl
			LEFT JOIN #sRtnTable rt ON cbl.BlackListRID = rt.BlackListRID
			LEFT JOIN RollsMary.dbo.mCompany mp ON mp.wCompNo = cbl.BlackListCompNo
			WHERE rt.BlackListRID IS NULL
		END --End  AGENT_SUMMARY

		--OP#39426 黑名單增加提示條件 加授權人
		IF @sLogType = 'AG_SUMMARY_AUTH'
		BEGIN
		   ;WITH cteAuth AS (
			SELECT ma.RowID, ma.wAgentCodeIn, ma.wAgentCode, ma.wCName AS wAgentCName, ma.wBirthDate, ma.wIDType, ma.wIDNo
				FROM RollsMary.dbo.mAgent ma
				WHERE ma.wUpLvlAgentCodeIn = @sAgentCodeIn AND ma.wType = 'AUTH' AND ma.wStatus IN('A')
					AND ma.wAuthIdentity NOT IN('ASSISTANT', 'MARKETNG', 'DIRECTOR', 'MDBOSS') --查數易Client 加上了Filter \RollsMary.Agent\ViewModel\AgentSummaryViewModel.cs Line 2574
		 
		 ),cteBlackListResult AS(
		  SELECT DISTINCT  CompNo = @pCompNo,
					LogType =  @sLogType,
					AgentCodeIn = @sAgentCodeIn,
					CustFromDB = @sCustFromDB,
					CustomerRID = 	@sCustomerRID,
					BlackListRID = bl.RowID,
					IsMatchName =  CASE WHEN (ISNULL(auth_name.wAgentCName,'') <> '' AND auth_name.wAgentCName IN(bl.BlackListName, bl.BlackListTransliterate)) THEN 'Y' ELSE 'N' END,
					IsMatchIDNo = CASE WHEN  (auth_id.wIDNo = bl.IDNo) THEN 'Y' ELSE 'N' END,
					IsMatchBirthDate = CASE WHEN (IIF(auth_id.RowID IS NULL,auth_name.wBirthDate, auth_id.wBirthDate) IS NOT NULL AND bl.BirthDate IS NOT NULL AND IIF(auth_id.RowID IS NULL,auth_name.wBirthDate, auth_id.wBirthDate) = bl.BirthDate) THEN 'Y' ELSE 'N' END,		      
					bl.BlackListName, bl.BlackListTransliterate, bl.Nationality, bl.BirthDate, bl.IDTypeName,  bl.IDNo, bl.BlackListType, bl.BlackListCompNo,
					bl.ProhibitEndDate,ISNULL(auth_id.wAgentCName,auth_name.wAgentCName) AS CheckName,bl.Remark 
			FROM dbo.BlackList bl 
			LEFT JOIN cteAuth auth_id ON  bl.IDNo <> '' AND  bl.IDNo = auth_id.wIDNo --授權人Hit中身份證
			LEFT JOIN cteAuth auth_name ON auth_name.wAgentCName IS NOT NULL AND (bl.BlackListName = auth_name.wAgentCName OR bl.BlackListTransliterate = auth_name.wAgentCName) --授權人Hit中姓名
			WHERE bl.RecStatus = 'A' AND (bl.ProhibitEndDate >= @sNow OR bl.ProhibitEndDate IS NULL)
				AND (auth_id.RowID IS NOT NULL OR auth_name.RowID IS NOT NULL)
			   AND (bl.BlackListType <> 'COMP' 
					 OR (ISNULL(@pCompNo, 0) <> 0 AND bl.BlackListType = 'COMP' AND  bl.BlackListCompNo = @pCompNo)  OR (@pCompNo = 0 AND bl.BlackListType = 'COMP') --2020-08-07 @pCompNo爲0時也要出公司黑名單
				  )
		  )
		  INSERT INTO #sRtnTable(CompNo, LogType, AgentCodeIn, CustFromDB, CustomerRID, BlackListRID, LogCondition, IsMatchName, IsMatchIDNo, IsMatchBirthDate, 
				BlackListName, BlackListTransliterate, Nationality, BirthDate, IDTypeName, IDNo, BlackListType, BlackListCompNo, BlackListCompName, PhotoData, PhotoUUID, ProhibitEndDate, CheckName, Remark)
			SELECT cbl.CompNo, cbl.LogType, cbl.AgentCodeIn, cbl.CustFromDB, cbl.CustomerRID, cbl.BlackListRID, 
				   LogCondition =  CASE WHEN  cbl.IsMatchName = 'Y' AND cbl.IsMatchIDNo = 'Y' AND cbl.IsMatchBirthDate = 'Y'	
									THEN 'NAME_IDNO_BIRTHDATE' 
									WHEN  cbl.IsMatchName = 'Y' AND cbl.IsMatchIDNo = 'Y' 	
									THEN 'NAME_IDNO'
									WHEN  cbl.IsMatchName = 'Y'  AND cbl.IsMatchBirthDate = 'Y'
									THEN 'NAME_BIRTHDATE'
									WHEN  cbl.IsMatchName = 'Y' 
									THEN 'NAME'
									WHEN  cbl.IsMatchIDNo = 'Y' 
									THEN 'IDNO'
									ELSE '' END,  
					cbl.IsMatchName, cbl.IsMatchIDNo, cbl.IsMatchBirthDate, 
					cbl.BlackListName, cbl.BlackListTransliterate, cbl.Nationality, cbl.BirthDate, cbl.IDTypeName, cbl.IDNo, cbl.BlackListType, cbl.BlackListCompNo, mp.wCName AS BlackListCompName, 
					NULL AS PhotoData, NULL AS PhotoUUID,cbl.ProhibitEndDate, cbl.CheckName, cbl.Remark
			FROM cteBlackListResult cbl
			LEFT JOIN #sRtnTable rt ON cbl.BlackListRID = rt.BlackListRID
			LEFT JOIN RollsMary.dbo.mCompany mp ON mp.wCompNo = cbl.BlackListCompNo
			WHERE rt.BlackListRID IS NULL

		END


	    SET @sCurIndex = @sCurIndex + 1;
	END
	
	IF ISNULL(@pRtnResult,'') = 'Y'
	BEGIN
		SELECT rt.CompNo ,rt.LogType,rt.AgentCodeIn ,rt.CustFromDB ,rt.CustomerRID ,rt.BlackListRID ,rt.LogCondition ,rt.IsMatchName, rt.IsMatchIDNo, rt.IsMatchBirthDate,
		rt.BlackListName , rt.BlackListTransliterate, rt.Nationality, rt.BirthDate, rt.IDTypeName, rt.IDNo, rt.BlackListType, rt.BlackListCompNo ,rt.BlackListCompName,
		PhotoData = dt.FileData, dt.UUID AS PhotoUUID, rt.ProhibitEndDate, rt.CheckName,rt.Remark
		FROM #sRtnTable rt
		LEFT JOIN SUNERP_Doc.[dbo].[Document] dt ON dt.RefTable = 'BlackList' AND dt.RefRID = rt.BlackListRID AND dt.RecStatus = 'A' AND dt.SizeType = 'M' 
		
		  
	END
	ELSE
    BEGIN --返回Json
		SELECT @pResultJson = (SELECT rt.CompNo ,rt.LogType,rt.AgentCodeIn ,rt.CustFromDB ,rt.CustomerRID ,rt.BlackListRID ,rt.LogCondition ,rt.IsMatchName, rt.IsMatchIDNo, rt.IsMatchBirthDate,
			rt.BlackListName , rt.BlackListTransliterate, rt.Nationality, rt.BirthDate, rt.IDTypeName, rt.IDNo, rt.BlackListType, rt.BlackListCompNo ,rt.BlackListCompName,
			PhotoData = dt.FileData, dt.UUID AS PhotoUUID, rt.ProhibitEndDate, rt.CheckName, rt.Remark
			FROM #sRtnTable rt
			LEFT JOIN SUNERP_Doc.[dbo].[Document] dt ON dt.RefTable = 'BlackList' AND dt.RefRID = rt.BlackListRID AND dt.RecStatus = 'A' AND dt.SizeType = 'M' 
			FOR JSON PATH);
	END

	IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
        DROP TABLE #sRtnTable;
	IF OBJECT_ID('tempdb..#sIDNoList') IS NOT NULL
        DROP TABLE #sIDNoList;
	IF OBJECT_ID('tempdb..#sDataSet_InputCheckLst') IS NOT NULL
        DROP TABLE #sDataSet_InputCheckLst;
END

GO
