SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptMLookUp 10,'A','','','',0,''
-- spqGetRptMLookUp '','PROVI',''
CREATE PROCEDURE [spq].[GetRptLookUp]
(
	@pUserLineGrp nvarchar(10),
	@pType				as varchar(15),
	@pCode				as varchar(30)
)
AS
BEGIN
	SET @pUserLineGrp = ISNULL(@pUserLineGrp,'');
	SET @pType = ISNULL(@pType,'');
	SET @pCode = ISNULL(@pCode,'');
	SELECT RowID, wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode 
		FROM mLookUp
		WHERE (@pUserLineGrp = wUserLineGrp OR @pUserLineGrp = '')
			  AND (@pType = wType OR @pType = '')
			  AND (@pCode = wCode OR @pCode = '');
END


GO
