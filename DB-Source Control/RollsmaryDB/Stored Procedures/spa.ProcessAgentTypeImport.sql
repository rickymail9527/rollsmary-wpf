SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[ProcessAgentTypeImport] (
   
 /*
   戶口身份批量管理

  2019-10-12,OP#32175, 用新每日sp計算會籍
  2019-11-14_18:14:49   戶口身份批量管理跟UI 計算會籍的Logic (不用skip最近3日先有轉碼既尊華會, 強制更新)
  2019-11-14_19:29:55 wAgentType不變也要重新計算
  2019-11-28,OP#32175, OP#34846 用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新，原本調用spa.DailyAgentAccountTypeUpDownV4計算升降級,現改爲spa.ImmediatelyAgentAccountTypeUpDownV4
  2019-12-04_18:38:08 OP#32175, OP#34846 更新調用 ImmediatelyAgentAccountTypeUpDownV4 Format 
 */
    @pXML		  XML,
    @pMainCompNo INT,
    @pTryRun	  VARCHAR(1)	 = 'Y',
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

	/*
    DECLARE @sRtn TABLE (
    wAgentCodeIn		VARCHAR(14),
    wAgentCode_Old		NVARCHAR(20),
    wCName				NVARCHAR(50),
    wAgentType_Org		VARCHAR(15),
    wAgentType_New		VARCHAR(15),
    wUpdDt				DATETIME2,
    wUpdBy				BIGINT,
    wBatchNo			VARCHAR(30),
    wIsUnique			VARCHAR(1),
    wIsMatchAgentCode_Old VARCHAR(1),
    wIsMatchDBRecord		VARCHAR(1),
    wIsValid			VARCHAR(1)
    );
    SELECT * FROM @sRtn; RETURN;
	--*/

    CREATE TABLE #sTmpResult (
	   wAgentCodeIn		VARCHAR(14),
	   wAgentCode_Old		NVARCHAR(20),
	   wCName				NVARCHAR(50),
	   wAgentType_Org		VARCHAR(15),
	   wAgentType_New		VARCHAR(15),
	   wUpdDt				DATETIME2,
	   wUpdBy				BIGINT,
	   wBatchNo			VARCHAR(30),
	   wIsUnique			VARCHAR(1),
	   wIsMatchAgentCode_Old VARCHAR(1),
	   wIsMatchDBRecord		VARCHAR(1),
	   wIsValid			VARCHAR(1)
    );

	CREATE TABLE #sUpDownAgentList (
		RowNum				INT,
		wAgentCodeIn		VARCHAR(14)
	)

	DECLARE @pUpdBy BIGINT = 0;

    DECLARE
	   @sThisTableName	VARCHAR(50) = 'eAgentTypeImport', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sLoopStart		INT		  = 1,
	   @sUpdDt		DATETIME2	  = dbo.fnUTC8Now(),
	   @sXML			XML,
	   @sBatchNo		VARCHAR(30);

    DECLARE @sReturnRowID TABLE (RowID BIGINT);

    SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    --  eAgentTypeImport
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY wAgentCodeIn),
	   *
    INTO #sPATIDataSet
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  wAgentCodeIn VARCHAR(14),
			  wAgentCode_Old NVARCHAR(20),
			  wCName NVARCHAR(30),
			  wAgentType_Org VARCHAR(15),
			  wAgentType_New VARCHAR(15),
			  wUpdDt DATETIME2,
			  wUpdBy BIGINT,
			  wBatchNo VARCHAR(30)
		   );


    BEGIN TRY
	   -- Try to make the transaction scope as small as possible to reduce locking
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   WITH cteDuplicateRecord AS
	   (
		  SELECT spds.wAgentCodeIn FROM #sPATIDataSet AS spds GROUP BY spds.wAgentCodeIn HAVING COUNT(1) > 1
	   )
	   INSERT INTO #sTmpResult (	 wAgentCodeIn,
							 wAgentCode_Old,
							 wCName,
							 wAgentType_Org,
							 wAgentType_New,
							 wUpdDt,
							 wUpdBy,
							 wBatchNo,
							 wIsUnique,
							 wIsMatchAgentCode_Old,
							 wIsMatchDBRecord
						  )
	   SELECT
		  spds.wAgentCodeIn,
		  spds.wAgentCode_Old,
		  spds.wCName,
		  spds.wAgentType_Org,
		  spds.wAgentType_New,
		  spds.wUpdDt,
		  spds.wUpdBy,
		  spds.wBatchNo,
		  IIF(dr.wAgentCodeIn IS NULL, 'Y', 'N'),
		  IIF(spds.wAgentCode_Old = ma.wAgentCode_Old, 'Y', 'N'),
		  IIF(spds.wAgentType_Org = ma.wAgentType, 'Y', 'N')
	   FROM #sPATIDataSet AS spds
	   LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = spds.wAgentCodeIn
	   LEFT JOIN cteDuplicateRecord AS dr ON dr.wAgentCodeIn = spds.wAgentCodeIn;

	   UPDATE tr
	   SET tr.wIsValid = IIF(tr.wIsUnique = 'Y' AND tr.wIsMatchAgentCode_Old = 'Y' AND tr.wIsMatchDBRecord = 'Y', 'Y', 'N')
	   FROM #sTmpResult AS tr;

	   IF @pTryRun = 'Y'
	   BEGIN
		  SELECT
			 tr.wAgentCodeIn,
			 tr.wAgentCode_Old,
			 tr.wCName,
			 tr.wAgentType_Org,
			 tr.wAgentType_New,
			 tr.wUpdDt,
			 tr.wUpdBy,
			 tr.wBatchNo,
			 tr.wIsUnique,
			 tr.wIsMatchAgentCode_Old,
			 tr.wIsMatchDBRecord,
			 tr.wIsValid
		  FROM #sTmpResult AS tr
		  ORDER BY wIsValid;
	   END;
	   ELSE
	   BEGIN
		  IF EXISTS (SELECT 1 FROM #sTmpResult AS spds WHERE spds.wIsValid = 'N')
		  BEGIN
			 ; THROW 50001, 'Invalid Data', 1;
		  END;

		  IF ISNULL(@sBatchNo, '') = ''
		  BEGIN
			 SET @sBatchNo = dbo.fnGetGuid(@pMainCompNo, 'ATI');
		  END;

		  SET @sXML = (   SELECT
						  tr.wAgentCodeIn,
						  tr.wAgentCode_Old,
						  tr.wCName,
						  tr.wAgentType_Org,
						  tr.wAgentType_New,
						  tr.wUpdDt,
						  tr.wUpdBy,
						  @sBatchNo AS wBatchNo,
						  'I' AS RecordState
					   FROM #sTmpResult AS tr
					   FOR XML RAW('Record'), ROOT('DataSet')
				    );

		  EXEC spa.SetAgentTypeImport
			 @pXML = @sXML,			 -- xml
			 @pMainCompNo = @pMainCompNo,	 -- int
			 @pErrCode = @pErrCode OUTPUT, -- int
			 @pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)

		  IF @pErrCode <> 0
		  BEGIN
			 ; THROW 99999, @pErrMsg, 1;
		  END;

		  INSERT INTO #sUpDownAgentList
		  (
		      RowNum,
		      wAgentCodeIn
		  )
		  SELECT 
			ROW_NUMBER() OVER(ORDER BY ma.wAgentCodeIn) AS RowNum, 
			ma.wAgentCodeIn 
		  FROM dbo.mAgent AS ma
		  INNER JOIN dbo.eAgentTypeImport AS eati 
				ON eati.wAgentCodeIn = ma.wAgentCodeIn
				AND eati.wBatchNo = @sBatchNo
		-- 2019-11-14_19:29:55 wAgentType不變也要重新計算
		--  WHERE 
			--	ma.wAgentType <> eati.wAgentType_New

		  UPDATE ma
		  SET
			 ma.wAgentType = eati.wAgentType_New,
			 ma.wUpdDt = eati.wUpdDt,
			 ma.wUpdBy = eati.wUpdBy
		  FROM dbo.mAgent AS ma
		  INNER JOIN dbo.eAgentTypeImport AS eati ON eati.wAgentCodeIn = ma.wAgentCodeIn
											AND eati.wBatchNo = @sBatchNo;

	   SELECT @pUpdBy = wUpdBy FROM #sTmpResult WHERE ISNULL(wUpdBy,0) <> 0;
	    --2019-11-28,OP#32175, OP#34846 用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新，原本調用spa.DailyAgentAccountTypeUpDownV4計算升降級,現改爲spa.ImmediatelyAgentAccountTypeUpDownV4
		DECLARE 
			@sAgentCount		INT = 1, 
			@sLoopCount			INT, 
			@sAgentCodeIn		VARCHAR(14),
			@qSpParam			NVARCHAR(MAX),
			@qRowID				BIGINT,
			@qSpJson            NVARCHAR(MAX),
			@qRiD               BIGINT;

		SELECT @sLoopCount = COUNT(*) FROM #sUpDownAgentList sudal
		WHILE @sAgentCount <= @sLoopCount BEGIN
			SELECT @sAgentCodeIn = sudal.wAgentCodeIn ,
			       @qRiD = eati.RowID
			FROM #sUpDownAgentList sudal 
			INNER JOIN eAgentTypeImport eati ON eati.wAgentCodeIn = sudal.wAgentCodeIn
			WHERE  eati.wBatchNo = @sBatchNo AND sudal.RowNum = @sAgentCount
        --2019-12-02 OP#32175, OP#34846 更新調用 ImmediatelyAgentAccountTypeUpDownV4 Format 
			 SELECT @qSpJson = (
				SELECT pDate = NULL, TestModel = 0, UpdDataSource = 'spa.ProcessAgentTypeImport',
					   UpdDataAction = 'MANUAL_RECAL', UpdDataTableName = 'eAgentTypeImport', UpdDataTableRid = @qRiD,
					   --Remark = N'戶口身份批量管理',
					   Remark = N'因改變身份而更新了會籍級別', --OP#35351
					   SysRemark = CONCAT(N'#RF107 身份批量管理 Ref#', @qRiD) ,UpdBy = @pUpdBy,
					   ReturnResultSet = 'Y'
					   FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				);
		    SET @qSpParam = CONCAT('@pAgentList=''', @sAgentCodeIn,'''', ', @pJson=N''',@qSpJson,  '''');

		    --SET @qSpParam = '@pAgentList=''' + @sAgentCodeIn + '''' + 
						--	', @pJson=' +'''{"Data":NULL,'+
						--	'"TestModel":0,
						--	"UpdDataSource":"spa.ProcessAgentTypeImport",
						--	"UpdDataAction": "MANUAL_CHG_ACCT_TYPE",
						--	"UpdDataTableName":"eAgentTypeImport",
						--	"UpdDataTableRid":'+ CONVERT(VARCHAR(20), @vRowID)+N',
						--	"Remark":"會籍更新",
						--	"SysRemark":"會籍更新Ref#'+CONVERT(VARCHAR(20), @vRowID)+'",
						--	"UpdBy":'+CONVERT(VARCHAR(20), @pUpdBy)+',
						--	"ReturnResultSet":"Y"}''' 

			EXEC spa.GetRowId 10, 'eQueProcs', @qRowID OUTPUT
			INSERT INTO dbo.eQueProcs
			(
				RowID,
				wCompNo,
				wProcsType,
				wSpName,
				wSpParam,
				wStatus,
				wCrtDt,
				wCrtBy,
				wUpdDt,
				wUpdBy,
				wResponse,
				wPriority
			)
			VALUES
			( 
				@qRowID,	--RowId bigint
				10,	-- wCompNo - int
				'AccountTypeUpDown',	-- wProcsType - varchar(50)
				'spa.ImmediatelyAgentAccountTypeUpDownV4',	-- wSpName - varchar(50)
				@qSpParam,	--wSpParam - nvarchar(max)
				'O',	-- wStatus - varchar(1)
				SYSDATETIME(), -- wCrtDt - datetime2(7)
				1000000000, -- wCrtBy - bigint
				SYSDATETIME(), -- wUpdDt - datetime2(7)
				1000000000, -- wUpdBy - bigint
				N'', -- wResponse - nvarchar(max)
				5 -- wPriority - int
			)

			SET @sAgentCount = @sAgentCount + 1
		END

		  SELECT TOP 1
			 eati.wAgentCodeIn,
			 eati.wAgentCode_Old,
			 eati.wCName,
			 eati.wAgentType_Org,
			 eati.wAgentType_New,
			 eati.wUpdDt,
			 eati.wUpdBy,
			 eati.wBatchNo,
			 'Y' AS wIsUnique,
			 'Y' AS wIsMatchAgentCode_Old,
			 'Y' AS wIsMatchDBRecord,
			 'Y' AS wIsValid
		  FROM dbo.eAgentTypeImport AS eati
		  WHERE eati.wBatchNo = @sBatchNo;
		  

	   END;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;
    END TRY
    BEGIN CATCH
	   DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage NVARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  NVARCHAR(4000);

	   SELECT
		  @sErrorNum = ERROR_NUMBER(),
		  @sCatchErrorMessage = ERROR_MESSAGE(),
		  @xstate = XACT_STATE(),
		  @sProcedureName = OBJECT_NAME(@@PROCID);

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;

	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	   IF @sBeginTranCount = 0
		 AND (   @xstate = 1
			    OR @xstate = -1
			)
	   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;

	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sys.sp_xml_removedocument @sDocHandle;
    IF OBJECT_ID('tempdb..#sPATIDataSet') IS NOT NULL
	   DROP TABLE #sPATIDataSet;
    IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
	   DROP TABLE #sTmpResult;
	IF OBJECT_ID('tempdb..#sUpDownAgentList') IS NOT NULL
	   DROP TABLE #sUpDownAgentList
END;





GO
