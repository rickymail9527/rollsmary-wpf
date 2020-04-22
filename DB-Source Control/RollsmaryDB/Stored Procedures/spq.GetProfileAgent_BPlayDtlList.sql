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
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'CASH'    -- wMarker_Condition - varchar(10)
	    ),
		( 'mac',   -- wRegionGrp - varchar(15)
	         N'澳門',  -- wGroupName - nvarchar(20)
	         'mac001',   -- RegionSet - varchar(100)
	         N'凱旋門',  -- wRegionSetName - nvarchar(500)
	         'CNY',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'CASH'    -- wMarker_Condition - varchar(10)
	    ),
		( 'mac',   -- wRegionGrp - varchar(15)
	         N'澳門',  -- wGroupName - nvarchar(20)
	         'mac002',   -- RegionSet - varchar(100)
	         N'新濠鋒',  -- wRegionSetName - nvarchar(500)
	         'HKD',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'CASH'    -- wMarker_Condition - varchar(10)
	    ),
		( 'mac',   -- wRegionGrp - varchar(15)
	         N'澳門',  -- wGroupName - nvarchar(20)
	         'mac002',   -- RegionSet - varchar(100)
	         N'新濠鋒',  -- wRegionSetName - nvarchar(500)
	         'CNY',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'CASH'    -- wMarker_Condition - varchar(10)
	    ),
		( 'korea',   -- wRegionGrp - varchar(15)
	         N'澳門',  -- wGroupName - nvarchar(20)
	         'mac001',   -- RegionSet - varchar(100)
	         N'韓國華克,仁川',  -- wRegionSetName - nvarchar(500)
	         'KRW',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'korea',   -- wRegionGrp - varchar(15)
	         N'澳門',  -- wGroupName - nvarchar(20)
	         'mac001',   -- RegionSet - varchar(100)
	         N'韓國華克,仁川',  -- wRegionSetName - nvarchar(500)
	         'CNY',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'mac',   -- wRegionGrp - varchar(15)
	         N'澳洲',  -- wGroupName - nvarchar(20)
	         'mac002',   -- RegionSet - varchar(100)
	         N'墨爾本皇冠,悉尼星港城',  -- wRegionSetName - nvarchar(500)
	         'AUD',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'mac',   -- wRegionGrp - varchar(15)
	         N'澳洲',  -- wGroupName - nvarchar(20)
	         'mac002',   -- RegionSet - varchar(100)
	         N'墨爾本皇冠,悉尼星港城',  -- wRegionSetName - nvarchar(500)
	         'HKD',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'mac',   -- wRegionGrp - varchar(15)
	         N'澳洲',  -- wGroupName - nvarchar(20)
	         'mac002',   -- RegionSet - varchar(100)
	         N'墨爾本皇冠,悉尼星港城',  -- wRegionSetName - nvarchar(500)
	         'CNY',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'vietnam',   -- wRegionGrp - varchar(15)
	         N'越南',  -- wGroupName - nvarchar(20)
	         'mac002',   -- RegionSet - varchar(100)
	         N'越南皇冠',  -- wRegionSetName - nvarchar(500)
	         'HKD',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         '-',   -- wCash_MaxRateDefault - varchar(10)
	         45, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         '-',   -- wMarker_MaxRateDefault - varchar(10)
	         45, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'vietnam',   -- wRegionGrp - varchar(15)
	         N'越南',  -- wGroupName - nvarchar(20)
	         'mac002',   -- RegionSet - varchar(100)
	         N'越南皇冠',  -- wRegionSetName - nvarchar(500)
	         'CNY',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         '-',   -- wCash_MaxRateDefault - varchar(10)
	         50, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         '-',   -- wMarker_MaxRateDefault - varchar(10)
	         50, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'philippines',   -- wRegionGrp - varchar(15)
	         N'卡卡灣',  -- wGroupName - nvarchar(20)
	         'philip02',   -- RegionSet - varchar(100)
	         N'卡卡灣',  -- wRegionSetName - nvarchar(500)
	         'CNY',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'philippines',   -- wRegionGrp - varchar(15)
	         N'馬尼拉',  -- wGroupName - nvarchar(20)
	         'philip02',   -- RegionSet - varchar(100)
	         N'新濠,晨麗,岡田',  -- wRegionSetName - nvarchar(500)
	         'PHP',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'philippines',   -- wRegionGrp - varchar(15)
	         N'馬尼拉',  -- wGroupName - nvarchar(20)
	         'philip02',   -- RegionSet - varchar(100)
	         N'新濠,晨麗,岡田',  -- wRegionSetName - nvarchar(500)
	         'TWD',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'philippines',   -- wRegionGrp - varchar(15)
	         N'馬尼拉',  -- wGroupName - nvarchar(20)
	         'philip02',   -- RegionSet - varchar(100)
	         N'新濠,晨麗,岡田',  -- wRegionSetName - nvarchar(500)
	         'HKD',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         '-',   -- wMarker_MaxRateDefault - varchar(10)
	         88, -- wMarker_MaxRate - decimal(10, 2)
	         'CASH'    -- wMarker_Condition - varchar(10)
	    ),
		( 'philippines',   -- wRegionGrp - varchar(15)
	         N'馬尼拉',  -- wGroupName - nvarchar(20)
	         'philip02',   -- RegionSet - varchar(100)
	         N'新濠,晨麗,岡田',  -- wRegionSetName - nvarchar(500)
	         'RMB',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         '-',   -- wMarker_MaxRateDefault - varchar(10)
	         90, -- wMarker_MaxRate - decimal(10, 2)
	         'CASH'    -- wMarker_Condition - varchar(10)
	    ),
		( 'philippines',   -- wRegionGrp - varchar(15)
	         N'柬埔寨',  -- wGroupName - nvarchar(20)
	         'cambodia',   -- RegionSet - varchar(100)
	         N'柬埔寨金界',  -- wRegionSetName - nvarchar(500)
	         'USD',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'philippines',   -- wRegionGrp - varchar(15)
	         N'柬埔寨',  -- wGroupName - nvarchar(20)
	         'cambodia',   -- RegionSet - varchar(100)
	         N'柬埔寨金界',  -- wRegionSetName - nvarchar(500)
	         'HKD',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    ),
		( 'philippines',   -- wRegionGrp - varchar(15)
	         N'柬埔寨',  -- wGroupName - nvarchar(20)
	         'cambodia',   -- RegionSet - varchar(100)
	         N'柬埔寨金界',  -- wRegionSetName - nvarchar(500)
	         'CNY',   -- wCurrCode - varchar(3)
	         'Y',   -- wIsAllowSecretPlay - varchar(1)
	         'DEFAULT',   -- wCash_MaxRateDefault - varchar(10)
	         NULL, -- wCash_MaxRate - decimal(10, 2)
	         'CASH',   -- wCash_Condition - varchar(10)
	         'DEFAULT',   -- wMarker_MaxRateDefault - varchar(10)
	         NULL, -- wMarker_MaxRate - decimal(10, 2)
	         'MARKER'    -- wMarker_Condition - varchar(10)
	    )

	SELECT * FROM @sRtn;

END
GO
