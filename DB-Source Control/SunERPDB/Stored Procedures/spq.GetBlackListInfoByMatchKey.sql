SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBlackListInfoByMatchKey](
/*
  版面: 綜合理財/ 綜合借貸/場面入場 時選戶口,或客人Check黑名單
  OP#26107: 如客人名稱名稱中客人黑名單時需要彈出提示並顯示 [出生日期] & [證件號碼] & [是否DICJ / 賭場 / 集團黑名單]     
  條件: 1.姓名+證件號碼+出生日期 : NAME_IDNO_BIRTHDATE   2.證件號碼 IDNO  3.姓名+證件號碼 NAME_IDNO  4.姓名+出生日期: NAME_BIRTHDATE  5.姓名 NAME		
  注: [spa].[SetProcessBlackListTranLog] 會引用這個SP, 修改Return Value  & Param時,  要同時改這個SP.

*/
	@pCompNo INT, --用於Check賭場黑名單
	@pLogType VARCHAR(15),--AGENT/CUST/CREATE_ACCOUNT,  AGENT:後面的Param只需要傳@pAgentCodeIn, CUST:後面的參數不用傳@pAgentCodeIn,其它@pCust的都可能要傳,CREATE_ACCOUNT:開戶
	@pAgentCodeIn VARCHAR(14),--@pMatchType
	@pCustFromDB VARCHAR(15) = '', --RollsMary/SUNERP
	@pCustomerRID BIGINT = NULL ,--傳了 @pCustomerRID > 0, 只會看pCustomerRID,  另外兩個 @pCustName,@pCustIDNo &  @pBirthDate 可以不傳,傳了也會忽略
	@pCustName NVARCHAR(30) = NULL,
	@pCustIDNo VARCHAR(30) = NULL, 
	@pCustBirthDate DATE = NULL, 
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = '' OUTPUT

/*  
  2019-08-26 10:49:25 Create  ***s***
  2019-08-27 12:00:00 修改增加類型條件
  2019-08-27 14:49:06 RollsMary Filter時改爲用@sCustCName &  @sCustIDNo
  2019-09-03 12:25:52 修改黑名單新Logic(mCustBlackList不用, 改爲用sunerp.dbo.BlackList) , SP Rename  [spq].[GetCustBlackListInfoByMatchCustKey]--> [spq].[GetBlackListInfoByMatchKey] ***s***
  2019-09-10 15:42:03 修改LogCondition的长度 VARCHAR(15)->VARCHAR(30) ***h***
  2020-03-12 15:30:00 OP#37134, 新增員工黑名單(hit條件：1.中個名+中出生日期 2.中個名+中證件號碼)
  2020-03-12 15:30:00 OP#37134, 加 PhotoData 返回
  2020-03-25_15:43:19 SUNERP_Doc.[dbo].[Document]加入Filter: RefTable = 'BlackList'
  2020-03-30_09:20:17 黑名單要return埋禁止期限ProhibitEndDate
  2020-03-31_09:40:59 開戶只要出集團黑名單同員工黑名單就可以了 & 加多兩個Param In， 可以返回Json(用于spa.SetProcessBlackListTranLog)
  2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100)
  2020-08-07  10:57 Fix ProhibitEndDate爲NULL/@pCompNo = 0時 查數易 戶口/客人黑名單查不出來

  --1.找某個戶口
  exec  [spq].[GetBlackListInfoByMatchKey] '10','AGENT','1000050182'
  --2.找RollsMary某個客人(已經有CustomerRID)
  exec  [spq].[GetBlackListInfoByMatchKey] '10','CUST',NULL, 'RollsMary','1000014968'
  --3.找RollsMary某個客人(還沒有CustomerRID)
  exec  [spq].[GetBlackListInfoByMatchKey] '10','CUST',NULL, 'RollsMary',NULL,'test','MI121449','1990-03-20'
  --4.找SUNERP某個客人(已經有CustomerRID)
  exec  [spq].[GetBlackListInfoByMatchKey] '10','CUST',NULL, 'SUNERP','1000014968'
  --5.找SUNERP某個客人(還沒有CustomerRID)
  exec  [spq].[GetBlackListInfoByMatchKey] '10','CUST',NULL, 'SUNERP',NULL,'test','MI121449','1990-03-20'
  --6.開戶check
  exec  [spq].[GetBlackListInfoByMatchKey] '0','CREATE_ACCOUNT',NULL, NULL,NULL,'test01','123456','1990-03-20'
  
  */
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow DATE = dbo.fnUTC8Now();

	/*
	--For dbml Return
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
		BirthDate DATE, IDTypeName NVARCHAR(30), IDNo VARCHAR(100), BlackListType VARCHAR(10), BlackListCompNo INT
		,PhotoData VARBINARY(MAX),PhotoUUID VARCHAR(30), ProhibitEndDate DATE, Remark NVARCHAR(200)
	);
	SELECT * FROM @sRtnTable;
	*/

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
		BirthDate DATE, IDTypeName NVARCHAR(30), IDNo VARCHAR(100), BlackListType VARCHAR(10), BlackListCompNo INT
		,PhotoData VARBINARY(MAX),PhotoUUID VARCHAR(30),ProhibitEndDate DATE, Remark NVARCHAR(200)
	);

	DECLARE @sName  NVARCHAR(30),--AGENT/CUST  Name
			@sBirthDate  DATE,-- BirthDate
			@sIDType VARCHAR(10),
			@sIDNo VARCHAR(100);

	CREATE TABLE #sIDNoList(
	  IDType VARCHAR(10),
	  IDNo VARCHAR(100) --IDNo List
	);

	IF @pLogType = 'AGENT'
	BEGIN
		SELECT  @sName = ma.wCName, @sBirthDate =  ma.wBirthDate, @sIDType = ma.wIDType, @sIDNo = ma.wIDNo		
			FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn;
		IF ISNULL(@sIDNo, '') <>  ''
		BEGIN
			INSERT INTO #sIDNoList(IDType, IDNo)
				VALUES(@sIDType, @sIDNo);
		END
		
	END
	ELSE IF @pLogType = 'CUST'
	BEGIN
		IF ISNULL(@pCustomerRID,0) = 0 
		BEGIN
			SELECT @sName = @pCustName, @sIDNo = @pCustIDNo, @sBirthDate = @pCustBirthDate;	
			IF ISNULL(@sIDNo, '') <>  ''
			BEGIN
				INSERT INTO #sIDNoList(IDType, IDNo)
					VALUES('', @sIDNo);
			END
		END
		ELSE 
		BEGIN
			IF @pCustFromDB = 'SUNERP'
			BEGIN
				SELECT @sName = CustName, @sBirthDate = BirthDate 
					FROM  dbo.Customer c 
					WHERE c.RecStatus = 'A' AND c.RowID = @pCustomerRID

				;WITH cteIdList AS (
					SELECT cid.IDType, cid.IDNo
						FROM dbo.CustomerID cid
						INNER JOIN dbo.Customer c ON cid.CustomerRID = c.RowID
						WHERE c.RowID = @pCustomerRID AND ISNULL(cid.IDNo, '') <> ''
				)
				INSERT INTO #sIDNoList(IDType, IDNo)
				 SELECT cid.IDType, cid.IDNo
					FROM cteIdList cid;
			END
			ELSE
            BEGIN
				SELECT  @sName = c.wCustCName, @sBirthDate =  c.wBirthDate, @sIDType = c.wIDType, @sIDNo = c.wIDNo
					FROM RollsMary.dbo.mCustomer c WHERE c.RowID = @pCustomerRID;
				IF ISNULL(@sIDNo, '') <>  ''
				BEGIN
					INSERT INTO #sIDNoList(IDType, IDNo)
						VALUES(@sIDType, @sIDNo);
				END
			END

		END
	END
	ELSE IF @pLogType = 'CREATE_ACCOUNT'  --2020-03-09 18:00:00 OP#37134, 新增員工黑名單
	BEGIN
	    IF(ISNULL(@pAgentCodeIn,'') <> '') BEGIN
             SELECT @sName = wCName, @sIDNo = wIDNo, @sBirthDate = wBirthDate FROM RollsMary.dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn
		END ELSE BEGIN
             SELECT @sName = @pCustName, @sIDNo = @pCustIDNo, @sBirthDate = @pCustBirthDate;
		END
	        
		IF ISNULL(@sIDNo, '') <>  ''
		BEGIN
			INSERT INTO #sIDNoList(IDType, IDNo)
				VALUES('', @sIDNo);
		END
	END

	--黑名單類型: DICJ/COMP/GROUP/EMPLOYEE    [DICJ黑名單]/ [賭場黑名單] / [集團黑名單] / [員工黑名單]
	/*
	LogCondition: IDNO,  NAME, BIRTHDATE ,  
		1.姓名+證件號碼+出生日期 : NAME_IDNO_BIRTHDATE   
		2.證件號碼 IDNO 
		3.姓名+證件號碼 NAME_IDNO  
		4.姓名+出生日期: NAME_BIRTHDATE  
		5.姓名 NAME	
	*/

	--sunerp會有多個證件
	;WITH  cteBlackListResult AS(
			SELECT  CompNo = @pCompNo,
					LogType =   @pLogType,
					AgentCodeIn = @pAgentCodeIn,
					CustFromDB = @pCustFromDB,
					CustomerRID = 	@pCustomerRID,
					BlackListRID = bl.RowID,
					IsMatchName =  CASE WHEN  (ISNULL(@sName,'') <> '' AND @sName IN(bl.BlackListName, bl.BlackListTransliterate)) THEN 'Y' ELSE 'N' END,
					IsMatchIDNo = CASE WHEN  (EXISTS(SELECT 1 FROM #sIDNoList) AND bl.IDNo IN(SELECT IDNo FROM #sIDNoList)) THEN 'Y' ELSE 'N' END,
					IsMatchBirthDate = CASE WHEN (@sBirthDate IS NOT NULL AND bl.BirthDate IS NOT NULL AND @sBirthDate = bl.BirthDate) THEN 'Y' ELSE 'N' END,		      
					bl.BlackListName, bl.BlackListTransliterate, bl.Nationality, bl.BirthDate, bl.IDTypeName,  bl.IDNo, bl.BlackListType, bl.BlackListCompNo,
					bl.ProhibitEndDate, bl.Remark
			FROM dbo.BlackList bl 
			WHERE bl.RecStatus = 'A' 
				AND (bl.ProhibitEndDate >= @sNow OR bl.ProhibitEndDate IS NULL) --2020-08-07 禁止期限爲NULL時也要出
				AND ( (ISNULL(@sName,'') <> '' AND @sName IN(bl.BlackListName, bl.BlackListTransliterate))  --5.姓名 NAME	
						OR (EXISTS(SELECT 1 FROM #sIDNoList) AND bl.IDNo IN(SELECT IDNo FROM #sIDNoList))--	2.證件號碼 IDNO 
					)
				AND (bl.BlackListType <> 'COMP' 
						OR (ISNULL(@pCompNo, 0) <> 0 AND bl.BlackListType = 'COMP' AND  bl.BlackListCompNo = @pCompNo) OR (@pCompNo = 0 AND bl.BlackListType = 'COMP') --2020-08-07 @pCompNo爲0時也要出公司黑名單
						)
				AND (@pLogType <> 'CREATE_ACCOUNT'  -- 2020-03-31_09:40:59 開戶只要出集團黑名單同員工黑名單就可以了
				     OR (@pLogType = 'CREATE_ACCOUNT' AND bl.BlackListType IN('GROUP','EMPLOYEE') AND @sName IN(bl.BlackListName, bl.BlackListTransliterate) 
					     AND (bl.IDNo IN(SELECT IDNo FROM #sIDNoList) OR  @sBirthDate = bl.BirthDate)
						)
					 ) 
		)
		INSERT INTO #sRtnTable(CompNo, LogType, AgentCodeIn, CustFromDB, CustomerRID, BlackListRID, LogCondition, IsMatchName, IsMatchIDNo, IsMatchBirthDate, 
				BlackListName, BlackListTransliterate, Nationality, BirthDate, IDTypeName, IDNo, BlackListType, BlackListCompNo, PhotoData, PhotoUUID, ProhibitEndDate, Remark)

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
				cbl.BlackListName, cbl.BlackListTransliterate, cbl.Nationality, cbl.BirthDate, cbl.IDTypeName, cbl.IDNo, cbl.BlackListType, cbl.BlackListCompNo, NULL AS PhotoData, NULL AS PhotoUUID,
				ProhibitEndDate, cbl.Remark
			FROM cteBlackListResult cbl;
	
	IF ISNULL(@pRtnResult,'') = 'Y'
	BEGIN
		  IF @pLogType = 'CREATE_ACCOUNT' BEGIN
			SELECT rt.CompNo ,rt.LogType,rt.AgentCodeIn ,rt.CustFromDB ,rt.CustomerRID ,rt.BlackListRID ,rt.LogCondition ,rt.IsMatchName, rt.IsMatchIDNo, rt.IsMatchBirthDate,
			rt.BlackListName , rt.BlackListTransliterate, rt.Nationality, rt.BirthDate, rt.IDTypeName, rt.IDNo, rt.BlackListType, rt.BlackListCompNo ,
			PhotoData = dt.FileData, dt.UUID AS PhotoUUID, rt.ProhibitEndDate, rt.Remark
			FROM #sRtnTable rt
			LEFT JOIN SUNERP_Doc.[dbo].[Document] dt ON dt.RefTable = 'BlackList' AND dt.RefRID = rt.BlackListRID AND dt.RecStatus = 'A' AND dt.SizeType = 'M' 
		  END
		  ELSE BEGIN
			  SELECT rt.CompNo, rt.LogType, rt.AgentCodeIn, rt.CustFromDB, rt.CustomerRID, rt.BlackListRID, rt.LogCondition, rt.IsMatchName, rt.IsMatchIDNo, rt.IsMatchBirthDate, 
			  rt.BlackListName, rt.BlackListTransliterate, rt.Nationality, rt.BirthDate, rt.IDTypeName, rt.IDNo, rt.BlackListType, rt.BlackListCompNo
				, rt.PhotoData, rt.PhotoUUID, rt.ProhibitEndDate, rt.Remark
				FROM #sRtnTable rt
		  END
	  END
	  ELSE
      BEGIN --返回Json
	    IF @pLogType = 'CREATE_ACCOUNT' BEGIN
			SELECT @pResultJson = (SELECT rt.CompNo ,rt.LogType,rt.AgentCodeIn ,rt.CustFromDB ,rt.CustomerRID ,rt.BlackListRID ,rt.LogCondition ,rt.IsMatchName, rt.IsMatchIDNo, rt.IsMatchBirthDate,
				rt.BlackListName , rt.BlackListTransliterate, rt.Nationality, rt.BirthDate, rt.IDTypeName, rt.IDNo, rt.BlackListType, rt.BlackListCompNo ,
				PhotoData = dt.FileData, dt.UUID AS PhotoUUID, rt.ProhibitEndDate, rt.Remark
				FROM #sRtnTable rt
				LEFT JOIN SUNERP_Doc.[dbo].[Document] dt ON dt.RefTable = 'BlackList' AND dt.RefRID = rt.BlackListRID AND dt.RecStatus = 'A' AND dt.SizeType = 'M' 
				FOR JSON PATH);
		  END
		  ELSE BEGIN
			  	SELECT @pResultJson = (SELECT rt.CompNo, rt.LogType, rt.AgentCodeIn, rt.CustFromDB, rt.CustomerRID, rt.BlackListRID, rt.LogCondition, rt.IsMatchName, rt.IsMatchIDNo, rt.IsMatchBirthDate, 
					  rt.BlackListName, rt.BlackListTransliterate, rt.Nationality, rt.BirthDate, rt.IDTypeName, rt.IDNo, rt.BlackListType, rt.BlackListCompNo, rt.Remark
						FROM #sRtnTable rt
						FOR JSON PATH);
		  END

	  END

	 IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
        DROP TABLE #sRtnTable;
END
GO
