using RollsMary.Data.DataContext.StaticSysContext;
using System.Collections.Generic;

namespace RollsMary.Data.Infos {
    public static class StaticSysInfo {

        private static List<GetLookUpResult> __mLookup = new List<GetLookUpResult>();
        public static List<GetLookUpResult> mLookup {
            get { return __mLookup; }
            set { __mLookup = value; }
        }

        private static List<GetRptLookUpResult> __mRptLookup = new List<GetRptLookUpResult>();
        public static List<GetRptLookUpResult> mRptLookup {
            get { return __mRptLookup; }
            set { __mRptLookup = value; }
        }

        private static List<GetCompanyResult> __mCompany = new List<GetCompanyResult>();
        public static List<GetCompanyResult> mCompany {
            get { return __mCompany; }
            set { __mCompany = value; }
        }

        private static List<GetCageByCompNoLstResult> __mCage = new List<GetCageByCompNoLstResult>();
        public static List<GetCageByCompNoLstResult> mCage {
            get { return __mCage; }
            set { __mCage = value; }
        }

        private static List<GetCurrencyResult> __mCurrency = new List<GetCurrencyResult>();
        public static List<GetCurrencyResult> mCurrency {
            get { return __mCurrency; }
            set { __mCurrency = value; }
        }

        /// <summary>
        /// 返回 sysTable 中的 (wType = 'SYS' OR 'COMP_CTRL') AND wItemCode NOT LIKE '%FILESERVER%'
        /// </summary>
        private static List<GetSysTableResult> __mSysTable = new List<GetSysTableResult>();
        public static List<GetSysTableResult> mSysTable {
            get { return __mSysTable; }
            set { __mSysTable = value; }
        }

        private static List<GetCountryCodeResult> __mCountry = new List<GetCountryCodeResult>();
        public static List<GetCountryCodeResult> mCountry {
            get { return __mCountry; }
            set { __mCountry = value; }
        }


        /// <summary>
        /// Server端取得營運是否用New Db Flow
        /// IS_OPERATE_NEW_DB_FLOW 
        /// </summary>
        public static bool wIsOperateNewDbFlow { get; set; }
    }
}
