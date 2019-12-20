CREATE PROCEDURE [spq].[CheckGetTelFromCRM]
(
	-- 因為業務發展部既電話係要 睇agent咁問CRM拎, 所以coding做
	@pStatus	varchar(10),
	@pType		varchar(50),
	@pReferRid	bigint
)
AS
BEGIN
	DECLARE @sAgentCodeIn varchar(14), @sAgentCode nvarchar(20), @sAccountType varchar(10), @sRtn int = 0;
	IF (SELECT TOP 1 wValue FROM dbo.mSysTable WHERE wItemCode = 'SMS_PROVIDER') = 'UO' AND 
	   (SELECT TOP 1 wValue FROM dbo.mSysTable WHERE wItemCode = 'COMPANY_GROUP_ID') = 'SUNCITY' AND @pType IN ('SMS_CUSTWINLOSS_EXIT', 'SMS_CUSTWINLOSS_OPEN')
	BEGIN
		SELECT TOP 1 @sAgentCodeIn = a.wAgentCodeIn, @sAccountType = a.wAccountType, @sAgentCode = a.wAgentCode
			FROM dbo.eCustWinLossTran AS cwt 
				 INNER JOIN DBO.eRollTran AS rt ON cwt.wRollTranNo = rt.wTranNo 
				 INNER JOIN dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
			WHERE cwt.RowID = @pReferRid;

		IF @sAgentCodeIn IS NOT NULL
		BEGIN
			IF @sAccountType IN ('3', '4', '5', '6', '7') OR (SELECT COUNT(1) FROM dbo.eCreditTran WHERE wAgentCodeIn = @sAgentCodeIn AND wCapitalAmt > 0 AND wStatus = 'O') > 0
				SET @sRtn = 1;
		END
	END

	SELECT @sRtn AS wRtn, @sAgentCodeIn AS wAgentCodeIn, @sAgentCode AS wAgentCode;
END
