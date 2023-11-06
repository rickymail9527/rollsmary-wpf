SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [mtb].[GetSMSTelebetWallet]
(
    /*
		版面：好E投錢包SMS _SCMv3

		exec [telb].[SCMv3_GetSMSTelebetWallet] 10,'1000000001','20180731095246230_1000_TWI'
	*/
    @pCompNo INT,
    @pCageCodeIn VARCHAR(14),
    @pGuid AS VARCHAR(30)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sAgentCodeIn VARCHAR(14),
            @sWalletBalStr NVARCHAR(200) = N'',
            @sWalletTotalBalStr NVARCHAR(200),
            @sLineGrpCompCName NVARCHAR(40) = N'';

    DECLARE @sRtnTable TABLE
    (
        AgentCodeIn VARCHAR(14) NOT NULL,
        LineGrpCompCName NVARCHAR(40),
        AgentCode_Display NVARCHAR(30),
        AgentCName NVARCHAR(30),
        TranType VARCHAR(2) NOT NULL,
        Amount NUMERIC(18, 4) NOT NULL,
        CurrCode VARCHAR(3) NOT NULL,
        Remark NVARCHAR(1500) NOT NULL,
        WalletBalStr NVARCHAR(200),
        UpdByCName NVARCHAR(30),
        UpdByUsrId VARCHAR(15),
        AuthByCName NVARCHAR(30),
        AuthByUsrId VARCHAR(15),
        UpdDt DATETIME2(7) NOT NULL,

                               --OP#20113,提取部分新修改
        RealAmount NUMERIC(18, 4),
        WalletTotalBalStr NVARCHAR(200),
        RatioStr NVARCHAR(20) --OP#21377, 代理存取錢包優化SMS
    );

    DECLARE @sWalletBal TABLE
    (
        wRowNum INT,
        wCurrCode VARCHAR(3),
        wAmountMsg NVARCHAR(100),
        wAmountCRMsg NVARCHAR(100),
        wRatio NUMERIC(18, 4)
    );

    SELECT @sAgentCodeIn = AgentCodeIn
    FROM SUNERP.dbo.TelebetWalletTran
    WHERE UUID = @pGuid;

    --金額為0的貨幣也需要顯示
    INSERT INTO @sWalletBal
    (
        wRowNum,
        wCurrCode,
        wAmountMsg,
        wRatio
    )
    VALUES
    (1, 'HKD', N'', 0),
    (2, 'PHP', N'', 0),
    (3, 'UDC', N'', 0)
    
	;WITH cteWalletBalAmount
    AS (SELECT wb.wCurrCode,
               wb.wRatio,
               FORMAT(ISNULL(SUM(ISNULL(tawb.Amount, 0)), 0) / 10000, N'#,##0.#### 萬點') AS wAmountMsg,
               FORMAT(ISNULL(SUM(ISNULL(tawb.Amount, 0)), 0) / 10000, N'#,##0.#### 萬') AS wAmountCRMsg
        FROM @sWalletBal wb
            LEFT JOIN SUNERP.dbo.TelebetWalletBal tawb
                ON tawb.CurrCode = wb.wCurrCode
                   AND tawb.AgentCodeIn = @sAgentCodeIn
                   AND tawb.Ratio = wb.wRatio
        GROUP BY wb.wCurrCode,
                 wb.wRatio)
    UPDATE wb
    SET wAmountMsg = wba.wAmountMsg,
        wb.wAmountCRMsg = wba.wAmountCRMsg
    FROM @sWalletBal wb
        LEFT JOIN cteWalletBalAmount wba
            ON wba.wCurrCode = wb.wCurrCode
               AND wba.wRatio = wb.wRatio;
			   

    SELECT @sWalletBalStr
        = CONCAT(
                    @sWalletBalStr,
                    wb.wCurrCode + ':',
                    wb.wAmountMsg,
                    CONCAT(CHAR(13), CHAR(10))
                ),
           @sWalletTotalBalStr
               = CONCAT(
                           @sWalletTotalBalStr,
                           wb.wCurrCode + ':',
                           wb.wAmountCRMsg,
                           CONCAT(CHAR(13), CHAR(10))
                       )
    FROM @sWalletBal wb
    ORDER BY wb.wRowNum;

    SELECT @sLineGrpCompCName = cl.wLineGrpCompCName
    FROM RollsMary.dbo.mCompanyLineGrp cl
    WHERE cl.wCompNo = @pCompNo
          AND cl.wCageCodeIn = @pCageCodeIn
          AND cl.wExpireYearMth = ''
          AND cl.wLineGrp = '';

    INSERT INTO @sRtnTable
    (
        AgentCodeIn,
        LineGrpCompCName,
        AgentCode_Display,
        AgentCName,
        TranType,
        Amount,
        CurrCode,
        Remark,
        WalletBalStr,
        UpdByCName,
        UpdByUsrId,
        AuthByCName,
        AuthByUsrId,
        UpdDt,
        RealAmount,
        WalletTotalBalStr,
        RatioStr
    )
    SELECT tawt.AgentCodeIn,
           @sLineGrpCompCName,
           ma.wAgentCode_Display,
           ma.wCName,
           tawt.TranType,
           SUM(tawt.Amount) AS wAmount,
           tawt.CurrCode,
           tawt.Remark,
           @sWalletBalStr,
           u.wCName,
           u.wUsrId,
           mu.wCName,
           mu.wUsrId,
           tawt.UpdDT,
           SUM(tawt.Amount * (1 - tawt.Ratio / 100)),
           @sWalletTotalBalStr,
           CONCAT('- ', CONVERT(INT, tawt.Ratio), '%') AS wRatioStr
    FROM SUNERP.dbo.TelebetWalletTran tawt
        LEFT JOIN RollsMary.dbo.mAgent ma
            ON ma.wAgentCodeIn = tawt.AgentCodeIn
        LEFT JOIN RollsMary.dbo.mUsr u
            ON u.RowID = tawt.UpdBy
        LEFT JOIN RollsMary.dbo.mUsr mu
            ON mu.RowID = tawt.AuthBy
    WHERE tawt.UUID = @pGuid
    GROUP BY tawt.AgentCodeIn,
             ma.wAgentCode_Display,
             ma.wCName,
             tawt.TranType,
             tawt.CurrCode,
             tawt.Remark,
             u.wCName,
             u.wUsrId,
             mu.wCName,
             mu.wUsrId,
             tawt.UpdDT,
             tawt.Ratio;


    SELECT AgentCodeIn,
           LineGrpCompCName,
           AgentCode_Display,
           AgentCName,
           TranType,
           Amount,
           CurrCode,
           Remark,
           WalletBalStr,
           UpdByCName,
           UpdByUsrId,
           AuthByCName,
           AuthByUsrId,
           UpdDt,
           RealAmount,
           WalletTotalBalStr,
           RatioStr
    FROM @sRtnTable;

END;


GO
