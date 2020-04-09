SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_PointSetMstDtlList]
(
 /*
 版面: OP#23173 積分期限設定管理 (master) Dtl List
 exec [spq].[GetProfileAgent_PointSetMstDtlList] 'mac001'
 */
	@pLocGrp VARCHAR(15) --按一組編輯
)
AS
BEGIN
	SET NOCOUNT ON;
 --dbml
	 --/*
		DECLARE @sRtn AS TABLE (
			wRegionGrp VARCHAR(15),
			wGroupName NVARCHAR(30),
			wType  varchar(10),--SHARE/NOSHARE
			wPointPeriod INT
			
		);

		--SELECT * FROM @sRtn RETURN;
	--*/
  -- ;WITH cteComp AS (
	 -- SELECT @pRegionGrp AS wRegionGrp,
		--	 c.wCompNo,
		--	 cg.wCName AS  wCageName,
		--from dbo.mCompany c INNER JOIN
		--   dbo.mCage cg on c.wCompNo = cg.wCompNo
		--where c.wLocationGrp = @pRegionGrp
  -- )

   INSERT INTO @sRtn ( wRegionGrp,
                       wGroupName,
                       wType,
                       wPointPeriod )
   VALUES ( 'mac',  -- wRegionGrp - varchar(15)
            N'韓國仁川', -- wGroupName - nvarchar(30)
            'SHARE',  -- wType - varchar(10)
            1    -- wPointPeriod - int
       ),( 'mac',  -- wRegionGrp - varchar(15)
            N'永利1', -- wGroupName - nvarchar(30)
            'NOSHARE',  -- wType - varchar(10)
            999    -- wPointPeriod - int
       ),( 'ph',  -- wRegionGrp - varchar(15)
            N'新葡京', -- wGroupName - nvarchar(30)
            'SHARE',  -- wType - varchar(10)
            2    -- wPointPeriod - int
       )


		SELECT * FROM @sRtn;

END
GO
