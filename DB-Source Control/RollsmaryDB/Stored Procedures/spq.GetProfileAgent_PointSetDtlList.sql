SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_PointSetDtlList]
(
 /*
 版面: OP#23173 Agent 個人化設定Dtl->Tab積分期限
 exec [spq].[GetProfileAgent_PointSetDtlList] '1000010180'
 */
 @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
 --dbml
	 --/*
		DECLARE @sRtn AS TABLE (
			wAgentCodeIn VARCHAR(14),			
			wRegionGrp VARCHAR(15),
			wGroupName NVARCHAR(20),
			wLocSeq INT,
			wType  varchar(10),--Share/NoShare
			wPointPeriod int
			
		)

		--SELECT * FROM @sRtn RETURN;
	--*/

	INSERT INTO @sRtn ( wAgentCodeIn,
	                    wRegionGrp,
	                    wGroupName,
	                    wLocSeq,
	                    wType,
	                    wPointPeriod )
	VALUES 
	--( @pAgentCodeIn,  -- wAgentCodeIn - varchar(14)
	--         'MACAU',  -- wRegionGrp - varchar(15)
	--         N'澳門', -- wGroupName - nvarchar(20)
	--         0,   -- wLocSeq - int
	--         'SHARE',  -- wType - varchar(10)
	--         99    -- wPointPeriod - int
	--    ),
		( @pAgentCodeIn,  -- wAgentCodeIn - varchar(14)
	         'PHILIP',  -- wRegionGrp - varchar(15)
	         N'菲律賓', -- wGroupName - nvarchar(20)
	         2,   -- wLocSeq - int
	         'SHARE',  -- wType - varchar(10)
	         1    -- wPointPeriod - int
	    ),
		( @pAgentCodeIn,  -- wAgentCodeIn - varchar(14)
	         '--',  -- wRegionGrp - varchar(15)
	         N'澳洲', -- wGroupName - nvarchar(20)
	         3,   -- wLocSeq - int
	         'SHARE',  -- wType - varchar(10)
	         1    -- wPointPeriod - int
	    ),
		( @pAgentCodeIn,  -- wAgentCodeIn - varchar(14)
	         'KR',  -- wRegionGrp - varchar(15)
	         N'韓國', -- wGroupName - nvarchar(20)
	         4,   -- wLocSeq - int
	         'SHARE',  -- wType - varchar(10)
	         1    -- wPointPeriod - int
	    ),
		( @pAgentCodeIn,  -- wAgentCodeIn - varchar(14)
	         'VIETNAM',  -- wRegionGrp - varchar(15)
	         N'越南', -- wGroupName - nvarchar(20)
	         5,   -- wLocSeq - int
	         'SHARE',  -- wType - varchar(10)
	         1    -- wPointPeriod - int
	    ),
		( @pAgentCodeIn,  -- wAgentCodeIn - varchar(14)
	         'CAMBODIA',  -- wRegionGrp - varchar(15)
	         N'柬埔寨', -- wGroupName - nvarchar(20)
	         6,   -- wLocSeq - int
	         'SHARE',  -- wType - varchar(10)
	         1    -- wPointPeriod - int
	    );


		SELECT * FROM @sRtn;

END
GO
