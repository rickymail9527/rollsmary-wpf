SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [eli].[spaExpTranInsert]
	@pReferId varchar(40),
	@pAgentCodeIn varchar(18),
	@pIsShared nvarchar(2), -- 'Y' = shared, 'N' = not shared
	@pEliteCodeIn nvarchar(18),	
	@pAmount NUMERIC(18,4),
	@pEliteUserName nvarchar(30),	
	@pRemark nvarchar(500),	
	@pErrMessage nvarchar(2000) output
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  
		
BEGIN TRY    
    DECLARE @vNow datetime = GETDATE()       
	DECLARE @vProc nvarchar(50) = '[eli].[spaExpTranInsert]'
	DECLARE @sRID bigint
	DECLARE @vCageCodeIn varchar(10)
	DECLARE @vCnt int
    
    DECLARE 
    	@sCompNo 		INT,
		@sPeriodCodeIn 	VARCHAR(20),
        @sDate			DATETIME,
        @sShift			VARCHAR(5)
        
    SELECT @sCompNo = case when @pIsShared = 'Y' then 60 else 10 end
	SELECT @sDate = wDate, @sShift = wShift FROM eCompShift WHERE wCompNo = @sCompNo AND @vNow BETWEEN wStartDateTime AND wENdDatetime
    SELECT @sPeriodCodeIn = wPeriodCodeIn FROM mSettlePeriod WHERE wCompNo = @sCompNo AND @vNow BETWEEN wStartDateTime AND wENdDatetime
    
    IF @sDate IS NULL BEGIN
    	SET @sDate = CONVERT(DATE, @vNow)
        SET @sShift = 1
    END
    
	SET @vCnt = 0

	IF @pReferId = null OR @pReferId = ''
	BEGIN 
		SET @pErrMessage = 'Invalid ReferId'
		return -1
	END		

	SELECT @vCnt = count(*) 
			FROM eExptran
			WHERE wReferId = @pReferId and wExpGroup = 'ELI'

	IF @vCnt > 0
	BEGIN 
		SET @pErrMessage = 'Duplicated ReferId'
		return -1
	END	

	SELECT  @vCageCodeIn = wCageCodeIn FROM [dbo].[mCage] WHERE wCompNo = @sCompNo
	         

            
    BEGIN TRANSACTION   
	
	-- INSERT
	--IF @pAction = 'I'
		--BEGIN		
	EXEC spaGetRowID 10, 'eExpTran', 1, @sRID output;
		
	INSERT INTO [dbo].[eExpTran] 
	(	RowID, 
		wReferId,
		wCompNo,
        wCageCodeIn,
		wAgentCodeIn,
        wEliteCodeIn,
        wPeriodCodeIn,
        wDate,
        wCurDateTime,
        wCurCode,
        wExpGroup,
		wExpTypeCode,
        wDeductType,            
        wAmount,
        wExpType,
        wRemark, 
        wUpdBy,          
        wUpdDt
	)
	VALUES
	(	@sRID,
		@pReferId,
		@sCompNo,
        @vCageCodeIn,
		@pAgentCodeIn,
		@pEliteCodeIn,
        @sPeriodCodeIn,
		@sDate,
		@vNow,
		'HKD',
		'ELI',
		'OTHER',
		'',
		@pAmount,
		'I',
		@pRemark,
        0,
		@vNow
	)
	--END                    
    
    -- UPDATE 
	--IF @pAction = 'U'
	--	BEGIN   
	--	UPDATE [dbo].[eExpTran] SET
	--		wEliteCodeIn = @pEliteCodeIn,
	--		wCustCName = @pCustCName,
	--		wAgentCodeIn = @pAgentCodeIn,
	--		wStatus = @pStatus
	--	WHERE RowID = @pRowID                
	--END

	--IF @pAction = 'D'
	--	BEGIN   
	--	UPDATE [dbo].[eExpTran] SET			
	--		wStatus = 'T'
	--	WHERE RowID = @pRowID                
	--END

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
