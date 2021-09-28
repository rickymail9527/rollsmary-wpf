SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	Rollex.Web\Services\Wcf.cs Process_AgentCard
*/
CREATE PROCEDURE [test].[Process_AgentCard]
	@pTxId					VARCHAR(14),
	@pCompNo				INT,
	@pCardNo				VARCHAR(50), 
	@pShopName				NVARCHAR(30),
	@pInternalTx			VARCHAR(2), 
	@pCardType				VARCHAR(2), 
	@pTxTime				DATETIME , 
	@pTxYear				CHAR(4), 
	@pTxMonth				CHAR(2), 
	@pTotalPrice			NUMERIC(18,4), 
	@pCompsumptionType		VARCHAR(2),  
	@pCurrCode				CHAR(3),
	@pMainCompNo			INT,
	@pErrCode				NVARCHAR(6) OUTPUT,
	@pMessage				NVARCHAR(200) OUTPUT,
	@pResponseCode			NVARCHAR(2) = '1' OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sEliteCodeIn		VARCHAR(18) = '',
			@sAgentCodeIn		VARCHAR(14) = '',
			@sAgentCardNum		INT,
			@sAgentCodeIn2		VARCHAR(14) = '',--存放mAgentCard中的wAgentCodeIn
			@sCageCodeIn		VARCHAR(14),
			@sDate				DATETIME = NULL,
			@sShift				CHAR(1), 
			@sPeriodCodeIn		VARCHAR(14),
			@sCardCodeIn		VARCHAR(14),
			@sXML				XML,
			@sErrCode			INT = 0,
			@sErrMsg			NVARCHAR(300)='';	
	--存放{ "29", "30", "31" }
	DECLARE @eliteCardType TABLE(
		wEliteCardType VARCHAR(2)
	)
	DECLARE @SpCusInfo TABLE(
		  [wEliteCodeIn]			NVARCHAR(20)
		  ,[wCardNum]				VARCHAR(64)
		  ,[wCName]					NVARCHAR(50)
		  ,[wEName]					NVARCHAR(50)
		  ,[wGender]				VARCHAR(2)
		  ,[wID]					NVARCHAR(25)
		  ,[wBirthDate]				DATETIME
		  ,[wCountryCd]				CHAR(3)
		  ,[wEmail]					NVARCHAR(64)
		  ,[wPhone]					VARCHAR(50)
		  ,[wCompTel]				VARCHAR(50)
		  ,[wCardType]				VARCHAR(10)
		  ,[wStatus]				VARCHAR(10)
		  ,[wCardStatus]			VARCHAR(10)	
		  ,[wMarkerGranted]			DECIMAL(18,2)
		  ,[wCreditGrantedShare]	DECIMAL(18,2)
		  ,[wCreditGrantedNonShare]	DECIMAL(18,2)
		  ,[wPointShare]			DECIMAL(38,2)
		  ,[wPointNonShare]			DECIMAL(18,2)
		  ,[wAgentCodeIn]			NVARCHAR(18)
	)
	DECLARE @TempCusInfo TABLE(
		  [wEliteCodeIn]			NVARCHAR(20)
		  ,[wCardNum]				VARCHAR(64)
		  ,[wCName]					NVARCHAR(50)
		  ,[wEName]					NVARCHAR(50)
		  ,[wGender]				VARCHAR(2)
		  ,[wID]					NVARCHAR(25)
		  ,[wBirthDate]				DATETIME
		  ,[wCountryCd]				CHAR(3)
		  ,[wEmail]					NVARCHAR(64)
		  ,[wPhone]					VARCHAR(50)
		  ,[wCompTel]				VARCHAR(50)
		  ,[wCardType]				VARCHAR(10)
		  ,[wStatus]				VARCHAR(10)
		  ,[wCardStatus]			VARCHAR(10)	
		  ,[wMarkerGranted]			DECIMAL(18,2)
		  ,[wCreditGrantedShare]	DECIMAL(18,2)
		  ,[wCreditGrantedNonShare]	DECIMAL(18,2)
		  ,[wPointShare]			DECIMAL(38,2)
		  ,[wPointNonShare]			DECIMAL(18,2)
		  ,[wAgentCodeIn]			NVARCHAR(18)
	)
	DECLARE @TempExpTran TABLE(
		wCompNo			INT,
		wCageCodeIn		VARCHAR(14),
		wCardCodeIn		VARCHAR(14),
		wEliteCodeIn	VARCHAR(18),
		wDate			DATE,
		wCurDateTime	DATETIME2,
		wCurrCode		CHAR(3),
		wExpGroup		VARCHAR(10),
		wDeductType     VARCHAR(2),
		wTranNo			VARCHAR(14),
		wShift			CHAR(1),
		wPeriodCodeIn	VARCHAR(14),
		wAgentCodeIn	VARCHAR(14),
		wShopName		NVARCHAR(30),
		wAmount			NUMERIC(18,4),
		wExpType		VARCHAR(2),
		wRemark			NVARCHAR(500),
		wIsAdj			CHAR(1),
		wUpdBy			BIGINT,
		wUpdDt			DATETIME2
	)
	--初始化@eliteCardType
	INSERT INTO @eliteCardType VALUES ('29')
	INSERT INTO @eliteCardType VALUES ('30')
	INSERT INTO @eliteCardType VALUES ('31')

	IF	ISNULL(@pCurrCode,'') = ''
		SET @pCurrCode = 'HKD' 
	
	IF	ISNULL(@pCardNo,'') = ''
		SELECT @pResponseCode = '0',@pErrCode = '1001',@pMessage = 'Agent Card Number Not Provided'
	
	ELSE IF (SELECT COUNT(*) FROM [dbo].[mCompany] WHERE wCompNo = @pCompNo) = 0
		SELECT @pResponseCode = '0',@pErrCode = '1002',@pMessage = 'Company Not Provided'
	
	ELSE IF (SELECT COUNT(*) FROM [dbo].[mCompany] WHERE wCompNo = @pCompNo AND wCurrCodeAvailable LIKE '%' + @pCurrCode +'%') = 0
		SELECT @pResponseCode = '0',@pErrCode = '1009',@pMessage = 'Currency Not Provided'	
	ELSE
	BEGIN
		IF (SELECT COUNT(*) FROM [dbo].[mAgentCard] WHERE wCardNo = @pCardNo AND wStatus = 'A') =0
			SELECT @pResponseCode = '0',@pErrCode = '1003',@pMessage = 'Card Not Found' 
		ELSE
			BEGIN	
				SELECT @sAgentCardNum = COUNT(*)  FROM [dbo].[mAgentCard] WHERE wCardNo = @pCardNo AND wStatus = 'A'
				SELECT @sAgentCodeIn2 = wAgentCodeIn  FROM [dbo].[mAgentCard] WHERE wCardNo = @pCardNo AND wStatus = 'A'

				IF (SELECT COUNT(*) FROM [dbo].[eCompShift] WHERE wCompNo = @pCompNo AND wStartDateTime <= @pTxTime AND @pTxTime < ISNULL(wEndDateTime,GETDATE())) = 0
					SELECT @pResponseCode = '0',@pErrCode = '1005',@pMessage = 'Time of expense has no company shift record' 

				ELSE IF (SELECT COUNT(*) FROM [dbo].[mSettlePeriod] WHERE wCompNo = @pCompNo AND wYear = @pTxYear AND wMonth = @pTxMonth) = 0
					SELECT @pResponseCode = '0',@pErrCode = '1006',@pMessage = 'No Settlement period found' 

				ELSE IF (SELECT COUNT(*) FROM @eliteCardType WHERE wEliteCardType = @pCardType) = 0 AND @sAgentCardNum = 0
					SELECT @pResponseCode = '0',@pErrCode = '1007',@pMessage = 'Card number not exists' 

				ELSE IF (SELECT COUNT(*) FROM @eliteCardType WHERE wEliteCardType = @pCardType) > 0
				BEGIN

					INSERT INTO @SpCusInfo 
					EXEC [spq].[GetEliteCustInfo] ''	,@pCardNo,'','','','',''
					UPDATE @SpCusInfo 
						SET wCardNum = ISNULL(wCardNum,''),wEliteCodeIn = ISNULL(wEliteCodeIn,'')

					INSERT INTO @TempCusInfo 
					SELECT * FROM @SpCusInfo 
					WHERE wStatus = 'ACTIVE' AND 
						wCardStatus = 'ACTIVE'

					IF (SELECT COUNT(*) FROM @TempCusInfo ) = 0
						SELECT @pResponseCode = '0',@pErrCode = '1008',@pMessage = 'Invalid Elite Card No.' 
					ELSE
						SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn,@sEliteCodeIn = wEliteCodeIn FROM @TempCusInfo 
				END
				IF	@pResponseCode = '1'
				BEGIN
					IF ISNULL(@sAgentCodeIn,'') = ''
						SET @sAgentCodeIn = @sAgentCodeIn2
					SELECT TOP 1 @sCageCodeIn = wCageCodeIn,@sDate = wDate,@sShift = wShift 
					FROM  [dbo].[eCompShift]
					 WHERE wCompNO = @pCompNo AND
							wStartDateTime <= @pTxTime AND
							@pTxTime <= ISNULL(wEndDateTime,GETDATE())

					SELECT TOP 1 @sPeriodCodeIn = wPeriodCodeIn
					FROM [dbo].[mSettlePeriod]
					WHERE	wCompNo = @pCompNo AND
							wYear = @pTxYear AND
							wMonth = @pTxMonth

					SELECT TOP 1 @sCardCodeIn = wCardCodeIn
					FROM [dbo].[mAgentCard]
					WHERE	wCardNo = @pCardNo AND
							wStatus= 'A'

					INSERT INTO @TempExpTran 
						(wCompNo, wCageCodeIn, wCardCodeIn, wEliteCodeIn, wDate, wCurDateTime, wCurrCode, wExpGroup, 
							wDeductType, wTranNo, wShift, wPeriodCodeIn, wAgentCodeIn, wShopName, wAmount, wExpType, wRemark, wIsAdj, wUpdBy, wUpdDt)
					Select @pCompNo, @sCageCodeIn, @sCardCodeIn, @sEliteCodeIn, ISNULL(@sDate,CAST(@pTxTime AS DATE)), GETDATE(),
						@pCurrCode,'UO', (CASE WHEN @pCompsumptionType = '8' OR @pCompsumptionType = '5' THEN 'X' ELSE 'DC' END) as wDeductType,
						@pTxId, @sShift, @sPeriodCodeIn, @sAgentCodeIn,
						(CASE WHEN LEN(@pShopName) > 30 THEN SUBSTRING(@pShopName,1,30) ELSE @pShopName END) as wShopName,
						@pTotalPrice, (CASE WHEN @pInternalTx = '1' THEN 'I' ELSE 'E' END) as wExpType,
						(CASE WHEN @pCompsumptionType = '8' OR @pCompsumptionType = '5' THEN N'此消費不需要扣食額('+CAST(@pTotalPrice AS NVARCHAR(50))+')' ELSE '' END) as wRemark,
						'N', 0, GETDATE()						

					SELECT @sXML = 
					(SELECT * FROM @TempExpTran 
					ROW FOR XML RAW('Record'),ROOT('DataSet'))
					--執行添加操作
					EXEC [test].[SetExpTran] @sXML,'I',@pMainCompNo,'',@sErrCode OUTPUT ,@sErrMsg OUTPUT

					SET @pResponseCode = '1'
					SET @pTxId = '1'
				END
			END	
	END
	RETURN 1
END
GO
