SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [spq].[GetVLineAgentDepositReceipt]
    (
      /*
	 -- For ..\RollsMary.Web\Api_For_VLine\GetData.aspx.cs

	  exec spq.GetVLineAgentDepositReceipt '' , '', '', null, null, '201506', 0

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

       
        SELECT  v.RowID ,
                v.wRefNo ,
                v.wLinkRefNo ,
                v.wAgentCodeIn ,
                v.wAgentCode ,
                v.wAgentCode_Old ,
                v.wAgentCName AS wAgentName ,
                v.wCompNo ,
                v.wCompCName AS wCompName ,
                ( CASE v.wTranType
                    WHEN 'CS' THEN '1'
                    WHEN 'CR' THEN '2'
                    ELSE ''
                  END ) AS wTransactionType ,
                v.wCashChip ,
                ( CASE WHEN v.wTranType = 'CR' THEN v.wCashChip
                       ELSE 0
                  END ) AS wSettleAmount ,
                v.wCurDateTime ,
                v.wUserName ,
                v.wRemark ,
                v.wDate ,
                v.wShift
        FROM    dbo.vwChipTran v
                INNER JOIN dbo.mAgent a ON a.wAgentCodeIn = v.wAgentCodeIn
                                           AND a.wStatus = 'A'
        WHERE   v.wType = 'I'
                AND a.wLineGrp = 'V'
                AND ( @pAgentCodeIn = ''
                      OR v.wAgentCodeIn = @pAgentCodeIn
                    )
                AND ( @pAgentCode = ''
                      OR v.wAgentCode = @pAgentCode
                    )
                AND ( @pAgentName = ''
                      OR a.wCName = @pAgentName
                      OR a.wEName = @pAgentName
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
        ORDER BY v.wCompNo ,
                v.wRefNo ,
                v.wLinkRefNo ,
                v.wCurDateTime;

    END;
GO
