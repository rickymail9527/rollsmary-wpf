SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRelationListByRefRidV2]
(
	@pRefTable		VARCHAR(20),
	@pRefRid        BIGINT,
	@pRelation      VARCHAR(20),
	@pPageSize		INT = 999,
	@pPageNum		INT = 1
	/*relation="SELF",會拎set左SELF噶相關戶口
    relation="NOTSELF",set左NOTSELF噶相關戶口
    relation="PENDING",會拎系統推測出來有機會吻合噶相關戶口，已經exclude左（Set左相同同唔相同噶相關戶口）
    relation="”,拎all 
	個matchContent會有3種情況，BirthDate，IDNo,BirthDate/IDNo
	*/

)
AS
BEGIN
	DECLARE
		@sRefTable		    VARCHAR(20) = @pRefTable,
	    @sRefRid            BIGINT = @pRefRid,
		@sRelation          VARCHAR(20) = @pRelation,
		@sPageSize		    INT = @pPageSize,
		@sPageNum 		    INT = @pPageNum,
		@sCName             NVARCHAR(50),
		@sBirthDate         DATE,
		@sIDNo              VARCHAR(50)
		;

   CREATE TABLE #RelationList(
        RowID                BIGINT,
	    RelationRid          BIGINT,
		Relation             VARCHAR(14),
	    RefTable             VARCHAR(50),
	    RefRid               BIGINT,
	    CName                NVARCHAR(50),
	    BirthDate            DATE,
		IDNo                 VARCHAR(50),
	    MatchContent         NVARCHAR(100),
		CustType             VARCHAR(20),
		AgentCodeIn          VARCHAR(14),
		AgentCodeIn_Display  NVARCHAR(30)
   );

   CREATE TABLE #SysRelationList(
        RowID                BIGINT,
	    RelationRid          BIGINT,
		Relation             VARCHAR(14),
	    RefTable             VARCHAR(50),
	    RefRid               BIGINT,
	    CName                NVARCHAR(50),
	    BirthDate            DATE,
		IDNo                 VARCHAR(50),
	    MatchContent         NVARCHAR(100),
		CustType             VARCHAR(20),
		AgentCodeIn          VARCHAR(14),
		AgentCodeIn_Display  NVARCHAR(30)
   );

   CREATE TABLE #RequestCustInfo(
        RefTable             VARCHAR(50),
	    RefRid               BIGINT,
        CName                NVARCHAR(50),
	    BirthDate            DATE,
		IDNo                 VARCHAR(50),
   )

   INSERT INTO #RequestCustInfo
   SELECT
   @sRefTable AS RefTable,
   @sRefRid AS RefRid,
   ma.wCName AS CName,
   ma.wBirthDate AS BirthDate,
   ma.wIDNo AS IDNo
   FROM RollsMary.dbo.mAgent AS ma
   WHERE @sRefTable = 'mAgent' AND ma.RowID = @sRefRid
   UNION ALL
   SELECT
   @sRefTable AS RefTable,
   @sRefRid AS RefRid,
   c.CustName AS CName,
   c.BirthDate AS BirthDate,
   '' AS IDNo
   FROM dbo.Customer AS c
   WHERE @sRefTable = 'Customer' AND c.RowID = @sRefRid

   SET @sBirthDate = (SELECT TOP(1)BirthDate FROM #RequestCustInfo)
   SET @sCName = (SELECT TOP(1)CName FROM #RequestCustInfo)
   SET @sIDNo = (SELECT TOP(1)IDNo FROM #RequestCustInfo)

   --GetRelationList from Relation table
  ;With cteGrpByRelation AS (
	SELECT 
		rd.RelationRid,
		rd.RefTable,
		rd.RefRid
	FROM dbo.RelationDtl AS rd
	INNER JOIN dbo.Relation AS r ON rd.RelationRid = r.RowID
	WHERE rd.RecStatus = 'A'
	AND rd.RefTable = @sRefTable
	AND rd.RefRid = @sRefRid
	AND r.Relation IN ('SELF','NOTSELF') 
	GROUP BY rd.RelationRid, rd.RefTable, rd.RefRid
    ),
	cteRelationListByType AS (
	SELECT 
	    rd.RowID,
	    rd.RelationRid,
		r.Relation,
		rd.RefTable,
		rd.RefRid
	FROM dbo.RelationDtl AS rd
	INNER JOIN cteGrpByRelation AS cgbr ON rd.RelationRid = cgbr.RelationRid
	INNER JOIN dbo.Relation AS r ON rd.RelationRid = r.RowID
	WHERE rd.RecStatus = 'A'
	),cteRtn AS (
	SELECT 
	crbt.RowID,
	crbt.RelationRid,
	crbt.Relation,
	crbt.RefTable,
	crbt.RefRid,
	CASE WHEN crbt.RefTable = 'Customer' THEN c.CustName ELSE ma.wCName END AS CName,
    CASE WHEN crbt.RefTable = 'Customer' THEN c.BirthDate ELSE ma.wBirthDate END AS BirthDate,
	CASE WHEN crbt.RefTable = 'Customer' THEN ''ELSE ma.wIDNo END AS IDNo,
	'' AS MatchContent,       
	CASE WHEN crbt.RefTable = 'Customer' THEN 'CUST' ELSE 'AUTH' END AS CustType,           
	CASE WHEN crbt.RefTable = 'Customer' THEN ma2.wAgentCodeIn ELSE ma.wAgentCodeIn END AS AgentCodeIn,        
	CASE WHEN crbt.RefTable = 'Customer' THEN ma2.wAgentCode_Display ELSE ma.wAgentCode_Display END AS AgentCodeIn_Display
	FROM cteRelationListbyType AS crbt
	LEFT JOIN RollsMary.dbo.mAgent AS ma ON crbt.RefTable = 'mAgent' AND crbt.RefRid = ma.RowID
	LEFT JOIN dbo.CustomerRelate AS cr ON crbt.RefTable = 'Customer' AND crbt.RefRid = cr.CustomerRID
	LEFT JOIN RollsMary.dbo.mAgent AS ma2 ON cr.AgentCodeIn = ma2.wAgentCodeIn
	LEFT JOIN dbo.Customer AS c ON cr.CustomerRID = c.RowID
    WHERE crbt.RefTable <> @pRefTable or crbt.RefRid <> @pRefRid
	)
	INSERT INTO #RelationList
	SELECT 
	cteRtn.RowID,
	cteRtn.RelationRid,
	cteRtn.Relation,
	cteRtn.RefTable,
	cteRtn.RefRid,
	cteRtn.CName,
	cteRtn.BirthDate,
	cteRtn.IDNo,
	cteRtn.MatchContent,
	cteRtn.CustType,
	cteRtn.AgentCodeIn,
	cteRtn.AgentCodeIn_Display
	FROM cteRtn


	--GenSysRelationList
	IF @sRefTable = 'mAgent' BEGIN
		   ;WITH cteSysRelation AS (
		       SELECT
					0 AS RowID,
					0 AS RelationRid,
					'PENDING' AS Relation,
					'mAgent' AS RefTable,
					ma_Relate.RowID AS RefRid,
					ma_Relate.wCName AS CName,
					ma_Relate.wBirthDate AS BirthDate,
					ma_Relate.wIDNo AS IDNo,
					--CASE WHEN (ma.wIDNo = ma_Relate.wIDNo AND ma.wBirthDate = ma_Relate.wBirthDate AND ISNULL(ma.wIDNo,'')<>'') THEN 'IDNo/BirthDate' 
					--    ELSE CASE WHEN (ma.wIDNo <> ma_Relate.wIDNo AND ma.wBirthDate = ma_Relate.wBirthDate) THEN 'BirthDate' 
					--       ELSE CASE WHEN (ma.wIDNo = ma_Relate.wIDNo AND ma.wBirthDate <> ma_Relate.wBirthDate AND ISNULL(ma.wIDNo,'')<>'') THEN 'IDNo' 
					--	   END
                    --    END
                    --END AS MatchContent,
	                '' AS MatchContent,
					'AUTH' AS CustType,
					ma_Relate.wAgentCodeIn AS AgentCodeIn,
					ma_Relate.wAgentCode_Display AS AgentCodeIn_Display
			   FROM RollsMary.dbo.mAgent AS ma
			   INNER JOIN RollsMary.dbo.mAgent AS ma_Relate ON ma.RowID != ma_Relate.RowID 
			   AND ma.wCName = ma_Relate.wCName AND ((ma.wIDNo = ma_Relate.wIDNo AND ISNULL(ma.wIDNo,'')<>'') or ma.wBirthDate = ma_Relate.wBirthDate)
			   WHERE ma_Relate.wType = 'AUTH'
			   AND ma_Relate.wStatus = 'A'
			   AND ma_Relate.wAuthIdentity IN ('OWNER', 'BOSS', 'AUTH')
			   AND ma.RowID = @sRefRid
			   UNION ALL
			   SELECT 
			        0 AS RowID,
			        0 AS RelationRid,
			        'PENDING' AS Relation,
					'Customer' AS RefTable,
					c.RowID AS RefRid,
					c.CustName AS CName,
					c.BirthDate AS BirthDate,
					'' AS IDNo,
					'' AS MatchContent,
					'CUST' AS CustType,
					ma2.wAgentCodeIn AS AgentCodeIn,
					ma2.wAgentCode_Display AS AgentCodeIn_Display
			   FROM RollsMary.dbo.mAgent AS ma
			   INNER JOIN dbo.Customer AS c ON ma.wCName = c.CustName AND ma.wBirthDate = c.BirthDate
			   INNER JOIN dbo.CustomerRelate AS cr ON c.RowID = cr.CustomerRID
			   INNER JOIN RollsMary.dbo.mAgent AS ma2 ON ma2.wAgentCodeIn = cr.AgentCodeIn
			   WHERE c.RecStatus = 'A'
			   AND ma.RowID = @sRefRid
            )
			INSERT INTO #SysRelationList
			SELECT 
			csr.RowID,
			csr.RelationRid,
			csr.Relation,
			csr.RefTable,
			csr.RefRid,
			csr.CName,
			csr.BirthDate,
			csr.IDNo,
			csr.MatchContent,
			csr.CustType,
			csr.AgentCodeIn,
			csr.AgentCodeIn_Display
			FROM cteSysRelation csr
			LEFT JOIN #RelationList rl ON csr.RefTable = rl.RefTable AND csr.RefRid = rl.RefRid
			WHERE ISNULL(rl.RefRid,0)=0 
	   END
       
	   IF @sRefTable = 'Customer' BEGIN
		   ;WITH cteSysRelation AS (
		       SELECT
					0 AS RowID,
					0 AS RelationRid,
					'PENDING' AS Relation,
					'Customer' AS RefTable,
					c_Relate.RowID AS RefRid,
					c_Relate.CustName AS CName,
					c_Relate.BirthDate AS BirthDate,
					'' AS IDNo,
					'' AS MatchContent,
					'CUST' AS CustType,
					ma2.wAgentCodeIn AS AgentCodeIn,
					ma2.wAgentCode_Display AS AgentCodeIn_Display
			   FROM dbo.Customer AS c
	           INNER JOIN dbo.Customer AS c_Relate ON c.RowID != c_Relate.RowID
	           AND c.CustName = c_Relate.CustName AND c.BirthDate = c_Relate.BirthDate
			   INNER JOIN dbo.CustomerRelate AS cr ON c_Relate.RowID = cr.CustomerRID
			   INNER JOIN RollsMary.dbo.mAgent AS ma2 ON ma2.wAgentCodeIn = cr.AgentCodeIn
	           WHERE c_Relate.RecStatus = 'A'
	           AND c.RowID = @sRefRid
			   UNION ALL
			   SELECT 
			        0 AS RowID,
			        0 AS RelationRid,
			        'PENDING' AS Relation,
					'Customer' AS RefTable,
					c.RowID AS RefRid,
					c.CustName AS CName,
					c.BirthDate AS BirthDate,
					'' AS IDNo,
					'' AS MatchContent,
					'CUST' AS CustType,
					ma.wAgentCodeIn AS AgentCodeIn,
					ma.wAgentCode_Display AS AgentCodeIn_Display
			   FROM dbo.Customer AS c
			   INNER JOIN dbo.CustomerRelate AS cr ON cr.CustomerRID = c.RowID
 	           INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wCName = c.CustName AND ma.wBirthDate = c.BirthDate
               WHERE ma.wType = 'AUTH'
	           AND ma.wStatus = 'A'
	           AND ma.wAuthIdentity IN ('OWNER', 'BOSS', 'AUTH')
	           AND c.RowID = @sRefRid
            )
			INSERT INTO #SysRelationList
			SELECT 
			csr.RowID,
			csr.RelationRid,
			csr.Relation,
			csr.RefTable,
			csr.RefRid,
			csr.CName,
			csr.BirthDate,
			csr.IDNo,
			csr.MatchContent,
			csr.CustType,
			csr.AgentCodeIn,
			csr.AgentCodeIn_Display
			FROM cteSysRelation csr
			LEFT JOIN #RelationList rl ON csr.RefTable = rl.RefTable AND csr.RefRid = rl.RefRid
			WHERE ISNULL(rl.RefRid,0)=0 
	   END

	   ;WITH cteRelationRtn AS (
	        SELECT 
			rl.RowID,
			rl.RelationRid,
			rl.Relation,
			rl.RefTable,
			rl.RefRid,
			rl.CName,
			rl.BirthDate,
			rl.IDNo,
			rl.MatchContent,
			rl.CustType,
			rl.AgentCodeIn,
			rl.AgentCodeIn_Display
			FROM #RelationList AS rl
			UNION ALL
			SELECT 
			srl.RowID,
			srl.RelationRid,
			srl.Relation,
			srl.RefTable,
			srl.RefRid,
			srl.CName,
			srl.BirthDate,
			srl.IDNo,
			srl.MatchContent,
			srl.CustType,
			srl.AgentCodeIn,
			srl.AgentCodeIn_Display
			FROM #SysRelationList AS srl
	   )
	   SELECT 
	        rtn.RowID,
			rtn.RelationRid,
			rtn.Relation,
			rtn.RefTable,
			rtn.RefRid,
			rtn.CName,
			rtn.BirthDate,
			rtn.IDNo,
			CASE WHEN (rtn.IDNo = @sIDNo AND rtn.BirthDate = @sBirthDate AND ISNULL(@sIDNo,'')<>'' AND ISNULL(@sBirthDate,'')<>'') THEN 'IDNo/BirthDate' 
				 ELSE CASE WHEN ((rtn.IDNo <> @sIDNo OR ISNULL(@sIDNo,'')='') AND rtn.BirthDate = @sBirthDate AND ISNULL(@sBirthDate,'')<>'') THEN 'BirthDate' 
					  ELSE CASE WHEN (rtn.IDNo = @sIDNo AND (rtn.BirthDate <> @sBirthDate OR ISNULL(@sBirthDate,'')='') AND ISNULL(@sIDNo,'')<>'') THEN 'IDNo' 
					       ELSE ''
					  END
                 END
            END AS MatchContent,
			CustType,
			rtn.AgentCodeIn,
			rtn.AgentCodeIn_Display
	  FROM cteRelationRtn rtn
	  WHERE (rtn.Relation = @sRelation OR ISNULL(@sRelation,'') = '')
	   ORDER BY rtn.RowID 
       OFFSET @sPageSize * (@sPageNum - 1) ROWS
	   FETCH NEXT @sPageSize ROWS ONLY

	   IF OBJECT_ID('tempdb..#RelationList') IS NOT NULL 
		DROP TABLE #RelationList

		IF OBJECT_ID('tempdb..#SysRelationList') IS NOT NULL 
		DROP TABLE #SysRelationList

		IF OBJECT_ID('tempdb..#RequestCustInfo') IS NOT NULL 
		DROP TABLE #RequestCustInfo

END
GO
