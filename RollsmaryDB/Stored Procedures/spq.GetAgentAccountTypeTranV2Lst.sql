SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [spq].[GetAgentAccountTypeTranV2Lst]

	/*
		----------------------------------------------------------
		-- RollsMary 代理, 玩家及股東級別
			
		級別升降記錄
		--------------------------------------------------------
		Sample:	
		
		EXEC [spq].[GetAgentAccountTypeTranV2Lst] '1000010180',1,999
	*/
	
    @pAgentCodeIn VARCHAR(14) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
		SET NOCOUNT ON;
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  	    
     	
        WITH    
		cteData
		AS ( 
			Select 
				RowID, 
				wBatchNo, 
				wDate, 
				wAgentCodeIn, 
				wAccountTypeFm, 
				wAccountTypeTo, 
				wStatus, 
				wUpdBy, 
				wUpdDt, 
				wValidDate, 
				wKeyAmt, 
				wCheckInCount, 
				wRollingAmt, 
				wCapitalAmt, 
				wIsManual
			From dbo.eAgentAccountTypeTranV2
			Where (ISNULL(@pAgentCodeIn,'') = '' OR wAgentCodeIn = @pAgentCodeIn)
			UNION ALL
			SELECT
			  vaatt.RowID,
			  vaatt.wBatchNo,
			  vaatt.wDate,
			  vaatt.wAgentCodeIn,
			  vaatt.wAccountTypeFm,
			  vaatt.wAccountTypeTo,
			  vaatt.wStatus,
			  vaatt.wUpdBy,
			  vaatt.wUpdDt,
			  vaatt.wValidDate,
			  0 AS wKeyAmt,
			  0 AS wCheckInCount,
			  0 AS wRollingAmt,
			  0 AS wCapitalAmt,
			  'N' AS wIsManual
		   FROM arch.vwAgentAccountTypeTran AS vaatt
		   WHERE (ISNULL(@pAgentCodeIn,'') = '' OR wAgentCodeIn = @pAgentCodeIn)
		   UNION ALL
		   SELECT
			  eaatt.RowID,
			  eaatt.wBatchNo,
			  eaatt.wDate,
			  eaatt.wAgentCodeIn,
			  eaatt.wAccountTypeFm,
			  eaatt.wAccountTypeTo,
			  eaatt.wStatus,
			  eaatt.wUpdBy,
			  eaatt.wUpdDt,
			  eaatt.wValidDate,
			  0 AS wKeyAmt,
			  0 AS wCheckInCount,
			  0 AS wRollingAmt,
			  0 AS wCapitalAmt,
			  'N' AS wIsManual
		   FROM dbo.eAgentAccountTypeTran AS eaatt
		   WHERE (ISNULL(@pAgentCodeIn,'') = '' OR wAgentCodeIn = @pAgentCodeIn)
			),
		cteCount
			AS ( SELECT   wRecordCount = COUNT(*)
				FROM     cteData
				)
        SELECT  d.* ,
                c.wRecordCount
        FROM    cteData d ,
                cteCount c
        ORDER BY d.wUpdDt DESC
                OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
			OPTION  ( RECOMPILE );
    END;
GO
