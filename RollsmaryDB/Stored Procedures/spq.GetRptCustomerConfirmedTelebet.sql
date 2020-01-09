SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptCustomerConfirmedTelebet] (
    /*
    EXEC spq.GetRptCustomerConfirmedTelebet '',0,'','2014-7-11 11:26:24','2017-07-03 12:51:28', 'S'
*/
    @pLocationGrp VARCHAR(10),
    @pCompNo	   INT,
    @pAgentCodeIn VARCHAR(14),
    @pFmDateTime  DATETIME2,
    @pToDateTime  DATETIME2,
    @pRequestStatus CHAR(1)
)
AS
BEGIN
    /*
	DECLARE @sTmpTable TABLE (
		RowID BIGINT,
		wAgentCode_Display NVARCHAR(40),
		wType VARCHAR(20),
		wCurDateTime DATETIME2,
		wCustomerID VARCHAR(30),
		wCustCName NVARCHAR(30),
		wRemark NVARCHAR(200),
		wCurrCode NVARCHAR(30),
		wRolling NUMERIC(18, 4),
		wTelbCreditAvaliable NUMERIC(18, 4),
		wTelbCashType NVARCHAR(20),
		wTelbNotifyAgent NVARCHAR(20),
		wTelbBPlayRatio NVARCHAR(20),
		wConfirmedContent NVARCHAR(20),
		wRequestStatus NVARCHAR(20),
		wUpdByCName NVARCHAR(20)

	)
	SELECT * FROM @sTmpTable
	RETURN;
	--*/

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFmDateTime)


	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchBPlayTran  VARCHAR(1);


		SET @sTable = 'eBPlayTran';
		SET @sDateTime = @pFmDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchBPlayTran  OUTPUT;	--varchar(1)
    ;With cteAllBPlayTran AS
    (
	   SELECT wRefNo, wTelebetSessionID FROM dbo.eBPlayTran AS ebpt
	   UNION ALL
	   SELECT wRefNo, wTelebetSessionID FROM arch.vwBPlayTran AS vbpt WHERE @sUseArchBPlayTran  = 'Y'
    )
    SELECT
	   mctl.RowID,
	   mctl.wAgentCodeIn,
	   mctl.wType,
	   mctl.wCurDateTime,
	   mctl.wRolling,
	   mctl.wTelbCreditAvaliable,
	   mctl.wTelbCashType,
	   mctl.wTelbNotifyAgent,
	   mctl.wTelbBPlayRatio,
	   mctl.wRemark,
	   mctl.wUpdby,
	   mctl.wCustomerRid,
	   mctl.wCustomerID,
	   mc.wCurrCode,
	   ma.wAgentCode_Display,
	   ebpt.wRefNo,
	   mctl.wRequestStatus,
	   ISNULL(mu.wCName, '') AS wUpdByCName
    INTO #sCustomerTelebetLog
    FROM mCustomerTelebetLog mctl WITH (NOLOCK)
    INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mctl.wAgentCodeIn
    LEFT JOIN cteAllBPlayTran ebpt ON ebpt.wTelebetSessionID = mctl.wSessionID
    LEFT JOIN dbo.mUsr mu ON mctl.wUpdby = mu.RowID
    LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = mctl.wCompNo
    WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
		AND (mctl.wCompNo = @pCompNo OR ISNULL(@pCompNo, 0) = 0)
		AND (mctl.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')
		AND (mc .wLocationGrp = @pLocationGrp OR ISNULL(@pLocationGrp, '') = '')
		AND (mctl.wCurDateTime >= @pFmDateTime OR ISNULL(@pFmDateTime, '') = '')
		AND (mctl.wCurDateTime <= @pToDateTime OR ISNULL(@pToDateTime, '') = '')
		AND (mctl.wRequestStatus = @pRequestStatus OR ISNULL(@pRequestStatus, '') = '');

		

    SELECT
	   mctl.wAgentCode_Display,
	   CASE WHEN mctl.wType = 'BUYCHIP' THEN N'買碼' WHEN mctl.wType = 'BUYCHIPONCE' THEN N'一次性買碼' ELSE N'' END AS wType,
	   mctl.wCurDateTime,
	   mctl.wCustomerID,
	   mctl.wRemark,
	   mc.wCustCName,
	   mctl.wCurrCode,
	   mctl.wRolling,
	   mctl.wTelbCreditAvaliable,
	   CASE WHEN mctl.wTelbCashType = 'CHIPB' THEN N'存卡' WHEN mctl.wTelbCashType = 'CREDIT' THEN N'批額' ELSE N'' END AS wTelbCashType,
	   CASE WHEN (mctl.wTelbNotifyAgent = 'EVERY_TIME') THEN N'每次通知' ELSE N'不用通知' END AS wTelbNotifyAgent,
	   CASE WHEN (mctl.wTelbBPlayRatio = 100) THEN N'全佔' WHEN (mctl.wTelbBPlayRatio = 50) THEN N'半佔' ELSE N'零佔' END AS wTelbBPlayRatio,
	   ISNULL(mctl.wRefNo, '') AS wConfirmedContent,
	   CASE WHEN mctl.wRequestStatus = 'I' THEN N'新增' WHEN mctl.wRequestStatus = 'S' THEN N'成功' ELSE N'失敗' END AS wRequestStatus,
	   mctl.wUpdByCName
    FROM #sCustomerTelebetLog mctl
    INNER JOIN dbo.mCustomer mc ON mc.RowID = mctl.wCustomerRid
    ORDER BY mctl.wCurDateTime DESC;


    IF OBJECT_ID('tempdb..#sCustomerTelebetLog') IS NOT NULL
	   DROP TABLE #sCustomerTelebetLog;
END;
GO
