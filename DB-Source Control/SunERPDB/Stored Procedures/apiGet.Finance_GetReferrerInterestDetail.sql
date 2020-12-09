SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[Finance_GetReferrerInterestDetail]
(
  
	/*
		Finance App
		30.2 Get Referrer Interest Detail 推薦人戶口概況-戶口回贈

		EXEC [apiGet].[Finance_GetReferrerInterestDetail] '10000000015857'
	*/

	  @pReferrerID VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sRtnLst AS TABLE
	( 
		TotalInterestHKDCurMth		NUMERIC(18, 4),
		TotalInterestHKDLastMth		NUMERIC(18, 4),
		AgentCode_Display			NVARCHAR(30),
		AgentCodeIn					VARCHAR(14),
		CName						NVARCHAR(50),
		CurrCode					VARCHAR(3),
		InterestCurMth			NUMERIC(18, 4),
		InterestLastMth			NUMERIC(18, 4)

	);

	--FOR DBML 
	--Select * from @sRtnLst
	--RETURN
	
	DECLARE @sTotalInterestHKDCurMth NUMERIC(18, 4),
			@sTotalInterestHKDLastMth NUMERIC(18, 4);
	--------------------------------------------------


	SET @sTotalInterestHKDCurMth = 110000;
	SET @sTotalInterestHKDLastMth = 140000;


	--------------------------------------------------



	INSERT INTO @sRtnLst
	 (
		TotalInterestHKDCurMth,
		TotalInterestHKDLastMth,
		AgentCode_Display,
		AgentCodeIn,
		CName,
		CurrCode,
		InterestCurMth,
		InterestLastMth
	) 
	VALUES 
	(@sTotalInterestHKDCurMth, @sTotalInterestHKDLastMth, N'(AAB) 001組 092601', '100000010185', N'AA092601', 'HKD', 13215, 2423666),
	(@sTotalInterestHKDCurMth, @sTotalInterestHKDLastMth, N'(AAB) 001組 3424', '1000000101453', N'陳授口', 'HKD', 1234234, 424211),
	(@sTotalInterestHKDCurMth, @sTotalInterestHKDLastMth, N'(AAB) 001組 23423', '100000010454', N'陳姓口', 'HKD', 1234234, 12400),
	(@sTotalInterestHKDCurMth, @sTotalInterestHKDLastMth, N'(AAB) 001組 435435', '100000010345', N'AU2118', 'KWD', 234234, 4234234),
	(@sTotalInterestHKDCurMth, @sTotalInterestHKDLastMth, N'(AAB) 001組 2423', '1000000103545', N'AU2682', 'CNY', 34234, 234234),
	(@sTotalInterestHKDCurMth, @sTotalInterestHKDLastMth, N'(AAB) 001組 546546', '10000000010545', N'韓國7', 'CNY', 56324, 34543543),
	(@sTotalInterestHKDCurMth, @sTotalInterestHKDLastMth, N'(AAB) 001組 234243', '10000000010345', N'分紅3', 'CNY', 5435234, 23423423)


	SELECT * FROM @sRtnLst



END






GO
