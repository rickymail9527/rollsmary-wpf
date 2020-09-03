SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranTripLst](
	/*
	版面:運營管理記錄-搜索關聯營運單號
	OP#38809, 營運記錄 - 加入關聯單號
	2020-07-07_18:49:12 客人可以不一樣， 但貨幣要一樣(需求 From Terry)

	exec [spq].[GetOperateTranTripLst] 'YTA100350','YTA100349',null, null,''
	exec [spq].[GetOperateTranTripLst] 'YTA100350','',null, null,''
	*/
	
	@pRefNo VARCHAR(20),         --營運單號，關聯時如果傳單號會忽略@pCustomerRID & @pCustCurrCode， 無單號需要傳@pCustomerRID & @pCustCurrCode；查詢時只需要傳@pRefNo
	@pOperateRefNo VARCHAR(20),  --關聯的營運單號
	@pCustomerRID BIGINT,        
	@pCustCurrCode VARCHAR(3),
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	--for dbml 
	/*
		Declare  @sRtn TABLE(
		[RowID] [bigint],
		[wCurDateTime] [datetime2](7),
		[wTripGroupNo] [varchar](20),
		[wOperateRefNo] [varchar](20),
		[wCustCName] [nvarchar](50),
		[wSysRemark] [nvarchar](200),
		[wStatus] [char](1),
		[wCrtBy] [bigint],
		[wUpdBy] [bigint],
		[wUpdDt] [datetime2](7)
	)
	SELECT * FROM @sRtn  return ;
    --*/


	DECLARE @sCustomerRID BIGINT = @pCustomerRID,
	        @sCustCurrCode VARCHAR(3) = @pCustCurrCode,
			@sCurDateTime DATETIME2 = [dbo].[fnUTC8Now]();
    
	SET @pErrMsg = '';

	IF ISNULL(@pOperateRefNo,'') <> ''
	BEGIN --關聯單號
		IF ISNULL(@pRefNo , '') <> '' BEGIN
		   SELECT @sCustomerRID = ot.wCustomerRID,@sCurDateTime = ot.wUpdDt, @sCustCurrCode =otd.wCustCurrCode
		   FROM [dbo].[eOperateTran] ot
		   LEFT JOIN [dbo].[eOperateTranDtl] otd ON ot.RowID = otd.wOperateTranRID
		   WHERE wRefNo = @pRefNo
		END

		IF ISNULL(@pRefNo,'') != '' AND ISNULL(@pRefNo,'') = ISNULL(@pOperateRefNo,'') BEGIN
			SET @pErrMsg = N'關聯單號不能和原單號相同';
			RETURN;
		END

		;WITH cteCurOperateTran AS (
			SELECT ot.wRefNo,(CASE WHEN otds.wSectionNo <> otd.wLastSectionNo THEN '2' ELSE otd.wStatusPlace END) AS wStatusPlace,
				   (CASE WHEN otds.wSectionNo <> otd.wLastSectionNo THEN (CASE WHEN otd.wStatusOperate = '11' THEN '11' ELSE '10' END) ELSE otd.wStatusOperate END) AS wStatusOperate,
					ot.wCustomerRID,otd.wCustCurrCode,ot.wUpdDt
			FROM [dbo].[eOperateTran] ot 
			INNER JOIN [dbo].[eOperateTranDtl] otd ON ot.RowID = otd.wOperateTranRID
			LEFT JOIN dbo.eOperateTranDtlSection otds ON otds.wOperateTranDtlRID = otd.RowID
			WHERE ot.wRefNo = @pOperateRefNo
		)
		SELECT ot.wRefNo,ot.wStatusOperate,ot.wStatusPlace,ot.wCustomerRID, ot.wCustCurrCode, ot.wUpdDt 
		INTO #sCurOperateTran
		FROM cteCurOperateTran ot

		IF NOT EXISTS(SELECT 1 FROM #sCurOperateTran WHERE wRefNo = @pOperateRefNo) BEGIN
			SET @pErrMsg = N'關聯單號不存在';
			RETURN;
		END

		IF NOT EXISTS(SELECT 1 FROM #sCurOperateTran ot 
					  WHERE  ot.wCustCurrCode = @sCustCurrCode --ot.wCustomerRID = @sCustomerRID AND
		) BEGIN
			SET @pErrMsg = N'不能關聯，該單貨幣不同';
			RETURN;
		END

		--在場 或  已離場/已結算的YTA單不超過5天才能關聯(同一個貨幣)
		IF NOT EXISTS(SELECT 1 FROM #sCurOperateTran ot 
					  WHERE ((ot.wStatusOperate = '2' AND ot.wStatusPlace = '2') 
							   OR ot.wStatusOperate IN ('3','5','7') 
							   OR ((ot.wStatusOperate = '4' OR ot.wStatusOperate = '6') AND ot.wStatusPlace = '1'))  
						   OR ((ot.wStatusOperate IN ('10','11') OR (ot.wStatusOperate = '6' AND ot.wStatusPlace = '2')) AND ot.wUpdDt >= DATEADD(DAY,-5,@sCurDateTime))
		) BEGIN
			SET @pErrMsg = N'不能關聯，該單狀態不能關聯或相差超過5天';
			RETURN;
		END
	
		IF EXISTS(SELECT 1 FROM [dbo].[eOperateTranTrip] WHERE wOperateRefNo = @pOperateRefNo AND wStatus = 'A') BEGIN
			--已有關聯
			SELECT ott.[RowID], ott.[wCurDateTime], ott.[wTripGroupNo], ott.[wOperateRefNo], ot.wCustCName,
				   ott.[wSysRemark], ott.[wStatus], ott.[wCrtBy], ott.[wUpdBy], ott.[wUpdDt]
			FROM [dbo].[eOperateTranTrip] ott
			INNER JOIN [dbo].[eOperateTran] ot ON ott.wOperateRefNo = ot.wRefNo
			INNER JOIN [dbo].[eOperateTranTrip] ott2 ON ott2.wStatus = 'A' AND ott2.wOperateRefNo = @pOperateRefNo AND ott2.wTripGroupNo = ott.wTripGroupNo
			WHERE ott.wStatus = 'A' AND ott.wOperateRefNo <> ISNULL(@pRefNo,'')
		END
		ELSE BEGIN
		   --新關聯
			SELECT ott.[RowID], ott.[wCurDateTime], ott.[wTripGroupNo], [wOperateRefNo] = wRefNo, ot.wCustCName,
				   ott.[wSysRemark], ott.[wStatus], ott.[wCrtBy], ott.[wUpdBy], ott.[wUpdDt]
			FROM [dbo].[eOperateTran] ot 
			LEFT JOIN [dbo].[eOperateTranTrip] ott ON 1=2
			WHERE ot.wRefNo = @pOperateRefNo
		END
	END
	ELSE 
	BEGIN --只查
		SELECT ott.[RowID], ott.[wCurDateTime], ott.[wTripGroupNo], ott.[wOperateRefNo], ot.wCustCName,
			   ott.[wSysRemark], ott.[wStatus], ott.[wCrtBy], ott.[wUpdBy], ott.[wUpdDt]
		FROM [dbo].[eOperateTranTrip] ott
		INNER JOIN [dbo].[eOperateTran] ot ON ott.wOperateRefNo = ot.wRefNo
		INNER JOIN [dbo].[eOperateTranTrip] ott2 ON ott2.wStatus = 'A' AND ott2.wOperateRefNo = @pRefNo AND ott2.wTripGroupNo = ott.wTripGroupNo
		WHERE ott.wStatus = 'A' AND ott.wOperateRefNo <> @pRefNo
	END
	
END



GO
