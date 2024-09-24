namespace RollsMary.Share.Global.Constants {

    public static partial class SMSTemplateType {
        public const string SMS_IOU = "SMS_IOU";
        public const string SMS_IOURTN = "SMS_IOURTN";
        public const string SMS_IOU_OPERATE = "SMS_IOU_OPERATE";
        public const string SMS_IOURTN_OPERATE = "SMS_IOURTN_OPERATE";
        public const string SMS_IOU_FOREIGN = "SMS_IOU_FOREIGN";
        public const string SMS_IOURTN_FOREIGN = "SMS_IOURTN_FOREIGN";
        public const string SMS_TABLEROLL = "SMS_TABLEROLL";
        public const string SMS_STORE = "SMS_STORE";
        public const string SMS_CHIPI = "SMS_CHIPI";
        public const string SMS_MANUAL = "SMS_MANUAL";
        public const string SMS_MANUAL_OPERATE = "SMS_MANUAL_OPERATE";
        public const string SMS_RESEND_OPERATE = "SMS_RESEND_OPERATE";
        public const string SMS_ROLLDAILY = "SMS_ROLLDAILY";
        public const string SMS_ROLLDAILYSHARE = "SMS_ROLLDAILYSHARE";
        public const string SMS_WELCOME = "SMS_WELCOME";
        public const string SMS_WELCOMELVL3 = "SMS_WELCOMELVL3";
        public const string SMS_WELCOMEUNDER = "SMS_WELCOMEUNDER";
        public const string SMS_WELCOMEUNDERXZ = "SMS_WELCOMEUNDERXZ";
        public const string SMS_WELCOME_UPAGENT_NOTICE = "SMS_WELCOME_UPAGENT_NOTICE";
        public const string SMS_WELCOME_V2 = "SMS_WELCOME_V2";
        public const string SMS_WELCOME_LVL4TO9 = "SMS_WELCOME_LVL4TO9";
        public const string SMS_EXP = "SMS_EXP";
        public const string SMS_MONTHLYINT = "SMS_MONTHLYINT";
        public const string SMS_IOUWARN = "SMS_IOUWARN";
        public const string SMS_CAPITAL = "SMS_CAPITAL";
        public const string SMS_CAPITAL_M = "SMS_CAPITAL_M";
        public const string SMS_CAPITAL_H = "SMS_CAPITAL_H";
        public const string SMS_CAPITAL_F = "SMS_CAPITAL_F";
        public const string SMS_CAPITAL_O = "SMS_CAPITAL_O";
        public const string SMS_CAPITAL_S = "SMS_CAPITAL_S";
        public const string SMS_CAPITAL_C = "SMS_CAPITAL_C";
        public const string SMS_CAPITAL_Y = "SMS_CAPITAL_Y";
        public const string SMS_AGENTUPD = "SMS_AGENTUPD";
        public const string SMS_AGENTUPD_MANAGE = "SMS_AGENTUPD_MANAGE";
        public const string SMS_ELITE_CHECKIN = "SMS_ELITE_CHECKIN";
        public const string SMS_CREDIT = "SMS_CREDIT";
        public const string SMS_SUBAGENT_INFO = "SMS_SUBAGENT_INFO";
        public const string SMS_ROLLING_CASH = "SMS_ROLLING_CASH";
        public const string SMS_ROLLING_CASH_RTN = "SMS_ROLLING_CASH_RTN"; //現金退碼 100%
        public const string SMS_CUSTWINLOSS_OPEN = "SMS_CUSTWINLOSS_OPEN";
        public const string SMS_CUSTWINLOSS_EXIT = "SMS_CUSTWINLOSS_EXIT";
        public const string SMS_CUSTWINLOSS_GAMBLERS_TRIP = "SMS_CUSTWINLOSS_GAMBLERS_TRIP";//玩家行程訊息（OP#15883）
        public const string SMS_ACCOUNTTYPE = "SMS_ACCOUNTTYPE";
        public const string SMS_ACCOUNTTYPEUP_V2 = "SMS_ACCOUNTTYPEUP_V2";
        public const string SMS_ACCOUNTTYPENEARLYDOWN_V2 = "SMS_ACCOUNTTYPENEARLYDOWN_V2";
        public const string SMS_EXPDAILY = "SMS_EXPDAILY";
        public const string SMS_DAIROLLRPT = "SMS_DAIROLLRPT";
        public const string SMS_BECOMESHAREHOLDER = "SMS_BECOMESHAREHOLDER";
        public const string SMS_BECOMESHAREHOLDER_V2 = "SMS_BECOMESHAREHOLDER_V2";
        public const string SMS_MONTH_END_SETTLE = "SMS_MONTH_END_SETTLE"; //出糧管理 > 出佣SMS
        public const string SMS_MONTH_END_SETTLE_CANCEL = "SMS_MONTH_END_SETTLE_CANCEL"; //出糧管理 > 取消出佣SMS
        public const string SMS_BONUSPOINTS = "SMS_BONUSPOINTS"; //贈送積分批核後出SMS
        public const string SMS_BONUSGIFT = "SMS_BONUSGIFT"; //贈送禮物
        public const string SMS_BONUSPOINTS_EXPIRE = "SMS_BONUSPOINTS_EXPIRE"; //食津累數跟進 > 未能連絡後出SMS
        public const string SMS_BFEXPTRAN = "SMS_BFEXPTRAN"; // 欠前消費到期提示
        public const string SMS_SETTLE_TRAN_INSTANT = "SMS_SETTLE_TRAN_INSTANT"; //即出 > 出佣SMS
        public const string SMS_SETTLE_TRAN_INSTANT_CANCEL = "SMS_SETTLE_TRAN_INSTANT_CANCEL"; //即出 > 出佣SMS
        public const string SMS_TRANSFER_CENTRE = "SMS_TRANSFER_CENTRE";

        public const string SMS_OPERATE_OPEN = "SMS_OPERATE_OPEN";
        public const string SMS_OPERATE_OPENCONT = "SMS_OPERATE_OPENCONT";
        public const string SMS_OPERATE_CLOSE = "SMS_OPERATE_CLOSE";
        public const string SMS_OPERATE_CLOSECONT = "SMS_OPERATE_CLOSECONT";
        public const string SMS_OPERATE_ADDCAPITAL = "SMS_OPERATE_ADDCAPITAL";
        public const string SMS_OPERATE_SETTLE_CU = "SMS_OPERATE_SETTLE_CU";
        public const string SMS_OPERATE_SETTLEPROCESS = "SMS_OPERATE_SETTLEPROCESS";
        public const string SMS_OPERATE_DAILY = "SMS_OPERATE_DAILY";
        //RollsMary Operate
        /*因為SMS_OPERATE_xxx舊版有用到，為了舊版可以正常運行，所以RollsMary改為SMS_OPERATE_RM_xxxx
         舊版的SMS_OPERATE_xxx的Data要保留
         */
        public const string SMS_OPERATE_RM_OPEN = "SMS_OPERATE_RM_OPEN";
        public const string SMS_OPERATE_RM_OPENCONT = "SMS_OPERATE_RM_OPENCONT";
        public const string SMS_OPERATE_RM_CLOSE = "SMS_OPERATE_RM_CLOSE";
        public const string SMS_OPERATE_RM_CLOSECONT = "SMS_OPERATE_RM_CLOSECONT";
        public const string SMS_OPERATE_RM_ADDCAPITAL = "SMS_OPERATE_RM_ADDCAPITAL";
        public const string SMS_OPERATE_RM_SETTLE_CU = "SMS_OPERATE_RM_SETTLE_CU";
        public const string SMS_OPERATE_RM_SETTLEPROCESS = "SMS_OPERATE_RM_SETTLEPROCESS";
        public const string SMS_OPERATE_RM_DAILY = "SMS_OPERATE_RM_DAILY";
        //修改佔成時候發SMS
        public const string SMS_OPERATE_RM_UPRATIO = "SMS_OPERATE_RM_UPRATIO";

        //Foreign
        public const string SMS_FOREIGN_OPEN = "SMS_FOREIGN_OPEN";

        public const string SMS_FOREIGN_OPENCONT = "SMS_FOREIGN_OPENCONT";
        public const string SMS_FOREIGN_CLOSE = "SMS_FOREIGN_CLOSE";
        public const string SMS_FOREIGN_CLOSECONT = "SMS_FOREIGN_CLOSECONT";
        public const string SMS_FOREIGN_ADDCAPITAL = "SMS_FOREIGN_ADDCAPITAL";
        public const string SMS_FOREIGN_SETTLE_CU = "SMS_FOREIGN_SETTLE_CU";
        public const string SMS_FOREIGN_SETTLEPROCESS = "SMS_FOREIGN_SETTLEPROCESS";
        public const string SMS_FOREIGN_OPENCONTADDCAPITAL = "SMS_FOREIGN_OPENCONTADDCAPITAL";

        //BP Play
        public const string SMS_BPLAY_OPEN = "SMS_BPLAY_OPEN";

        public const string SMS_BPLAY_OPENCONT = "SMS_BPLAY_OPENCONT";
        public const string SMS_BPLAY_CLOSE = "SMS_BPLAY_CLOSE";
        public const string SMS_BPLAY_CLOSECONT = "SMS_BPLAY_CLOSECONT";
        public const string SMS_BPLAY_ADDCAPITAL = "SMS_BPLAY_ADDCAPITAL";
        public const string SMS_BPLAY_SETTLE_CU = "SMS_BPLAY_SETTLE_CU";
        public const string SMS_BPLAY_SETTLEPROCESS = "SMS_BPLAY_SETTLEPROCESS";

        public const string SMS_BPLAY_IOU = "SMS_BPLAY_IOU";
        public const string SMS_BPLAY_IOURTN = "SMS_BPLAY_IOURTN";
        public const string SMS_BPLAY_ROLLING_CASH = "SMS_BPLAY_ROLLING_CASH";
        public const string SMS_BPLAY_ROLLING_CASH_RTN = "SMS_BPLAY_ROLLING_CASH_RTN";
        //--FB Play--
        public const string SMS_FBPLAY_OPEN = "SMS_FBPLAY_OPEN";

        public const string SMS_FBPLAY_OPENCONT = "SMS_FBPLAY_OPENCONT";
        public const string SMS_FBPLAY_CLOSE = "SMS_FBPLAY_CLOSE";
        public const string SMS_FBPLAY_CLOSECONT = "SMS_FBPLAY_CLOSECONT";
        public const string SMS_FBPLAY_ADDCAPITAL = "SMS_FBPLAY_ADDCAPITAL";
        public const string SMS_FBPLAY_SETTLE_CU = "SMS_FBPLAY_SETTLE_CU";
        public const string SMS_FBPLAY_SETTLEPROCESS = "SMS_FBPLAY_SETTLEPROCESS";

        //Telb
        public const string SMS_TELB_NEWCUSTOMER = "SMS_TELB_NEWCUSTOMER";
        public const string SMS_TELB_RESETPW = "SMS_TELB_RESETPW";
        public const string SMS_TELB_RESENDPW = "SMS_TELB_RESENDPW";
        public const string SMS_TELB_OTBUYCHIP = "SMS_TELB_OTBUYCHIP";
        public const string SMS_TELB_BUYCHIP = "SMS_TELB_BUYCHIP";
        public const string SMS_TELB_EXIT = "SMS_TELB_EXIT";
        public const string SMS_TELB_AGENT_WEBPW = "SMS_TELB_AGENT_WEBPW";
        public const string SMS_TELB_STARTBET = "SMS_TELB_STARTBET";
        public const string SMS_TELB_RESET_SH_PW = "SMS_TELB_RESET_SH_PW";
        public const string SMS_EASYBET_FUNDIN = "SMS_EASYBET_FUNDIN";
        public const string SMS_EASYBET_AGENTDAILY = "SMS_EASYBET_AGENTDAILY";
        public const string SMS_TELB_AGENT_WALLET = "SMS_TELB_AGENT_WALLET";
        //2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包
        public const string SMS_TELB_WALLET_AGENT_ASSIGN_POINT = "SMS_TELB_WALLET_AGENT_ASSIGN_POINT";
        //2018-07-09 OP#20113 好E投錢包SMS  ->電投戶口至錢包
        public const string SMS_TELB_WALLET_CUST_FUND_OUT = "SMS_TELB_WALLET_CUST_FUND_OUT";
        public const string SMS_EASYBET_SUNPEOPLEDAILY = "SMS_EASYBET_SUNPEOPLEDAILY";

        public const string SMS_CUSTSTORE = "SMS_CUSTSTORE";
        public const string SMS_MONTH_END_SETTLE_COMPLEX = "SMS_MONTH_END_SETTLE_COMPLEX";
        public const string SMS_MONTH_END_SETTLE_CANCEL_COMPLEX = "SMS_MONTH_END_SETTLE_CANCEL_COMPLEX";

        public const string SMS_EXPDAILY_COMPLEX = "SMS_EXPDAILY_COMPLEX";
        public const string SMS_EXPDAILY_V3 = "SMS_EXPDAILY_V3";

        public const string SMS_IOU_HOLDCARD = "SMS_IOU_HOLDCARD";
        public const string SMS_IOURTN_HOLDCARD = "SMS_IOURTN_HOLDCARD";

        public const string SMS_TELB_AGENT_DAILY_SUM = "SMS_TELB_AGENT_DAILY_SUM";

        public const string SMS_PLACE_POTENTIAL = "SMS_PLACE_POTENTIAL";
        public const string SMS_PLACE_POTENTIAL_FOREIGN = "SMS_PLACE_POTENTIAL_FOREIGN";
        public const string SMS_OUTSTORE_LIMIT = "SMS_OUTSTORE_LIMIT";
        public const string SMS_ONETIME_PW = "SMS_ONETIME_PW";
        public const string SMS_AGENTTYPE = "SMS_AGENTTYPE";
        public const string SMS_STORE_NEGATIVE = "SMS_STORE_NEGATIVE";
        public const string SMS_CREDIT_PRESET = "SMS_CREDIT_PRESET";
        public const string SMS_PLACE_POTENTIAL_AGENT = "SMS_PLACE_POTENTIAL_AGENT";
        public const string SMS_PLACE_POTENTIAL_FOREIGN_AGENT = "SMS_PLACE_POTENTIAL_FOREIGN_AGENT";
        public const string SMS_PLACE_POTENTIAL_GAMBLERS = "SMS_PLACE_POTENTIAL_GAMBLERS";
        public const string SMS_PLACE_POTENTIAL_FOREIGN_GAMBLERS = "SMS_PLACE_POTENTIAL_FOREIGN_GAMBLERS";

        public const string SMS_SPECIAL_AGENT_CATEGORY = "SMS_SPECIAL_AGENT_CATEGORY";

        // CRM
        public const string SMS_CRM_RESTAURANTBOOKING = "SMS_CRM_RESTAURANTBOOKING";
        public const string SMS_CRM_RESTAURANTBOOKING_CANCEL = "SMS_CRM_RESTAURANTBOOKING_CANCEL";
        public const string SMS_CRM_FERRYBOOKING = "SMS_CRM_FERRYBOOKING";
        public const string SMS_CRM_FERRYBOOKING_CANCEL = "SMS_CRM_FERRYBOOKING_CANCEL";
        public const string SMS_CRM_HELIBOOKING = "SMS_CRM_HELIBOOKING";
        public const string SMS_CRM_HELIBOOKING_UPDATE = "SMS_CRM_HELIBOOKING_UPDATE";
        public const string SMS_CRM_HELIBOOKING_REFUND = "SMS_CRM_HELIBOOKING_REFUND";
        public const string SMS_CRM_HELIBOOKING_CHARTER = "SMS_CRM_HELIBOOKING_CHARTER";
        public const string SMS_CRM_HELIBOOKING_CHARTER_UPDATE = "SMS_CRM_HELIBOOKING_CHARTER_UPDATE";
        public const string SMS_CRM_HELIBOOKING_CHARTER_REFUND = "SMS_CRM_HELIBOOKING_CHARTER_REFUND";
        public const string SMS_CRM_HELICLIENT = "SMS_CRM_HELICLIENT";
        public const string SMS_CRM_HELICLIENT_REFUND = "SMS_CRM_HELICLIENT_REFUND";
        public const string SMS_CRM_CHECKINBOOKING = "SMS_CRM_CHECKINBOOKING";
        public const string SMS_CRM_CHECKINBOOKING_CANCEL = "SMS_CRM_CHECKINBOOKING_CANCEL";
        public const string SMS_CRM_SHOWBOOKING = "SMS_CRM_SHOWBOOKING";
        public const string SMS_CRM_SHOWBOOKING_REFUND = "SMS_CRM_SHOWBOOKING_REFUND";
        public const string SMS_CRM_SHOWBOOKING_REMIND = "SMS_CRM_SHOWBOOKING_REMIND";
        public const string SMS_CRM_ADDITIONALEXPENSESBOOKING = "SMS_CRM_ADDITIONALEXPENSESBOOKING";
        public const string SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND = "SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND";
        public const string SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY = "SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY";
        public const string SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL = "SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL";
        public const string SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY = "SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY";
        public const string SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL = "SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL";
        public const string SMS_CRM_ROOMBOOKING_COLLECTKEY = "SMS_CRM_ROOMBOOKING_COLLECTKEY";
        public const string SMS_CRM_HOTELCHANGE = "SMS_CRM_HOTELCHANGE";
        public const string SMS_CRM_AIRTICKETBOOKING = "SMS_CRM_AIRTICKETBOOKING";
        public const string SMS_CRM_AIRTICKETBOOKING_CANCEL = "SMS_CRM_AIRTICKETBOOKING_CANCEL";
        public const string SMS_CRM_AIRTICKETBOOKING_UPDATE = "SMS_CRM_AIRTICKETBOOKING_UPDATE";
        public const string SMS_CRM_AIRTICKETSTANDBY = "SMS_CRM_AIRTICKETSTANDBY";
        public const string SMS_CRM_AIRTICKETCLIENT = "SMS_CRM_AIRTICKETCLIENT";
        public const string SMS_CRM_AIRTICKETCLIENT_REFUND = "SMS_CRM_AIRTICKETCLIENT_REFUND";
        public const string SMS_CRM_AIRTICKETCLIENT_WAIT = "SMS_CRM_AIRTICKETCLIENT_WAIT";
        public const string SMS_CRM_PRIVATEPLANEBOOKING = "SMS_CRM_PRIVATEPLANEBOOKING";
        public const string SMS_CRM_PRIVATEPLANEBOOKING_CANCEL = "SMS_CRM_PRIVATEPLANEBOOKING_CANCEL";
        public const string SMS_CRM_PRIVATEPLANEBOOKING_UPDATE = "SMS_CRM_PRIVATEPLANEBOOKING_UPDATE";
        public const string SMS_CRM_LEADINGBOOKING = "SMS_CRM_LEADINGBOOKING";
        public const string SMS_CRM_LEADINGBOOKING_REFUND = "SMS_CRM_LEADINGBOOKING_REFUND";
        public const string SMS_CRM_VISABOOKING = "SMS_CRM_VISABOOKING";
        public const string SMS_CRM_VISABOOKING_REFUND = "SMS_CRM_VISABOOKING_REFUND";
        public const string SMS_CRM_PICKUPDROPOFFBOOKING = "SMS_CRM_PICKUPDROPOFFBOOKING";
        public const string SMS_CRM_PICKUPDROPOFFBOOKING_REFUND = "SMS_CRM_PICKUPDROPOFFBOOKING_REFUND";

        public const string SMS_CRM_PROMOTIONSMSAGENTPREVIEW = "SMS_CRM_PROMOTIONSMSAGENTPREVIEW";

        public const string SMS_CRM_ROOMBOOKING_REMINDER = "SMS_CRM_ROOMBOOKING_REMINDER";
        public const string SMS_CRM_ROOMBOOKINGAGENCY_REMINDER = "SMS_CRM_ROOMBOOKINGAGENCY_REMINDER";
        public const string SMS_CRM_AIRTICKETBOOKING_REMINDER = "SMS_CRM_AIRTICKETBOOKING_REMINDER";
        public const string SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER = "SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER";
        public const string SMS_CRM_CHECKINBOOKING_REMINDER = "SMS_CRM_CHECKINBOOKING_REMINDER";
        public const string SMS_CRM_HELIBOOKING_REMINDER = "SMS_CRM_HELIBOOKING_REMINDER";
        public const string SMS_CRM_SHOWBOOKING_REMINDER = "SMS_CRM_SHOWBOOKING_REMINDER";
        public const string SMS_CRM_PRIVATEPLANEBOOKING_REMINDER = "SMS_CRM_PRIVATEPLANEBOOKING_REMINDER";
        public const string SMS_CRM_FERRYBOOKING_REMINDER = "SMS_CRM_FERRYBOOKING_REMINDER";
        public const string SMS_CRM_LEADINGBOOKING_REMINDER = "SMS_CRM_LEADINGBOOKING_REMINDER";
        public const string SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER = "SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER";


        public const string SMS_CRM_TRAVELPACKAGEBOOKING = "SMS_CRM_TRAVELPACKAGEBOOKING";
        public const string SMS_CRM_TRAVELPACKAGEBOOKING_REFUND = "SMS_CRM_TRAVELPACKAGEBOOKING_REFUND";
        public const string SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER = "SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER";

        public const string SMS_CRM_TOURGUIDEBOOKING = "SMS_CRM_TOURGUIDEBOOKING";
        public const string SMS_CRM_TOURGUIDEBOOKING_REFUND = "SMS_CRM_TOURGUIDEBOOKING_REFUND";
        public const string SMS_CRM_TOURGUIDEBOOKING_REMINDER = "SMS_CRM_TOURGUIDEBOOKING_REMINDER";

        //庫存
        public const string SMS_CRM_INVENTORY_PURCHASE = "SMS_CRM_INVENTORY_PURCHASE";
        public const string SMS_CRM_PURCHASE_REMINDER = "SMS_CRM_PURCHASE_REMINDER";
        //客戶入場存貨提示
        public const string SMS_CRM_INV_CUSTWINLOSS_OPEN = "SMS_CRM_INV_CUSTWINLOSS_OPEN";

        //酒店訂房
        public const string SMS_CRM_DEPTRESPROOM = "SMS_CRM_DEPTRESPROOM";

        //高爾夫預訂
        public const string SMS_CRM_GOLFCOURSEBOOKING = "SMS_CRM_GOLFCOURSEBOOKING";
        public const string SMS_CRM_GOLFCOURSEBOOKING_REFUND = "SMS_CRM_GOLFCOURSEBOOKING_REFUND";
        public const string SMS_CRM_GOLFCOURSEBOOKING_REMINDER = "SMS_CRM_GOLFCOURSEBOOKING_REMINDER";

        // 會計每天集團SMS
        public const string SMS_DAILY_ACCOUNT = "SMS_DAILY_ACCOUNT";
        public const string SMS_PLACE_POTENTIAL_FOREIGN_TEL = "SMS_PLACE_POTENTIAL_FOREIGN_TEL";

        //場面玩家追蹤
        public const string SMS_GAMBLERS_FOLLOW = "SMS_GAMBLERS_FOLLOW";
        //場面追蹤
        public const string SMS_PLACE_LOCATION = "SMS_PLACE_LOCATION";
        //VIP場面追蹤
        public const string SMS_PLACE_VIP = "SMS_PLACE_VIP_";
        //首次入場/回流客人自動分配跟進人功能
        public const string SMS_FIRST_ROLL_FOLLOW = "SMS_FIRST_ROLL_FOLLOW";
        //集團首次入場追蹤
        public const string SMS_PLACE_FIRST = "SMS_PLACE_FIRST";

        //市場部行程SMS
        public const string SMS_MD_TRIP = "SMS_MD_TRIP";

        //戶口跟進人變動
        public const string SMS_AGENT_FOLLOW_UPD = "SMS_AGENT_FOLLOW_UPD";

        public const string SMS_SHAREROLLING_MACAU = "SMS_SHAREROLLING_MACAU";
        public const string SMS_SHAREROLLING_MANILA = "SMS_SHAREROLLING_MANILA";
        public const string SMS_SHAREROLLING_MIX = "SMS_SHAREROLLING_MIX";

        //轉碼日結(集團股東)
        public const string SMS_SHAREROLLING_COMPANYGROUP = "SMS_SHAREROLLING_COMPANYGROUP";

        public const string SMS_AGENTTRAN = "SMS_AGENTTRAN";

        //SunPeople越南峴港內部訊息優化 越南場面電投
        public const string SMS_PLACE_LOCATION_TEL = "SMS_PLACE_LOCATION_TEL";

        //針對所有的Marker借貸到期“前一天”，要發送提示訊息給所有戶口跟進人
        public const string SMS_IOUWARN_ONEDAYTOOVERDUE = "SMS_IOUWARN_ONEDAYTOOVERDUE";

        //越南禮遇金
        public const string SMS_MONTH_END_SETTLE_REWARDS = "SMS_MONTH_END_SETTLE_REWARDS";
        public const string SMS_MONTH_END_SETTLE_CANCEL_REWARDS = "SMS_MONTH_END_SETTLE_CANCEL_REWARDS";

        //2018-03-22 R#45990,OP#16177,Feature 新開戶及新會籍SMS， 介紹助理部分
        public const string SMS_INTRODUCE_FOLLOWSTAFF = "SMS_INTRODUCE_FOLLOWSTAFF";
        public const string SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL3 = "SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL3";
        public const string SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9 = "SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9";
        public const string SMS_INTRODUCE_FOLLOWSTAFF_GAMBLERS_LVL3 = "SMS_INTRODUCE_FOLLOWSTAFF_GAMBLERS_LVL3";

        //OP#16177 生日讯息
        public const string SMS_BIRTHDAY = "SMS_BIRTHDAY";
        //OP#16177 生日訊息(系統發送給華哥)
        public const string SMS_BIRTHDAY_REMIND_BOSS = "SMS_BIRTHDAY_REMIND_BOSS";
        //OP#16177 生日訊息(系統發送給華哥及太陽城集團高層)
        public const string SMS_BIRTHDAY_REMIND_MANAGE = "SMS_BIRTHDAY_REMIND_MANAGE";
        //OP#16177 生日訊息(公司發送給生日之客戶)
        public const string SMS_BIRTHDAY_REMIND_CLIENT = "SMS_BIRTHDAY_REMIND_CLIENT";

        //SunPeople 新玩家TRIP訊息
        public const string SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2 = "SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2";

        //OP#20576 特批開戶訊息
        public const string SMS_AGENT_SPECIALCREATE = "SMS_AGENT_SPECIALCREATE";

        //OP#20576 特批開戶不達標提醒
        public const string SMS_AGENT_SPECIALCREATE_REMIND = "SMS_AGENT_SPECIALCREATE_REMIND";
        //OP#7072 出M不成功
        public const string SMS_IOU_REJECT = "SMS_IOU_REJECT";


        //OP#12361 戶主/授權人修改密碼
        public const string SMS_CHANGEPWD = "SMS_CHANGEPWD";

        //SunPeople MD 通報SMS
        public const string SMS_MDMONITORLST_AGENT_NOTSTANDARDCONTACT = "SMS_MDMONITORLST_AGENT_NOTSTANDARDCONTACT";
        public const string SMS_MDMONITORLST_AGENT_DINNERMEETING = "SMS_MDMONITORLST_AGENT_DINNERMEETING";
        public const string SMS_MDMONITORLST_PLAYER_DINNERMEETING = "SMS_MDMONITORLST_PLAYER_DINNERMEETING";
        public const string SMS_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT = "SMS_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT";

        //OP#16177 生日讯息
        public const string SMS_VIP_BIRTHDAY = "SMS_VIP_BIRTHDAY";
        //OP#16177 生日訊息(系統發送給華哥)
        public const string SMS_VIP_BIRTHDAY_BOSS = "SMS_VIP_BIRTHDAY_BOSS";
        //OP#16177 生日訊息(系統發送給華哥及太陽城集團高層)
        public const string SMS_VIP_BIRTHDAY_MANAGE = "SMS_VIP_BIRTHDAY_MANAGE";
        //OP#16177 生日訊息(公司發送給生日之客戶)
        public const string SMS_VIP_BIRTHDAY_CLIENT = "SMS_VIP_BIRTHDAY_CLIENT";
        //OP#18743 [SUNPEOPLE] 提醒客戶生日訊息
        public const string SMS_BIRTHDAY_REMINDER_FOLLOW = "SMS_BIRTHDAY_REMINDER_FOLLOW";

        public const string SMS_STORE_CRM_CASHTRANSFER = "SMS_STORE_CRM_CASHTRANSFER";

        public const string SMS_STORE_CRM_CASHTRANSFER_REFUND = "SMS_STORE_CRM_CASHTRANSFER_REFUND";

        public const string SMS_SETTLE_TRAN_INSTANT_TO = "SMS_SETTLE_TRAN_INSTANT_TO";

        public const string SMS_SETTLE_TRAN_INSTANT_CANCEL_TO = "SMS_SETTLE_TRAN_INSTANT_CANCEL_TO";

        public const string SMS_ROLLTRAN_EXPIRED_HOLD = "SMS_ROLLTRAN_EXPIRED_HOLD";

        //R#52776,OP#23490 第一口電投訊息SMS(E城)
        public const string SMS_SCMV3_TELB_STARTBET = "SMS_SCMV3_TELB_STARTBET";

        //R#54757,OP#23490 重發密碼（代理戶口/電投戶口）（E城）
        public const string SMS_SCMV3_TELB_RESENDPW = "SMS_SCMV3_TELB_RESENDPW";

        //R#54659,OP#23490, 重設密碼(代理戶口/電投戶口)（E城）
        public const string SMS_SCMV3_TELB_RESETPW = "SMS_SCMV3_TELB_RESETPW";

        //R#54658,OP#23490 新增客人(代理戶口/電投戶口)（E城）
        public const string SMS_SCMV3_TELB_NEWCUSTOMER = "SMS_SCMV3_TELB_NEWCUSTOMER";

        //R#52777,OP#23490, 代理登入密碼（代理戶口）（E城）
        public const string SMS_SCMV3_TELB_AGENT_WEBPW = "SMS_SCMV3_TELB_AGENT_WEBPW";

        //R#52777,OP#23490, 重設代理登入密碼（代理戶口）（E城）
        public const string SMS_SCMV3_TELB_AGENT_RESET_WEBPW = "SMS_SCMV3_TELB_AGENT_RESET_WEBPW";

        //R#54739,OP#23490, 電投存卡（代理戶口）（E城）
        public const string SMS_SCMV3_CUSTSTORE = "SMS_SCMV3_CUSTSTORE";

        //R#54740,OP#23490, 代理存入錢包（E城）
        public const string SMS_SCMV3_TELB_WALLET = "SMS_SCMV3_TELB_WALLET";

        //R#52772,OP#23490, 買碼（E城）
        public const string SMS_SCMV3_TELB_BUYCHIP = "SMS_SCMV3_TELB_BUYCHIP";

        //R#52774,OP#23490, 離場（E城）
        public const string SMS_SCMV3_TELB_EXIT = "SMS_SCMV3_TELB_EXIT";

        //R#54742,OP#23490, 電投戶口錢包(好E投買點)（E城）
        public const string SMS_SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT = "SMS_SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT";

        //R#54743, OP#23490, 電投戶口錢包(好E投客人退點)（E城）
        public const string SMS_SCMV3_TELB_WALLET_CUST_FUND_OUT = "SMS_SCMV3_TELB_WALLET_CUST_FUND_OUT";

        //R#54744, OP#23490, 好E投錢包至電投賬戶（E城）
        public const string SMS_SCMV3_TELB_FUND_IN_FROM_EASYBET = "SMS_SCMV3_TELB_FUND_IN_FROM_EASYBET";
        public const string SMS_SCMV3_CUSTWINLOSS_OPEN = "SMS_SCMV3_CUSTWINLOSS_OPEN";

        //R#54745, OP#23490, 電投賬戶至好E投錢包（E城）
        public const string SMS_SCMV3_TELB_FUND_OUT_TO_EASYBET = "SMS_SCMV3_TELB_FUND_OUT_TO_EASYBET";

        //R#52773, OP#23490, 每日電投總結(代理戶口)（E城）
        public const string SMS_SCMV3_TELB_AGENT_DAILY_SUM = "SMS_SCMV3_TELB_AGENT_DAILY_SUM";

        //R#52773, OP#23490, 每日電投總結(代理戶口)（E城）
        public const string SMS_SCMV3_EASYBET_AGENT_DAILY = "SMS_SCMV3_EASYBET_AGENT_DAILY";

        //R#52773, OP#23490, 每日電投總結(代理戶口)（E城）
        public const string SMS_SCMV3_EASYBET_SUNPEOPLE_DAILY = "SMS_SCMV3_EASYBET_SUNPEOPLE_DAILY";

        //R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(買點)（E城）
        public const string SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT = "SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT";

        //R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(退點)（E城）
        public const string SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT = "SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT";

        //--R#55695, OP#23490, 轉場的入場/離場（E城）
        public const string SMS_SCMV3_TELEBET_CHANGE_ZONE = "SMS_SCMV3_TELEBET_CHANGE_ZONE";

        //電投買點（E城）
        public const string SMS_SCMV3_TELB_AGENT_BUYPOINT = "SMS_SCMV3_TELB_AGENT_BUYPOINT";

        //R#57609,OP#27408,聯盟E城客上大於800萬日結SMS
        public const string SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY = "SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY";


        public const string SMS_CRM_DEPTRESPROOM_CL2 = "SMS_CRM_DEPTRESPROOM_CL2";
        public const string SMS_CRM_DEPTRESPROOM_CL3 = "SMS_CRM_DEPTRESPROOM_CL3";
        public const string SMS_CRM_DEPTRESPROOM_CSAHC = "SMS_CRM_DEPTRESPROOM_CSAHC";

        public const string SMS_AGENT_TIERS = "SMS_AGENT_TIERS";

        //SUNERP SMS
        public const string MD_TRIP = "MD_TRIP";
        public const string PITTRAN_CHECKOUT = "PITTRAN_CHECKOUT";
        public const string PITTRAN_CHECKIN = "PITTRAN_CHECKIN";
        public const string PITTRAN_TRIP = "PITTRAN_TRIP";
        public const string TABLEROLL = "TABLEROLL";
        public const string POKER_CHECKIN = "POKER_CHECKIN";
        public const string POKER_CHECKOUT = "POKER_CHECKOUT";
        public const string POKERTRAN_CHECKIN = "POKERTRAN_CHECKIN";
        public const string POKERTRAN_CHECKOUT = "POKERTRAN_CHECKOUT";
        public const string ACCOUNTTYPE_UP = "ACCOUNTTYPE_UP";
        public const string ACCOUNTTYPE_KEEP = "ACCOUNTTYPE_KEEP";
        public const string ACCOUNTTYPE_REMIND = "ACCOUNTTYPE_REMIND";
        public const string ACCOUNTTYPE_UP_COMP = "ACCOUNTTYPE_UP_COMP";
        public const string ROLLINGDAILY_V3 = "ROLLINGDAILY_V3";

        //SUNERP - SunFinanceV2 SMS
        public const string SFV2_ONETIME_PASSWORD = "SFV2_ONETIME_PASSWORD";


        //OP#30626 卡消費管理增加發送信息功能
        public const string SMS_EXPENSE = "SMS_EXPENSE";

        //R#60557, OP#31878, 通知信息SMS,有新的批額要處理會發SunPeople訊息到信貸部的群組中和股東的MD/VIP跟進人
        public const string SMS_AGENTPROFILECREDITSET = "SMS_AGENTPROFILECREDITSET";

        //R#61423,OP#32467，股東下線設定 - 個人設天期 SMS
        public const string SMS_AGENTPROFILECONDITIONSET_MARKERRETURNDAY = "SMS_AGENTPROFILECONDITIONSET_MARKERRETURNDAY";

        //OP#33678, 相關聯欠M戶口訊息
        public const string SMS_IOU_RELATED_AGENT = "SMS_IOU_RELATED_AGENT";
        public const string PITTRAN_RELATED_AGENT = "PITTRAN_RELATED_AGENT";


        //匯款系統訊息
        public const string REMITTANCETRAN = "REMITTANCETRAN";

        //R#63450,OP#31167,[新會籍] 尊悅客戶升級/降級時需發SMS
        public const string SMS_AGENTACCOUNTTYPE_G = "SMS_AGENTACCOUNTTYPE_G";

        public const string IOU_OVER_OUTSTANDING_HALF = "IOU_OVER_OUTSTANDING_HALF";

        public const string CREDIT_CONTROL_CONTACT_RESPONSE = "CREDIT_CONTROL_CONTACT_RESPONSE";
        public const string CREDIT_CONTROL_TEAM_PERFORMANCE_TOTAL = "CREDIT_CONTROL_TEAM_PERFORMANCE_TOTAL";
        public const string CREDIT_CONTROL_NOTICE = "CREDIT_CONTROL_NOTICE";

        public const string CREDIT_APPLICATION = "CREDIT_APPLICATION";

        //月息 由存卡分拆
        public const string SMS_MTH_INTER_WORK = "SMS_MTH_INTER_WORK";

        //MTB
        public const string MTB_TELB_FUND_IN_FROM_EASYBET = "MTB_TELB_FUND_IN_FROM_EASYBET";
        public const string MTB_TELB_WALLET_AGENT_ASSIGN_POINT = "MTB_TELB_WALLET_AGENT_ASSIGN_POINT";
        public const string MTB_SUNPEOPLE_EASYBET_ASSIGN_POINT = "MTB_SUNPEOPLE_EASYBET_ASSIGN_POINT";
        public const string MTB_EASYBET_AGENT_DAILY = "MTB_EASYBET_AGENT_DAILY";
        public const string MTB_TELB_AGENT_DAILY_SUM = "MTB_TELB_AGENT_DAILY_SUM";
        public const string MTB_TELEBET_CHANGE_ZONE = "MTB_TELEBET_CHANGE_ZONE";
        public const string MTB_TELB_WALLET_CUST_FUND_OUT = "MTB_TELB_WALLET_CUST_FUND_OUT";
        public const string MTB_SUNPEOPLE_EASYBET_FUND_OUT = "MTB_SUNPEOPLE_EASYBET_FUND_OUT";
        public const string MTB_TELB_RESETPW = "MTB_TELB_RESETPW";
        public const string MTB_TELB_RESENDPW = "MTB_TELB_RESENDPW";
        public const string MTB_TELB_NEWCUSTOMER = "MTB_TELB_NEWCUSTOMER";
        public const string MTB_TELB_STARTBET = "MTB_TELB_STARTBET";
        public const string MTB_TELB_EXIT = "MTB_TELB_EXIT";
        public const string MTB_TELB_AGENT_WEBPW = "MTB_TELB_AGENT_WEBPW";
        public const string MTB_TELB_WALLET = "MTB_TELB_WALLET";
        public const string MTB_TELB_AGENT_BUYPOINT = "MTB_TELB_AGENT_BUYPOINT";
        public const string MTB_TELB_BUYCHIP = "MTB_TELB_BUYCHIP";
        public const string MTB_EASYBET_SUNPEOPLE_DAILY = "MTB_EASYBET_SUNPEOPLE_DAILY";
        public const string MTB_TELB_FUND_OUT_TO_EASYBET = "MTB_TELB_FUND_OUT_TO_EASYBET";
    }
}
