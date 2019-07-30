SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_GetValue_OperateTranDtl]
	/*
	版面:	營運管理,營運管理Dtl
	Remark: 初始化數據及SaveData時用於讀於RollsMary_Operate 的Table: mAgent, mUsr,mCustomer,mCurrency,mCompany, @GetOperateTranDtl,@ActionOperate function
	
	*/

	@pXML  XML
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @sDocHandle	INT

	DECLARE @sKeyList TABLE (
	    wTableName  VARCHAR(30),
	    wKey		VARCHAR(50)
	)

	DECLARE @sRtnList TABLE (
	    wTableName   VARCHAR(30),
	    wKey		 VARCHAR(50),
		wValueFirst  NVARCHAR(100),
		wValueSecond NVARCHAR(100),
		wValueThird  NVARCHAR(100)
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	INSERT INTO @sKeyList(wTableName,wKey)
	SELECT
	    wTableName, wKey
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    wTableName VARCHAR(30),
		wKey  VARCHAR(50)
	)

	--mAgent
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mAgent') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, a.wAgentCodeIn AS wKey, a.wCName AS wValueFirst, a.wAgentCode_Display AS wValueSecond,a.wAgentCode AS wValueThird
		FROM 
			mAgent a
		INNER JOIN @sKeyList t ON t.wKey = a.wAgentCodeIn
		WHERE t.wTableName = 'mAgent'
	END
    
    --mUsr
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mUsr') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, u.RowId AS wKey, u.wCName AS wValueFirst, u.wName AS wValueSecond,NULL AS wValueThird
		FROM 
			mUsr u
		INNER JOIN @sKeyList t ON t.wKey = u.RowId
		WHERE t.wTableName = 'mUsr'
	END
    
	--mCustomer 轉table到RollsMary_Operate
	/*
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCustomer') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, c.RowID AS wKey, c.wCustCName AS wValueFirst, NULL AS wValueSecond,NULL AS wValueThird
		FROM 
			mCustomer c
		INNER JOIN @sKeyList t ON t.wKey = c.RowID
		WHERE t.wTableName = 'mCustomer' AND c.wStatus = 'A'
	END
	*/
    
	--mLookUp 已經放到RollsMary_Operate裡面
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mLookUp') > 0
	BEGIN
	    INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
	    SELECT DISTINCT t.wTableName AS  wTableName, l.wCode AS wKey, l.wTitle AS wValueFirst, NULL AS wValueSecond,NULL AS wValueThird
	    FROM 
	        mLookUp l INNER JOIN 
		    @sKeyList t ON t.wKey = l.wCode
	WHERE t.wTableName = 'mLookUp' AND
	      l.wType = 'OPERATESITE'
    END

	--mCurrency
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCurrency') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, c.wCurrCode AS wKey, c.wCName AS wValueFirst, NULL AS wValueSecond,NULL AS wValueThird
		FROM 
			mCurrency c
		INNER JOIN @sKeyList t ON t.wKey = c.wCurrCode
		WHERE t.wTableName = 'mCurrency'
	END

	--mCompany
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mCompany') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, c.wCurrCode AS wKey, c.wHavePlaceStaff AS wValueFirst, NULL AS wValueSecond,NULL AS wValueThird
		FROM 
			mCompany c
		INNER JOIN @sKeyList t ON t.wKey = c.wCompNo
		WHERE t.wTableName = 'mCompany'AND c.wStatus = 'A' AND c.wHaveStaff = 1
	END

	--eSpecialIOUTran
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'eSpecialIOUTran') > 0
	BEGIN
		INSERT INTO @sRtnList(wTableName,wKey,wValueFirst,wValueSecond,wValueThird)
		SELECT DISTINCT t.wTableName AS  wTableName, s.wOperateRefNo AS wKey, s.RowID AS wValueFirst, NULL AS wValueSecond,NULL AS wValueThird
			FROM eSpecialIOUTran s
			INNER JOIN @sKeyList t ON t.wKey = s.wOperateRefNo
			LEFT OUTER JOIN dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = s.wCompNo 			
		WHERE t.wTableName = 'eSpecialIOUTran' AND LEN(ISNULL(s.wguid,''))>0 AND  ( charindex('R' , s.wTranType) = 0  AND s.wPenaltyRtnAmount <= 0) AND (m.wLocationGrp NOT IN ('aust01','aust02') AND CHARINDEX('R',m.wLocationGrp) = 0)						
	END
		
	IF (SELECT COUNT(*) FROM @sKeyList WHERE wTableName = 'mFollow') > 0 BEGIN

		DECLARE @cuTableName  VARCHAR(30),  @cuKey		VARCHAR(50)	  		
		DECLARE cuFollower CURSOR local static read_only		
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
							  wValueFirst 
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
