SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetAccTypeSyncMthEndAccountTypeV4]
(
/*取得現時會籍Sync過去一熊API 的mthend_account_type_code
如果同會籍就拿現時會籍，如果不同會籍就拿當月一開始的身份,如果有null情況存在，則股東戶口為S01,不是股東戶口為N01
DECLARE @pAgentCodeIn VARCHAR(14) = '1000026847'
SELECT 'eAPILogDone',* FROM RollsMary_Sync.dbo.eAPILogDone api WHERE api.wApiName = 'SUNAppAgent'	AND api.wReferRID = @pAgentCodeIn ORDER BY api.wCurDateTime DESC;

select [dbo].[fnGetAccTypeSyncMthEndAccountTypeV4] ('1000071904')
*/
	@pAgentCodeIn VARCHAR(14)
)
RETURNS VARCHAR(10)
AS 
BEGIN
	DECLARE @sAgent_MthEnd_AccountTypeCode VARCHAR(10), --return
			@sAgentMthEndAccountType VARCHAR(10),
			@sAgent_AccountType  VARCHAR(10),
			@sSnapShotAccountType VARCHAR(10),
			@sLastUpdateAccountType VARCHAR(10),
			@sMainCompNo INT = 10,
			@sCurPeriod VARCHAR(6),
			@sLastUpdateAccountTypeFromDateTime DATETIME2(7),
			@sLastUpdateAccountTypeToDateTime DATETIME2(7),
			@sCurDateTime DATETIME2(7) = SUNERP.dbo.fnUTC8Now();

	--因為SUNERP.dbo.AgentAccTypeSnapshot是跟mSettlePeriod一樣的,在月底早上8點run
	SELECT @sCurPeriod = CONCAT(msp.wYear,msp.wMonth), @sLastUpdateAccountTypeFromDateTime = msp.wStartDateTime, @sLastUpdateAccountTypeToDateTime=msp.wEndDateTime
			FROM RollsMary.dbo.mSettlePeriod msp
			WHERE msp.wCompNo = @sMainCompNo AND
				  @sCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	SELECT @sAgent_AccountType = ma.wAccountType FROM Rollsmary.dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @pAgentCodeIn;
   
   --2019-10-24 如果同會籍就拿現時會籍，如果不同會籍就拿當月一開始的身份,如果有null情況存在，則股東戶口為S01,不是股東戶口為N01
	SELECT @sSnapShotAccountType = aats.AccountType FROM SUNERP.dbo.AgentAccTypeSnapshot aats WHERE  AgentCodeIn = @pAgentCodeIn AND YearMth = @sCurPeriod;

		--OP#34902,[新會籍] 一熊API 優化
	IF @sAgent_AccountType IN ('N01','S01','S02') OR @sSnapShotAccountType IS NULL
	BEGIN
		SET @sAgentMthEndAccountType = @sAgent_AccountType
	END
	ELSE
	BEGIN
		SELECT TOP 1 @sLastUpdateAccountType = eaatt.wAccountTypeTo
		FROM RollsMary.dbo.eAgentAccountTypeTranV2  eaatt
		WHERE eaatt.wAgentCodeIn = @pAgentCodeIn AND
				eaatt.wUpdDt >= @sLastUpdateAccountTypeFromDateTime AND
				eaatt.wUpdDt < @sLastUpdateAccountTypeToDateTime AND
				(LEFT(eaatt.wAccountTypeTo,1) = LEFT(@sSnapShotAccountType,1))
				AND eaatt.wRecStatus = 'A' --2019-11-28 加上过滤wRecStatus = 'A'
		ORDER BY eaatt.wUpdDt DESC

		SET @sAgentMthEndAccountType = ISNULL(@sLastUpdateAccountType,@sAgent_AccountType) --如果沒有直接用當前的
	END

	SELECT @sAgent_MthEnd_AccountTypeCode = ISNULL(@sAgentMthEndAccountType,'')
		 FROM  RollsMary.dbo.mLookUp mlu WHERE  mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = @sAgentMthEndAccountType


	RETURN @sAgent_MthEnd_AccountTypeCode;

END
GO
