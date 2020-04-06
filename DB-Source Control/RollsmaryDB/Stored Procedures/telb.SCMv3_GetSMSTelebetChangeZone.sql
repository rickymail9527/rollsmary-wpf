SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_GetSMSTelebetChangeZone] (   
/*
版面:  call api: changeZone 後call sp: [SUNERP].[spa].[SetTelebetChangeZone] 後發SMS   
Remark: R#55695, OP#23490, 轉場的入場/離場SMS
exec  [telb].[SCMv3_GetSMSTelebetChangeZone] 34000000010798,'eCustWinLossTran'
*/
	@pRowID BIGINT, --RollsMary.dbo.eCustWinLossTran.RowID 或者 SUNERP.dbo.PiTran的RowID
	@pStatus VARCHAR(1), --發SMS時的狀態，統一入場O, 離場C
	@pTableName VARCHAR(40) -- eCustWinLossTran / PitTran 因為電投操作的數據有可能因為PitTran還沒上live，用了eCustWinLossTran的記錄來圍數
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @@TRANCOUNT = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	DECLARE @sThisDateCageCount INT = 0 --本日本館場次

	DECLARE @sRtnTable TABLE(
		RowID  BIGINT, 
		wStatus CHAR(1),
		wLineGrpCompCName NVARCHAR(40),
		wAgentCodeIn VARCHAR(14) NOT NULL,
		wAgentCode_Old NVARCHAR(20),
		wAgentCName NVARCHAR(50),
		wCustName NVARCHAR(50),
		wThisDateCageCount INT NOT NULL,
		wCapitalRemarkStr NVARCHAR(1000),
		wLastCageCapitalRemarkStr NVARCHAR(1000),
		wCurrCode VARCHAR(3),
		wLeaveRemarkStr	NVARCHAR(300),
		wWinLoss NUMERIC(18,4) NOT NULL,
		wRolling NUMERIC(18,4) NOT NULL,
		wStartTime DATETIME2(7),
		wEndTime DATETIME2(7),
		wTelbCustomerNumID VARCHAR(30),
		wCompNo INT NOT NULL
	);


	IF @pTableName = 'eCustWinLossTran'
	BEGIN
		SELECT @sThisDateCageCount = COUNT(1)
		FROM dbo.eCustWinLossTran ecwlt
		INNER JOIN dbo.eRollTran ert ON ert.wTranNo = ecwlt.wRollTranNo --因為eCustWinLossTran的wAgentCodeIn有時候為空白
		INNER JOIN dbo.eCustWinLossTran ecwltdc ON ecwltdc.wCompNo = ecwlt.wCompNo AND ecwltdc.wCageCodeIn = ecwlt.wCageCodeIn AND ecwltdc.wDate = ecwlt.wDate
		INNER JOIN dbo.eRollTran ertdc ON ertdc.wTranNo = ecwltdc.wRollTranNo AND ertdc.wAgentCodeIn =ert.wAgentCodeIn
		WHERE ecwlt.RowID = @pRowID AND 
			  ISNULL(ecwltdc.wRelateCustWLTranRID,0) = 0

		INSERT INTO @sRtnTable ( 
				RowID,
				wStatus,
				wLineGrpCompCName,
				wAgentCodeIn,
				wAgentCode_Old,
				wAgentCName,
				wCustName,
				wThisDateCageCount,
				wCapitalRemarkStr,
				wLastCageCapitalRemarkStr,
				wCurrCode,
				wLeaveRemarkStr,
				wWinLoss,
				wRolling,
				wStartTime,
				wEndTime,
				wTelbCustomerNumID,
				wCompNo )
		SELECT  ecwlt.RowID,
				IIF(ISNULL(@pStatus,'') <> '',@pStatus,ecwlt.wStatus),--優先用發送SMS時的狀態
				clg.wLineGrpCompCName,
				ert.wAgentCodeIn,
				ma.wAgentCode_Old,
				ma.wCName AS wAgentCName,
				IIF(ISNULL(ecwlt.wCustName,'') = '',mc.wCustCName,ecwlt.wCustName), 
				ISNULL(@sThisDateCageCount,0),
				CONCAT(ecwlt.wCapitalRemark, ' ', ecwlt.wCurrCode),
				CONCAT(ecwlt.wCapitalRemark, ' ', ecwlt.wCurrCode), --上館帶來本金，只有入場有
				ecwlt.wCurrCode,
				CONCAT(ecwlt.wLeaveRemark, ' ', ecwlt.wCurrCode), --只有離場有
				ISNULL(ecwlt.wWinLoss,0),
				ISNULL(ecwlt.wRollingAmt,0),
				ISNULL(ecwlt.wRealStartTime,ecwlt.wStartTime),
				ISNULL(ecwlt.wRealEndTime,ecwlt.wEndTime),
				mc.wTelbCustomerNumID,
				ecwlt.wCompNo
		FROM dbo.eCustWinLossTran ecwlt 
		INNER JOIN dbo.eRollTran ert ON ert.wTranNo = ecwlt.wRollTranNo 
		LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ert.wAgentCodeIn 
		LEFT JOIN dbo.mCustomer mc ON mc.RowID = ecwlt.wCustomerRid
		LEFT JOIN dbo.mCompanyLineGrp clg ON clg.wCompNo = ecwlt.wCompNo AND clg.wCageCodeIn = ecwlt.wCageCodeIn AND clg.wExpireYearMth = '' AND clg.wLineGrp = ''  
		WHERE ecwlt.RowID = @pRowID
	END
	ELSE IF @pTableName = 'PitTran'
	BEGIN
		DECLARE @sCapitalRemark NVARCHAR(1000),
				@sLeaveRemark NVARCHAR(1000)

		SELECT @sThisDateCageCount = COUNT(1)
		FROM SUNERP.dbo.PitTran pt
		INNER JOIN SUNERP.dbo.PitTran ptdc ON ptdc.CompNo = pt.CompNo AND ptdc.CageCodeIn = pt.CageCodeIn AND ptdc.PitDate = pt.PitDate AND ptdc.AgentCodeIn = pt.AgentCodeIn
		WHERE pt.RowID = @pRowID

		DECLARE @CapitalDisplayList TABLE(
			RecType				VARCHAR(10),
			DisplayType			CHAR(1),
			PitDate				DATE,
			SeqNo				INT,
			AmtDisplay			NVARCHAR(500)
		)

		INSERT INTO @CapitalDisplayList
		(
			RecType,
			DisplayType,
			PitDate,
			SeqNo,
			AmtDisplay
		)
		EXEC [SUNERP].[spq].[GetPitTranCapitalDisplayList] @pRowID

		SELECT @sCapitalRemark = AmtDisplay
		FROM @CapitalDisplayList
		WHERE RecType = 'CAPITAL' AND
			  DisplayType = 'H'

		SELECT @sLeaveRemark = AmtDisplay
		FROM @CapitalDisplayList
		WHERE RecType = 'LEAVE' AND
			  DisplayType = 'H'

		INSERT INTO @sRtnTable ( 
				RowID,
				wStatus,
				wLineGrpCompCName,
				wAgentCodeIn,
				wAgentCode_Old,
				wAgentCName,
				wCustName,
				wThisDateCageCount,
				wCapitalRemarkStr,
				wLastCageCapitalRemarkStr,
				wCurrCode,
				wLeaveRemarkStr,
				wWinLoss,
				wRolling,
				wStartTime,
				wEndTime,
				wTelbCustomerNumID,
				wCompNo )
		SELECT pt.RowID,
			   IIF(ISNULL(@pStatus,'') <> '',@pStatus,IIF(pt.RecStatus = 'T','C','O')), --優先用發送SMS時的狀態
			   clg.wLineGrpCompCName,
				pt.AgentCodeIn,
				ma.wAgentCode_Old,
				ma.wCName AS wAgentCName,
				IIF(ISNULL(ptc.CustName,'') = '',mc.wCustCName,ptc.CustName), 
				ISNULL(@sThisDateCageCount,0),
				CONCAT(@sCapitalRemark, ' ', pt.CurrCode),
				CONCAT(@sCapitalRemark, ' ', pt.CurrCode), --上館帶來本金，只有入場有
				pt.CurrCode,
				CONCAT(@sLeaveRemark, ' ', pt.CurrCode), --只有離場有
				ISNULL(ptr.WinLoss,0),
				ISNULL(ptr.Rolling,0),
				pt.CheckInDT,
				pt.CheckOutDT,
				mc.wTelbCustomerNumID,
				pt.CompNo
		FROM SUNERP.dbo.PitTran pt
		LEFT JOIN SUNERP.dbo.PitTranCust ptc ON ptc.PitTranRID = pt.RowID AND ptc.CustType = 'TELBCUST'
		LEFT JOIN SUNERP.dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.IsShiftSum = 'N' AND ptr.RecStatus = 'A'
		LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = pt.AgentCodeIn 
		LEFT JOIN dbo.mCustomer mc ON mc.RowID = ptc.ReferRID
		LEFT JOIN dbo.mCompanyLineGrp clg ON clg.wCompNo = pt.CompNo AND clg.wCageCodeIn = pt.CageCodeIn AND clg.wExpireYearMth = '' AND clg.wLineGrp = ''  
		WHERE pt.RowID = @pRowID
	END

	SELECT *  FROM @sRtnTable;

END
GO
