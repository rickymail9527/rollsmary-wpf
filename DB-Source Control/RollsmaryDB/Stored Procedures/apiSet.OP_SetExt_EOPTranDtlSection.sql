SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****1- eOPTranDtlSection ****/
CREATE PROCEDURE [apiSet].[OP_SetExt_EOPTranDtlSection]
(    
	/*
	  2019-11-18_11:36:32 OP#35207 opt.eOPTranDtlSection 加上wGameSite 的column
	*/
	@pXML		    XML,
	@pMainCompNo	INT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eOPTranDtlSection', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT

	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eOPTranDtlSection
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wRefNo varchar(20),wSeqNo int,wSectionNo int,wCompNo int,
	                wCageCodeIn varchar(14),wDate date,wShift char(1),wPeriodCodeIn varchar(14),wAgentCodeIn varchar(14),
	                wIntroducer varchar(14),wRollTranNo VARCHAR(14),wMutiplyPercentage numeric(18, 4),wCommType VARCHAR(5),
					wStatusPlace VARCHAR(5),wStatusOperate varchar(5),wCapital numeric(18, 4),wCapitalCurrCode varchar(3),
	                wCapitalFxRate numeric(12, 6),wCapitalFxRateDiv numeric(12, 6),wCustAmount numeric(18, 4),wCustCurrCode varchar(3),
					wCustFxRate numeric(12, 6),wCustFxRateDiv numeric(12, 6),wAmount NUMERIC(18,4),wRolling numeric(18, 4),
					wWinLoss numeric(18, 4),wImportRid bigint,wSettleCurrCode varchar(3),wSettleAmount numeric(18, 4),wGameSite varchar(30)
	)

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END 

		--這裡先更新再插入數據的原因是:如果先插入再更新會多update一次
		UPDATE 
			otds
	    SET
	        -- Can use dbo.fnGetAllFieldNameInTable('eOPTranDtlSection','','N','N','Y','tmp') to get below string
				wRefNo = tmp.wRefNo,wSeqNo = tmp.wSeqNo,wSectionNo = tmp.wSectionNo,wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,
	            wDate = tmp.wDate,wShift = tmp.wShift,wPeriodCodeIn = tmp.wPeriodCodeIn,wAgentCodeIn = tmp.wAgentCodeIn,wIntroducer = tmp.wIntroducer,
				otds.wRollTranNo = tmp.wRollTranNo,wMutiplyPercentage = tmp.wMutiplyPercentage,wCommType = tmp.wCommType,wStatusPlace = tmp.wStatusPlace,
				wStatusOperate = tmp.wStatusOperate,wCapital = tmp.wCapital,wCapitalCurrCode = tmp.wCapitalCurrCode,wCapitalFxRate = tmp.wCapitalFxRate,
	            wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,wCustAmount = tmp.wCustAmount,wCustCurrCode = tmp.wCustCurrCode,wCustFxRate = tmp.wCustFxRate,
				wCustFxRateDiv = tmp.wCustFxRateDiv,wAmount=tmp.wAmount,wRolling = tmp.wRolling,wWinLoss = tmp.wWinLoss,wImportRid = tmp.wImportRid,
				wSettleCurrCode = tmp.wSettleCurrCode, wSettleAmount = tmp.wSettleAmount, wGameSite = tmp.wGameSite
	    FROM
	        [opt].[eOPTranDtlSection] otds 
	    INNER JOIN
	        #sDataSet tmp ON otds.wImportRid = tmp.wImportRid      

		-- MAIN Logic here, example here is inserting dataset to eOPTranDtlSection
		INSERT INTO 
			[opt].[eOPTranDtlSection](wRefNo,wSeqNo,wSectionNo,wCompNo,
	            wCageCodeIn,wDate,wShift,wPeriodCodeIn,wAgentCodeIn,
	            wIntroducer,wRollTranNo,wMutiplyPercentage,wCommType,wStatusPlace,wStatusOperate,wCapital,wCapitalCurrCode,
	            wCapitalFxRate,wCapitalFxRateDiv,wCustAmount,wCustCurrCode,wCustFxRate,
	            wCustFxRateDiv,wAmount,wRolling,wWinLoss,wImportRid,wSettleCurrCode,wSettleAmount,wGameSite)
		SELECT
	        -- Can use dbo.fnGetAllFieldNameInTable('eOPTranDtlSection','','N','N','N','') to get below string
				ds.wRefNo,ds.wSeqNo,ds.wSectionNo,ds.wCompNo,
	            ds.wCageCodeIn,ds.wDate,ds.wShift,ds.wPeriodCodeIn,ds.wAgentCodeIn,
	            ds.wIntroducer,ds.wRollTranNo,ds.wMutiplyPercentage,ds.wCommType,ds.wStatusPlace,ds.wStatusOperate,ds.wCapital,ds.wCapitalCurrCode,
	            ds.wCapitalFxRate,ds.wCapitalFxRateDiv,ds.wCustAmount,ds.wCustCurrCode,ds.wCustFxRate,
	            ds.wCustFxRateDiv,ds.wAmount,ds.wRolling,ds.wWinLoss,ds.wImportRid,ds.wSettleCurrCode,ds.wSettleAmount,ds.wGameSite
		FROM #sDataSet ds
		LEFT JOIN [opt].[eOPTranDtlSection] otds ON otds.wImportRid = ds.wImportRid
		WHERE otds.wImportRid IS NULL

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage VARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog VARCHAR(4000)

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
