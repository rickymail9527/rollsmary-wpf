SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetSMSRelateData](
	/*
		@pSMSRID 和 @pSMSType  只需要傳一個就可以了，如果傳了@pSMSType就是拿最後一條發的記錄

		EXEC [test].[GetSMSRelateData] 0,'SMS_SCMV3_TELEBET_CHANGE_ZONE'
		EXEC [test].[GetSMSRelateData] 10000000037339,''
	*/
	@pSMSRID BIGINT,--eSMS的RowID
	@pSMSType VARCHAR(50) --eSMS的wType
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sSMSRID BIGINT

	IF @pSMSRID > 0
	BEGIN
		SET @sSMSRID = @pSMSRID
	END
	ELSE
	BEGIN
		--只查最後一條記錄
		SELECT TOP 1 @sSMSRID = RowID
		FROM dbo.eSMS 
		WHERE wType = @pSMSType
		ORDER BY wCurDateTime DESC
	END

	DECLARE @sSMSDtlTable TABLE(
		wSMSDtlRID BIGINT
	)

	INSERT INTO @sSMSDtlTable(wSMSDtlRID)
	SELECT RowID
	FROM dbo.eSMSDtl 
	WHERE wRefRowID = @sSMSRID

	SELECT 'eSMS' AS TableName,*
	FROM dbo.eSMS 
	WHERE RowID = @sSMSRID

	SELECT 'eSMSDtl' AS TableName,*
	FROM dbo.eSMSDtl 
	WHERE wRefRowID = @sSMSRID

	SELECT 'eSMSMessage' AS TableName,*
	FROM dbo.eSMSMessage 
	WHERE wRefRowID = @sSMSRID

	SELECT 'eAPILog' AS TableName,eal.*
	FROM RollsMary_Sync.dbo.eAPILog eal 
	INNER JOIN @sSMSDtlTable ssd  ON ssd.wSMSDtlRID = eal.wReferRID

	SELECT 'eAPILogDone' AS TableName,eald.*
	FROM RollsMary_Sync.dbo.eAPILogDone eald 
	INNER JOIN @sSMSDtlTable ssd  ON ssd.wSMSDtlRID = eald.wReferRID

END
GO
