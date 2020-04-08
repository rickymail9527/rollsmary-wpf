SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPropsChipTran] (
/*
 exec [spq].[GetPropsChipTran] 0, '',NULL,1,'',''
*/
    @pCompNo	  INT
    ,@pCageCodeIn VARCHAR(14)
    ,@pDate	  DATE
    ,@pShift	  CHAR(1)
    ,@pChipCode	  VARCHAR(10)
    ,@pCurrCode	  VARCHAR(3)
	,@pBeginDt		DATETIME2 
	,@pEndDt		DATETIME2 
	,@pPageNum INT = 1
    ,@pPageSize INT = 999     
)
AS
BEGIN
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	--DECLARE @result TABLE (
	--	RowID BIGINT,
	--	wCompNo INT,
	--	wCageCodeIn VARCHAR,
	--	wCageCName NVARCHAR,
	--	wEPlayType VARCHAR,
	--	wType VARCHAR,
	--	wDate DATE,
	--	wCurDateTime DATETIME2,
	--	wShift CHAR,
	--	wTranType VARCHAR,
	--	wChipCode VARCHAR,
	--	wCurrCode VARCHAR,
	--	wAmount NUMERIC,
	--	wRollTranRid BIGINT,
	--	wResponseStatus CHAR,
	--	wRemark NVARCHAR,
	--	wUpdBy BIGINT,
	--	wUpdByCName NVARCHAR,
	--	wUpdDt DATETIME2,
	--	RecordCount INT
	--)
	--SELECT * FROM @result
	--RETURN;
	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchPropsChipTran VARCHAR(1);

		SET @sTable = 'ePropsChipTran';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchPropsChipTran OUTPUT;	--varchar(1)
------------------------------------------------------------------------

    ;WITH cteAllPropsChipTran AS
    (
	   SELECT
		  epct.RowID,
		  epct.wCompNo,
		  epct.wCageCodeIn,
		  epct.wEPlayType, --2019-02-19 OP#25666 Feature [SCM] 因聯盟E城後晨麗只有一隻籌碼(E城碼)玩好E投及電投所以要在道具碼管理中加入(遊戲類)方便分開2個不同的遊戲 ePropsChipTran add wPlayType
		  epct.wType,
		  epct.wDate,
		  epct.wCurDateTime,
		  epct.wShift,
		  epct.wTranType,
		  epct.wChipCode,
		  epct.wCurrCode,
		  epct.wAmount,
		  epct.wRemark,
		  epct.wChipTranRid,
		  epct.wRollTranRid,
		  epct.wResponseStatus,
		  epct.wUpdBy,
		  epct.wUpdDt
	   FROM dbo.ePropsChipTran AS epct
	   UNION ALL
	   SELECT
		  vpct.RowID,
		  vpct.wCompNo,
		  vpct.wCageCodeIn,
		  vpct.wEPlayType,
		  vpct.wType,
		  vpct.wDate,
		  vpct.wCurDateTime,
		  vpct.wShift,
		  vpct.wTranType,
		  vpct.wChipCode,
		  vpct.wCurrCode,
		  vpct.wAmount,
		  vpct.wRemark,
		  vpct.wChipTranRid,
		  vpct.wRollTranRid,
		  vpct.wResponseStatus,
		  vpct.wUpdBy,
		  vpct.wUpdDt
	   FROM arch.vwPropsChipTran AS vpct WHERE @sUseArchPropsChipTran = 'Y'
    )		
     ,cteData AS ( 
		 SELECT
		   etpct.RowID,
		   etpct.wCompNo,
		   etpct.wCageCodeIn,
		   mc.wCName AS wCageCName,
		   etpct.wEPlayType,
		   etpct.wType,
		   etpct.wDate,
		   etpct.wCurDateTime,
		   etpct.wShift,
		   etpct.wTranType,
		   etpct.wChipCode,
		   etpct.wCurrCode,
		   etpct.wAmount,
		   etpct.wRollTranRid,
		   etpct.wResponseStatus,
		   etpct.wRemark,
		   etpct.wUpdBy,
		   mu.wCName AS wUpdByCName,
		   etpct.wUpdDt
		FROM cteAllPropsChipTran etpct
		LEFT JOIN dbo.mCage mc ON mc.wCageCodeIn = etpct.wCageCodeIn
		LEFT JOIN dbo.mUsr mu ON mu.RowID = etpct.wUpdBy
		WHERE (   etpct.wCompNo = @pCompNo
				OR @pCompNo = 0
			)
			AND (   etpct.wCageCodeIn = @pCageCodeIn
				   OR @pCageCodeIn = ''
				)
			--AND (   etpct.wDate = @pDate
			--	   OR @pDate IS NULL
			--    )
			--AND (   etpct.wShift = @pShift
			--	   OR @pShift = ' '
			--	   OR @pShift IS NULL
			--    )
			AND (   etpct.wChipCode = @pChipCode
				   OR @pChipCode = ''
				   OR @pChipCode = '-1'
				)
			AND (   etpct.wCurrCode = @pCurrCode
				   OR @pCurrCode = ''
				)
			AND (@pBeginDt IS NULL OR (etpct.wCurDateTime >= @pBeginDt))
			AND (@pEndDt IS NULL OR (etpct.wCurDateTime <= @pEndDt))        
	 )
	,cteRecordCount AS (
		SELECT 
			COUNT(0) AS RecordCount 
		FROM cteData
	)
	SELECT
		   twt.RowID,
		   twt.wCompNo,
		   twt.wCageCodeIn,
		   twt.wCageCName,
		   twt.wEPlayType,
		   twt.wType,
		   twt.wDate,
		   twt.wCurDateTime,
		   twt.wShift,
		   twt.wTranType,
		   twt.wChipCode,
		   twt.wCurrCode,
		   twt.wAmount,
		   twt.wRollTranRid,
		   twt.wResponseStatus,
		   twt.wRemark,
		   twt.wUpdBy,
		   twt.wUpdByCName,
		   twt.wUpdDt,
		   rd.RecordCount as RecordCount
	From cteData AS twt
		, cteRecordCount AS rd	
    ORDER BY twt.wCurDateTime DESC
	                OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
		OPTION  ( RECOMPILE );
	;
END;
GO
