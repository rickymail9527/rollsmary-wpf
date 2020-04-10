SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCompanyLineGrp](
	@pCompNo int,
	@pCageCodeIn varchar(14),
	@pLineGrp	AS		NVARCHAR(20) = '' 
)
AS
BEGIN
	SELECT mclg.wCompNo,mclg.wCageCodeIn,mclg.wLineGrp,mclg.wLineGrpCompCName, mclg.wLineGrpCompEName, mclg.wCompCName_IOU,mclg.wCompCName_Agent,mclg.wExpireYearMth
	FROM dbo.mCompanyLineGrp mclg WHERE wExpireYearMth = ''
	AND mclg.wCompNo = @pCompNo
	AND mclg.wCageCodeIn = @pCageCodeIn
	AND mclg.wLineGrp = @pLineGrp
END
GO
