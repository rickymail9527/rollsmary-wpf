SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomer_ByRowID_Queue]
(
/* 等於 Select * FROM mCustomer WHERE RowID= @pRowID */
	@pRowID Bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT   RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName, wFeatureRemark, wLikeRemark, wAddress, 
		wOccupation, wPost, wSex, wBirthDate, wBirthNationality, wIDType, wIDNationality, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn, wGroup, 
		wImportRid, wIsTelbet, wTelbCustomerID, wTelbPw, wTelbSMS, wTelbCreditType, wTelbCredit, wTelbExpireDate, wTelbCurrCode, wTelbWrittenLang, 
		wGameOpUserId, wTelbBPlayRatio, wTelbCustomerNumID, wTelbShadowLoginID, wTelbShadowLoginPw, wCreateDateTime, wPlatform
	FROM  [dbo]. [mCustomer]
	WHERE RowID = @pRowID;
END
GO
