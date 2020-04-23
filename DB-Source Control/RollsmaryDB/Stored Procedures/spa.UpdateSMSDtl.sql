SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[UpdateSMSDtl]
(
	/*
		Select * from eSMSDtl Where RowID=1002770853
		-------------------------------------------
		Declare @sRtn int, @sErrMsg nvarchar(2000)
		exec spa.UpdateSMSDtl 1002770853, 'O', null, @sRtn output, @sErrMsg output; 
		Select @sRtn, @sErrMsg;
	*/
	@pSMSDtlRID		bigint,
	@pStatus		varchar(2),
	@pTranID		varchar(1000),
	@pRtnCode		int = 0 output,
    @pErrMessage	nvarchar(2000) = '' Output
)
AS
SET NOCOUNT ON 
SET XACT_ABORT ON  
BEGIN	
	Declare @sDefaultMainCompNo int
	Declare @sProc varchar(20) = 'UpdateSMSDtl'
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')		

	BEGIN TRY
    	BEGIN transaction updDtl;		
		IF (@pSMSDtlRID is not null) BEGIN
			Update eSMSDtl set wStatus = @pStatus, wTranID = @pTranID Where RowID = @pSMSDtlRID
		END
		-----
		SET @pRtnCode = 1
		SET @pErrMessage = ''
		COMMIT
		RETURN 0
	END TRY

	BEGIN CATCH
		DECLARE @error int, @message nvarchar(4000), @xstate int;
		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();

		IF @xstate = -1 BEGIN
			ROLLBACK;
		END
		SET @pErrMessage = @error;
		SET @pRtnCode = -1
	
		--- Write Error Log
		declare @vLogInfo nvarchar(max), @vErrRowNo bigint
		set @vLogInfo = '<pSMSDtlRID:' + fns.ToString(@pSMSDtlRID) + '>'  + 
						'<pStatus:' + fns.ToString(@pStatus) +'>' +
						'<pTranID:' + fns.ToString(@pTranID) +'>'
		
		exec spa.WriteErrorLog @sDefaultMainCompNo, @sDefaultMainCompNo, @sProc, @vLogInfo, @pRtnCode output
	
		RETURN -1
	END CATCH
END




GO
