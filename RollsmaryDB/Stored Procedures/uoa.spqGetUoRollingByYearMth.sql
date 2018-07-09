SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoRollingByYearMth]
(
	--account_A11_part1
    --exec spqGetUoRollingByYearMth '7000013892', '2012','12'
    @pAgentCodeIn varchar(14),
    @pYear varchar(4),
    @pMonth varchar(2),
	@pCurrCode varchar(3),
	@pLocationGrp varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON;
    DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)

	SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END


    SELECT
    	rtd.wCompNo, c.wCName AS wCompCName, 
		wRolling = SUM(
		case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
			rtd.wRollingHKD
		else
			rtd.wRolling
		end)
    FROM
    	eRollTranDtl rtd WITH (NOLOCK)
    INNER JOIN
    	eRollTran rt WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
    INNER JOIN
    	mCompany c ON rtd.wCompNo = c.wCompNo
    WHERE
    	rt.wAgentCodeIn = @pAgentCodeIn
    AND
    	rtd.wYear = @pYear
    AND
    	rtd.wMonth = @pMonth
	AND 
	    c.wStatus = 'A' and c.wNotForRolling = 0
	AND 
		ISNULL(rt.wShowType,'') in ('','BX','E')
	AND
		(rtd.wCurrCode = @pCurrCode or @pCurrCode = '')
	AND 
		(c.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
    GROUP BY
    	rtd.wCompNo, c.wCName, c.wSortSeq
    ORDER BY
    	c.wSortSeq
    
END



GO
