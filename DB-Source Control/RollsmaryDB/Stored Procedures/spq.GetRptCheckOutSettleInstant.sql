SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptCheckOutSettleInstant]

/*


 declare @sCompNoXML xml
  set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="25"/><Record wCompNo="26"/></DataSet>')

EXEC spq.GetRptCheckOutSettleInstant @pAmtFm = NULL,     -- numeric(18, 0)
                                      @pAmtTo = NULL,     -- numeric(18, 0)
                                      @pAgentCodeIn = '',     -- varchar(14)
                                      @pCompNoXML = @sCompNoXML,     -- xml
                                      @pCurrCode = '',        -- varchar(3)
                                      @pDepositor = N'',      -- nvarchar(50)
                                      @pFDate = '', -- date
                                      @PTDate = ''  -- date


 
 
 declare @sCompNoXML xml
  set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="25"/><Record wCompNo="26"/></DataSet>')

EXEC spq.GetRptCheckOutSettleInstant @pAmtFm = 0,     -- numeric(18, 0)
                                      @pAmtTo = 10000,     -- numeric(18, 0)
                                      @pAgentCodeIn = '',     -- varchar(14)
                                      @pCompNoXML = @sCompNoXML,     -- xml
                                      @pCurrCode = '',        -- varchar(3)
                                      @pDepositor = N'',      -- nvarchar(50)
                                      @pFDate = '2020-08-01', -- date
                                      @PTDate = '2020-08-03'  -- date



*/

(
    @pAmtFm NUMERIC,
    @pAmtTo NUMERIC,
	@pAgentCodeIn  varchar(14),
    @pCompNoXML AS XML,
    @pCurrCode VARCHAR(3),
    @pDepositor NVARCHAR(50),
    @pFDate DATE,
    @PTDate DATE
)
AS
BEGIN
    SET NOCOUNT ON;
	 DECLARE @sDocHandle INT;
	 DECLARE @sCompList TABLE
	 (
	  wCompNo Int
	 );

	 EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
     
 INSERT INTO
  @sCompList

 SELECT distinct
  * 
 FROM
  OPENXML (@sDocHandle, 'DataSet/Record', 1)
  WITH (
   wCompNo INT
     );

    SELECT ma.wAgentCode_Old,
           ma.wCName AS wAgentCName,
           erc.wRefNo AS wATA_number,
           ert.wRollingKey AS wRollingKey,
		   ertdr.wRollTypeCode,
           ert.wWinLoss AS wWinLoss,
           ertdr.wRollInput AS wRolling,
           estids.wCommRate*10000 AS wCommRate,
           estids.wComm AS wComm,
           esti.wRemark AS wRemark,
           com.wCName AS  wPaidCompCName,
           mu.wCName AS wPaidByCName,
		   erc.wCurrCode AS wCurrCode,
		   
           CASE
               WHEN esti.wAuthBy = 0 THEN
			   (SELECT mu.wCName FROM dbo.mUsr WHERE RowID = 1000000000)
           END AS wAuthByCName
    FROM dbo.eSettleTranInstant esti   
        INNER JOIN dbo.eSettleTranInstantDtlSum estids 
            ON estids.wSettleTranNo = esti.wSettleTranNo 
               AND esti.wSettleType = 'RI'
               AND estids.wTranType = 'D'
			   AND esti.wType != 'VOID'
        INNER JOIN dbo.eSettleTranInstantDtl estid 
            ON estid.wSettleTranNo = esti.wSettleTranNo
               AND estid.wTranType = 'H'
        INNER JOIN dbo.eChipTran ect
            ON ect.wSettleInstantTranNo = estid.wSettleTranNo 
               AND ect.wTranType = 'CS'
			   AND ect.wAgentCodeIn = estid.wAgentCodeIn
        INNER JOIN dbo.eRollTran ert 
            ON ert.RowID = estids.wReferRID
        INNER JOIN dbo.eRollTranDtl ertd 
            ON ert.wTranNo = ertd.wTranNo
        INNER JOIN dbo.eRollTranDtlRatio ertdr  
			ON ertdr.wReferRID = ertd.RowID AND ertdr.wRollRatio<>0
        INNER JOIN dbo.eRollingCentreDtl ercd 
            ON ercd.wRefNo = ert.wTranNo
               AND ercd.wType = 'PIT_ROLLING'
        INNER JOIN dbo.eRollingCentre erc -- checked
            ON erc.wBatchGuid = ercd.wBatchGuid
        INNER JOIN dbo.mAgent ma
            ON ma.wAgentCodeIn = erc.wAgentCodeIn
        INNER JOIN dbo.mUsr mu
            ON esti.wPaidBy = mu.RowID
        INNER JOIN @sCompList sc 
            ON esti.wPaidCompNo = sc.wCompNo
		INNER JOIN dbo.mCompany com
			ON com.wCompNo = sc.wCompNo

	Where (@pCurrCode ='' OR esti.wCurrCode = @pCurrCode)
    AND (@pDepositor ='' OR ect.wDepositor = @pDepositor)
    AND (@pAgentCodeIn ='' OR ect.wAgentCodeIn =@pAgentCodeIn)
	And ((@pFDate IS null  OR @pTDate IS null ) or (esti.wDate >= @pFDate AND esti.wDate <= @pTDate))
	And ((@pAmtFm IS null  OR @pAmtTo IS null ) or (estids.wComm >= @pAmtFm AND estids.wComm <= @pAmtTo))


	ORDER BY esti.wDate;

END;
GO
