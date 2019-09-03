SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[Sync_mAgent_To_mAgentAuthAccess]
/*
 Remark: Sync mAgent的數據到mAgentAuthAccess,數據量比較大
 exec [util].[Sync_mAgent_To_mAgentAuthAccess]

*/
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT;
	DECLARE @sCount INT;
	DECLARE @sXMLStr NVARCHAR(MAX),
			@sErrCode INT,
			@sErrMsg NVARCHAR(MAX)

	CREATE TABLE #sRtn (
		wAgentCodeIn VARCHAR(14),
		wAuTypeCode	VARCHAR(25),
		wValue	CHAR(1),
		wUpdBy	BIGINT,
		wUpdDt	DATETIME2(7)
	)

	DECLARE @sAuTypeCode TABLE(
		wAuTypeCode VARCHAR(25)
	)

	SET @sBeginTranCount = @@trancount;

	BEGIN TRY

	    --IF @sBeginTranCount = 0 BEGIN
	    --    BEGIN TRAN
	    --END

		INSERT INTO @sAuTypeCode (wAuTypeCode)
		VALUES  ('AU_COMM'),--取佣
				('AU_STORE'),--取存碼
				('AU_IOU'),--簽貸款
				('AU_FREE_CAR'),--免費車
				('AU_CHARGED_CAR'),--收費車
				('AU_PLACE_EXPENSE_CATE_F'),--場面食單
				('AU_SIGNTHE_BILL'),--餐廳簽單
				('AU_ROOM'),--房
				('AU_BOAT'),--船
				('AU_TICKET'),--機票
				('AU_FLIGHT'),--直升機
				('AU_SHOW_TICKET'),--門票
				('AU_CHECKIN_BOOKING'),--流動登機
				('AU_PRIVATE_PLANE_BOOKING'),--私人飛機
				('AU_VISA'),--簽證
				('AU_SHOPPING'),--購物
				('AU_YACHT'),--遊艇
				('AU_SUN_TRIP')--是否連續sun-trip

		;WITH cteAgentAuthAccess AS(
			SELECT wAgentCodeIn
			FROM dbo.mAgentAuthAccess
			GROUP BY wAgentCodeIn
		)
		INSERT INTO #sRtn
				(wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
		SELECT ma.wAgentCodeIn, atc.wAuTypeCode, 
			   CASE WHEN ma.wAuComm = 'Y' AND atc.wAuTypeCode = 'AU_COMM' THEN 'Y'
					WHEN ma.wAuExp = 'Y' AND atc.wAuTypeCode IN ('AU_FREE_CAR','AU_CHARGED_CAR','AU_PLACE_EXPENSE_CATE_F','AU_SIGNTHE_BILL') THEN 'Y'
					WHEN ma.wAuIOU = 'Y' AND atc.wAuTypeCode = 'AU_IOU' THEN 'Y'
					WHEN ma.wAuRoom = 'Y' AND atc.wAuTypeCode = 'AU_ROOM' THEN 'Y'
					WHEN ma.wAuStore = 'Y' AND atc.wAuTypeCode = 'AU_STORE' THEN 'Y'
					WHEN ma.wAuTicket = 'Y' AND atc.wAuTypeCode IN ('AU_BOAT','AU_TICKET','AU_FLIGHT','AU_SHOW_TICKET','AU_CHECKIN_BOOKING') THEN 'Y'
					WHEN ma.wAuShopping = 'Y' AND atc.wAuTypeCode = 'AU_SHOPPING' THEN 'Y'
				ELSE 'N' END, ma.wUpdBy, ma.wUpdDt
		FROM dbo.mAgent ma
		LEFT JOIN cteAgentAuthAccess aaa ON aaa.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN @sAuTypeCode atc ON 1 = 1
		WHERE ma.wType = 'AUTH' AND aaa.wAgentCodeIn IS NULL

		--wValue為T的不插入
		DELETE FROM #sRtn WHERE wValue = 'N'
	
		SELECT @sCount = COUNT(0) FROM #sRtn;

		PRINT(CONCAT('Start insert to mAgentAuthAccess:',@sCount))

		ALTER TABLE [dbo].[mAgentAuthAccess] DISABLE TRIGGER ALL

		SELECT @sXMLStr =
							(SELECT 0 AS RowID, wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt
								FROM #sRtn
								FOR XML RAW('Record'),ROOT('DataSet'));

		EXEC [spa].[SetAgentAuthAccess] @sXMLStr,0,0,'N',@sErrCode OUTPUT,@sErrMsg OUTPUT
		IF ISNULL(@sErrMsg,'') <> ''
		BEGIN
			RAISERROR(@sErrMsg,16,1);
		END

		ALTER TABLE [dbo].[mAgentAuthAccess] ENABLE TRIGGER ALL
		SELECT CONCAT('Sync Record Count: ',@sCount),'end',GETDATE();
		PRINT('End insert to mAgentAuthAccess')
		SELECT *  FROM #sRtn;


		--IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	 --       COMMIT
	 --   END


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


  --      IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
  --          ROLLBACK;
		--END

		PRINT('CATCH')
		PRINT(ERROR_MESSAGE());
		SELECT N'運行有Error' AS wTitle, ERROR_MESSAGE() AS wError

	END CATCH

	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL 
			DROP TABLE #sRtn


END
GO
