SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVLineAgentRolling]
    (
      /*
	 -- For ..\RollsMary.Web\Api_For_VLine\GetData.aspx.cs

	  exec spq.GetVLineAgentRolling '' , '', '', null, null, '201404', 0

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

     ;WITH cteView AS(   SELECT  rtd.RowID ,
                wSeqNo ,
                rtdi.wIOURefNo ,
                ( CASE WHEN wSetType = 'KEY' THEN '1'
                       ELSE '2'
                  END ) AS wIsAdd ,
                rtd.wAgentCodeIn ,
                wAgentCode ,
                a.wAgentCode_Old ,
                a.wCName AS wAgentName ,
                ABS(rtd.wRolling) AS wRolling ,
                rtd.wCageCodeIn ,
                rtd.wCompNo ,
                c.wCName AS wCageName ,
                rtd.wRollDateTime ,
                rtd.wTranNo ,
                rtd.wShift ,
                rtd.wRemark ,
                ( CASE WHEN rtd.wRolling >= 0 THEN '1'
                       ELSE '2'
                  END ) AS wOperationType ,
                rtd.wDate ,
                CASE WHEN wShowType IN ( 'B', 'BG', 'BE' ) THEN 'Y'
                     ELSE 'N'
                END AS wIsBChip
        FROM    dbo.eRollTranDtl AS rtd
		        Left JOIN eRollTranDtlIOU rtdi ON rtd.RowID = rtdi.wReferRID
                INNER JOIN dbo.eRollTran AS rt ON rtd.wTranNo = rt.wTranNo
                INNER JOIN dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn
                INNER JOIN dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
                                              AND a.wStatus = 'A'
        WHERE   a.wLineGrp = 'V'
                AND a.wStatus = 'A'
                AND ( @pAgentCodeIn = ''
                      OR rtd.wAgentCodeIn = @pAgentCodeIn
                    )
                AND ( @pAgentCode = ''
                      OR wAgentCode = @pAgentCode
                    )
                AND ( @pAgentName = ''
                      OR a.wCName = @pAgentName
                      OR a.wEName = @pAgentName
                    )
                AND ( @pFromDate IS NULL
                      OR rtd.wRollDateTime >= @pFromDate
                    )
                AND ( @pToDate IS NULL
                      OR rtd.wRollDateTime <= DATEADD(MILLISECOND, -3, DATEADD(DAY, 1, @pToDate))
                    )
                AND ( @pCompNo = 0
                      OR rtd.wCompNo = @pCompNo
                    )
        )

    
SELECT DISTINCT v.RowID ,
                v.wSeqNo ,
                wIOURefNo = STUFF((SELECT ',' +  wIOURefNo
                FROM cteView AS v2 WHERE v2.RowID = v.RowID
                FOR XML PATH('')), 1, 1, ''),
                v.wIsAdd ,
                v.wAgentCodeIn ,
                v.wAgentCode ,
                v.wAgentCode_Old ,
                v.wAgentName ,
                v.wRolling ,
                v.wCageCodeIn ,
                v.wCompNo ,
                v.wCageName ,
                v.wRollDateTime ,
                v.wTranNo ,
                v.wShift ,
                v.wRemark ,
                v.wOperationType ,
                v.wDate ,
                v.wIsBChip                                                                                                                        
	    FROM cteView AS v
		ORDER BY v.wTranNo ,
                 v.wSeqNo ,
                 v.wRollDateTime

    END;
GO
