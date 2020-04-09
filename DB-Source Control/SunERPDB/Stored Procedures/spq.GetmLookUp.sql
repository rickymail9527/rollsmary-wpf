SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetmLookUp] (
	@pType VARCHAR(15) = NULL,
	@pUserLineGrp NVARCHAR(20) = NULL
	/*
		exec [spq].[GetmLookUp]
		exec [spq].[GetmLookUp] 'VIP_PAYMETHOD'

	*/
)

AS
BEGIN
	SET NOCOUNT ON;
	DECLARE 
	@sType VARCHAR(15) = @pType,
	@sUserLineGrp NVARCHAR(20) = @pUserLineGrp

	SELECT	mlu.RowID ,
            mlu.wType ,
            mlu.wCode ,
            ISNULL(mlu.wSeqNo, 0) AS wSeqNo ,
            ISNULL(mlu.wTitle, '') AS wTitle ,
            ISNULL(mlu.wDescr, '') AS wDescr ,
            mlu.wActive ,
            mlu.wUpdBy ,
            mlu.wUpdDt ,
            mlu.wUserLineGrp ,
            ISNULL(mlu.wParentCode, '') AS wParentCode ,
            mlu.wCanEdit ,
            mlu.wCanSelect	
	FROM 
		RollsMary.dbo.mLookUp mlu 
	WHERE  
		(@pType IS NULL OR (mlu.wType = @sType)) 
		AND (@pUserLineGrp IS NULL OR (mlu.wUserLineGrp = @sUserLineGrp)) 
		AND mlu.wActive = 'Y'
	ORDER BY mlu.wSeqNo

END



GO
