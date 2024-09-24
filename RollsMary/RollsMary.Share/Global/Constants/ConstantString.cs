using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.Constants {

    public static partial class ConstantString {
        public const string APP_TITLE = "Rolling System";

        //Regedit Info
        //public const string REGROOT = "HKEY_LOCAL_MACHINE";
        public const string REGROOT = "HKEY_CURRENT_USER";
        public const string REGKEY = "SOFTWARE\\ROLLSMARY";
        public const string REGPATH = REGROOT + "\\" + REGKEY;

        //Action Type
        /// <summary>
        /// value = "I"
        /// </summary>
        public const string ACTIONTYPE_INSERT = "I";

        /// <summary>
        /// value = "U"
        /// </summary>
        public const string ACTIONTYPE_UPDATE = "U";

        /// <summary>
        /// value = "D"
        /// </summary>
        public const string ACTIONTYPE_DELETE = "D";

        //CheckBox Value
        /// <summary>
        /// value = "Y"
        /// </summary>
        public const string CHECKBOXVALUE_Y = "Y";

        /// <summary>
        /// value = "N"
        /// </summary>
        public const string CHECKBOXVALUE_N = "N";

        /// <summary>
        /// value = "G"
        /// </summary>
        public const string SUBLEVLE_G = "G";

        //數字轉 string 類型
        public const int INTVALUE_0 = 0;

        public const int INTVALUE_1 = 1;
        public const int INTVALUE_2 = 2;
        public const int INTVALUE_3 = 3;
        public const int INTVALUE_4 = 4;
        public const int INTVALUE_5 = 5;
        public const int INTVALUE_6 = 6;
        public const int INTVALUE_7 = 7;

        //Date Time
        /// <summary>
        /// value = "yyyy-MM-dd"
        /// </summary>
        public const string STR_DATE = "yyyy-MM-dd";

        //Date Time
        /// <summary>
        /// value = "yyyy-MM-dd HH:mm"
        /// </summary>
        public const string STR_DATEMINUTE = "yyyy-MM-dd HH:mm";

        //Date Time
        /// <summary>
        /// value = "yyyy年MM月dd日 HH:mm"
        /// </summary>
        public const string STR_DATEMINUTE_CHN = "yyyy年MM月dd日 HH:mm";

        //Date Time
        /// <summary>
        /// value = "yy-MM"
        /// </summary>
        public const string STR_DATEYEARMTH_SHORT = "yy-MM";

        /// <summary>
        /// value = "yyyy-MM-dd HH:mm:ss"
        /// </summary>
        public const string STR_DATETIME = "yyyy-MM-dd HH:mm:ss";

        /// <summary>
        /// value = "MM-dd HH:mm:ss"
        /// </summary>
        public const string STR_MONTH_DATETIME = "MM-dd HH:mm:ss";

        /// <summary>
        /// value = "yyyy-MM-dd HH:mm:ss.ffffff"
        /// </summary>
        public const string STR_DATETIME_LONG = "yyyy-MM-dd HH:mm:ss.ffffff";

        /// <summary>
        /// value = "yyyy_MM_dd_HH_mm_ss" 用於生成 report 的 filename 用
        /// </summary>
        public const string STR_RPT_DATETIME = "yyyy_MM_dd_HH_mm_ss";

        /// <summary>
        /// value = 'yyyyMM'
        /// </summary>
        public const string STR_DATE_YEARMTH = "yyyyMM";

        /// <summary>
        /// value = 'yyyyMM'
        /// </summary>
        public const string STR_DATE_HOURMIN = "HH:mm";

        //Date Time
        /// <summary>
        /// value = "yy-MM-dd HH:mm"
        /// </summary>
        public const string STR_PartYear_DATEMINUTE = "yy-MM-dd HH:mm";

        #region "Date & Time 後來參照舊版View或Report加入的Formart"
        /// <summary>
        /// value = 'yyyy'
        /// </summary>
        public const string STR_DATE_YEAR = "yyyy";

        /// <summary>
        /// value = 'MM'
        /// </summary>
        public const string STR_DATE_MONTH = "MM";

        /// <summary>
        /// value = 'MM-dd'
        /// </summary>
        public const string STR_DATE_MONTHDAY = "MM-dd";

        /// <summary>
        /// value = "yyyyMMddHHmmssfff"
        /// </summary>
        public const string STR_DATETIME_TRAN_BATCHNO = "yyyyMMddHHmmssfff";

        /// <summary>
        /// value = "yyyyMMddHHmmssfffffff"
        /// </summary>
        public const string STR_DATETIME_CHIP_BATCHNO = "yyyyMMddHHmmssfffffff";

        //Date Time
        /// <summary>
        /// value = "MM-dd HH:mm"
        /// </summary>
        public const string STR_DATETIME_SHORT = "MM-dd HH:mm";

        //Date Time
        /// <summary>
        /// value = "yyMMdd-HHmm"
        /// </summary>
        public const string STR_DATETIME_SYSVERSION = "yyMMdd-HHmm";

        //Date Time
        /// <summary>
        /// value = "MM/dd"
        /// </summary>
        public const string STR_DATE_MONTH_AND_DAY = "MM/dd";

        //Date Time
        /// <summary>
        /// value = "yyyy/MM/dd"
        /// </summary>
        public const string STR_DATE_YEAR_MONTH_DAY = "yyyy/MM/dd";
        //Date Time
        /// <summary>
        /// value = "dddd"
        /// </summary>
        public const string STR_DATE_DAYOFWEEK = "dddd";
        //Date Time
        /// <summary>
        /// value = "yyyy-MM-dd dddd"
        /// </summary>
        public const string STR_DATE_YEAR_MONTH_DAY_DAYOFWEEK = "yyyy-MM-dd dddd";
        //Date Time
        /// <summary>
        /// value = "dd/MM/yyyy"
        /// </summary>
        public const string STR_DATE_DAY_MONTH_YEAR = "dd/MM/yyyy";
        //2019-05-17 用戶 (OP#28415  (新會籍) 新查數易介面)
        public const string STR_VALID_DATE_PERMANENT = "2099-12-31"; //永久

        #endregion "Date & Time 後來參照舊版View或Report加入的Formart"

        public const string STR_OK = "OK";

        //Settings
        public const string STR_RATE_FORMAT = "#,##0.######";
        public const string STR_NUM_FORMAT = "{0:#,###.####}";
        public const string STR_AMT_FORMAT = "#,##0.####";
        public const string STR_AMT_FORMAT_SMSBillion = "#,##0.########";
        public const string STR_AMT_FORMAT_SMS = "{0:#,##0.####}";
        public const string STR_AMT_FORMAT_SHORT = "#,##0.##";//short
        public const string STR_AMT_FORMAT_TWO = "#,##0.00";//two digit
        public const string STR_AMT_FORMAT_FOUR = "#,##0.0000";//four digit
        public const string STR_TWO_FORMAT = "#.##";//顯示decimal 小數點后兩位
        public static readonly string STR_AMT_FORMAT10k = string.Format("#,##0.#### {0}", Lang.global_txt10k);
        public static readonly string STR_AMT_FORMAT10k_EXT = string.Format("#,##0.#### ({0})", Lang.global_txt10k);
        public static readonly string STR_AMT_FORMAT100M = string.Format("#,##0.#### {0}", Lang.txtHundredm);
        public static readonly string STR_AMT_FORMAT10k_ONE = string.Format("#,##0.# {0}", Lang.global_txt10k);


        public static readonly string STR_PERCENT_FORMAT = string.Format("#,##0.####{0}", "\\%");
        public static readonly string STR_PERCENT_FORMAT_No_precision = string.Format("#,##0{0}", "\\%");
        public static readonly string STR_PERCENT_FORMAT_SHORT = string.Format("#,##0.##{0}", "\\%");

        #region "Amount 後來參照舊版View或Report加入的Formart"

        public const string STR_AMT_FORMAT_ONE = "#,##0.#";//one digit										
        public const string STR_AMT_ZEROFOUR_FORMAT = "0.####";//顯示decimal 小數點后4位
        public const string STR_AMT_FORMAT_THREE = "#,##0.##0";//顯示decimal 小數點后三位
        public const string STR_AMT_FORMAT_Sep_10k = "#,###";//顯示decimal 小數點后三位
        public const string STR_AMT_FORMAT_Zero = "#,##0.0###";
        public const string STR_AMT_FORMAT_NoZero = "#,###.####";
        public const string STR_AMT_FORMAT_NoZero_TWO = "#,###.####";
        public const string STR_AMT_FORMAT_SEP_ZEROFOUR = "{0:###,0.####}";
        public const string STR_AMT_FORMAT_PART = "#,##0.";
        public const string STR_AMT_FORMAT_ZEROFOUR = "#0.####";
        public const string STR_AMT_FORMAT_FOURZERO = "#,##0.0000";
        public const string STR_AMT_FORMAT_SIXZERO = "#,##0.000000";
        public const string STR_AMT_FORMAT_PART_NOPOINT = "#,##0";

        #endregion "Amount 後來參照舊版View或Report加入的Formart"

        public const string wSalt = "RollexSamLin";
        public const string wSaltStaffCard = "RollexCardCode";

        //decimal
        public const double FloatMax = 999999999999999999.9999;

        public const double FloatMin = -999999999999999999.9999;

        //int
        public const string STR_DAY_FORMAT = "N1";

        public const string STR_PRECENT_FORMAT = "N2";

        public const double IMAGERESOLUTION = 2000.0;
        public const double IMAGERESOLUTION_ACCOUNTING = 1200.0;
        /// <summary>
        /// 傳過去DetectFace的原圖大小(未取得DetectFace前的圖), 因為Wcf圖片過大會有Error
        /// </summary>
        public const double IMAGERESOLUTION_FOR_DETECTFACE = 700.0;

        /// <summary>
        /// SearchPanel最大Seq
        /// </summary>
        public const int MaxSearchPanelSeq = 50;

        public const string KEY_IS_OPERATE_NEW_DB_FLOW = "IS_OPERATE_NEW_DB_FLOW";

        /// <summary>
        /// This is default status of the passenger booking status.
        /// </summary>
        public const string PASSENGER_BOOKING_DEFAULT_STATUS = "P";

        public const int MOBILE_MAIN_COMPNO = 99;
        public const int MOBILE_DOC_MAIN_COMPNO = 95;
        public const string MOBILE_DOC_MAIN_CAGE_CODE_IN = "9500000001";

        public const string AGENT_TABLE_NAME = "mAgent";
        public const string EAGENTMD_TABLE_NAME = "eAgentMD";
        public const string AGENTMD_COMP_TABLE_NAME = "AgentMDCompInfo";
        public const string DOCUMENT_CAT_AGENT = "AGENT";
        public const string DOCUMENT_CAT_AGENTMD = "AgentMD";

        public const int NATIONALITY_LEVEL = 0;
        public const int PROVINCE_LEVEL = 1;
        public const int CITY_LEVEL = 2;
        public const int COUNTY_LEVEL = 3;

        public const string OTHER_COMP_OTHERS = "OTHER";

        public const char RECORD_SEPERATOR = '|';
    }

    public class PRIVATE_PLANE_STATUS {
        public const string COMPLETED = "C";
        public const string CANCELLED = "CL";
        public const string IN_PROGRESS = "P";
        public const string CHANGE_ORDER = "CO";
        public const string UNQUALIFIED = "UQ";
        public const string REFUNDED = "RF";
    }

    public class PASSENGER_BOOKING_STATUS {
        public const string COMPLETED = "C";
        public const string CANCELLED = "CL";
        public const string IN_PROGRESS = "P";
        public const string CHANGE_ORDER = "CO";
        public const string UNQUALIFIED = "UQ";
        public const string REFUNDED = "RF";
    }

    public class PASSENGER_TYPE {
        public const string CHECKIN_SERVICE = "CS";
        public const string PRIVATE_PLANE = "PP";
        public const string FERRY = "FERRY";
        public const string HELI = "HELI";
        public const string AIRTICKET = "AIRTICKET";
        public const string BTP = "BTP";
        public const string HOTEL = "HOTEL";
        public const string VISA = "VISA";
        public const string PICKUPSERVICE = "PICKUPSERVICE";
        public const string TOURGUIDE = "TOURGUIDE";
        public const string TRAVEL_PACKAGE = "TRAVEL_PACKAGE";
        public const string GOLFCOURSE = "GOLFCOURSE";
    }

    public class AUTH_IDENTITY {
        public const string AUTH = "AUTH";
        public const string BOSS = "BOSS";
        public const string CLIENT = "CLIENT";
        public const string FAMILY = "FAMILY";
        public const string OWNER = "OWNER";
        public const string PARTNER = "PARTNER";
        public const string STAFF = "STAFF";
        public const string WARRANTOR = "WARRANTOR";
        public const string ASSISTANT = "ASSISTANT";
        public const string MARKETNG = "MARKETNG";
        public const string DIRECTOR = "DIRECTOR";
    }

}
