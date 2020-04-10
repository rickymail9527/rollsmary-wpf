SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetAgentAccountTypeTranV2Lst]
	/*
		版面：新查數易-級別升降記錄列表
		2019-05-22 OP#28415, (新會籍) 新查數易介面)添加經手人、升級註釋、類別（尊華會）、會籍日期、級別日期查詢
		2019-06-05 Fix尊華會, 尊盈, 尊悅, 會籍的日期都是顯示 1990-01-01
		2019-08-19,OP#25379,增加wAgentLabelElite字段，保存尊華會類別標籤
		2019-09-27,OP#32175,新增字段wNewStarCount，wPopStarCount，刪除字段 wNormalCount 
		2019-11-28 OP#34846,OP#32175,表dbo.eAgentAccountTypeTranV2加了wRecStatus字段,加上过滤wRecStatus = 'A'
		--------------------------------------------------------
		Sample:	
		
		EXEC [spq].[GetAgentAccountTypeTranV2Lst] '1000050316',1,999
	*/
	
    @pAgentCodeIn VARCHAR(14) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
		SET NOCOUNT ON;
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  	    

		/*
		DECLARE @sResult TABLE (
			RowID				BIGINT NOT NULL,
			wBatchNo			INT NOT NULL,
			wDate				DATE NOT NULL,
			wAgentCodeIn		VARCHAR(14) NOT NULL,
			wAccountTypeFm		VARCHAR(10) NOT NULL,
			wAccountTypeTo		VARCHAR(10) NOT NULL,
			wStatus				CHAR(1) NOT NULL,
			wUpdBy				BIGINT NOT NULL,
			wUpdDt				DATETIME2(7) NOT NULL,
			wValidDate			DATE NOT NULL,
			--wNormalCount		INT NOT NULL,
			wNewStarCount 		INT NOT NULL,
			wPopStarCount   	INT NOT NULL,
			wStarCount			INT NOT NULL,
			wKingCount			INT NOT NULL,
			wRollingAmt			NUMERIC(22,4) NOT NULL,
			wIsManual			CHAR(1) NOT NULL,
			wRecordCount		INT  NOT NULL,
			wRemark             VARCHAR(500) NOT NULL,
			wMemberDate         DATETIME2(7) NULL,
		    wLevelDate          DATETIME2(7) NULL,
			wCategory           VARCHAR(200)  NULL,
			wUpdBy_name         VARCHAR(50)  NULL
		)
		SELECT * FROM @sResult sr RETURN
		--*/
     	--2019-05-22 OP#28415, (新會籍) 新查數易介面)添加經手人、升級註釋、類別（尊華會）、會籍日期、級別日期查詢
        ;WITH    
		cteData
		AS ( 
			Select 
				ea.RowID, 
				ea.wBatchNo, 
				ea.wDate, 
				ea.wAgentCodeIn, 
				ea.wAccountTypeFm, 
				ea.wAccountTypeTo, 
				ea.wStatus, 
				ea.wUpdBy, 
				ea.wUpdDt, 
				ea.wValidDate, 
				ea.wNewStarCount, 
                ea.wPopStarCount, 
				ea.wStarCount, 
				ea.wKingCount, 
				ea.wRollingAmt, 				
				ea.wIsManual,
				ea.wRemark,         --升級註釋
				ea.wMemberDate,     --會籍日期
				ea.wLevelDate,      --級別日期
				CASE WHEN ea.wAccountTypeFm = 'N01' OR ea.wAccountTypeTo = 'N01' THEN ea.wAgentLabelElite ELSE '' END AS wAgentLabelElite --類別
			From dbo.eAgentAccountTypeTranV2 ea
			Where (ISNULL(@pAgentCodeIn,'') = '' OR wAgentCodeIn = @pAgentCodeIn) 
			  AND ea.wRecStatus = 'A' --2019-11-28 加上过滤wRecStatus = 'A'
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
			  0 AS wNewStarCount,
			  0 AS wPopStarCount,
			  0 AS wStarCount,
			  0 AS wKingCount,
			  0 AS wRollingAmt,			  
			  'N' AS wIsManual,
			  '' AS wRemark,
			  NULL AS wMemberDate, --2019-06-05 Fix尊華會, 尊盈, 尊悅, 會籍的日期都是顯示 1990-01-01
			  NULL AS wLevelDate, --2019-06-05 Fix尊華會, 尊盈, 尊悅, 會籍的日期都是顯示 1990-01-01
			  '' AS wAgentLabelElite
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
			  0 AS wNewStarCount,
			  0 AS wPopStarCount,
			  0 AS wStarCount,
			  0 AS wKingCount,
			  0 AS wRollingAmt,
			  'N' AS wIsManual,
			  '' AS wRemark,
			  NULL AS wMemberDate, --2019-06-05 Fix尊華會, 尊盈, 尊悅, 會籍的日期都是顯示 1990-01-01
			  NULL AS wLevelDate, --2019-06-05 Fix尊華會, 尊盈, 尊悅, 會籍的日期都是顯示 1990-01-01
			  '' AS wAgentLabelElite
		   FROM dbo.eAgentAccountTypeTran AS eaatt
		   WHERE (ISNULL(@pAgentCodeIn,'') = '' OR wAgentCodeIn = @pAgentCodeIn)
			),
		cteCount
			AS ( SELECT   wRecordCount = COUNT(*)
				FROM     cteData
				)
        SELECT  d.RowID,
                d.wBatchNo,
                d.wDate,
                d.wAgentCodeIn,
                d.wAccountTypeFm,
                d.wAccountTypeTo,
                d.wStatus,
                d.wUpdBy,
                d.wUpdDt,
                d.wValidDate,
               --d.wNormalCount,
				d.wNewStarCount,
			    d.wPopStarCount,
                d.wStarCount,
                d.wKingCount,
                d.wRollingAmt,
                d.wIsManual ,
                c.wRecordCount,
				d.wRemark,               --升級註釋
				d.wMemberDate,           --會籍日期
				d.wLevelDate,            --級別日期
				d.wAgentLabelElite AS  wCategory,        --類別（尊華會）
				ISNULL(mu.wCName,'')+'/'+mu.wUsrId AS wUpdBy_name  --經手人
        FROM    cteData d 
		        LEFT JOIN mUsr mu ON mu.RowID = d.wUpdBy,
                cteCount c
        ORDER BY d.wUpdDt DESC
                OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
			OPTION  ( RECOMPILE );
    END;
GO
