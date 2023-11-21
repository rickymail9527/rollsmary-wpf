SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[BindingOperateRefNo_OP_SysRetryProcess]
(
	/*
		版面: Retry轉碼卡綁定營運單
		Remark:							@ERollTranRecordInsertXML function
	*/
	@pRollTranDtlRID		BIGINT,
	@pOperateTranDtlRID		BIGINT,
	@pOperateTranRefNo		VARCHAR(20),
	@pUpdBy					BIGINT,
	@pRtnCode				INT = 0 OUTPUT,
	@pErrMessage			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0,
			@sRollTranNo VARCHAR(14),
		    @sOrgOperateRefNo VARCHAR(20),
			@sUpdDt DATETIME2 = dbo.fnUTC8Now(),
			@sCompNo INT = 10

	SET @sBeginTranCount = @@trancount;
	SELECT @pRtnCode = 0, @pErrMessage = '';

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		IF EXISTS(SELECT 1
				  FROM dbo.eRollTranDtlOperate ertdo
				  WHERE ertdo.wOperateTranRefNo = @pOperateTranRefNo AND
					    ertdo.wOperateTranDtlRID = @pOperateTranDtlRID AND
						ertdo.wReferRID <> @pRollTranDtlRID)
		BEGIN
			SET @pRtnCode = 1001
			SET @pErrMessage = N'Invalid Operate Ref#. 營運編號已綁定過, 不允許重覆綁定'
			RAISERROR (@pErrMessage, 11, 1)
		END

		SELECT @sRollTranNo = ertd.wTranNo
		FROM dbo.eRollTranDtl ertd
		WHERE ertd.RowID = @pRollTranDtlRID

		IF EXISTS(SELECT 1 
				  FROM dbo.eRollTranDtlOperate ertdo
				  WHERE ertdo.wTranNo = @sRollTranNo)
		BEGIN
			DELETE eRollTranDtlOperate 
			WHERE wTranNo = @sRollTranNo
		END

		INSERT INTO dbo.eRollTranDtlOperate
		(
		    wTranNo,
		    wReferRID,
		    wOperateTranRefNo,
		    wOperateTranDtlRID,
		    wUpdBy,
		    wUpdDt,
		    wArchive
		)
		VALUES
		(   @sRollTranNo,            -- wTranNo - varchar(14)
		    @pRollTranDtlRID,             -- wReferRID - bigint
		    @pOperateTranRefNo,            -- wOperateTranRefNo - varchar(20)
		    @pOperateTranDtlRID,             -- wOperateTranDtlRID - bigint
		    @pUpdBy,             -- wUpdBy - bigint
		    @sUpdDt, -- wUpdDt - datetime2(7)
		    'N'             -- wArchive - varchar(1)
		    )

		UPDATE dbo.eRollTran SET wRefNoOperate = @pOperateTranRefNo WHERE wTranNo = @sRollTranNo

		SET @pRtnCode = 0
		SET @pErrMessage = 'OK'
		---------------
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

		IF ISNULL(@pRtnCode, 0) = 0 BEGIN
			SET @pRtnCode = 999;
		END
		SET @pErrMessage = CONCAT(@pErrMessage, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

		IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @sCompNo, @sCompNo, @sProcedureName, @pErrMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#sVwRollTranDtl') IS NOT NULL
	DROP TABLE #sVwRollTranDtl

END


GO
