SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysRelationList]
(
	@pRefTable		VARCHAR(20),
	@pRefRid        BIGINT,
	@pIsSamePerson  CHAR(1),   --Y:同一個,N:唔同,P:可能同一個    
	@pPageSize		INT = 999,
	@pPageNum		INT = 1

)
AS
BEGIN
	DECLARE
		@sRefTable		    VARCHAR(20) = @pRefTable,
	    @sRefRid            BIGINT = @pRefRid,
		@sIsSamePerson      CHAR(1) = @pIsSamePerson,
		@sPageSize		    INT = @pPageSize,
		@sPageNum 		    INT = @pPageNum,
		@sCName             NVARCHAR(50),
		@swIDNo             VARCHAR(50),
		@sBirthDate         DATE;

   CREATE TABLE #SysRelationList(
        RefRID		    BIGINT,
		RefTable        VARCHAR(50),
		CustomerID		VARCHAR(14),
		CName			NVARCHAR(50),
		BirthDate       DATE,
		IDNo            VARCHAR(50)
   )

   IF @sRefTable = 'mAgent' BEGIN
      INSERT INTO #SysRelationList
		(
		    RefRID,
			RefTable,
		    CustomerID,
		    CName,
		    BirthDate, 
		    IDNo
	    )
	   SELECT 
	   ma_Relate.RowID,
	   'mAgent',
	   '',
	   ma_Relate.wCName,
	   ma_Relate.wBirthDate,
	   ma_Relate.wIDNo
	   FROM RollsMary.dbo.mAgent AS ma
	   INNER JOIN RollsMary.dbo.mAgent AS ma_Relate ON ma.RowID != ma_Relate.RowID
	   AND ma.wCName = ma_Relate.wCName AND (ma.wIDNo = ma_Relate.wIDNo AND ma.wBirthDate = ma_Relate.wBirthDate)
	   WHERE ma_Relate.wType = 'AUTH'
	   AND ma_Relate.wStatus = 'A'
	   AND ma_Relate.wAuthIdentity IN ('OWNER', 'BOSS', 'AUTH')
	   AND @sIsSamePerson = 'Y'
	   AND ma.RowID = @sRefRid
	   UNION ALL
       SELECT 
	   c.RowID,
	   'Customer',
	   c.CustomerID,
	   c.CustName,
	   c.BirthDate,
	   ''
	   FROM RollsMary.dbo.mAgent AS ma
	   INNER JOIN dbo.Customer AS c ON ma.wCName = c.CustName AND ma.wBirthDate = c.BirthDate
       WHERE c.RecStatus = 'A'
	   AND ma.RowID = @sRefRid
	   AND @sIsSamePerson = 'Y'
	   UNION ALL
	   SELECT 
	   ma_Relate.RowID,
	   'mAgent',
	   '',
	   ma_Relate.wCName,
	   ma_Relate.wBirthDate,
	   ma_Relate.wIDNo
	   FROM RollsMary.dbo.mAgent AS ma
	   INNER JOIN RollsMary.dbo.mAgent AS ma_Relate ON ma.RowID != ma_Relate.RowID
	   AND (ma.wCName <> ma_Relate.wCName or ma.wBirthDate <> ma_Relate.wBirthDate)
	   WHERE ma_Relate.wType = 'AUTH'
	   AND ma_Relate.wStatus = 'A'
	   AND ma_Relate.wAuthIdentity IN ('OWNER', 'BOSS', 'AUTH')
	   AND @sIsSamePerson = 'N'
	   AND ma.RowID = @sRefRid
	   UNION ALL
       SELECT 
	   c.RowID,
	   'Customer',
	   c.CustomerID,
	   c.CustName,
	   c.BirthDate,
	   ''
	   FROM RollsMary.dbo.mAgent AS ma
	   INNER JOIN dbo.Customer AS c ON (ma.wCName <> c.CustName or ma.wBirthDate <> c.BirthDate)
       WHERE c.RecStatus = 'A'
	   AND ma.RowID = @sRefRid
	   AND @sIsSamePerson = 'N'
   END
   ELSE
   BEGIN
      INSERT INTO #SysRelationList
		(
		    RefRID,
			RefTable,
		    CustomerID,
		    CName,
		    BirthDate, 
		    IDNo
	    )
	   SELECT 
	   c_Relate.RowID,
	   'Customer',
	   c_Relate.CustomerID,
	   c_Relate.CustName,
	   c_Relate.BirthDate,
	   ''
	   FROM dbo.Customer AS c
	   INNER JOIN dbo.Customer AS c_Relate ON c.RowID != c_Relate.RowID
	   AND c.CustName = c_Relate.CustName AND c.BirthDate = c_Relate.BirthDate
	   WHERE c_Relate.RecStatus = 'A'
	   AND @sIsSamePerson = 'Y'
	   AND c.RowID = @sRefRid
	   UNION ALL
       SELECT 
	   ma.RowID,
	   'mAgent',
	   '',
	   ma.wCName,
	   ma.wBirthDate,
	   ma.wIDNo
	   FROM dbo.Customer AS c
	   INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wCName = c.CustName AND ma.wBirthDate = c.BirthDate
       WHERE ma.wType = 'AUTH'
	   AND ma.wStatus = 'A'
	   AND ma.wAuthIdentity IN ('OWNER', 'BOSS', 'AUTH')
	   AND @sIsSamePerson = 'Y'
	   AND c.RowID = @sRefRid
	   UNION ALL
	   SELECT 
	   c_Relate.RowID,
	   'Customer',
	   c_Relate.CustomerID,
	   c_Relate.CustName,
	   c_Relate.BirthDate,
	   ''
	   FROM dbo.Customer AS c
	   INNER JOIN dbo.Customer AS c_Relate ON c.RowID <> c_Relate.RowID
	   AND (c.CustName <> c_Relate.CustName OR c.BirthDate <> c_Relate.BirthDate)
	   WHERE 
	   c_Relate.RecStatus = 'A'
	   AND @sIsSamePerson = 'N'
	   AND c.RowID = @sRefRid
	   UNION ALL
       SELECT 
	   ma.RowID,
	   'mAgent',
	   '',
	   ma.wCName,
	   ma.wBirthDate,
	   ''
	   FROM dbo.Customer AS c
	   INNER JOIN RollsMary.dbo.mAgent AS ma ON (ma.wCName <> c.CustName OR ma.wBirthDate <> c.BirthDate)
       WHERE ma.wType = 'AUTH'
	   AND ma.wStatus = 'A'
	   AND ma.wAuthIdentity IN ('OWNER', 'BOSS', 'AUTH')
	   AND c.RowID = @sRefRid
	   AND @sIsSamePerson = 'N'
   END

   SELECT 
		srl.RefRID,
		srl.RefTable,
		srl.CustomerID,
		srl.CName,
		srl.BirthDate, 
		srl.IDNo
	FROM #SysRelationList srl
	ORDER BY srl.RefRID 
    OFFSET @sPageSize * (@sPageNum - 1) ROWS
	FETCH NEXT @sPageSize ROWS ONLY

	IF OBJECT_ID('tempdb..#SysRelationList') IS NOT NULL 
		DROP TABLE #SysRelationList
   
      
END
GO
