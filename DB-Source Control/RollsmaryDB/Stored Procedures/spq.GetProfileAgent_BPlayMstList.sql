SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_BPlayMstList]
(
 /*
 版面: OP#23173 B數條件管理 (master) List
 exec [spq].[GetProfileAgent_BPlayMstList] 'mac',10,'',''
 */
 	@pRegionGrp	VARCHAR(15), --地點
	@pCompNo	INT,  --公司
	@pCageCodeIn	VARCHAR (14),--Cage
	@pCurrCode VARCHAR(3) --貨幣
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
			wCurrCode VARCHAR(3),
			wCash_MaxRate DECIMAL(10,2),
			wMarker_MaxRate DECIMAL(10,2),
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
	                    wCurrCode,
	                    wCash_MaxRate,
	                    wMarker_MaxRate,
	                    wUpdByCName,
	                    wUpdDt )
	VALUES ( @pRegionGrp,           -- wRegionGrp - varchar(15)
			'mac001',
	         0,            -- wCompNo - int
	         '10000100',           -- wCageCodeIn - varchar(14)
	         N'凱旋門',          -- wCageName - nvarchar(30)
	         'HKD',           -- wCurrCode - varchar(3)
	         50,         -- wCash_MaxRate - decimal(10, 2)
	         50,         -- wMarker_MaxRate - decimal(10, 2)
	         N'Admin',          -- wUpdByCName - nvarchar(30)
	         SYSDATETIME() -- wUpdDt - datetime2
	    ),
		( @pRegionGrp,           -- wRegionGrp - varchar(15)
			'mac001',
	         0,            -- wCompNo - int
	         '10000100',           -- wCageCodeIn - varchar(14)
	         N'凱旋門',          -- wCageName - nvarchar(30)
	         'CNY',           -- wCurrCode - varchar(3)
	         50,         -- wCash_MaxRate - decimal(10, 2)
	         50,         -- wMarker_MaxRate - decimal(10, 2)
	         N'Admin',          -- wUpdByCName - nvarchar(30)
	         SYSDATETIME() -- wUpdDt - datetime2
	    )

   

		SELECT * FROM @sRtn;

END
GO
