-- 所有預訂的溫馨提示刪除戶口
USE RollsMary
GO

-- 船票
UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[船票]\r\n<w2HeaderType>\r\n使用日期：<wDepartDtStr>\r\n行程：<wRoute>\r\n艙等：<wClass>\r\n如需查詢，請致電<w2ServiceCounterTel>，謝謝！' WHERE wTemplateType = 'SMS_CRM_FERRYBOOKING_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_FERRYBOOKING_REMINDER' AND wTemplateName IN ('wApprovalAgentCode_Display', 'wApprovalName');

-- 直升機
UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[直升機]\r\n<w2HeaderType>\r\n使用日期：<wDepartDt>\r\n行程：<wRoute>\r\n乘客姓名：<wPassengerName>\r\n如需查詢，請致電<w2ServiceCounterTel>，謝謝！' WHERE wTemplateType = 'SMS_CRM_HELIBOOKING_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_HELIBOOKING_REMINDER' AND wTemplateName IN ('wApprovalAgentCode_Display', 'wApprovalName');

-- 警察開路
UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[警察開路]\r\n<w2HeaderType>\r\n類型：警察開路\r\n使用日期：<wStartDt>\r\n地區：<wRegionName>\r\n如需查詢，請致電<w2ServiceCounterTel>，謝謝！' WHERE wTemplateType = 'SMS_CRM_LEADINGBOOKING_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_LEADINGBOOKING_REMINDER' AND wTemplateName IN ('wApprovalAgentCode_Display', 'wApprovalName');

-- 機場服務
UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[機場<w2ServiceName>服務]\r\n<w2HeaderType>\r\n服務時間：<wApplyDt>\r\n行程：<wTripInfo><w2FlightNo>\r\n如需查詢，請致電<w2ServiceCounterTel>，謝謝！' WHERE wTemplateType = 'SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER' AND wTemplateName IN ('wApprovalAgentCode_Display', 'wApprovalName');

-- 導遊
UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[導遊服務]\r\n<w2HeaderType>\r\n使用時間：<wStartDt>\r\n地區：<wRegionName>\r\n如需查詢，請致電<w2ServiceCounterTel>，謝謝！' WHERE wTemplateType = 'SMS_CRM_TOURGUIDEBOOKING_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_TOURGUIDEBOOKING_REMINDER' AND wTemplateName IN ('wReqAgentCode_Display', 'wReqAgentName');

-- 流動登機
UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[流動登機]\r\n太陽旅遊溫馨提示：\r\n使用日期：<wArrivalTimeToG15nG16><w2CheckInServiceCounterName><w2PassengerName>\r\n如需查詢，請致電+853 88911988，謝謝！' WHERE wTemplateType = 'SMS_CRM_CHECKINBOOKING_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_CHECKINBOOKING_REMINDER' AND wTemplateName IN ('wApprovalAgentCode_Display', 'wApprovalName');

-- 簽證（冇）

-- 旅遊套票
UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[旅遊套票]\r\n<w2HeaderType>\r\n使用日期：<wStartDt>\r\n套票名稱：<wTravelPackageName>\r\n如需查詢，請致電<w2ServiceCounterTel>，謝謝！' WHERE wTemplateType = 'SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER' AND wTemplateName IN ('wReqAgentCode_Display', 'wReqAgentName');

-- 其它消費（冇）

-- * 私人飛機
UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[私人飛機]\r\n<w2HeaderType>\r\n<wTripInfoDtl>\r\n如需查詢，請致電<w2ServiceCounterTel>，謝謝！' WHERE wTemplateType = 'SMS_CRM_PRIVATEPLANEBOOKING_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_PRIVATEPLANEBOOKING_REMINDER' AND wTemplateName IN ('wApprovalAgentCode_Display', 'wApprovalName');

-- 餐廳（冇）

-- 機票
UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[機票]\r\n<w2HeaderType><wTripInfoDtl>乘客姓名：<wPassengerName>\r\n如需查詢，請致電<w2ServiceCounterTel>，謝謝！' WHERE wTemplateType = 'SMS_CRM_AIRTICKETBOOKING_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_AIRTICKETBOOKING_REMINDER' AND wTemplateName IN ('wApprovalAgentCode_Display', 'wApprovalName');

UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[機票]\r\n<w2HeaderType><wTripInfoDtl>機票狀態：未有確定使用日期\r\n<w2ExpiryDate>乘客姓名：<wPassengerName>\r\n如需查詢，請致電<w2ServiceCounterTel>，謝謝！' WHERE wTemplateType = 'SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER' AND wTemplateName IN ('wApprovalAgentCode_Display', 'wApprovalName');

-- 酒店房間
UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[酒店]\r\n太陽旅遊溫馨提示：\r\n將於<wCheckInDateStr>\r\n新入住之酒店<wBookingInfo>\r\n如需查詢，請致電+853 88911988，謝謝！<w2SmsRemark>' WHERE wTemplateType = 'SMS_CRM_ROOMBOOKINGAGENCY_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_ROOMBOOKINGAGENCY_REMINDER' AND wTemplateName IN ('wApprovalAgentCode_Display', 'wApprovalName');

UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[酒店]\r\n太陽城集團溫馨提示：\r\n將於<wCheckInDateStr>\r\n新入住之酒店<wBookingInfo>\r\n如需查詢，請致電+853-88911000，謝謝！<w2SmsRemark>' WHERE wTemplateType = 'SMS_CRM_ROOMBOOKING_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_ROOMBOOKING_REMINDER' AND wTemplateName IN ('wApprovalAgentCode_Display', 'wApprovalName');

-- 門票
UPDATE dbo.mSMSLexL1 SET wTemplateValue = N'[門票]\r\n<w2HeaderType>\r\n使用日期：<wShowDt>\r\n類型：<wShowName><wShowTicketQuantity>張\r\n如需查詢，請致電<w2ServiceCounterTel>，謝謝！' WHERE wTemplateType = 'SMS_CRM_SHOWBOOKING_REMINDER';
DELETE FROM dbo.mSMSLexL2 WHERE wTemplateType = 'SMS_CRM_SHOWBOOKING_REMINDER' AND wTemplateName IN ('wApprovalAgentCode_Display', 'wApprovalName');