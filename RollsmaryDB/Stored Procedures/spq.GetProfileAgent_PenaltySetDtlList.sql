SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_PenaltySetDtlList]
(
/*
	版面: OP#23173 Agent 個人化設定Dtl-> Tab 罰息設定
	exec [spq].[GetProfileAgent_PenaltySetDtlList] 'PENALTYSET', ''
*/
	@pSetType	VARCHAR(30), --PENALTYSET  罰息設定
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	--dbml
	DECLARE @sRtn AS TABLE(
		wRegionGrp VARCHAR(15),
		wGroupName NVARCHAR(20),--地點
		wCurrCode VARCHAR(3),--貨幣
        wMthEnd_CreditDay INT,--月息來源->本戶天期
		wMthEnd_PenaltyRate DECIMAL(18,4), --本戶息率
		wOther_CreditDay INT, --其他來源->本戶天期
		wOther_PenaltyRate DECIMAL(18,4),--本戶息率
		wDnMthEnd_CreditDay INT,--月息來源->下線天期
		wDnMthEnd_PenaltyRate DECIMAL(18,4), --下線息率
		wDnOther_CreditDay INT, --其他來源->下線天期
		wDnOther_PenaltyRate DECIMAL(18,4),--下線息率
		wRmark NVARCHAR(500)
	);

	INSERT INTO @sRtn ( wRegionGrp,
	                    wGroupName,
	                    wCurrCode,
	                    wMthEnd_CreditDay,
	                    wMthEnd_PenaltyRate,
	                    wOther_CreditDay,
	                    wOther_PenaltyRate,
	                    wDnMthEnd_CreditDay,
	                    wDnMthEnd_PenaltyRate,
	                    wDnOther_CreditDay,
	                    wDnOther_PenaltyRate,
	                    wRmark )
	VALUES ( 'Mac01',   -- wRegionGrp - varchar(15)
	         N'澳門',  -- wGroupName - nvarchar(20)
	         'HKD',   -- wCurrCode - varchar(3)
	         25,    -- wMthEnd_CreditDay - int
	         1, -- wMthEnd_PenaltyRate - decimal(18, 4)
	         20,    -- wOther_CreditDay - int
	         1, -- wOther_PenaltyRate - decimal(18, 4)
	         20,    -- wDnMthEnd_CreditDay - int
	         2, -- wDnMthEnd_PenaltyRate - decimal(18, 4)
	         20,    -- wDnOther_CreditDay - int
	         2, -- wDnOther_PenaltyRate - decimal(18, 4)
	         N''   -- wRmark - nvarchar(500)
	    ),
		( 'Mac01',   -- wRegionGrp - varchar(15)
	         N'澳門',  -- wGroupName - nvarchar(20)
	         'CNY',   -- wCurrCode - varchar(3)
	         30,    -- wMthEnd_CreditDay - int
	         1, -- wMthEnd_PenaltyRate - decimal(18, 4)
	         20,    -- wOther_CreditDay - int
	         1, -- wOther_PenaltyRate - decimal(18, 4)
	         20,    -- wDnMthEnd_CreditDay - int
	         2, -- wDnMthEnd_PenaltyRate - decimal(18, 4)
	         20,    -- wDnOther_CreditDay - int
	         2, -- wDnOther_PenaltyRate - decimal(18, 4)
	         N''   -- wRmark - nvarchar(500)
	    )

	SELECT * FROM @sRtn;

END
GO
