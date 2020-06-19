SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranTripLst](
	/*
	版面:運營管理記錄-搜索關聯營運單號
	OP#38809, 營運記錄 - 加入關聯單號

	exec [spq].[GetOperateTranTirpLst] 'YTA100350','YTA100349',null, null,''
	exec [spq].[GetOperateTranTirpLst] 'YTA100350','',null, null,''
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

		IF NOT EXISTS(SELECT 1 FROM [dbo].[eOperateTran] WHERE wRefNo = @pOperateRefNo) BEGIN
			SET @pErrMsg = N'關聯單號不存在';
			RETURN;
		END

		IF NOT EXISTS(SELECT ot.RowID FROM [dbo].[eOperateTran] ot 
					  INNER JOIN [dbo].[eOperateTranDtl] otd ON ot.RowID = otd.wOperateTranRID
					  WHERE ot.wCustomerRID = @sCustomerRID AND otd.wCustCurrCode = @sCustCurrCode AND ot.wRefNo = @pOperateRefNo
		) BEGIN
			SET @pErrMsg = N'不能關聯，該單客人或貨幣不同';
			RETURN;
		END

		IF NOT EXISTS(SELECT ot.RowID FROM [dbo].[eOperateTran] ot 
					  INNER JOIN [dbo].[eOperateTranDtl] otd ON ot.RowID = otd.wOperateTranRID
					  WHERE ot.wCustomerRID = @sCustomerRID AND otd.wCustCurrCode = @sCustCurrCode AND ot.wRefNo = @pOperateRefNo
					   AND (otd.wStatusOperate IN ('3','5','6','7','8') 
							 OR (otd.wStatusOperate IN ('10','11') AND ot.wUpdDt >= DATEADD(DAY,-5,@sCurDateTime)))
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
