SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUContractNo](
	/*	
		Date : 2016-07-14
		Page : MarkerDtlV2
		版面: 綜合借貸Popup, 貸款管理, B數管理, 海外貸款管理, 營運貸款管理 ,電投, 個人借貸管理, 查數易, 搜尋借貸

		IOU is 借貸  CASHIOU is 現金借貸
		exec [spq].[GetIOUContractNo] '2900020005','IOU'
		exec [spq].[GetIOUContractNo] '2900020005','CASHIOU'
	*/

	@pAgentCodeIn		VARCHAR(14),
	@pIOUType			VARCHAR(10)	-- IOU for marker, CASHIOU for cash marker
)
AS
BEGIN
	SET NOCOUNT ON;

	-- for edmx
	--DECLARE @sUpperLineCreditIOUContractNo TABLE (		
	--	RowID				bigInt,
	--	wAgentCodeIn		VARCHAR(18) NOT NULL,
	--	wLvlAgentCodeIn		VARCHAR(18) NOT NULL,
	--	wAgentLevel			INT,
	--	wAgentIOUContractNo NVARCHAR(50) NULL DEFAULT '',
	--	wAgentCode_Display  NVARCHAR(30) NULL DEFAULT '',
	--	wAgentCName			NVARCHAR(50) NULL DEFAULT '',
	--	wGroupNo			NVARCHAR(15) NULL DEFAULT '',
	--	wAgentNo			NVARCHAR(20) NULL DEFAULT ''
	--)

	--SELECT * FROM @sUpperLineCreditIOUContractNo
	--RETURN

	

	CREATE TABLE #UpperLineCreditIOUContractNo(		
		wAgentCodeIn		VARCHAR(14) NOT NULL,
		wLvlAgentCodeIn		VARCHAR(14) NOT NULL,
		wAgentLevel			INT,
		wAgentIOUContractNo NVARCHAR(50) NULL DEFAULT '',
		wAgentCode_Display  NVARCHAR(30) NULL DEFAULT '',
		wAgentCName			NVARCHAR(50) NULL DEFAULT '',
		wGroupNo			NVARCHAR(15) NULL DEFAULT '',
		wAgentNo			NVARCHAR(20) NULL DEFAULT ''
	)
	
	
	declare @sYearMth varchar(6), @sDefaltMainCompNo int, @sDefaltMainCageCodeIn varchar(14)
	declare @sCurrentShiftDate datetime
	BEGIN TRY
    
	-- Get AgentLevel List
	SET @sDefaltMainCompNo=(SELECT wCompNo FROM mCompany WHERE wMain=1)
	SET @sDefaltMainCageCodeIn=(SELECT wCageCodeIn FROM mCage WHERE wCageCode='001' and wCompNo = @sDefaltMainCompNo)
	SET @sCurrentShiftDate = (Select top 1 wDate from eCompShift Where wCompNo=10 AND wCageCodeIn = '1000000001' and wComplete=0)
	SELECT @sYearMth=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaltMainCompNo And wCageCodeIn = @sDefaltMainCageCodeIn
		And @sCurrentShiftDate between wStartDate And wEndDate 
		
	INSERT INTO #UpperLineCreditIOUContractNo(wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel,wAgentIOUContractNo,wAgentCode_Display,wAgentCName,wGroupNo,wAgentNo)
	SELECT mAgl.wAgentCodeIn,mAgl.wLvlAgentCodeIn,mAgl.wAgentLevel,
	ISNULL(CASE WHEN @pIOUType = 'IOU' THEN mAg.wIOUContractNo ELSE mAg.wCashIOUContractNo END,'') as wIOUContractNo,
	mAg.wAgentCode_Display,mAg.wCName,mAg.wGroupNo,mAg.wAgentNo
	FROM  mAgentLevel mAgl
		INNER JOIN mAgent mAg ON mAgl.wLvlAgentCodeIn = mAg.wAgentCodeIn
	WHERE mAgl.wAgentCodeIn = @pAgentCodeIn 
			AND (mAgl.wEffectYearMth <= @sYearMth And (mAgl.wExpireYearMth ='' Or mAgl.wExpireYearMth >= @sYearMth))
			AND (isnull(mAg.wInternalUse,'') <> 'Y' and mAg.wType = 'AGENT') --過數卡及授權人 and wInternalUse = 'Y'  不顯示 
			AND mAg.wLineGrp not in (select wLineGrp from mcompanylinegrp where wLineGrp !='' and wExpireYearMth='')


 	SELECT ROW_NUMBER() OVER(ORDER BY wAgentLevel) AS RowID, wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel,wAgentIOUContractNo,wAgentCode_Display,wAgentCName,wGroupNo,wAgentNo
	from #UpperLineCreditIOUContractNo  order by wAgentLevel
	END TRY
	BEGIN CATCH
		--DB查詢用
                    SELECT
                        ERROR_NUMBER()    AS ErrorNumber
                      , ERROR_MESSAGE()   AS ErrorMessage
                      , ERROR_LINE()      AS ErrorLine
                      , ERROR_PROCEDURE() AS ErrorProcedure
                      , ERROR_SEVERITY()  AS ErrorSeverity
                      , ERROR_STATE()     AS ErrorState;

                    --系統拋回訊息用
                    DECLARE @ErrorMessage AS NVARCHAR(1000)
                        = CHAR( 10 ) + N'錯誤代碼：' + CAST(ERROR_NUMBER() AS VARCHAR) + CHAR( 10 ) + N'錯誤訊息：'
                          + ERROR_MESSAGE() + CHAR( 10 ) + N'錯誤行號：' + CAST(ERROR_LINE() AS VARCHAR) + CHAR( 10 )
                          + N'錯誤程序名稱：' + ISNULL( ERROR_PROCEDURE(), '' );
                    DECLARE @ErrorSeverity AS NUMERIC = ERROR_SEVERITY();
                    DECLARE @ErrorState AS NUMERIC = ERROR_STATE();
                    RAISERROR( @ErrorMessage, @ErrorSeverity, @ErrorState ); --回傳錯誤資訊
	END CATCH

	 IF OBJECT_ID('tempdb..#UpperLineCreditIOUContractNo') IS NOT NULL
		DROP TABLE #UpperLineCreditIOUContractNo
END
GO
