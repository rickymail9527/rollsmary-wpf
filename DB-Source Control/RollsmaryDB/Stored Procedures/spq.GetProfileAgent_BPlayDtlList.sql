SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_BPlayDtlList]
(
/*
	版面: OP#23173 Agent 個人化設定Dtl-> Tab B佣
	EXEC [spq].[GetProfileAgent_BPlayDtlList] 'BPLAY', ''
*/
	@pSetType	VARCHAR(30), --BPLAY  B佣
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	--dbml
	DECLARE @sRtn AS TABLE(
		wRegionGrp VARCHAR(15),
		wGroupName NVARCHAR(20),--地點
		RegionSet VARCHAR(100),
		wRegionSetName NVARCHAR(500),--場地
		wCurrCode VARCHAR(3),--貨幣
		wIsAllowSecretPlay VARCHAR(1),--Y/N 可偷食
		wCash_MaxRateDefault VARCHAR(10),--'DEFAULT'/'-'
		wCash_MaxRate DECIMAL(10,2), --最高佔成
		wCash_Condition VARCHAR(10),--'CASH' / 'MARKER'
		wMarker_MaxRateDefault VARCHAR(10),--'DEFAULT'/'-'
		wMarker_MaxRate DECIMAL(10,2), --最高佔成
		wMarker_Condition VARCHAR(10)--'CASH' / 'MARKER'
	);

	INSERT INTO @sRtn ( wRegionGrp,
	                    wGroupName,
	                    RegionSet,
	                    wRegionSetName,
	                    wCurrCode,
	                    wIsAllowSecretPlay,
	                    wCash_MaxRateDefault,
	                    wCash_MaxRate,
	                    wCash_Condition,
	                    wMarker_MaxRateDefault,
	                    wMarker_MaxRate,
	                    wMarker_Condition )
	VALUES ( 'mac',   -- wRegionGrp - varchar(15)
	         N'澳門',  -- wGroupName - nvarchar(20)
	         'mac001',   -- RegionSet - varchar(100)
	         N'凱旋門',  -- wRegionSetName - nvarchar(500)
	         'HKD',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         '-',   -- wMarker_MaxRateDefault - varchar(10)
	         30, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'mac',   -- wRegionGrp - varchar(15)
	         N'澳門',  -- wGroupName - nvarchar(20)
	         'mac001',   -- RegionSet - varchar(100)
	         N'凱旋門',  -- wRegionSetName - nvarchar(500)
	         'HKD',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         '-',   -- wCash_MaxRateDefault - varchar(10)
	         20, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         '-',   -- wMarker_MaxRateDefault - varchar(10)
	         30, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    )


	SELECT * FROM @sRtn;

END
GO
