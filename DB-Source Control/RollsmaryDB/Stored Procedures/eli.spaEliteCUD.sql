SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [eli].[spaEliteCUD] 	
	@pRowID bigint,
	@pEliteCodeIn nvarchar(18),	
	@pCustCName nvarchar(30),
	@pCustEName nvarchar(40),
	@pNickName nvarchar(40),	
	@pAgentCodeIn varchar(18),
	@pStatus nvarchar(2),
	@pAction nvarchar(2), -- 'I' = insert, 'U' = update, 'D' = delete
	@pErrMessage nvarchar(2000) output
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  
		
BEGIN TRY    
    DECLARE @vNow datetime = GETDATE()       
	DECLARE @vProc nvarchar(50) = '[eli].[spaEliteCUD]'
	Declare @sRID bigint

	IF @pRowID = null OR @pRowID = ''
	BEGIN 
		SET @pErrMessage = 'Invalid RowID'
		return -1
	END		
	         
    BEGIN TRANSACTION   
	
	-- INSERT
	IF @pAction = 'I'
		BEGIN		
		EXEC spaGetRowID 10, 'mCustomer', 1, @sRID output;

		INSERT INTO [dbo].[mCustomer] 
		(	RowID, wCompNo, wCageCodeIn, wAgentCodeIn
			, wCustCName, wCustEName, wNickName
			, wFeatureRemark, wLikeRemark, wStatus
			, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn
		)
		VALUES
		(	@sRID, 0, '', @pAgentCodeIn
			, @pCustCName, @pCustEName, @pNickName
			, '', '', 'A'
			, 'CUST', '', @vNow, '', @pEliteCodeIn)
	END                    
    
    -- UPDATE 
	IF @pAction = 'U'
		BEGIN   
		UPDATE [dbo].[mCustomer] SET
			wEliteCodeIn = @pEliteCodeIn,
			wCustCName = @pCustCName,
			wAgentCodeIn = @pAgentCodeIn,
			wStatus = @pStatus
		WHERE RowID = @pRowID                
	END

	IF @pAction = 'D'
		BEGIN   
		UPDATE [dbo].[mCustomer] SET			
			wStatus = 'T'
		WHERE RowID = @pRowID                
	END

    COMMIT
        
    SET @pErrMessage = 'OK'
    
    RETURN 0
        
END TRY
BEGIN CATCH
    IF @@trancount <> 0 ROLLBACK TRAN            
    set @pErrMessage = error_message()
    RETURN -1
END CATCH
--ENDREGION




GO
