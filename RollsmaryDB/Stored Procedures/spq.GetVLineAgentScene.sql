SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVLineAgentScene]
    (
      /*scene
	 -- For ..\RollsMary.Web\Api_For_VLine\GetData.aspx.cs

	  exec spq.GetVLineAgentScene '' , '', '', null, null, '', 0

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

       
        SELECT  cwt.RowID ,
                a.wAgentCodeIn ,
                a.wAgentCode ,
                a.wAgentCode_Old ,
                a.wCName AS wAgentName ,
                ISNULL(d.wTableCName, '') AS wTableName ,
                ISNULL(cwt.wCapitalRemark, '') AS wCapitalRemark ,
                ISNULL(cwt.wLeaveRemark, '') AS wLeaveRemark ,
                cwt.wWinLoss ,
                ISNULL(cwt.wRollingAmt, 0) wRollingAmt ,
                cwt.wCompNo ,
                c.wCName AS wCompName ,
                cwt.wStartTime ,
                cwt.wEndTime ,
                cwt.wRollTranNo ,
                ISNULL(cwt.wRemark, '') AS wRemark ,         
                cwt.wDate
        FROM    dbo.eCustWinLossTran AS cwt
                LEFT OUTER JOIN dbo.eRollTran AS rt ON cwt.wRollTranNo = rt.wTranNo
                LEFT OUTER JOIN dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
                LEFT OUTER JOIN dbo.mCompany AS c WITH ( NOLOCK ) ON c.wCompNo = cwt.wCompNo
                LEFT OUTER JOIN dbo.mTable AS d WITH ( NOLOCK ) ON d.wTableCodeIn = cwt.wTableCodeIn
        WHERE   cwt.wEndTime IS NOT NULL
                AND a.wLineGrp = 'V'
                AND ( @pAgentCodeIn = ''
                      OR a.wAgentCodeIn = @pAgentCodeIn
                    )
                AND ( @pAgentCode = ''
                      OR a.wAgentCode = @pAgentCode
                    )
                AND ( @pAgentName = ''
                      OR a.wCName = @pAgentName
                      OR a.wEName = @pAgentName
                    )
                AND ( @pFromDate IS NULL
                      OR cwt.wStartTime >= @pFromDate
                    )
                AND ( @pToDate IS NULL
                      OR cwt.wStartTime <= DATEADD(MILLISECOND, -3, DATEADD(DAY, 1, @pToDate))
                    )
                AND ( @pCompNo = 0
                      OR cwt.wCompNo = @pCompNo
                    )
        ORDER BY cwt.wCompNo ,
                cwt.wStartTime;

    END;
GO
