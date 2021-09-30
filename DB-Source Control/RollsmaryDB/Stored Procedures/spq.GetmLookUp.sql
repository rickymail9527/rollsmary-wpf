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
	
	SELECT	mlu.RowID ,
            mlu.wType ,
            mlu.wCode ,
            mlu.wSeqNo ,
            mlu.wTitle ,
            mlu.wDescr ,
            mlu.wActive ,
            mlu.wUpdBy ,
            mlu.wUpdDt ,
            mlu.wUserLineGrp ,
            mlu.wParentCode ,
            mlu.wCanEdit ,
            mlu.wCanSelect	
	FROM 
		dbo.mLookUp mlu 
	WHERE  
		(@pType IS NULL OR (mlu.wType = @pType)) 
		AND (@pUserLineGrp IS NULL OR (mlu.wUserLineGrp = @pUserLineGrp)) 
		AND mlu.wActive = 'Y'
	ORDER BY mlu.wSeqNo

END



GO
