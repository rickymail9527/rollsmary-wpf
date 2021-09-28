SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVLineAgentLoan]
    (
      /*
	 -- For ..\RollsMary.Web\Api_For_VLine\GetData.aspx.cs

	  exec spq.GetVLineAgentLoan '' , '', '', null, null, '201404', 0

	  */
      @pAgentCodeIn AS VARCHAR(14) = '' ,
      @pAgentCode AS NVARCHAR(20) = '' ,
      @pAgentName AS NVARCHAR(30) = '' ,
      @pFromDate AS DATETIME2(7) = NULL ,
      @pToDate AS DATETIME2(7) = NULL ,
      @pYearMonth AS VARCHAR(6) = '' ,
      @pCompNo AS INT = 0
    )
AS
    BEGIN
        SET NOCOUNT ON; 
        DECLARE @dData DATETIME2(7);

        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
        SET @pAgentCode = ISNULL(@pAgentCode, '');
        SET @pAgentName = ISNULL(@pAgentName, '');
        
        IF ISNULL(@pYearMonth, '') <> ''
            AND LEN(@pYearMonth) = 6
            BEGIN
                SET @dData = CONVERT(DATETIME, @pYearMonth + '01');			
                SET @pFromDate = DATEADD(mm, DATEDIFF(mm, 0, @dData), 0);
                SET @pToDate = DATEADD(mm, DATEDIFF(mm, 0, @dData) + 1, -1);
            END;


        SELECT  RowID ,
                wRefNo ,
                wAgentCodeIn ,
                wAgentCode ,
                wAgentCode_Old ,
                wAgentCName AS wAgentName ,
                wBorrower ,
                --wCurrCode ,
                --wFxRate ,
                wAmount AS wLoanAmount ,
                wPendingAmount ,
                wCompNo ,
                wCompCName AS wCompName ,
                wCurDateTime ,
                wCreditDay ,
                wIOUType ,
                wUserName ,
                ISNULL(wRemark, '') AS wRemark ,
                wOperationType = CASE WHEN ISNULL(wVoidRid, '') = ''
                                           AND wTranType LIKE '%O' THEN 1
                                      WHEN ISNULL(wVoidRid, '') = ''
                                           AND wTranType LIKE '%R' THEN 2
                                      WHEN ISNULL(wVoidRid, '') != ''
                                           AND wTranType LIKE '%O' THEN 3 -- Void 借單, 因金額為負數
                                      WHEN ISNULL(wVoidRid, '') != ''
                                           AND wTranType LIKE '%R' THEN 3 -- Void 還單
                                 END ,
                ( CASE WHEN wTranType IN ( 'SR', 'IR', 'CIR' ) THEN ''
                       WHEN wDate IS NULL THEN 0
                       ELSE DATEDIFF(DD, ISNULL(wCheckOutDateTime, wCurDateTime), GETDATE()) + 1
                  END ) AS wDaysPassed ,
                wDate ,
                wShift ,
                ISNULL(wVoidRid, '') AS wVoidRid
        FROM    vwIOUTran v
        WHERE   v.wLineGrp = 'V'
                AND ( @pAgentCodeIn = ''
                      OR wAgentCodeIn = @pAgentCodeIn
                    )
                AND ( @pAgentCode = ''
                      OR wAgentCode = @pAgentCode
                    )
                AND ( @pAgentName = ''
                      OR wAgentCName = @pAgentName
                    )
                AND ( @pFromDate IS NULL
                      OR v.wCurDateTime >= @pFromDate
                    )
                AND ( @pToDate IS NULL
                      OR v.wCurDateTime <= DATEADD(MILLISECOND, -3, DATEADD(DAY, 1, @pToDate))
                    )
                AND ( @pCompNo = 0
                      OR v.wCompNo = @pCompNo
                    )
        ORDER BY v.wCurDateTime;

    END;
GO
