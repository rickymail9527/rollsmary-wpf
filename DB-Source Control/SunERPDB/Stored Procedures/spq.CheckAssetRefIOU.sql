SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckAssetRefIOU]
/*
	Description:
	************
	check個RefNo 係咪CH既M單 同埋 係咪同關聯借貸戶口 冇關

	Remarks: 
	********
	關聯借貸戶口既M單都唔加得
	
	Example Execution:
	******************
	exec [spq].[CheckAssetRefIOU] 'A06331','1000010317'
	*/
    @pIOURefNo			VARCHAR(15),
	@pAgentCodeIn		VARCHAR(14),
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RefNoIsValid		CHAR(1) -- 'Y'/'N'
	)
	*/
	

	DECLARE
	@sIOURefNo	VARCHAR(15) = @pIOURefNo,
	@sAgentCodeIn	VARCHAR(15) = @pAgentCodeIn
	
	
	IF (	SELECT COUNT(1) 
			FROM RollsMary.dbo.eIOUTran eit
			WHERE
				eit.wRefNo = @sIOURefNo
				AND	
				eit.wIOUType = 'CH'
				AND RIGHT(eit.wTranType, 1) = 'O'
				AND eit.wAgentCodeIn = @sAgentCodeIn
		) > 0 
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'此借貸單與關聯借貸戶口有關, 請重新輸入';
			RAISERROR(@pErrMsg, 11, 1);
		END

	IF (	SELECT COUNT(1) 
			FROM RollsMary.dbo.eIOUTran eit
			WHERE
				eit.wRefNo = @sIOURefNo
				AND	
				eit.wIOUType = 'CH'
				AND RIGHT(eit.wTranType, 1) = 'O'
		) = 0 
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'此借貸單的種類不是個人借貸單, 請重新輸入';
			RAISERROR(@pErrMsg, 11, 1);
		END

	SELECT 'Y' AS RefNoIsValid




END
GO
