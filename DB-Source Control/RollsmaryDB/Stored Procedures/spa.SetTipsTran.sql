SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [spa].[SetTipsTran]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN

	/*
		declare @tmpTable TABLE (
	    	RowID		BIGINT
	    );

		declare @p3 xml
		set @p3=convert(xml,N'<DataSet><Record RowID="0" wRegion="HKG" wCompNo="0" wCageCodeIn="" wDate="2018-06-27 09:11:57.453334" wShift=" " wCurDateTime="2018-06-27 09:11:57.453334" wCrtBy="1000000262" wCurrCode_Org="MOP" wAmount_Org="5000" wPayMethod="CASH" wRemark_Org="小丁, 小強會到賬房存5000MOP" wRefNo="" wCurrCode="" wAmount="0" wRemark="" wUpdBy="1000000262" wUpdDt="2018-06-27 09:11:57.453334" wStatus="O"/></DataSet>')
		declare @pErrCode		INT = 0,
				@pErrMsg	NVARCHAR(200),
				@TipsTranRowID BIGINT = 0;
		insert into @tmpTable exec  [spa].[SetTipsTran] @p3,'I',@pErrCode,@pErrMsg

		select top 1 RowID from @tmpTable
		--select @TipsTranRowID
	*/
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eTipsTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@TipsTranRowID			BIGINT = 0;

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--SELECT * FROM @sReturnRowID srri return

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';

	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
			wRegion VARCHAR(10),
			wCompNo int,
			wCageCodeIn varchar(14),
			wDate date,
			wShift char(1),
			wCurDateTime datetime2(7),
			wCrtBy BIGINT, 
			wCurrCode_Org varchar(3),
			wAmount_Org numeric(18,4),
			wPayMethod varchar(15),
			wRemark_Org nvarchar(500),
			wRefNo varchar(30),
			wCurrCode varchar(3),
			wAmount numeric(18,4),
			wRemark nvarchar(500),
			wTranDateTime datetime2(7),
			wTranBy BIGINT,
			wUpdBy BIGINT,
			wUpdDt datetime2(7),
			wStatus char(1)   
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking

	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			--Validation
				--IF (ISNULL(@sAuthCheckCount, 0) + ISNULL(@sAgentCheckCount, 0) + ISNULL(@sXmlCheckCount, 0)) > 0
				--BEGIN
				--	SET @pErrCode = 1;
				--	RAISERROR (N'暱稱不能與[戶主]或[授權人] 其中一個名稱相同', 16, 1);
				--END

				--IF(@pActionType = 'U' AND (SELECT TOP 1 (CASE WHEN ISNULL(ma.wNationality,'') <> '' AND ISNULL(ds.wNationality,'') = '' THEN 'N' ELSE 'Y' END)
				--	FROM #sDataSet ds INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ds.wAgentCodeIn) = 'N') BEGIN
				--	SET @pErrCode = 1;
				--	RAISERROR (N'國籍不正確', 16, 1);
				--END
					
	        IF @pActionType = 'I' BEGIN

				--EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				EXEC spa.GetRowId null, @sThisTableName, @sRowID OUTPUT

				UPDATE #sDataSet SET RowID = @sRowID

				INSERT INTO dbo.eTipsTran 
				(	RowID ,
				   wRegion ,
				   wCompNo ,
				   wCageCodeIn ,
				   wDate ,
				   wShift ,
				   wCurDateTime ,
				   wCrtBy ,
				   wCurrCode_Org ,
				   wAmount_Org ,
				   wPayMethod ,
				   wRemark_Org ,
				   wRefNo ,
				   wCurrCode ,
				   wAmount ,
				   wRemark ,
				   wTranDateTime ,
				   wTranBy ,
				   wUpdBy ,
				   wUpdDt ,
				   wStatus)
				SELECT
					[RowID],
					[wRegion]
				  ,[wCompNo]
				  ,[wCageCodeIn]
				  ,[wDate]
				  ,[wShift]
				  ,[wCurDateTime]
				  ,[wCrtBy]
				  ,[wCurrCode_Org]
				  ,[wAmount_Org]
				  ,[wPayMethod] --mParam
				  ,[wRemark_Org]
				  ,[wRefNo]
				  ,[wCurrCode]
				  ,[wAmount]
				  ,[wRemark]
				  ,[wTranDateTime]
				  ,[wTranBy]
				  ,[wUpdBy]
				  ,[wUpdDt]
				  ,[wStatus]
				FROM #sDataSet


	        END
	        ELSE IF @pActionType = 'U' BEGIN
				UPDATE 
					tt
	            SET
			   	tt.[wRegion] = tmp.[wRegion],
				 tt.[wCompNo] = tmp.[wCompNo],
				  tt.[wCageCodeIn] = tmp.[wCageCodeIn],
				  tt.[wDate] = tmp.[wDate],
				  tt.[wShift] = tmp.[wShift],
				--  tt.[wCurDateTime] = tmp.[wCurDateTime],
				  tt.[wCrtBy] = tmp.[wCrtBy],
				  tt.[wCurrCode_Org] = tmp.[wCurrCode_Org],
				  tt.[wAmount_Org] = tmp.[wAmount_Org],
				  tt.[wPayMethod] = tmp.[wPayMethod], --mParam
				  tt.[wRemark_Org] = tmp.[wRemark_Org], 
				  tt.[wRefNo] = tmp.[wRefNo],
				  tt.[wCurrCode] = tmp.[wCurrCode],
				  tt.[wAmount] = tmp.[wAmount],
				  tt.[wRemark] = tmp.[wRemark],
				  tt.[wTranDateTime] = tmp.[wTranDateTime],
				  tt.[wTranBy] = tmp.[wTranBy],
				  tt.[wUpdBy] = tmp.[wUpdBy],
				  tt.[wUpdDt] = tmp.[wUpdDt],
				  tt.[wStatus] = tmp.[wStatus]
	            FROM
	            	[dbo].[eTipsTran] tt
	            INNER JOIN
	            	#sDataSet tmp ON tt.RowID = tmp.RowID
	        END

	        IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mAgent] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	           -- SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
				UPDATE 
					tt
	            SET
				  tt.[wStatus] = 'D' /*O = OPEN = 未存款, D = CANCEL = 已取消,C = CLOSE = 已存款*/
	            FROM
	            	[dbo].[eTipsTran] tt
	            INNER JOIN
	            	#sDataSet tmp ON tt.RowID = tmp.RowID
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
	  		EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH

	    EXEC sp_xml_removedocument @sDocHandle
	END


GO
