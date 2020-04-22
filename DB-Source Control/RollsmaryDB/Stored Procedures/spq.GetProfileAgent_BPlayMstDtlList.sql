SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_BPlayMstDtlList]
(
 /*
 版面: OP#23173 B數條件管理 (master) List
 exec [spq].[GetProfileAgent_BPlayMstDtlList] 'mac001'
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
			wLocGrp VARCHAR(15),
			wCurrCode VARCHAR(3),
			wCash_MaxRate DECIMAL(10,2),
			wMarker_MaxRate DECIMAL(10,2)
			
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
	                    wCurrCode,
	                    wCash_MaxRate,
	                    wMarker_MaxRate )
	VALUES ( '',           -- wRegionGrp - varchar(15)
			'mac001',	   
	         'HKD',           -- wCurrCode - varchar(3)
	         50,         -- wCash_MaxRate - decimal(10, 2)
	         50         -- wMarker_MaxRate - decimal(10, 2)
	    ),
		( '',           -- wRegionGrp - varchar(15)
			'mac001',	     
	         'CNY',           -- wCurrCode - varchar(3)
	         50,         -- wCash_MaxRate - decimal(10, 2)
	         50         -- wMarker_MaxRate - decimal(10, 2)
	    )

   

		SELECT * FROM @sRtn;

END
GO
