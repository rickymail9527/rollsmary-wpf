SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetGameHistByAdmissionID]
/*
	版面:OP#19874 電投記錄管理V3,點數Popup，顯示此場所有點數的浮動記錄

	exec [spq].[GetTelebetGameHistByAdmissionID] 10010000,2,N'<DataSet>
                <Record TranDateTime="2019-01-23 16:33" ZoneCd="SOL11" TranTypeCd="MFI" WinLoss="10000" TranAmt="20000" BalAmt="30000"/>
				<Record TranDateTime="2019-01-23 16:33" ZoneCd="CGY" TranTypeCd="MFO" WinLoss="20000" TranAmt="30000" BalAmt="50000"/>
              </DataSet>',1,20
*/
    @pAdmissionID BIGINT,
	@pRecordCount INT,
	@pXML XML, --改成Api call之後就直接將data傳進來
	@pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
BEGIN
    SET NOCOUNT ON;	  	
				
    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
	DECLARE @vDataSet_TelebetGameHist TABLE(
        wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
        TranDateTime DATETIME2(7),
		ZoneCd VARCHAR(10),
		TranTypeCd VARCHAR(20),
		WinLoss NUMERIC(18,4),
		TranAmt NUMERIC(18,4),
		BalAmt NUMERIC(18,4)
    );

	INSERT INTO @vDataSet_TelebetGameHist
	(
	    TranDateTime,
		ZoneCd,
	    TranTypeCd,
	    WinLoss,
	    TranAmt,
	    BalAmt
	)
	SELECT
		TranDateTime = T.tmp.value('@TranDateTime', 'DATETIME2(7)'),
		ZoneCd = T.tmp.value('@ZoneCd', 'VARCHAR(10)'),
		TranTypeCd = T.tmp.value('@TranTypeCd', 'VARCHAR(20)'),
		WinLoss = T.tmp.value('@WinLoss', 'NUMERIC(18,4)'),
		TranAmt = T.tmp.value('@TranAmt', 'NUMERIC(18,4)'),
		BalAmt = T.tmp.value('@BalAmt', 'NUMERIC(18,4)')
	FROM @pXML.nodes('/DataSet/Record') T (tmp)

    SELECT  ma.wAgentCodeIn AS AgentCodeIn,
			ma.wAgentCode_Display AS AgentCode_Display,
			ma.wCName AS AgentCName,
			mc.wTelbCustomerID AS TelbCustomerID,
			mc.wCustCName AS CustomerCName,
			tgh.TranDateTime,
            tcs.CompNo ,
            tcs.CageCodeIn ,
			mca.wCName AS CageCName,
            tgh.TranTypeCd ,
            (CASE WHEN tgh.WinLoss > 0 THEN 'W' --正常應該不會出現WinLoss = 0
				  WHEN tgh.WinLoss < 0 THEN 'L' 
				  ELSE 'C' END) AS BetResult, --其他都顯示本金
            tgh.TranAmt, -- 點數
			tgh.BalAmt, -- 結存 
			@pRecordCount AS RecordCount
    FROM dbo.TelebetTran tt
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = tt.AgentCodeIn
	INNER JOIN RollsMary.dbo.mCustomer mc ON mc.RowID = tt.CustomerRID
	INNER JOIN @vDataSet_TelebetGameHist tgh ON 1 = 1
	LEFT JOIN dbo.TelebetCompSet tcs ON tcs.ZoneCD = tgh.ZoneCd
	LEFT JOIN RollsMary.dbo.mCage mca ON mca.wCageCodeIn = tcs.CageCodeIn
    WHERE tt.AdmissionID = @pAdmissionID
END;
GO
