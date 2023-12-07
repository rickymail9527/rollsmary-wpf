SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[ProcessTranLog]
(
	@pTableName		varchar(100),
	@pRowId			bigint,  --Inserted/Updated data
	@pActionType	varchar(10), --I/U/D
	@pDataXmlNew	xml,
	@pDataXmlOrg	xml,
	@pErrCode1		int = 0 OUTPUT,  --避免Log出錯時外面運行不了，所有TranLog的Error 不返回
	@pErrMsg1		nvarchar(200) OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @pErrCode	int = 0,  --避免Log出錯時外面運行不了，所有TranLog的Error 不返回
		    @pErrMsg    nvarchar(200);

	--TranLog Field data
	DECLARE @sCompNo int,
		@sCageCodeIn varchar(14),
		@sAgentCodeIn varchar(14),
		@sRecRid		bigint,
		@sDataCode		varchar(50),
		@sLogDesc		nvarchar(max),
		@sTempLogDesc	nvarchar(max) = '',
		@sOperation		smallint,-- 1=Del,2=Ins, 3=Upd
		@sStatus		varchar(10),
		@sRemark		nvarchar(30),
		@sUpdBy			bigint,
		@sUpdDt			datetime,
		@sAuthBy        bigint,
		@sXmlRecordCount INT,   --xml記錄數
		@sRecordCountStr varchar(10),
		@sIndex		     INT,
		@sNewIdIndex	  INT,  --new xml記錄位置
		@sOrgIdIndex	  INT,  -- org xml記錄位置
		@sRowId			  bigint,--xml取得的id
		@sTmpNewId		  bigint,
		@sTmpOrgId		  bigint,
		@sKey             varchar(50), --沒有RowID的用這個Key
		@sTempNewKey      varchar(50), --沒有RowID的用這個Key
		@sTempOrgKey      varchar(50), --沒有RowID的用這個Key
		@sXMLStr		NVARCHAR(MAX); --For Update Reocrd

	 DECLARE @sType varchar(1),
			@sTranType varchar(2);
	 DECLARE @sNewIndexTable TABLE
	 (
	   wIndex INT,
	   RowID  BIGINT,
	   wKey   VARCHAR(50)  --沒有RowID的Table，寫入此Field
	 );

	 DECLARE @sOrgIndexTable TABLE
	 (
	   wIndex INT,
	   RowID  BIGINT,
	   wKey   VARCHAR(50)  --沒有RowID的Table，寫入此Field
	 );

	 
	 CREATE TABLE #sDataSet_SetTranLogDetail (
			  wRowNum BIGINT,
	 		  RowID BIGINT,
			  wType	NVARCHAR(50),
			  wObjectName	NVARCHAR(50),
			  wAction		VARCHAR(10),
			  wOldValue		NVARCHAR(max),
			  wNewValue		NVARCHAR(max),
			  wStatus		CHAR(1),
			  wTranLogRowID	BIGINT,
			  wCurDateTime	DATETIME2(7),
			  wUpdDT		DATETIME2(7)
	 )
      


	SELECT  @sRecordCountStr =  CAST(@pDataXmlNew.query(('count(/*/*[local-name()=''Record''])')) AS varchar(10));
	SET @sXmlRecordCount = CAST(@sRecordCountStr AS INT);
	--Get Index
	SET @sIndex = 0;
	WHILE(@sIndex < @sXmlRecordCount AND @sXmlRecordCount >= 1)
	BEGIN
		SET @sIndex = @sIndex + 1;
		IF @pTableName IN ('mAgentExt', 'eRollTran')
		BEGIN
		    SELECT @sTempNewKey = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn''])[1]' , 'varchar(14)');
			INSERT INTO @sNewIndexTable(wIndex,RowID,wKey)
				VALUES(@sIndex,NULL,@sTempNewKey);

			IF @pActionType = 'U'
			BEGIN
				SELECT @sTempOrgKey = @pDataXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn''])[1]' , 'varchar(14)');
				INSERT INTO @sOrgIndexTable(wIndex,RowID,wKey)
					VALUES(@sIndex,NULL,@sTempOrgKey);
			END
		END
		ELSE BEGIN
			SELECT @sTmpNewId = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''RowID''])[1]' , 'bigint');
			INSERT INTO @sNewIndexTable(wIndex,RowID,wKey)
				VALUES(@sIndex,@sTmpNewId,NULL);

			IF @pActionType = 'U'
			BEGIN
				SELECT @sTmpOrgId = @pDataXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''RowID''])[1]' , 'bigint');
				INSERT INTO @sOrgIndexTable(wIndex,RowID,wKey)
					VALUES(@sIndex,@sTmpOrgId,NULL);
			END
		END
	END

	--Record
	SET @sIndex = 0;
	WHILE(@sIndex < @sXmlRecordCount OR @sIndex = 0)
	BEGIN
		SET @sIndex = @sIndex + 1;

		IF @sXmlRecordCount <= 1  --Xml只有一條記錄
		BEGIN
			IF ISNULL(@pRowId,-1) < = 0	  AND @sXmlRecordCount = 1
			BEGIN
			    IF(@pTableName IN ('mAgentExt', 'eRollTran')) BEGIN
					SELECT @sKey = wKey FROM @sNewIndexTable WHERE wIndex = @sIndex;
				END
				ELSE BEGIN
					SELECT @sRowId = RowID FROM @sNewIndexTable WHERE wIndex = @sIndex;
				END
			END
			ELSE
			BEGIN
				SET @sRowId = @pRowId;
				--這裡應該是刪除的情況，如果是沒有RowId的Table,這裡先不用處理
			END
			SET @sNewIdIndex = @sIndex;
			SET @sOrgIdIndex = @sIndex;
		END --多條記錄
		ELSE 
		BEGIN
			SET @sNewIdIndex = @sIndex;
			IF(@pTableName IN ('mAgentExt', 'eRollTran')) BEGIN
				SELECT @sKey = wKey FROM  @sNewIndexTable WHERE wIndex = @sNewIdIndex;
				IF @pActionType = 'U'
				BEGIN
					SELECT @sOrgIdIndex  = wIndex  FROM @sOrgIndexTable WHERE wKey = @sKey;
				END
			END
			ELSE BEGIN
			    SELECT @sRowId = RowID FROM  @sNewIndexTable WHERE wIndex = @sNewIdIndex;
				IF @pActionType = 'U'
				BEGIN
					SELECT @sOrgIdIndex  = wIndex  FROM @sOrgIndexTable WHERE RowID = @sRowId;
				END
			END
		END



		SET @sOperation = CASE WHEN @pActionType = 'D' THEN 1 WHEN @pActionType = 'I' THEN 2 WHEN @pActionType = 'U' THEN 3 ELSE -1 END;

		SET @sTempLogDesc = [dbo].[fnGetLogDesc](@pDataXmlNew, @pDataXmlOrg, @sNewIdIndex, @sOrgIdIndex, @pTableName,@pActionType);
		IF @pTableName = 'eExpTran'
		BEGIN
		    IF @pActionType = 'D' BEGIN
			   DECLARE @sExpTargetCode VARCHAR(30),
			           @sExpCode VARCHAR(30),
					   @sExpSubCode1 NVARCHAR(400),
					   @sCustName NVARCHAR(200),
					   @sVoucherNo NVARCHAR(400),
					   @sRoomExpAmt NUMERIC(18,4),
					   @sAmount NUMERIC(18,4)


			   SELECT @sUpdBy = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wUpdBy''])[1]' , 'BIGINT');
			   SELECT @sUpdDt = GETDATE();
			   SELECT @sDataCode = 'eExpTran';
			   SELECT @sCompNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCompNo''])[1]' , 'INT');
			   SELECT @sCageCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCageCodeIn''])[1]' , 'varchar(14)');
			   SELECT @sAgentCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn''])[1]' , 'varchar(14)');
			   SELECT @sRecRid = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''RowID''])[1]' , 'BIGINT');

			   SELECT @sExpTargetCode = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wExpTargetCode''])[1]' , 'VARCHAR(30)');
			   SELECT @sExpCode = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wExpCode''])[1]' , 'VARCHAR(30)');
			   SELECT @sExpSubCode1 = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wExpSubCode1''])[1]' , 'NVARCHAR(400)');

			   SELECT @sCustName = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCustName''])[1]' , 'NVARCHAR(200)');
			   SELECT @sVoucherNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wVoucherNo''])[1]' , 'NVARCHAR(400)');
			   SELECT @sRoomExpAmt = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wRoomExpAmt''])[1]' , 'NUMERIC(18,4)');
			   SELECT @sAmount = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAmount''])[1]' , 'NUMERIC(18,4)');
			   SELECT @sAuthBy = NULL;--eExpTran沒有wAuthBy

			   SELECT @sLogDesc = CONCAT('<_wAgentCode_>' , ':' , ISNULL(a.wAgentCode,'') , '(' , ISNULL(a.wCName,'') , ')' , ', ' ,
								'<_wCustName_>' , ':' , ISNULL(@sCustName,'') , ', ' , char(13) + char(10) ,
								'<_wRefNo_>' , ':' , @sVoucherNo  , ', ' ,
								'<_wExpDesc_>' , ':' , ISNULL(em1.wCName, N'')  , (CASE WHEN ISNULL(em1.wCName, '') <> '' AND ISNULL(em2.wCName, '') <> '' THEN ' - ' ELSE '' END) , (CASE WHEN em2.wCName IS NOT NULL 
									THEN em2.wCName ELSE '' END) , (CASE WHEN ISNULL(em2.wCName, '') <> '' AND ISNULL(em3.wCName, '') <> '' THEN ' - ' ELSE '' END) 
									, (CASE WHEN em3.wCName IS NOT NULL THEN em3.wCName ELSE '' END) , ', ' ,
								'<_wRoomExpAmt_>' , ':' , FORMAT(@sRoomExpAmt,'F2') , ', ' ,
								'<_wSumAmount_>' , ':' , FORMAT(@sAmount, 'F2') , ', ' ,char(13) + char(10))

				FROM [dbo].[mAgent] AS a  LEFT OUTER JOIN
						dbo.mExpense AS em1 WITH (NOLOCK) ON em1.wCompNo = @sCompNo AND em1.wExpCode = @sExpTargetCode AND em1.wType = 'TARGET' LEFT OUTER JOIN
						dbo.mExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = @sCompNo AND em2.wExpCode = @sExpCode AND em2.wType = 'EXPITEM' LEFT OUTER JOIN
						dbo.mExpense AS em3 WITH (NOLOCK) ON em3.wCompNo = @sCompNo AND em3.wExpCode = @sExpSubCode1 AND em3.wType = 'EXPITEM' 
				WHERE a.wAgentCodeIn = @sAgentCodeIn AND a.wType = 'AGENT';
			END
			ELSE IF @pActionType IN('I','U') 
			BEGIN
				SELECT @sUpdBy = wUpdBy,
						@sUpdDt = wUpdDt,
						@sDataCode = 'eExpTran',
						@sCompNo = wCompNo,
						@sCageCodeIn = wCageCodeIn,
						@sAgentCodeIn = wAgentCodeIn,
						@sRecRid = RowID,
						@sAuthBy = NULL
					FROM [dbo].[eExpTran] WHERE RowID = @sRowId;

				SELECT @sLogDesc = CONCAT('<_wAgentCode_>' , ':' , ISNULL(a.wAgentCode,'') , '(' , ISNULL(a.wCName,'') , ')' , ', ' ,
								'<_wCustName_>' , ':' , ISNULL(e.wCustName,'') , ', ' , char(13) + char(10) ,
								'<_wRefNo_>' , ':' , e.wVoucherNo  , ', ' ,
								'<_wExpDesc_>' , ':' , ISNULL(em1.wCName, N'')  , (CASE WHEN ISNULL(em1.wCName, '') <> '' AND ISNULL(em2.wCName, '') <> '' THEN ' - ' ELSE '' END) , (CASE WHEN em2.wCName IS NOT NULL 
									THEN em2.wCName ELSE '' END) , (CASE WHEN ISNULL(em2.wCName, '') <> '' AND ISNULL(em3.wCName, '') <> '' THEN ' - ' ELSE '' END) 
									, (CASE WHEN em3.wCName IS NOT NULL THEN em3.wCName ELSE '' END) , ', ' ,
								'<_wRoomExpAmt_>' , ':' , FORMAT(e.wRoomExpAmt,'F2') , ', ' ,
								'<_wSumAmount_>' , ':' , FORMAT(e.wAmount, 'F2') , ', ' ,char(13) + char(10))

				FROM [dbo].[eExpTran] AS e  LEFT OUTER JOIN
						[dbo].[mAgent] AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT' LEFT OUTER JOIN
							dbo.mExpense AS em1 WITH (NOLOCK) ON em1.wCompNo = e.wCompNo AND em1.wExpCode = e.wExpTargetCode AND em1.wType = 'TARGET' LEFT OUTER JOIN
							dbo.mExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = e.wCompNo AND em2.wExpCode = e.wExpCode AND em2.wType = 'EXPITEM' LEFT OUTER JOIN
							dbo.mExpense AS em3 WITH (NOLOCK) ON em3.wCompNo = e.wCompNo AND em3.wExpCode = e.wExpSubCode1 AND em3.wType = 'EXPITEM' 
				WHERE e.RowID = @sRowId;
			END

		END
		ELSE IF @pTableName = 'mAgent'
		BEGIN			
			SELECT @sUpdBy = wUpdBy,
					@sUpdDt = wUpdDt,
					@sDataCode = 'mAgent'+ CASE WHEN wType = 'AUTH' THEN '_A' ELSE '' END,
					@sCompNo = wCompNo,
					@sCageCodeIn = wCageCodeIn,
					@sAgentCodeIn = wAgentCodeIn,
					@sRecRid = RowID,
					@sAuthBy = wAuthBy
				FROM [dbo].[mAgent] WHERE RowID = @sRowId;
			--新增或更新時必要的LogDesc(注,mAgent暫時沒有看到有Delete的操作)
			IF @pActionType IN('I','U')
			BEGIN
				SELECT @sLogDesc = CONCAT('<_wAgentCode_>' , ':' , a.wAgentCode , ', ' ,
								'<_wCustName_>' , ':' , a.wCName , ', ' ,  char(13) + char(10))
					FROM [dbo].[mAgent] AS a WHERE RowID = @sRowId
			END

		END
		ELSE IF @pTableName = 'mAgentExt'
		BEGIN

			DECLARE @sSunAppTransferLimit_Org NUMERIC(18,4),
					@sSunAppTransferLimit_New NUMERIC(18,4);

			SELECT @sSunAppTransferLimit_Org = @pDataXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wSunAppTransferLimit''])[1]' , 'NUMERIC(18,4)');
			SELECT @sSunAppTransferLimit_New = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wSunAppTransferLimit''])[1]' , 'NUMERIC(18,4)');

			SELECT @sUpdDt = GETDATE();
		    SELECT @sUpdBy = ae.wUpdBy,
				   @sDataCode = 'mAgentExt',
				   @sAgentCodeIn = ae.wAgentCodeIn,
				   @sRecRid = (CASE WHEN (isnumeric(ae.wAgentCodeIn) = 1) THEN CAST( ae.wAgentCodeIn AS bigint ) ELSE 0 END),
				   @sAuthBy = a.wAuthBy,
				   @sCompNo = a.wCompNo,
				   @sCageCodeIn = a.wCageCodeIn
				FROM [dbo].[mAgentExt] ae
				INNER JOIN dbo.mAgent a ON a.wAgentCodeIn = ae.wAgentCodeIn
				WHERE ae.wAgentCodeIn = @sKey;
			--新增或更新時必要的LogDesc(注,mAgentExt暫時沒有看到有Delete的操作)
			IF @pActionType IN('I','U')
			BEGIN
				SELECT @sLogDesc = CONCAT('<_wAgentCode_>' , ':' , ISNULL(ma.wAgentCode,'') , '(' , ISNULL(ma.wCName,'') , ')' , ', ' ,
								'<_wExpCreditAmt_>' , ':',  FORMAT(a.wExpCreditAmt, 'F2') , ', ', 
								IIF(@sSunAppTransferLimit_Org <>　@sSunAppTransferLimit_New, CONCAT('<_wSunAppTransferLimit_>:',  FORMAT(@sSunAppTransferLimit_Org/10000, 'F2'), N'萬 => ', FORMAT(@sSunAppTransferLimit_New/10000, 'F2'), N'萬, '), ''),
								CHAR(13) + char(10))

				FROM [dbo].[mAgentExt] AS a  LEFT OUTER JOIN
						[dbo].[mAgent] AS ma WITH (NOLOCK) ON ma.wAgentCodeIn = a.wAgentCodeIn AND ma.wType = 'AGENT'
				WHERE a.wAgentCodeIn = @sKey;
			END
		END
		ELSE IF @pTableName IN('vwChipTran', 'eChipTran') -- Old Code: vwChipTran & eChipTran 要對比舊Code有哪些不同，以及現在RollsMary的區別
		BEGIN
		    IF(@pActionType = 'D')
			BEGIN
			   SELECT @sUpdBy = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wUpdBy''])[1]' , 'BIGINT');
			   SELECT @sUpdDt = GETDATE();
			   SELECT @sCompNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCompNo''])[1]' , 'INT');
			   SELECT @sCageCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCageCodeIn''])[1]' , 'VARCHAR(14)');
			   SELECT @sAgentCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn''])[1]' , 'VARCHAR(14)');
			   SELECT @sRecRid = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''RowID''])[1]' , 'BIGINT');
			   SELECT @sAuthBy = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAuthBy''])[1]' , 'BIGINT');
			END	
			ELSE
			BEGIN
			   SELECT @sUpdBy = wUpdBy,
						@sUpdDt = wUpdDt,
						@sCompNo = wCompNo,
						@sCageCodeIn = wCageCodeIn,
						@sAgentCodeIn =wAgentCodeIn,
						@sRecRid = RowID,
						@sType = wType,
						@sTranType = wTranType,
						@sAuthBy = wAuthBy
					FROM [dbo].[eChipTran] WHERE RowID = @sRowId;
			END

			SET @sDataCode = CASE WHEN (@sType = 'I') THEN 'eChipTran_I'  WHEN (@sType = 'B') THEN 'eChipTran' ELSE '' END;

			IF @pActionType =  'I'
			BEGIN
				
			SELECT @sLogDesc  =
						CONCAT('<_wAgentCode_>' , ': ' , ISNULL(a.wAgentCode,'') , ', ' ,
					'<_wCustName_>' , ': ' , ISNULL(a.wCName,'') , ', ' , char(13) , char(10) ,
					CASE WHEN c.wTranType = 'CR' THEN  '<_txtWithdrawer_>' WHEN c.wTranType = 'CS' THEN '<_wDepositor_>' ELSE '' END , ':' , ISNULL(c.wDepositor,'') , ', ' ,
					'<_wCashChip_>'	, ': ' , FORMAT(c.wCashChip / 10000, 'F2') , ', ' ,  char(13) , char(10) ,
					CASE WHEN c.wTranType = 'CR' THEN  '<_wWithdrawDate_>' WHEN c.wTranType = 'CS' THEN '<_wRSDate_>' ELSE '' END , ':' , FORMAT(dbo.fnUTC8Now(),'yyyy-MM-dd') , ' ' ,	char(13) + char(10))				
				FROM  [dbo].[eChipTran] AS c LEFT OUTER JOIN
						(SELECT TOP 1 * FROM  [dbo].[mAgent] WHERE wAgentCodeIn = @sAgentCodeIn) AS a ON c.wAgentCodeIn = a.wAgentCodeIn
				WHERE c.RowID = @sRowId;
			END
			ELSE IF(@pActionType = 'U')
			BEGIN
			SELECT @sLogDesc = 
					CONCAT('<_wAgentCode_>' , ': ' , ISNULL(a.wAgentCode,'') , ', ' , 
					'<_wCustName_>' , ': ' , ISNULL(a.wCName,'') , ', ' , char(13) + char(10))
				FROM  [dbo].[eChipTran] AS c LEFT OUTER JOIN
						(SELECT TOP 1 * FROM  [dbo].[mAgent] WHERE wAgentCodeIn = @sAgentCodeIn) AS a ON c.wAgentCodeIn = a.wAgentCodeIn
				WHERE c.RowID = @sRowId;
			END
			ELSE IF(@pActionType = 'D')
			BEGIN
			SELECT TOP 1 @sLogDesc = 
					CONCAT('<_wAgentCode_>' , ': ' , ISNULL(a.wAgentCode,'') , ', ' , 
					'<_wCustName_>' , ': ' , ISNULL(a.wCName,'') , ', ' , char(13) + char(10))
			FROM [dbo].[mAgent] AS a WHERE wAgentCodeIn = @sAgentCodeIn
			END

			 
		END
		ELSE IF @pTableName IN('vwCapitalTran','eCapitalTran') --Old Code: vwCapitalTran & eCapitalTran 要對比舊Code有哪些不同，以及現在RollsMary的區別
		BEGIN
			DECLARE @sFilmBalance NUMERIC(18,6) = 0,
					@sSysRemark	NVARCHAR(100);
			IF @pActionType = 'D'
			BEGIN
			   SELECT @sUpdBy = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wUpdBy''])[1]' , 'BIGINT');
			   SELECT @sUpdDt = GETDATE();
			   --SELECT @sDataCode = 'eCapitalTran';--这个在下面賦值
			   SELECT @sCompNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCompNo''])[1]' , 'INT');
			   SELECT @sCageCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCageCodeIn''])[1]' , 'VARCHAR(14)');
			   SELECT @sAgentCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn''])[1]' , 'VARCHAR(14)');
			   SELECT @sSysRemark = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wSysRemark''])[1]' , 'NVARCHAR(100)');
			   SELECT @sRecRid = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''RowID''])[1]' , 'BIGINT');
			   SELECT @sAuthBy = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAuthBy''])[1]' , 'BIGINT');
			END
			ELSE
			BEGIN 
				SELECT @sUpdBy = wUpdBy,
						@sUpdDt = wUpdDt,
						@sDataCode = 'eCapitalTran_'+ CASE WHEN wType IN('M','Y','S','C','F','H','O') THEN wType ELSE 'M' END,
						@sCompNo = wCompNo,
						@sCageCodeIn = wCageCodeIn,
						@sAgentCodeIn = wAgentCodeIn,
						@sRecRid = RowID,
						@sType = wType,
						@sTranType = wTranType,
						@sSysRemark = wSysRemark,
						@sAuthBy = wAuthBy
					FROM [dbo].[eCapitalTran] WHERE RowID = @sRowId;
			END

			IF CHARINDEX(N'[新增股本', @sSysRemark) > 0 AND @sType = 'C' --Fix新增股本時出現 海外股本存款的eTranLog的bug
						SET @sDataCode = 'eCapitalTran_S';

			IF @pActionType = 'I'
			BEGIN
				IF(@sType = 'M')
				BEGIN
					SELECT @sLogDesc  = CONCAT('<_wAgentCode_>' , ': ' , a.wAgentCode , ', ' , 
							'<_wCustName_>' , ': ' , a.wCName , ', ' , char(13) + char(10) ,
							CASE WHEN c.wType = 'M' AND ISNULL(c.wLinkRefNo,'') = '' THEN '<_global_btnNew_>' ELSE '' END , '<_wMonthlyRefNo_>' , ': ' , c.wRefNo , ', ' ,
							CASE WHEN c.wTranType = 'CR' THEN '<_txtWithdrawer_>' ELSE '<_wDepositor_>' END , ': ' , c.wDepositor , ', ' , 
							CASE WHEN c.wTranType = 'CR' THEN '<_global_btnWithdraw_>' ELSE '<_typeChipTran_CS_>' END , ': ' , FORMAT(c.wAmount/10000,'F2') , ' ' , '<_global_txtTenk_>' , ', ' ,
							'<_txtCapitalTranMBal_>' , ': ' , FORMAT(cAmt.wMthInterestAmt/10000,'F2') , ' ' , '<_global_txtTenk_>' , ', ' ,
							char(13) + char(10) ,
							CASE WHEN c.wTranType = 'CR' THEN  '<_wWithdrawDate_>' ELSE  '<_wRSDate_>' END , ': ' , FORMAT(dbo.fnUTC8Now(),'yyyy-MM-dd') , ' ') 
						FROM [dbo].[eCapitalTran] AS c LEFT OUTER JOIN 
									(SELECT wAgentCodeIn,
														wCompNo,
														wCurrCode,
														SUM(wMthInterestAmt) AS wMthInterestAmt														
													FROM dbo.mAgentBal
													GROUP BY wAgentCodeIn,
														wCompNo,
														wCurrCode
													) AS cAmt
										ON cAmt.wAgentCodeIn = c.wAgentCodeIn
											AND c.wCompNo = cAmt.wCompNo
											AND c.wCurrCode = cAmt.wCurrCode
								LEFT OUTER JOIN
								(SELECT TOP 1 * FROM [dbo].[mAgent] WHERE wAgentCodeIn = @sAgentCodeIn) AS a ON c.wAgentCodeIn = a.wAgentCodeIn
						WHERE c.RowID = @sRowId;

				END --end M
				ELSE IF(@sType IN('Y','S','C','F','H','O'))
				BEGIN			

					SELECT @sFilmBalance = 
						CASE WHEN @sType = 'Y' THEN  SUM(b.wYellowAmt)
								WHEN @sType IN ('S','C') THEN  SUM(b.wCapitalAmt) 
								WHEN @sType = 'F' THEN  SUM(b.wFreezeAmt)
								WHEN @sType = 'H' THEN  SUM(b.wHoldChipAmt)
								WHEN @sType = 'O' THEN  SUM(b.wOperateAmt)
								ELSE 0 END					
						FROM dbo.mAgentBal AS b INNER JOIN 
							dbo.mCompany AS mc ON b.wCompNo = mc.wCompNo
						WHERE b.wAgentCodeIn = @sAgentCodeIn AND b.wCompNo = @sCompNo
						GROUP BY b.wAgentCodeIn,mc.wLocationGrp;

					IF(@pActionType = 'I')
					BEGIN
						IF @sTranType = 'CS'
						BEGIN			
							SELECT @sLogDesc  =
									CONCAT('<_wAgentCode_>' , ': ' , a.wAgentCode , ', ' ,
											'<_wCustName_>' , ': ' , a.wCName , ', ' , char(13) + char(10) ,
											'<_wDepositor_>' , ': ' , c.wDepositor , ', ' ,
											'<_typeChipTran_CS_>' , ': ' , Format((c.wAmount / 10000),'F2') , ' ' , '<_global_txtTenk_>' , ', ' ,
											'<_txtSyndicationBal_>' , ': ' , Format(@sFilmBalance / 10000, 'F2') , ' ' , '<_global_txtTenk_>' , ', ' ,
											char(13) + char(10) ,
											'<_wRSDate_>' , ': ' , FORMAT(dbo.fnUTC8Now(),'yyyy-MM-dd')  , '  ')
								FROM [dbo].[eCapitalTran] AS c LEFT OUTER JOIN 
									(SELECT TOP 1 * FROM [dbo].[mAgent] WHERE wAgentCodeIn = @sAgentCodeIn) AS a ON c.wAgentCodeIn = a.wAgentCodeIn
								WHERE c.RowID = @sRowId;
						END
						ELSE IF @sTranType = 'CR'
						BEGIN			
							SELECT @sLogDesc  =
									CONCAT('<_wAgentCode_>' , ': ' , a.wAgentCode , ', ' ,
									'<_wCustName_>' , ': ' , a.wCName , ', ' , char(13) + char(10) ,
									'<_txtWithdrawer_>' , ': ' , c.wDepositor , ', ' ,
									'<_global_btnWithdraw_>' , ': ' , Format((c.wAmount / 10000),'F2') , ' ' , '<_global_txtTenk_>' , ', ' ,
									'<_txtSyndicationBal_>' , ': ' , Format(@sFilmBalance / 10000, 'F2') , ' ' , '<_global_txtTenk_>' , ', ' ,
									char(13) + char(10) ,
									'<_wWithdrawDate_>' , ': ' , FORMAT(dbo.fnUTC8Now(),'yyyy-MM-dd')  , '  ')
								FROM [dbo].[eCapitalTran] AS c LEFT OUTER JOIN 
									(SELECT TOP 1 * FROM [dbo].[mAgent] WHERE wAgentCodeIn = @sAgentCodeIn) AS a ON c.wAgentCodeIn = a.wAgentCodeIn
								WHERE c.RowID = @sRowId;

						END
					END
				END
				
			END --END I/D
			ELSE IF(@pActionType = 'U')
			BEGIN

				SELECT @sLogDesc  = CONCAT('<_wAgentCode_>' , ': ' , a.wAgentCode , ', ' ,
									'<_wCustName_>' , ': ' , a.wCName + ', ' , char(13) + char(10))
					FROM [dbo].[eCapitalTran] AS c LEFT OUTER JOIN 
									(SELECT TOP 1 * FROM [dbo].[mAgent] WHERE wAgentCodeIn = @sAgentCodeIn) AS a ON c.wAgentCodeIn = a.wAgentCodeIn
								WHERE c.RowID = @sRowId;
			END
			ELSE IF(@pActionType = 'D')
			BEGIN
			   
			   IF(@sType = 'M')
			   BEGIN
				DECLARE @sTempLinkRefNo VARCHAR(15),
					@sTempRefNo VARCHAR(15),
					@sTempDepositor NVARCHAR(50),
					@sTempAmount NUMERIC(18,6),
					@sTempCompNo INT,
					@sTempCurrCode VARCHAR(3)

			   SELECT @sType = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wType''])[1]' , 'CHAR(1)');
			   SELECT @sTempLinkRefNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wLinkRefNo''])[1]' , 'VARCHAR(15)');
			   SELECT @sTempRefNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wRefNo''])[1]' , 'VARCHAR(15)');

			   SELECT @sTranType = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wTranType''])[1]' , 'CHAR(2)');
			   SELECT @sTempDepositor = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wDepositor''])[1]' , 'NVARCHAR(50)');
			   SELECT @sTempAmount = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAmount''])[1]' , 'NUMERIC(18,6)');
			   SELECT @sTempCompNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCompNo''])[1]' , 'INT');
			   SELECT @sTempCurrCode = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCurrCode''])[1]' , 'VARCHAR(3)');

			   SELECT @sDataCode = 'eCapitalTran_'+ CASE WHEN @sType IN('M','Y','S','C','F','H','O') THEN @sType ELSE 'M' END;

			   SELECT @sLogDesc  = CONCAT('<_wAgentCode_>' , ': ' , a.wAgentCode , ', ' , 
						'<_wCustName_>' , ': ' , a.wCName , ', ' , char(13) + char(10) ,
						CASE WHEN @sType = 'M' AND ISNULL(@sTempLinkRefNo,'') = '' THEN '<_global_btnNew_>' ELSE '' END , '<_wMonthlyRefNo_>' , ': ' , @sTempRefNo , ', ' ,
						CASE WHEN @sTranType = 'CR' THEN '<_txtWithdrawer_>' ELSE '<_wDepositor_>' END , ': ' , @sTempDepositor , ', ' , 
						CASE WHEN @sTranType = 'CR' THEN '<_global_btnWithdraw_>' ELSE '<_typeChipTran_CS_>' END , ': ' , FORMAT(@sTempAmount/10000,'F2') , ' ' , '<_global_txtTenk_>' , ', ' ,
						'<_txtCapitalTranMBal_>' , ': ' , FORMAT(cAmt.wMthInterestAmt/10000,'F2') , ' ' , '<_global_txtTenk_>' , ', ' ,
						char(13) + char(10) ,
						CASE WHEN @sTranType = 'CR' THEN  '<_wWithdrawDate_>' ELSE  '<_wRSDate_>' END , ': ' , FORMAT(dbo.fnUTC8Now(),'yyyy-MM-dd') , ' ') 
			   FROM (SELECT wAgentCodeIn,
												wCompNo,
												wCurrCode,
												SUM(wMthInterestAmt) AS wMthInterestAmt														
											FROM dbo.mAgentBal
											GROUP BY wAgentCodeIn,
												wCompNo,
												wCurrCode
											) AS cAmt
						LEFT OUTER JOIN
						(SELECT TOP 1 * FROM [dbo].[mAgent] WHERE wAgentCodeIn = @sAgentCodeIn) AS a ON @sAgentCodeIn = a.wAgentCodeIn
			   WHERE cAmt.wAgentCodeIn = @sAgentCodeIn
									AND @sTempCompNo = cAmt.wCompNo
									AND @sTempCurrCode = cAmt.wCurrCode

			   END --end M
			END
		END
		ELSE IF @pTableName = 'eIOUTran' --Old Code: vwIOUTran
		BEGIN
			DECLARE @sIOUType  VARCHAR(10);
			IF @pActionType = 'D'
			BEGIN
			   SELECT @sUpdBy = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wUpdBy''])[1]' , 'BIGINT');
			   SELECT @sUpdDt = GETDATE();
			   SELECT @sDataCode = 'IOU';
			   SELECT @sCompNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCompNo''])[1]' , 'INT');
			   SELECT @sCageCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCageCodeIn''])[1]' , 'VARCHAR(14)');
			   SELECT @sAgentCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn''])[1]' , 'VARCHAR(14)');
			   SELECT @sRecRid = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''RowID''])[1]' , 'BIGINT');

			   SELECT @sIOUType = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wIOUType''])[1]' , 'VARCHAR(10)');
			   SELECT @sTranType = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wTranType''])[1]' , 'VARCHAR(2)');
			   SELECT @sAuthBy = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAuthBy''])[1]' , 'BIGINT');
			END
			ELSE IF(@pActionType IN ('I','U'))	
			BEGIN
				SELECT @sUpdBy = wUpdBy,
								@sUpdDt = wUpdDt,
								@sDataCode = 'IOU',
								@sCompNo = wCompNo,
								@sCageCodeIn = wCageCodeIn,
								@sAgentCodeIn = wAgentCodeIn,
								@sRecRid = RowID,
								@sIOUType = wIOUType,
								@sTranType = wTranType,
								@sAuthBy = wAuthBy
							FROM [dbo].[eIOUTran]
							WHERE RowID = @sRowId;
			END

			IF @sIOUType = 'IOU'
			BEGIN
				SET @sTempLogDesc = REPLACE(@sTempLogDesc,'<_txtCashIOUContractNo_>','');
			END
			ELSE 
			BEGIN
				DECLARE @sTxtCash NVARCHAR(50);
				SET @sTempLogDesc = REPLACE(@sTempLogDesc,'<_txtIOUContractNo_>','');
				SET @sTxtCash = '<_txtCash_>';
				SET @sTempLogDesc = STUFF(@sTempLogDesc,CHARINDEX(@sTxtCash,@sTempLogDesc)+LEN(@sTxtCash),0,'<_txtIOUContractNo_>')
			END

			IF( @pActionType IN ('I','U') )
			BEGIN
				SELECT @sLogDesc  =
						CONCAT('<_wAgentCode_>' , ': ' , a.wAgentCode , ', ' ,
						'<_wCustName_>' , ': ' , a.wCName , ', ' , char(13) + char(10) ,
						CASE WHEN wTranType IN('SO','IO','CIO') THEN  '<_wBorrower_>' WHEN wTranType IN('SR','IR','CIR') THEN '<_wSettleMan_>' ELSE '' END   , ': ' , c.wBorrower , ', ' ,
						CASE WHEN wTranType IN('SO','IO','CIO') THEN  '<_wBorrowDateTime_>' WHEN wTranType IN('SR','IR','CIR') THEN '<_wReturnDateTime_>' ELSE '' END , ': ' , FORMAT(c.wCurDateTime,'yyyy-MM-dd') ,  ', ' , char(13) + char(10))
					FROM [dbo].[eIOUTran] AS c LEFT OUTER JOIN 
						(SELECT TOP 1 * FROM [dbo].[mAgent] WHERE wAgentCodeIn = @sAgentCodeIn) AS a ON c.wAgentCodeIn = a.wAgentCodeIn
					WHERE c.RowID = @sRowId;
			END
			ELSE IF(@pActionType = 'D')
			BEGIN
			    DECLARE @sBorrower NVARCHAR(100),
				        @sCurDateTime DATETIME2(7)
				SET @sBorrower = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wBorrower''])[1]' , 'NVARCHAR(100)');
				SET @sCurDateTime = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCurDateTime''])[1]' , 'DATETIME2(7)');
				SELECT TOP 1 @sLogDesc  =
						CONCAT('<_wAgentCode_>' , ': ' , a.wAgentCode , ', ' ,
						'<_wCustName_>' , ': ' , a.wCName , ', ' , char(13) , char(10) ,
						'<_wSettleMan_>' , ': ' , @sBorrower , ', ' ,
						'<_wReturnDateTime_>' , ': ' , FORMAT(@sCurDateTime,'yyyy-MM-dd')  , ', ' , char(13) , char(10))
				FROM [dbo].[mAgent] AS a WHERE wAgentCodeIn = @sAgentCodeIn
			END
		END
		ELSE IF @pTableName = 'eSpecialIOUTran'  --Old Code: vwSpecialIOUTran
		BEGIN
		    IF @pActionType = 'D'
			BEGIN
			   SELECT @sUpdBy = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wUpdBy''])[1]' , 'BIGINT');
			   SELECT @sUpdDt = GETDATE();
			   SELECT @sCompNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCompNo''])[1]' , 'INT');
			   SELECT @sCageCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCageCodeIn''])[1]' , 'VARCHAR(14)');
			   SELECT @sAgentCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn''])[1]' , 'VARCHAR(14)');
			   SELECT @sRecRid = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''RowID''])[1]' , 'BIGINT');

			   SELECT @sIOUType = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wIOUType''])[1]' , 'VARCHAR(10)');
			   SELECT @sTranType = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wTranType''])[1]' , 'VARCHAR(2)');
			   SELECT @sType = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wType''])[1]' , 'CHAR(1)');
			   SELECT @sAuthBy = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAuthBy''])[1]' , 'BIGINT');

			   SELECT @sDataCode =CONCAT('IOU_', @sType);
			END
			ELSE IF(@pActionType IN ('I','U'))	
			BEGIN
				SELECT @sUpdBy = wUpdBy,
						@sUpdDt = wUpdDt,
						@sDataCode = 'IOU_' + wType,
						@sCompNo = wCompNo,
						@sCageCodeIn = wCageCodeIn,
						@sAgentCodeIn = wAgentCodeIn,
						@sRecRid = RowID,
						@sIOUType = wIOUType,
						@sTranType = wTranType,
						@sAuthBy = wAuthBy
					FROM [dbo].[eSpecialIOUTran]
					WHERE RowID = @sRowId;
			END

			IF(@pActionType IN ('I','U'))
			BEGIN
				SELECT @sLogDesc  =
					CONCAT('<_wAgentCode_>' , ': ' , a.wAgentCode , ', ' ,
					'<_wCustName_>' , ': ' , a.wCName , ', ' , char(13) , char(10) ,
					CASE WHEN SUBSTRING(c.wTranType,2,1) = 'O' THEN  '<_wBorrower_>' WHEN SUBSTRING(c.wTranType,2,1) = 'R' THEN '<_wSettleMan_>' ELSE '' END   , ': ' , mc.wCustCName , ', ' ,
					CASE WHEN SUBSTRING(c.wTranType,2,1) = 'O' THEN  '<_wBorrowDateTime_>' WHEN SUBSTRING(c.wTranType,2,1) = 'R' THEN '<_wReturnDateTime_>' ELSE '' END , ': ' , FORMAT(c.wCurDateTime,'yyyy-MM-dd')  , ', ' , char(13) , char(10))
				FROM [dbo].[eSpecialIOUTran] AS c LEFT OUTER JOIN
						[dbo].[mCustomer] AS mc ON c.wCustomerRid = mc.RowID LEFT OUTER JOIN 
					(SELECT TOP 1 * FROM [dbo].[mAgent] WHERE wAgentCodeIn = @sAgentCodeIn) AS a ON c.wAgentCodeIn = a.wAgentCodeIn
				WHERE c.RowID = @sRowId;
			END
			ELSE IF(@pActionType = 'D')
			BEGIN
			    DECLARE @sTempCustomerRid BIGINT,
				        @sTempCurDateTime DATETIME2(7)
			    SELECT @sTempCustomerRid = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCustomerRid''])[1]' , 'BIGINT');
				SELECT @sTempCurDateTime = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCurDateTime''])[1]' , 'DATETIME2(7)');
				SELECT @sLogDesc  =
					CONCAT('<_wAgentCode_>' , ': ' , a.wAgentCode , ', ' ,
					'<_wCustName_>' , ': ' , a.wCName , ', ' , char(13) , char(10) ,
					'<_wSettleMan_>'  , ': ' , mc.wCustCName , ', ' ,
					'<_wReturnDateTime_>' , ': ' , FORMAT(@sTempCurDateTime,'yyyy-MM-dd')  ,  ', ' , char(13) , char(10))
				FROM [dbo].[mCustomer] AS mc LEFT OUTER JOIN 
					(SELECT TOP 1 * FROM [dbo].[mAgent] WHERE wAgentCodeIn = @sAgentCodeIn) AS a ON @sAgentCodeIn = a.wAgentCodeIn
				WHERE mc.RowID = @sTempCustomerRid;
			END

		END
		ELSE IF @pTableName = 'mAgentRemarkHis'  --mAgentRemarkHis
		BEGIN
			SELECT @sUpdBy = wUpdBy,
					@sUpdDt = wUpdDt,
					@sDataCode = 'mAgentRemarkHis',
					@sCompNo = wCompNo,
					@sCageCodeIn = wCageCodeIn,
					@sAgentCodeIn = wAgentCodeIn,
					@sRecRid = RowID,
					@sAuthBy = NULL
				FROM [dbo].[mAgentRemarkHis]
				WHERE RowID = @sRowId;

				IF @pActionType IN('I','U')
				BEGIN
					SELECT @sLogDesc = 
							CONCAT('<_wAgentCode_>' , ': ' , a.wAgentCode , ', ' ,
							'<_wCustName_>' , ': ' , a.wCName , ', ' , char(13) , char(10))
						FROM [dbo].[mAgent] AS a
						WHERE a.wAgentCodeIn = @sAgentCodeIn;
				END
		END
		ELSE IF @pTableName = 'eOperateTranDtl'  --Old Code: vwOperateTranDtl &  eOperateTranDtl 要對比舊Code有哪些不同，以及現在RollsMary的區別
		BEGIN
			DECLARE @sOPOPERATEStatus NVARCHAR(50),
					@sPLOPERATEStatus NVARCHAR(50),
					@sSMSOPERATEStatus NVARCHAR(50),
					@sQOPOPERATEStatus NVARCHAR(50),
					@sQPLOPERATEStatus NVARCHAR(50),
					@sQSMSOPERATEStatus NVARCHAR(50);

			SELECT @sUpdBy = wUpdBy,
					@sUpdDt = wUpdDt,
					@sDataCode = 'Operate',
					@sCompNo = wCompNo,
					@sCageCodeIn = wCageCodeIn,
					@sAgentCodeIn =wAgentCodeIn,
					@sRecRid = RowID,
					@sOPOPERATEStatus = wStatusOperate,
					@sPLOPERATEStatus = wStatusPlace,
					@sSMSOPERATEStatus = wStatusSMS,
					@sAuthBy = wAuthBy
				FROM [dbo].[eOperateTranDtl] WHERE RowID = @sRowId;

			SELECT TOP 1 @sQOPOPERATEStatus = wTitle FROM mLookUp WHERE wType = 'OPERATESTATUS' AND wCode = @sOPOPERATEStatus
			IF(@sQOPOPERATEStatus IS NOT NULL)
				SET @sOPOPERATEStatus = @sQOPOPERATEStatus;
			SELECT TOP 1 @sQPLOPERATEStatus = wTitle FROM mLookUp WHERE wType = 'PLACESTATUS' AND wCode = @sPLOPERATEStatus
			IF(@sQPLOPERATEStatus IS NOT NULL)
				SET @sPLOPERATEStatus = @sQPLOPERATEStatus;
			SELECT TOP 1 @sQSMSOPERATEStatus = wTitle FROM mLookUp WHERE wType = 'STATUSSMSOPT' AND wCode = @sSMSOPERATEStatus
			IF(@sQSMSOPERATEStatus IS NOT NULL)
				SET @sSMSOPERATEStatus = @sQSMSOPERATEStatus;


			IF(@pActionType IN('I','U')) BEGIN
				;WITH cteData AS(
					SELECT        otd.RowID, otd.wGameSite, otd.wTableName, otd.wCurDateTime, otd.wCommRate, ot.wCompCommRate,
									otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCapitalToCompFxRate, otd.wCapitalToCompFxRateDiv, otd.wCustFxRate,
									otd.wCustFxRateDiv, otd.wCustToCompFxRate, otd.wCustToCompFxRateDiv, otd.wFollowStaff, otd.wCapitalTempRemark, otd.wOpenBalanceRemark
					From eOperateTran ot INNER JOIN
							eOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
					WHERE otd.RowID = @sRowId
				)
				SELECT @sLogDesc  =
					CONCAT('<_wGameSite_>' , ': ' , ISNULL(ot.wGameSite,'') , ', ' ,
							'<_wTableName_>' , ': ' , ISNULL(ot.wTableName,'') , ', ' , char(13) , char(10) ,
							'<_txtDate_>' , ': ' , FORMAT(ot.wCurDateTime,'yyyy-MM-dd HH:mm:ss') , ', ' , char(13) , char(10) ,
							'<_wStatusPlace_>'	, ': ' , ISNULL(@sPLOPERATEStatus,'') , ', ' ,	
							'<_wStatusOperate_>'	, ': ' , ISNULL(@sOPOPERATEStatus,'') , ', ' ,	
							'<_wStatusSMS_>'	, ': ' , ISNULL(@sSMSOPERATEStatus,'') , ', ' ,	
							'<_wCommRate_>' , ': ' , FORMAT(ot.wCommRate,'F2') , ', ' ,
							'<_txtOperate_CompCommRate_>' , ': ' , FORMAT(ot.wCompCommRate,'F2') , ', ' , char(13) , char(10) ,
							'<_txtCapital_>' , '-' ,
							'<_wCurrRateProduct_>' , ': ' , FORMAT(ot.wCapitalFxRate,'F2') , ', ' ,
							'<_wCurrRateDivide_>' , ': ' , FORMAT(ot.wCapitalFxRateDiv,'F2') , ', ' ,
							'<_txtOperating_>' , '<_wCurrRateProduct_>' , ': ' , FORMAT(ot.wCapitalToCompFxRate,'') , ', ' ,
							'<_txtOperating_>' , '<_wCurrRateDivide_>' , ': ' , FORMAT(ot.wCapitalToCompFxRateDiv,'') , ', ' , char(13) , char(10) ,
							'<_txtCustCurrency_>' , '-' ,
							'<_wCurrRateProduct_>' , ': ' , FORMAT(ot.wCustFxRate,'F2') , ', ' ,
							'<_wCurrRateDivide_>' , ': ' , FORMAT(ot.wCustFxRateDiv,'F2') , ', ' ,
							'<_txtOperating_>' , '<_wCurrRateProduct_>' , ': ' , FORMAT(ot.wCustToCompFxRate,'F2') , ', ' ,
							'<_txtOperating_>' , '<_wCurrRateDivide_>' , ': ' , FORMAT(ot.wCustToCompFxRateDiv,'F2') , ', ' , char(13) , char(10) ,
							'<_wFollowStaff_>' , ': ' , CASE WHEN (ot.wFollowStaff IS NULL) OR (ot.wFollowStaff = '') THEN '--' ELSE ot.wFollowStaff END , ', ' ,
							'<_wCapitalTempRemark_>' , ': ' , CASE WHEN (ot.wCapitalTempRemark IS NULL) OR (ot.wCapitalTempRemark = '') THEN '--' ELSE ot.wCapitalTempRemark END , ', ' ,
							'<_wOpenBalanceRemark_>' , ': ' , CASE WHEN (ot.wOpenBalanceRemark IS NULL) OR (ot.wOpenBalanceRemark = '') THEN '--' ELSE ot.wOpenBalanceRemark END , char(13) , char(10))
					FROM  cteData AS ot
					WHERE ot.RowID = @sRowId;
			END
		END
		ELSE IF @pTableName = 'eForeignTranDtl' --Old Code: vwForeignTranDtl
		BEGIN
			DECLARE @sOPForeignStatus NVARCHAR(50),
					@sPLForeignStatus NVARCHAR(50),
					@sSMSForeignStatus NVARCHAR(50),
					@sQOPOPForeignStatus NVARCHAR(50),
					@sQPLForeignStatus NVARCHAR(50),
					@sQSMSForeignStatus NVARCHAR(50)

			SELECT @sUpdBy = wUpdBy,
					@sUpdDt = wUpdDt,
					@sDataCode = 'Foreign',
					@sCompNo = wCompNo,
					@sCageCodeIn = wCageCodeIn,
					@sAgentCodeIn = wAgentCodeIn,
					@sRecRid = RowID,
					@sOPForeignStatus = wStatusForeign,
					@sPLForeignStatus = wStatusPlace,
					@sSMSForeignStatus = wStatusSMS,
					@sAuthBy = wAuthBy
				FROM [dbo].[eForeignTranDtl] 
				WHERE RowID = @sRowId;

			SELECT TOP 1 @sQOPOPForeignStatus = wTitle FROM mLookUp WHERE wType = 'FOREIGNSTATUS' AND wCode=@sOPForeignStatus
			IF(@sQOPOPForeignStatus IS NOT NULL)
				SET @sOPForeignStatus = @sQOPOPForeignStatus
			SELECT TOP 1 @sQPLForeignStatus = wTitle FROM mLookUp WHERE wType = 'PLACESTATUS' AND wCode=@sPLForeignStatus
			IF(@sPLForeignStatus IS NOT NULL)
				SET @sPLForeignStatus = @sQPLForeignStatus
			SELECT TOP 1 @sQSMSForeignStatus = wTitle FROM mLookUp WHERE wType = 'STATUSSMSOPT' AND wCode=@sSMSForeignStatus
			IF(@sSMSForeignStatus IS NOT NULL)
				SET @sSMSForeignStatus = @sQSMSForeignStatus


			IF(@pActionType IN('I','U')) BEGIN
				;WITH cteData AS(
					SELECT        otd.RowID, lu.wTitle AS wGameSiteName, otd.wTableName,otd.wCurDateTime, otd.wCommRate, ot.wCompCommRate,
									otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCapitalToCompFxRate, otd.wCapitalToCompFxRateDiv, otd.wCustFxRate, 
									otd.wFollowStaff, otd.wCustFxRateDiv, otd.wCustToCompFxRate, otd.wCustToCompFxRateDiv, otd.wCapitalTempRemark, otd.wOpenBalanceRemark
					FROM          dbo.eForeignTran AS ot INNER JOIN
									dbo.eForeignTranDtl AS otd ON ot.RowID = otd.wForeignTranRID LEFT OUTER JOIN
									dbo.mLookUp AS lu ON lu.wType = 'F_GAMESITE' AND lu.wCode = ot.wGameSiteCode
					WHERE otd.RowID = @sRowId
				)
				SELECT @sLogDesc  =
								CONCAT('<_wGameSite_>' , ': ' , ISNULL(ot.wGameSiteName,'') , ', ' ,
								'<_wTableName_>' , ': ' , ISNULL(ot.wTableName,'') , ', ' , char(13) , char(10) ,
								'<_txtDate_>' , ': ' , FORMAT(ot.wCurDateTime,'yyyy-MM-dd HH:mm:ss') , ', ' , char(13) , char(10) ,
								'<_wStatusPlace_>'	, ': ' , ISNULL(@sPLForeignStatus,'') , ', ' ,	
								'<_wStatusForeign_>'	, ': ' , ISNULL(@sOPForeignStatus,'') , ', ' ,	
								'<_wStatusSMS_>'	, ': ' , ISNULL(@sSMSForeignStatus,'') , ', ' ,	
								'<_wCommRate_>' , ': ' , FORMAT(ot.wCommRate,'F2') , ', ' ,
								'<_txtForeign_CompCommRate_>' , ': ' , FORMAT(ot.wCompCommRate,'F2') , ', ' , char(13) , char(10) ,
								'<_txtCapital_>' , '-' ,
								'<_wCurrRateProduct_>' , ': ' , FORMAT(ot.wCapitalFxRate,'F2') , ', ' ,
								'<_wCurrRateDivide_>' , ': ' , FORMAT(ot.wCapitalFxRateDiv,'F2') , ', ' ,
								'<_txtForeign_>' , '<_wCurrRateProduct_>' , ': ' , FORMAT(ot.wCapitalToCompFxRate,'F2') , ', ' ,
								'<_txtForeign_>' , '<_wCurrRateDivide_>' , ': ' , FORMAT(ot.wCapitalToCompFxRateDiv,'F2') , ', ' , char(13) , char(10) ,
								'<_txtCustCurrency_>' , '-' ,
								'<_wCurrRateProduct_>' , ': ' , FORMAT(ot.wCustFxRate,'F2') , ', ' ,
								'<_wCurrRateDivide_>' , ': ' , FORMAT(ot.wCustFxRateDiv,'F2') , ', ' ,
								'<_txtForeign_>' , '<_wCurrRateProduct_>' , ': ' , FORMAT(ot.wCustToCompFxRate,'F2') , ', ' ,
								'<_txtForeign_>' , '<_wCurrRateDivide_>' , ': ' , FORMAT(ot.wCustToCompFxRateDiv,'F2') , ', ' , char(13) , char(10) ,
								'<_wFollowStaff_>' , ': ' , CASE WHEN (ot.wFollowStaff IS NULL) OR (ot.wFollowStaff = '') THEN '--' ELSE ot.wFollowStaff END , ', ' ,
								'<_wCapitalTempRemark_>' , ': ' , CASE WHEN (ot.wCapitalTempRemark IS NULL) OR (ot.wCapitalTempRemark = '') THEN '--' ELSE ot.wCapitalTempRemark END , ', ' ,
								'<_wOpenBalanceRemark_>' , ': ' , CASE WHEN (ot.wOpenBalanceRemark IS NULL) OR (ot.wOpenBalanceRemark = '') THEN '--' ELSE ot.wOpenBalanceRemark END , char(13) , char(10))
					FROM  cteData AS ot
					WHERE ot.RowID = @sRowId;
			END
		END
		ELSE IF @pTableName = 'eRollTran' 
		BEGIN			
			IF @pActionType = 'S' BEGIN
				SET @sOperation = 4;
			END

			DECLARE @sProvinceCode_New		VARCHAR(14),
					@sProvinceCode_NewDesc	NVARCHAR(40),
					@sProvinceCode_Org		VARCHAR(14),
					@sProvinceCode_OrgDesc	NVARCHAR(40),

					@sCountyCode_New		VARCHAR(14),
					@sCountyCode_NewDesc	NVARCHAR(40),
					@sCountyCode_Org		VARCHAR(14),
					@sCountyCode_OrgDesc	NVARCHAR(40),

					@sCityCode_New			VARCHAR(14),
					@sCityCode_NewDesc		NVARCHAR(40),
					@sCityCode_Org			VARCHAR(14),
					@sCityCode_OrgDesc		NVARCHAR(40),

					@sNationDesc			NVARCHAR(500) = '';

			SELECT @sDataCode = 'eRollTran';
			SELECT @sUpdBy = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wUpdBy''])[1]' , 'BIGINT');
			SELECT @sUpdDt = GETDATE();
			SELECT @sCompNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wRollCompNo''])[1]' , 'INT');			
			SELECT @sAgentCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn''])[1]' , 'VARCHAR(14)');
			SELECT @sRecRid = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wRollTranDtlRID''])[1]' , 'BIGINT');
			SELECT @sAuthBy = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAuthBy''])[1]' , 'BIGINT');

			SELECT @sProvinceCode_New = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wProvinceCode''])[1]' , 'VARCHAR(14)');
			SELECT @sCountyCode_New = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCityCode''])[1]' , 'VARCHAR(14)');
			SELECT @sCityCode_New = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCountyCode''])[1]' , 'VARCHAR(14)');

			SELECT @sProvinceCode_NewDesc = mcd.wCName + mcd.wCSuffix FROM dbo.mCountryDtl mcd WHERE mcd.wCountryDtlCode = @sProvinceCode_New
			SELECT @sCountyCode_NewDesc = mcd.wCName + mcd.wCSuffix FROM dbo.mCountryDtl mcd WHERE mcd.wCountryDtlCode = @sCountyCode_New
			SELECT @sCityCode_NewDesc = mcd.wCName + mcd.wCSuffix FROM dbo.mCountryDtl mcd WHERE mcd.wCountryDtlCode = @sCityCode_New

			SELECT @sProvinceCode_Org = @pDataXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wProvinceCode''])[1]' , 'VARCHAR(14)');
			SELECT @sCountyCode_Org = @pDataXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCityCode''])[1]' , 'VARCHAR(14)');
			SELECT @sCityCode_Org = @pDataXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCountyCode''])[1]' , 'VARCHAR(14)');

			SELECT @sProvinceCode_OrgDesc = mcd.wCName + mcd.wCSuffix FROM dbo.mCountryDtl mcd WHERE mcd.wCountryDtlCode = @sProvinceCode_Org
			SELECT @sCountyCode_OrgDesc = mcd.wCName + mcd.wCSuffix FROM dbo.mCountryDtl mcd WHERE mcd.wCountryDtlCode = @sCountyCode_Org
			SELECT @sCityCode_OrgDesc = mcd.wCName + mcd.wCSuffix FROM dbo.mCountryDtl mcd WHERE mcd.wCountryDtlCode = @sCityCode_Org

			SELECT @sCageCodeIn = ertd.wCageCodeIn FROM dbo.eRollTranDtl ertd
			WHERE ertd.RowID = @sRecRid

			SET @sNationDesc = CASE WHEN ISNULL(@sProvinceCode_OrgDesc, '') <> ISNULL(@sProvinceCode_NewDesc, '') THEN ISNULL(@sProvinceCode_OrgDesc, N'(空白)') + ' => ' + ISNULL(@sProvinceCode_NewDesc, N'(空白)') ELSE '' END
			SET @sNationDesc = CASE WHEN @sNationDesc = '' THEN '' ELSE @sNationDesc + ', ' END +
							   CASE WHEN ISNULL(@sCountyCode_OrgDesc, '') <> ISNULL(@sCountyCode_NewDesc, '') THEN ISNULL(@sCountyCode_OrgDesc, N'(空白)') + ' => ' + ISNULL(@sCountyCode_NewDesc, N'(空白)') ELSE '' END
			SET @sNationDesc = CASE WHEN @sNationDesc = '' THEN '' ELSE @sNationDesc + ', ' END +
							   CASE WHEN ISNULL(@sCityCode_OrgDesc, '') <> ISNULL(@sCityCode_NewDesc, '') THEN ISNULL(@sCityCode_OrgDesc, N'(空白)') + ' => ' + ISNULL(@sCityCode_NewDesc, N'(空白)') ELSE '' END
			SET @sNationDesc = CASE WHEN @sNationDesc = '' THEN '' ELSE '<_txtProvince_County_City_>:' + ISNULL(@sNationDesc, '') END

			SELECT @sLogDesc = CONCAT('<_wAgentCode_>' , ':' , ISNULL(ma.wAgentCode,'') , '(' , ISNULL(ma.wCName,'') , ')' , ', ' , @sNationDesc)
				FROM [dbo].[mAgentExt] AS a  LEFT OUTER JOIN
						[dbo].[mAgent] AS ma WITH (NOLOCK) ON ma.wAgentCodeIn = a.wAgentCodeIn AND ma.wType = 'AGENT'
				WHERE a.wAgentCodeIn = @sKey;
		END
			

		IF ISNULL(@sLogDesc,'') <> ''
		BEGIN			
			SET @sLogDesc = CONCAT(@sLogDesc , @sTempLogDesc);
		END
		/*
		SELECT @sXMLStr = (
			SELECT @sUpdDt AS wCurDateTime, 
					ISNULL(@sCompNo,-1) AS wCompNo,
					ISNULL(@sCageCodeIn,'') AS wCageCodeIn,
					@sAgentCodeIn AS wAgentCodeIn,
					@sRecRid AS wRecRid,
					ISNULL(@sDataCode,@pTableName) AS wDataCode,
					ISNULL(@sLogDesc,CAST( @pDataXmlNew AS NVARCHAR(MAX))) AS wLogDesc,
					@sOperation AS wOperation,
					@sStatus AS wStatus,
					@sRemark AS wRemark,
					@sUpdBy AS wUpdBy,
					@sUpdDt AS wUpdDt
					FOR XML RAW('Record'), ROOT('DataSet'));

		--EXEC [spa].[SetTranLog] @sXMLStr,'I', @sCompNo, 'N',@pErrCode OUTPUT, @pErrMsg OUTPUT;
		*/
		DECLARE @sLogRowID   bigint;
		EXEC spa.GetRowId @sCompNo, 'eTranLog', @sLogRowID OUTPUT
		INSERT INTO [dbo].[eTranLog](
				RowID,
				wCurDateTime,
				wCompNo,
				wCageCodeIn,
				wAgentCodeIn,
	            wRecRid,
				wDataCode,
				wLogDesc,
				wOperation,
				wStatus,
	            wRemark,
				wUpdBy,
				wUpdDt,
				wAuthBy)
		VALUES(@sLogRowID, 
				@sUpdDt, 
				ISNULL(@sCompNo,-1) ,
				ISNULL(@sCageCodeIn,'') ,
				@sAgentCodeIn ,
				@sRecRid ,
				ISNULL(@sDataCode,@pTableName) ,
				ISNULL(@sLogDesc,CAST( @pDataXmlNew AS NVARCHAR(MAX))) ,
				@sOperation ,
				@sStatus ,
				@sRemark ,
				@sUpdBy ,
				@sUpdDt ,
				@sAuthBy);

		-- insert Log Detail
		DECLARE	@sLogDetailXML			XML,
				@sDocHandle				INT,
				@sFnUpdDt		DATETIME2 = dbo.fnUTC8Now();

		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pDataXmlNew

		DELETE FROM #sDataSet_SetTranLogDetail
         
		INSERT INTO #sDataSet_SetTranLogDetail
		(
		    wRowNum,
		    RowID,
		    wType,
		    wObjectName,
		    wAction,
		    wOldValue,
		    wNewValue,
		    wStatus,
		    wTranLogRowID,
		    wCurDateTime,
		    wUpdDT
		)			   	
		SELECT 
			wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			RowID,
            wType,
            wObjectName,
            wAction,
            wOldValue,
            wNewValue,
            wStatus,
            wTranLogRowID,
            wCurDateTime,
            wUpdDT		
		FROM OPENXML (@sDocHandle, 'DataSet/Record/LogDetail/DataSet/Record', 1)
		WITH (RowID BIGINT,
			  wType	NVARCHAR(50),
			  wObjectName	NVARCHAR(50),
			  wAction		VARCHAR(10),
			  wOldValue		NVARCHAR(max),
			  wNewValue		NVARCHAR(max),
			  wStatus		CHAR(1),
			  wTranLogRowID	BIGINT,
			  wCurDateTime	DATETIME2(7),
			  wUpdDT		DATETIME2(7))

		UPDATE #sDataSet_SetTranLogDetail SET wTranLogRowID = @sLogRowID WHERE wTranLogRowID = 0
		UPDATE #sDataSet_SetTranLogDetail SET wCurDateTime = @sFnUpdDt, wUpdDT = @sFnUpdDt 

		IF EXISTS (
			SELECT 1
			FROM #sDataSet_SetTranLogDetail
		) BEGIN 
			SELECT @sLogDetailXML= (
				SELECT *
				FROM #sDataSet_SetTranLogDetail
				FOR XML RAW('Record'), ROOT('DataSet')
			)
			EXEC [spa].[SetTranLogDetail] @sLogDetailXML, 'I', 0, '', @pErrCode OUTPUT, @pErrMsg OUTPUT
		END 

		DECLARE @vXML XML
		IF ISNULL((SELECT mu.wLineGrp FROM dbo.mUsr mu
					WHERE mu.RowID = @sUpdBy),'') <> '' 
				AND ISNULL(@sDataCode,@pTableName) = 'mAgent'
		BEGIN
						
						SELECT @vXML= (SELECT 
						   		@sLogRowID as pRowID
						   FOR XML RAW('Record'), ROOT('DataSet'))

			--select @vXML
						EXEC [spa].[SetQueProcs] 'AGENTTRANLOGSMS', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
		END
		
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
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage,  ',tableName=', ISNULL(@pTableName,'') , CAST(@pDataXmlNew AS NVARCHAR(MAX)));



	    -- Write Log
	    EXEC spa.WriteErrorLog -1, -1, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
END CATCH

IF OBJECT_ID('tempdb..#sDataSet_SetTranLogDetail') IS NOT NULL
        DROP TABLE #sDataSet_SetTranLogDetail;
GO
