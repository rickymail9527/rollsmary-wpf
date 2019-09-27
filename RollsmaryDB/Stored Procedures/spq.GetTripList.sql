SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTripList]
(
/*取得行程   版面：系統->行程管理
   EXEC  [spq].[GetTripList] '','','','O',1,30
*/	@pAgentCodeIn  VARCHAR(14),
	@pTripTitle    NVARCHAR(30),
	@pLocationGrp  VARCHAR(15),  --Location Grp
    @pStatus		CHAR(1), --O/C  Open/Close
	@pFromDateTime	DATETIME2,
	@pToDateTime	DATETIME2,
	@pLineGrp VARCHAR(50) ,
	@pPageNum INT = 1,
    @pPageSize INT = 999     
)
AS
    BEGIN
        SET NOCOUNT ON;
		
		SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
		SET @pTripTitle = ISNULL(@pTripTitle,'');
		SET @pLocationGrp = ISNULL(@pLocationGrp,'');
		SET @pStatus = ISNULL(@pStatus,' ')	;
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@pFromDateTime)

		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTrip VARCHAR(1);

		SET @sTable = 'eTrip';
		SET @sDateTime = @pFromDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchTrip OUTPUT;	--varchar(1)

        ;WITH    cteAllTrip AS (
					SELECT RowID, wAgentCodeIn, wTripTitle, wLocationGrp, wStartDateTime, wEndDateTime, wRemark, wUpdBy, wUpdDt,
					wStatus, wType, wTripType, wCreateDateTime, wCreateBy 
					FROM dbo.eTrip AS etd WITH (nolock)
					UNION ALL
					SELECT RowID, wAgentCodeIn, wTripTitle, wLocationGrp, wStartDateTime, wEndDateTime, wRemark, wUpdBy, wUpdDt,
					wStatus, wType, wTripType, wCreateDateTime, wCreateBy
					FROM arch.vwTrip AS vtd WITH (nolock) WHERE @sUseArchTrip = 'Y'
				),
				cteData
                  AS ( SELECT   t.RowID, t.wAgentCodeIn, t.wTripTitle, t.wLocationGrp, t.wStartDateTime, t.wEndDateTime, t.wRemark, t.wType, t.wTripType, t.wStatus, t.wCreateDateTime, t.wCreateBy, 
							t.wUpdBy, t.wUpdDt,u.wCName AS wUpdByCName, 'N' AS RecordState ,
							a.wAgentCode,a.wCName AS wAgentCName, a.wEName AS wAgentEName,a.wAgentCode_Display
						FROM cteAllTrip t  INNER JOIN
						     dbo.mAgent a WITH(NOLOCK) ON t.wAgentCodeIn = a.wAgentCodeIn  LEFT OUTER JOIN
							 dbo.mUsr  u WITH(NOLOCK) ON t.wUpdBy = u.RowID
						WHERE  (@pAgentCodeIn = '' OR t.wAgentCodeIn =@pAgentCodeIn) AND (@pStatus = ' ' OR t.wStatus = @pStatus)  AND
								(@pLocationGrp = '' OR t.wLocationGrp = @pLocationGrp) AND
						       ((@pFromDateTime IS NULL OR t.wStartDateTime >= @pFromDateTime) AND (@pToDateTime IS NULL OR t.wEndDateTime <= @pToDateTime ))   AND                                                       
							    (@pLineGrp = '' OR a.wLineGrp = @pLineGrp  OR  a.wViewGrp = @pLineGrp)  
								
                     ),
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;

GO
