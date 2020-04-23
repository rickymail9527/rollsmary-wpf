SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
		;With cteAllRollTran AS
		(
			Select wAgentCodeIn,wTranNo from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select wAgentCodeIn,wTranNo from dbo.eRollTran WITH (nolock)
		), cteAllCustWinLossTran AS (
			SELECT RowID, wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
			UNION ALL
			SELECT RowID, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
		)
		SELECT TOP 1 @sAgentCodeIn = a.wAgentCodeIn, @sAccountType = a.wAccountType, @sAgentCode = a.wAgentCode
			FROM cteAllCustWinLossTran AS cwt 
				 INNER JOIN cteAllRollTran AS rt ON cwt.wRollTranNo = rt.wTranNo 
				 INNER JOIN dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
			WHERE cwt.RowID = @pReferRid;

		IF @sAgentCodeIn IS NOT NULL
		BEGIN
			;WITH cteAllCreditTran AS (
				SELECT RowID, wAgentCodeIn, wCapitalAmt, ect.wForeignCapitalAmt, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
				--UNION ALL
				--SELECT RowID, wAgentCodeIn, wCapitalAmt, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
			)
			SELECT * INTO #sAllCreditTran
			FROM cteAllCreditTran WITH (nolock)
			WHERE wAgentCodeIn = @sAgentCodeIn AND (wCapitalAmt > 0 OR wForeignCapitalAmt > 0) AND wStatus = 'O'
			
			IF @sAccountType IN ('3', '4', '5', '6', '7') OR 
				(SELECT COUNT(1) FROM #sAllCreditTran WHERE wAgentCodeIn = @sAgentCodeIn AND (wCapitalAmt > 0 OR wForeignCapitalAmt > 0) AND wStatus = 'O') > 0
				SET @sRtn = 1;
		END
	END

	SELECT @sRtn AS wRtn, @sAgentCodeIn AS wAgentCodeIn, @sAgentCode AS wAgentCode;

	IF OBJECT_ID('tempdb..#sAllCreditTran') IS NOT NULL
		DROP TABLE #sAllCreditTran;
END

GO
