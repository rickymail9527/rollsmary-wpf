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
		
       WITH ctePitTranCapitalAmt AS (
			SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
			FROM  dbo.PitTranCapital  ptc 
			WHERE ptc.RecType='CAPITAL'AND ptc.RecStatus='A' 
			GROUP BY ptc.PitTranRID
		),ctePitTranCapitalLeaveAmt AS (
			SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
			FROM  dbo.PitTranCapital  ptc 
			WHERE ptc.RecType='LEAVE' AND ptc.RecStatus='A' 
			GROUP BY ptc.PitTranRID
		),
		ctePitTranSummary AS (
			SELECT pt.RowID,(ISNULL(ptcla.LeaveAmt,0) - ISNULL(ptcca.CapitalAmt,0)) AS  WinLoss, ptr.Rolling,ptcca.CapitalAmt AS CapitalAmt
			FROM dbo.PitTran pt WITH (NOLOCK)
			LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
			LEFT JOIN  ctePitTranCapitalAmt ptcca  ON ptcca.PitTranRID = pt.RowID
			LEFT JOIN  ctePitTranCapitalLeaveAmt ptcla  ON ptcla.PitTranRID = pt.RowID
			WHERE pt.RecStatus <> 'D'
		),cteData AS (
        SELECT  pt.RowID ,
                a.wAgentCodeIn ,
                a.wAgentCode ,
                a.wAgentCode_Old ,
                a.wCName AS wAgentName ,
                ISNULL(d.wTableCName, '') AS wTableName ,
                '' AS wCapitalRemark ,
                '' AS wLeaveRemark ,
                ctepts.WinLoss AS wWinLoss ,
                ISNULL(ctepts.Rolling, 0) wRollingAmt ,
                pt.CompNo AS wCompNo ,
                c.wCName AS wCompName ,
                pt.CheckInDT AS wStartTime ,
                pt.CheckOutDT AS wEndTime ,
                pt.RollTranNo AS wRollTranNo ,
                ISNULL(pt.Remark, '') AS wRemark ,         
                pt.PitDate AS wDate,
				pt.CompNo ,
				pt.CheckInDT
        FROM    dbo.PitTran pt
				INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
				LEFT JOIN  ctePitTranSummary ctepts ON ctepts.RowID = pt.RowID 
                LEFT OUTER JOIN RollsMary.dbo.eRollTran AS rt ON pt.RollTranNo = rt.wTranNo
                LEFT OUTER JOIN RollsMary.dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
                LEFT OUTER JOIN RollsMary.dbo.mCompany AS c WITH ( NOLOCK ) ON c.wCompNo = pt.CompNo
                LEFT OUTER JOIN RollsMary.dbo.mTable AS d WITH ( NOLOCK ) ON d.wTableCodeIn = pts.TableRID
        WHERE   pt.CheckOutDT IS NOT NULL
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
                      OR pt.CheckInDT >= @pFromDate
                    )
                AND ( @pToDate IS NULL
                      OR pt.CheckInDT <= DATEADD(MILLISECOND, -3, DATEADD(DAY, 1, @pToDate))
                    )
                AND ( @pCompNo = 0
                      OR pt.CompNo = @pCompNo
                    )
				AND pt.RecStatus <> 'D'
			
		),cteCapitalRemark AS (
			SELECT * FROM dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT RowID AS RowID FROM cteData FOR XML PATH('XML'))AS XML) )		
		)
		SELECT  RowID	,
				wAgentCodeIn	,
				wAgentCode	,
				wAgentCode_Old	,
				wAgentName	,
				wTableName	,
				CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE '' END as wCapitalRemark, 
				CASE WHEN cteRemark.wLeaveRemark IS NOT NULL THEN cteRemark.wLeaveRemark ELSE '' END as wLeaveRemark,  
				wWinLoss	,
				wRollingAmt	,
				wCompNo	,
				wCompName	,
				wStartTime	,
				wEndTime	,
				wRollTranNo	,
				wRemark	,
				wDate	
			FROM cteData cd
		LEFT JOIN cteCapitalRemark cteRemark ON cteRemark.PitTranRID=cd.RowID
       	 ORDER BY cd.CompNo,
				  cd.CheckInDT				

    END;





GO
