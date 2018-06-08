SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiSet].[OP_SetOperateLocationGrp]
(
	/*
	版面:	營運場地組別記錄
	Remark:  用於SaveData		@SaveData   function
	*/

	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pGameSiteCode  VARCHAR(30) OUTPUT, 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200)  OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'mLookUp', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sType					VARCHAR(15),
		@sGameSiteCode			INT ,
		@sGameSiteSeqNo			SMALLINT ,
		@sDescr					NVARCHAR(1000)

		DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  mLookUp
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
			RowID bigint,  wType varchar (15),	wCode varchar (30),	wSeqNo smallint  , 	wTitle nvarchar (100),
			wDescr nvarchar (1000),	wActive char (1),	wUpdBy bigint   ,	wUpdDt datetime2  ,	wUserLineGrp nvarchar (20),	
			wParentCode varchar (15),	wCanEdit char (1),	wCanSelect char (1)
		)

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

	    IF @pActionType = 'I' BEGIN
			SELECT @sType = wType, @sDescr = wDescr FROM #sDataSet;

			SELECT 
				@sGameSiteCode = RIGHT('00000'+ CONVERT(VARCHAR(5), MAX(CAST(wCode AS INT))+1), 5), 
				@sGameSiteSeqNo = MAX(wSeqNo) + 1 
            FROM dbo.mLookUp 
			WHERE wType = @sType  
				--AND  wUserLineGrp = @pUserLineGrp

			-- MAIN Logic here, example here is inserting dataset to mLookUp
			INSERT INTO 
				[dbo].[mLookUp]( wType , wCode , wSeqNo , wTitle , wDescr , wActive , wUpdBy , wUpdDt , wUserLineGrp , wParentCode , wCanEdit , wCanSelect)
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('mLookUp','','N','N','N','') to get below string
				wType , ISNULL(@sGameSiteCode,1) ,ISNULL( @sGameSiteSeqNo,0) , wTitle , @sDescr , wActive , wUpdBy , wUpdDt , '' , wParentCode ,wCanEdit, wCanSelect
			FROM
				#sDataSet

			SET @pGameSiteCode = @sGameSiteCode;
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ct
	        SET
			wType = tmp.wType , wCode = tmp.wCode, wSeqNo = tmp.wSeqNo , wTitle =tmp.wTitle, wDescr = tmp.wDescr, wActive = tmp.wActive , wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt , wUserLineGrp = tmp.wUserLineGrp, wParentCode = tmp.wParentCode , wCanEdit = tmp.wCanEdit , wCanSelect = tmp.wCanSelect

	        FROM
	            [dbo].[mLookUp] ct 
	        INNER JOIN
	            #sDataSet tmp ON ct.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN

		IF ( SELECT COUNT(0) FROM dbo.eShiftUser WHERE wOperateLocationGrp IN (
					SELECT RowID FROM #sDataSet)) > 0 BEGIN 

			    SET @pErrCode = 1;
				RAISERROR ('已存在關聯的營運當值員工記錄,不能刪除!', 16, 1);
			END

			UPDATE [dbo].[mLookUp] SET wActive = 'T'  WHERE RowID IN (SELECT RowID FROM #sDataSet)

	  --      --DELETE [dbo].[mLookUp] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	  --      -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	  --      SET @pErrCode = 1;
			--RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END

		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSet

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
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
