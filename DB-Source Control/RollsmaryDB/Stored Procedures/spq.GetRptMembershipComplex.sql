SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMembershipComplex] (
    /*	
	  會籍部綜合報表
	  2019-09-02,OP#32217,[新會籍] 新增報表內的內容 ,  参考spq.GetAgentPointExp_V2，spq.GetSettleTranDtlSumDeduct_Report

	*/
    -- exec spq.GetRptMembershipComplex '4000029818', '201704', '','N'
    -- exec spq.GetRptMembershipComplex '', '201803', '','N'

    @pAgentCodeIn VARCHAR(14),
    @pYearMth	   VARCHAR(6),
    @pLineGrp	   NVARCHAR(20) = '',
	@pIncludeInactiveAccount VARCHAR(1) = 'N'
)
AS
BEGIN
    SET NOCOUNT ON;
		
    --FOR dbml
    /*
	DECLARE @sRtnLst Table (
		wAgentCodeIn					varchar(14),		
		wAgentCode						nvarchar(40), 
		wAgentCode_Old					nvarchar(40),
		wAgentCode_Display				nvarchar(60),		
		wCName							nvarchar(60),					
		wEName							nvarchar(80),
		wCreateDate						datetime2(7) not null,			
		wIsShareGrpDesc					nvarchar(10),		
		wAccountType					varchar(10), 
		wAccountTypeDesc				nvarchar(100),	
		wAgentType						varchar(15),
		wAgentTypeDesc					nvarchar(100),
		wMainCardNo						varchar(50),	
       wMacau_BFWynnNonShare_HKD			NUMERIC(18, 4) DEFAULT (0), 
	   wMacau_BFWynnNonShare_CNY			NUMERIC(18, 4) DEFAULT (0),
	   wMacau_BFShare_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wMacau_BFShare_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wMacau_BFWynnShare_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wMacau_BFWynnShare_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wMacau_BF_MTB_HKD					NUMERIC(18, 4) DEFAULT (0), --澳門額外累數 (HKD)
	   wMacau_BF_MTB_CNY					NUMERIC(18, 4) DEFAULT (0), --澳門額外累數 (CNY)

	   wPhilip_BFShare_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_BFShare_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_BFShare_PHP					NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_BFShare_TWD					NUMERIC(18, 4) DEFAULT (0), --OP#16443 通用館累數 
	   wPhilip_BFShare_TELEB_HKD			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_BFShare_TELEB_CNY			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_BFShare_TELEB_PHP			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_BFShare_TELEB_TWD			NUMERIC(18, 4) DEFAULT (0),--OP#16443 通用電投累數
	   wPhilip_BFShare_MTB_HKD				NUMERIC(18, 4) DEFAULT (0),	--菲律賓額外累數 (HKD)
	   wPhilip_BFShare_MTB_CNY				NUMERIC(18, 4) DEFAULT (0),	--菲律賓額外累數 (CNY)
	   wPhilip_BFShare_MTB_PHP				NUMERIC(18, 4) DEFAULT (0),	--菲律賓額外累數 (PHP)
	   wPhilip_BFShare_MTB_TWD				NUMERIC(18, 4) DEFAULT (0), --菲律賓額外累數 (TWD)

	   wAust_BFShare_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wAust_BFShare_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wAust_BFShare_AUD					NUMERIC(18, 4) DEFAULT (0),
	   wAust_BFShare_MTB_CNY				NUMERIC(18, 4) DEFAULT (0),  --澳洲額外累數 (CNY)
	   wAust_BFShare_MTB_HKD				NUMERIC(18, 4) DEFAULT (0),	 --澳洲額外累數 (HKD)
	   wAust_BFShare_MTB_AUD				NUMERIC(18, 4) DEFAULT (0),	 --澳洲額外累數 (AUD)

	   wKorea_BFShare_KRW					NUMERIC(18, 4) DEFAULT (0),
	   wKorea_BFShare_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wKorea_BFShare_MTB_KRW				NUMERIC(18, 4) DEFAULT (0), --韓國額外累數 (KRW)
	   wKorea_BFShare_MTB_CNY				NUMERIC(18, 4) DEFAULT (0),	--韓國額外累數 (CNY)

	   wViet_BFShare_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wViet_BFShare_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wViet_BFShare_MTB_HKD				NUMERIC(18, 4) DEFAULT (0),	 --越南額外累數 (HKD) 
	   wViet_BFShare_MTB_CNY				NUMERIC(18, 4) DEFAULT (0),	 --越南額外累數 (CNY)
	   wViet_BFShare_MTB_USD				NUMERIC(18, 4) DEFAULT (0),	 --越南額外累數 (USD)

	   wCamb_BFShare_USD					NUMERIC(18, 4) DEFAULT (0),--OP#16443 柬埔寨累數
	   wCamb_BFShare_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wCamb_BFShare_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wCamb_BFShare_MTB_USD				NUMERIC(18, 4) DEFAULT (0),-- 柬埔寨額外累數(USD)
	   wCamb_BFShare_MTB_HKD				NUMERIC(18, 4) DEFAULT (0),-- 柬埔寨額外累數(HKD)
	   wCamb_BFShare_MTB_CNY				NUMERIC(18, 4) DEFAULT (0),-- 柬埔寨額外累數(CNY)

	   wMacau_CurExpired_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wMacau_CurExpired_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wMacau_CurExpired_MthInt_HKD			NUMERIC(18, 4) DEFAULT (0),
	   wMacau_CurExpired_MthInt_CNY			NUMERIC(18, 4) DEFAULT (0),
	   wMacau_CurExpired_MTB_HKD			NUMERIC(18, 4) DEFAULT (0),	 --澳門額外到期(HKD)
	   wMacau_CurExpired_MTB_CNY			NUMERIC(18, 4) DEFAULT (0),	 --澳門額外到期(CNY)

	   wPhilip_CurExpired_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurExpired_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurExpired_PHP				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurExpired_TWD				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurTeleExpired_PHP			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurTeleExpired_HKD			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurTeleExpired_CNY			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurTeleExpired_TWD			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurExpired_MTB_PHP			NUMERIC(18, 4) DEFAULT (0),	  --菲律賓額外到期 (PHP)
	   wPhilip_CurExpired_MTB_HKD			NUMERIC(18, 4) DEFAULT (0),	  --菲律賓額外到期 (HKD)
	   wPhilip_CurExpired_MTB_CNY			NUMERIC(18, 4) DEFAULT (0),	  --菲律賓額外到期 (CNY)
	   wPhilip_CurExpired_MTB_TWD			NUMERIC(18, 4) DEFAULT (0),	  --菲律賓額外到期 (TWD)

	   wAust_CurExpired_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wAust_CurExpired_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wAust_CurExpired_AUD					NUMERIC(18, 4) DEFAULT (0),
	   wAust_CurExpired_MTB_CNY					NUMERIC(18, 4) DEFAULT (0),	--澳洲額外到期 (CNY)
	   wAust_CurExpired_MTB_HKD					NUMERIC(18, 4) DEFAULT (0),	--澳洲額外到期 (HKD)
	   wAust_CurExpired_MTB_AUD					NUMERIC(18, 4) DEFAULT (0),	--澳洲額外到期 (AUD)

	   wKorea_CurExpired_KRW				NUMERIC(18, 4) DEFAULT (0),
	   wKorea_CurExpired_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wKorea_CurExpired_MTB_KRW			NUMERIC(18, 4) DEFAULT (0),		--韓國額外到期 (KRW)
	   wKorea_CurExpired_MTB_CNY			NUMERIC(18, 4) DEFAULT (0),		--韓國額外到期 (CNY)

	   wViet_CurExpired_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wViet_CurExpired_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wViet_CurExpired_MTB_HKD					NUMERIC(18, 4) DEFAULT (0),	--越南額外到期 (HKD)
	   wViet_CurExpired_MTB_CNY					NUMERIC(18, 4) DEFAULT (0),	--越南額外到期 (CNY)
	   wViet_CurExpired_MTB_USD					NUMERIC(18, 4) DEFAULT (0),	--越南額外到期 (USD)

	   wCamb_CurExpired_USD					NUMERIC(18, 4) DEFAULT (0),--OP#16443 本月到期積分 柬埔寨USD
	   wCamb_CurExpired_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wCamb_CurExpired_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wCamb_CurExpired_MTB_USD					NUMERIC(18, 4) DEFAULT (0),--柬埔寨額外到期 (USD)
	   wCamb_CurExpired_MTB_HKD					NUMERIC(18, 4) DEFAULT (0),--柬埔寨額外到期 (HKD)
	   wCamb_CurExpired_MTB_CNY					NUMERIC(18, 4) DEFAULT (0),--柬埔寨額外到期 (CNY)

	   wMacau_PointToCash_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wMacau_PointToCash_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_PointToCash_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_PointToCash_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_PointToCash_PHP				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_PointToCash_TWD				NUMERIC(18, 4) DEFAULT (0),
	   wAust_PointToCash_CNY				NUMERIC(18, 4) DEFAULT (0),--OP#16443 折現積分  澳洲
	   wAust_PointToCash_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wAust_PointToCash_AUD				NUMERIC(18, 4) DEFAULT (0),--OP#16443 折現積分  澳洲
	   wKorea_PointToCash_KRW				NUMERIC(18, 4) DEFAULT (0),
	   wKorea_PointToCash_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wViet_PointToCash_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wViet_PointToCash_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wCamb_PointToCash_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wCamb_PointToCash_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wCamb_PointToCash_USD				NUMERIC(18, 4) DEFAULT (0),--OP#16443 折現積分 柬埔寨

	   wMacau_MthIntExpired_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wMacau_MthIntExpired_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wMacau_MTBExpired_HKD				NUMERIC(18, 4) DEFAULT (0),	-- 澳門額外殺分 (HKD)
	   wMacau_MTBExpired_CNY				NUMERIC(18, 4) DEFAULT (0),	-- 澳門額外殺分 (CNY)

	   wPhilip_TeleExpired_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_TeleExpired_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_TeleExpired_PHP				NUMERIC(18, 4) DEFAULT (0),--OP#16443 殺分 馬尼拉 PHP
	   wPhilip_TeleExpired_TWD				NUMERIC(18, 4) DEFAULT (0),--OP#16443 殺分 馬尼拉 NTD
	   wPhilip_MTBExpired_HKD				NUMERIC(18, 4) DEFAULT (0), -- 菲律賓額外殺分 (HKD)
	   wPhilip_MTBExpired_CNY				NUMERIC(18, 4) DEFAULT (0),	-- 菲律賓額外殺分 (CNY)
	   wPhilip_MTBExpired_PHP				NUMERIC(18, 4) DEFAULT (0), -- 菲律賓額外殺分 (PHP)
	   wPhilip_MTBExpired_TWD				NUMERIC(18, 4) DEFAULT (0), -- 菲律賓額外殺分 (TWD)

	   wAust_Expired_CNY					NUMERIC(18, 4) DEFAULT (0), --OP#16443 刪除 wAust_Expired_CNY
	   wAust_Expired_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wAust_Expired_AUD					NUMERIC(18, 4) DEFAULT (0),  --OP#16443 刪除  wAust_Expired_AUD
	   wAust_MTBExpired_CNY					NUMERIC(18, 4) DEFAULT (0), -- 澳洲額外殺分 (CNY)
	   wAust_MTBExpired_HKD					NUMERIC(18, 4) DEFAULT (0),	-- 澳洲額外殺分 (HKD)
	   wAust_MTBExpired_AUD					NUMERIC(18, 4) DEFAULT (0), -- 澳洲額外殺分 (AUD)

	   wKorea_Expired_KRW					NUMERIC(18, 4) DEFAULT (0),
	   wKorea_Expired_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wKorea_MTBExpired_KRW					NUMERIC(18, 4) DEFAULT (0), -- 韓國額外殺分 (KRW)
	   wKorea_MTBExpired_CNY					NUMERIC(18, 4) DEFAULT (0), -- 韓國額外殺分 (CNY)

	   wViet_Expired_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wViet_Expired_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wViet_MTBExpired_HKD					NUMERIC(18, 4) DEFAULT (0),	-- 越南額外殺分 (HKD)
	   wViet_MTBExpired_CNY					NUMERIC(18, 4) DEFAULT (0),	-- 越南額外殺分 (CNY)  
	   wViet_MTBExpired_USD					NUMERIC(18, 4) DEFAULT (0),	-- 越南額外殺分 (USD)

	   wCamb_Expired_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wCamb_Expired_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wCamb_Expired_USD					NUMERIC(18, 4) DEFAULT (0),
	   wCamb_MTBExpired_HKD					NUMERIC(18, 4) DEFAULT (0),	-- 柬埔寨額外殺分 (HKD)
	   wCamb_MTBExpired_CNY					NUMERIC(18, 4) DEFAULT (0),	-- 柬埔寨額外殺分 (CNY)
	   wCamb_MTBExpired_USD					NUMERIC(18, 4) DEFAULT (0)	-- 柬埔寨額外殺分 (USD)
	)		
	select * from @sRtnLst;return;
	--*/

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)


    CREATE TABLE #sTranList (
	   wAgentCodeIn							VARCHAR(14),
	   wMacau_BFWynnNonShare_HKD				NUMERIC(18, 4) DEFAULT (0), --2019-08-30,OP#32217,[新會籍] 新增報表內的內容
	   wMacau_BFWynnNonShare_CNY				NUMERIC(18, 4) DEFAULT (0),
	   --wMacau_BFNonShare_HKD				NUMERIC(18, 4) DEFAULT (0),
	   --wMacau_BFNonShare_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wMacau_BFShare_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wMacau_BFShare_CNY					NUMERIC(18, 4) DEFAULT (0),
	   --wMacau_BFShare_MTHINT_HKD			NUMERIC(18, 4) DEFAULT (0),
	   --wMacau_BFShare_MTHINT_CNY			NUMERIC(18, 4) DEFAULT (0),
	   wMacau_BFWynnShare_HKD				NUMERIC(18, 4) DEFAULT (0),				
	   wMacau_BFWynnShare_CNY				NUMERIC(18, 4) DEFAULT (0),	   

	   wMacau_BF_MTB_HKD					NUMERIC(18, 4) DEFAULT (0), --澳門額外累數 (HKD)
	   wMacau_BF_MTB_CNY					NUMERIC(18, 4) DEFAULT (0), --澳門額外累數 (CNY)

	   wPhilip_BFShare_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_BFShare_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_BFShare_PHP					NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_BFShare_TWD					NUMERIC(18, 4) DEFAULT (0), --OP#16443 通用館累數 		 
	   wPhilip_BFShare_TELEB_HKD			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_BFShare_TELEB_CNY			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_BFShare_TELEB_PHP			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_BFShare_TELEB_TWD			NUMERIC(18, 4) DEFAULT (0),--OP#16443 通用電投累數

	   wPhilip_BFShare_MTB_HKD				NUMERIC(18, 4) DEFAULT (0),	--菲律賓額外累數 (HKD)
	   wPhilip_BFShare_MTB_CNY				NUMERIC(18, 4) DEFAULT (0),	--菲律賓額外累數 (CNY)
	   wPhilip_BFShare_MTB_PHP				NUMERIC(18, 4) DEFAULT (0),	--菲律賓額外累數 (PHP)
	   wPhilip_BFShare_MTB_TWD				NUMERIC(18, 4) DEFAULT (0), --菲律賓額外累數 (TWD)

	   wAust_BFShare_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wAust_BFShare_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wAust_BFShare_AUD					NUMERIC(18, 4) DEFAULT (0),	   	   

	   wAust_BFShare_MTB_CNY				NUMERIC(18, 4) DEFAULT (0),  --澳洲額外累數 (CNY)
	   wAust_BFShare_MTB_HKD				NUMERIC(18, 4) DEFAULT (0),	 --澳洲額外累數 (HKD)
	   wAust_BFShare_MTB_AUD				NUMERIC(18, 4) DEFAULT (0),	 --澳洲額外累數 (AUD)

	   wKorea_BFShare_KRW					NUMERIC(18, 4) DEFAULT (0),
	   wKorea_BFShare_CNY					NUMERIC(18, 4) DEFAULT (0),

	   wKorea_BFShare_MTB_KRW				NUMERIC(18, 4) DEFAULT (0), --韓國額外累數 (KRW)
	   wKorea_BFShare_MTB_CNY				NUMERIC(18, 4) DEFAULT (0),	--韓國額外累數 (CNY)	 
	   
	   wViet_BFShare_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wViet_BFShare_CNY					NUMERIC(18, 4) DEFAULT (0),

	   wViet_BFShare_MTB_HKD				NUMERIC(18, 4) DEFAULT (0),	 --越南額外累數 (HKD) 
	   wViet_BFShare_MTB_CNY				NUMERIC(18, 4) DEFAULT (0),	 --越南額外累數 (CNY)
	   wViet_BFShare_MTB_USD				NUMERIC(18, 4) DEFAULT (0),	 --越南額外累數 (USD)
	
	   wCamb_BFShare_USD					NUMERIC(18, 4) DEFAULT (0),--OP#16443 柬埔寨累數
	   wCamb_BFShare_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wCamb_BFShare_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wCamb_BFShare_MTB_USD				NUMERIC(18, 4) DEFAULT (0),-- 柬埔寨額外累數(USD)
	   wCamb_BFShare_MTB_HKD				NUMERIC(18, 4) DEFAULT (0),-- 柬埔寨額外累數(HKD)
	   wCamb_BFShare_MTB_CNY				NUMERIC(18, 4) DEFAULT (0),-- 柬埔寨額外累數(CNY)

	   wMacau_CurExpired_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wMacau_CurExpired_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wMacau_CurExpired_MthInt_HKD			NUMERIC(18, 4) DEFAULT (0),
	   wMacau_CurExpired_MthInt_CNY			NUMERIC(18, 4) DEFAULT (0),
	   wMacau_CurExpired_MTB_HKD			NUMERIC(18, 4) DEFAULT (0),	 --澳門額外到期(HKD)
	   wMacau_CurExpired_MTB_CNY			NUMERIC(18, 4) DEFAULT (0),	 --澳門額外到期(CNY)

	   wPhilip_CurExpired_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurExpired_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurExpired_PHP				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurExpired_TWD				NUMERIC(18, 4) DEFAULT (0),				 
	   wPhilip_CurTeleExpired_PHP			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurTeleExpired_HKD			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurTeleExpired_CNY			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_CurTeleExpired_TWD			NUMERIC(18, 4) DEFAULT (0),

	   wPhilip_CurExpired_MTB_PHP			NUMERIC(18, 4) DEFAULT (0),	  --菲律賓額外到期 (PHP)
	   wPhilip_CurExpired_MTB_HKD			NUMERIC(18, 4) DEFAULT (0),	  --菲律賓額外到期 (HKD)
	   wPhilip_CurExpired_MTB_CNY			NUMERIC(18, 4) DEFAULT (0),	  --菲律賓額外到期 (CNY)
	   wPhilip_CurExpired_MTB_TWD			NUMERIC(18, 4) DEFAULT (0),	  --菲律賓額外到期 (TWD)


	   wAust_CurExpired_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wAust_CurExpired_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wAust_CurExpired_AUD					NUMERIC(18, 4) DEFAULT (0),
	   wAust_CurExpired_MTB_CNY					NUMERIC(18, 4) DEFAULT (0),	--澳洲額外到期 (CNY)
	   wAust_CurExpired_MTB_HKD					NUMERIC(18, 4) DEFAULT (0),	--澳洲額外到期 (HKD)
	   wAust_CurExpired_MTB_AUD					NUMERIC(18, 4) DEFAULT (0),	--澳洲額外到期 (AUD)

	   wKorea_CurExpired_KRW				NUMERIC(18, 4) DEFAULT (0),
	   wKorea_CurExpired_CNY				NUMERIC(18, 4) DEFAULT (0),

	   wKorea_CurExpired_MTB_KRW			NUMERIC(18, 4) DEFAULT (0),		--韓國額外到期 (KRW)
	   wKorea_CurExpired_MTB_CNY			NUMERIC(18, 4) DEFAULT (0),		--韓國額外到期 (CNY)

	   wViet_CurExpired_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wViet_CurExpired_CNY					NUMERIC(18, 4) DEFAULT (0),

	   wViet_CurExpired_MTB_HKD					NUMERIC(18, 4) DEFAULT (0),	--越南額外到期 (HKD)
	   wViet_CurExpired_MTB_CNY					NUMERIC(18, 4) DEFAULT (0),	--越南額外到期 (CNY)
	   wViet_CurExpired_MTB_USD					NUMERIC(18, 4) DEFAULT (0),	--越南額外到期 (USD)

	   wCamb_CurExpired_USD					NUMERIC(18, 4) DEFAULT (0),--OP#16443 本月到期積分 柬埔寨USD
	   wCamb_CurExpired_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wCamb_CurExpired_CNY					NUMERIC(18, 4) DEFAULT (0),

	   wCamb_CurExpired_MTB_USD					NUMERIC(18, 4) DEFAULT (0),--柬埔寨額外到期 (USD)
	   wCamb_CurExpired_MTB_HKD					NUMERIC(18, 4) DEFAULT (0),--柬埔寨額外到期 (HKD)
	   wCamb_CurExpired_MTB_CNY					NUMERIC(18, 4) DEFAULT (0),--柬埔寨額外到期 (CNY)

	   wMacau_PointToCash_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wMacau_PointToCash_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_PointToCash_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_PointToCash_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_PointToCash_PHP				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_PointToCash_TWD				NUMERIC(18, 4) DEFAULT (0),
	   wAust_PointToCash_CNY				NUMERIC(18, 4) DEFAULT (0),--OP#16443 折現積分  澳洲
	   wAust_PointToCash_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wAust_PointToCash_AUD				NUMERIC(18, 4) DEFAULT (0),--OP#16443 折現積分  澳洲
	   wKorea_PointToCash_KRW				NUMERIC(18, 4) DEFAULT (0),
	   wKorea_PointToCash_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wViet_PointToCash_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wViet_PointToCash_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wCamb_PointToCash_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wCamb_PointToCash_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wCamb_PointToCash_USD				NUMERIC(18, 4) DEFAULT (0),--OP#16443 折現積分 柬埔寨

	   wMacau_MthIntExpired_HKD				NUMERIC(18, 4) DEFAULT (0),	
	   wMacau_MthIntExpired_CNY				NUMERIC(18, 4) DEFAULT (0), 

	   wMacau_MTBExpired_HKD				NUMERIC(18, 4) DEFAULT (0),	-- 澳門額外殺分 (HKD)
	   wMacau_MTBExpired_CNY				NUMERIC(18, 4) DEFAULT (0),	-- 澳門額外殺分 (CNY)

	   wPhilip_TeleExpired_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_TeleExpired_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_TeleExpired_PHP				NUMERIC(18, 4) DEFAULT (0),--OP#16443 殺分 馬尼拉 PHP
	   wPhilip_TeleExpired_TWD				NUMERIC(18, 4) DEFAULT (0),--OP#16443 殺分 馬尼拉 NTD

	   wPhilip_MTBExpired_HKD				NUMERIC(18, 4) DEFAULT (0), -- 菲律賓額外殺分 (HKD)
	   wPhilip_MTBExpired_CNY				NUMERIC(18, 4) DEFAULT (0),	-- 菲律賓額外殺分 (CNY)
	   wPhilip_MTBExpired_PHP				NUMERIC(18, 4) DEFAULT (0), -- 菲律賓額外殺分 (PHP)
	   wPhilip_MTBExpired_TWD				NUMERIC(18, 4) DEFAULT (0), -- 菲律賓額外殺分 (TWD)

	   wAust_Expired_CNY					NUMERIC(18, 4) DEFAULT (0), --OP#16443 刪除 wAust_Expired_CNY
	   wAust_Expired_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wAust_Expired_AUD					NUMERIC(18, 4) DEFAULT (0),  --OP#16443 刪除  wAust_Expired_AUD		
	   
	   wAust_MTBExpired_CNY					NUMERIC(18, 4) DEFAULT (0), -- 澳洲額外殺分 (CNY)
	   wAust_MTBExpired_HKD					NUMERIC(18, 4) DEFAULT (0),	-- 澳洲額外殺分 (HKD)
	   wAust_MTBExpired_AUD					NUMERIC(18, 4) DEFAULT (0), -- 澳洲額外殺分 (AUD)
	   
																				
	   wKorea_Expired_KRW					NUMERIC(18, 4) DEFAULT (0),
	   wKorea_Expired_CNY					NUMERIC(18, 4) DEFAULT (0),		 	   

	   wKorea_MTBExpired_KRW					NUMERIC(18, 4) DEFAULT (0), -- 韓國額外殺分 (KRW)
	   wKorea_MTBExpired_CNY					NUMERIC(18, 4) DEFAULT (0), -- 韓國額外殺分 (CNY)

	   wViet_Expired_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wViet_Expired_CNY					NUMERIC(18, 4) DEFAULT (0),	  

	   wViet_MTBExpired_HKD					NUMERIC(18, 4) DEFAULT (0),	-- 越南額外殺分 (HKD)
	   wViet_MTBExpired_CNY					NUMERIC(18, 4) DEFAULT (0),	-- 越南額外殺分 (CNY)  
	   wViet_MTBExpired_USD					NUMERIC(18, 4) DEFAULT (0),	-- 越南額外殺分 (USD)

	   wCamb_Expired_HKD					NUMERIC(18, 4) DEFAULT (0),
	   wCamb_Expired_CNY					NUMERIC(18, 4) DEFAULT (0),
	   wCamb_Expired_USD					NUMERIC(18, 4) DEFAULT (0),

	   wCamb_MTBExpired_HKD					NUMERIC(18, 4) DEFAULT (0),	-- 柬埔寨額外殺分 (HKD)
	   wCamb_MTBExpired_CNY					NUMERIC(18, 4) DEFAULT (0),	-- 柬埔寨額外殺分 (CNY)
	   wCamb_MTBExpired_USD					NUMERIC(18, 4) DEFAULT (0)	-- 柬埔寨額外殺分 (USD)
    );

    CREATE TABLE #sBFTranLst (
	   wAgentCodeIn					VARCHAR(14),
	   wMacau_NormalPoint_HKD		NUMERIC(18, 4) DEFAULT (0),
	   wMacau_NormalPoint_CNY		NUMERIC(18, 4) DEFAULT (0),
	   wMacau_MthIntPoint_HKD		NUMERIC(18, 4) DEFAULT (0),
	   wMacau_MthIntPoint_CNY		NUMERIC(18, 4) DEFAULT (0),	 	   
	   wMacau_MTBPoint_HKD			NUMERIC(18, 4) DEFAULT (0),
	   wMacau_MTBPoint_CNY			NUMERIC(18, 4) DEFAULT (0),	 

	   wPhilip_NormalPoint_HKD		NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_NormalPoint_CNY		NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_NormalPoint_PHP		NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_NormalPoint_TWD		NUMERIC(18, 4) DEFAULT (0),		
	   wPhilip_TelePoint_HKD		NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_TelePoint_CNY		NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_TelePoint_PHP		NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_TelePoint_TWD		NUMERIC(18, 4) DEFAULT (0),		  	   
	   wPhilip_MTBPoint_HKD			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_MTBPoint_CNY			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_MTBPoint_PHP			NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_MTBPoint_TWD			NUMERIC(18, 4) DEFAULT (0),

	   wAust_Point_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wAust_Point_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wAust_Point_AUD				NUMERIC(18, 4) DEFAULT (0),
	   wAust_MTBPoint_CNY			NUMERIC(18, 4) DEFAULT (0),
	   wAust_MTBPoint_HKD			NUMERIC(18, 4) DEFAULT (0),
	   wAust_MTBPoint_AUD			NUMERIC(18, 4) DEFAULT (0),

	   wKorea_Point_KRW				NUMERIC(18, 4) DEFAULT (0),
	   wKorea_Point_CNY				NUMERIC(18, 4) DEFAULT (0),	 	   
	   wKorea_MTBPoint_KRW			NUMERIC(18, 4) DEFAULT (0),
	   wKorea_MTBPoint_CNY			NUMERIC(18, 4) DEFAULT (0),

	   wViet_Point_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wViet_Point_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wViet_MTBPoint_HKD			NUMERIC(18, 4) DEFAULT (0),
	   wViet_MTBPoint_CNY			NUMERIC(18, 4) DEFAULT (0),
	   wViet_MTBPoint_USD 			NUMERIC(18, 4) DEFAULT (0),	

	   wCamb_Point_USD				NUMERIC(18, 4) DEFAULT (0), --OP#16443 本月到期積分 柬埔寨USD
	   wCamb_Point_HKD				NUMERIC(18, 4) DEFAULT (0),
	   wCamb_Point_CNY				NUMERIC(18, 4) DEFAULT (0),
	   wCamb_MTBPoint_USD			NUMERIC(18, 4) DEFAULT (0), --OP#16443 本月到期積分 柬埔寨USD
	   wCamb_MTBPoint_HKD			NUMERIC(18, 4) DEFAULT (0),
	   wCamb_MTBPoint_CNY			NUMERIC(18, 4) DEFAULT (0)
    );

    CREATE TABLE #sPointToCash (
	   wAgentCodeIn					VARCHAR(14),
	   wMacau_PointToCash_HKD		NUMERIC(18, 4) DEFAULT (0),
	   wMacau_PointToCash_CNY		NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_PointToCash_HKD		NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_PointToCash_CNY		NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_PointToCash_PHP		NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_PointToCash_TWD		NUMERIC(18, 4) DEFAULT (0),
	   wAust_PointToCash_CNY		NUMERIC(18, 4) DEFAULT (0), --OP#16443
	   wAust_PointToCash_HKD		NUMERIC(18, 4) DEFAULT (0),
	   wAust_PointToCash_AUD		NUMERIC(18, 4) DEFAULT (0),--OP#16443
	   wKorea_PointToCash_KRW		NUMERIC(18, 4) DEFAULT (0),
	   wKorea_PointToCash_CNY		NUMERIC(18, 4) DEFAULT (0),
	   wViet_PointToCash_HKD		NUMERIC(18, 4) DEFAULT (0),
	   wViet_PointToCash_CNY		NUMERIC(18, 4) DEFAULT (0),
	   wCamb_PointToCash_HKD		NUMERIC(18, 4) DEFAULT (0),
	   wCamb_PointToCash_CNY		NUMERIC(18, 4) DEFAULT (0),
	   wCamb_PointToCash_USD		NUMERIC(18, 4) DEFAULT (0) --OP#16443
    );

    CREATE TABLE #sPointExpired (
	   wAgentCodeIn		   VARCHAR(14),
	   wMacau_MthIntExpired_HKD NUMERIC(18, 4) DEFAULT (0),
	   wMacau_MthIntExpired_CNY NUMERIC(18, 4) DEFAULT (0),		 	   
	   wMacau_MTBExpired_HKD NUMERIC(18, 4) DEFAULT (0),
	   wMacau_MTBExpired_CNY NUMERIC(18, 4) DEFAULT (0),

	   wPhilip_TeleExpired_HKD  NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_TeleExpired_CNY  NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_TeleExpired_PHP  NUMERIC(18, 4) DEFAULT (0),--OP#16443  
	   wPhilip_TeleExpired_TWD  NUMERIC(18, 4) DEFAULT (0),--OP#16443
	   wPhilip_MTBExpired_HKD   NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_MTBExpired_CNY   NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_MTBExpired_PHP   NUMERIC(18, 4) DEFAULT (0),
	   wPhilip_MTBExpired_TWD   NUMERIC(18, 4) DEFAULT (0),


	   wAust_Expired_CNY	   NUMERIC(18, 4) DEFAULT (0),
	   wAust_Expired_HKD	   NUMERIC(18, 4) DEFAULT (0),
	   wAust_Expired_AUD	   NUMERIC(18, 4) DEFAULT (0),
	   wAust_MTBExpired_CNY	   NUMERIC(18, 4) DEFAULT (0),
	   wAust_MTBExpired_HKD	   NUMERIC(18, 4) DEFAULT (0),
	   wAust_MTBExpired_AUD	   NUMERIC(18, 4) DEFAULT (0),

	   wKorea_Expired_KRW	   NUMERIC(18, 4) DEFAULT (0),
	   wKorea_Expired_CNY	   NUMERIC(18, 4) DEFAULT (0),
	   wKorea_MTBExpired_KRW	   NUMERIC(18, 4) DEFAULT (0),
	   wKorea_MTBExpired_CNY	   NUMERIC(18, 4) DEFAULT (0),

	   wViet_Expired_HKD	   NUMERIC(18, 4) DEFAULT (0),
	   wViet_Expired_CNY	   NUMERIC(18, 4) DEFAULT (0),
	   wViet_MTBExpired_HKD	   NUMERIC(18, 4) DEFAULT (0),
	   wViet_MTBExpired_CNY	   NUMERIC(18, 4) DEFAULT (0),
	   wViet_MTBExpired_USD	   NUMERIC(18, 4) DEFAULT (0),

	   wCamb_Expired_HKD	   NUMERIC(18, 4) DEFAULT (0),
	   wCamb_Expired_CNY	   NUMERIC(18, 4) DEFAULT (0),
	   wCamb_Expired_USD	   NUMERIC(18, 4) DEFAULT (0),
	   wCamb_MTBExpired_HKD	   NUMERIC(18, 4) DEFAULT (0),
	   wCamb_MTBExpired_CNY	   NUMERIC(18, 4) DEFAULT (0),
	   wCamb_MTBExpired_USD	   NUMERIC(18, 4) DEFAULT (0)
    );
    CREATE TABLE #sAgentTypeLst (
	   wAgentCodeIn	VARCHAR(14),
	   wAgentCount		INT,
	   wGamblersCount	INT,
	   wAgentCapital	NUMERIC(22, 4),
	   wGamblersCapital NUMERIC(22, 4),
	   wAgentType		VARCHAR(15)
    );

    DECLARE @sNextYearMth VARCHAR(8);
    DECLARE @sDateString VARCHAR(8);
    DECLARE @sCurYearMth VARCHAR(6);
    DECLARE @sCurYear VARCHAR(4);
    DECLARE @sCurMth VARCHAR(2);

    SET @sCurYearMth = CONVERT(VARCHAR(6), GETDATE(), 112);
    SET @sCurYear = LEFT(@sCurYearMth, 4);
    SET @sCurMth = RIGHT(@sCurYearMth, 2);
    SET @sDateString = @pYearMth + '01';

    SET @sNextYearMth = CONVERT(VARCHAR(6), DATEADD(MONTH, 1, CONVERT(DATETIME, @sDateString)), 112);

    SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');

    INSERT INTO #sAgentTypeLst (	wAgentCodeIn,
							wAgentCount,
							wGamblersCount,
							wAgentCapital,
							wGamblersCapital,
							wAgentType
						 )
    EXEC spq.GetAgentTypeRatioV2 '', @sCurMth, @sCurYear, 0;

    -- BF settle
  --  WITH cteAllBFTran AS
  --  (
	 --  SELECT RowID, wPeriodCodeIn_Process, wActionType, wItemGrp, wCompNo, wCageCodeIn, wAgentCodeIn, wExpirePeriod, wStatus, wLastSettleDate FROM dbo.eBFTran AS ebt WITH (NOLOCK)
	 --  UNION ALL
	 --  SELECT RowID, wPeriodCodeIn_Process, wActionType, wItemGrp, wCompNo, wCageCodeIn, wAgentCodeIn, wExpirePeriod, wStatus, wLastSettleDate FROM arch.vwBFTran AS vbt WITH (NOLOCK)
  --  ),
  --  cteAllBFTranSettle AS
  --  (
	 --  SELECT wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts WITH (NOLOCK)
	 --  UNION ALL
	 --  SELECT wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts WITH (NOLOCK)
  --  )	     
  --  SELECT
	 --  ebts.wBFRID,
	 --  SUM(ebts.wAmount) AS wTotSetAmt
  --  INTO #sBFPointSettle
  --  FROM cteAllBFTranSettle ebts
  --  INNER JOIN cteAllBFTran ebt ON ebt.RowID = ebts.wSettleRID
  --  INNER JOIN dbo.mSettlePeriod p ON p.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
  --  WHERE ebt.wActionType = 'ADJ'
		--AND ebt.wItemGrp = 'DRINK'
		--AND p.wYear + p.wMonth <= @pYearMth
		--AND ebts.wBFRID IN (
		--				   SELECT ebt.RowID
		--				   FROM cteAllBFTran ebt
		--				   INNER JOIN dbo.mSettlePeriod p ON p.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
		--				   INNER JOIN dbo.mSettlePeriod msp3 ON msp3.wCompNo = ebt.wCompNo AND msp3.wCageCodeIn = ebt.wCageCodeIn AND msp3.wYear + msp3.wMonth = @pYearMth
		--				   WHERE ebt.wItemGrp = 'DRINK'
		--					    AND ebt.wActionType = ''
		--					    AND (ebt.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		--					    AND ebt.wExpirePeriod >= @sNextYearMth
		--					    AND p.wYear + p.wMonth <= @pYearMth
		--					    AND (ebt.wStatus = 'O' OR ebt.wLastSettleDate IS NULL OR (ebt.wStatus = 'C' AND ebt.wLastSettleDate > msp3.wEndDate))
		--			    )
  --  GROUP BY ebts.wBFRID;

    ----------------------------------------------------------------------
    -- Trans List
    ----------------------------------------------------------------------

    WITH cteAllBFTran AS
    (
	   SELECT wAgentCodeIn, wCurrCode, wPointType, wInAmt, wTotSetAmt, wCompNo, wCageCodeIn, wPeriodCodeIn, wPeriodCodeIn_Process, RowID,
	   wItemGrp, wActionType, wExpirePeriod, wStatus, wLastSettleDate, wSettleTranNo FROM dbo.eBFTran AS ebt WITH (NOLOCK)
	   UNION ALL
	   SELECT wAgentCodeIn, wCurrCode, wPointType, wInAmt, wTotSetAmt, wCompNo, wCageCodeIn, wPeriodCodeIn, wPeriodCodeIn_Process, RowID,
	   wItemGrp, wActionType, wExpirePeriod, wStatus, wLastSettleDate, wSettleTranNo FROM arch.vwBFTran AS vbt WITH (NOLOCK)
    ),
    cteAllSettleTran AS (
	   SELECT wSettleTranNo, wAgentCodeIn, wYearMth FROM dbo.eSettleTran AS est
	   UNION ALL
	   SELECT wSettleTranNo, wAgentCodeIn, wYearMth FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
    ),
    cteData AS
    (
	   SELECT
		  ebt.wAgentCodeIn,
		  --澳門  -------------------------------------------------------------------------------------------------------------------------------
		  --永利不通用累數(HKD) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '1' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, '') = 'WYNN_NONSHARE_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wMacau_BFWynnNonShare_HKD,
		  --永利不通用累數(CNY) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '1' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, '') = 'WYNN_NONSHARE_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wMacau_BFWynnNonShare_CNY,

		 -- --永利累數(HKD) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '1' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN
			--    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wMacau_BFNonShare_HKD,
		 -- --永利累數(CNY) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '1' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN
			--    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wMacau_BFNonShare_CNY,


		  --通用館累數(HKD) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wMacau_BFShare_HKD,
		  --通用館累數(CNY) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wMacau_BFShare_CNY,

			--永利通用累數(HKD) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '1' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, '') = 'WYNN_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wMacau_BFWynnShare_HKD,  
		  --永利通用累數(CNY) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '1' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, '') = 'WYNN_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wMacau_BFWynnShare_CNY,

		   --MTB通用館累數(HKD)  [B/F]
			 SUM(   (CASE
				    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, '') = 'MTB_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wMacau_BF_MTB_HKD,
		  --MTB通用館累數(CNY) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, '') = 'MTB_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wMacau_BF_MTB_CNY,

		 -- --月息積分累數(HKD) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTHINT_POINT' THEN
			--    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wMacau_BFShare_MTHINT_HKD,
		 -- --月息積分累數(CNY) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTHINT_POINT' THEN
			--    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wMacau_BFShare_MTHINT_CNY,
		  -- 菲律賓 -------------------------------------------------------------------------------------------------------------------------------

		  --通用館累數(HKD) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND (mc.wLocationGrp = 'philip01' OR mc.wLocationGrp = 'philip02') AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wPhilip_BFShare_HKD,
		  --通用館累數(CNY) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND (mc.wLocationGrp = 'philip01' OR mc.wLocationGrp = 'philip02') AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wPhilip_BFShare_CNY,
		  --通用館累數(PHP) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'PHP' AND mc.wDrinkGrp = '0' AND (mc.wLocationGrp = 'philip01' OR mc.wLocationGrp = 'philip02') AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wPhilip_BFShare_PHP,
		 --通用館累數(NTD) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'NTD' AND mc.wDrinkGrp = '0' AND (mc.wLocationGrp = 'philip01' OR mc.wLocationGrp = 'philip02') AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wPhilip_BFShare_TWD,
		  --電投累數(HKD) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND (mc.wLocationGrp = 'philip01' OR mc.wLocationGrp = 'philip02') AND ebt.wPointType = 'TELEBET_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wPhilip_BFShare_TELEB_HKD,
		  --電投累數(CNY) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND (mc.wLocationGrp = 'philip01' OR mc.wLocationGrp = 'philip02') AND ebt.wPointType = 'TELEBET_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wPhilip_BFShare_TELEB_CNY,
		  --電投累數(PHP) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'PHP' AND mc.wDrinkGrp = '0' AND (mc.wLocationGrp = 'philip01' OR mc.wLocationGrp = 'philip02') AND ebt.wPointType = 'TELEBET_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wPhilip_BFShare_TELEB_PHP,
		   --電投累數(TWD) [B/F] OP#16443
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'TWD' AND mc.wDrinkGrp = '0' AND (mc.wLocationGrp = 'philip01' OR mc.wLocationGrp = 'philip02') AND ebt.wPointType = 'TELEBET_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wPhilip_BFShare_TELEB_TWD,


		  --額外累數(HKD) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND (mc.wLocationGrp = 'philip01' OR mc.wLocationGrp = 'philip02') AND ebt.wPointType = 'MTB_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wPhilip_BFShare_MTB_HKD,
		  --額外累數(CNY) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND (mc.wLocationGrp = 'philip01' OR mc.wLocationGrp = 'philip02') AND ebt.wPointType = 'MTB_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wPhilip_BFShare_MTB_CNY,
		  --額外累數(PHP) [B/F]
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'PHP' AND mc.wDrinkGrp = '0' AND (mc.wLocationGrp = 'philip01' OR mc.wLocationGrp = 'philip02') AND ebt.wPointType = 'MTB_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wPhilip_BFShare_MTB_PHP,
		   --額外累數(TWD) [B/F] OP#16443
		  SUM(   (CASE
				    WHEN ebt.wCurrCode = 'TWD' AND mc.wDrinkGrp = '0' AND (mc.wLocationGrp = 'philip01' OR mc.wLocationGrp = 'philip02') AND ebt.wPointType = 'MTB_POINT' THEN
			    (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				    ELSE 0
			    END
			    )
			) AS wPhilip_BFShare_MTB_TWD,
		  -------------------------------------------------------------------------------------------------------------------------------

		  -- Australia
		  --澳洲累數(CNY) [B/F]
		  SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'aust01'  AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_BFShare_CNY,
		  --澳洲累數(HKD) [B/F]
		  SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'aust01'  AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_BFShare_HKD,
		  --澳洲累數(AUD) [B/F]
		  SUM((CASE WHEN ebt.wCurrCode = 'AUD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'aust01'  AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_BFShare_AUD,

		  --澳洲額外累數(CNY) [B/F]
		  SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'aust01' AND ebt.wPointType = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_BFShare_MTB_CNY,
		  --澳洲額外累數(HKD) [B/F]
		  SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'aust01' AND ebt.wPointType = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_BFShare_MTB_HKD,
		  --澳洲額外累數(AUD) [B/F]
		  SUM((CASE WHEN ebt.wCurrCode = 'AUD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'aust01' AND ebt.wPointType = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_BFShare_MTB_AUD,


		  -- Korea																																												  
		  SUM((CASE WHEN ebt.wCurrCode = 'KRW' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'kor01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wKorea_BFShare_KRW,
		  SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'kor01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wKorea_BFShare_CNY,
		  SUM((CASE WHEN ebt.wCurrCode = 'KRW' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'kor01' AND ISNULL(ebt.wPointType, '') = 'MTB_POINT'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wKorea_BFShare_MTB_KRW,
		  SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'kor01' AND ISNULL(ebt.wPointType, '') = 'MTB_POINT'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wKorea_BFShare_MTB_CNY,
		  -- Vietnam
		  --越南累數(CNY) [B/F]
		  SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'viet01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wViet_BFShare_HKD,
		  --越南累數(AUD) [B/F]
		  SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'viet01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wViet_BFShare_CNY,

		  --越南額外累數(CNY) [B/F]
		  SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'viet01' AND ISNULL(ebt.wPointType, '') = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wViet_BFShare_MTB_HKD,
		  --越南額外累數(AUD) [B/F]
		  SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'viet01' AND ISNULL(ebt.wPointType, '') = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wViet_BFShare_MTB_CNY,
		  --柬埔寨累數(USD) [B/F] OP#16443
		  SUM((CASE WHEN ebt.wCurrCode = 'USD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'camb01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wCamb_BFShare_USD,
		  SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'camb01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wCamb_BFShare_HKD,
		  SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'camb01'AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wCamb_BFShare_CNY	,

		  SUM((CASE WHEN ebt.wCurrCode = 'USD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'camb01' AND ISNULL(ebt.wPointType, '') = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wCamb_BFShare_MTB_USD,
		  SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'camb01'AND ISNULL(ebt.wPointType, '') = 'MTB_POINT'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wCamb_BFShare_MTB_HKD,
		  SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'camb01' AND ISNULL(ebt.wPointType, '') = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wCamb_BFShare_MTB_CNY
	   FROM cteAllBFTran ebt
	   INNER JOIN dbo.mCompany mc ON mc.wCompNo = ebt.wCompNo
	   INNER JOIN dbo.mCage cg ON cg.wCageCodeIn = ebt.wCageCodeIn
	   INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn
	   INNER JOIN dbo.mSettlePeriod msp2 ON ebt.wPeriodCodeIn_Process = msp2.wPeriodCodeIn
	   --INNER JOIN dbo.mSettlePeriod msp3 ON msp3.wCompNo = ebt.wCompNo AND msp3.wCageCodeIn = ebt.wCageCodeIn AND msp3.wYear + msp3.wMonth = @pYearMth
	   --LEFT JOIN #sBFPointSettle csp ON csp.wBFRID = ebt.RowID
	   WHERE ebt.wItemGrp = 'DRINK'
		    AND ebt.wActionType = ''
		    AND (ebt.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND msp.wYear + msp.wMonth <= @pYearMth
		    AND msp2.wYear + msp2.wMonth <= @pYearMth
		    AND ebt.wExpirePeriod >= @pYearMth
			AND ebt.wStatus = 'O' 
		    --AND (ebt.wStatus = 'O' OR ebt.wLastSettleDate IS NULL OR (ebt.wStatus = 'C' AND ebt.wLastSettleDate >= msp3.wEndDate))
	   GROUP BY ebt.wAgentCodeIn
	  -- UNION ALL
	  -- -- Current month point
	  -- SELECT
		 -- ebt.wAgentCodeIn,
		 -- -- Macau  -------------------------------------------------------------------------------------------------------------------------------

		 -- --永利累數(HKD) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '1' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wMacau_BFNonShare_HKD,
		 -- --永利累數(CNY) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '1' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wMacau_BFNonShare_CNY,


		 -- --通用館累數(HKD) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wMacau_BFShare_HKD,
		 -- --通用館累數(CNY) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wMacau_BFShare_CNY,


		 -- --月息積分累數(HKD) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTHINT_POINT' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wMacau_BFShare_MTHINT_HKD,
		 -- --月息積分累數(CNY) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'mac01' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTHINT_POINT' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wMacau_BFShare_MTHINT_CNY,
		 -- -- Manila -------------------------------------------------------------------------------------------------------------------------------

		 -- --通用館累數(HKD) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'philip02' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wPhilip_BFShare_HKD,
		 -- --通用館累數(CNY) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'philip02' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wPhilip_BFShare_CNY,
		 -- --通用館累數(PHP) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'PHP' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'philip02' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wPhilip_BFShare_PHP,
		 --  --通用館累數(NTD) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'NTD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'philip02' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wPhilip_BFShare_NTD,
		 -- --電投累數(HKD) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'philip02' AND ebt.wPointType = 'TELEBET_POINT' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wPhilip_BFShare_TELEB_HKD,
		 -- --電投累數(CNY) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'philip02' AND ebt.wPointType = 'TELEBET_POINT' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wPhilip_BFShare_TELEB_CNY,
		 -- --電投累數(PHP) [B/F]
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'PHP' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'philip02' AND ebt.wPointType = 'TELEBET_POINT' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wPhilip_BFShare_TELEB_PHP,
		 ----電投累數(NTD) [B/F] OP#16443
		 -- SUM(   (CASE
			--	    WHEN ebt.wCurrCode = 'NTD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'philip02' AND ebt.wPointType = 'TELEBET_POINT' THEN (ISNULL(ebt.wInAmt, 0))
			--	    ELSE 0
			--    END
			--    )
			--) AS wPhilip_BFShare_TELEB_NTD,
		 -- -------------------------------------------------------------------------------------------------------------------------------

		 -- -- Australia
		 -- --澳洲累數(CNY) [B/F]
		 -- SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'aust01' THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wAust_BFShare_CNY,
		 -- --澳洲累數(AUD) [B/F]
		 -- SUM((CASE WHEN ebt.wCurrCode = 'AUD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'aust01' THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wAust_BFShare_AUD,

		 -- -- Korea
		 -- SUM((CASE WHEN ebt.wCurrCode = 'KRW' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'kor01' THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wKorea_BFShare_KRW,

		 -- -- Vietnam
		 -- --越南累數(CNY) [B/F]
		 -- SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'viet01' THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wViet_BFShare_HKD,
		 -- --越南累數(AUD) [B/F]
		 -- SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'viet01' THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wViet_BFShare_CNY,
		 -- --柬埔寨(USD) [B/F] OP#16443
		 -- SUM((CASE WHEN ebt.wCurrCode = 'USD' AND mc.wDrinkGrp = '0' AND mc.wLocationGrp = 'camb01' THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wCamb_BFShare_USD
	  -- FROM cteAllBFTran ebt
	  -- INNER JOIN dbo.mCompany mc ON mc.wCompNo = ebt.wCompNo
	  -- INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn
	  -- INNER JOIN cteAllSettleTran est ON est.wSettleTranNo = ebt.wSettleTranNo AND est.wAgentCodeIn = ebt.wAgentCodeIn
	  -- WHERE ebt.wItemGrp = 'DRINK' AND ebt.wActionType = '' AND (ebt.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '') AND est.wYearMth = @pYearMth AND ebt.wExpirePeriod > @pYearMth
	  -- GROUP BY ebt.wAgentCodeIn
    )
    INSERT INTO #sTranList (	 wAgentCodeIn,
						   wMacau_BFWynnNonShare_HKD, --2019-08-30,OP#32217,[新會籍] 新增報表內的內容
						   wMacau_BFWynnNonShare_CNY,
						   wMacau_BFShare_HKD	,
						   wMacau_BFShare_CNY	,
						   wMacau_BFWynnShare_HKD,
						   wMacau_BFWynnShare_CNY,
						   wMacau_BF_MTB_HKD,
						   wMacau_BF_MTB_CNY,

						   wPhilip_BFShare_HKD	,
						   wPhilip_BFShare_CNY	,
						   wPhilip_BFShare_PHP	,
						   wPhilip_BFShare_TWD	, --OP#16443 通用館累數 		
						   wPhilip_BFShare_TELEB_HKD,
						   wPhilip_BFShare_TELEB_CNY,
						   wPhilip_BFShare_TELEB_PHP,
						   wPhilip_BFShare_TELEB_TWD,--OP#16443 通用電投累數
						   
						   wPhilip_BFShare_MTB_HKD,
						   wPhilip_BFShare_MTB_CNY,
						   wPhilip_BFShare_MTB_PHP,
						   wPhilip_BFShare_MTB_TWD,--OP#16443 通用額外累數
						   wAust_BFShare_CNY,
						   wAust_BFShare_HKD,
						   wAust_BFShare_AUD,
						   wAust_BFShare_MTB_CNY,
						   wAust_BFShare_MTB_HKD,
						   wAust_BFShare_MTB_AUD,

						   wKorea_BFShare_KRW,	
						   wKorea_BFShare_CNY,
						   wKorea_BFShare_MTB_KRW,	
						   wKorea_BFShare_MTB_CNY,

						   wViet_BFShare_HKD,
						   wViet_BFShare_CNY,	  
						   wViet_BFShare_MTB_HKD ,		   						   
						   wViet_BFShare_MTB_CNY,

						   wCamb_BFShare_USD,--OP#16443 柬埔寨累數
						   wCamb_BFShare_HKD,
						   wCamb_BFShare_CNY,

						   wCamb_BFShare_MTB_USD,--OP#16443 柬埔寨累數
						   wCamb_BFShare_MTB_HKD,
						   wCamb_BFShare_MTB_CNY,

						   wMacau_CurExpired_HKD,
						   wMacau_CurExpired_CNY,
						   wMacau_CurExpired_MthInt_HKD,
						   wMacau_CurExpired_MthInt_CNY,
						   wMacau_CurExpired_MTB_HKD,
						   wMacau_CurExpired_MTB_CNY,


						   wPhilip_CurExpired_HKD,
						   wPhilip_CurExpired_CNY,
						   wPhilip_CurExpired_PHP,
						   wPhilip_CurExpired_TWD,
						   wPhilip_CurTeleExpired_PHP,
						   wPhilip_CurTeleExpired_HKD,
						   wPhilip_CurTeleExpired_CNY,
						   wPhilip_CurTeleExpired_TWD,

						   wPhilip_CurExpired_MTB_PHP,
						   wPhilip_CurExpired_MTB_HKD,
						   wPhilip_CurExpired_MTB_CNY,
						   wPhilip_CurExpired_MTB_TWD,

						   wAust_CurExpired_CNY	,
						   wAust_CurExpired_HKD	,
						   wAust_CurExpired_AUD	,
						   wAust_CurExpired_MTB_CNY	,
						   wAust_CurExpired_MTB_HKD	,
						   wAust_CurExpired_MTB_AUD	,
												   
						   wKorea_CurExpired_KRW,
						   wKorea_CurExpired_CNY,
						   wKorea_CurExpired_MTB_KRW,
						   wKorea_CurExpired_MTB_CNY,	
						   wViet_CurExpired_HKD	,
						   wViet_CurExpired_CNY	,	
						   wViet_CurExpired_MTB_HKD	,
						   wViet_CurExpired_MTB_CNY	,  
						   wViet_CurExpired_MTB_USD ,
						   wCamb_CurExpired_USD	,--OP#16443 本月到期積分 柬埔寨USD
						   wCamb_CurExpired_HKD	,
						   wCamb_CurExpired_CNY	,
						   
						   wCamb_CurExpired_MTB_USD	,
						   wCamb_CurExpired_MTB_HKD	,
						   wCamb_CurExpired_MTB_CNY	,


						   wMacau_PointToCash_HKD,
						   wMacau_PointToCash_CNY,
						   wPhilip_PointToCash_HKD,
						   wPhilip_PointToCash_CNY,
						   wPhilip_PointToCash_PHP,
						   wPhilip_PointToCash_TWD,
						   wAust_PointToCash_CNY,--OP#16443 折現積分  澳洲
						   wAust_PointToCash_HKD,
						   wAust_PointToCash_AUD,--OP#16443 折現積分  澳洲
						   wKorea_PointToCash_KRW,
						   wKorea_PointToCash_CNY,
						   wViet_PointToCash_HKD,
						   wViet_PointToCash_CNY,
						   wCamb_PointToCash_HKD,
						   wCamb_PointToCash_CNY,
						   wCamb_PointToCash_USD,--OP#16443 折現積分 柬埔寨

						 wMacau_MthIntExpired_HKD,
						 wMacau_MthIntExpired_CNY,
						 wMacau_MTBExpired_HKD,
						 wMacau_MTBExpired_CNY,
						 wPhilip_TeleExpired_HKD,
						 wPhilip_TeleExpired_CNY,
						 wPhilip_TeleExpired_PHP,--OP#16443
						 wPhilip_TeleExpired_TWD,--OP#16443
						 
						 wPhilip_MTBExpired_HKD,
						 wPhilip_MTBExpired_CNY,
						 wPhilip_MTBExpired_PHP,
						 wPhilip_MTBExpired_TWD,

						 wAust_Expired_CNY,
						 wAust_Expired_HKD,
						 wAust_Expired_AUD,
						 wAust_MTBExpired_CNY, 
						 wAust_MTBExpired_HKD,
						 wAust_MTBExpired_AUD,
						 wKorea_Expired_KRW,
						 wKorea_Expired_CNY,
						 
						 wKorea_MTBExpired_KRW,
						 wKorea_MTBExpired_CNY,	  
						 wViet_Expired_HKD,
						 wViet_Expired_CNY,
						 wViet_MTBExpired_HKD,	  
						 wViet_MTBExpired_CNY,
						 wViet_MTBExpired_USD,		
						 wCamb_Expired_HKD,
						 wCamb_Expired_CNY,
						 wCamb_Expired_USD,
						 wCamb_MTBExpired_HKD,
						 wCamb_MTBExpired_CNY,
						 wCamb_MTBExpired_USD
					  )
    SELECT
	   ma.wAgentCodeIn,
	   ISNULL(SUM(cd.wMacau_BFWynnNonShare_HKD), 0) AS wMacau_BFWynnNonShare_HKD,
	   ISNULL(SUM(cd.wMacau_BFWynnNonShare_CNY), 0) AS wMacau_BFWynnNonShare_CNY,
	   ISNULL(SUM(cd.wMacau_BFShare_HKD), 0) AS wMacau_BFShare_HKD,
	   ISNULL(SUM(cd.wMacau_BFShare_CNY), 0) AS wMacau_BFShare_CNY,				   
	   ISNULL(SUM(cd.wMacau_BFWynnShare_HKD), 0) AS wMacau_BFWynnShare_HKD,
	   ISNULL(SUM(cd.wMacau_BFWynnShare_CNY), 0) AS wMacau_BFWynnShare_CNY,
	   ISNULL(SUM(cd.wMacau_BF_MTB_HKD), 0) AS wMacau_BF_MTB_HKD,
	   ISNULL(SUM(cd.wMacau_BF_MTB_CNY), 0) AS wMacau_BF_MTB_CNY,		   
	   ISNULL(SUM(cd.wPhilip_BFShare_HKD), 0) AS wPhilip_BFShare_HKD,
	   ISNULL(SUM(cd.wPhilip_BFShare_CNY), 0) AS wPhilip_BFShare_CNY,
	   ISNULL(SUM(cd.wPhilip_BFShare_PHP), 0) AS wPhilip_BFShare_PHP,
	   ISNULL(SUM(cd.wPhilip_BFShare_TWD), 0) AS wPhilip_BFShare_TWD, --OP#16443	   
	   ISNULL(SUM(cd.wPhilip_BFShare_TELEB_HKD), 0) AS wPhilip_BFShare_TELEB_HKD,
	   ISNULL(SUM(cd.wPhilip_BFShare_TELEB_CNY), 0) AS wPhilip_BFShare_TELEB_CNY,
	   ISNULL(SUM(cd.wPhilip_BFShare_TELEB_PHP), 0) AS wPhilip_BFShare_TELEB_PHP,
	   ISNULL(SUM(cd.wPhilip_BFShare_TELEB_TWD), 0) AS wPhilip_BFShare_TELEB_TWD, --OP#16443
	   
	   ISNULL(SUM(cd.wPhilip_BFShare_MTB_HKD), 0) AS wPhilip_BFShare_MTB_HKD,
	   ISNULL(SUM(cd.wPhilip_BFShare_MTB_CNY), 0) AS wPhilip_BFShare_MTB_CNY,
	   ISNULL(SUM(cd.wPhilip_BFShare_MTB_PHP), 0) AS wPhilip_BFShare_MTB_PHP,
	   ISNULL(SUM(cd.wPhilip_BFShare_MTB_TWD), 0) AS wPhilip_BFShare_MTB_TWD, 			  
	   ISNULL(SUM(cd.wAust_BFShare_CNY), 0) AS wAust_BFShare_CNY,
	   ISNULL(SUM(cd.wAust_BFShare_HKD), 0) AS wAust_BFShare_HKD,
	   ISNULL(SUM(cd.wAust_BFShare_AUD), 0) AS wAust_BFShare_AUD,
	   ISNULL(SUM(cd.wAust_BFShare_MTB_CNY), 0) AS wAust_BFShare_MTB_CNY,
	   ISNULL(SUM(cd.wAust_BFShare_MTB_HKD), 0) AS wAust_BFShare_MTB_HKD,
	   ISNULL(SUM(cd.wAust_BFShare_MTB_AUD), 0) AS wAust_BFShare_MTB_AUD,	 

	   ISNULL(SUM(cd.wKorea_BFShare_KRW), 0) AS wKorea_BFShare_KRW,
	   ISNULL(SUM(cd.wKorea_BFShare_CNY), 0) AS wKorea_BFShare_CNY,				 
	   
	   ISNULL(SUM(cd.wKorea_BFShare_MTB_KRW), 0) AS wKorea_BFShare_MTB_KRW,
	   ISNULL(SUM(cd.wKorea_BFShare_MTB_CNY), 0) AS wKorea_BFShare_MTB_CNY,
																		
	   ISNULL(SUM(cd.wViet_BFShare_HKD), 0) AS wViet_BFShare_HKD,
	   ISNULL(SUM(cd.wViet_BFShare_CNY), 0) AS wViet_BFShare_CNY,
	   ISNULL(SUM(cd.wViet_BFShare_MTB_HKD), 0) AS wViet_BFShare_HKD,
	   ISNULL(SUM(cd.wViet_BFShare_MTB_CNY), 0) AS wViet_BFShare_CNY,	  

	   ISNULL(SUM(cd.wCamb_BFShare_USD), 0) AS wCamb_BFShare_USD, --OP#16443
	   ISNULL(SUM(cd.wCamb_BFShare_HKD), 0) AS wCamb_BFShare_HKD,
	   ISNULL(SUM(cd.wCamb_BFShare_CNY), 0) AS wCamb_BFShare_CNY,

	   
	   ISNULL(SUM(cd.wCamb_BFShare_MTB_USD), 0) AS wCamb_BFShare_MTB_USD, --OP#16443
	   ISNULL(SUM(cd.wCamb_BFShare_MTB_HKD), 0) AS wCamb_BFShare_MTB_HKD,
	   ISNULL(SUM(cd.wCamb_BFShare_MTB_CNY), 0) AS wCamb_BFShare_MTB_CNY,
	   --本月到期積分-------------------------------------------
	   --澳門通用館 到期(HKD)
	   0 AS wMacau_CurExpired_HKD,
	   --澳門通用館 到期(CNY)
	   0 AS wMacau_CurExpired_CNY,		 	   
	   --澳門月息 到期(HKD)
	   0 AS wMacau_CurExpired_MthInt_HKD,
	   --澳門月息 到期(CNY)
	   0 AS wMacau_CurExpired_MthInt_CNY,
	   0 AS wMacau_CurExpired_MTB_HKD,
	   0 AS wMacau_CurExpired_MTB_CNY,
	   --菲律賓 通用館 到期(HKD)
	   0 AS wPhilip_CurExpired_HKD,
	   --菲律賓 通用館 到期(CNY)
	   0 AS wPhilip_CurExpired_CNY,
	   --菲律賓 通用館 到期(PHP)
	   0 AS wPhilip_CurExpired_PHP,
	   --菲律賓 通用館 到期(NTD)
	   0 AS wPhilip_CurExpired_TWD,
	   --菲律賓 電投  到期(PHP)
	   0 AS wPhilip_CurTeleExpired_PHP,
	   --菲律賓 電投  到期(HKD)
	   0 AS wPhilip_CurTeleExpired_HKD,
	   --菲律賓 電投  到期(CNY)
	   0 AS wPhilip_CurTeleExpired_CNY,
	   --菲律賓 電投  到期(NTD)
	   0 AS wPhilip_CurTeleExpired_TWD,

	   --菲律賓 額外到期
	   0 AS wPhilip_CurExpired_MTB_PHP,
	   0 AS wPhilip_CurExpired_MTB_HKD,
	   0 AS wPhilip_CurExpired_MTB_CNY,
	   0 AS wPhilip_CurExpired_MTB_TWD,

	   --澳洲  到期(CNY)
	   0 AS wAust_CurExpired_CNY,
	   --澳洲  到期(HKD)
	   0 AS wAust_CurExpired_HKD,
	   --澳洲  到期(AUD)
	   0 AS wAust_CurExpired_AUD,

	   --澳洲  額外到期(CNY)
	   0 AS wAust_CurExpired_MTB_CNY,
	   --澳洲  額外到期(HKD)
	   0 AS wAust_CurExpired_MTB_HKD,
	   --澳洲  額外到期(AUD)
	   0 AS wAust_CurExpired_MTB_AUD,

	   --韓國  到期(KRW)
	   0 AS wKorea_CurExpired_KRW,
	   --韓國  到期(CNY)
	   0 AS wKorea_CurExpired_CNY,

	   --韓國  額外到期(KRW)
	   0 AS wKorea_CurExpired_MTB_KRW,
	   --韓國  額外到期(CNY)
	   0 AS wKorea_CurExpired_MTB_CNY,

	 

	   --越南  到期(HKD)
	   0 AS wViet_CurExpired_HKD,
	   --越南  到期(CNY)
	   0 AS wViet_CurExpired_CNY,

	     --越南  額外到期(HKD)
	   0 AS wViet_CurExpired_MTB_HKD,  
	   --越南  額外到期(CNY)
	   0 AS wViet_CurExpired_MTB_CNY,
	   --越南  額外到期(USD)
	   0 AS wViet_CurExpired_MTB_USD,


	   --柬埔寨 到期(USD)  OP#16443 
	   0 AS wCamb_CurExpired_USD,
	   --柬埔寨 到期(HKD) 
	   0 AS wCamb_CurExpired_HKD,
	   --柬埔寨 到期(CNY) 
	   0 AS wCamb_CurExpired_CNY,


	   --柬埔寨 額外到期(USD)  
	   0 AS wCamb_CurExpired_MTB_USD,
	   --柬埔寨 額外到期(HKD) 
	   0 AS wCamb_CurExpired_MTB_HKD,
	   --柬埔寨 額外到期(CNY) 
	   0 AS wCamb_CurExpired_MTB_CNY,

	   --折現積分 --------------------------------------------------------				
	   --澳門   折現積分(HKD)
	   0 AS wMacau_PointToCash_HKD,
	   --澳門   折現積分(CNY)
	   0 AS wMacau_PointToCash_CNY,
	   --菲律賓 折現積分(HKD)
	   0 AS wPhilip_PointToCash_HKD,
	   --菲律賓 折現積分(CNY)
	   0 AS wPhilip_PointToCash_CNY,
	   --菲律賓 折現積分(PHP)
	   0 AS wPhilip_PointToCash_PHP,
	   --菲律賓 折現積分(TWD)
	   0 AS wPhilip_PointToCash_TWD,
	   --澳洲  折現積分(CNY)
	   0 AS wAust_PointToCash_CNY,
	   --澳洲  折現積分(HKD)
	   0 AS wAust_PointToCash_HKD,
	   --澳洲  折現積分(AUD)
	   0 AS wAust_PointToCash_AUD,
	   --韓國   折現積分(KRW)
	   0 AS wKorea_PointToCash_KRW,
	   --韓國   折現積分(CNY)
	   0 AS wKorea_PointToCash_CNY,
	   --越南   折現積分(HKD)
	   0 AS wViet_PointToCash_HKD,
	   --越南   折現積分(CNY)
	   0 AS wViet_PointToCash_CNY,
	   --柬埔寨 折現積分(USD) OP#16443
	   0 AS wCamb_PointToCash_USD,
	   --柬埔寨 折現積分(HKD)
	   0 AS wCamb_PointToCash_HKD,
	   --柬埔寨 折現積分(CNY)
	   0 AS wCamb_PointToCash_CNY,
	   --殺分--------------------------------------------------------
	   --澳門月息殺分(HKD)
	   0 AS wMacau_MthIntExpired_HKD,
	   --澳門月息殺分(CNY)
	   0 AS wMacau_MthIntExpired_CNY,

	   --澳門額外殺分(HKD)
	   0 AS wMacau_MTBExpired_HKD,
	   --澳門額外殺分(CNY)
	   0 AS wMacau_MTBExpired_CNY,

	   --菲律賓電投殺分(HKD)
	   0 AS wPhilip_TeleExpired_HKD,
	   --菲律賓電投殺分(CNY)
	   0 AS wPhilip_TeleExpired_CNY,
	   --菲律賓電投殺分(PHP) OP#16443
	   0 AS  wPhilip_TeleExpired_PHP,
	   --菲律賓電投殺分(NTD) OP#16443
	   0 AS	 wPhilip_TeleExpired_TWD,

	   --菲律賓額外殺分(HKD)
	   0 AS wPhilip_MTBExpired_HKD,
	   --菲律賓額外殺分(CNY)
	   0 AS wPhilip_MTBExpired_CNY,
	   --菲律賓額外殺分(PHP)
	   0 AS  wPhilip_MTBExpired_PHP,
	   --菲律賓額外殺分(NTD) 
	   0 AS	 wPhilip_MTBExpired_TWD,
									
	   --澳洲殺分(CNY)
	   0 AS wAust_Expired_CNY,
	   --澳洲殺分(HKD)
	   0 AS wAust_Epired_HKD,
	   --澳洲殺分(AUD)
	   0 AS wAust_Expired_AUD,	
	   
	   --澳洲額外殺分(CNY)
	   0 AS wAust_MTBExpired_CNY,
	   --澳洲額外殺分(HKD)
	   0 AS wAust_MTBEpired_HKD,
	   --澳洲額外殺分(AUD)
	   0 AS wAust_MTBExpired_AUD,	

	   --韓國殺分(KRW)
	   0 AS	wKorea_Expired_KRW,
	   --韓國殺分(CNY)
	   0 AS wKorea_Expired_CNY,
	   --韓國額外殺分(KRW)
	   0 AS	wKorea_MTBExpired_KRW,
	   --韓國額外殺分(CNY)
	   0 AS wKorea_MTBExpired_CNY,
	   --越南殺分(HKD)
	   0 AS	wViet_Expired_HKD,
	   --越南殺分(CNY)
	   0 AS	wViet_Expired_CNY,	
	   
	   --越南額外殺分(HKD)
	   0 AS	wViet_MTBExpired_HKD,  
	   --越南額外殺分(CNY)
	   0 AS	wViet_MTBExpired_CNY,
	   --越南額外殺分(USD)
	   0 AS	wViet_MTBExpired_USD,		
	   --柬埔寨殺分(HKD)
	   0 AS	wCamb_Expired_HKD,
	   --柬埔寨殺分(CNY)
	   0 AS	wCamb_Expired_CNY,
	   --柬埔寨殺分(USD)
	   0 AS	wCamb_Expired_USD,
	   --柬埔寨額外殺分(HKD)
	   0 AS	wCamb_MTBExpired_HKD,
	   --柬埔寨額外殺分(CNY)
	   0 AS	wCamb_MTBExpired_CNY,
	   --柬埔寨額外殺分(USD)
	   0 AS	wCamb_MTBExpired_USD
    FROM dbo.mAgent AS ma
    LEFT JOIN cteData AS cd ON cd.wAgentCodeIn = ma.wAgentCodeIn
    WHERE ma.wType = 'AGENT' AND ma.wStatus = 'A' AND (ma.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
    GROUP BY ma.wAgentCodeIn;



    -- BF Settle

    ;
    --WITH cteBFPointSettle AS
    --(
    --SELECT
    --ebts.wBFRID,
    --SUM(ebts.wAmount) AS wTotSetAmt
    --FROM dbo.eBFTranSettle ebts
    --INNER JOIN dbo.eBFTran ebt ON ebt.RowID = ebts.wSettleRID
    --INNER JOIN dbo.mSettlePeriod p ON p.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
    --WHERE ebt.wActionType = 'ADJ'
    --  AND ebt.wItemGrp = 'DRINK'
    --  AND p.wYear + p.wMonth <= @pYearMth
    --  AND ebts.wBFRID IN (
    --			  SELECT ebt.RowID
    --			  FROM dbo.eBFTran ebt
    --			  INNER JOIN dbo.mSettlePeriod p ON p.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
    --			  INNER JOIN dbo.mSettlePeriod msp3 ON msp3.wCompNo = ebt.wCompNo AND msp3.wCageCodeIn = ebt.wCageCodeIn AND msp3.wYear + msp3.wMonth = @pYearMth
    --			  WHERE ebt.wItemGrp = 'DRINK'
    --				   AND ebt.wActionType = ''
    --				   AND ebt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTranList)
    --				   AND ebt.wExpirePeriod >= @sNextYearMth
    --				   AND p.wYear + p.wMonth <= @pYearMth
    --				   AND (ebt.wStatus = 'O' OR ebt.wLastSettleDate IS NULL OR (ebt.wStatus = 'C' AND ebt.wLastSettleDate > msp3.wEndDate))
    --		   )
    --GROUP BY ebts.wBFRID
    --)
    -- BF Point get

    WITH cteAllBFTran AS
    (
	   SELECT wAgentCodeIn, wCurrCode, wPointType, wInAmt, wTotSetAmt, wCompNo, wCageCodeIn, wPeriodCodeIn, wPeriodCodeIn_Process, RowID,
	   wItemGrp, wActionType, wExpirePeriod, wStatus, wLastSettleDate FROM dbo.eBFTran AS ebt WITH (NOLOCK)
	   UNION ALL
	   SELECT wAgentCodeIn, wCurrCode, wPointType, wInAmt, wTotSetAmt, wCompNo, wCageCodeIn, wPeriodCodeIn, wPeriodCodeIn_Process, RowID,
	   wItemGrp, wActionType, wExpirePeriod, wStatus, wLastSettleDate FROM arch.vwBFTran AS vbt WITH (NOLOCK)
    )
    INSERT INTO #sBFTranLst (	  wAgentCodeIn,
						  wMacau_NormalPoint_HKD,
						  wMacau_NormalPoint_CNY,
						  wMacau_MthIntPoint_HKD,
						  wMacau_MthIntPoint_CNY,
						  wMacau_MTBPoint_HKD,
						  wMacau_MTBPoint_CNY,
						  wPhilip_NormalPoint_HKD,
						  wPhilip_NormalPoint_CNY,
						  wPhilip_NormalPoint_PHP,
						  wPhilip_NormalPoint_TWD,
						  wPhilip_TelePoint_HKD,
						  wPhilip_TelePoint_CNY,
						  wPhilip_TelePoint_PHP,   
						  wPhilip_TelePoint_TWD,
						  wPhilip_MTBPoint_HKD,
						  wPhilip_MTBPoint_CNY,
						  wPhilip_MTBPoint_PHP,
						  wPhilip_MTBPoint_TWD,
						  wAust_Point_CNY,
						  wAust_Point_HKD,
						  wAust_Point_AUD,
						  wAust_MTBPoint_CNY,
						  wAust_MTBPoint_HKD,
						  wAust_MTBPoint_AUD,	
						  wKorea_Point_KRW,
						  wKorea_Point_CNY,
						  wKorea_MTBPoint_KRW,
						  wKorea_MTBPoint_CNY,	 
						  wViet_Point_HKD,
						  wViet_Point_CNY,
						  wViet_MTBPoint_HKD,
						  wViet_MTBPoint_CNY,
						  wViet_MTBPoint_USD,
						  wCamb_Point_USD,
						  wCamb_Point_HKD,
	                      wCamb_Point_CNY,						  
						  wCamb_MTBPoint_USD,
						  wCamb_MTBPoint_HKD,
	                      wCamb_MTBPoint_CNY
					   )
    SELECT
	   ebt.wAgentCodeIn,
	   -- 澳門通用館(HKD)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('mac01') AND ebt.wCurrCode = 'HKD' AND mc.wDrinkGrp = 0 AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN
			(ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wMacau_NormalPoint_HKD,
	   -- 澳門通用館(CNY)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('mac01') AND ebt.wCurrCode = 'CNY' AND mc.wDrinkGrp = 0 AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN
			(ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wMacau_NormalPoint_CNY,
	   -- 澳門月息(HKD)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('mac01') AND ebt.wCurrCode = 'HKD' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTHINT_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wMacau_MthIntPoint_HKD,
	   -- 澳門月息(CNY)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('mac01') AND ebt.wCurrCode = 'CNY' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTHINT_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wMacau_MthIntPoint_CNY,

		-- 澳門額外(HKD)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('mac01') AND ebt.wCurrCode = 'HKD' AND ISNULL(ebt.wPointType, '') = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wMacau_MTBPoint_HKD,
	   -- 澳門額外(CNY)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('mac01') AND ebt.wCurrCode = 'CNY' AND ISNULL(ebt.wPointType, '') = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wMacau_MTBPoint_CNY,

	   --菲律賓通用館(HKD)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'HKD' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wPhilip_NormalPoint_HKD,
	   --菲律賓通用館(CNY)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'CNY' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wPhilip_NormalPoint_CNY,
	   --菲律賓通用館(PHP)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'PHP' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wPhilip_NormalPoint_PHP,
	   --菲律賓通用館(TWD)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'TWD' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wPhilip_NormalPoint_TWD,
	   --菲律賓 電投(HKD)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'HKD' AND ebt.wPointType = 'TELEBET_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wPhilip_TelePoint_HKD,
	   --菲律賓 電投(CNY)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'CNY' AND ebt.wPointType = 'TELEBET_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wPhilip_TelePoint_CNY,
	   --菲律賓 電投(PHP)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'PHP' AND ebt.wPointType = 'TELEBET_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wPhilip_TelePoint_PHP,
	   --菲律賓 電投(TWD)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'TWD' AND ebt.wPointType = 'TELEBET_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wPhilip_TelePoint_TWD,

		 --菲律賓 額外(HKD)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'HKD' AND ebt.wPointType = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wPhilip_MTBPoint_HKD,
	   --菲律賓 額外(CNY)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'CNY' AND ebt.wPointType = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wPhilip_MTBPoint_CNY,
	   --菲律賓 額外(PHP)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'PHP' AND ebt.wPointType = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wPhilip_MTBPoint_PHP,
	   --菲律賓 額外(TWD)
	   SUM(	(CASE
				WHEN mc.wLocationGrp IN ('philip01', 'philip02') AND ebt.wCurrCode = 'TWD' AND ebt.wPointType = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))
				ELSE 0
			END
			)
		 ) AS wPhilip_MTBPoint_TWD,


	   --澳洲(CNY)
	   SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'CNY' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_Point_CNY,
	   --澳洲(CNY)
	   SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'HKD' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_Point_HKD,
	   --澳洲(AUD)
	   SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'AUD' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_Point_AUD,
	   --澳洲額外(CNY)
	   SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'CNY'  AND ebt.wPointType = 'MTB_POINT'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0))  ELSE 0 END)) AS wAust_MTBPoint_CNY,
	   --澳洲額外(CNY)
	   SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'HKD'  AND ebt.wPointType = 'MTB_POINT'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_MTBPoint_HKD,
	   --澳洲額外(AUD)
	   SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'AUD'  AND ebt.wPointType = 'MTB_POINT'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wAust_MTBPoint_AUD,


	   --韓國(KRW)
	   SUM((CASE WHEN mc.wLocationGrp IN ('kor01') AND ebt.wCurrCode = 'KRW' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wKorea_Point_KRW,
	   --韓國(CNY)
	   SUM((CASE WHEN mc.wLocationGrp IN ('kor01') AND ebt.wCurrCode = 'CNY' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wKorea_Point_CNY,
	   --韓國額外(KRW)
	   SUM((CASE WHEN mc.wLocationGrp IN ('kor01') AND ebt.wCurrCode = 'KRW' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTB_POINT'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wKorea_MTBPoint_KRW,
	   --韓國額外(CNY)
	   SUM((CASE WHEN mc.wLocationGrp IN ('kor01') AND ebt.wCurrCode = 'CNY' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wKorea_MTBPoint_CNY,
	  
	  --越南(HKD)
	   SUM((CASE WHEN mc.wLocationGrp IN ('viet01') AND ebt.wCurrCode = 'HKD' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wViet_Point_HKD,
	   --越南(CNY)
	   SUM((CASE WHEN mc.wLocationGrp IN ('viet01') AND ebt.wCurrCode = 'CNY' AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wViet_Point_CNY,
	   --越南額外(HKD)
	   SUM((CASE WHEN mc.wLocationGrp IN ('viet01') AND ebt.wCurrCode = 'HKD' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTB_POINT'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wViet_MTBPoint_HKD,
	   --越南額外(CNY)
	   SUM((CASE WHEN mc.wLocationGrp IN ('viet01') AND ebt.wCurrCode = 'CNY'  AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTB_POINT'  THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wViet_MTBPoint_CNY,
	   --越南額外(USD)
	   SUM((CASE WHEN mc.wLocationGrp IN ('viet01') AND ebt.wCurrCode = 'USD' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wViet_MTBPoint_USD,

	   --柬埔寨USD
	   SUM((CASE WHEN mc.wLocationGrp IN ('camb01') AND ebt.wCurrCode = 'USD'  AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wCamb_Point_USD,
	   --柬埔寨HKD
	   SUM((CASE WHEN mc.wLocationGrp IN ('camb01') AND ebt.wCurrCode = 'HKD'  AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wCamb_Point_HKD,
	   --柬埔寨CNY
	   SUM((CASE WHEN mc.wLocationGrp IN ('camb01') AND ebt.wCurrCode = 'CNY'  AND ISNULL(ebt.wPointType, 'NORMAL') = 'NORMAL' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wCamb_Point_CNY,
	   --柬埔寨額USD
	   SUM((CASE WHEN mc.wLocationGrp IN ('camb01') AND ebt.wCurrCode = 'USD' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wCamb_MTBPoint_USD,
	   --柬埔寨額HKD
	   SUM((CASE WHEN mc.wLocationGrp IN ('camb01') AND ebt.wCurrCode = 'HKD' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wCamb_MTBPoint_HKD,
	   --柬埔寨額CNY
	   SUM((CASE WHEN mc.wLocationGrp IN ('camb01') AND ebt.wCurrCode = 'CNY' AND ISNULL(ebt.wPointType, 'NORMAL') = 'MTB_POINT' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(ebt.wTotSetAmt, 0)) ELSE 0 END)) AS wCamb_MTBPoint_CNY
    FROM cteAllBFTran ebt WITH (NOLOCK)
    INNER JOIN dbo.mCompany mc WITH (NOLOCK) ON mc.wCompNo = ebt.wCompNo
    INNER JOIN dbo.mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = ebt.wCageCodeIn
    INNER JOIN dbo.mSettlePeriod msp WITH (NOLOCK) ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn
    INNER JOIN dbo.mSettlePeriod msp2 WITH (NOLOCK) ON ebt.wPeriodCodeIn_Process = msp2.wPeriodCodeIn
    --INNER JOIN dbo.mSettlePeriod msp3 WITH (NOLOCK) ON msp3.wCompNo = ebt.wCompNo AND msp3.wCageCodeIn = ebt.wCageCodeIn AND msp3.wYear + msp3.wMonth = @pYearMth
    --LEFT JOIN #sBFPointSettle csp ON csp.wBFRID = ebt.RowID
    WHERE ebt.wItemGrp = 'DRINK'
		AND ebt.wActionType = ''
		AND ebt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTranList)
		--AND ebt.wExpirePeriod = @sNextYearMth
		AND msp.wYear + msp.wMonth <= @pYearMth
		AND msp2.wYear + msp2.wMonth <= @pYearMth
		AND ebt.wExpirePeriod = @pYearMth
		AND ebt.wStatus = 'O'
		--AND (ebt.wStatus = 'O' OR ebt.wLastSettleDate IS NULL OR (ebt.wStatus = 'C' AND ebt.wLastSettleDate > msp3.wEndDate))
    GROUP BY ebt.wAgentCodeIn;


    --本月到期積分-------------------------------------------
    UPDATE t
    SET
	   t.wMacau_CurExpired_HKD = b.wMacau_NormalPoint_HKD,
	   t.wMacau_CurExpired_CNY = b.wMacau_NormalPoint_CNY,
	   t.wMacau_CurExpired_MthInt_HKD = b.wMacau_MthIntPoint_HKD,
	   t.wMacau_CurExpired_MthInt_CNY = b.wMacau_MthIntPoint_CNY,
	   t.wMacau_CurExpired_MTB_HKD=b.wMacau_MTBPoint_HKD,
	   t.wMacau_CurExpired_MTB_CNY=b.wMacau_MTBPoint_CNY,

	   t.wPhilip_CurExpired_HKD = b.wPhilip_NormalPoint_HKD,
	   t.wPhilip_CurExpired_CNY = b.wPhilip_NormalPoint_CNY,
	   t.wPhilip_CurExpired_PHP = b.wPhilip_NormalPoint_PHP,
	   t.wPhilip_CurExpired_TWD = b.wPhilip_NormalPoint_TWD,
	   t.wPhilip_CurTeleExpired_HKD = b.wPhilip_TelePoint_HKD,
	   t.wPhilip_CurTeleExpired_CNY = b.wPhilip_TelePoint_CNY,
	   t.wPhilip_CurTeleExpired_PHP = b.wPhilip_TelePoint_PHP,
	   t.wPhilip_CurTeleExpired_TWD = b.wPhilip_TelePoint_TWD,	   	   
	   t.wPhilip_CurExpired_MTB_HKD = b.wPhilip_MTBPoint_HKD,
	   t.wPhilip_CurExpired_MTB_CNY = b.wPhilip_MTBPoint_CNY,
	   t.wPhilip_CurExpired_MTB_PHP = b.wPhilip_MTBPoint_PHP,
	   t.wPhilip_CurExpired_MTB_TWD = b.wPhilip_MTBPoint_TWD,

	   t.wAust_CurExpired_CNY = b.wAust_Point_CNY,
	   t.wAust_CurExpired_HKD = b.wAust_Point_HKD,
	   t.wAust_CurExpired_AUD = b.wAust_Point_AUD,
	   t.wAust_CurExpired_MTB_CNY = b.wAust_MTBPoint_CNY,
	   t.wAust_CurExpired_MTB_HKD = b.wAust_MTBPoint_HKD,
	   t.wAust_CurExpired_MTB_AUD = b.wAust_MTBPoint_AUD,
													   
	   t.wKorea_CurExpired_KRW = b.wKorea_Point_KRW,
	   t.wKorea_CurExpired_CNY = b.wKorea_Point_CNY,	  	   
	   t.wKorea_CurExpired_MTB_KRW = b.wKorea_MTBPoint_KRW,
	   t.wKorea_CurExpired_MTB_CNY = b.wKorea_MTBPoint_CNY,

													   
	   t.wViet_CurExpired_HKD = b.wViet_Point_HKD,
	   t.wViet_CurExpired_CNY = b.wViet_Point_CNY,
	   t.wViet_CurExpired_MTB_HKD = b.wViet_MTBPoint_HKD,
	   t.wViet_CurExpired_MTB_CNY = b.wViet_MTBPoint_CNY,			   
	   t.wViet_CurExpired_MTB_USD = b.wViet_MTBPoint_USD,

	   t.wCamb_CurExpired_USD = b.wCamb_Point_USD, --OP#16443
	   t.wCamb_CurExpired_HKD = b.wCamb_Point_HKD,
	   t.wCamb_CurExpired_CNY = b.wCamb_Point_CNY,		   
	   t.wCamb_CurExpired_MTB_USD = b.wCamb_MTBPoint_USD, --OP#16443
	   t.wCamb_CurExpired_MTB_HKD = b.wCamb_MTBPoint_HKD,
	   t.wCamb_CurExpired_MTB_CNY = b.wCamb_MTBPoint_CNY
    FROM #sTranList t
    INNER JOIN #sBFTranLst b ON b.wAgentCodeIn = t.wAgentCodeIn;


    -- Point to Cash
    WITH cteAllSettleTran AS (
	  SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth, wStatus  FROM dbo.eSettleTran AS est WITH (NOLOCK)
	  UNION ALL
	  SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth, wStatus  FROM arch.vwSettleTran AS vst WITH (NOLOCK) WHERE @sUseArchSettleTran = 'Y'
    ),
	cteAllSettleTranDtlSum AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wPoint, wGuid, wSettleTranNo, wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurrCode, wPoint, wGuid, wSettleTranNo, wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	)
    INSERT INTO #sPointToCash (   wAgentCodeIn,
						    wMacau_PointToCash_HKD,
						    wMacau_PointToCash_CNY,
						    wPhilip_PointToCash_HKD,
						    wPhilip_PointToCash_CNY,
						    wPhilip_PointToCash_PHP,
							wPhilip_PointToCash_TWD,
							wAust_PointToCash_CNY,--OP#16443
							wAust_PointToCash_HKD,
							wAust_PointToCash_AUD,--OP#16443
							wKorea_PointToCash_KRW,
							wKorea_PointToCash_CNY,
						    wViet_PointToCash_HKD,
						    wViet_PointToCash_CNY,
							wCamb_PointToCash_HKD,
							wCamb_PointToCash_CNY,
							wCamb_PointToCash_USD --OP#16443
						)
    SELECT
	   estds.wAgentCodeIn,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('mac01') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1  AS wMacau_PointToCash_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('mac01') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1  AS wMacau_PointToCash_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('philip01','philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1  AS wPhilip_PointToCash_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('philip01','philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1  AS wPhilip_PointToCash_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('philip01','philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1  AS wPhilip_PointToCash_PHP,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('philip01','philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1  AS wPhilip_PointToCash_TWD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('aust01') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1  AS wAust_PointToCash_CNY, --OP#16443
	   SUM((CASE WHEN esttr.wLocationGrp IN ('aust01') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1  AS wAust_PointToCash_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('aust01') AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1  AS wAust_PointToCash_AUD, --OP#16443
	   SUM((CASE WHEN esttr.wLocationGrp IN ('kor01') AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1  AS wKorea_PointToCash_KRW,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('kor01') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1  AS wKorea_PointToCash_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('viet01') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1  AS wViet_PointToCash_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('viet01') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1  AS wViet_PointToCash_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('camb01') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1  AS wCamb_PointToCash_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('camb01') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1  AS wCamb_PointToCash_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('camb01') AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1  AS wCamb_PointToCash_USD --OP#16443
    FROM cteAllSettleTran esttr
    INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK) ON esttr.wGuid = estds.wGuid AND estds.wAgentCodeIn = esttr.wAgentCodeIn AND estds.wSettleTranNo = esttr.wSettleTranNo
    WHERE esttr.wYearMth = @pYearMth AND (esttr.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '') AND /*estds.wProcessType = 'DrinkToCash' AND*/ estds.wTranType = 'H_DrinkToCash'
	    AND esttr.wStatus <> 'X'
    GROUP BY estds.wAgentCodeIn;

    --折現積分 --------------------------------------------------------	
    UPDATE t
    SET
	   t.wMacau_PointToCash_HKD = p.wMacau_PointToCash_HKD,
	   t.wMacau_PointToCash_CNY = p.wMacau_PointToCash_CNY,
       t.wPhilip_PointToCash_HKD = p.wPhilip_PointToCash_HKD,
	   t.wPhilip_PointToCash_CNY = p.wPhilip_PointToCash_CNY,
	   t.wPhilip_PointToCash_PHP = p.wPhilip_PointToCash_PHP,
	   t.wPhilip_PointToCash_TWD = p.wPhilip_PointToCash_TWD,
	   t.wAust_PointToCash_CNY = p.wAust_PointToCash_CNY,--OP#16443
	   t.wAust_PointToCash_HKD = p.wAust_PointToCash_HKD,
	   t.wAust_PointToCash_AUD = p.wAust_PointToCash_AUD, --OP#16443
	   t.wKorea_PointToCash_KRW = p.wKorea_PointToCash_KRW,
	   t.wKorea_PointToCash_CNY = p.wKorea_PointToCash_CNY,
	   t.wViet_PointToCash_HKD = p.wViet_PointToCash_HKD,
	   t.wViet_PointToCash_CNY = p.wViet_PointToCash_CNY,
	   t.wCamb_PointToCash_HKD = p.wCamb_PointToCash_HKD, 
	   t.wCamb_PointToCash_CNY = p.wCamb_PointToCash_CNY, 
	   t.wCamb_PointToCash_USD = p.wCamb_PointToCash_USD --OP#16443
    FROM #sTranList t
    INNER JOIN #sPointToCash p ON p.wAgentCodeIn = t.wAgentCodeIn;

    --殺分--------------------------------------------------------
    WITH cteAllSettleTran AS (
	  SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
	  UNION ALL
	  SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK) WHERE @sUseArchSettleTran = 'Y'
    ),
	cteAllSettleTranDtlSum AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wProcessType, wGuid, wPoint, wSettleTranNo, wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurrCode, wProcessType, wGuid, wPoint, wSettleTranNo, wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	)
    INSERT INTO #sPointExpired (	wAgentCodeIn,		 
							wMacau_MthIntExpired_HKD,
							wMacau_MthIntExpired_CNY,
							
							wMacau_MTBExpired_HKD,
							wMacau_MTBExpired_CNY,

							wPhilip_TeleExpired_HKD,
							wPhilip_TeleExpired_CNY,
							wPhilip_TeleExpired_PHP,--OP#16443
							wPhilip_TeleExpired_TWD,--OP#16443		 							
							wPhilip_MTBExpired_HKD,
							wPhilip_MTBExpired_CNY,
							wPhilip_MTBExpired_PHP,
							wPhilip_MTBExpired_TWD,

							wAust_Expired_CNY,
							wAust_Expired_HKD,
							wAust_Expired_AUD,
							wAust_MTBExpired_CNY,
							wAust_MTBExpired_HKD,
							wAust_MTBExpired_AUD,	 

							wKorea_Expired_KRW,
						    wKorea_Expired_CNY,
							wKorea_MTBExpired_KRW,
						    wKorea_MTBExpired_CNY,
							
						    wViet_Expired_HKD,
						    wViet_Expired_CNY,
						    wViet_MTBExpired_HKD,			   
						    wViet_MTBExpired_CNY,
						    wViet_MTBExpired_USD,
							
						    wCamb_Expired_HKD,
						    wCamb_Expired_CNY,
						    wCamb_Expired_USD,
						    wCamb_MTBExpired_HKD,
						    wCamb_MTBExpired_CNY,
						    wCamb_MTBExpired_USD
						 )
    SELECT
	   estds.wAgentCodeIn,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('mac01') AND estds.wCurrCode = 'HKD' AND estds.wProcessType = 'MTHINT_POINT' THEN estds.wPoint ELSE 0 END)) * -1  AS wMacau_MthIntExpired_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('mac01') AND estds.wCurrCode = 'CNY' AND estds.wProcessType = 'MTHINT_POINT' THEN estds.wPoint ELSE 0 END)) * -1  AS wMacau_MthIntExpired_CNY,   
	   SUM((CASE WHEN esttr.wLocationGrp IN ('mac01') AND estds.wCurrCode = 'HKD' AND estds.wProcessType = 'MTB_POINT' THEN estds.wPoint ELSE 0 END)) * -1  AS wMacau_MTBExpired_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('mac01') AND estds.wCurrCode = 'CNY' AND estds.wProcessType = 'MTB_POINT' THEN estds.wPoint ELSE 0 END)) * -1  AS wMacau_MTBExpired_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('philip01','philip02') AND estds.wCurrCode = 'HKD' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wPhilip_TeleExpired_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('philip01','philip02') AND estds.wCurrCode = 'CNY' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wPhilip_TeleExpired_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('philip01','philip02') AND estds.wCurrCode = 'PHP' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wPhilip_TeleExpired_PHP,--OP#16443
	   SUM((CASE WHEN esttr.wLocationGrp IN ('philip01','philip02') AND estds.wCurrCode = 'TWD' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wPhilip_TeleExpired_TWD, --OP#16443	  
	   SUM((CASE WHEN esttr.wLocationGrp IN ('philip01','philip02') AND estds.wCurrCode = 'HKD' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wPhilip_MTBExpired_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('philip01','philip02') AND estds.wCurrCode = 'CNY' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wPhilip_MTBExpired_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('philip01','philip02') AND estds.wCurrCode = 'PHP' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wPhilip_MTBExpired_PHP,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('philip01','philip02') AND estds.wCurrCode = 'TWD' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wPhilip_MTBExpired_TWD,

	   SUM((CASE WHEN esttr.wLocationGrp IN ('aust01') AND estds.wCurrCode = 'CNY' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wAust_Expired_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('aust01') AND estds.wCurrCode = 'HKD' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wAust_Expired_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('aust01') AND estds.wCurrCode = 'AUD' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wAust_Expired_AUD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('aust01') AND estds.wCurrCode = 'CNY' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wAust_MTBExpired_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('aust01') AND estds.wCurrCode = 'HKD' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wAust_MTBExpired_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('aust01') AND estds.wCurrCode = 'AUD' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wAust_MTBExpired_AUD,
	   

	   SUM((CASE WHEN esttr.wLocationGrp IN ('kor01') AND estds.wCurrCode = 'KRW' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wKorea_Expired_KRW,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('kor01') AND estds.wCurrCode = 'CNY' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wKorea_Expired_CNY,  	   
	   SUM((CASE WHEN esttr.wLocationGrp IN ('kor01') AND estds.wCurrCode = 'KRW' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wKorea_Expired_KRW,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('kor01') AND estds.wCurrCode = 'CNY' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wKorea_Expired_CNY,
																																																								   
	   SUM((CASE WHEN esttr.wLocationGrp IN ('viet01') AND estds.wCurrCode = 'HKD' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wViet_Expired_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('viet01') AND estds.wCurrCode = 'CNY' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wViet_Expired_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('viet01') AND estds.wCurrCode = 'HKD' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wViet_Expired_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('viet01') AND estds.wCurrCode = 'CNY' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wViet_Expired_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('viet01') AND estds.wCurrCode = 'USD' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wViet_Expired_USD,
																																																								  
	   SUM((CASE WHEN esttr.wLocationGrp IN ('camb01') AND estds.wCurrCode = 'HKD' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wCamb_Expired_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('camb01') AND estds.wCurrCode = 'CNY' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wCamb_Expired_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('camb01') AND estds.wCurrCode = 'USD' AND (estds.wProcessType = 'BF_TELB_POINT' OR estds.wProcessType = 'CUR_TELB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wCamb_Expired_USD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('camb01') AND estds.wCurrCode = 'HKD' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wCamb_MTBExpired_HKD,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('camb01') AND estds.wCurrCode = 'CNY' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wCamb_MTBExpired_CNY,
	   SUM((CASE WHEN esttr.wLocationGrp IN ('camb01') AND estds.wCurrCode = 'USD' AND (estds.wProcessType = 'BF_MTB_POINT' OR estds.wProcessType = 'CUR_MTB_POINT') THEN estds.wPoint ELSE 0 END)) * -1  AS wCamb_MTBExpired_USD
	   
    FROM cteAllSettleTran esttr
    INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK) ON esttr.wGuid = estds.wGuid AND estds.wAgentCodeIn = esttr.wAgentCodeIn AND estds.wSettleTranNo = esttr.wSettleTranNo
    WHERE esttr.wYearMth = @pYearMth AND (esttr.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '') AND /*estds.wProcessType = 'DrinkToCash' AND*/ estds.wTranType = 'H_PointExpire'
	      AND esttr.wStatus <> 'X'
    GROUP BY estds.wAgentCodeIn;

    --殺分--------------------------------------------------------
    UPDATE t
    SET															  
	   t.wMacau_MthIntExpired_HKD = e.wMacau_MthIntExpired_HKD,
	   t.wMacau_MthIntExpired_CNY = e.wMacau_MthIntExpired_CNY,
	   t.wMacau_MTBExpired_HKD = e.wMacau_MTBExpired_HKD,
	   t.wMacau_MTBExpired_CNY = e.wMacau_MTBExpired_CNY,			 
	   t.wPhilip_TeleExpired_HKD = e.wPhilip_TeleExpired_HKD,
	   t.wPhilip_TeleExpired_CNY = e.wPhilip_TeleExpired_CNY,
	   t.wPhilip_TeleExpired_PHP = e.wPhilip_TeleExpired_PHP,--OP#16443
	   t.wPhilip_TeleExpired_TWD = e.wPhilip_TeleExpired_TWD,--OP#16443
	   t.wPhilip_MTBExpired_HKD = e.wPhilip_MTBExpired_HKD,
	   t.wPhilip_MTBExpired_CNY = e.wPhilip_MTBExpired_CNY,
	   t.wPhilip_MTBExpired_PHP = e.wPhilip_MTBExpired_PHP,
	   t.wPhilip_MTBExpired_TWD = e.wPhilip_MTBExpired_TWD,
	   
	   t.wAust_Expired_CNY = e.wAust_Expired_CNY,
	   t.wAust_Expired_HKD = e.wAust_Expired_HKD,
	   t.wAust_Expired_AUD = e.wAust_Expired_AUD,
	   t.wAust_MTBExpired_CNY = e.wAust_MTBExpired_CNY,
	   t.wAust_MTBExpired_HKD = e.wAust_MTBExpired_HKD,
	   t.wAust_MTBExpired_AUD = e.wAust_MTBExpired_AUD,
													   
	   t.wKorea_Expired_KRW = e.wKorea_Expired_KRW,
	   t.wKorea_Expired_CNY = e.wKorea_Expired_CNY,
	   t.wKorea_MTBExpired_KRW = e.wKorea_MTBExpired_KRW,
	   t.wKorea_MTBExpired_CNY = e.wKorea_MTBExpired_CNY,
	   t.wViet_Expired_HKD = e.wViet_Expired_HKD,
	   t.wViet_Expired_CNY = e.wViet_Expired_CNY,
	   t.wViet_MTBExpired_HKD = e.wViet_MTBExpired_HKD,
	   t.wViet_MTBExpired_CNY = e.wViet_MTBExpired_CNY,
	   t.wViet_MTBExpired_USD = e.wViet_MTBExpired_USD,

	   t.wCamb_Expired_HKD = e.wCamb_Expired_HKD,
	   t.wCamb_Expired_CNY = e.wCamb_Expired_CNY,
	   t.wCamb_Expired_USD = e.wCamb_Expired_USD,
	   t.wCamb_MTBExpired_HKD = e.wCamb_MTBExpired_HKD,
	   t.wCamb_MTBExpired_CNY = e.wCamb_MTBExpired_CNY,
	   t.wCamb_MTBExpired_USD = e.wCamb_MTBExpired_USD
    FROM #sTranList t
    INNER JOIN #sPointExpired e ON e.wAgentCodeIn = t.wAgentCodeIn


    -- Return
    ;
    WITH cteSubCard AS
    (
	   SELECT
		  c.wAgentCodeIn,
		  MAX(CASE WHEN ISNULL(c.wMainCardCodeIn, '') = '' THEN c.wCardNo ELSE '' END) AS wMainCardNo
	   FROM dbo.mAgentCard c WITH (NOLOCK)
	   WHERE c.wStatus = 'A'
	   GROUP BY c.wAgentCodeIn
    ),
	    cteAgentBal AS
    (
	   SELECT
		  ab.wAgentCodeIn,
		  wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * ISNULL(cp.wFxRate, 1))
	   FROM dbo.mAgentBal ab WITH (NOLOCK)
	   LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
	   INNER JOIN dbo.mCompany mc WITH (NOLOCK) ON ab.wCompNo = mc.wCompNo
	   INNER JOIN dbo.mCage cg WITH (NOLOCK) ON ab.wCageCodeIn = cg.wCageCodeIn
	   INNER JOIN
		   (	  SELECT
				 wAgentCodeIn,
				 wUpLvlAgentCodeIn
			  FROM dbo.mAgent
			  WHERE (wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		   ) AS aFil ON ab.wAgentCodeIn = aFil.wAgentCodeIn OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
	   GROUP BY ab.wAgentCodeIn
    )
    SELECT
	   m.wAgentCodeIn,
	   m.wAgentCode,
	   m.wAgentCode_Old,
	   m.wAgentCode_Display,																		  --戶口
	   m.wCName,																				  --姓名
	   m.wEName,
	   m.wCreateDate,
	   CAST((CASE WHEN ISNULL(bal.wCapitalAmt, 0) > 0 THEN N'是' ELSE N'否' END) AS NVARCHAR(10)) AS wIsShareGrpDesc, --股東 是/否
	   m.wAccountType,
	   CAST(l.wTitle AS NVARCHAR(100)) AS wAccountTypeDesc,											  --身份
	   agType.wAgentType,
	   CAST(l2.wTitle AS NVARCHAR(100)) AS wAgentTypeDesc,
	   ISNULL(c.wMainCardNo, '') AS wMainCardNo,
																							  --Info
	   t.wMacau_BFWynnNonShare_HKD,
	   t.wMacau_BFWynnNonShare_CNY,
	   t.wMacau_BFShare_HKD,
	   t.wMacau_BFShare_CNY,
	   t.wMacau_BFWynnShare_HKD,
	   t.wMacau_BFWynnShare_CNY,
	   t.wMacau_BF_MTB_HKD,
	   t.wMacau_BF_MTB_CNY,

	   t.wPhilip_BFShare_HKD,
	   t.wPhilip_BFShare_CNY,
	   t.wPhilip_BFShare_PHP,
	   t.wPhilip_BFShare_TWD,--OP#16443 		 
	   t.wPhilip_BFShare_TELEB_HKD,
	   t.wPhilip_BFShare_TELEB_CNY,
	   t.wPhilip_BFShare_TELEB_PHP,
	   t.wPhilip_BFShare_TELEB_TWD,--OP#16443 

	   t.wPhilip_BFShare_MTB_HKD,
	   t.wPhilip_BFShare_MTB_CNY,
	   t.wPhilip_BFShare_MTB_PHP,
	   t.wPhilip_BFShare_MTB_TWD,--OP#16443 

	   t.wAust_BFShare_CNY,
	   t.wAust_BFShare_HKD,
	   t.wAust_BFShare_AUD,	
	   t.wAust_BFShare_MTB_CNY,
	   t.wAust_BFShare_MTB_HKD,
	   t.wAust_BFShare_MTB_AUD,	
	   
	   t.wKorea_BFShare_KRW,
	   t.wKorea_BFShare_CNY,	
	   t.wKorea_BFShare_MTB_KRW,
	   t.wKorea_BFShare_MTB_CNY,	
	   
	   t.wViet_BFShare_HKD,
	   t.wViet_BFShare_CNY,		
	   t.wViet_BFShare_MTB_HKD,
	   t.wViet_BFShare_MTB_CNY,		
	   t.wViet_BFShare_MTB_USD,
	   
	   t.wCamb_BFShare_USD,--OP#16443 
	   t.wCamb_BFShare_HKD,
	   t.wCamb_BFShare_CNY,
	   t.wCamb_BFShare_MTB_USD,
	   t.wCamb_BFShare_MTB_HKD,
	   t.wCamb_BFShare_MTB_CNY,
							  
	   t.wMacau_CurExpired_HKD,
	   t.wMacau_CurExpired_CNY,
	   t.wMacau_CurExpired_MthInt_HKD,
	   t.wMacau_CurExpired_MthInt_CNY,	 	   
	   t.wMacau_CurExpired_MTB_HKD,
	   t.wMacau_CurExpired_MTB_CNY,

	   t.wPhilip_CurExpired_HKD,
	   t.wPhilip_CurExpired_CNY,
	   t.wPhilip_CurExpired_PHP,
	   t.wPhilip_CurExpired_TWD,	   
	   t.wPhilip_CurTeleExpired_HKD,
	   t.wPhilip_CurTeleExpired_CNY,
	   t.wPhilip_CurTeleExpired_PHP,
	   t.wPhilip_CurTeleExpired_TWD,	
	   t.wPhilip_CurExpired_MTB_HKD,
	   t.wPhilip_CurExpired_MTB_CNY,
	   t.wPhilip_CurExpired_MTB_PHP,
	   t.wPhilip_CurExpired_MTB_TWD,	
	   
	   t.wAust_CurExpired_CNY,
	   t.wAust_CurExpired_HKD,
	   t.wAust_CurExpired_AUD,	
	   t.wAust_CurExpired_MTB_CNY,
	   t.wAust_CurExpired_MTB_HKD,
	   t.wAust_CurExpired_MTB_AUD,	
	   
	   t.wKorea_CurExpired_KRW,
	   t.wKorea_CurExpired_CNY,
	   t.wKorea_CurExpired_MTB_KRW,
	   t.wKorea_CurExpired_MTB_CNY,

	   t.wViet_CurExpired_HKD,
	   t.wViet_CurExpired_CNY, 	  
	   t.wViet_CurExpired_MTB_HKD,
	   t.wViet_CurExpired_MTB_CNY, 
	   t.wViet_CurExpired_MTB_USD,

	   t.wCamb_CurExpired_USD, --OP#16443 
	   t.wCamb_CurExpired_HKD,
	   t.wCamb_CurExpired_CNY,

	   t.wCamb_CurExpired_MTB_USD,
	   t.wCamb_CurExpired_MTB_HKD,
	   t.wCamb_CurExpired_MTB_CNY,

	   t.wMacau_PointToCash_HKD,
	   t.wMacau_PointToCash_CNY,
	   t.wPhilip_PointToCash_HKD,
	   t.wPhilip_PointToCash_CNY,
	   t.wPhilip_PointToCash_PHP,
	   t.wPhilip_PointToCash_TWD,
	   t.wAust_PointToCash_CNY,--OP#16443 
	   t.wAust_PointToCash_HKD,
	   t.wAust_PointToCash_AUD,--OP#16443 
	   t.wKorea_PointToCash_KRW,
	   t.wKorea_PointToCash_CNY,
	   t.wViet_PointToCash_HKD,
	   t.wViet_PointToCash_CNY,
	   t.wCamb_PointToCash_HKD,
	   t.wCamb_PointToCash_CNY,
	   t.wCamb_PointToCash_USD,--OP#16443 

	   t.wMacau_MthIntExpired_HKD,
	   t.wMacau_MthIntExpired_CNY,	
	   t.wMacau_MTBExpired_HKD,
	   t.wMacau_MTBExpired_CNY,		
	   
	   t.wPhilip_TeleExpired_HKD,
	   t.wPhilip_TeleExpired_CNY,
	   t.wPhilip_TeleExpired_PHP,--OP#16443 
	   t.wPhilip_TeleExpired_TWD,--OP#16443 	
	   t.wPhilip_MTBExpired_HKD,
	   t.wPhilip_MTBExpired_CNY,
	   t.wPhilip_MTBExpired_PHP,--OP#16443 
	   t.wPhilip_MTBExpired_TWD,--OP#16443 		
	   
	   t.wAust_Expired_CNY,--OP#16443 刪除 wAust_Expired_CNY,暫時保留SP
	   t.wAust_Expired_HKD,
	   t.wAust_Expired_AUD, --OP#16443 刪除 wAust_Expired_CNY 暫時保留SP
	   t.wAust_MTBExpired_CNY,--OP#16443 刪除 wAust_Expired_CNY,暫時保留SP
	   t.wAust_MTBExpired_HKD,
	   t.wAust_MTBExpired_AUD, --OP#16443 刪除 wAust_Expired_CNY 暫時保留SP

	   t.wKorea_Expired_KRW,
	   t.wKorea_Expired_CNY, 
	   t.wKorea_MTBExpired_KRW,
	   t.wKorea_MTBExpired_CNY, 

	   t.wViet_Expired_HKD,
	   t.wViet_Expired_CNY,
	   t.wViet_MTBExpired_HKD,
	   t.wViet_MTBExpired_CNY,
	   t.wViet_MTBExpired_USD,
	   t.wCamb_Expired_HKD,
	   t.wCamb_Expired_CNY,
	   t.wCamb_Expired_USD,
	   t.wCamb_MTBExpired_HKD,
	   t.wCamb_MTBExpired_CNY,
	   t.wCamb_MTBExpired_USD
    FROM #sTranList t
    INNER JOIN dbo.mAgent m WITH (NOLOCK) ON m.wAgentCodeIn = t.wAgentCodeIn
    LEFT JOIN dbo.mLookUp l WITH (NOLOCK) ON l.wCode = m.wAccountType AND l.wType = 'AGENT_ACCT_TYPE'
    LEFT JOIN cteSubCard c ON c.wAgentCodeIn = t.wAgentCodeIn
    LEFT JOIN #sAgentTypeLst agType ON agType.wAgentCodeIn = t.wAgentCodeIn
    LEFT JOIN dbo.mLookUp l2 WITH (NOLOCK) ON l2.wCode = agType.wAgentType AND l2.wType = 'AGENTTYPE'
    LEFT JOIN cteAgentBal bal ON bal.wAgentCodeIn = t.wAgentCodeIn
    WHERE (@pLineGrp = '' OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp) --20170515 R#30577 加上wLineGrp處理
	AND (m.wStatus='A' OR @pIncludeInactiveAccount='Y')

    ORDER BY m.wSort1;

    IF OBJECT_ID('tempdb..#sTranList') IS NOT NULL
	   DROP TABLE #sTranList;
    IF OBJECT_ID('tempdb..#sBFTranLst') IS NOT NULL
	   DROP TABLE #sBFTranLst;
    IF OBJECT_ID('tempdb..#sPointToCash') IS NOT NULL
	   DROP TABLE #sPointToCash;
    IF OBJECT_ID('tempdb..#sPointExpired') IS NOT NULL
	   DROP TABLE #sPointExpired;
    IF OBJECT_ID('tempdb..#sAgentTypeLst') IS NOT NULL
	   DROP TABLE #sAgentTypeLst;
    IF OBJECT_ID('tempdb..#sBFPointSettle') IS NOT NULL
	   DROP TABLE #sBFPointSettle;

END;

GO
