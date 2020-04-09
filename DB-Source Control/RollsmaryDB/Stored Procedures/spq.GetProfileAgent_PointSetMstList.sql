SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_PointSetMstList]
(
 /*
 版面: OP#23173 積分期限設定管理 (master) List
 exec [spq].[GetProfileAgent_PointSetMstList] 'mac',10,''
 */
 	@pRegionGrp	VARCHAR(15), --地點
	@pCompNo	INT,  --公司
	@pCageCodeIn	VARCHAR (14)--Cage
)
AS
BEGIN
	SET NOCOUNT ON;
 --dbml
	 --/*
		DECLARE @sRtn AS TABLE (
			wRegionGrp VARCHAR(15),
			wLocGrp VARCHAR(15),
			wCompNo INT,
			wCageCodeIn VARCHAR(14)	,
			wCageName NVARCHAR(30),
			wType  varchar(10),--Share/NoShare
			wPointPeriod INT,
			wUpdByCName NVARCHAR(30),
			wUpdDt DATETIME2
			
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
					   wLocGrp,
                       wCompNo,
                       wCageCodeIn,
                       wCageName,
                       wType,
                       wPointPeriod,
                       wUpdByCName,
                       wUpdDt )
   VALUES ( @pRegionGrp,           -- wRegionGrp - varchar(15)
			'mac001',
            0,            -- wCompNo - int
            '10000000',           -- wCageCodeIn - varchar(14)
            N'韓國仁川',          -- wCageName - nvarchar(30)
            'SHARE',           -- wType - varchar(10)
            1,            -- wPointPeriod - int
            N'admin',          -- wUpdByCName - nvarchar(30)
            '2018-10-30 13:07:51.8992718' -- wUpdDt - datetime2
       ),
	
		   ( @pRegionGrp,           -- wRegionGrp - varchar(15)
				'mac001',
				0,            -- wCompNo - int
				'10000000',           -- wCageCodeIn - varchar(14)
				N'永利1',          -- wCageName - nvarchar(30)
				'NOSHARE',           -- wType - varchar(10)
				999,            -- wPointPeriod - int
				N'admin',          -- wUpdByCName - nvarchar(30)
				SYSDATETIME() -- wUpdDt - datetime2
		   ),
		   ( @pRegionGrp,           -- wRegionGrp - varchar(15)
			   'mac001',
				0,            -- wCompNo - int
				'10000000',           -- wCageCodeIn - varchar(14)
				N'新葡京',          -- wCageName - nvarchar(30)
				'SHARE',           -- wType - varchar(10)
				2,            -- wPointPeriod - int
				N'admin',          -- wUpdByCName - nvarchar(30)
				'2018-10-29 13:07:51.8992718' -- wUpdDt - datetime2
		   )


		SELECT * FROM @sRtn;

END
GO
