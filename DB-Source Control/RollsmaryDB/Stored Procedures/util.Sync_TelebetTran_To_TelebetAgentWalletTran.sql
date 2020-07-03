SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[Sync_TelebetTran_To_TelebetAgentWalletTran]
(
/*
    R#46275(OP#17393)  Data Integration Customer fund_in import to wallet fund_in
    需要將原本正在玩的入場編號內所有在場的RECORD, 他們的存入RECORD 需要import 一次入eTelebetAgentWalletTran

    EXEC [util].[Sync_TelebetTran_To_TelebetAgentWalletTran] 0
*/
    @pTestMode INT = 0
)
AS
BEGIN

    DECLARE @pXML AS xml,
		 @pErrCode  INT = 0,
		 @pErrMsg NVARCHAR(200);

    CREATE TABLE #sWalletTran(
	    [RowID] [bigint] NOT NULL,
	    [wCompNo] [int] NOT NULL,
	    [wCageCodeIn] [varchar](14) NOT NULL,
	    [wDate] [date] NOT NULL,
	    [wShift] [char](1) NOT NULL,
	    [wCurDateTime] [datetime2](7) NOT NULL,
	    [wAgentCodeIn] [varchar](14) NOT NULL,
	    [wTranType] [varchar](2) NOT NULL,
	    [wActionType] [varchar](20) NOT NULL,
	    [wType] [varchar](20) NOT NULL,
	    [wCurrCode] [varchar](3) NOT NULL,
		[wRatio] [numeric](18, 4) NOT NULL,
	    [wAmount] [numeric](18, 4) NOT NULL,
	    [wAmount_C] [numeric](18, 4) NOT NULL,
	    [wAmount_S] [numeric](18, 4) NOT NULL,
	    [wAmount_I] [numeric](18, 4) NOT NULL,
	    [wAmount_CI] [numeric](18, 4) NOT NULL,
	    [wAmount_MI] [numeric](18, 4) NOT NULL,
	    [wGuid] [varchar](30) NOT NULL,
	    [wChipGuid] [varchar](30) NOT NULL,
	    [wIOUGuid] [varchar](30) NOT NULL,
	    [wUpdBy] [bigint] NOT NULL,
	    [wUpdDt] [datetime2](7) NOT NULL,
	    [wRemark] [nvarchar](1500) NOT NULL,
	    [wAuthBy] [bigint] NOT NULL,
	    [wCapitalType] [varchar](10) NOT NULL,
	    [wStatus] [varchar](2) NOT NULL
    );

	--CASH_IN
    ;WITH cteTelebetTranDtl AS(
    	    SELECT  0 AS RowID,ett.wCompNo, ett.wCageCodeIn, ett.wDate, ett.wShift,ettd.wCurDateTime,ett.wAgentCodeIn,'CS' AS  wTranType, 'CASH_IN' AS wActionType,
		   'CAPITAL' AS wType,  ett.wCurrCode, 
		    wRatio = ett.wRatio,--2018-05-09 加了wRatio 處理,所以wAmount = ettd.wAmount
			wAmount = ettd.wAmount, wAmount_C =  ettd.wAmount_C, wAmount_S = ettd.wAmount_S,
			wAmount_I =  ettd.wAmount_I, wAmount_CI =  ettd.wAmount_CI,  wAmount_MI =  ettd.wAmount_MI,
			ettd.wGuid,CASE WHEN  ISNULL(ettd.wIOUGuid,'') = '' AND ettd.wAmount_C > 0 THEN ettd.wGuid ELSE '' END AS wChipGuid, --wChipGuid要加Record試, 看如何找出來
				ettd.wIOUGuid,ett.wUpdBy, ett.wUpdDt, N'Data Integration Customer fund_in import to wallet fund_in:'+ CAST(ettd.RowID AS varchar) AS wRemark,ett.wUpdBy AS wAuthBy ,
				wCapitalType = (CASE WHEN ISNULL(ettd.wIOUGuid,'') <> '' THEN 'MARKER' ELSE 'CHIPB' END),
				wStatus = 'C' 
				 --'MARK'/''
		  FROM dbo.eTelebetTranDtl ettd  INNER JOIN
			  dbo.eTelebetTran ett ON ettd.wTelebetTranRid = ett.RowID
		  WHERE ettd.wType = 'FUND_IN' AND ett.wSysStage IN('202','203')
    )
    INSERT INTO #sWalletTran    
		SELECT  * FROM cteTelebetTranDtl;

	--ASSIGN_POINT
	 ;WITH cteTelebetTranDtl AS(
    	    SELECT  0 AS RowID,ett.wCompNo, ett.wCageCodeIn, ett.wDate, ett.wShift,ettd.wCurDateTime,ett.wAgentCodeIn,'CR' AS  wTranType, 'ASSIGN_POINT' AS wActionType,
		   'CAPITAL' AS wType,  ett.wCurrCode, 
		    wRatio = ett.wRatio,--2018-05-09 加了wRatio 處理,所以wAmount = ettd.wAmount
			wAmount = ettd.wAmount, wAmount_C =  ettd.wAmount_C, wAmount_S = ettd.wAmount_S,
			wAmount_I =  ettd.wAmount_I, wAmount_CI =  ettd.wAmount_CI,  wAmount_MI =  ettd.wAmount_MI,
			ettd.wGuid,''  AS wChipGuid, 
			'' AS  wIOUGuid,ett.wUpdBy, ett.wUpdDt, N'Data Integration Customer fund_in import to wallet fund_in(ASSIGN_POINT):'+ CAST(ettd.RowID AS varchar) AS wRemark,ett.wUpdBy AS wAuthBy ,
			wCapitalType = '',
			wStatus = 'C' 
		  FROM dbo.eTelebetTranDtl ettd  INNER JOIN
			  dbo.eTelebetTran ett ON ettd.wTelebetTranRid = ett.RowID
		  WHERE ettd.wType = 'FUND_IN' AND ett.wSysStage IN('202','203')
    )
    INSERT INTO #sWalletTran   
	 SELECT * FROM cteTelebetTranDtl;

    SELECT @pXML = (SELECT *,'I' AS RecordState  FROM #sWalletTran	FOR XML RAW('Record'), ROOT('DataSet'));

    EXEC [telb].[SetProcessTelebetAgentWalletTran] @pXML = @pXML,@pMainCompNo = 10, @pTestMode = @pTestMode, @pNonceToken = '',@pRtnTable = 'Y',@pErrCode = @pErrCode OUTPUT,@pErrMsg = @pErrMsg OUTPUT;

    SELECT @pErrMsg as Msg, @pErrCode AS errcode;

    IF Object_ID('tempdb..#sWalletTran') IS NOT NULL
	   DROP TABLE #sWalletTran;


END
GO
