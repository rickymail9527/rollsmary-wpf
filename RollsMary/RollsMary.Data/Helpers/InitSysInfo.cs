using RollsMary.Data.DataContext.StaticSysContext;
using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Data.Infos;

namespace RollsMary.Data.Helpers {
    public class InitSysInfo {
        private static volatile InitSysInfo instance;
        private static object syncRoot = new Object();

        private InitSysInfo() {
        }

        public static InitSysInfo Instance {
            get {
                if (instance == null) {
                    lock (syncRoot) {
                        if (instance == null)
                            instance = new InitSysInfo();
                    }
                }
                return instance;
            }
        }

        public void Init() {
            GetCompany();
            GetRptLookup();
            GetCurrency();
            GetSysTable();
            GetCountry();
        }

        #region "private function"
        private void GetCompany() {
            try {
                if (StaticSysInfo.mCompany == null || StaticSysInfo.mCompany.Count == 0) {
                    List<GetCompanyResult> _rtnList = null;
                    using (StaticSysDataContext _dc = new StaticSysDataContext()) {
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                        _rtnList = _dc.GetCompany(String.Empty, 999, 1,"").ToList();
                    }
                    StaticSysInfo.mCompany = _rtnList;
                }
            }
            catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private void GetRptLookup() {           
            try {
                if (StaticSysInfo.mRptLookup == null || StaticSysInfo.mRptLookup.Count == 0) {
                    List<GetRptLookUpResult> _rtnList = null;
                    using (StaticSysDataContext _dc = new StaticSysDataContext()) {
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                        _rtnList = _dc.GetRptLookUp(String.Empty, String.Empty, String.Empty).ToList();
                    }
                    StaticSysInfo.mRptLookup = _rtnList;
                }
            }
            catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private void GetCurrency() {            
            try {
                if (StaticSysInfo.mCurrency == null || StaticSysInfo.mCurrency.Count == 0) {
                    List<GetCurrencyResult> _rtnList = null;
                    using (StaticSysDataContext _dc = new StaticSysDataContext()) {
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                        _rtnList = _dc.GetCurrency(String.Empty).ToList();
                    }
                    StaticSysInfo.mCurrency = _rtnList;
                }
            }
            catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private void GetSysTable() {            
            try {
                if (StaticSysInfo.mSysTable == null || StaticSysInfo.mSysTable.Count == 0) {
                    List<GetSysTableResult> _rtnList = null;
                    using (StaticSysDataContext _dc = new StaticSysDataContext()) {
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                        _rtnList = _dc.GetSysTable().ToList();
                    }
                    StaticSysInfo.mSysTable = _rtnList;
                }
            }
            catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private void GetCountry() {
            try {
                if (StaticSysInfo.mCountry == null || StaticSysInfo.mCountry.Count == 0) {
                    List<GetCountryCodeResult> _rtnList = null;
                    using (StaticSysDataContext _dc = new StaticSysDataContext()) {
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                        _rtnList = _dc.GetCountryCode().ToList();
                    }
                    StaticSysInfo.mCountry = _rtnList;
                }
            }
            catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion "private function"
    }
}
