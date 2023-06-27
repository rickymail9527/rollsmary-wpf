SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRpteChipTranDiscountChip]

/*

TODO exec sample here
*/

(
	@pAgentCodeIn  varchar(14),
	@pAgentCName NVARCHAR(50),
	@pDepositor NVARCHAR(30),
	@pCompNo INT, 
	@pCageCodeIn VARCHAR(14) ,
	@pFDateTime DATETIME2 ,
	@pTDateTime DATETIME2 ,
	@pIncludeInactiveAccount VARCHAR(1)= 'N'
)
AS
BEGIN

		SELECT	ectdcl.wCurDateTime,
				com.wCName AS wComName,
				ma.wAgentCode_Display,
				ma.wCName AS wAgentCName,
				ectdcl.wDepositor,
				ectdcl.wTranType,
				ectdcl.wSourceType,
				CASE WHEN ectdcl.wTranType = 'CS' THEN ectdcl.wAmount ELSE 0 END AS wBuy,  --買入
				CASE WHEN ectdcl.wTranType = 'CR' THEN ectdcl.wAmount ELSE 0 END AS wSell,  --賣出
				ectdcl.wDiffAmount,
				ectdcl.wDiscountAmount,
				ectdcl.wCurrCode,
				ectdcl.wRemark,
				ect.wSysRemark AS wInteralRemark,
				ectdcl.wDate,
				mu.wCName AS wUserName,
				mu.wUsrId AS wUsrId
	
		FROM dbo.eChipTranDiscountChipLog ectdcl 
		INNER JOIN dbo.eChipTran ect 
		ON ect.wGuid=ectdcl.wGuid AND ect.wStoreType = 'CHIP_DIS' AND ect.wTranType = ectdcl.wTranType 
		INNER JOIN dbo.mCompany com
		ON com.wCompNo = ectdcl.wCompNo
		INNER JOIN dbo.mAgent ma
        ON ma.wAgentCodeIn = ectdcl.wAgentCodeIn
		INNER JOIN dbo.mCage mc 
		ON ectdcl.wCageCodeIn = mc.wCageCodeIn
		INNER JOIN dbo.mUsr mu
		ON ectdcl.wUpdBy = mu.RowID
	Where (@pDepositor ='' OR ectdcl.wDepositor = @pDepositor)
	AND (@pCompNo = 0 OR ectdcl.wCompNo = @pCompNo)
	AND (@pCageCodeIn = '' OR ectdcl.wCageCodeIn = @pCageCodeIn)
	AND ((ISNULL(@pAgentCName,'') = '') OR (ma.wCName = @pAgentCName))
    AND ((ISNULL(@pAgentCodeIn,'') = '') OR ectdcl.wAgentCodeIn = @pAgentCodeIn)
	And ((@pFDateTime IS null OR @pTDateTime IS null ) OR (ectdcl.wCurDateTime >= @pFDateTime AND ectdcl.wCurDateTime <= @pTDateTime))
	AND ma.wAgentCodeIn IS NOT NULL 
	AND (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')

END;
GO
