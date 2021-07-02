using System;
using System.Collections.Generic;
using System.DirectoryServices;
using System.IO;
using System.Linq;
using System.Text;
using System.Xml;
using System.Xml.Linq;
using System.Xml.Serialization;
using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Data.RequestModels.Master;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Master
{

    public class MasterInfo
    {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string crmconnectionString = RollsMary.Data.Properties.Settings.Default.CRMConnectionString;
        private string sunerpconnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        private string sunerprptconnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPRptConnectionString;
        public List<GetCurrencyRateResult> GetCurrencyRate(GetCurrencyRateRt pRt, ref string pMsg)
        {
            List<GetCurrencyRateResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCurrencyRate(pRt.pCurrCode, pRt.pToCurrCode, pRt.pDate, pRt.pYearMth, pRt.pType, pRt.pIsDefault, pRt.bPageSize, pRt.bPageNum, pRt.bSort).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCurrencyRate(SetCurrencyRateRt pRt, ref int? pErrCode, ref string pMsg)
        {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null)
            {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            pRt.pData.wCageCodeIn = pRt.bCageCodeIn;

            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetCurrencyRateResult> _lst = new List<GetCurrencyRateResult> {
                        pRt.pData
                    };

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCurrencyRateResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    if (pRt.bActionType.ToString() == ConstantString.ACTIONTYPE_INSERT)
                    {
                        _dc.SetProcessCurrencyRate(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);
                    }
                    else
                    {
                        _rtnRowId = _dc.SetCurrencyPeriod(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? -1;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompanyResult> GetCompany(GetCompanyRt pRt, ref string pMsg)
        {
            List<GetCompanyResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompany(pRt.pLocation, pRt.bPageSize, pRt.bPageNum, pRt.pCName).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCompany_ByRowIDResult GetCompany_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg)
        {
            GetCompany_ByRowIDResult _rtn = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCompany_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetmCompany(SetCompanyRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCompany_ByRowIDResult>(pRt.pCompanyData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCompany(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return pMsg;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrListResult> GetUserLst(UserListRt pRt, ref string pMsg)
        {
            List<GetUsrListResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsrList(pRt.wLineGrp, pRt.wUserGrp, pRt.wUsrId, pRt.wCName, pRt.wRoleCd, pRt.wDept, pRt.bSort,
                        pRt.bPageNum, pRt.bPageSize, pRt.RowID, pRt.wStatus, ref pMsg).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrResult> GetUsr(GetUserRt pRt, ref string pMsg)
        {
            List<GetUsrResult> _rtn = new List<GetUsrResult>();
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.GetUsr(pRt.pUsrID, pRt.pLineGrp, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetUsr_ByRowIDResult GetUsr_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg)
        {
            GetUsr_ByRowIDResult _rtn = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetUsr_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrCheck_ADAccountResult> GetUsrCheck_ADAccount(GetUsrCheck_ADAccountRt pRt, ref string pMsg)
        {
            List<GetUsrCheck_ADAccountResult> _rtn = new List<GetUsrCheck_ADAccountResult>();
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.GetUsrCheck_ADAccount(pRt.pADAccount).ToList();
                    pMsg = "OK";
                }
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }



        #region Role

        public List<GetRoleListResult> GetRoleLst(GetRoleRt pRt, ref string pMsg)
        {
            List<GetRoleListResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _rtnList = _dc.GetRoleList(pRt.pUserGrp, pRt.pTitle, pRt.pUserLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize, null, ref pMsg).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                    return _rtnList;
                }
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetRole_ByRowIDResult GetRole_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg)
        {
            GetRole_ByRowIDResult _rtn = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetRole_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetFunction_ByFunctionCdResult> GetFunction_ByFunctionCd(GetFunction_ByFunctionCdRt pRt, ref string pMsg)
        {
            List<GetFunction_ByFunctionCdResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _rtnList = _dc.GetFunction_ByFunctionCd(pRt.pFunctionCd, pRt.pActionType, pRt.pParentCd).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetRole(SetRoleRt pRt, ref int? pErrCode, ref string pMsg)
        {
            long? _rtnRowId = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetRole_ByRowIDResult>(pRt.pRoleData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetRole(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _rtnRowId ?? 0;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetFunction(SetFunctionRt pRt, ref int? pErrCode, ref string pMsg)
        {
            long? _rtnRowId = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetFunction_ByFunctionCdResult>(pRt.pFunctionData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetFunction(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _rtnRowId ?? 0;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetRoleFunctionList_ByRoleCdResult> GetRoleFunctionList_ByRoleCd(GetRoleFunctionList_ByRoleCdRt pRt, ref string pMsg)
        {
            List<GetRoleFunctionList_ByRoleCdResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _rtnList = _dc.GetRoleFunctionList_ByRoleCd(pRt.pRoleCid, pRt.pRoleCd, ref pMsg).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                    return _rtnList;
                }
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoleList_ByCompNoResult> GetRoleList_ByCompNo(RequestModels.Core.GetRoleList_ByCompNoRt pRt, ref string pMsg)
        {
            List<GetRoleList_ByCompNoResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _rtnList = _dc.GetRoleList_ByCompNo(pRt.pCompNo, pRt.pLineGrp, pRt.bCageCodeIn).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoleFunctionList_ByFunctionCdResult> GetRoleFunctionList_ByFunctionCd(GetRoleFunctionList_ByFunctionCdRt pRt, ref string pMsg)
        {
            List<GetRoleFunctionList_ByFunctionCdResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _rtnList = _dc.GetRoleFunctionList_ByFunctionCd(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLineGrp, pRt.pParentCd, pRt.pFunctionCd, pRt.pActionType).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetFunction_RefNumByRoleResult> GetFunction_RefNumByRole(GetFunction_RefNumByRoleRt pRt, ref string pMsg)
        {
            List<GetFunction_RefNumByRoleResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _rtnList = _dc.GetFunction_RefNumByRole(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLineGrp, pRt.pFunctionCd, pRt.pExcludeRoleRid).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }


        public List<GetFunctionAction_RefNumByRoleResult> GetFunctionAction_RefNumByRole(GetFunctionAction_RefNumByRoleRt pRt, ref string pMsg)
        {
            List<GetFunctionAction_RefNumByRoleResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _rtnList = _dc.GetFunctionAction_RefNumByRole(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLineGrp, pRt.pFunctionCd, pRt.pExcludeRoleRid).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }


        public long CloneRoleAndRoleProg(CloneRoleAndRoleProgRt pRt, ref string pMsg)
        {
            //List<GetShiftAuthListResult> _rtnLst = null;
            long? _rtnRoleRID = -1;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.CloneRoleAndRoleProg(pRt.pRoleRID, pRt.pNewRoleCd, pRt.pNewTitle, pRt.pUpdBy, ref _rtnRoleRID, ref pMsg);
                }
                pMsg = "OK";
                return _rtnRoleRID ?? -1;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion Role

        public long SetUsr(SetUsrRt pRt, ref int? pErrCode, ref string pMsg, ref string pActionCode, ref bool pIsGenActionCode)
        {
            long? _rtnRowId = -1;
            try
            {
                foreach (GetUsr_ByRowIDResult user in pRt.pUsrData)
                {
                    if (!string.IsNullOrWhiteSpace(user.wNewPwd) && user.wNewPwd == user.wConfPwd)
                    {
                        user.wPass = AcsUtils.SHA1(user.wNewPwd);
                    }
                    if (string.IsNullOrEmpty(user.wActionCode))
                    {
                        string[] actionIndo = GenActionCode();
                        pActionCode = actionIndo[0];
                        user.wActionCode = actionIndo[1];
                        pIsGenActionCode = true;
                    }
                }

                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetUsr_ByRowIDResult>(pRt.pUsrData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetUsr(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                if (pErrCode == 500)
                {
                    pMsg = Lang.txtMsgInfoRecExisted;
                }
                return _rtnRowId ?? 0;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool CheckActionCodeExist(GetActionCodeCountForGenRt pRt, ref string pMsg)
        {

            int? _count = -1;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.GetActionCodeCountForGen(pRt.pActionCode, ref _count);
                }
                pMsg = "OK";
                return _count != 0;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private string[] GenActionCode()
        {
            try
            {
                // Generate Action Code
                bool _cont = true;
                byte[] _rndByte = new byte[3];
                int _rndInt;
                int _genCount = 0;
                string _actionCode = "";
                Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);
                string _encrptActionCode = "";
                GetActionCodeCountForGenRt _rt = new GetActionCodeCountForGenRt();
                while (_cont)
                {
                    _rndByte[0] = Convert.ToByte(_rnd1.Next(97, 122));
                    _rndByte[1] = Convert.ToByte(_rnd1.Next(97, 122));
                    _rndByte[2] = Convert.ToByte(_rnd1.Next(97, 122));
                    _rndInt = _rnd1.Next(1, 99);
                    // Convert the new byte[] into a char[] and then into a string.
                    Encoding utf8 = Encoding.UTF8;
                    char[] utf8Chars = new char[utf8.GetCharCount(_rndByte, 0, _rndByte.Length)];
                    utf8.GetChars(_rndByte, 0, _rndByte.Length, utf8Chars, 0);
                    // Action Code
                    _actionCode = string.Format("{0}{1}{2}{3}", utf8Chars[0].ToString(), utf8Chars[1].ToString(), utf8Chars[2].ToString(), _rndInt.ToString());
                    _genCount = _genCount + 1;
                    // Check Existed
                    //SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.sh);
                    //_symCrpt.Salt = Lang.wSalt;
                    //_encrptActionCode = _symCrpt.Encrypt(_actionCode);
                    //if (GetMUsr().Where(q => q.wActionCode == _encrptActionCode).Count() == 0 || _genCount == 10) {
                    //if (GetMUsrLog().Where(q => q.wActionCode == _encrptActionCode).Count() == 0 || _genCount == 10) {
                    //    _cont = false;
                    //}
                    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES)
                    {
                        Salt = Lang.wSalt
                    };
                    _encrptActionCode = _symCrpt.Encrypt(_actionCode);
                    _rt.pActionCode = _encrptActionCode;
                    string msg = string.Empty;
                    _cont = CheckActionCodeExist(_rt, ref msg);
                }
                return new string[] { _actionCode, _encrptActionCode };
            }
            catch (System.Exception _ex)
            {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<GetInterestRateListResult> GetInterestRateLst(GetInterestRateRt pRt, ref string pMsg)
        {
            List<GetInterestRateListResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetInterestRateList(pRt.pYear, pRt.pLineGrp, pRt.bPageSize, pRt.bPageNum, pRt.bSort).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetInterestRate_ByRowIDResult GetInterestRate_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg)
        {
            GetInterestRate_ByRowIDResult _rtn = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetInterestRate_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetInterestRate(SetInterestRateRt pRt, ref int? pErrCode, ref string pMsg)
        {
            long? _rtnRowId = -1;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetInterestRate_ByRowIDResult>(pRt.pInterestRateData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetInterestRate(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);

                }
                ////if (pMsg == "global_msgErrCannotBeNegativeOrZero") {
                ////    throw new Exception(Lang.global_msgErrCannotBeNegativeOrZero);
                ////}
                ////else if (pMsg == "global_msgErrDuplicateRecordInterestRate") {
                ////    throw new Exception(Lang.global_msgErrDuplicateRecordInterestRate);
                ////}
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }

                return _rtnRowId ?? -1;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCurrencyResult> GetCurrency(GetCurrencyRt pRt, ref string pMsg)
        {
            List<GetCurrencyResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCurrency(pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetRoleFunction_ByList(SetRoleFunction_ByListRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetRoleFunctionList_ByRoleCdResult>(pRt.pRoleFunctionListData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetRoleFunction_ByList(pXML, pRt.bMainCompNo, pRt.bCageCodeIn, pRt.pRoleCd, pRt.pRoleRid, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return pMsg;
                //return string.IsNullOrEmpty(pMsg) ? "OK" : pMsg; ;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetRoleFunction_ByListModel(SetRoleFunction_ByListModelRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetRoleFunctionModel>(pRt.pRoleFunctionListData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetRoleFunction_ByList(pXML, pRt.bMainCompNo, pRt.bCageCodeIn, null, null, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return pMsg;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetShiftAuthListResult> GetShiftAuthLst(GetShiftAuthLstRt pRt, ref string pMsg)
        {
            List<GetShiftAuthListResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShiftAuthList(pRt.pCompNo, pRt.bCageCodeIn, pRt.pFmDate, pRt.pToDate, pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize, pRt.pDept).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetShiftAuth_RowIDResult GetShiftAuth_RowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg)
        {
            GetShiftAuth_RowIDResult _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShiftAuth_RowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMUserResult> GetMUser(GetMUserRt pRt, ref string pMsg)
        {
            List<GetMUserResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMUser(pRt.pStatus, pRt.pRoleCd, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetShiftAuthMUserResult> GetShiftAuthMUser(GetShiftAuthMUserRt pRt, ref string pMsg)
        {
            List<GetShiftAuthMUserResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShiftAuthMUser(pRt.pStatus, pRt.pRoleCd, pRt.pDept, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetShiftAuth(SetShiftAuthRt pRt, ref int? pErrCode, ref string pMsg)
        {
            //List<GetShiftAuthListResult> _rtnLst = null;
            long? _rtnRowId = -1;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetShiftAuthListResult>(pRt.pShiftAuthData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnRowId = _dc.SetShiftAuth(pXML, pRt.pDateCount, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault().RowID;
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                //pMsg = "OK";
                return _rtnRowId ?? 0;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region Agent Category
        public List<GetAgentCategoryLstResult> GetAgentCategoryLst(GetAgentCategoryLstRt pRt, ref string pMsg)
        {
            List<GetAgentCategoryLstResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentCategoryLst(pRt.pType, pRt.pYearMth, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentCategory_ByRowIDResult GetAgentCategory_ByRowID(GetAgentCategory_ByRowIDRt pRt, ref string pMsg)
        {
            GetAgentCategory_ByRowIDResult _rtn = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentCategory_ByRowID(pRt.RowID).FirstOrDefault();

                    pMsg = "OK";
                    return _rtn;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetAgentCategory(SetAgentCategoryRt pRt, ref int? pErrCode, ref string pMsg)
        {
            long? _rtnRowId = -1;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentCategoryLstResult>(pRt.pAgentCategoryLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentCategory(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? -1;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion


        #region Device
        public List<GetDeviceListResult> GetDeviceList(GetDeviceListRt pRt, ref string pMsg)
        {
            List<GetDeviceListResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetDeviceList(pRt.pCageCodeIn, pRt.pUsageType, pRt.pStatus).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetDevice_ByRowIDResult GetDevice_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg)
        {
            GetDevice_ByRowIDResult _rtn = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetDevice_ByRowID(pRt.RowID).FirstOrDefault();

                    pMsg = "OK";
                    return _rtn;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetDevice(SetDeviceRt pRt, ref int? pErrCode, ref string pMsg)
        {
            long? _rtnRowId = -1;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetDevice_ByRowIDResult>(pRt.pDeviceData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetDevice(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? -1;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetActionCodeCountForGen(GetActionCodeCountForGenRt pRt, ref string pMsg)
        {
            int? _count = -1;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.GetActionCodeCountForGen(pRt.pActionCode, ref _count);
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                _count = -1;
                pMsg = _ex.Message;
            }
            return _count ?? -1;
        }
        #endregion

        public string GenStaffCardActCode(GenStaffCardActCodeRt pRt, ref string pMsg)
        {
            string _encrptActionCode = "";
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    bool? pIsExists = true;
                    byte[] _rndByte = new byte[2];
                    int _rndInt;
                    int _genCount = 0;
                    string _actionCode = "";
                    Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);

                    while (pIsExists ?? false)
                    {
                        _rndByte[0] = Convert.ToByte(_rnd1.Next(97, 122));
                        _rndByte[1] = Convert.ToByte(_rnd1.Next(97, 122));
                        _rndInt = _rnd1.Next(1, 999999);
                        // Convert the new byte[] into a char[] and then into a string.
                        Encoding utf8 = Encoding.UTF8;
                        char[] utf8Chars = new char[utf8.GetCharCount(_rndByte, 0, _rndByte.Length)];
                        utf8.GetChars(_rndByte, 0, _rndByte.Length, utf8Chars, 0);
                        // Action Code
                        _actionCode = string.Format("{0}{1}{2}", utf8Chars[0].ToString(), utf8Chars[1].ToString(), _rndInt.ToString());
                        _genCount = _genCount + 1;
                        // Check Existed
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES)
                        {
                            Salt = RollsMary.Share.Resources.Lang.wSaltStaffCard
                        };
                        _encrptActionCode = _symCrpt.Encrypt(_actionCode);
                        pRt.wSt15de = _encrptActionCode;
                        _dc.GetIsExistsUserBySt15de(pRt.wSt15de, ref pIsExists);
                        if (!(pIsExists ?? false) || _genCount == 10)
                        {
                            break;
                        }
                    }
                    pMsg = "OK";
                }
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _encrptActionCode;
        }

        public List<GetFunctionByRootResult> GetFunctionByRoot(RollsMary.Data.RequestModels.OnlyBaseRt pRt, ref string pMsg)
        {
            List<GetFunctionByRootResult> _rtn = new List<GetFunctionByRootResult>();
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetFunctionByRoot(pRt.bUsrId, ref pMsg).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFunctionByRoot", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public string SetAuthorSource(SetAuthorSourceRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXML = null;
                    string _pXMLStr = Transform.ToXML<mSysTableEx>(pRt.wLst).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAuthorSource(_pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAuthorSource", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public List<GetDocumentLstResult> GetDocumentLst(GetDocumentLstRt pRt, ref string pMsg)
        {
            List<GetDocumentLstResult> _rtn = new List<GetDocumentLstResult>();
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetDocumentLst(pRt.pCompNo, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDocumentLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetDocumentByIdResult> GetDocumentById(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg)
        {
            List<GetDocumentByIdResult> _rtn = new List<GetDocumentByIdResult>();
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetDocumentById(pRt.RowID).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDocumentById", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SetDocumentResult> SetDocument(SetDocumentRt pRt, ref int? pErrCode, ref string pMsg)
        {
            List<SetDocumentResult> _rtnLst = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetDocumentByIdResult>(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _rtnLst;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrSMSTel_ByCompNo_ManageResult> GetUsrSMSTel_ByCompNo_Manage(GetUsrSMSTel_ByCompNo_ManageRt pRt, ref string pMsg)
        {
            List<GetUsrSMSTel_ByCompNo_ManageResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsrSMSTel_ByCompNo_Manage(pRt.pSMSGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetUsrSMSTel(SetUsrSMSTelRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetUsrSMSTel_ByCompNo_ManageResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetUsrSMSTel(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, 'N');
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return pMsg;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompVIPMembershipClubResult> GetCompVIPMembershipClub(GetCompVIPMembershipClubRt pRt, ref string pMsg)
        {
            List<GetCompVIPMembershipClubResult> _rtnLst = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetCompVIPMembershipClub(pRt.pCompNo).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetCompVIPMembershipClub(SetCompVIPMembershipClubRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCompVIPMembershipClub(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, 'N');
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return pMsg;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDepartmentLstResult> GetDepartmentLst(GetDepartmentLstRt pRt, ref string pMsg)
        {
            List<GetDepartmentLstResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetDepartmentLst(pRt.pCode, pRt.pCName, pRt.pLineGrp, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetDepartment_ByRowIDResult GetDepartment_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg)
        {
            GetDepartment_ByRowIDResult _rtn = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetDepartment_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetDepartment(SetDepartmentRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetDepartment_ByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetDepartment(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return pMsg;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetShiftUserLstResult> GetShiftUserLst(GetShiftUserLstRt pRt, ref string pMsg)
        {
            List<GetShiftUserLstResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShiftUserLst(pRt.pCompNo, pRt.pCageCodeIn, pRt.pFmDate, pRt.pToDate, pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize, pRt.pDept, pRt.pType, pRt.pOperateLocationGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetShiftUser_RowIDResult GetShiftUser_RowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg)
        {
            GetShiftUser_RowIDResult _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShiftUser_RowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMUser_ByDeptResult> GetMUser_ByDept(GetMUser_ByDeptRt pRt, ref string pMsg)
        {
            List<GetMUser_ByDeptResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMUser_ByDept(pRt.pStatus, pRt.pRoleCd, pRt.pDept, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetShiftUser(SetShiftUserRt pRt, ref int? pErrCode, ref string pMsg)
        {
            //List<GetShiftAuthListResult> _rtnLst = null;
            long? _rtnRowId = -1;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetShiftUserLstResult>(pRt.pShiftUserData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnRowId = _dc.SetShiftUser(pXML, pRt.pRatio, pRt.pDateCount, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault().RowID;
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                //pMsg = "OK";
                return _rtnRowId ?? 0;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompWinLossCompLstResult> GetCompWinLossCompLst(GetCompWinLossCompLstRt pRt, ref string pMsg)
        {
            List<GetCompWinLossCompLstResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompWinLossCompLst(pRt.pCode, pRt.pCName, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCompWinLossComp_ByRowIDResult GetCompWinLossComp_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg)
        {
            GetCompWinLossComp_ByRowIDResult _rtn = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCompWinLossComp_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetCompWinLossComp(SetCompWinLossCompRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCompWinLossComp_ByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCompWinLossComp(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return pMsg;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region 部門組別管理
        public List<GetTeamListResult> GetTeamList(GetTeamListRt pRt, ref string pMsg)
        {
            List<GetTeamListResult> _rtnList = null;
            try
            {

                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetTeamList(pRt.pTeamName, pRt.pDeptRID, pRt.pDeptCode, pRt.pLineGrp, pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamList", _ex);
                throw new Exception(_ex.Message);
            }


        }

        public List<GetDepartmentResult> GetDepartment(ref string pMsg)
        {
            List<GetDepartmentResult> _rtnList = null;
            try
            {

                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetDepartment().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDepartment", _ex);
                throw new Exception(_ex.Message);
            }


        }


        public List<GetNonTeamMemberListResult> GetNonTeamMemberList(GetNonTeamMemberListRt pRt, ref string pMsg)
        {
            List<GetNonTeamMemberListResult> _rtnList = null;
            try
            {

                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetNonTeamMemberList(pRt.pName, pRt.pTeamID, pRt.pDeptRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetNonTeamMemberList", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetTeamMemberListResult> GetTeamMemberList(GetTeamMemberListRt pRt, ref string pMsg)
        {
            List<GetTeamMemberListResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTeamMemberList(pRt.pTeamRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamMemberList", _ex);
                throw new Exception(_ex.Message);
            }

        }


        //public List<SetTeamResult> SetTeam(SetTeamRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
        //    List<SetTeamResult> _rtnLst = null;
        //    try {
        //        using (MasterDataContext _dc = new MasterDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            XElement pXML = null;
        //            XElement pXMLDtl = null;
        //            string _pXMLStr = Transform.ToXML<SetTeamResult>(pRt.pLst).InnerXml;
        //            string _pXMLDtlStr = Transform.ToXML<SetTeamMemberDTL>(pRt.pDtlLst).InnerXml;

        //            pXML = XElement.Parse(_pXMLStr);
        //            pXMLDtl = XElement.Parse(_pXMLDtlStr);
        //            _rtnLst = _dc.SetTeam(pXML, pXMLDtl, Share.Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
        //        }
        //        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
        //            pMsg = "OK";
        //        }
        //        return _rtnLst;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public List<SetTeamResult> SetTeam(SetTeamRt pRt, ActionType type, ref int? pErrCode, ref string pMsg)
        {
            List<SetTeamResult> _rtnLst = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    XElement pXMLDtl = null;
                    string _pXMLStr = Transform.ToXML<GetTeamListResult>(pRt.pLst).InnerXml;
                    string _pXMLDtlStr = Transform.ToXML<SetTeamMemberDTL>(pRt.pDtlLst).InnerXml;

                    pXML = XElement.Parse(_pXMLStr);
                    pXMLDtl = XElement.Parse(_pXMLDtlStr);
                    _rtnLst = _dc.SetTeam(pXML, pXMLDtl, Share.Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _rtnLst;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<SetTeamTargetSetResult> SetTeamTargetSet(SetTeamTargetSetRt pRt, ref int? pErrCode, ref string pMsg)
        {
            List<SetTeamTargetSetResult> _rtnLst = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTeamTargetSetResult>(pRt.pLst).InnerXml;

                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTeamTargetSet(pXML, pRt.bMainCompNo, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _rtnLst;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetTeamTargetSetResult> GetTeamTargetSet(GetTeamTargetSetRt pRt, ref string pMsg)
        {
            List<GetTeamTargetSetResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTeamTargetSet(pRt.pTeamName, pRt.pDeptRid, pRt.pDeptCode, pRt.pLineGrp, pRt.pTeamRid, pRt.pYearMth).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        //public List<SetQueProcsResult> SetQueProcs(SetQueProcsRt pRt, ref int? pErrCode, ref string pMsg) {

        //    List<SetQueProcsResult> _lst = new List<SetQueProcsResult>();

        //    if (pRt == null) {
        //        throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
        //    }

        //    try {
        //        using (MasterDataContext _dc = new MasterDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

        //            StringBuilder sb = new StringBuilder();
        //            sb.AppendLine("<DataSet>");
        //            sb.AppendLine("<Record ");
        //            sb.AppendLine(string.Format("wCompNo=\"{0}\"", pRt.wCompNo));
        //            sb.AppendLine(string.Format("wProcsType=\"{0}\"", pRt.wProcsType));
        //            sb.AppendLine(string.Format("wSpName=\"{0}\"", pRt.wSpName));
        //            sb.AppendLine(string.Format("wSpParam=\"{0}\"", pRt.wSpParam));
        //            sb.AppendLine(string.Format("wUpdBy=\"{0}\"", pRt.wUpdBy));
        //            sb.AppendLine(" />");
        //            sb.AppendLine("</DataSet>");
        //            string _pXMLStr = sb.ToString();

        //            XElement pXML = XDocument.Parse(_pXMLStr).Root;

        //            _lst = _dc.SetQueProcs(pRt.wProcsType, pXML, ref pErrCode, ref pMsg).ToList();
        //        }
        //        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
        //            pMsg = "OK";
        //        }
        //        return _lst;
        //        //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        #region SysTable
        public List<GetSysTableLstResult> GetSysTableLst(GetSysTableLstRt pRt, ref string pMsg)
        {
            List<GetSysTableLstResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSysTableLst(pRt.pCompNo, pRt.pType, pRt.pDesc, pRt.pItemCode, pRt.pValue, pRt.pIsEditByUser, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetSysTable(SetSysTableRt pRt, ref int? pErrCode, ref string pMsg)
        {
            long? _rtnRowId = -1;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetSysTableLstResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnRowId = Convert.ToInt64(_dc.SetSysTable(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).Select(x => x.RowID ?? 0).FirstOrDefault());
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? -1;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSysTable_ByItemCode_EditResult> GetSysTable_ByItemCode(GetSysTable_ByItemCode_EditRt pRt, ref string pMsg)
        {
            List<GetSysTable_ByItemCode_EditResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSysTable_ByItemCode_Edit(pRt.pItemCode).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        public List<GetGiftResult> GetGift(GetGiftRt pRt, ref string pMsg)
        {
            List<GetGiftResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetGift(pRt.pGiftType, pRt.pName, pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public string SetGift(SetGiftRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetGiftResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetGift(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return pMsg;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public CreateCardResponseModel GetBTM_Api_CreateCard(GetBTM_Api_CreateCardRt pRt, ref string pMsg)
        {
            XElement _dataXML = new XElement("X", "X");
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _ApiURL = string.Empty;
            string _ApiSystemID = string.Empty;
            string _ApiLicenseKey = string.Empty;
            string _res = string.Empty;
            CreateCardResponseModel _rtn = new CreateCardResponseModel();
            CreateCardResponseModel _resobj = new CreateCardResponseModel();
            string _errMsg = string.Empty;

            using (MasterDataContext _dc = new MasterDataContext(connectionString))
            {
                _ApiURL = _dc.GetSysTable_ByItemCode_Edit("EMI_BTM_API_URL").FirstOrDefault().wValue;
                _ApiSystemID = _dc.GetSysTable_ByItemCode_Edit("EMI_BTM_API_SYSTEM_ID").FirstOrDefault().wValue;
                _ApiLicenseKey = _dc.GetSysTable_ByItemCode_Edit("EMI_BTM_API_LICENSE_KEY").FirstOrDefault().wValue;
                _ApiURL += "/rest/card_create.php";
                _dict.Add("system_id", _ApiSystemID);
                _dict.Add("license_key", _ApiLicenseKey);

                // Parameters ......
                _dict.Add("card_type", pRt.pCardType);
                _dict.Add("last_name", pRt.pLastName);
                _dict.Add("first_name", pRt.pFirstNname);
                _dict.Add("e_last_name", pRt.pEngLastName);
                _dict.Add("e_first_name", pRt.pEngFirstName);
                _dict.Add("tel_country_code", pRt.pTelCountryCode);
                _dict.Add("tel_num", pRt.pTelNum);
                _dict.Add("gender", pRt.pGender);

                // _dict.Add("agent_level", pRt.pMemberCardLevel);
                try
                {
                    _res = Utils.PostDataToRESTSimple2(_ApiURL, Utils.CreateFormattedPostRequest(_dict), 60000);
                    if (!string.IsNullOrEmpty(_res))
                    {

                        StringReader _reader = new StringReader(_res);
                        XmlSerializer _serializer = new XmlSerializer(typeof(CreateCardResponseModel));
                        XmlTextReader xmlReader = new XmlTextReader(_reader);
                        object _instance = _serializer.Deserialize(xmlReader);
                        _resobj = _instance as CreateCardResponseModel;

                        //if (_res.Contains("<ResponseCode>1</ResponseCode>")) {
                        //    var _reader = new StringReader(_res);
                        //    var _serializer = new XmlSerializer(typeof(CreateCardResponseModel));
                        //    var xmlReader = new XmlTextReader(_reader);
                        //    var _instance = _serializer.Deserialize(xmlReader);
                        //    _resobj = _instance as CreateCardResponseModel;
                        //} else {
                        //    AcsUtils.WriteEvtLog("ActionEMI_BTM_API_CreateCard: ", "RollsMary", "", " Response:" + _res);
                        //    pMsg = "OK";
                        //}

                        /*
                        XmlDocument xdoc = new XmlDocument();
                        xdoc.LoadXml(_res);
                        XmlNodeReader reader = new XmlNodeReader(xdoc.DocumentElement);
                        XmlSerializer ser = new XmlSerializer(typeof(BTMApiResponseObj));
                        object obj = ser.Deserialize(reader);
                        _resobj = (BTMApiResponseObj)obj;
                        */
                    }
                }
                catch (Exception _ex)
                {
                    AcsUtils.WriteEvtLog("ActionEMI_BTM_API_CreateCard", _ex);
                    AcsUtils.WriteEvtLog("ActionEMI_BTM_API_CreateCard: ", "RollsMary", "", " Response:" + _res);
                    throw new Exception(_ex.Message);
                }
                _rtn = _resobj;
            }
            return _rtn;
        }

        public CardTransferResponseModel GetBTM_Api_CardTransfer(GetBTM_Api_CardTransferRt pRt, ref string pMsg)
        {
            XElement _dataXML = new XElement("X", "X");
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _ApiURL = string.Empty;
            string _ApiSystemID = string.Empty;
            string _ApiLicenseKey = string.Empty;
            string _res = string.Empty;
            CardTransferResponseModel _rtn = new CardTransferResponseModel();
            CardTransferResponseModel _resobj = new CardTransferResponseModel();
            string _errMsg = string.Empty;

            using (MasterDataContext _dc = new MasterDataContext(connectionString))
            {
                _ApiURL = _dc.GetSysTable_ByItemCode_Edit("EMI_BTM_API_URL").FirstOrDefault().wValue;
                _ApiSystemID = _dc.GetSysTable_ByItemCode_Edit("EMI_BTM_API_SYSTEM_ID").FirstOrDefault().wValue;
                _ApiLicenseKey = _dc.GetSysTable_ByItemCode_Edit("EMI_BTM_API_LICENSE_KEY").FirstOrDefault().wValue;
                _ApiURL += "/rest/agent_card_transfer.php";
                _dict.Add("system_id", _ApiSystemID);
                _dict.Add("license_key", _ApiLicenseKey);

                // Parameters ......
                _dict.Add("card_type", pRt.pCardType);
                _dict.Add("card_no", pRt.pCardNo);

                // _dict.Add("agent_level", pRt.pMemberCardLevel);
                try
                {
                    _res = Utils.GetResponse(_ApiURL, Utils.CreateFormattedPostRequest(_dict), 60000);
                    if (!string.IsNullOrEmpty(_res))
                    {

                        StringReader _reader = new StringReader(_res);
                        XmlSerializer _serializer = new XmlSerializer(typeof(CardTransferResponseModel));
                        XmlTextReader xmlReader = new XmlTextReader(_reader);
                        object _instance = _serializer.Deserialize(xmlReader);
                        _resobj = _instance as CardTransferResponseModel;

                        //if (_res.Contains("<ResponseCode>1</ResponseCode>")) {
                        //    var _reader = new StringReader(_res);
                        //    var _serializer = new XmlSerializer(typeof(CardTransferResponseModel));
                        //    var xmlReader = new XmlTextReader(_reader);
                        //    var _instance = _serializer.Deserialize(xmlReader);
                        //    _resobj = _instance as CardTransferResponseModel;
                        //} else {
                        //    AcsUtils.WriteEvtLog("ActionEMI_BTM_API_CardTransfer: ", "RollsMary", "", " Response:" + _res);
                        //    pMsg = "OK";
                        //}

                        /*
                        XmlDocument xdoc = new XmlDocument();
                        xdoc.LoadXml(_res);
                        XmlNodeReader reader = new XmlNodeReader(xdoc.DocumentElement);
                        XmlSerializer ser = new XmlSerializer(typeof(BTMApiResponseObj));
                        object obj = ser.Deserialize(reader);
                        _resobj = (BTMApiResponseObj)obj;
                        */
                    }
                }
                catch (Exception _ex)
                {
                    AcsUtils.WriteEvtLog("ActionEMI_BTM_API_CardTransfer", _ex);
                    AcsUtils.WriteEvtLog("ActionEMI_BTM_API_CardTransfer: ", "RollsMary", "", " Response:" + _res);
                    throw new Exception(_ex.Message);
                }
                _rtn = _resobj;
            }
            return _rtn;
        }

        public List<GetOperateLocationGrpLstResult> GetOperateLocationGrpLst(GetOperateLocationGrpLstRt pRt, ref string pMsg)
        {
            List<GetOperateLocationGrpLstResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateLocationGrpLst(pRt.pRowID, pRt.pTitle, pRt.pActive, pRt.pType, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSpecialSMSSetLstResult> GetSpecialSMSSetLst(GetSpecialSMSSetLstRt pRt, ref string pMsg)
        {
            List<GetSpecialSMSSetLstResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSpecialSMSSetLst(pRt.pSMSGrp, pRt.pDesc, pRt.pTel, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSpecialSMSWorkLstResult> GetSpecialSMSWorkLst(GetSpecialSMSWorkLstRt pRt, ref int? pErrCode, ref string pMsg)
        {
            List<GetSpecialSMSWorkLstResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSpecialSMSWorkLst(pRt.pDate, pRt.pStatus, pRt.pIsGen, pRt.bMainCompNo, pRt.pUpdby, pRt.pSetRowIDs, pRt.bSort, pRt.bPageNum, pRt.bPageSize, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetSpecialSMSResult> SetSpecialSMS(SetSpecialSMSRt pRt, ref int? pErrCode, ref string pMsg)
        {
            List<SetSpecialSMSResult> _rtnLst = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetSpecialSMSResult>(pRt.pData).InnerXml;

                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetSpecialSMS(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _rtnLst;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSpecialSMS", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrSMSTel_BySMSGrpResult> GetUsrSMSTel_BySMSGrp(GetUsrSMSTel_BySMSGrpRt pRt, ref string pMsg)
        {
            List<GetUsrSMSTel_BySMSGrpResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsrSMSTel_BySMSGrp(pRt.pSMSGrp, pRt.pType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamLst_ByUsrResult> GetTeamLst_ByUsr(GetTeamLst_ByUsrRt pRt, ref string pMsg)
        {
            List<GetTeamLst_ByUsrResult> _rtnList = null;
            try
            {

                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetTeamLst_ByUsr(pRt.pUsrRID, pRt.pDeptRID, pRt.pInTeam).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamLst_ByUsr", _ex);
                throw new Exception(_ex.Message);
            }


        }

        public List<GetTeamMemberLst_ByUsrResult> GetTeamMemberLst_ByUsr(GetTeamMemberLst_ByUsrRt pRt, ref string pMsg)
        {
            List<GetTeamMemberLst_ByUsrResult> _rtnList = null;
            try
            {

                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetTeamMemberLst_ByUsr(pRt.pUsrRID, pRt.pDeptRID, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamMemberLst_ByUsr", _ex);
                throw new Exception(_ex.Message);
            }


        }

        public List<SetTeamMember_ByUsrResult> SetTeamMember_ByUsr(SetTeamMember_ByUsrRt pRt, ref int? pErrCode, ref string pMsg)
        {
            List<SetTeamMember_ByUsrResult> _rtnLst = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTeamLst_ByUsrResult>(pRt.pLst).InnerXml;

                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTeamMember_ByUsr(pXML, pRt.pUsrRID, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _rtnLst;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTeamMember_ByUsr", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAgentCategoryLst_ByAgentCodeInResult> GetAgentCategoryLst_ByAgentCodeIn(GetAgentCategoryLst_ByAgentCodeInRt pRt, ref string pMsg)
        {
            List<GetAgentCategoryLst_ByAgentCodeInResult> _rtnList = null;
            try
            {

                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetAgentCategoryLst_ByAgentCodeIn(pRt.pType, pRt.pAgentCodeIn, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentCategoryLst_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetCompanyPublicIPResult> GetCompanyPublicIPLst(GetCompanyPublicIPRt pRt, ref string pMsg)
        {
            List<GetCompanyPublicIPResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompanyPublicIP(pRt.wRowID, pRt.wCompNo, pRt.wSitePublicIP, pRt.wStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCompanyPublicIPResult> SetCompanyPublicIPLst(SetCompanyPublicIPRt pRt, ref int? pErrCode, ref string pMsg)
        {
            List<SetCompanyPublicIPResult> _rtnLst = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCompanyPublicIPResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCompanyPublicIP(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _rtnLst;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }


        public List<GetCompanyCoverageLstResult> GetCompanyCoverageLst(GetCompanyCoverageLstRt pRt, ref string pMsg)
        {
            List<GetCompanyCoverageLstResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompanyCoverageLst(pRt.pCompNo, pRt.pName, pRt.pStatus, pRt.bLangCd, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompanyCoverageResult> GetCompanyCoverage(GetCompanyCoverageRt pRt, ref string pMsg)
        {
            List<GetCompanyCoverageResult> _rtn = new List<GetCompanyCoverageResult>();
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.GetCompanyCoverage(pRt.pRowID).ToList();
                    pMsg = "OK";
                }
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<SetCompanyCoverageResult> SetCompanyCoverage(SetCompanyCoverageRt pRt, ref int? pErrCode, ref string pMsg)
        {
            List<SetCompanyCoverageResult> _rtnLst = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCompanyCoverageResult>(pRt.pData).InnerXml;

                    pXML = XElement.Parse(_pXMLStr);

                    _rtnLst = _dc.SetCompanyCoverage(pXML, pRt.bMainCompNo, pRt.pTestMode, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _rtnLst;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public long SetCurrencyRateBatch(SetCurrencyRateBatchRt pRt, ref int? pErrCode, ref string pMsg)
        {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null)
            {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            //pRt.pData.wCageCodeIn = pRt.bCageCodeIn;

            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    // string _pXMLStr = Transform.ToXML<RollsMary.Data.Extend.Marketing.GetCurrencyRateResult>(pRt.pData).InnerXml;
                    string _pXMLStr = Transform.ToXML<GetCurrencyRateResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    //if (pRt.bActionType.ToString() == ConstantString.ACTIONTYPE_INSERT)
                    //    _dc.SetProcessCurrencyRate(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);
                    //else
                    _rtnRowId = _dc.SetCurrencyPeriodBatch(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).Count();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? -1;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSRecoveryResult> GetSMSRecovery(GetSMSRecoveryRt pRt, ref string pMsg)
        {
            List<GetSMSRecoveryResult> _rtn = new List<GetSMSRecoveryResult>();
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<ReferRidModel>(pRt.pReferRidLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtn = _dc.GetSMSRecovery(pXML, pRt.pType, pRt.pFmDateTime, pRt.pToDateTime, pRt.pIsRecovered).ToList();
                    pMsg = "OK";
                }
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSRecovery", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        //public string SetSMSRecovery(RequestModels.SMS.SetSMSRecoveryRt pRt, ref int? pErrCode, ref string pMsg) {
        //    List<SetSMSRecoveryResult> _rtnLst = null;

        //    try {
        //        using (MasterDataContext _dc = new MasterDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            XElement pXML = null;
        //            string _pXMLStr = Transform.ToXML<GetSMSRecoveryResult>(pRt.pData).InnerXml;
        //            pXML = XElement.Parse(_pXMLStr);
        //            _rtnLst = _dc.SetSMSRecovery(pXML, 99, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
        //        }
        //        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
        //            pMsg = "OK";
        //        }
        //        return pMsg;
        //    } catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SetSMSRecovery", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        #region crm 場館GPS
        public List<GetCompanyGPSLstResult> GetCompanyGPSLst(GetCompanyGPSLstRt pRt, ref string pMsg)
        {
            List<GetCompanyGPSLstResult> _rtn = new List<GetCompanyGPSLstResult>();
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(crmconnectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.GetCompanyGPSLst(pRt.pCompanyRid, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        #endregion
        //一條龍後特別轉碼設定 getList
        public List<DataContext.SUNERP.MasterContext.GetRollingCentreSpecialSetListResult> getRollingCentreSpecialSet(GetRollingCentreSpecialSetLstRt pRt, ref string pMsg)
        {
            List<DataContext.SUNERP.MasterContext.GetRollingCentreSpecialSetListResult> _rtnList = null;
            try
            {
                using (RollsMary.Data.DataContext.SUNERP.MasterContext.MasterDataContext _dc = new RollsMary.Data.DataContext.SUNERP.MasterContext.MasterDataContext(sunerpconnectionString))
                {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingCentreSpecialSetList(pRt.pAgentCodeIn, pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentMD", _ex);
                throw new Exception(_ex.Message);

            }

        }

        //一條龍後特別轉碼設定 set
        public List<DataContext.SUNERP.MasterContext.SetProcessRollingCentreSpecialSetResult> setProcessRollingCentreSpecialSet(SetProcessRollingCentreSpecialSetRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                List<DataContext.SUNERP.MasterContext.SetProcessRollingCentreSpecialSetResult> _rtnList = new List<DataContext.SUNERP.MasterContext.SetProcessRollingCentreSpecialSetResult>();
                using (RollsMary.Data.DataContext.SUNERP.MasterContext.MasterDataContext _dc = new RollsMary.Data.DataContext.SUNERP.MasterContext.MasterDataContext(sunerpconnectionString))
                {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<DataContext.SUNERP.MasterContext.GetRollingCentreSpecialSetListResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.SetProcessRollingCentreSpecialSet(pXML, pRt.bMainCompNo, 0, "", 'N', ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                    {
                        pMsg = "OK";
                    }
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetGroupMarkerSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEditableLookUpItemTypesResult> GetEditableLookUpItemTypes(ref string pMsg)
        {
            List<GetEditableLookUpItemTypesResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(sunerprptconnectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetEditableLookUpItemTypes().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEditableLookUpItemResult> GetEditableLookUpItem(GetEditableLookUpItemRt pRt, ref string pMsg)
        {
            List<GetEditableLookUpItemResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(sunerprptconnectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetEditableLookUpItem(pRt.pRecTypes, pRt.pRecCodeKeywords, pRt.pTitleKeywords, pRt.pRecStatus, pRt.pSort, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetLookUpItemByRowIDResult GetLookUpItemByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg)
        {
            GetLookUpItemByRowIDResult _rtn = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(sunerprptconnectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetLookUpItemByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public string SetLookUpItem(SetLookUpItemRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(sunerpconnectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetLookUpItemByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetLookUpItem(pXML, pRt.bActionType, pRt.pUpdBy, pRt.bMainCompNo, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }

                return pMsg;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #region sunerp UsrSMSTel
        public List<GetTeamTelByRidResult> GetTeamTelByRid(GetTeamTelByRidRt pRt, ref string pMsg)
        {
            var _rtn = new List<GetTeamTelByRidResult>();
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(sunerpconnectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.GetTeamTelByRid(pRt.pTeamRid).ToList();
                    pMsg = "OK";
                }
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public string SetUsrSMSTel1(SetUsrSMSTel1Rt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(sunerpconnectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTeamTelByRidResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetUsrSMSTel1(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, 'N');
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return pMsg;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<DataContext.SUNERP.MasterContext.SetSunpplActionCodeFailLogResult> SetSunpplActionCodeFailLog(SetSunpplActionCodeFailLogRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                List<DataContext.SUNERP.MasterContext.SetSunpplActionCodeFailLogResult> _rtnList = new List<DataContext.SUNERP.MasterContext.SetSunpplActionCodeFailLogResult>();
                using (RollsMary.Data.DataContext.SUNERP.MasterContext.MasterDataContext _dc = new RollsMary.Data.DataContext.SUNERP.MasterContext.MasterDataContext(sunerpconnectionString))
                {

                    string _pBaseJson = JsonConvert.SerializeObject(pRt.pBaseJsonData);
                    string _pJson = JsonConvert.SerializeObject(pRt.pJsonData);

                    _rtnList = _dc.SetSunpplActionCodeFailLog(_pBaseJson, _pJson, 99, 'Y', ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                    {
                        pMsg = "OK";
                    }
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSunpplActionCodeFailLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        public string SetAgentScInfo(SetAgentScInfoRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(sunerpconnectionString))
                {
                    _dc.CommandTimeout = 45;
                    FinApp_AgentFollowLoginResult _agentFollow = _dc.FinApp_AgentFollowLogin(pRt.pRowID, ref pErrCode, ref pMsg).FirstOrDefault();
                    if (pErrCode == 0)
                    {
                        string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                        var _rt = new UpdateRocketChatUserInfoRt()
                        {
                            userExternalId = pRt.pRowID,
                            deptCode = _agentFollow.wDeptCode_Display,
                        };
                        GetRocketChatUserInfoRp _rcUserInfo = RollsMary.Share.Utils.CallApi<GetRocketChatUserInfoRp>(_SFBOEndPoint, "/api/mary/agent/follow/chat/info", _rt, 5000, Share.Utils.CallApiMethod.POST);
                        if (_rcUserInfo != null && !string.IsNullOrEmpty(_rcUserInfo.message))
                        {
                            pErrCode = _rcUserInfo.code;
                            pMsg = _rcUserInfo.message;
                        }
                        else
                        {
                            pMsg = "OK";
                        }
                    }
                }
                return pMsg;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string GetLDAP(GetLDAPRt pRt)
        {
            string resultMsg = "";
            List<LdapUserModel> LdapUserLst = new List<LdapUserModel>();
            string LDAP_URL = "";
            string LDAP_USERNAME = "rollsmary.ldap";
            string LDAP_PASSWORD = "";

            // Debug : Test
            //resultMsg = "ACTIVE";
            //return resultMsg;

            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    LDAP_URL = _dc.GetSysTable_ByItemCode_Edit("LDAP_IP").FirstOrDefault().wValue;
                    LDAP_USERNAME = _dc.GetSysTable_ByItemCode_Edit("LDAP_USER").FirstOrDefault().wValue;
                    LDAP_PASSWORD = _dc.GetSysTable_ByItemCode_Edit("LDAP_PW").FirstOrDefault().wValue;

                }


                LdapUserLst = GetUserBySamAccountName(pRt.pUsrLst, LDAP_URL, LDAP_USERNAME, LDAP_PASSWORD, ref resultMsg);
                int _term = 2;
                int result;
                if (string.IsNullOrEmpty(resultMsg))
                {
                    if (LdapUserLst.Count > 0)
                    {
                        foreach (LdapUserModel ldapUser in LdapUserLst)
                        {
                            //if (ldapUser.wUserAccountControl != "512") {
                            result = ldapUser.wUserAccountControl & _term;

                            if (result == 2)
                            {
                                resultMsg = "DISABLE";
                            }
                            else
                            {
                                resultMsg = "ACTIVE";
                            }
                            //msg += ldapUser.wSamAccountName + " : " + ldapUser.wUserAccountControl + " \r\n";
                            //}
                        }
                    }
                    else
                    {
                        resultMsg = "LDAP not found";
                    }
                }
            }
            catch (Exception _ex)
            {
                resultMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return resultMsg;
        }

        public static List<LdapUserModel> GetUserBySamAccountName(List<string> pSamAccountNameArray, string LDAP_URL, string LDAP_USERNAME, string LDAP_PASSWORD, ref string pMsg)
        {
            string filter = "";
            pMsg = "";
            foreach (string samAccountName in pSamAccountNameArray)
            {
                filter += "(samAccountName=" + escapeSearch(samAccountName) + ")";
            }

            List<LdapUserModel> ldapUserList = new List<LdapUserModel>();

            DirectoryEntry rootDirectoryEntry = new DirectoryEntry("LDAP://" + LDAP_URL, LDAP_USERNAME, LDAP_PASSWORD);
            DirectorySearcher directorySearcher = new DirectorySearcher(rootDirectoryEntry);
            directorySearcher.Filter = "(&(objectClass=user)(|" + filter + "))";

            try
            {
                SearchResultCollection resultCollection = directorySearcher.FindAll();

                if (resultCollection != null)
                {

                    foreach (SearchResult result in resultCollection)
                    {
                        LdapUserModel ldapUser = new LdapUserModel();

                        //department
                        if (result.Properties["department"].Count > 0)
                        {
                            ldapUser.wDepartment = result.Properties["department"][0].ToString();
                        }

                        //chinese surname
                        if (result.Properties["sn"].Count > 0)
                        {
                            ldapUser.wCSurname = result.Properties["sn"][0].ToString();
                        }

                        //chinese firstname
                        if (result.Properties["givenName"].Count > 0)
                        {
                            ldapUser.wCFirstname = result.Properties["givenName"][0].ToString();
                        }
                        ldapUser.wCFullname = ldapUser.wCSurname + ldapUser.wCFirstname;

                        //employee id
                        if (result.Properties["employeeID"].Count > 0)
                        {
                            ldapUser.wEmployeeID = result.Properties["employeeID"][0].ToString();
                        }

                        //english fullname
                        if (result.Properties["name"].Count > 0)
                        {
                            ldapUser.wEFullname = result.Properties["name"][0].ToString();
                        }

                        //title, position
                        if (result.Properties["title"].Count > 0)
                        {
                            ldapUser.wPosition = result.Properties["title"][0].ToString();
                        }

                        if (result.Properties["samAccountName"].Count > 0)
                        {
                            ldapUser.wSamAccountName = result.Properties["samAccountName"][0].ToString();
                        }

                        if (result.Properties["objectGuid"].Count > 0)
                        {
                            Guid guid = new Guid((byte[])result.Properties["objectGuid"][0]);
                            ldapUser.wGuid = guid.ToString();
                        }

                        if (result.Properties["userAccountControl"].Count > 0)
                        {
                            ldapUser.wUserAccountControl = (int)result.Properties["userAccountControl"][0];
                        }


                        //ldapUser.wDepartment = getDepartmentFromSpecialEmployeeId(ldapUser.wDepartment, ldapUser.wEmployeeID);
                        ldapUserList.Add(ldapUser);
                    }


                }
            }
            catch (Exception e)
            {
                pMsg = "LDAP : " + e.Message;
            }

            return ldapUserList;
        }

        private static string escapeSearch(string src)
        {
            src = src.Replace(@"*", @"\2a");
            src = src.Replace(@"(", @"\28");
            src = src.Replace(@")", @"\29");
            src = src.Replace(@"\", @"\5c");
            src = src.Replace(@"\0", @"\00");
            src = src.Replace(@"/", @"\2f");
            return src;
        }

        #region Exclude User
        public List<DataContext.SUNERP.MasterContext.GetExcludeUserResult> GetExcludeUser(GetExcludeUserRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                List<DataContext.SUNERP.MasterContext.GetExcludeUserResult> _rtnList = new List<DataContext.SUNERP.MasterContext.GetExcludeUserResult>();
                using (RollsMary.Data.DataContext.SUNERP.MasterContext.MasterDataContext _dc = new RollsMary.Data.DataContext.SUNERP.MasterContext.MasterDataContext(sunerpconnectionString))
                {

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetExcludeUser(pRt.pExcludeUserRID, pRt.pUsrId, pRt.bPageSize, pRt.bPageNum).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                    {
                        pMsg = "OK";
                    }
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetExcludeUser", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public string SetExcludeUser(SetExcludeUserRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (RollsMary.Data.DataContext.SUNERP.MasterContext.MasterDataContext _dc = new RollsMary.Data.DataContext.SUNERP.MasterContext.MasterDataContext(sunerpconnectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<DataContext.SUNERP.MasterContext.GetExcludeUserResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetExcludeUser(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return pMsg;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUserDeptResult> GetUserDept(GetUserDeptRt pRt, ref int? pErrCode, ref string pMsg)
        {
            List<GetUserDeptResult> _rtnList = null;
            try
            {
                using (MasterDataContext _dc = new MasterDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUserDept(pRt.pUserRID, pRt.pUsrId).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUserDept", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion Exclude User
    }
}
