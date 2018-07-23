SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [uoa].[spqGetEliUoEliteMemberSummary] 
(
		@pEliteCodeIn VARCHAR(20)
)
AS
BEGIN
	Declare @sDefaultMainCompNo int
	DECLARE @dStartDateTime DATETIME
	DECLARE @dEndDateTime DATETIME	

	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, '')

	SELECT @dStartDateTime = wStartDateTime
		,@dEndDateTime = wEndDateTime
	FROM mSettlePeriod
	WHERE wCompNo = @sDefaultMainCompNo
		AND wyear + wMonth = CONVERT(VARCHAR, year(GETDATE())) + CONVERT(VARCHAR, MONTH(GETDATE()))

	DECLARE @temptable TABLE (
		wEliteCodeIn NVARCHAR(20)
		,wCardNum DECIMAL(18, 2)
		,wCName NVARCHAR(20)
		,wEName NVARCHAR(20)
		,wGender NVARCHAR(20)
		,wID NVARCHAR(20)
		,wBirthDate DATETIME
		,wCountryCd NVARCHAR(20)
		,wEmail NVARCHAR(20)
		,wPhone NVARCHAR(20)
		,wCompTel NVARCHAR(20)
		,wCardType NVARCHAR(20)
		,wStatus NVARCHAR(20)
		,wCardStatus NVARCHAR(20)
		,wMarkerGranted DECIMAL(18, 2)
		,wCreditGrantedShare DECIMAL(18, 2)
		,wCreditGrantedNonShare DECIMAL(18, 2)
		,wPointShare DECIMAL(18, 2)
		,wPointNonShare DECIMAL(18, 2)
		)

	INSERT INTO @temptable (
		wEliteCodeIn
		,wCardNum
		,wCName
		,wEName
		,wGender
		,wID
		,wBirthDate
		,wCountryCd
		,wEmail
		,wPhone
		,wCompTel
		,wCardType
		,wStatus
		,wCardStatus
		,wMarkerGranted
		,wCreditGrantedShare
		,wCreditGrantedNonShare
		,wPointShare
		,wPointNonShare
		)
	EXEC eli.spqGetEliteCustInfo @pEliteCodeIn,'','','','','',''

	DECLARE @sPtemptable TABLE (
		wEliteCodeIn NVARCHAR(64)
		,wRemainPointShare DECIMAL(18, 2)
		,wRemainPointNonShare DECIMAL(18, 2)
		,wCreditGrantedShare DECIMAL(18, 2)
		,wCreditGrantedNonShare DECIMAL(18, 2)
		)

	INSERT INTO @sPtemptable (
		wEliteCodeIn
		,wRemainPointShare
		,wRemainPointNonShare
		,wCreditGrantedShare
		,wCreditGrantedNonShare
		)
	EXEC eliteCard.dbo.[spqElitePointInfoByMonth] @pEliteCodeIn = @pEliteCodeIn
		,@pStartDateTime = @dStartDateTime
		,@pEndDateTime = @dEndDateTime
		,@pMsg = OUTPUT

	--select * from @sPtemptable
	--select * from @temptable
	SELECT s.wEliteCodeIn AS wEliteCodeIn
		,sum(t.wMarkerGranted) AS iouCreditAmount
		,sum(wAmountHKD - wTotSetAmtHKD) AS personalIou
		,sum(s.wCreditGrantedShare) AS wCreditGrantedShare
		,sum(s.wCreditGrantedNonShare) AS wCreditGrantedNonShare
		,sum(s.wRemainPointNonShare) AS wRemainPointNonShare
		,sum(s.wRemainPointShare) AS wRemainPointShare
	FROM dbo.eIOUTran AS e
	INNER JOIN @sPtemptable AS s ON e.wEliteCodeIn = s.wEliteCodeIn
	INNER JOIN @temptable AS t ON e.wEliteCodeIn = t.wEliteCodeIn
	WHERE isnull(e.wEliteCodeIn, @pEliteCodeIn) != ''
		AND e.wTranType LIKE '%O%'
		AND e.wStatus = 'O'
	GROUP BY s.wEliteCodeIn
	HAVING s.wEliteCodeIn IS NOT NULL
END
GO
