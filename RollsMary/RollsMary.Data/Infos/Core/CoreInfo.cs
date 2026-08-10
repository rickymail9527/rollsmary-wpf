using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.CoreContext;
using RollsMary.Data.DataContext.CRMDataContext;
using RollsMary.Data.RequestModels.Core;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.DirectoryServices;
using System.DirectoryServices.AccountManagement;
using System.Linq;
using System.Text;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Core {

    public class CoreInfo {
        private string connectionString = Properties.Settings.Default.RollsMaryConnectionString;
        private string __connectionStringCRM = Properties.Settings.Default.CRMConnectionString;
        private string SUNERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        private string SUNERPRptConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPRptConnectionString;

        public string HealthCheck() {
            try {
                if (AcsUtils.GetWebConfigValue("DisableIIS").ToUpper() == "Y") {
                    return "UNDER_MAINTENANCE";
                }

                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {

                }
                return "SUCCESS";

            } catch (System.Exception _ex) {
                return "CANNOT_CONNECT_DB";
            }
        }

        public List<GetVersionResult> GetVersion(GetVersionRt pRt, ref string pMsg) {
            List<GetVersionResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetVersion(pRt.pType, pRt.pVersion).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoleFunctionListResult> GetRoleFunctionList(GetRoleFunctionListRt pRt, ref string pMsg) {
            List<GetRoleFunctionListResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetRoleFunctionList(pRt.pUsrId, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoleFunctionList_OfflineResult> GetRoleFunctionList_Offline(GetRoleFunctionListRt pRt, ref string pMsg) {
            List<GetRoleFunctionList_OfflineResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetRoleFunctionList_Offline(pRt.pUsrId, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetFunctionSortResult> GetFunctionSort(GetFunctionSortRt pRt, ref string pMsg) {
            List<GetFunctionSortResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetFunctionSort(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetLoginInfoResult GetLoginInfo(GetLoginInfoRt pRt, ref string pMsg) {
            GetLoginInfoResult _rtn = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtn = _dc.GetLoginInfo(pRt.wCompMainNo, pRt.wCageMainCodeIn, pRt.wCompNo, pRt.wCageCodeIn, pRt.wLineGrp, pRt.wAdj_Date, pRt.wAdj_Shift, pRt.wUsrRid).FirstOrDefault();
                }

                if (!string.IsNullOrEmpty(_rtn.wActionCode)) {
                    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Share.Resources.Lang.wSalt;
                    _rtn.wActionCode = _symCrpt.Decrypt(_rtn.wActionCode);
                }

                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetLoginInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrResult> GetUsr(GetUserRt pRt, ref string pMsg) {
            var _rtn = new List<GetUsrResult>();
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.GetUsr(pRt.pUsrID, pRt.pLineGrp, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetLookUpResult> GetLookUp(ref string pMsg) {
            List<GetLookUpResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetLookUp().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetLookUp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCiscoStatusByGuidResult> GetCiscoStatus(GetCiscoStatusRt pRt, ref string pMsg) {
            List<GetCiscoStatusByGuidResult> _rtnList = new List<GetCiscoStatusByGuidResult>();
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetCiscoStatusByGuidResult> _dataList = _dc.GetCiscoStatusByGuid(pRt.pInGuid, pRt.pOutGuid).OrderByDescending(obd => obd.wUpdDt).ToList();

                    //Filter datetime here because data size of guid related data size is very much smaller than total size of ePushData and this query need to be very fast                   
                    foreach (GetCiscoStatusByGuidResult _r in _dataList) {
                        string[] _valueArr = _r.wValue.Split('|');
                        if (_valueArr.Length >= 7) {
                            try {
                                DateTime _statusDateTime;
                                DateTime.TryParseExact(_valueArr[6], ConstantString.STR_DATETIME, null, System.Globalization.DateTimeStyles.None, out _statusDateTime);

                                if (!string.IsNullOrEmpty(pRt.pInGuid)) {
                                    if (_r.wKey == pRt.pInGuid && (_statusDateTime > pRt.pInDateTime || pRt.pInDateTime == null)) {
                                        _rtnList.Add(_r);
                                    }
                                }

                                if (!string.IsNullOrEmpty(pRt.pOutGuid)) {
                                    if (_r.wKey == pRt.pOutGuid && (_statusDateTime > pRt.pOutDateTime || pRt.pOutDateTime == null)) {
                                        _rtnList.Add(_r);
                                    }
                                }

                                if (!string.IsNullOrEmpty(pRt.pAppGuid)) {
                                    if (_r.wKey == pRt.pAppGuid && (_statusDateTime > pRt.pAppDateTime || pRt.pAppDateTime == null)) {
                                        _rtnList.Add(_r);
                                    }
                                }
                            } catch (Exception ex) {
                                pMsg = ex.Message;
                            }
                        }
                    }
                }

                pMsg = "OK";
                return _rtnList.OrderBy(ob => ob.wUpdDt).ToList();
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetLevelSetResult> GetLevelSet(GetLevelSetLstRt pRt, ref string pMsg) {
            List<GetLevelSetResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetLevelSet(pRt.wAgentLevel, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetLevelSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompShiftResult> GetCompShiftList(GetCompShiftListRt pRt, ref string pMsg) {
            List<GetCompShiftResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompShift(pRt.pCompNo, pRt.pCageCodeIn, pRt.pPeriodCodeIn, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //public List<GetPlaceShiftResult> GetPlaceShiftList(GetPlaceShiftListRt pRt, ref string pMsg) {
        //    List<GetPlaceShiftResult> _rtnList = null;
        //    try {
        //        using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _rtnList = _dc.GetPlaceShift(pRt.pCompNo, pRt.bCageCodeIn, pRt.bPageSize, pRt.bPageNum).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public GetAgentByCodeInResult GetAgentByCodeIn(RollsMary.Data.RequestModels.GetAgentByCodeInRt pRt) {
            GetAgentByCodeInResult _return = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _return = _dc.GetAgentByCodeIn(pRt.pAgentCodeIn).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentByCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _return;
        }

        public List<GetAgentByTelNoResult> GetAgentByTelNo(GetAgentByTelNoRt pRt) {
            List<GetAgentByTelNoResult> _return = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _return = _dc.GetAgentByTelNo(pRt.pTelNo, pRt.pCountryCode).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentByTelNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _return;
        }

        public void SetQNData(SetQNDataRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pQNDataList).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetQNData(pXML, 'I', pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetQNData", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetDeviceIdentityMapping(SetDeviceIdentityMappingRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pDataList).InnerXml;
                    long? _pReturnRID = 0;

                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetDeviceIdentityMapping(pXML, 'I', pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _pReturnRID);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetDeviceIdentityMapping", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public SetSwitchCompShiftResult SetSwitchCompShift(SetSwitchCompShiftRt pRt, ref string pMsg) {
            SetSwitchCompShiftResult _rtn = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.SetSwitchCompShift(pRt.pCompMainNo, pRt.pCompNo, pRt.pCageCodeIn, pRt.pLineGrp, pRt.pUpdBy).FirstOrDefault();
                }
                pMsg = Share.Global.Constants.ConstantString.STR_OK;
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompShift_ByCompNoResult> GetCompShift_ByCompNoList(GetCompShift_ByCompNoRt pRt, ref string pMsg) {
            List<GetCompShift_ByCompNoResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompShift_ByCompNo(pRt.pCompNo, pRt.pCageCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompany_UserControlResult> GetCompany_UserControl(ref string pMsg) {
            List<GetCompany_UserControlResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetCompany_UserControl().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetCompany_UserControl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public ProcessLoginResult ProcessLogin(UserLoginRt pRt, ref string pMsg) {
            List<ProcessLoginResult> _rtnList = null;
            int? _rtn = -1;

            if (pRt.pDomain.ToLower() == "suncity-group") {
                string _scEmployeeID = string.Empty;
                if (GetSuncityGrpEmployeeID(pRt.pUser, ref _scEmployeeID)) {
                    pRt.pUser = _scEmployeeID;
                }
            }

            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.ProcessLogin(pRt.pUser, AcsUtils.SHA1(pRt.pPassword), pRt.pCompNo, pRt.pDomain, /*pRt.pDomainGuid,*/ ref _rtn, ref pMsg).ToList();
                }
                if (_rtn == 0) {
                    pMsg = "OK";
                }
                return _rtnList.FirstOrDefault();
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCurrencyResult> GetCurrency(GetCurrencyRt pRt, ref string pMsg) {
            List<GetCurrencyResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetCurrency(pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetChipResult> GetChip(GetChipListRt pRt, ref string pMsg) {
            List<GetChipResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetChip(pRt.pCompNo, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCurrListResult> GetCurrList(GetCurrListRt pRt, ref string pMsg) {
            List<GetCurrListResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    //pRt.pToCurrCode = (string.IsNullOrEmpty(pRt.pToCurrCode)) ? "HKD" : (pRt.pToCurrCode == "*") ? "" : pRt.pToCurrCode;
                    _rtnList = _dc.GetCurrList(pRt.pCurrCode, pRt.pToCurrCode, pRt.pYearMth, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCurrListToCurrResult> GetCurrListToCurr(GetCurrListRt pRt, ref string pMsg) {
            List<GetCurrListToCurrResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    //pRt.pToCurrCode = (string.IsNullOrEmpty(pRt.pToCurrCode)) ? "HKD" : (pRt.pToCurrCode == "*") ? "" : pRt.pToCurrCode;
                    _rtnList = _dc.GetCurrListToCurr(pRt.pCurrCode, pRt.pToCurrCode, pRt.pYearMth, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDeviceIdentityMappingResult> GetDeviceIdentityMapping(GetDeviceIdentityMappingRt pRt, ref string pMsg) {
            List<GetDeviceIdentityMappingResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetDeviceIdentityMapping(pRt.pDeviceID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string GetLineGrp(string gbUserId, string gbFromIPadUserId) {
            string _lineGrp = "";
            using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                _dc.GetLineGrp(gbUserId, ref _lineGrp);
            }
            return _lineGrp;
        }

        public List<GetCountryListResult> GetCountryList(ref string pMsg) {
            List<GetCountryListResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetCountryList().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCountryCodeResult> GetCountryCode(RollsMary.Data.RequestModels.OnlyBaseRt pRt, ref string pMsg) {
            List<GetCountryCodeResult> _rtn = new List<GetCountryCodeResult>();
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtn = _dc.GetCountryCode().ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetSysTableResult> GetSysTable(ref string pMsg) {
            List<GetSysTableResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetSysTable().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetSysTable", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSysTableTypeResult> GetSysTableType(ref string pMsg) {
            List<GetSysTableTypeResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetSysTableType().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetSysTableType", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetFileServerInfoResult> GetFileServerInfo(ref string pMsg) {
            List<GetFileServerInfoResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetFileServerInfo().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetFileServerInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoleList_ByCompNoResult> GetRoleList_ByCompNo(GetRoleList_ByCompNoRt pRt, ref string pMsg) {
            List<GetRoleList_ByCompNoResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetRoleList_ByCompNo(pRt.pCompNo, pRt.pLineGrp, pRt.bCageCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetRoleList_ByCompNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTranLogTableResult> GetTranLogTableList(ref string pMsg) {
            List<GetTranLogTableResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetTranLogTable().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetUsr_ByRowIDResult GetUsr_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetUsr_ByRowIDResult _rtn = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetUsr_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetManilaCompRollComboResult> GetManilaCompRollCombo(GetManilaCompRollComboRt pRt, ref string pMsg) {
            List<GetManilaCompRollComboResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetManilaCompRollCombo(pRt.pCompNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetUsr(SetUsrRt pRt, ref int? pErrCode, ref string pMsg, ref string pActionCode, ref bool pIsGenActionCode) {
            long? _rtnRowId = -1;
            try {
                foreach (var user in pRt.pUsrData) {
                    if (!string.IsNullOrWhiteSpace(user.wPass) && !pRt.pUpdateUser) {
                        user.wPass = AcsUtils.SHA1(user.wPass);
                    }
                    if (string.IsNullOrEmpty(user.wActionCode)) {
                        var actionIndo = GenActionCode();
                        pActionCode = actionIndo[0];
                        user.wActionCode = actionIndo[1];
                        pIsGenActionCode = true;
                    }
                }

                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetUsr_ByRowIDResult>(pRt.pUsrData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetUsr(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void WriteApiLog_Core(WriteApiLog_CoreRt pRt, ref int? pErrCode, ref string pMsg) {
            try {

                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.WriteApiLog(pRt.pCompNo, pRt.pApiName, pRt.pQueryStr, pRt.pPostData, pRt.pTranType, pRt.pSrc,
                                    pRt.pResponse, 0, pRt.pReferRID, pRt.pStatus, pRt.pActionDt, pRt.pType, ref pErrCode, ref pMsg);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("WriteApiLog_Core", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private string[] GenActionCode() {
            try {
                // Generate Action Code
                bool _cont = true;
                byte[] _rndByte = new byte[3];
                int _rndInt;
                int _genCount = 0;
                string _actionCode = "";
                Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);
                string _encrptActionCode = "";
                GetActionCodeCountForGenRt _rt = new GetActionCodeCountForGenRt();
                while (_cont) {
                    _rndByte[0] = Convert.ToByte(_rnd1.Next(97, 122));
                    _rndByte[1] = Convert.ToByte(_rnd1.Next(97, 122));
                    _rndByte[2] = Convert.ToByte(_rnd1.Next(97, 122));
                    _rndInt = _rnd1.Next(1, 99);
                    // Convert the new byte[] into a char[] and then into a string.
                    Encoding utf8 = Encoding.UTF8;
                    char[] utf8Chars = new char[utf8.GetCharCount(_rndByte, 0, _rndByte.Length)];
                    utf8.GetChars(_rndByte, 0, _rndByte.Length, utf8Chars, 0);
                    // Action Code
                    _actionCode = String.Format("{0}{1}{2}{3}", utf8Chars[0].ToString(), utf8Chars[1].ToString(), utf8Chars[2].ToString(), _rndInt.ToString());
                    _genCount = _genCount + 1;
                    // Check Existed
                    //SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.sh);
                    //_symCrpt.Salt = Lang.wSalt;
                    //_encrptActionCode = _symCrpt.Encrypt(_actionCode);
                    //if (GetMUsr().Where(q => q.wActionCode == _encrptActionCode).Count() == 0 || _genCount == 10) {
                    //if (GetMUsrLog().Where(q => q.wActionCode == _encrptActionCode).Count() == 0 || _genCount == 10) {
                    //    _cont = false;
                    //}
                    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Lang.wSalt;
                    _encrptActionCode = _symCrpt.Encrypt(_actionCode);
                    _rt.pActionCode = _encrptActionCode;
                    string msg = string.Empty;
                    _cont = CheckActionCodeExist(_rt, ref msg);
                }
                return new string[] { _actionCode, _encrptActionCode };
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool CheckActionCodeExist(GetActionCodeCountForGenRt pRt, ref string pMsg) {
            int? _count = -1;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.GetActionCodeCountForGen(pRt.pActionCode, ref _count);
                }
                pMsg = "OK";
                return _count != 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentLstResult> GetDocumentLst(GetDocumentLstRt pRt, ref string pMsg) {
            List<GetDocumentLstResult> _rtn = new List<GetDocumentLstResult>();
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetDocumentLst(pRt.pCompNo, 1, Int32.MaxValue).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDocumentLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetRollComboResult> GetRollCombo(GetRollComboRt pRt, ref string pMsg) {
            List<GetRollComboResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetRollCombo(pRt.pCompNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDepositByRefNoResult> GetDepositByRefNo(GetDepositByRefNoRt pRt, ref string pMsg) {
            List<GetDepositByRefNoResult> _rtn = new List<GetDepositByRefNoResult>();
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetDepositByRefNo(pRt.pUserLineGrp, pRt.pRefNo, pRt.pType).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDepositByRefNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetCreditControlAppointmentNoticeResult> GetCreditControlAppointmentNotice(ref string pMsg) {
            List<GetCreditControlAppointmentNoticeResult> _rtn = new List<GetCreditControlAppointmentNoticeResult>();
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtn = _dc.GetCreditControlAppointmentNotice().ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCreditControlAppointmentNotice", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetIOURefNoResult> GetIOURefNo(GetIOURefNoRt pRt, ref string pMsg, ref string pType) {
            List<GetIOURefNoResult> _rtn = new List<GetIOURefNoResult>();
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetIOURefNo(pRt.bUserLineGrp, pRt.pRefNo, ref pType).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOURefNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetCRMBookingByBookingRefNoResult> GetCRMBookingByBookingRefNo(GetCRMBookingByBookingRefNoRt rt, ref string pMsg) {
            List<GetCRMBookingByBookingRefNoResult> _rtn = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    List<GetCRMBookingByBookingRefNoResult> _lst = new List<GetCRMBookingByBookingRefNoResult>();
                    _rtn = _dc.GetCRMBookingByBookingRefNo(rt.pBookingRefNo).ToList();
                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMBookingForRefNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerCountTelebetTranResult> GetCustomerCountTelebetTran(GetCustomerCountTelebetTranRt pRt, ref string pMsg) {
            List<GetCustomerCountTelebetTranResult> _rtn = new List<GetCustomerCountTelebetTranResult>();
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCustomerCountTelebetTran(pRt.pCompNo, pRt.pOperateType).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerCountTelebetTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetTelebetV2TranCountResult> GetTelebetV2TranCount(GetTelebetV2TranCountRt pRt, ref string pMsg) {
            List<GetTelebetV2TranCountResult> _rtn = new List<GetTelebetV2TranCountResult>();
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetTelebetV2TranCount(pRt.pCompNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetV2TranCount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetDepartmentResult> GetDepartment(ref string pMsg) {
            List<GetDepartmentResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetDepartment().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetDepartment", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //public List<GetCRMLookUpResult> GetCRMLookUp(GetCRMLookUpRt pRt, ref string pMsg) {
        //    List<GetCRMLookUpResult> _rtnList = null;
        //    try {
        //        using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _rtnList = _dc.GetCRMLookUp(pRt.pType, pRt.pCode, pRt.pRowID, pRt.pTitle, pRt.pActive, pRt.pLineGrp).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("GetCRMLookup", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public List<GetCRMDBLookupResult> GetCRMDBLookUp(GetCRMDBLookupRt pRt, ref string pMsg) {
            List<GetCRMDBLookupResult> _rtncrmList = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(__connectionStringCRM)) {
                    _rtncrmList = _dc.GetCRMDBLookup(pRt.pLang).ToList();
                }
                pMsg = "OK";
                return _rtncrmList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetCRMDBLookUp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetServiceCounterResult> GetServiceCounter(ref string pMsg) {
            List<GetServiceCounterResult> _rtnList = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(__connectionStringCRM)) {
                    _rtnList = _dc.GetServiceCounter("", "", "", 'A', null, int.MaxValue, 1).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetServiceCounter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetReqBookingQtyResult> GetCRMReqBookingQty(GetCRMReqBookingQtyRt pRt, ref string pMsg) {
            List<GetReqBookingQtyResult> _rtnList = null;
            try {
                using (var _dc = new CRMDataContext(__connectionStringCRM)) {
                    _rtnList = _dc.GetReqBookingQty(pRt.pUserRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetReqBookingQty", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustExternalRollDtlResult> GetCustExternalRollDtl(GetCustExternalRollDtlRt pRt, ref string pMsg) {
            List<GetCustExternalRollDtlResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustExternalRollDtl(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pCustomerRid, pRt.pCustExternalRollRid, pRt.pType, pRt.pStatus, pRt.pSysStatus, pRt.pLineGrp).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustExternalRollDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditDaySetResult> GetCreditDaySet(ref string pMsg) {
            List<GetCreditDaySetResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetCreditDaySet().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CoreInfo.GetCreditDaySet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDeptNoticficationListResult> GetDeptNoticficationList(GetDeptNoticficationListRt pRt, ref string pMsg) {
            List<GetDeptNoticficationListResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetDeptNoticficationList(pRt.pFmDeptRid, pRt.pToDeptRid, pRt.pStatus, pRt.pCompNo, pRt.pToCompNo, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDeptNoticficationList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetDeptNotificationResult> SetDeptNotification(SetDeptNotificationRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDeptNotificationResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetDeptNotification(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDeptNoticficationList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetSysTable_ByItemCode_CoreResult GetSysTable_ByItem_Code(string pItemCode, ref string pMsg) {
            GetSysTable_ByItemCode_CoreResult _rtn = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    List<GetSysTable_ByItemCode_CoreResult> _lst = new List<GetSysTable_ByItemCode_CoreResult>();
                    _lst = _dc.GetSysTable_ByItemCode_Core(pItemCode).ToList();
                    if (_lst.Count > 0)
                        _rtn = _lst.FirstOrDefault();
                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDeviceListResult> GetDeviceList(GetDeviceListRt pRt, ref string pMsg) {
            List<GetDeviceListResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetDeviceList(pRt.pCageCodeIn, "VIP3BO", 'A').ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetmLookUpResult> GetmLookUpList(GetmLookUpListRt pRt, ref string pMsg) {
            List<GetmLookUpResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetmLookUp(pRt.pType, pRt.pUserLineGrp).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetmLookUp_CRMResult> GetmLookUpCRMList(GetmLookUpListRt pRt, ref string pMsg) {
            List<GetmLookUp_CRMResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetmLookUp_CRM(pRt.pType, pRt.pLang).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetAddressListResult> GetAddressList(GetAddressListRt pRt, ref string pMsg) {
            List<GetAddressListResult> _rtnList = new List<GetAddressListResult>();

            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetAddressList(pRt.pLevel, pRt.pCountryCode, pRt.pRefCode).ToList();
                }
                pMsg = "OK";

                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAddressList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAppSIPTelInfoBySIPNumberResult> GetAppSIPTelInfoBySIPNumber(GetAppSIPTelInfoBySIPNumberRt pRt, ref string pMsg) {
            List<GetAppSIPTelInfoBySIPNumberResult> _rtn = new List<GetAppSIPTelInfoBySIPNumberResult>();
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.GetAppSIPTelInfoBySIPNumber(pRt.pSIPNumber).ToList();
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAppSIPTelInfoBySIPNumber", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public DataContext.SUNERP.CoreContext.GetUnCompletedApprovedAgentApplicationCountResult GetUnCompletedApprovedAgentApplicationCount(GetUnCompletedApprovedAgentApplicationCountRt pRt, ref string pMsg) {
            DataContext.SUNERP.CoreContext.GetUnCompletedApprovedAgentApplicationCountResult _rtn;
            try {
                using (DataContext.SUNERP.CoreContext.CoreDataContext _dc = new DataContext.SUNERP.CoreContext.CoreDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetUnCompletedApprovedAgentApplicationCount(pRt.pDeptCode).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUnCompletedApprovedCreditApplicationCount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<DataContext.SUNERP.CoreContext.GetPitRequestCountResult> GetPitRequestCount(GetPitRequestCountRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.CoreContext.GetPitRequestCountResult> _rtn = new List<DataContext.SUNERP.CoreContext.GetPitRequestCountResult>();
            try {
                using (DataContext.SUNERP.CoreContext.CoreDataContext _dc = new DataContext.SUNERP.CoreContext.CoreDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetPitRequestCount(pRt.pCompNo, pRt.pCageCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPitRequestCount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public DataContext.SUNERP.CoreContext.GetCFAgentApplicationCountResult GetCFAgentApplicationCount(GetCFAgentApplicationCountRt pRt, ref string pMsg) {
            DataContext.SUNERP.CoreContext.GetCFAgentApplicationCountResult _rtn = new DataContext.SUNERP.CoreContext.GetCFAgentApplicationCountResult();
            try {
                using (DataContext.SUNERP.CoreContext.CoreDataContext _dc = new DataContext.SUNERP.CoreContext.CoreDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCFAgentApplicationCount(pRt.pCompNo).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCFAgentApplicationCount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<DataContext.SUNERP.CoreContext.GetTelebetTranFundInRequestCountResult> GetTelebetTranFundInRequestCount(GetTelebetTranFundInRequestCountRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.CoreContext.GetTelebetTranFundInRequestCountResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.CoreContext.CoreDataContext _dc = new DataContext.SUNERP.CoreContext.CoreDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetTranFundInRequestCount(pRt.pCompNo, pRt.pCageCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranFundInRequestCount", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.CoreContext.GetTelebetTranListCountResult> GetTelebetTranListCount(GetTelebetTranListCountRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.CoreContext.GetTelebetTranListCountResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.CoreContext.CoreDataContext _dc = new DataContext.SUNERP.CoreContext.CoreDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetTranListCount(pRt.pCompNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranListCount", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetALLRollComboResult> GetALLRollCombo(ref string pMsg) {
            List<GetALLRollComboResult> _rtnList = new List<GetALLRollComboResult>();

            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetALLRollCombo().ToList();
                }
                pMsg = "OK";

                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetALLRollCombo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerCompanyLstResult> GetPokerCompanyLst(ref string pMsg) {
            List<GetPokerCompanyLstResult> _rtnList = new List<GetPokerCompanyLstResult>();

            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetPokerCompanyLst().ToList();
                }
                pMsg = "OK";

                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerCompanyLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.CoreContext.GetPokerTranCentreCountResult> GetPokerTranCentreCount(GetPokerTranCentreCountRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.CoreContext.GetPokerTranCentreCountResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.CoreContext.CoreDataContext _dc = new DataContext.SUNERP.CoreContext.CoreDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetPokerTranCentreCount(pRt.pCompNo, pRt.pCageCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTranCentreCount", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.CoreContext.GetRemittanceTranExchangeCountResult> GetRemittanceTranExchangeCount(GetRemittanceTranExchangeCountRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.CoreContext.GetRemittanceTranExchangeCountResult> _rtn = new List<DataContext.SUNERP.CoreContext.GetRemittanceTranExchangeCountResult>();
            try {
                using (DataContext.SUNERP.CoreContext.CoreDataContext _dc = new DataContext.SUNERP.CoreContext.CoreDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetRemittanceTranExchangeCount(pRt.pCompNo, pRt.pCageCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRemittanceTranExchangeCount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<DataContext.SUNERP.CoreContext.GetHoldChipTranCountResult> GetHoldChipTranCount(GetHoldChipTranCountRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.CoreContext.GetHoldChipTranCountResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.CoreContext.CoreDataContext _dc = new DataContext.SUNERP.CoreContext.CoreDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetHoldChipTranCount(pRt.pCompNo, pRt.pCageCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHoldChipTranCount", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSDisplayTypeListResult> GetSMSDisplayTypeList(ref string pMsg) {
            List<GetSMSDisplayTypeListResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(SUNERPRptConnectionString)) {
                    //pRt.pToCurrCode = (string.IsNullOrEmpty(pRt.pToCurrCode)) ? "HKD" : (pRt.pToCurrCode == "*") ? "" : pRt.pToCurrCode;
                    _rtnList = _dc.GetSMSDisplayTypeList().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCashTransferRefundCountResult GetCashTransferRefundCount(GetCashTransferRefundCountRt pRt, ref string pMsg) {
            GetCashTransferRefundCountResult _rtn;
            try {
                using (CRMDataContext _dc = new CRMDataContext(__connectionStringCRM)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCashTransferRefundCount(string.Join("|", pRt.pStatusKeys)).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCashTransferRefundCount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentCNameResult> GetAgentCName(GetAgentCNameRt pRt, ref string pMsg) {
            List<GetAgentCNameResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentCName(pRt.pAgentCode, pRt.pAgentCName, ref pMsg).ToList();
                }
                if (string.IsNullOrEmpty(pMsg)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetQRCodeInfoResult> SetQRCodeInfo(SetQRCodeInfoRt pRt, ref string pMsg) {
            List<SetQRCodeInfoResult> _rtnList = null;
            try {
                using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
                    _rtnList = _dc.SetQRCodeInfo(pRt.pAgentCode, pRt.pAgentCName, pRt.pQRCodeStr, ref pMsg).ToList();
                }
                if (string.IsNullOrEmpty(pMsg)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetPitRequestAction_QRCode(SetQRCodeRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (CoreDataContext _dc = new CoreDataContext(SUNERPConnectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<Share.Models.SUNAppQRCodeDataModel>(pRt.pRequestList).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetPitRequestAction_QRCode(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPitRequestAction_QRCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public DataContext.SUNERP.CoreContext.GetIRAgentApplicationCountResult GetIRAgentApplicationCount(GetIRAgentApplicationCountRt pRt, ref string pMsg) {
            DataContext.SUNERP.CoreContext.GetIRAgentApplicationCountResult _rtn = new DataContext.SUNERP.CoreContext.GetIRAgentApplicationCountResult();
            try {
                using (DataContext.SUNERP.CoreContext.CoreDataContext _dc = new DataContext.SUNERP.CoreContext.CoreDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetIRAgentApplicationCount(pRt.pCompNo).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIRAgentApplicationCount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        #region Private Function

        public Boolean GetSuncityGrpEmployeeID(String pUserWindowLoginId, ref string pRtnEmployeeID) {
            // P0: LDAP reader account must not be hardcoded; set via host appSettings / deploy secrets
            string _ldapAcc = AcsUtils.GetWebConfigValue("LdapReaderAccount");
            string _ldapPw = AcsUtils.GetWebConfigValue("LdapReaderPassword");
            string _ldapPath = AcsUtils.GetWebConfigValue("LdapPath");
            if (string.IsNullOrWhiteSpace(_ldapPath))
                _ldapPath = "LDAP://10.1.100.11";
            if (string.IsNullOrWhiteSpace(_ldapAcc) || string.IsNullOrWhiteSpace(_ldapPw)) {
                AcsUtils.WriteEvtLog("CoreInfo.GetSuncityGrpEmployeeID",
                    new Exception("LDAP credentials missing: set AppSettings LdapReaderAccount / LdapReaderPassword (and optional LdapPath)"));
                return false;
            }
            string _errorMessage = string.Empty;
            try {
                DirectoryEntry _ldapConnection = new DirectoryEntry(_ldapPath, _ldapAcc, _ldapPw);

                DirectorySearcher _directorySearch = new DirectorySearcher(_ldapConnection);
                _directorySearch.Filter = "(&(objectClass=user)(SAMAccountName=" + pUserWindowLoginId + "*))";
                SearchResult _results = _directorySearch.FindOne();

                if (_results != null) {
                    PrincipalContext _ctx = new PrincipalContext(ContextType.Domain, "SUNCITY-GROUP.COM", _ldapAcc, _ldapPw);
                    UserPrincipal _user = UserPrincipal.FindByIdentity(_ctx, pUserWindowLoginId);

                    pRtnEmployeeID = _user.EmployeeId;

                    try {
                        DirectoryEntry _result = (DirectoryEntry)_user.GetUnderlyingObject();
                        int _uac = (int)_result.Properties["useraccountcontrol"].Value;
                        bool _isAccountEnabled = !Convert.ToBoolean(_uac & 2);

                        if (_isAccountEnabled == true) {
                            pRtnEmployeeID = _user.EmployeeId;
                        } else {
                            _errorMessage = "USER_DISABLED_IN_AD";
                        }
                    } catch (Exception ex) {
                        _errorMessage = ex.Message.ToString();
                    }
                } else {
                    _errorMessage = "USER_NOT_FOUND_IN_AD";
                }
            } catch (System.DirectoryServices.DirectoryServicesCOMException ex) {
                _errorMessage = ex.Message.ToString();
            }

            return string.IsNullOrEmpty(_errorMessage);
        }

        #endregion Private Function


        #region financeapps
        public List<DataContext.SUNERP.CoreContext.GetFinanceAppsLivePitRequestContentResult> GetFinanceAppsLivePitRequestContent(GetFinanceAppsLivePitRequestContentRt pRt, ref string pMsg) {

            List<DataContext.SUNERP.CoreContext.GetFinanceAppsLivePitRequestContentResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.CoreContext.CoreDataContext _dc = new DataContext.SUNERP.CoreContext.CoreDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetFinanceAppsLivePitRequestContent(pRt.pQRCodeID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFinanceAppsLivePitRequestContent", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        #endregion
    }
}
