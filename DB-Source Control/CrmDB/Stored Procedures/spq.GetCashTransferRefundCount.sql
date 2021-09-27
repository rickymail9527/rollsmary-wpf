SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashTransferRefundCount] 
    (
	  @pStatusKeys VARCHAR(50)
    )
AS
    BEGIN
        SET NOCOUNT ON;
	DECLARE @sStatusKeys VARCHAR(50)
	SET @sStatusKeys = ISNULL(@pStatusKeys, '')
	DECLARE @selectedStatuses TABLE(
		wStatus CHAR(1)
	)
	IF @sStatusKeys <> ''
	BEGIN
	INSERT INTO
		@selectedStatuses
	SELECT item FROM dbo.fnSplit(@sStatusKeys,'|') WHERE item <> ''
	END
		
		
	SELECT  
		COUNT(1) AS Total
	FROM    dbo.eCashTransferRefund ctf
	LEFT JOIN @selectedStatuses ss
	ON ctf.wStatus = ss.wStatus
	WHERE
		@sStatusKeys = '' OR ss.wStatus IS NOT NULL
    END;






GO
