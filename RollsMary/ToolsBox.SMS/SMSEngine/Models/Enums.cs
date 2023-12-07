namespace SMSEngine.Models {
    public enum LangList {
        /// <summary>
        /// 簡體中文
        /// </summary>
        zh_CN,
        /// <summary>
        /// 繁體中文
        /// </summary>
        zh_TW,
        /// <summary>
        /// 英文
        /// </summary>
        en_US,
        /// <summary>
        /// 日文
        /// </summary>
        jp_JP,
        /// <summary>
        /// 韓文
        /// </summary>
        ko_KR,
        /// <summary>
        /// 泰文
        /// </summary>
        th_TH,
    };

    public enum LangListOld {
        CNY,
        HKG,
        ENG,
        JPN,
        KOR,
        TH
    };

    public enum RecipientType {
        /// <summary>
        /// For database's wildcard only
        /// </summary>
        GLOBAL = 1,

        /// <summary>
        /// Send to RollingAgent
        /// </summary>
        ROLLING_AGENT = 2,

        /// <summary>
        /// Send to Introducer
        /// </summary>
        INTRODUCER = 3,

        /// <summary>
        /// Send to Share  --股東
        /// </summary>
        SHARE = 4,

        /// <summary>
        /// Send to Management
        /// </summary>
        MANAGEMENT = 5,

        /// <summary>
        /// Send to AGENT
        /// </summary>
        AGENT = 6,

        /// <summary>
        /// Send to Customer
        /// </summary>
        CUSTOMER = 7,

        /// <summary>
        /// Send to AGENT of Line Group X or Z --- 街客
        /// </summary>
        AGENT_XZ = 8
    }

    public enum TType {
        wDataType,

        /// <summary>
        /// w2PlaceHolderType means intermediate PlaceHolder
        /// Tag Syntax: tags that starts with w2
        /// </summary>
        w2PlaceHolderType,

        wL2Finished,
        wL2CalcFinished,
        wL3Finished
    }

    public enum TemplateType {
        GLOBAL,
        SMS_IOU,
        SMS_IOURTN,
        SMS_IOU_OPERATE,
        SMS_IOURTN_OPERATE,
        SMS_IOU_FOREIGN,
        SMS_IOURTN_FOREIGN,
        SMS_TABLEROLL,
        SMS_STORE,
        SMS_CHIPI,
        SMS_MANUAL,
        SMS_ROLLDAILY,
        SMS_ROLLDAILYSHARE,
        SMS_WELCOME,
        SMS_WELCOMELVL3,
        SMS_WELCOMEUNDER,
        SMS_WELCOMEUNDERXZ,
        SMS_WELCOME_UPAGENT_NOTICE,
        SMS_WELCOME_V2,
        SMS_WELCOME_LVL4TO9,
        SMS_EXP,
        SMS_MONTHLYINT,
        SMS_IOUWARN,
        SMS_CAPITAL,
        SMS_CAPITAL_M,
        SMS_CAPITAL_H,
        SMS_CAPITAL_F,
        SMS_CAPITAL_O,
        SMS_CAPITAL_S,
        SMS_CAPITAL_C,
        SMS_CAPITAL_Y,
        SMS_AGENTUPD,
        SMS_ELITE_CHECKIN,
        SMS_CREDIT,
        SMS_SUBAGENT_INFO,
        SMS_OPERATE_OPEN,
        SMS_OPERATE_OPENCONT,
        SMS_OPERATE_CLOSE,
        SMS_OPERATE_CLOSECONT,
        SMS_OPERATE_ADDCAPITAL,
        SMS_OPERATE_SETTLE_CU,
        SMS_OPERATE_SETTLEPROCESS,
        SMS_OPERATE_DAILY,
        //因為SMS_OPERATE_xxx舊版有用到，為了舊版可以正常運行，所以RollsMary改為SMS_OPERATE_RM_xxxx
        // 舊版的SMS_OPERATE_xxx的Data要保留
        SMS_OPERATE_RM_OPEN,
        SMS_OPERATE_RM_OPENCONT,
        SMS_OPERATE_RM_CLOSE,
        SMS_OPERATE_RM_CLOSECONT,
        SMS_OPERATE_RM_ADDCAPITAL,
        SMS_OPERATE_RM_SETTLE_CU,
        SMS_OPERATE_RM_SETTLEPROCESS,
        SMS_OPERATE_RM_DAILY,
        SMS_OPERATE_RM_UPRATIO,

        SMS_ROLLING_CASH,
        SMS_FOREIGN_OPEN,
        SMS_FOREIGN_OPENCONT,
        SMS_FOREIGN_CLOSE,
        SMS_FOREIGN_CLOSECONT,
        SMS_FOREIGN_ADDCAPITAL,
        SMS_FOREIGN_SETTLE_CU,
        SMS_FOREIGN_SETTLEPROCESS,
        SMS_BPLAY_OPEN,
        SMS_BPLAY_OPENCONT,
        SMS_BPLAY_CLOSE,
        SMS_BPLAY_CLOSECONT,
        SMS_BPLAY_ADDCAPITAL,
        SMS_BPLAY_SETTLE_CU,
        SMS_BPLAY_SETTLEPROCESS,
        SMS_CUSTWINLOSS_OPEN,
        SMS_CUSTWINLOSS_EXIT,
        SMS_CUSTWINLOSS_GAMBLERS_TRIP,
        SMS_ACCOUNTTYPE,
        SMS_ACCOUNTTYPEUP_V2,
        SMS_ACCOUNTTYPENEARLYDOWN_V2,
        SMS_BECOMESHAREHOLDER,
        SMS_BECOMESHAREHOLDER_V2,
        SMS_MONTH_END_SETTLE,
        SMS_MONTH_END_SETTLE_CANCEL,
        SMS_BONUSPOINTS,
        SMS_DRINKBF,
        SMS_DRINKBF_OUTSTANDING,
        SMS_TELB_NEWCUSTOMER,
        SMS_TELB_RESETPW,
        SMS_TELB_RESENDPW,
        SMS_TELB_BUYCHIP,
        SMS_TELB_EXIT,
        SMS_TELB_OTBUYCHIP,
        SMS_TELB_RESET_SH_PW,
        SMS_TELB_STARTBET,
        SMS_CUSTSTORE,
        SMS_SETTLE_TRAN_INSTANT,
        SMS_SETTLE_TRAN_INSTANT_CANCEL,
        SMS_MONTH_END_SETTLE_COMPLEX,
        SMS_MONTH_END_SETTLE_CANCEL_COMPLEX,
        SMS_TELB_AGENT_WEBPW,
        SMS_TRANSFER_CENTRE,
        SMS_EXPDAILY,
        SMS_EXPDAILY_V3,
        SMS_EXPDAILY_COMPLEX,
        SMS_TELB_AGENT_DAILY_SUM,
        SMS_OUTSTORE_LIMIT,
        SMS_ONETIME_PW,
        SMS_AGENTTYPE,
        SMS_STORE_NEGATIVE,
        SMS_CREDIT_PRESET,
        SMS_CRM_ROOMBOOKING_REMINDER,
        SMS_CRM_ROOMBOOKINGAGENCY_REMINDER,
        SMS_CRM_AIRTICKETBOOKING_REMINDER,
        SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER,
        SMS_CRM_CHECKINBOOKING_REMINDER,
        SMS_CRM_HELIBOOKING_REMINDER,
        SMS_CRM_SHOWBOOKING_REMINDER,
        SMS_CRM_PRIVATEPLANEBOOKING_REMINDER,
        SMS_CRM_FERRYBOOKING_REMINDER,
        SMS_CRM_LEADINGBOOKING_REMINDER,
        SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER,

        SMS_CRM_RESTAURANTBOOKING,
        SMS_CRM_RESTAURANTBOOKING_CANCEL,
        SMS_CRM_FERRYBOOKING,
        SMS_CRM_FERRYBOOKING_CANCEL,
        SMS_CRM_HELIBOOKING,
        SMS_CRM_HELIBOOKING_UPDATE,
        SMS_CRM_HELIBOOKING_REFUND,
        SMS_CRM_HELIBOOKING_CHARTER,
        SMS_CRM_HELIBOOKING_CHARTER_UPDATE,
        SMS_CRM_HELIBOOKING_CHARTER_REFUND,
        SMS_CRM_HELICLIENT,
        SMS_CRM_HELICLIENT_REFUND,
        SMS_CRM_CHECKINBOOKING,
        SMS_CRM_CHECKINBOOKING_CANCEL,
        SMS_CRM_SHOWBOOKING,
        SMS_CRM_SHOWBOOKING_REFUND,
        SMS_CRM_SHOWBOOKING_REMIND,
        SMS_CRM_ADDITIONALEXPENSESBOOKING,
        SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND,
        SMS_CRM_ROOMBOOKING,
        SMS_CRM_ROOMBOOKING_CANCEL,
        SMS_CRM_HOTELCHANGE,
        SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY,
        SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL,
        SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY,
        SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL,
        SMS_CRM_ROOMBOOKING_COLLECTKEY,
        SMS_CRM_AIRTICKETBOOKING,
        SMS_CRM_AIRTICKETBOOKING_CANCEL,
        SMS_CRM_AIRTICKETBOOKING_UPDATE,
        SMS_CRM_AIRTICKETSTANDBY,
        SMS_CRM_AIRTICKETCLIENT,
        SMS_CRM_AIRTICKETCLIENT_REFUND,
        SMS_CRM_AIRTICKETCLIENT_WAIT,
        SMS_CRM_PRIVATEPLANEBOOKING,
        SMS_CRM_PRIVATEPLANEBOOKING_CANCEL,
        SMS_CRM_PRIVATEPLANEBOOKING_UPDATE,
        SMS_CRM_LEADINGBOOKING,
        SMS_CRM_LEADINGBOOKING_REFUND,
        SMS_CRM_VISABOOKING,
        SMS_CRM_VISABOOKING_REFUND,
        SMS_CRM_PICKUPDROPOFFBOOKING,
        SMS_CRM_PICKUPDROPOFFBOOKING_REFUND,
        SMS_CRM_TRAVELPACKAGEBOOKING,
        SMS_CRM_TRAVELPACKAGEBOOKING_REFUND,
        SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER,
        SMS_CRM_TOURGUIDEBOOKING,
        SMS_CRM_TOURGUIDEBOOKING_REFUND,
        SMS_CRM_TOURGUIDEBOOKING_REMINDER,

        SMS_CRM_INVENTORY_PURCHASE,
        SMS_CRM_PURCHASE_REMINDER,
        SMS_CRM_INV_CUSTWINLOSS_OPEN,

        SMS_FIRST_ROLL_FOLLOW,
        SMS_EASYBET_FUNDIN,
        SMS_EASYBET_AGENTDAILY,
        SMS_TELB_AGENT_WALLET,
        SMS_SCMV3_TELB_WALLET,
        //2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包
        SMS_TELB_WALLET_AGENT_ASSIGN_POINT,
        //2018-07-09 OP#20113 好E投錢包SMS  ->電投戶口至錢包
        SMS_TELB_WALLET_CUST_FUND_OUT,
        SMS_EASYBET_SUNPEOPLEDAILY,


        SMS_AGENT_FOLLOW_UPD,
        SMS_AGENTTRAN,

        SMS_IOUWARN_ONEDAYTOOVERDUE,

        SMS_SPECIAL_AGENT_CATEGORY,

        SMS_MONTH_END_SETTLE_REWARDS,
        SMS_MONTH_END_SETTLE_CANCEL_REWARDS,

        SMS_INTRODUCE_FOLLOWSTAFF,
        SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL3,
        SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9,
        SMS_INTRODUCE_FOLLOWSTAFF_GAMBLERS_LVL3,
        SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2,


        //生日訊息(系統發送給華哥
        SMS_BIRTHDAY_REMIND_BOSS,
        //OP#16177 生日訊息(系統發送給華哥及太陽城集團高層)
        SMS_BIRTHDAY_REMIND_MANAGE,
        //OP#16177 生日訊息(公司發送給生日之客戶)
        SMS_BIRTHDAY_REMIND_CLIENT,

        SMS_AGENT_SPECIALCREATE,
        SMS_AGENT_SPECIALCREATE_REMIND,
        //OP#7072 出M不成功
        SMS_IOU_REJECT,
        //OP#12361 戶主/授權人修改密碼
        SMS_CHANGEPWD,
        //SunPeople MD 通報SMS
        SMS_MDMONITORLST_AGENT_NOTSTANDARDCONTACT,
        SMS_MDMONITORLST_AGENT_DINNERMEETING,
        SMS_MDMONITORLST_PLAYER_DINNERMEETING,
        SMS_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT,

        //VIP生日訊息(系統發送給華哥
        SMS_VIP_BIRTHDAY_BOSS,
        //VIP生日訊息(系統發送給華哥及太陽城集團高層)
        SMS_VIP_BIRTHDAY_MANAGE,
        //VIP(公司發送給生日之客戶)
        SMS_VIP_BIRTHDAY_CLIENT,
        SMS_FOREIGN_OPENCONTADDCAPITAL,
        //[SUNPEOPLE] 提醒客戶生日訊息
        SMS_BIRTHDAY_REMINDER_FOLLOW,
        //HOLD SMS EXPIRED
        SMS_ROLLTRAN_EXPIRED_HOLD,

        //R#52776,OP#23490 第一口電投訊息SMS(E城)
        SMS_SCMV3_TELB_STARTBET,

        //R#54658,OP#23490 新增客人(代理戶口/電投戶口)（E城）
        SMS_SCMV3_TELB_NEWCUSTOMER,

        //R#54757,OP#23490 重發密碼（代理戶口/電投戶口）（E城）
        SMS_SCMV3_TELB_RESENDPW,

        //R#54659,OP#23490, 重設密碼(代理戶口/電投戶口)（E城）
        SMS_SCMV3_TELB_RESETPW,

        //R#52777,OP#23490, 代理登入密碼（代理戶口）（E城）
        SMS_SCMV3_TELB_AGENT_WEBPW,

        //R#60822,重設代理登入密碼（代理戶口）（E城）
        SMS_SCMV3_TELB_AGENT_RESET_WEBPW,

        //R#54739,OP#23490,電投存卡（代理戶口）（E城）
        SMS_SCMV3_CUSTSTORE,

        //R#52772,OP#23490,買碼（E城）
        SMS_SCMV3_TELB_BUYCHIP,

        //R#52774,OP#23490, 離場（E城）
        SMS_SCMV3_TELB_EXIT,

        //R#54742, OP#23490, 電投戶口錢包(好E投買點)（E城）
        SMS_SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT,

        //R#54743, OP#23490, 電投戶口錢包(好E投客人退點)（E城）
        SMS_SCMV3_TELB_WALLET_CUST_FUND_OUT,

        //R#54744, OP#23490, 好E投錢包至電投賬戶（E城）
        SMS_SCMV3_TELB_FUND_IN_FROM_EASYBET,

        //R#54745, OP#23490, 電投賬戶至好E投錢包（E城）
        SMS_SCMV3_TELB_FUND_OUT_TO_EASYBET,

        //R#52773, OP#23490, 每日電投總結(代理戶口)（E城）
        SMS_SCMV3_TELB_AGENT_DAILY_SUM,

        //R#54663,OP#23490, 好E投戶口日結(代理戶口)（E城）
        SMS_SCMV3_EASYBET_AGENT_DAILY,

        //R#55694,OP#23490,[SP] 好E投戶口日結 SMS (SUNPEOPLE)（E城）
        SMS_SCMV3_EASYBET_SUNPEOPLE_DAILY,

        //R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(買點)（E城）
        SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT,

        //R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(退點)（E城）
        SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT,

        //R#55695, OP#23490, 轉場的入場/離場SMS（E城）
        SMS_SCMV3_TELEBET_CHANGE_ZONE,

        //電投買點（E城）
        SMS_SCMV3_TELB_AGENT_BUYPOINT,

        //R#57609,OP#27408,聯盟E城客上大於800萬日結SMS
        SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY,

        //酒店訂房--SunPeople群組
        SMS_CRM_DEPTRESPROOM_CL2,
        //酒店訂房--跟進人
        SMS_CRM_DEPTRESPROOM_CL3,
        SMS_CRM_DEPTRESPROOM_CSAHC,
        //一次性新會籍通知
        SMS_AGENT_TIERS_AG,
        SMS_AGENT_TIERS_S,
        SMS_AGENT_TIERS_N,

        //OP#30626 卡消費管理增加發送信息功能
        SMS_EXPENSE,

        //R#60557, OP#31878, 通知信息SMS,有新的批額要處理會發SunPeople訊息到信貸部的群組中和股東的MD/VIP跟進人
        SMS_AGENTPROFILECREDITSET,

        //R#61423,OP#32467，股東下線設定 - 個人設天期 SMS
        SMS_AGENTPROFILECONDITIONSET_MARKERRETURNDAY,

        //R#63450,OP#31167,[新會籍] 尊悅客戶升級/降級時需發SMS
        SMS_AGENTACCOUNTTYPE_G,

        SMS_AGENTUPD_MANAGE
    }

    public enum Currency {
        HKD = 1,
        CNY = 2,
        PHP = 3,
        USD = 4,
        KRW = 5,
        AUD = 6,
        DONG = 7,
        UDC = 8,
        TWD = 99
    }
}
