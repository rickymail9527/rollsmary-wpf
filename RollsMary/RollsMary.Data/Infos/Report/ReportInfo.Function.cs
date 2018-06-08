using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Data.RequestModels.Report;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos {

    public partial class ReportInfo {

        #region "Report Menu Function"

        public List<GetParamListResult> GetParamList(GetParamListRt pRt, ref string pMsg) {
            List<GetParamListResult> _rtnList = new List<GetParamListResult>();
            try {
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                    _rtnList = _spDbCtx.GetParamList(pRt.pFunctionCd, ref pMsg).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetParamList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetReportListResult> GetReportList(GetReportListRt pRt, ref string pMsg) {
            List<GetReportListResult> _rtnList = new List<GetReportListResult>();
            List<GetReportList_OfflineResult> _rtnList_Offline = new List<GetReportList_OfflineResult>();
            try {
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                    if (!pRt.bIsOffline) {
                        _rtnList = _spDbCtx.GetReportList(pRt.bUsrId, ref pMsg).ToList();
                    } else {
                        _rtnList_Offline = _spDbCtx.GetReportList_Offline(pRt.bUsrId, ref pMsg).ToList();
                        _rtnList = _rtnList_Offline.Select(q => q.CastWithPropertyNames<GetReportListResult>()).ToList();
                    }

                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetReportList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetReportGrpListResult> GetReportGrpList(GetReportListRt pRt, ref string pMsg) {
            List<GetReportGrpListResult> _rtnList = new List<GetReportGrpListResult>();
            try {
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                    _rtnList = _spDbCtx.GetReportGrpList(pRt.bUsrId, ref pMsg).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetReportGrpList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion "Report Menu Function"

        #region "Common Functions"

        public List<GetRptLookUpResult> GetRptLookUpList(string pUserLineGrp, string pType, string pCode, string pActive) {
            try {
                //去掉|| pUserLineGrp.Equals(String.Empty)，因為發現Report pUserLineGrp傳''過來，跟舊系統不一致。e.g.  select * From mLookUp where wType = 'LineGrpName' 
                List<GetRptLookUpResult> _return = StaticSysInfo.mRptLookup.Where(p => ((p.wUserLineGrp ?? String.Empty) == pUserLineGrp)
                    && ((p.wType ?? String.Empty) == pType || pType.Equals(String.Empty)) && ((p.wCode ?? String.Empty) == pCode || pCode.Equals(String.Empty))
                    && (p.wActive.ToString().Equals(pActive) || pActive.Equals(String.Empty))).ToList();
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        #region mCurrency

        public List<GetCurrencyResult> GetCurrencyList(string pCurrCode) {
            try {
                List<GetCurrencyResult> _return = StaticSysInfo.mCurrency.Where(p => ((p.wCurrCode ?? String.Empty) == pCurrCode || pCurrCode.Equals(String.Empty))).ToList();
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public string GetCurrencyCName(string pCurrCode) {
            var list = this.GetCurrencyList(pCurrCode);
            return list.Count > 0 ? list.First().wCName : string.Empty;
        }

        public string GetCurrencyCode(string pLocation) {
            try {
                string _return = string.Empty;
                var _comp = StaticSysInfo.mCompany.FirstOrDefault(p => p.wLocation.Equals(pLocation));
                if (_comp != null) _return = _comp.wCurrCode;
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        #endregion mCurrency

        #region "CageName"

        public string[] GetArrayCage(string pLocation, string pLocationGrp, string pCages, StatusType pStatusType = StatusType.A, string pLang = "zh-TW") {
            try {
                string _status = pStatusType.ToString();
                string _allStatus = StatusType.ALL.ToString();
                string[] _return = null;
                List<GetRptCompNameByLangResult> _companies = GetRptCompNameByLang(pLang);

                if (pCages.IndexOf(',') >= 0) {

                    string[] _cageCodeInAry = pCages.Split(',');
                    int _length = _cageCodeInAry.Length;
                    if (_companies.Any(q => _cageCodeInAry.Contains(q.wCageCodeIn) || _length == 0)) {
                        _return = _companies.Where(q => (_cageCodeInAry.Contains(q.wCageCodeIn) || _length == 0) && (pLocation == "" || q.wLocation == pLocation)
                            && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp)).Select(q => q.wCageName).ToArray<string>();
                    }
                } else {
                    if (string.IsNullOrEmpty(pCages)) {
                        _return = null;
                    } else {
                        //int _wCompNo;
                        //int.TryParse(pCompanies, out _wCompNo);

                        if (_companies.Any(q => (q.wStatus.ToString().Equals(_status) || _status.Equals(_allStatus)) && (q.wCageCodeIn == pCages || pCages == "")
                              && (pLocation == "" || q.wLocation == pLocation) && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp))) {
                            _return = _companies.Where(q => (q.wStatus.ToString().Equals(_status) || _status.Equals(_allStatus))
                                && (q.wCageCodeIn == pCages || pCages == "") && (pLocation == "" || q.wLocation == pLocation) && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp))
                                .Select(q => q.wCageName).ToArray<string>();
                        }


                    }
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }

        }

        public string GetRptFnCagesStrResult(string pLocation, string pLocationGrp, string pCages, StatusType pStatusType = StatusType.A, string pLangCode = "zh-TW") {
            try {
                string _return = String.Empty;
                string[] _arryCage = GetArrayCage(pLocation, pLocationGrp, pCages, pStatusType, pLangCode);
                if (_arryCage != null && _arryCage.Length > 0)
                    _return = String.Join(",", _arryCage);

                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public string GetRptFnCagesStrByLang(string pLocation, string pLocationGrp, string pCages, string pLangCode = "zh-TW") {
            try {
                string _return = String.Empty;
                string[] _arryCage = GetArrayCage(pLocation, pLocationGrp, pCages, StatusType.A, pLangCode);
                if (_arryCage != null && _arryCage.Length > 0)
                    _return = String.Join(",", _arryCage);

                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public string GetRptFnCagesStr(string pLocation, string pLocationGrp, string pCageCodeIn, StatusType pStatusType = StatusType.A) {
            return GetRptFnCagesStrResult(pLocation, pLocationGrp, pCageCodeIn, pStatusType);
        }
        public string GetRptFnCaggeStrForAll(string pLocation, string pLocationGrp, string pCageCodeIn, string pLangCode = "zh-TW") {
            return GetRptFnCagesStrResult(pLocation, pLocationGrp, pCageCodeIn, StatusType.ALL, pLangCode);
        }
        public string GetRptFnCageStrByCageCodeInByLang(string pLocation, string pLocationGrp, string pCageCodeIn, string pLangCode = "zh-TW") {
            return GetRptFnCagesStrResult(pLocation, pLocationGrp, pCageCodeIn, StatusType.A, pLangCode);
        }


        #endregion

        #region "CompanyName"

        public string GetRptFnCompaniesStr(string pLocation, string pLocationGrp, int pCompNo, StatusType pStatusType = StatusType.A) {
            return GetRptFnCompaniesStr(pLocation, pLocationGrp, pCompNo.ToString(), pStatusType);
        }

        public string GetRptFnCompaniesStrForAll(string pLocation, string pLocationGrp, int pCompNo, string pLangCode = "zh-TW") {
            return GetRptFnCompaniesStr(pLocation, pLocationGrp, pCompNo.ToString(), StatusType.ALL, pLangCode);
        }
        public string GetRptFnCompaniesStrByCompNoByLang(string pLocation, string pLocationGrp, int pCompNo, string pLangCode = "zh-TW") {
            return GetRptFnCompaniesStr(pLocation, pLocationGrp, pCompNo.ToString(), StatusType.A, pLangCode);
        }
        /// <summary>
        /// Main(More then two compNo for param)
        /// </summary>
        public string GetRptFnCompaniesStr(string pLocation, string pLocationGrp, string pCompanies, StatusType pStatusType = StatusType.A, string pLangCode = "zh-TW") {
            try {
                string _return = String.Empty;
                string[] _arryComp = GetArrayCompanys(pLocation, pLocationGrp, pCompanies, pStatusType, pLangCode);
                if (_arryComp != null && _arryComp.Length > 0)
                    _return = String.Join(",", _arryComp);

                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public string GetRptFnCompaniesStrByLang(string pLocation, string pLocationGrp, string pCompanies, string pLangCode = "zh-TW") {
            try {
                string _return = String.Empty;
                string[] _arryComp = GetArrayCompanys(pLocation, pLocationGrp, pCompanies, StatusType.A, pLangCode);
                if (_arryComp != null && _arryComp.Length > 0)
                    _return = String.Join(",", _arryComp);

                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public string[] GetArrayCompanys(string pLocation, string pLocationGrp, string pCompanies, StatusType pStatusType = StatusType.A, string pLang = "zh-TW") {
            try {
                string _status = pStatusType.ToString();
                string _allStatus = StatusType.ALL.ToString();
                string[] _return = null;
                List<GetRptCompNameByLangResult> _companies = GetRptCompNameByLang(pLang);

                if (pCompanies.IndexOf(',') >= 0) {
                    int?[] _compNoAry = StringArrayToIntArray(pCompanies.Split(','));
                    int _length = _compNoAry.Length;
                    if (_companies.Any(q => _compNoAry.Contains(q.wCompNo) || _length == 0)) {
                        _return = _companies.Where(q => (_compNoAry.Contains(q.wCompNo) || _length == 0) && (pLocation == "" || q.wLocation == pLocation)
                            && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp)).Select(q => q.wName).Distinct().ToArray<string>();
                    }
                    /*
                    if (pLang == "en-GB") {
                        if (StaticSysInfo.mCompany.Any(q => _compNoAry.Contains(q.wCompNo) || _length == 0)) {
                            _return = StaticSysInfo.mCompany.Where(q => (_compNoAry.Contains(q.wCompNo) || _length == 0) && (pLocation == "" || q.wLocation == pLocation)
                                && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp)).Select(q => q.wEName).ToArray<string>();
                        }
                    } else {
                        if (StaticSysInfo.mCompany.Any(q => _compNoAry.Contains(q.wCompNo) || _length == 0)) {
                            _return = StaticSysInfo.mCompany.Where(q => (_compNoAry.Contains(q.wCompNo) || _length == 0) && (pLocation == "" || q.wLocation == pLocation)
                                && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp)).Select(q => q.wCName).ToArray<string>();
                        }
                    }
                    */
                } else {
                    if (string.IsNullOrEmpty(pCompanies)) {
                        _return = null;
                    } else {
                        int _wCompNo;
                        int.TryParse(pCompanies, out _wCompNo);
                        if (_companies.Any(q => (q.wStatus.ToString().Equals(_status) || _status.Equals(_allStatus)) && (q.wCompNo == _wCompNo || _wCompNo == 0)
                              && (pLocation == "" || q.wLocation == pLocation) && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp))) {
                            _return = _companies.Where(q => (q.wStatus.ToString().Equals(_status) || _status.Equals(_allStatus))
                                && (q.wCompNo == _wCompNo || _wCompNo == 0) && (pLocation == "" || q.wLocation == pLocation) && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp))
                                .Select(q => q.wName).Distinct().ToArray<string>();
                        }
                        /*
                        if (pLang == "en-GB") {
                            if (StaticSysInfo.mCompany.Any(q => (q.wStatus.ToString().Equals(_status) || _status.Equals(_allStatus)) && (q.wCompNo == _wCompNo || _wCompNo == 0)
                                                            && (pLocation == "" || q.wLocation == pLocation) && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp))) {
                                _return = StaticSysInfo.mCompany.Where(q => (q.wStatus.ToString().Equals(_status) || _status.Equals(_allStatus))
                                    && (q.wCompNo == _wCompNo || _wCompNo == 0) && (pLocation == "" || q.wLocation == pLocation) && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp))
                                    .Select(q => q.wEName).ToArray<string>();
                            }
                        } else {
                            if (StaticSysInfo.mCompany.Any(q => (q.wStatus.ToString().Equals(_status) || _status.Equals(_allStatus)) && (q.wCompNo == _wCompNo || _wCompNo == 0)
                                && (pLocation == "" || q.wLocation == pLocation) && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp))) {
                                _return = StaticSysInfo.mCompany.Where(q => (q.wStatus.ToString().Equals(_status) || _status.Equals(_allStatus))
                                    && (q.wCompNo == _wCompNo || _wCompNo == 0) && (pLocation == "" || q.wLocation == pLocation) && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp))
                                    .Select(q => q.wCName).ToArray<string>();
                            }
                        }
                        */
                    }
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public string GetAllCompanyName() {
            try {
                return string.Join(",", StaticSysInfo.mCompany.Select(q => q.wCName).AsEnumerable());
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        #endregion "CompanyName"

        public List<GetCompanyResult> GetRptCompanyList(int? pCompNo, string pLocationGrp, string pStatus) {
            try {
                List<GetCompanyResult> _return = StaticSysInfo.mCompany.Where(p => (p.wCompNo == pCompNo || (pCompNo ?? 0) == 0)
                    && ((p.wLocationGrp ?? String.Empty) == pLocationGrp || pLocationGrp.Equals(String.Empty)) && (p.wStatus.ToString() == pStatus || pStatus.Equals(String.Empty))).ToList();

                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompanyResult> GetRptCompanyList(int? pCompNo) {
            return GetRptCompanyList(pCompNo, String.Empty, String.Empty);
        }

        public GetCompanyResult GetCompany(int? pCompNo) {
            return GetRptCompanyList(pCompNo).FirstOrDefault();

        }

        public List<GetCageByCompNoLstResult> GetRptCageList(int? pCompNo, string pCageCodeIn, string pStatus) {
            try {
                List<GetCageByCompNoLstResult> _return = StaticSysInfo.mCage.Where(p => (p.wCompNo == pCompNo || (pCompNo ?? 0) == 0)
                    && ((p.wCageCodeIn ?? String.Empty) == pCageCodeIn || pCageCodeIn.Equals(String.Empty)) && (p.wStatus.ToString() == pStatus || pStatus.Equals(String.Empty))).ToList();

                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        #region mSysTable

        public List<GetSysTableResult> GetRptSysTable(string pItemCode, string pTypes) {
            try {
                string[] _itemArray = pItemCode.Split(";".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                List<GetSysTableResult> _return = StaticSysInfo.mSysTable.Where(p => (_itemArray.Contains((p.wItemCode ?? String.Empty)) || pItemCode.Equals(String.Empty))
                    && (p.wType == pTypes || pTypes.Equals(String.Empty))).ToList();
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public GetSysTableResult GetRptSysTableFirst(string pItemCode) {
            return GetRptSysTable(pItemCode, String.Empty).FirstOrDefault();
        }

        public string GetSysValueByItemCode(string pItemCode) {
            string _value = String.Empty;
            if (string.IsNullOrEmpty(pItemCode) == false) {
                var systable = GetRptSysTableFirst(pItemCode);
                if (systable != null) {
                    _value = systable.wValue;
                }
            }
            return _value;
        }

        #endregion mSysTable

        #region mAgent

        public List<GetRptAgentResult> GetRptAgentList(string pAgentCodeIn, string pLineGrp) {
            return GetRptAgentList(pAgentCodeIn, pLineGrp, string.Empty);
        }

        public List<GetRptAgentResult> GetRptAgentList(string pAgentCodeIn, string pLineGrp, string pType) {
            try {
                List<GetRptAgentResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptAgent(pAgentCodeIn, pLineGrp, pType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAgentResult> GetAgentByCodeIn(string pAgentCodeIn) {
            return this.GetRptAgentList(pAgentCodeIn, "");
        }

        #endregion mAgent

        #endregion "Common Functions"

        /// <summary>
        /// 未實現,pCompanies可以多個, e.g. 10,20
        /// select wTitle from mLookUp where   wType = 'COUNTRY' AND wCode IN(select wLocation from mCompany  WHERE wCompNo IN(10,20))
        /// </summary>
        /// <param name="pCompanies"></param>
        /// <returns></returns>
        public string GetRptFnLocationName(string pCompanies) {
            //要編寫一個sp: spq.GetRptFnLocationName(pCompanies,Ref pLocationName)
            return "星際..";
        }

        /// <summary>
        /// 完成
        /// </summary>
        public string GetRptFnLocationGrpCName(string pLocationGrp) {
            // _locationGrpCName = __wcf.GetVwCountry().Where(w => w.wLocationGrp == pLocationGrp).Select(s => s.wTitle).FirstOrDefault() ?? "";
            string _locationGrpCName = null;
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                _locationGrpCName = _spDbCtx.GetCountryList().Where(w => w.wLocationGrp == pLocationGrp).Select(s => s.wTitle).FirstOrDefault() ?? "";
                _spDbCtx.GetRptFnLocationGrpCName(pLocationGrp, ref _locationGrpCName);
            }
            if (string.IsNullOrEmpty(pLocationGrp)) {
                _locationGrpCName = Lang.txtAll;
            }
            return _locationGrpCName;
        }

        /// <summary>
        /// 完成
        /// </summary>
        /// <param name="?"></param>
        /// <returns></returns>
        public string GetRptFnAgentCName(string pAgentCodeIn) {
            GetRptAgentResult ag = GetAgentByCodeIn(pAgentCodeIn).Where(q => q.wAgentCodeIn == pAgentCodeIn).FirstOrDefault();
            string pAgentCName = ag.wAgentCode_Display + "" + ag.wCName;
            /* --cancel 2015年7月28日15:34:51
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                _spDbCtx.GetRptFnAgentCName(pAgentCodeIn, ref pAgentCName);
            }
             */
            return pAgentCName;
        }



        public int GetMainCompNo(int? pLocationCompNo, string pLocationGrp) {
            try {
                int _mainCompNo = 0;
                int? _getMainCompNo = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _db.GetMainCompNo(pLocationCompNo, pLocationGrp, ref _getMainCompNo);
                }
                _mainCompNo = _getMainCompNo.Value;
                return _mainCompNo;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        private XElement ConvertCompNoStrLstToXml(string pCompanies) {
            try {
                List<ReportCompNoLstModel> _compNoLst = new List<ReportCompNoLstModel>();
                if (!string.IsNullOrWhiteSpace(pCompanies))
                    pCompanies.Split(',').Distinct().ToList().ForEach(m => _compNoLst.Add(new ReportCompNoLstModel { wCompNo = Int32.Parse(m) }));
                XElement pXML = null;
                string _pXMLStr = Transform.ToXML<ReportCompNoLstModel>(_compNoLst).InnerXml;
                pXML = XElement.Parse(_pXMLStr);

                return pXML;
            } catch (Exception) {
                throw;
            }

        }

        private XElement ConvertCageStrLstToXml(string pCageCodeIn) {
            try {
                List<ReportCageLstModel> _cageLst = new List<ReportCageLstModel>();
                if (!string.IsNullOrWhiteSpace(pCageCodeIn))
                    pCageCodeIn.Split(',').Distinct().ToList().ForEach(m => _cageLst.Add(new ReportCageLstModel { wCageCodeIn = m }));
                XElement pXML = null;
                string _pXMLStr = Transform.ToXML<ReportCageLstModel>(_cageLst).InnerXml;
                pXML = XElement.Parse(_pXMLStr);

                return pXML;
            } catch (Exception) {
                throw;
            }

        }

        private int?[] StringArrayToIntArray(string[] str) {
            int?[] _rtn = new int?[str.Length];
            for (int i = 0; i < str.Length; i++) {
                _rtn[i] = Convert.ToInt32(str[i]);
            }
            return _rtn;
        }

    }
}