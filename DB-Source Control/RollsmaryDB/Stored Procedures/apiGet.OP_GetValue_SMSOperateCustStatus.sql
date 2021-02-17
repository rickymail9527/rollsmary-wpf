SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_GetValue_SMSOperateCustStatus]
/*
	版面:	營運管理Dtl
	Remark:  @SetTransferSMS_Operate function

*/
	@pXML XML
AS
BEGIN
    SET NOCOUNT ON;
	/*
		left join mAgent mg on mg.wAgentCodeIn = oc.wAgentCodeIn
		Left Join mUsr p on p.RowId = oc.wUpdBy
	*/
	DECLARE @sDocHandle	INT

	DECLARE @sKeyList TABLE (
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100)
	);

	DECLARE @sRtnList TABLE(
		wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100),
		wValue  NVARCHAR(100),
		wValue2  NVARCHAR(100)
	);


	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	INSERT INTO @sKeyList(wTableName, wKey)
	SELECT
	    wTableName, wKey
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wTableName NVARCHAR(30),
		wKey	NVARCHAR(100)
	);
	--mCurrency  on  eOperateTranDtl.wCapitalCurrCode = m.wCurrCode
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCurrency') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue)
			SELECT 
				k.wTableName,c.wCurrCode, c.wCName
				FROM  [dbo].[mCurrency] AS c INNER JOIN
					  @sKeyList AS k ON  c.wCurrCode = k.wKey
				WHERE k.wTableName = 'mCurrency';
	END

	--mCurrency_m2  on eOperateTranDtl.wCustCurrCode = m2.wCurrCode
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCurrency_m2') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue)
			SELECT 
				k.wTableName,c.wCurrCode, c.wCName
				FROM  [dbo].[mCurrency] AS c INNER JOIN
					  @sKeyList AS k ON  c.wCurrCode  = k.wKey
				WHERE k.wTableName = 'mCurrency_m2';
	END

	--mCurrency_m3  on eOperateTranDtl.wSettleCurrCode = m3.wCurrCode
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCurrency_m3') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue)
			SELECT 
				k.wTableName,c.wCurrCode, c.wCName
				FROM  [dbo].[mCurrency] AS c INNER JOIN
					  @sKeyList AS k ON  c.wCurrCode  = k.wKey
				WHERE k.wTableName = 'mCurrency_m3';
	END

	--mCustomer cust  on eOperateTran.wCustomerRID = cust.RowID
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCustomer') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue)
			SELECT 
				k.wTableName,c.RowID, c.wCustCName
				FROM  [dbo].[mCustomer] AS c INNER JOIN
					  @sKeyList AS k ON  c.RowID = k.wKey
				WHERE k.wTableName = 'mCustomer';
	END

	--mUsr u  on eOperateTranDtl.wUpdBy = u.RowID
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mUsr') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue, wValue2)
			SELECT 
				k.wTableName,u.RowID, u.wCName, u.wUsrId
				FROM  [dbo].[mUsr] AS u INNER JOIN
					  @sKeyList AS k ON  u.RowID = k.wKey
				WHERE k.wTableName = 'mUsr';
	END

	--mUsr u  on eOperateTranDtl.wUpdBy = u.RowID
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mUsr_m2') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue, wValue2)
			SELECT 
				k.wTableName,u.RowID, u.wCName, u.wUsrId
				FROM  [dbo].[mUsr] AS u INNER JOIN
					  @sKeyList AS k ON  u.RowID = k.wKey
				WHERE k.wTableName = 'mUsr_m2';
	END


	--mLookup mlup on mlup.wType = 'OPERATESITE' and mlup.wCode = eOperateTranDtl.wGameSite 用回RollsMary_Operate的mLookUp

	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mLookup') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue)
			SELECT 
				k.wTableName,m.wCode, m.wTitle
				FROM  [dbo].[mLookup] AS m INNER JOIN
					  @sKeyList AS k ON m.wType = 'OPERATESITE' AND m.wCode = k.wKey
				WHERE k.wTableName = 'mLookup'  ;
	END

	--mLookup mlup  on mlup.wType = 'PLAYTYPE' and mlup.wCode = eOperateTranDtl.wPlayType 用回RollsMary_Operate的mLookUp
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mLookup') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue)
			SELECT 
				k.wTableName,m.wCode, m.wTitle
				FROM  [dbo].[mLookup] AS m INNER JOIN
					  @sKeyList AS k ON m.wType = 'PLAYTYPE' AND m.wCode = k.wKey
				WHERE k.wTableName = 'mLookup';
	END

	--mAgent mg eOperateTranDtl.wAgentCodeIn = mg.wAgentCodeIn
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mAgent') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue, wValue2)
			SELECT 
				k.wTableName, a.wAgentCodeIn, a.wAgentCode_Display, a.wCName
				FROM  [dbo].[mAgent] AS a INNER JOIN
					  @sKeyList AS k ON  a.wAgentCodeIn = k.wKey
				WHERE k.wTableName = 'mAgent';

	END

	--mAgent mg2  on mg2.wAgentCodeIn = eOperateTranDtl.wIntroducer
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mAgent_m2') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName, wKey, wValue, wValue2)
			SELECT 
				k.wTableName, a.wAgentCodeIn, a.wAgentCode_Display, a.wCName
				FROM  [dbo].[mAgent] AS a INNER JOIN
					  @sKeyList AS k ON  a.wAgentCodeIn = k.wKey
				WHERE k.wTableName = 'mAgent_m2';

	END

	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mFollow') > 0 BEGIN

		DECLARE @cuTableName  VARCHAR(30),  @cuKey		VARCHAR(50)	  		
		DECLARE cuFollower CURSOR LOCAL STATIC READ_ONLY		
			FOR 	
					SELECT wTableName,wKey FROM @sKeyList WHERE wTableName = 'mFollow'

			OPEN cuFollower
			FETCH NEXT FROM cuFollower INTO @cuTableName, @cuKey
			WHILE (@@FETCH_STATUS = 0)
			BEGIN			
				;WITH cteRids AS( 
					SELECT DISTINCT @cuKey AS wKey, u.RowId AS RowId, u.wCName AS wValueFirst
					FROM 
						mUsr u
					INNER JOIN (SELECT item AS wKey FROM  dbo.fnSplit(@cuKey,',') ) t ON t.wKey = u.RowId
				)
				INSERT INTO @sRtnList
							( wTableName ,
							  wKey ,
							  wValue 
							)
				SELECT DISTINCT 'mFollow', wKey ,(SELECT t.wValueFirst+',' FROM (SELECT wValueFirst FROM cteRids ) AS t FOR XML PATH(''))
				FROM cteRids;

			FETCH NEXT FROM cuFollower INTO @cuTableName, @cuKey
		END
		CLOSE cuFollower
		DEALLOCATE cuFollower
	
	END


	--return
	SELECT *  FROM @sRtnList;
END

GO
