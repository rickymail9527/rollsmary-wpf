CREATE PROCEDURE [dbo].[ResendSMS] (
	@pDateFrom			AS DATETIME2,
	@pDateTo			AS DATETIME2,
	@pResendFailOnly	AS BIT = 1,
	@pExec				AS BIT = 0
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
		apid.*
	FROM 
		[RollexToMary_Sync].dbo.eAPILogDone apid 
	LEFT JOIN
		ROllex.dbo.esmsdtl s ON apid.wReferRID = s.RowID
	WHERE
		(@pResendFailOnly = 0 OR (s.wTranID IS NULL AND s.wTel IS NOT NULL))
	AND
		wApiName = 'sms' 
	AND 
		apid.wCurDateTime BETWEEN  @pDateFrom AND @pDateTo

	IF @pExec = 1 BEGIN
		INSERT INTO [dbo].[eAPILog]
           ([RowID]
           ,[wCurDateTime]
           ,[wApiName]
           ,[wQueryStr]
           ,[wPostData]
           ,[wTranType]
           ,[wSrc]
           ,[wResponse]
           ,[wFailCnt]
           ,[wReferRID]
           ,[wStatus]
           ,[wUpdDt]
           ,[wActionDt]
		   ,wType)
		SELECT 
			apid.RowID, apid.wCurDateTime, apid.wApiName, apid.wQueryStr, apid.wPostData, apid.wTranType, 
			apid.wSrc, apid.wResponse, 0, apid.wReferRID, 'O', apid.wUpdDt, NULL, wType
		FROM 
			Rollex_Live_Sync.dbo.eAPILogDone apid 
		LEFT JOIN
			ROllex.dbo.esmsdtl s ON apid.wReferRID = s.RowID
		WHERE
			(@pResendFailOnly = 0 OR (s.wTranID IS NULL AND s.wTel IS NOT NULL))
		AND
			wApiName = 'sms' 
		AND 
			apid.wCurDateTime BETWEEN  @pDateFrom AND @pDateTo
	END
END